package com.urbexarchive.dto;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.util.List;

public final class ImportDtos {

    private ImportDtos() {}

    public record OverpassImportRequest(
            @Pattern(regexp = "^[A-Za-z]{2}$", message = "countryCode must be a 2-letter ISO-3166-1 code (e.g. TR)")
            String countryCode,

            @Size(max = 60, message = "countryName must be at most 60 characters")
            String countryName,

            @Size(max = 60, message = "city must be at most 60 characters")
            String city,

            @DecimalMin(value = "-90.0", message = "minLat must be >= -90")
            @DecimalMax(value = "90.0", message = "minLat must be <= 90")
            BigDecimal minLat,

            @DecimalMin(value = "-180.0", message = "minLon must be >= -180")
            @DecimalMax(value = "180.0", message = "minLon must be <= 180")
            BigDecimal minLon,

            @DecimalMin(value = "-90.0", message = "maxLat must be >= -90")
            @DecimalMax(value = "90.0", message = "maxLat must be <= 90")
            BigDecimal maxLat,

            @DecimalMin(value = "-180.0", message = "maxLon must be >= -180")
            @DecimalMax(value = "180.0", message = "maxLon must be <= 180")
            BigDecimal maxLon,

            @Min(value = 1, message = "limit must be between 1 and 200")
            @Max(value = 200, message = "limit must be between 1 and 200")
            Integer limit,

            Boolean dryRun
    ) {
        public boolean hasBoundingBox() {
            return minLat != null && minLon != null && maxLat != null && maxLon != null;
        }

        public boolean hasPartialBoundingBox() {
            int count = (minLat != null ? 1 : 0)
                    + (minLon != null ? 1 : 0)
                    + (maxLat != null ? 1 : 0)
                    + (maxLon != null ? 1 : 0);
            return count > 0 && count < 4;
        }

        public int resolvedLimit() {
            return limit != null ? limit : 25;
        }

        public boolean resolvedDryRun() {
            return Boolean.TRUE.equals(dryRun);
        }
    }

    public record WikidataImportRequest(
            @Pattern(regexp = "^[A-Za-z]{2}$", message = "countryCode must be a 2-letter ISO-3166-1 code (e.g. TR)")
            String countryCode,

            @Size(max = 60, message = "countryName must be at most 60 characters")
            String countryName,

            @Min(value = 1, message = "limit must be between 1 and 200")
            @Max(value = 200, message = "limit must be between 1 and 200")
            Integer limit,

            Boolean includeMedia,

            Boolean dryRun
    ) {
        public int resolvedLimit() {
            return limit != null ? limit : 25;
        }

        public boolean resolvedIncludeMedia() {
            return includeMedia == null || includeMedia;
        }

        public boolean resolvedDryRun() {
            return Boolean.TRUE.equals(dryRun);
        }
    }

    public record ImportedPlaceSummary(
            Integer placeId,
            String externalId,
            String name,
            String country,
            String city,
            String district,
            BigDecimal latitude,
            BigDecimal longitude,
            Integer constructionYear,
            Integer abandonmentYear,
            List<String> tags,
            String sourceUrl,
            String status
    ) {}

    public record ImportResultResponse(
            String provider,
            boolean dryRun,
            int fetchedCount,
            int importedCount,
            int skippedDuplicateCount,
            int skippedInvalidCount,
            List<ImportedPlaceSummary> items
    ) {}
}
