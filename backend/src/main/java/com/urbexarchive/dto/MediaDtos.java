package com.urbexarchive.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;

public final class MediaDtos {

    private MediaDtos() {}

    public record CreateMediaUrlRequest(
            @NotBlank(message = "mediaType is required")
            @Pattern(regexp = "^(photo|video)$", message = "mediaType must be 'photo' or 'video' (C-13)")
            String mediaType,

            @NotBlank(message = "fileUrl is required")
            @Size(max = 500, message = "fileUrl must be at most 500 characters")
            String fileUrl,

            @PastOrPresent(message = "captureDate cannot be in the future (C-8)")
            LocalDate captureDate,

            @Size(max = 300, message = "caption must be at most 300 characters")
            String caption
    ) {}

    public record MediaResponse(
            Integer mediaId,
            Integer placeId,
            Integer uploadedBy,
            String uploadedByUsername,
            String mediaType,
            String fileUrl,
            LocalDate captureDate,
            String caption
    ) {}
}
