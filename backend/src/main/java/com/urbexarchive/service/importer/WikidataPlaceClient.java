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
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.util.UriComponentsBuilder;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.net.URI;
import java.time.Duration;
import java.time.LocalDate;
import java.time.Year;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
public class WikidataPlaceClient {

    private static final Logger log = LoggerFactory.getLogger(WikidataPlaceClient.class);
    private static final Pattern WKT_POINT = Pattern.compile(
            "Point\\(\\s*([-+]?\\d+(?:\\.\\d+)?)\\s+([-+]?\\d+(?:\\.\\d+)?)\\s*\\)",
            Pattern.CASE_INSENSITIVE
    );
    private static final Pattern QID_PATTERN = Pattern.compile("(Q\\d+)$");
    private static final Pattern ISO_YEAR_PATTERN = Pattern.compile("^\\+?(\\d{4})");
    private static final Pattern ISO_DATE_PATTERN = Pattern.compile("^\\+?(\\d{4}-\\d{2}-\\d{2})");
    private static final Map<String, String> COUNTRY_QIDS = Map.ofEntries(
            Map.entry("TR", "wd:Q43"),
            Map.entry("DE", "wd:Q183"),
            Map.entry("FR", "wd:Q142"),
            Map.entry("IT", "wd:Q38"),
            Map.entry("ES", "wd:Q29"),
            Map.entry("GB", "wd:Q145"),
            Map.entry("US", "wd:Q30"),
            Map.entry("GR", "wd:Q41"),
            Map.entry("BG", "wd:Q219"),
            Map.entry("JP", "wd:Q17"),
            Map.entry("PL", "wd:Q36"),
            Map.entry("UA", "wd:Q212")
    );

    private final RestClient restClient;
    private final ObjectMapper objectMapper;
    private final ImporterProperties properties;

    public WikidataPlaceClient(ObjectMapper objectMapper, ImporterProperties properties) {
        this.objectMapper = objectMapper;
        this.properties = properties;
        SimpleClientHttpRequestFactory requestFactory = new SimpleClientHttpRequestFactory();
        int timeoutMs = properties.resolvedTimeoutSeconds() * 1000;
        requestFactory.setConnectTimeout(Duration.ofMillis(Math.min(timeoutMs, 10_000)));
        requestFactory.setReadTimeout(Duration.ofMillis(timeoutMs));
        this.restClient = RestClient.builder()
                .requestFactory(requestFactory)
                .defaultHeader(HttpHeaders.USER_AGENT, properties.resolvedUserAgent())
                .defaultHeader(HttpHeaders.ACCEPT, "application/sparql-results+json")
                .build();
    }

    public List<ExternalPlaceCandidate> fetchPlaces(ImportDtos.WikidataImportRequest request) {
        if (request == null) {
            throw ApiException.badRequest("Import request body is required");
        }
        String sparql = buildSparqlQuery(request);
        String defaultCountry = resolveCountryName(request.countryCode(), request.countryName());
        URI uri = UriComponentsBuilder.fromUriString(properties.resolvedWikidataUrl())
                .queryParam("format", "json")
                .queryParam("query", sparql)
                .encode()
                .build()
                .toUri();

        String responseBody;
        try {
            responseBody = restClient.get()
                    .uri(uri)
                    .retrieve()
                    .body(String.class);
        } catch (RestClientException ex) {
            log.warn("Wikidata SPARQL request failed: {}", ex.getMessage());
            throw new ApiException(
                    HttpStatus.BAD_GATEWAY,
                    "UPSTREAM_ERROR",
                    "Failed to fetch places from Wikidata SPARQL API"
            );
        }

        return parseWikidataResponse(responseBody, defaultCountry, request.resolvedLimit());
    }

    public String buildSparqlQuery(ImportDtos.WikidataImportRequest request) {
        int rawLimit = Math.min(request.resolvedLimit() * 2, 200);
        String countryFilter;
        if (request.countryCode() != null && !request.countryCode().isBlank()) {
            String iso = request.countryCode().trim().toUpperCase(Locale.ROOT);
            String qid = COUNTRY_QIDS.get(iso);
            if (qid != null) {
                countryFilter = """
                              BIND(%s AS ?country)
                              ?item wdt:P17 %s .
                        """.formatted(qid, qid);
            } else {
                countryFilter = """
                              ?country wdt:P297 "%s" .
                              ?item wdt:P17 ?country .
                        """.formatted(iso);
            }
        } else {
            countryFilter = "      OPTIONAL { ?item wdt:P17 ?country . }\n";
        }

        return """
                SELECT ?item ?itemLabel ?itemDescription ?coord ?countryLabel ?adminLabel ?inception ?dissolved ?image ?article ?typeLabel WHERE {
                  {
                    SELECT DISTINCT ?item ?type ?coord ?country WHERE {
                      VALUES ?type { wd:Q106765618 wd:Q109607 wd:Q74047 }
                %s      ?item wdt:P31 ?type .
                      ?item wdt:P625 ?coord .
                    }
                    LIMIT %d
                  }
                  OPTIONAL { ?item wdt:P131 ?admin . }
                  OPTIONAL { ?item wdt:P571 ?inception . }
                  OPTIONAL { ?item wdt:P576 ?dissolved . }
                  OPTIONAL { ?item wdt:P18 ?image . }
                  OPTIONAL {
                    ?article schema:about ?item ;
                             schema:isPartOf <https://en.wikipedia.org/> .
                  }
                  SERVICE wikibase:label { bd:serviceParam wikibase:language "en,tr" . }
                }
                """.formatted(countryFilter, rawLimit);
    }

    public List<ExternalPlaceCandidate> parseWikidataResponse(
            String json,
            String defaultCountry,
            int maxItems
    ) {
        if (json == null || json.isBlank()) {
            return List.of();
        }
        try {
            JsonNode root = objectMapper.readTree(json);
            JsonNode bindings = root.path("results").path("bindings");
            if (!bindings.isArray()) {
                return List.of();
            }

            Map<String, ExternalPlaceCandidate> uniqueByQid = new LinkedHashMap<>();
            int currentYear = Year.now().getValue();

            for (JsonNode row : bindings) {
                if (uniqueByQid.size() >= maxItems) {
                    break;
                }

                String itemUri = bindingValue(row, "item");
                String qid = extractQid(itemUri);
                if (qid == null || uniqueByQid.containsKey(qid)) {
                    continue;
                }

                String label = bindingValue(row, "itemLabel");
                if (label == null || label.matches("^Q\\d+$")) {
                    continue;
                }

                BigDecimal[] latLon = parseWktPoint(bindingValue(row, "coord"));
                if (latLon == null) {
                    continue;
                }

                String description = bindingValue(row, "itemDescription");
                String country = truncate(firstNonBlank(bindingValue(row, "countryLabel"), defaultCountry, "Unknown"), 60);
                if ("Türkiye".equalsIgnoreCase(country)) {
                    country = "Turkey";
                }
                String admin = truncate(firstNonBlank(bindingValue(row, "adminLabel"), "Unknown"), 60);
                String city = admin;
                String district = admin;

                String inceptionRaw = bindingValue(row, "inception");
                String dissolvedRaw = bindingValue(row, "dissolved");

                Integer constructionYear = parseYear(inceptionRaw, currentYear);
                Integer abandonmentYear = parseYear(dissolvedRaw, currentYear);
                if (constructionYear != null && abandonmentYear != null && abandonmentYear < constructionYear) {
                    abandonmentYear = null;
                }

                LocalDate eventDate = parseLocalDate(inceptionRaw);
                if (eventDate != null && eventDate.isAfter(LocalDate.now())) {
                    eventDate = null;
                }

                String articleUrl = normalizeHttpsUrl(bindingValue(row, "article"));
                String wikidataUrl = "https://www.wikidata.org/wiki/" + qid;
                String sourceUrl = truncate(articleUrl != null ? articleUrl : wikidataUrl, 500);

                String safeName = truncate(label, 150);
                String sourceTitle = truncate(
                        (articleUrl != null ? "Wikipedia: " : "Wikidata: ") + safeName + " (" + qid + ")",
                        200
                );
                String sourcePublisher = articleUrl != null
                        ? "Wikipedia / Wikimedia Foundation"
                        : "Wikidata / Wikimedia Foundation";

                List<String> tags = deriveTags(bindingValue(row, "typeLabel"), description);
                String imageUrl = normalizeImageUrl(bindingValue(row, "image"));
                String imageCaption = imageUrl != null ? truncate(safeName + " (Wikimedia Commons)", 300) : null;

                String resolvedDescription = (description != null && !description.isBlank())
                        ? description
                        : "Abandoned or ruined site cataloged via Wikidata (" + qid + ").";

                String eventTitle = constructionYear != null
                        ? truncate("Documented inception / archive entry (" + qid + ")", 200)
                        : truncate("Cataloged from Wikidata (" + qid + ")", 200);

                uniqueByQid.put(qid, new ExternalPlaceCandidate(
                        "wikidata:" + qid,
                        safeName,
                        resolvedDescription,
                        country,
                        city,
                        district,
                        latLon[0],
                        latLon[1],
                        constructionYear,
                        abandonmentYear,
                        tags,
                        "website",
                        sourceTitle,
                        sourcePublisher,
                        sourceUrl,
                        eventTitle,
                        eventDate,
                        "Imported from Wikidata entity " + qid + ".",
                        imageUrl,
                        imageCaption
                ));
            }

            return new ArrayList<>(uniqueByQid.values());
        } catch (Exception ex) {
            log.warn("Failed to parse Wikidata SPARQL response: {}", ex.getMessage());
            throw new ApiException(
                    HttpStatus.BAD_GATEWAY,
                    "UPSTREAM_PARSE_ERROR",
                    "Failed to parse Wikidata SPARQL response"
            );
        }
    }

    private BigDecimal[] parseWktPoint(String wkt) {
        if (wkt == null || wkt.isBlank()) {
            return null;
        }
        Matcher matcher = WKT_POINT.matcher(wkt);
        if (!matcher.find()) {
            return null;
        }
        BigDecimal lon = new BigDecimal(matcher.group(1)).setScale(6, RoundingMode.HALF_UP);
        BigDecimal lat = new BigDecimal(matcher.group(2)).setScale(6, RoundingMode.HALF_UP);
        if (lat.compareTo(new BigDecimal("-90")) < 0 || lat.compareTo(new BigDecimal("90")) > 0
                || lon.compareTo(new BigDecimal("-180")) < 0 || lon.compareTo(new BigDecimal("180")) > 0) {
            return null;
        }
        return new BigDecimal[]{lat, lon};
    }

    private List<String> deriveTags(String typeLabel, String description) {
        Set<String> tags = new LinkedHashSet<>();
        tags.add("abandoned");

        String combined = ((typeLabel != null ? typeLabel : "") + " " + (description != null ? description : ""))
                .toLowerCase(Locale.ROOT);
        if (combined.contains("ruin")) {
            tags.add("ruins");
        }
        if (combined.contains("ghost town")) {
            tags.add("ghost_town");
        }
        if (combined.contains("factory") || combined.contains("mill") || combined.contains("industrial")) {
            tags.add("factory");
            tags.add("industrial_heritage");
        }
        if (combined.contains("hospital") || combined.contains("sanatorium")) {
            tags.add("hospital");
        }
        if (combined.contains("railway") || combined.contains("train station")) {
            tags.add("railway_station");
        }
        if (combined.contains("school") || combined.contains("college")) {
            tags.add("school");
        }
        if (combined.contains("castle") || combined.contains("fortress")) {
            tags.add("castle");
        }
        if (combined.contains("mansion") || combined.contains("palace") || combined.contains("villa")) {
            tags.add("mansion");
        }
        if (combined.contains("military") || combined.contains("bunker") || combined.contains("barracks")) {
            tags.add("military");
        }
        return new ArrayList<>(tags);
    }

    private String normalizeImageUrl(String rawUrl) {
        String https = normalizeHttpsUrl(rawUrl);
        if (https == null || https.length() > 500) {
            return null;
        }
        if (https.startsWith("https://commons.wikimedia.org/") || https.startsWith("https://upload.wikimedia.org/")) {
            return https;
        }
        return null;
    }

    private String normalizeHttpsUrl(String raw) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String trimmed = raw.trim();
        if (trimmed.startsWith("http://")) {
            trimmed = "https://" + trimmed.substring("http://".length());
        }
        return trimmed.startsWith("https://") ? trimmed : null;
    }

    private String extractQid(String uri) {
        if (uri == null || uri.isBlank()) {
            return null;
        }
        Matcher matcher = QID_PATTERN.matcher(uri.trim());
        return matcher.find() ? matcher.group(1) : null;
    }

    private Integer parseYear(String raw, int currentYear) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        Matcher matcher = ISO_YEAR_PATTERN.matcher(raw.trim());
        if (matcher.find()) {
            int year = Integer.parseInt(matcher.group(1));
            if (year >= 1 && year <= currentYear) {
                return year;
            }
        }
        return null;
    }

    private LocalDate parseLocalDate(String raw) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        Matcher matcher = ISO_DATE_PATTERN.matcher(raw.trim());
        if (matcher.find()) {
            try {
                return LocalDate.parse(matcher.group(1));
            } catch (Exception ignored) {
                return null;
            }
        }
        return null;
    }

    private String resolveCountryName(String countryCode, String explicitCountryName) {
        if (explicitCountryName != null && !explicitCountryName.isBlank()) {
            return explicitCountryName.trim();
        }
        if (countryCode == null || countryCode.isBlank()) {
            return "Unknown";
        }
        String code = countryCode.trim().toUpperCase(Locale.ROOT);
        if ("TR".equals(code)) {
            return "Turkey";
        }
        String display = Locale.of("", code).getDisplayCountry(Locale.ENGLISH);
        return (display != null && !display.isBlank()) ? display : code;
    }

    private String bindingValue(JsonNode row, String field) {
        JsonNode valNode = row.path(field).get("value");
        if (valNode == null || valNode.isNull()) {
            return null;
        }
        String val = valNode.asText("").trim();
        return val.isEmpty() ? null : val;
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
