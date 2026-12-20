package com.urbexarchive.dto;

import java.time.LocalDateTime;
import java.util.List;

public final class ReportDtos {

    private ReportDtos() {}

    public record CityCountItem(
            String country,
            String city,
            long placeCount
    ) {}

    public record MostExploredPlaceItem(
            Integer placeId,
            String name,
            String city,
            long explorationCount,
            long mediaCount
    ) {}

    public record OpenHazardPlaceItem(
            Integer placeId,
            String placeName,
            long activeHazardCount,
            int maxSeverityRank
    ) {}

    public record ActiveRestorationPlaceItem(
            Integer placeId,
            String name,
            String city,
            long activeProjectCount
    ) {}

    public record SummaryReportResponse(
            long totalActivePlaces,
            long totalExplorations,
            long totalMediaItems,
            long totalOpenHazards,
            long totalActiveRestorationProjects,
            List<MostExploredPlaceItem> mostExploredPlaces,
            List<OpenHazardPlaceItem> placesWithOpenHazards,
            List<ActiveRestorationPlaceItem> placesWithActiveRestorations,
            List<CityCountItem> placesPerCity
    ) {}

    public record QueryLogEntry(
            Long logId,
            String sqlQuery,
            LocalDateTime executedAt
    ) {}
}
