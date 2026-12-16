package com.urbexarchive.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.util.List;

public final class HistoryLegalDtos {

    private HistoryLegalDtos() {}

    public record SourceRequest(
            @NotBlank(message = "sourceType is required")
            @Pattern(
                    regexp = "^(book|article|archive|website|official_document|newspaper|other)$",
                    message = "Invalid sourceType"
            )
            String sourceType,

            @NotBlank(message = "title is required")
            @Size(max = 200)
            String title,

            @Size(max = 150)
            String publisher,

            @Size(max = 500)
            String sourceUrl
    ) {}

    public record SourceResponse(
            Integer sourceId,
            String sourceType,
            String title,
            String publisher,
            String sourceUrl
    ) {}

    public record CreateHistoricalRecordRequest(
            @NotBlank(message = "eventTitle is required")
            @Size(max = 200)
            String eventTitle,

            LocalDate eventDate,

            String details,

            // Either supply existing sourceId OR create new source atomically (T4, C-14)
            Integer sourceId,

            @Valid
            SourceRequest source
    ) {}

    public record HistoricalRecordResponse(
            Integer recordId,
            Integer placeId,
            String eventTitle,
            LocalDate eventDate,
            String details,
            SourceResponse source
    ) {}

    public record CreateLegalStatusRequest(
            @NotBlank(message = "legalCategory is required")
            @Pattern(
                    regexp = "^(private_property|public_property|protected_heritage|scheduled_for_demolition|under_restoration|restricted_military|unknown)$",
                    message = "Invalid legalCategory"
            )
            String legalCategory,

            @NotBlank(message = "authority is required")
            @Size(max = 150)
            String authority,

            @NotNull(message = "validFrom is required")
            LocalDate validFrom,

            LocalDate validUntil,

            // Either supply existing sourceId OR create new source atomically (T5, C-14)
            Integer sourceId,

            @Valid
            SourceRequest source
    ) {}

    public record LegalStatusResponse(
            Integer legalStatusId,
            Integer placeId,
            String legalCategory,
            String authority,
            LocalDate validFrom,
            LocalDate validUntil,
            SourceResponse source
    ) {}

    public record PlaceLegalStatusHistoryResponse(
            LegalStatusResponse currentStatus,
            List<LegalStatusResponse> history
    ) {}
}
