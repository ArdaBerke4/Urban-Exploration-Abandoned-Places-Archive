package com.urbexarchive.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.util.List;

public final class PlaceDtos {

    private PlaceDtos() {}

    public record CreatePlaceRequest(
            @NotBlank(message = "Place name is required")
            @Size(max = 150, message = "Name must be at most 150 characters")
            String name,

            String description,

            Integer constructionYear,

            Integer abandonmentYear,

            @NotNull(message = "Latitude is required")
            @DecimalMin(value = "-90.0", message = "Latitude must be >= -90")
            @DecimalMax(value = "90.0", message = "Latitude must be <= 90")
            BigDecimal latitude,

            @NotNull(message = "Longitude is required")
            @DecimalMin(value = "-180.0", message = "Longitude must be >= -180")
            @DecimalMax(value = "180.0", message = "Longitude must be <= 180")
            BigDecimal longitude,

            // Either supply an existing locationId OR a new/reusable location object (T2)
            Integer locationId,

            @Valid
            LocationTagDtos.LocationRequest location,

            // Optional tags by ID or name (find-or-create)
            List<Integer> tagIds,
            List<@NotBlank @Size(max = 50) String> tagNames
    ) {}

    public record UpdatePlaceRequest(
            @NotBlank(message = "Place name is required")
            @Size(max = 150, message = "Name must be at most 150 characters")
            String name,

            String description,

            Integer constructionYear,

            Integer abandonmentYear,

            @NotNull(message = "Latitude is required")
            @DecimalMin(value = "-90.0", message = "Latitude must be >= -90")
            @DecimalMax(value = "90.0", message = "Latitude must be <= 90")
            BigDecimal latitude,

            @NotNull(message = "Longitude is required")
            @DecimalMin(value = "-180.0", message = "Longitude must be >= -180")
            @DecimalMax(value = "180.0", message = "Longitude must be <= 180")
            BigDecimal longitude,

            Integer locationId,

            @Valid
            LocationTagDtos.LocationRequest location
    ) {}

    public record AttachTagsRequest(
            List<Integer> tagIds,
            List<@NotBlank @Size(max = 50) String> tagNames
    ) {}

    public record PlaceSummaryResponse(
            Integer placeId,
            String name,
            String country,
            String city,
            String district,
            Integer constructionYear,
            Integer abandonmentYear,
            BigDecimal latitude,
            BigDecimal longitude,
            boolean coordinatesApproximate,
            long explorationCount,
            long mediaCount,
            long activeProjectCount,
            String currentLegalCategory,
            long activeHazardCount,
            int maxHazardSeverityRank,
            Double distanceKm,
            List<String> tags
    ) {}

    public record PlaceDetailResponse(
            Integer placeId,
            String name,
            String description,
            Integer constructionYear,
            Integer abandonmentYear,
            BigDecimal latitude,
            BigDecimal longitude,
            boolean coordinatesApproximate,
            boolean isActive,
            LocationTagDtos.LocationResponse location,
            List<LocationTagDtos.TagResponse> tags,
            String currentLegalCategory,
            String currentLegalAuthority,
            long activeHazardCount,
            int maxHazardSeverityRank,
            long explorationCount,
            long mediaCount,
            long activeProjectCount
    ) {}

    public record PagedResponse<T>(
            List<T> items,
            int page,
            int size,
            long totalElements,
            int totalPages
    ) {}
}
