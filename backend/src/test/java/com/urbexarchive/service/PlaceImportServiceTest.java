package com.urbexarchive.service;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.urbexarchive.config.ImporterProperties;
import com.urbexarchive.dto.ImportDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.LocationTagRepository;
import com.urbexarchive.repository.MediaRepository;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.repository.SourceHistoryLegalRepository;
import com.urbexarchive.security.UserPrincipal;
import com.urbexarchive.service.importer.ExternalPlaceCandidate;
import com.urbexarchive.service.importer.OverpassPlaceClient;
import com.urbexarchive.service.importer.WikidataPlaceClient;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class PlaceImportServiceTest {

    private final ObjectMapper objectMapper = new ObjectMapper();
    private final ImporterProperties properties = new ImporterProperties(
            "https://overpass-api.de/api/interpreter",
            "https://query.wikidata.org/sparql",
            "UrbexArchiveTest/0.1",
            20
    );

    @Mock PlaceRepository placeRepository;
    @Mock LocationTagRepository locationTagRepository;
    @Mock SourceHistoryLegalRepository sourceHistoryLegalRepository;
    @Mock MediaRepository mediaRepository;
    @Mock OverpassPlaceClient overpassClient;
    @Mock WikidataPlaceClient wikidataClient;

    @Test
    void parsesOverpassJsonWithNodesWaysTagsAndC5YearSafety() {
        OverpassPlaceClient client = new OverpassPlaceClient(objectMapper, properties);
        String json = """
                {
                  "elements": [
                    {
                      "type": "way",
                      "id": 123456,
                      "center": { "lat": 38.4382195, "lon": 27.1489124 },
                      "tags": {
                        "name": "Old Textile Mill",
                        "abandoned:building": "factory",
                        "start_date": "1912-06",
                        "end_date": "1994",
                        "addr:city": "Izmir",
                        "addr:district": "Konak"
                      }
                    },
                    {
                      "type": "node",
                      "id": 98765,
                      "lat": 41.0123,
                      "lon": 28.9784,
                      "tags": {
                        "name": "Inverted Years Ruin",
                        "historic": "ruins",
                        "start_date": "1980",
                        "end_date": "1950"
                      }
                    }
                  ]
                }
                """;

        List<ExternalPlaceCandidate> candidates = client.parseOverpassResponse(json, "Turkey", "Istanbul");
        assertThat(candidates).hasSize(2);

        ExternalPlaceCandidate mill = candidates.get(0);
        assertThat(mill.externalId()).isEqualTo("osm:way/123456");
        assertThat(mill.name()).isEqualTo("Old Textile Mill");
        assertThat(mill.country()).isEqualTo("Turkey");
        assertThat(mill.city()).isEqualTo("Izmir");
        assertThat(mill.district()).isEqualTo("Konak");
        assertThat(mill.latitude()).isEqualByComparingTo("38.438220");
        assertThat(mill.longitude()).isEqualByComparingTo("27.148912");
        assertThat(mill.constructionYear()).isEqualTo(1912);
        assertThat(mill.abandonmentYear()).isEqualTo(1994);
        assertThat(mill.tags()).contains("abandoned", "factory", "industrial_heritage");
        assertThat(mill.sourceUrl()).isEqualTo("https://www.openstreetmap.org/way/123456");

        ExternalPlaceCandidate ruin = candidates.get(1);
        assertThat(ruin.constructionYear()).isEqualTo(1980);
        assertThat(ruin.abandonmentYear()).isNull(); // C-5 guard drops inverted abandonment year
        assertThat(ruin.tags()).contains("ruins");
    }

    @Test
    void sanitizesCityAndValidatesBoundingBoxInOverpassQuery() {
        OverpassPlaceClient client = new OverpassPlaceClient(objectMapper, properties);

        ImportDtos.OverpassImportRequest cityReq = new ImportDtos.OverpassImportRequest(
                "tr", null, "Izmir\"; out; //", null, null, null, null, 15, true
        );
        String query = client.buildOverpassQuery(cityReq);
        assertThat(query).contains("area[\"ISO3166-1\"=\"TR\"]");
        assertThat(query).doesNotContain("\"; out;");
        assertThat(query).contains("out center tags 15;");

        ImportDtos.OverpassImportRequest partialBbox = new ImportDtos.OverpassImportRequest(
                "TR", null, null, new BigDecimal("38.0"), new BigDecimal("27.0"), null, null, 10, true
        );
        assertThatThrownBy(() -> client.fetchPlaces(partialBbox))
                .isInstanceOf(ApiException.class)
                .hasMessageContaining("four bounding-box");
    }

    @Test
    void parsesWikidataSparqlJsonWithWktCoordinatesMediaAndDeduplication() {
        WikidataPlaceClient client = new WikidataPlaceClient(objectMapper, properties);
        String sparqlJson = """
                {
                  "results": {
                    "bindings": [
                      {
                        "item": { "value": "http://www.wikidata.org/entity/Q1754822" },
                        "itemLabel": { "value": "Kayaköy" },
                        "itemDescription": { "value": "abandoned ghost town in southwestern Turkey" },
                        "coord": { "value": "Point(29.088611 36.574722)" },
                        "countryLabel": { "value": "Türkiye" },
                        "adminLabel": { "value": "Fethiye" },
                        "inception": { "value": "1800-01-01T00:00:00Z" },
                        "dissolved": { "value": "1923-01-01T00:00:00Z" },
                        "image": { "value": "http://commons.wikimedia.org/wiki/Special:FilePath/Kayakoy.jpg" },
                        "article": { "value": "https://en.wikipedia.org/wiki/Kayak%C3%B6y" },
                        "typeLabel": { "value": "ghost town" }
                      },
                      {
                        "item": { "value": "http://www.wikidata.org/entity/Q1754822" },
                        "itemLabel": { "value": "Kayaköy" },
                        "coord": { "value": "Point(29.088611 36.574722)" }
                      },
                      {
                        "item": { "value": "http://www.wikidata.org/entity/Q99999999" },
                        "itemLabel": { "value": "Q99999999" },
                        "coord": { "value": "Point(29.0 36.0)" }
                      }
                    ]
                  }
                }
                """;

        List<ExternalPlaceCandidate> candidates = client.parseWikidataResponse(sparqlJson, "Turkey", 10);
        assertThat(candidates).hasSize(1);

        ExternalPlaceCandidate kayakoy = candidates.get(0);
        assertThat(kayakoy.externalId()).isEqualTo("wikidata:Q1754822");
        assertThat(kayakoy.country()).isEqualTo("Turkey");
        assertThat(kayakoy.city()).isEqualTo("Fethiye");
        assertThat(kayakoy.latitude()).isEqualByComparingTo("36.574722");
        assertThat(kayakoy.longitude()).isEqualByComparingTo("29.088611");
        assertThat(kayakoy.constructionYear()).isEqualTo(1800);
        assertThat(kayakoy.abandonmentYear()).isEqualTo(1923);
        assertThat(kayakoy.historicalEventDate()).isEqualTo(LocalDate.of(1800, 1, 1));
        assertThat(kayakoy.imageUrl()).isEqualTo("https://commons.wikimedia.org/wiki/Special:FilePath/Kayakoy.jpg");
        assertThat(kayakoy.tags()).contains("abandoned", "ghost_town");
    }

    @Test
    void persistsNewCandidatesSkipsDuplicatesAndRespectsDryRun() {
        PlaceImportService.PlaceImportPersistence persistence = new PlaceImportService.PlaceImportPersistence(
                placeRepository, locationTagRepository, sourceHistoryLegalRepository, mediaRepository
        );
        PlaceImportService service = new PlaceImportService(overpassClient, wikidataClient, persistence);
        UserPrincipal admin = new UserPrincipal(1, "admin_demo", "a@b.com", "h", null, Set.of("Administrator"));

        ExternalPlaceCandidate fresh = new ExternalPlaceCandidate(
                "wikidata:Q1", "Kayaköy", "Ghost town", "Turkey", "Fethiye", "Fethiye",
                new BigDecimal("36.574722"), new BigDecimal("29.088611"),
                1800, 1923, List.of("abandoned", "ghost_town"),
                "website", "Wikipedia: Kayaköy (Q1)", "Wikipedia / Wikimedia Foundation",
                "https://en.wikipedia.org/wiki/Kayak%C3%B6y",
                "Cataloged from Wikidata (Q1)", LocalDate.of(1800, 1, 1), "details",
                "https://commons.wikimedia.org/wiki/Special:FilePath/Kayakoy.jpg", "Kayaköy (Wikimedia Commons)"
        );
        ExternalPlaceCandidate duplicate = new ExternalPlaceCandidate(
                "wikidata:Q2", "Alsancak Old Flour Mill", "desc", "Turkey", "Izmir", "Konak",
                new BigDecimal("38.438200"), new BigDecimal("27.148900"),
                1912, 1988, List.of("factory"),
                "website", "src", "pub", "https://www.wikidata.org/wiki/Q2",
                "event", null, "details", null, null
        );
        ExternalPlaceCandidate invalid = new ExternalPlaceCandidate(
                "wikidata:Q3", "Bad Coords", "desc", "Turkey", "Izmir", "Konak",
                new BigDecimal("120.000000"), new BigDecimal("27.000000"),
                null, null, List.of(), null, null, null, null, null, null, null, null, null
        );

        ImportDtos.WikidataImportRequest dryReq = new ImportDtos.WikidataImportRequest("TR", "Turkey", 10, true, true);
        when(wikidataClient.fetchPlaces(dryReq)).thenReturn(List.of(fresh, duplicate, invalid));
        when(placeRepository.findExistingPlaceId("Kayaköy", fresh.latitude(), fresh.longitude()))
                .thenReturn(Optional.empty());
        when(placeRepository.findExistingPlaceId("Alsancak Old Flour Mill", duplicate.latitude(), duplicate.longitude()))
                .thenReturn(Optional.of(1));

        ImportDtos.ImportResultResponse dryRes = service.importFromWikidata(dryReq, admin);
        assertThat(dryRes.dryRun()).isTrue();
        assertThat(dryRes.importedCount()).isZero();
        assertThat(dryRes.skippedDuplicateCount()).isEqualTo(1);
        assertThat(dryRes.skippedInvalidCount()).isEqualTo(1);
        assertThat(dryRes.items()).extracting(ImportDtos.ImportedPlaceSummary::status)
                .containsExactly("PREVIEW", "SKIPPED_DUPLICATE");
        verify(placeRepository, never()).insertPlace(any(), any(), any(), any(), any(), any(), any());

        ImportDtos.WikidataImportRequest liveReq = new ImportDtos.WikidataImportRequest("TR", "Turkey", 10, true, false);
        when(wikidataClient.fetchPlaces(liveReq)).thenReturn(List.of(fresh, duplicate));
        when(locationTagRepository.findOrCreateLocation("Turkey", "Fethiye", "Fethiye")).thenReturn(10);
        when(placeRepository.insertPlace(eq(10), eq("Kayaköy"), anyString(), eq(1800), eq(1923),
                eq(fresh.latitude()), eq(fresh.longitude()))).thenReturn(42);
        when(locationTagRepository.findOrCreateTag("abandoned")).thenReturn(100);
        when(locationTagRepository.findOrCreateTag("ghost_town")).thenReturn(101);
        when(sourceHistoryLegalRepository.findOrCreateSource(anyString(), anyString(), anyString(), anyString()))
                .thenReturn(200);

        ImportDtos.ImportResultResponse liveRes = service.importFromWikidata(liveReq, admin);
        assertThat(liveRes.dryRun()).isFalse();
        assertThat(liveRes.importedCount()).isEqualTo(1);
        assertThat(liveRes.skippedDuplicateCount()).isEqualTo(1);
        verify(locationTagRepository).attachTagToPlace(42, 100);
        verify(locationTagRepository).attachTagToPlace(42, 101);
        verify(sourceHistoryLegalRepository).insertHistoricalRecord(eq(42), eq(200), anyString(), any(), anyString());
        verify(mediaRepository).insertMedia(eq(42), eq(1), eq("photo"), eq(fresh.imageUrl()), eq(null), anyString());
    }
}
