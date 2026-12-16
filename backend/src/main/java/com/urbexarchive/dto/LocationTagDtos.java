package com.urbexarchive.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public final class LocationTagDtos {

    private LocationTagDtos() {}

    public record LocationRequest(
            @NotBlank(message = "Country is required")
            @Size(max = 60, message = "Country must be at most 60 characters")
            String country,

            @NotBlank(message = "City is required")
            @Size(max = 60, message = "City must be at most 60 characters")
            String city,

            @NotBlank(message = "District is required")
            @Size(max = 60, message = "District must be at most 60 characters")
            String district
    ) {}

    public record LocationResponse(
            Integer locationId,
            String country,
            String city,
            String district
    ) {}

    public record TagRequest(
            @NotBlank(message = "Tag name is required")
            @Size(min = 2, max = 50, message = "Tag name must be between 2 and 50 characters")
            String tagName
    ) {}

    public record TagResponse(
            Integer tagId,
            String tagName
    ) {}
}
