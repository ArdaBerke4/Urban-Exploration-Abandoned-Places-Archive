package com.urbexarchive.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.Pattern;

import java.time.LocalDate;
import java.time.LocalDateTime;

public final class AssessmentHazardDtos {

    private AssessmentHazardDtos() {}

    public record CreateAssessmentRequest(
            @PastOrPresent(message = "assessmentDate cannot be in the future (C-8)")
            LocalDate assessmentDate,

            @NotBlank(message = "structuralCondition is required")
            @Pattern(
                    regexp = "^(intact|good|fair|poor|ruined|demolished)$",
                    message = "Invalid structuralCondition"
            )
            String structuralCondition,

            @NotBlank(message = "damageLevel is required")
            @Pattern(regexp = "^(low|medium|high|critical)$", message = "Invalid damageLevel (C-9)")
            String damageLevel,

            String notes
    ) {}

    public record AssessmentResponse(
            Integer assessmentId,
            Integer placeId,
            Integer assessedBy,
            String assessedByUsername,
            LocalDate assessmentDate,
            String structuralCondition,
            String damageLevel,
            String notes
    ) {}

    public record CreateHazardReportRequest(
            @PastOrPresent(message = "reportDate cannot be in the future (C-8)")
            LocalDate reportDate,

            @NotBlank(message = "hazardType is required")
            @Pattern(
                    regexp = "^(structural|asbestos|chemical|flooding|fire|electrical|fall|security|animal|other)$",
                    message = "Invalid hazardType"
            )
            String hazardType,

            @NotBlank(message = "severity is required")
            @Pattern(regexp = "^(low|medium|high|critical)$", message = "Invalid severity (C-9)")
            String severity,

            @NotBlank(message = "description is required")
            String description
    ) {}

    public record ReviewHazardReportRequest(
            @NotBlank(message = "reportStatus is required")
            @Pattern(
                    regexp = "^(under_review|confirmed|resolved|rejected)$",
                    message = "Moderator review status must be under_review, confirmed, resolved, or rejected (C-10)"
            )
            String reportStatus
    ) {}

    public record HazardReportResponse(
            Integer hazardId,
            Integer placeId,
            String placeName,
            Integer reportedBy,
            String reportedByUsername,
            Integer reviewedBy,
            String reviewedByUsername,
            LocalDate reportDate,
            String hazardType,
            String severity,
            String description,
            String reportStatus,
            LocalDateTime reviewedAt
    ) {}
}
