package com.urbexarchive.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.util.List;

public final class RestorationDtos {

    private RestorationDtos() {}

    public record OrganizationRequest(
            @NotBlank(message = "organizationName is required")
            @Size(max = 150)
            String organizationName,

            @NotBlank(message = "organizationType is required")
            @Pattern(
                    regexp = "^(ngo|municipality|foundation|government|volunteer_group|company|other)$",
                    message = "Invalid organizationType"
            )
            String organizationType,

            @Email(message = "contactEmail must be a valid email address")
            @Size(max = 254)
            String contactEmail
    ) {}

    public record OrganizationResponse(
            Integer organizationId,
            String organizationName,
            String organizationType,
            String contactEmail
    ) {}

    public record CreateActivityRequest(
            @NotNull(message = "activityDate is required")
            LocalDate activityDate,

            @NotBlank(message = "activityType is required")
            @Pattern(
                    regexp = "^(cleaning|structural_repair|roof_repair|facade_restoration|documentation|survey|landscaping|other)$",
                    message = "Invalid activityType"
            )
            String activityType,

            String description
    ) {}

    public record ActivityResponse(
            Integer activityId,
            Integer projectId,
            LocalDate activityDate,
            String activityType,
            String description
    ) {}

    public record CreateRestorationProjectRequest(
            // Optional for Organization Representatives (defaults to their own org for C-17)
            Integer organizationId,

            @Valid
            OrganizationRequest organization,

            @NotBlank(message = "projectName is required")
            @Size(max = 150)
            String projectName,

            @NotNull(message = "startDate is required")
            LocalDate startDate,

            LocalDate endDate,

            @Pattern(
                    regexp = "^(planned|active|completed|cancelled)$",
                    message = "projectStatus must be planned, active, completed, or cancelled (C-12)"
            )
            String projectStatus,

            @Valid
            CreateActivityRequest initialActivity
    ) {}

    public record UpdateRestorationProjectRequest(
            @Size(max = 150)
            String projectName,

            LocalDate startDate,

            LocalDate endDate,

            @Pattern(
                    regexp = "^(planned|active|completed|cancelled)$",
                    message = "projectStatus must be planned, active, completed, or cancelled (C-12)"
            )
            String projectStatus
    ) {}

    public record RestorationProjectResponse(
            Integer projectId,
            Integer placeId,
            String placeName,
            Integer organizationId,
            String organizationName,
            String projectName,
            LocalDate startDate,
            LocalDate endDate,
            String projectStatus,
            List<ActivityResponse> activities
    ) {}
}
