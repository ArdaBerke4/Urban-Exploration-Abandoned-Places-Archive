package com.urbexarchive.service.importer;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.urbexarchive.config.ImporterProperties;
import com.urbexarchive.dto.ImportDtos;
import com.urbexarchive.exception.ApiException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.Year;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
public class OverpassPlaceClient {

    private static final Logger log = LoggerFactory.getLogger(OverpassPlaceClient.class);
    private static final Pattern YEAR_PATTERN = Pattern.compile("(?<!\\d)(1[0-9]{3}|20[0-9]{2})(?!\\d)");
    private static final Pattern SAFE_CITY_CHARS = Pattern.compile("[^\\p{L}\\p{N}\\s\\-']");
    private static final List<String> FALLBACK_OVERPASS_URLS = List.of(
            "https://overpass-api.de/api/interpreter",
            "https://overpass.kumi.systems/api/interpreter",
            "https://maps.mail.ru/osm/tools/overpass/api/interpreter"
    );

    private final RestClient restClient;
    private final ObjectMapper objectMapper;
    private final ImporterProperties properties;

    public OverpassPlaceClient(ObjectMapper objectMapper, ImporterProperties properties) {
        this.objectMapper = objectMapper;
        this.properties = properties;
        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        int timeoutMs = properties.resolvedTimeoutSeconds() * 1000;
        requestFactory.setConnectTimeout(Duration.ofMillis(Math.min(timeoutMs, 10_000)));
        requestFactory.setReadTimeout(Duration.ofMillis(timeoutMs));
        this.restClient = RestClient.builder()
                .requestFactory(requestFactory)
                .defaultHeader(HttpHeaders.USER_AGENT, properties.resolvedUserAgent())
                .build();
    }

    public List<ExternalPlaceCandidate> fetchPlaces(ImportDtos.OverpassImportRequest request) {
        validateRequest(request);
        String query = buildOverpassQuery(request);
        String defaultCountry = resolveCountryName(request.countryCode(), request.countryName());
        String defaultCity = (request.city() != null && !request.city().isBlank()) ? request.city().trim() : "Unknown";

        MultiValueMap<String, String> form = new LinkedMultiValueMap<>();
        form.add("data", query);

        List<String> endpoints = new ArrayList<>();
        endpoints.add(properties.resolvedOverpassUrl());
        for (String mirror : FALLBACK_OVERPASS_URLS) {
            if (!endpoints.contains(mirror)) {
                endpoints.add(mirror);
            }
        }

        String responseBody = null;
        RestClientException lastException = null;
        for (String endpoint : endpoints) {
            try {
                responseBody = restClient.post()
                        .uri(endpoint)
                        .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                        .accept(MediaType.APPLICATION_JSON)
                        .body(form)
                        .retrieve()
                        .body(String.class);
                break;
            } catch (RestClientException ex) {
                log.warn("Overpass API request to {} failed: {}", endpoint, ex.getMessage());
                lastException = ex;
            }
        }
        if (responseBody == null) {
            throw new ApiException(
                    HttpStatus.BAD_GATEWAY,
                    "UPSTREAM_ERROR",
                    "Failed to fetch places from OpenStreetMap Overpass API"
                            + (lastException != null ? ": " + lastException.getMessage() : "")
            );
        }

        return parseOverpassResponse(responseBody, defaultCountry, defaultCity);
    }

    public String buildOverpassQuery(ImportDtos.OverpassImportRequest request) {
        int limit = request.resolvedLimit();
        int timeout = Math.min(properties.resolvedTimeoutSeconds(), 25);

        if (request.hasBoundingBox()) {
            String bbox = String.format(
                    Locale.ROOT,
                    "%s,%s,%s,%s",
                    request.minLat().toPlainString(),
                    request.minLon().toPlainString(),
                    request.maxLat().toPlainString(),
                    request.maxLon().toPlainString()
            );
            return """
                    [out:json][timeout:%d];
                    (
                      nwr["abandoned:building"]["name"](%s);
                      nwr["building"="ruins"]["name"](%s);
                      nwr["disused:building"]["name"](%s);
                      nwr["historic"="ruins"]["name"](%s);
                    );
                    out center tags %d;
                    """.formatted(timeout, bbox, bbox, bbox, bbox, limit);
        }

        String isoCode = (request.countryCode() != null && !request.countryCode().isBlank())
                ? request.countryCode().trim().toUpperCase(Locale.ROOT)
                : "TR";

        StringBuilder sb = new StringBuilder();
        sb.append("[out:json][timeout:").append(timeout).append("];\n");
        sb.append("area[\"ISO3166-1\"=\"").append(isoCode).append("\"][admin_level=2]->.country;\n");

        if (request.city() != null && !request.city().isBlank()) {
            String safeCity = sanitizeCity(request.city());
            if (!safeCity.isBlank()) {
                sb.append("(\n");
                sb.append("  area[\"name\"~\"^").append(safeCity).append("$\",i](area.country);\n");
                sb.append("  area[\"name:en\"~\"^").append(safeCity).append("$\",i](area.country);\n");
                sb.append(")->.searchArea;\n");
            } else {
                sb.append(".country->.searchArea;\n");
            }
        } else {
            sb.append(".country->.searchArea;\n");
        }

        sb.append("(\n");
        sb.append("  nwr[\"abandoned:building\"][\"name\"](area.searchArea);\n");
        sb.append("  nwr[\"building\"=\"ruins\"][\"name\"](area.searchArea);\n");
        sb.append("  nwr[\"disused:building\"][\"name\"](area.searchArea);\n");
        sb.append("  nwr[\"historic\"=\"ruins\"][\"name\"](area.searchArea);\n");
        sb.append(");\n");
        sb.append("out center tags ").append(limit).append(";\n");
        return sb.toString();
    }

    public List<ExternalPlaceCandidate> parseOverpassResponse(
            String json,
            String defaultCountry,
            String defaultCity
    ) {
        if (json == null || json.isBlank()) {
            return List.of();
        }
        try {
            JsonNode root = objectMapper.readTree(json);
            JsonNode elements = root.path("elements");
            if (!elements.isArray()) {
                return List.of();
            }

            List<ExternalPlaceCandidate> candidates = new ArrayList<>();
            int currentYear = Year.now().getValue();

            for (JsonNode el : elements) {
                JsonNode tags = el.path("tags");
                if (!tags.isObject()) {
                    continue;
                }

                String name = firstNonBlank(
                        textOrNull(tags, "name"),
                        textOrNull(tags, "name:en"),
                        textOrNull(tags, "official_name")
                );
                if (name == null) {
                    continue;
                }

                BigDecimal lat = extractCoordinate(el, "lat");
                BigDecimal lon = extractCoordinate(el, "lon");
                if (lat == null || lon == null) {
                    continue;
                }

                String osmType = textOrNull(el, "type");
                long osmId = el.path("id").asLong(-1);
                if (osmType == null || osmId <= 0) {
                    continue;
                }

                String externalId = "osm:" + osmType + "/" + osmId;
                String osmUrl = "https://www.openstreetmap.org/" + osmType + "/" + osmId;

                String country = truncate(firstNonBlank(textOrNull(tags, "addr:country"), defaultCountry, "Unknown"), 60);
                if (country.length() == 2) {
                    country = truncate(resolveCountryName(country, defaultCountry), 60);
                }
                String city = truncate(firstNonBlank(
                        textOrNull(tags, "addr:city"),
                        textOrNull(tags, "addr:province"),
                        textOrNull(tags, "addr:state"),
                        defaultCity,
                        "Unknown"
                ), 60);
                String district = truncate(firstNonBlank(
                        textOrNull(tags, "addr:district"),
                        textOrNull(tags, "addr:suburb"),
                        textOrNull(tags, "addr:town"),
                        textOrNull(tags, "addr:county"),
                        city,
                        "Unknown"
                ), 60);

                Integer constructionYear = parseYear(textOrNull(tags, "start_date"), currentYear);
                Integer abandonmentYear = parseYear(
                        firstNonBlank(textOrNull(tags, "abandoned:date"), textOrNull(tags, "end_date")),
                        currentYear
                );
                if (constructionYear != null && abandonmentYear != null && abandonmentYear < constructionYear) {
                    abandonmentYear = null;
                }

                List<String> mappedTags = mapOsmTags(tags);
                String description = buildDescription(tags, osmType, osmId);

                String safeName = truncate(name, 150);
                String sourceTitle = truncate("OpenStreetMap Entry: " + safeName, 200);
                String eventTitle = truncate("Cataloged from OpenStreetMap (" + osmType + "/" + osmId + ")", 200);

                candidates.add(new ExternalPlaceCandidate(
                        externalId,
                        safeName,
                        description,
                        country,
                        city,
                        district,
                        lat,
                        lon,
                        constructionYear,
                        abandonmentYear,
                        mappedTags,
                        "website",
                        sourceTitle,
                        "OpenStreetMap Contributors",
                        truncate(osmUrl, 500),
                        eventTitle,
                        null,
                        "Imported via OpenStreetMap Overpass API with tags: " + String.join(", ", mappedTags),
                        null,
                        null
                ));
            }
            return candidates;
        } catch (Exception ex) {
            log.warn("Failed to parse Overpass response: {}", ex.getMessage());
            throw new ApiException(
                    HttpStatus.BAD_GATEWAY,
                    "UPSTREAM_PARSE_ERROR",
                    "Failed to parse OpenStreetMap Overpass response"
            );
        }
    }

    private void validateRequest(ImportDtos.OverpassImportRequest request) {
        if (request == null) {
            throw ApiException.badRequest("Import request body is required");
        }
        if (request.hasPartialBoundingBox()) {
            throw ApiException.badRequest("Provide all four bounding-box coordinates (minLat, minLon, maxLat, maxLon) or none");
        }
        if (request.hasBoundingBox()) {
            if (request.minLat().compareTo(request.maxLat()) >= 0) {
                throw ApiException.badRequest("minLat must be strictly less than maxLat");
            }
            if (request.minLon().compareTo(request.maxLon()) >= 0) {
                throw ApiException.badRequest("minLon must be strictly less than maxLon");
            }
        }
    }

    private BigDecimal extractCoordinate(JsonNode element, String key) {
        JsonNode direct = element.get(key);
        if (direct != null && direct.isNumber()) {
            return direct.decimalValue().setScale(6, RoundingMode.HALF_UP);
        }
        JsonNode center = element.path("center").get(key);
        if (center != null && center.isNumber()) {
            return center.decimalValue().setScale(6, RoundingMode.HALF_UP);
        }
        return null;
    }

    private List<String> mapOsmTags(JsonNode tags) {
        Set<String> result = new LinkedHashSet<>();

        String abandonedBuilding = lowerOrNull(tags, "abandoned:building");
        String disusedBuilding = lowerOrNull(tags, "disused:building");
        String building = lowerOrNull(tags, "building");
        String historic = lowerOrNull(tags, "historic");
        String industrial = lowerOrNull(tags, "industrial");
        String amenity = lowerOrNull(tags, "amenity");
        String railway = lowerOrNull(tags, "railway");
        String military = lowerOrNull(tags, "military");
        String ruins = lowerOrNull(tags, "ruins");

        if (abandonedBuilding != null || disusedBuilding != null) {
            result.add("abandoned");
        }
        if ("ruins".equals(building) || "ruins".equals(historic) || "yes".equals(ruins)) {
            result.add("ruins");
        }
        if (historic != null && !"ruins".equals(historic)) {
            result.add(normalizeTag(historic));
        }

        classifyStructure(result, abandonedBuilding);
        classifyStructure(result, disusedBuilding);
        classifyStructure(result, building);

        if (industrial != null) {
            result.add("factory");
            result.add("industrial_heritage");
        }
        if ("hospital".equals(amenity) || "clinic".equals(amenity)) {
            result.add("hospital");
        }
        if ("school".equals(amenity) || "college".equals(amenity) || "university".equals(amenity)) {
            result.add("school");
        }
        if (railway != null) {
            result.add("railway_station");
        }
        if (military != null) {
            result.add("military");
        }
        if (result.isEmpty()) {
            result.add("abandoned");
        }
        return new ArrayList<>(result);
    }

    private void classifyStructure(Set<String> target, String value) {
        if (value == null || "yes".equals(value) || "ruins".equals(value)) {
            return;
        }
        switch (value) {
            case "industrial", "factory", "warehouse", "manufacture" -> {
                target.add("factory");
                target.add("industrial_heritage");
            }
            case "hospital" -> target.add("hospital");
            case "school", "university", "college" -> target.add("school");
            case "train_station", "station" -> target.add("railway_station");
            case "house", "villa", "manor", "mansion", "palace" -> target.add("mansion");
            case "bunker", "barracks", "military" -> target.add("military");
            case "church", "chapel", "monastery", "mosque", "temple" -> target.add("religious_site");
            default -> {
                String normalized = normalizeTag(value);
                if (!normalized.isBlank()) {
                    target.add(normalized);
                }
            }
        }
    }

    private String buildDescription(JsonNode tags, String osmType, long osmId) {
        String existingDesc = firstNonBlank(
                textOrNull(tags, "description"),
                textOrNull(tags, "description:en"),
                textOrNull(tags, "note")
        );
        if (existingDesc != null) {
            return existingDesc;
        }
        String kind = firstNonBlank(
                textOrNull(tags, "abandoned:building"),
                textOrNull(tags, "disused:building"),
                textOrNull(tags, "historic"),
                textOrNull(tags, "building"),
                "structure"
        );
        return "Abandoned/ruined " + kind + " imported from OpenStreetMap (" + osmType + "/" + osmId + ").";
    }

    private Integer parseYear(String raw, int currentYear) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        Matcher matcher = YEAR_PATTERN.matcher(raw);
        if (matcher.find()) {
            int year = Integer.parseInt(matcher.group(1));
            if (year <= currentYear) {
                return year;
            }
        }
        return null;
    }

    private String resolveCountryName(String countryCode, String explicitCountryName) {
        if (explicitCountryName != null && !explicitCountryName.isBlank()) {
            return explicitCountryName.trim();
        }
        if (countryCode == null || countryCode.isBlank()) {
            return "Turkey";
        }
        String code = countryCode.trim().toUpperCase(Locale.ROOT);
        if ("TR".equals(code)) {
            return "Turkey";
        }
        String display = Locale.of("", code).getDisplayCountry(Locale.ENGLISH);
        return (display != null && !display.isBlank()) ? display : code;
    }

    private String sanitizeCity(String city) {
        return SAFE_CITY_CHARS.matcher(city.trim()).replaceAll("");
    }

    private String normalizeTag(String raw) {
        String cleaned = raw.trim().toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", "_")
                .replaceAll("^_+|_+$", "");
        return truncate(cleaned, 50);
    }

    private String textOrNull(JsonNode node, String field) {
        JsonNode child = node.get(field);
        if (child == null || child.isNull()) {
            return null;
        }
        String val = child.asText("").trim();
        return val.isEmpty() ? null : val;
    }

    private String lowerOrNull(JsonNode node, String field) {
        String val = textOrNull(node, field);
        return val != null ? val.toLowerCase(Locale.ROOT) : null;
    }

    private String firstNonBlank(String... values) {
        for (String v : values) {
            if (v != null && !v.isBlank()) {
                return v.trim();
            }
        }
        return null;
    }

    private String truncate(String value, int maxLength) {
        if (value == null) {
            return null;
        }
        return value.length() <= maxLength ? value : value.substring(0, maxLength);
    }
}
