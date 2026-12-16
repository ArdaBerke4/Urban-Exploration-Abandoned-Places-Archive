package com.urbexarchive.service;

import com.urbexarchive.dto.LocationTagDtos;
import com.urbexarchive.dto.PlaceDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.LocationTagRepository;
import com.urbexarchive.repository.PlaceRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Year;
import java.util.List;
import java.util.Set;

@Service
public class PlaceService {

    /**
     * Phase 1 Privacy & Safety NFR: sensitive/protected places show approximate coordinates
     * to unauthenticated guests, and exact coordinates to authenticated users.
     */
    private static final Set<String> SENSITIVE_LEGAL_CATEGORIES = Set.of(
            "protected_heritage",
            "restricted_military"
    );

    private final PlaceRepository placeRepository;
    private final LocationTagRepository locationTagRepository;

    public PlaceService(PlaceRepository placeRepository, LocationTagRepository locationTagRepository) {
        this.placeRepository = placeRepository;
        this.locationTagRepository = locationTagRepository;
    }

    /**
     * Transaction T2: Find-or-create LOCATION, insert PLACE, and attach PLACE_TAG rows atomically.
     */
    @Transactional
    public PlaceDtos.PlaceDetailResponse createPlace(PlaceDtos.CreatePlaceRequest request) {
        validateYears(request.constructionYear(), request.abandonmentYear());
        Integer locationId = resolveLocationId(request.locationId(), request.location());

        Integer placeId = placeRepository.insertPlace(
                locationId,
                request.name(),
                request.description(),
                request.constructionYear(),
                request.abandonmentYear(),
                request.latitude(),
                request.longitude()
        );

        attachTagsInternal(placeId, request.tagIds(), request.tagNames());
        return getPlaceDetail(placeId, true);
    }

    @Transactional
    public PlaceDtos.PlaceDetailResponse updatePlace(Integer placeId, PlaceDtos.UpdatePlaceRequest request) {
        validateYears(request.constructionYear(), request.abandonmentYear());
        Integer locationId = resolveLocationId(request.locationId(), request.location());

        int updated = placeRepository.updatePlace(
                placeId,
                locationId,
                request.name(),
                request.description(),
                request.constructionYear(),
                request.abandonmentYear(),
                request.latitude(),
                request.longitude()
        );
        if (updated == 0) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        return getPlaceDetail(placeId, true);
    }

    /**
     * Transaction T10 / C-15: Deactivate (soft delete) a place without removing historical data.
     */
    @Transactional
    public void deactivatePlace(Integer placeId) {
        int updated = placeRepository.softDeletePlace(placeId);
        if (updated == 0) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
    }

    @Transactional
    public List<LocationTagDtos.TagResponse> attachTags(Integer placeId, PlaceDtos.AttachTagsRequest request) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        attachTagsInternal(placeId, request.tagIds(), request.tagNames());
        return locationTagRepository.findTagsByPlaceId(placeId);
    }

    @Transactional
    public void detachTag(Integer placeId, Integer tagId) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        int deleted = locationTagRepository.detachTagFromPlace(placeId, tagId);
        if (deleted == 0) {
            throw ApiException.notFound("Tag is not attached to this place");
        }
    }

    @Transactional(readOnly = true)
    public PlaceDtos.PlaceDetailResponse getPlaceDetail(Integer placeId, boolean isAuthenticated) {
        PlaceRepository.PlaceRow row = placeRepository.findDetailById(placeId, false)
                .orElseThrow(() -> ApiException.notFound("Place not found: " + placeId));
        List<LocationTagDtos.TagResponse> tags = locationTagRepository.findTagsByPlaceId(placeId);

        boolean approximate = shouldApproximateCoordinates(row.currentLegalCategory(), isAuthenticated);
        BigDecimal lat = approximate ? roundCoordinate(row.latitude()) : row.latitude();
        BigDecimal lon = approximate ? roundCoordinate(row.longitude()) : row.longitude();

        return new PlaceDtos.PlaceDetailResponse(
                row.placeId(),
                row.name(),
                row.description(),
                row.constructionYear(),
                row.abandonmentYear(),
                lat,
                lon,
                approximate,
                row.isActive(),
                new LocationTagDtos.LocationResponse(row.locationId(), row.country(), row.city(), row.district()),
                tags,
                row.currentLegalCategory(),
                row.currentLegalAuthority(),
                row.activeHazardCount(),
                row.maxHazardSeverityRank(),
                row.explorationCount(),
                row.mediaCount(),
                row.activeProjectCount()
        );
    }

    @Transactional(readOnly = true)
    public PlaceDtos.PagedResponse<PlaceDtos.PlaceSummaryResponse> searchPlaces(
            PlaceRepository.PlaceSearchFilter filter,
            boolean isAuthenticated
    ) {
        int safePage = Math.max(0, filter.page());
        int safeSize = Math.min(Math.max(1, filter.size()), 100);
        PlaceRepository.PlaceSearchFilter normalized = new PlaceRepository.PlaceSearchFilter(
                filter.name(), filter.country(), filter.city(), filter.tag(),
                filter.minConstructionYear(), filter.maxConstructionYear(),
                filter.minAbandonmentYear(), filter.maxAbandonmentYear(),
                filter.hazardSeverity(), filter.hasOpenHazards(),
                filter.legalCategory(), filter.projectStatus(),
                safePage, safeSize
        );

        List<PlaceDtos.PlaceSummaryResponse> items = placeRepository.searchPlaces(normalized).stream()
                .map(row -> toSummaryResponse(row, isAuthenticated))
                .toList();
        long total = placeRepository.countPlaces(normalized);
        int totalPages = (int) Math.ceil((double) total / safeSize);

        return new PlaceDtos.PagedResponse<>(items, safePage, safeSize, total, totalPages);
    }

    @Transactional(readOnly = true)
    public List<PlaceDtos.PlaceSummaryResponse> findNearbyPlaces(
            double lat,
            double lon,
            double radiusKm,
            boolean isAuthenticated
    ) {
        if (lat < -90.0 || lat > 90.0 || lon < -180.0 || lon > 180.0) {
            throw ApiException.badRequest("Latitude must be in [-90, 90] and longitude in [-180, 180]");
        }
        if (radiusKm <= 0.0 || radiusKm > 500.0) {
            throw ApiException.badRequest("radiusKm must be between 0 and 500");
        }
        return placeRepository.findNearbyPlaces(lat, lon, radiusKm).stream()
                .map(row -> toSummaryResponse(row, isAuthenticated))
                .toList();
    }

    private PlaceDtos.PlaceSummaryResponse toSummaryResponse(PlaceRepository.PlaceRow row, boolean isAuthenticated) {
        boolean approximate = shouldApproximateCoordinates(row.currentLegalCategory(), isAuthenticated);
        BigDecimal lat = approximate ? roundCoordinate(row.latitude()) : row.latitude();
        BigDecimal lon = approximate ? roundCoordinate(row.longitude()) : row.longitude();
        List<String> tagNames = locationTagRepository.findTagsByPlaceId(row.placeId()).stream()
                .map(LocationTagDtos.TagResponse::tagName)
                .toList();

        return new PlaceDtos.PlaceSummaryResponse(
                row.placeId(),
                row.name(),
                row.country(),
                row.city(),
                row.district(),
                row.constructionYear(),
                row.abandonmentYear(),
                lat,
                lon,
                approximate,
                row.explorationCount(),
                row.mediaCount(),
                row.activeProjectCount(),
                row.currentLegalCategory(),
                row.activeHazardCount(),
                row.maxHazardSeverityRank(),
                row.distanceKm(),
                tagNames
        );
    }

    private boolean shouldApproximateCoordinates(String legalCategory, boolean isAuthenticated) {
        return !isAuthenticated
                && legalCategory != null
                && SENSITIVE_LEGAL_CATEGORIES.contains(legalCategory);
    }

    private BigDecimal roundCoordinate(BigDecimal coord) {
        return coord != null ? coord.setScale(2, RoundingMode.HALF_UP) : null;
    }

    private void validateYears(Integer constructionYear, Integer abandonmentYear) {
        int currentYear = Year.now().getValue();
        if (constructionYear != null && constructionYear > currentYear) {
            throw ApiException.badRequest("constructionYear cannot be in the future (C-5)");
        }
        if (abandonmentYear != null && abandonmentYear > currentYear) {
            throw ApiException.badRequest("abandonmentYear cannot be in the future (C-5)");
        }
        if (constructionYear != null && abandonmentYear != null && abandonmentYear < constructionYear) {
            throw ApiException.badRequest("abandonmentYear cannot be earlier than constructionYear (C-5)");
        }
    }

    private Integer resolveLocationId(Integer locationId, LocationTagDtos.LocationRequest locationReq) {
        if (locationId != null) {
            return locationTagRepository.findLocationById(locationId)
                    .map(LocationTagDtos.LocationResponse::locationId)
                    .orElseThrow(() -> ApiException.notFound("Location not found: " + locationId));
        }
        if (locationReq != null) {
            return locationTagRepository.findOrCreateLocation(
                    locationReq.country(), locationReq.city(), locationReq.district());
        }
        throw ApiException.badRequest("Either locationId or location details must be provided (C-6)");
    }

    private void attachTagsInternal(Integer placeId, List<Integer> tagIds, List<String> tagNames) {
        if (tagIds != null) {
            for (Integer tagId : tagIds) {
                if (tagId != null) {
                    locationTagRepository.findTagById(tagId)
                            .orElseThrow(() -> ApiException.notFound("Tag not found: " + tagId));
                    locationTagRepository.attachTagToPlace(placeId, tagId);
                }
            }
        }
        if (tagNames != null) {
            for (String tagName : tagNames) {
                if (tagName != null && !tagName.isBlank()) {
                    Integer tagId = locationTagRepository.findOrCreateTag(tagName);
                    locationTagRepository.attachTagToPlace(placeId, tagId);
                }
            }
        }
    }
}
