package com.urbexarchive.service;

import com.urbexarchive.dto.ImportDtos;
import com.urbexarchive.repository.LocationTagRepository;
import com.urbexarchive.repository.MediaRepository;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.repository.SourceHistoryLegalRepository;
import com.urbexarchive.security.UserPrincipal;
import com.urbexarchive.service.importer.ExternalPlaceCandidate;
import com.urbexarchive.service.importer.OverpassPlaceClient;
import com.urbexarchive.service.importer.WikidataPlaceClient;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.Year;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;

@Service
public class PlaceImportService {

    private static final BigDecimal MIN_LAT = new BigDecimal("-90");
    private static final BigDecimal MAX_LAT = new BigDecimal("90");
    private static final BigDecimal MIN_LON = new BigDecimal("-180");
    private static final BigDecimal MAX_LON = new BigDecimal("180");

    private final OverpassPlaceClient overpassClient;
    private final WikidataPlaceClient wikidataClient;
    private final PlaceImportPersistence persistence;

    public PlaceImportService(
            OverpassPlaceClient overpassClient,
            WikidataPlaceClient wikidataClient,
            PlaceImportPersistence persistence
    ) {
        this.overpassClient = overpassClient;
        this.wikidataClient = wikidataClient;
        this.persistence = persistence;
    }

    public ImportDtos.ImportResultResponse importFromOverpass(
            ImportDtos.OverpassImportRequest request,
            UserPrincipal actor
    ) {
        List<ExternalPlaceCandidate> candidates = overpassClient.fetchPlaces(request);
        return persistence.processCandidates(
                "OVERPASS_OSM",
                candidates,
                request.resolvedDryRun(),
                false,
                actor
        );
    }

    public ImportDtos.ImportResultResponse importFromWikidata(
            ImportDtos.WikidataImportRequest request,
            UserPrincipal actor
    ) {
        List<ExternalPlaceCandidate> candidates = wikidataClient.fetchPlaces(request);
        return persistence.processCandidates(
                "WIKIDATA",
                candidates,
                request.resolvedDryRun(),
                request.resolvedIncludeMedia(),
                actor
        );
    }

    @Service
    public static class PlaceImportPersistence {

        private final PlaceRepository placeRepository;
        private final LocationTagRepository locationTagRepository;
        private final SourceHistoryLegalRepository sourceHistoryLegalRepository;
        private final MediaRepository mediaRepository;

        public PlaceImportPersistence(
                PlaceRepository placeRepository,
                LocationTagRepository locationTagRepository,
                SourceHistoryLegalRepository sourceHistoryLegalRepository,
                MediaRepository mediaRepository
        ) {
            this.placeRepository = placeRepository;
            this.locationTagRepository = locationTagRepository;
            this.sourceHistoryLegalRepository = sourceHistoryLegalRepository;
            this.mediaRepository = mediaRepository;
        }

        @Transactional
        public ImportDtos.ImportResultResponse processCandidates(
                String provider,
                List<ExternalPlaceCandidate> candidates,
                boolean dryRun,
                boolean includeMedia,
                UserPrincipal actor
        ) {
            List<ImportDtos.ImportedPlaceSummary> items = new ArrayList<>();
            int importedCount = 0;
            int skippedDuplicateCount = 0;
            int skippedInvalidCount = 0;
            int currentYear = Year.now().getValue();

            for (ExternalPlaceCandidate c : candidates) {
                if (!isValidCandidate(c, currentYear)) {
                    skippedInvalidCount++;
                    continue;
                }

                Optional<Integer> existingId = placeRepository.findExistingPlaceId(
                        c.name(), c.latitude(), c.longitude());
                if (existingId.isPresent()) {
                    skippedDuplicateCount++;
                    items.add(toSummary(existingId.get(), c, "SKIPPED_DUPLICATE"));
                    continue;
                }

                if (dryRun) {
                    items.add(toSummary(null, c, "PREVIEW"));
                    continue;
                }

                Integer locationId = locationTagRepository.findOrCreateLocation(
                        c.country(), c.city(), c.district());

                Integer placeId = placeRepository.insertPlace(
                        locationId,
                        c.name(),
                        c.description(),
                        c.constructionYear(),
                        c.abandonmentYear(),
                        c.latitude(),
                        c.longitude()
                );

                if (c.tags() != null) {
                    for (String tagName : c.tags()) {
                        if (tagName != null && !tagName.isBlank()) {
                            Integer tagId = locationTagRepository.findOrCreateTag(tagName);
                            locationTagRepository.attachTagToPlace(placeId, tagId);
                        }
                    }
                }

                if (c.sourceTitle() != null && !c.sourceTitle().isBlank()) {
                    Integer sourceId = sourceHistoryLegalRepository.findOrCreateSource(
                            c.sourceType() != null ? c.sourceType() : "website",
                            c.sourceTitle(),
                            c.sourcePublisher(),
                            c.sourceUrl()
                    );
                    if (c.historicalEventTitle() != null && !c.historicalEventTitle().isBlank()) {
                        sourceHistoryLegalRepository.insertHistoricalRecord(
                                placeId,
                                sourceId,
                                c.historicalEventTitle(),
                                c.historicalEventDate(),
                                c.historicalEventDetails()
                        );
                    }
                }

                if (includeMedia
                        && actor != null
                        && c.imageUrl() != null
                        && !c.imageUrl().isBlank()) {
                    mediaRepository.insertMedia(
                            placeId,
                            actor.getUserId(),
                            "photo",
                            c.imageUrl(),
                            null,
                            c.imageCaption()
                    );
                }

                importedCount++;
                items.add(toSummary(placeId, c, "IMPORTED"));
            }

            return new ImportDtos.ImportResultResponse(
                    provider,
                    dryRun,
                    candidates.size(),
                    importedCount,
                    skippedDuplicateCount,
                    skippedInvalidCount,
                    items
            );
        }

        private boolean isValidCandidate(ExternalPlaceCandidate c, int currentYear) {
            if (c == null || c.name() == null || c.name().isBlank()) {
                return false;
            }
            if (c.country() == null || c.country().isBlank()
                    || c.city() == null || c.city().isBlank()
                    || c.district() == null || c.district().isBlank()) {
                return false;
            }
            if (c.latitude() == null || c.longitude() == null) {
                return false;
            }
            if (c.latitude().compareTo(MIN_LAT) < 0 || c.latitude().compareTo(MAX_LAT) > 0
                    || c.longitude().compareTo(MIN_LON) < 0 || c.longitude().compareTo(MAX_LON) > 0) {
                return false;
            }
            if (c.constructionYear() != null && c.constructionYear() > currentYear) {
                return false;
            }
            if (c.abandonmentYear() != null && c.abandonmentYear() > currentYear) {
                return false;
            }
            if (c.constructionYear() != null && c.abandonmentYear() != null
                    && c.abandonmentYear() < c.constructionYear()) {
                return false;
            }
            return true;
        }

        private ImportDtos.ImportedPlaceSummary toSummary(
                Integer placeId,
                ExternalPlaceCandidate c,
                String status
        ) {
            return new ImportDtos.ImportedPlaceSummary(
                    placeId,
                    c.externalId(),
                    c.name(),
                    c.country(),
                    c.city(),
                    c.district(),
                    c.latitude(),
                    c.longitude(),
                    c.constructionYear(),
                    c.abandonmentYear(),
                    c.tags() != null ? c.tags() : List.of(),
                    c.sourceUrl(),
                    status
            );
        }
    }
}
