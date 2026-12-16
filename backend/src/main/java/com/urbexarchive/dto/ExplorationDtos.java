package com.urbexarchive.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.Pattern;

import java.time.LocalDate;
import java.util.List;

public final class ExplorationDtos {

    private ExplorationDtos() {}

    public record CreateExplorationRequest(
            @NotNull(message = "explorationDate is required")
            @PastOrPresent(message = "explorationDate cannot be in the future (C-8)")
            LocalDate explorationDate,

            @NotBlank(message = "purpose is required")
            @Pattern(
                    regexp = "^(photography|documentation|research|recreation|survey|other)$",
                    message = "purpose must be one of photography, documentation, research, recreation, survey, other"
            )
            String purpose,

            String notes,

            // Optional additional participant userIds (leader is auto-included by DB trigger C-7)
            List<Integer> participantUserIds
    ) {}

    public record AddParticipantRequest(
            @NotNull(message = "userId is required")
            Integer userId
    ) {}

    public record ParticipantSummary(
            Integer userId,
            String username
    ) {}

    public record ExplorationResponse(
            Integer explorationId,
            Integer placeId,
            String placeName,
            Integer leaderId,
            String leaderUsername,
            LocalDate explorationDate,
            String purpose,
            String notes,
            List<ParticipantSummary> participants
    ) {}
}
