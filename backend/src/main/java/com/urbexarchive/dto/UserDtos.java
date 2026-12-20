package com.urbexarchive.dto;

import jakarta.validation.constraints.NotNull;

import java.time.LocalDateTime;
import java.util.Set;

public final class UserDtos {

    private UserDtos() {}

    public record RoleResponse(
            Integer roleId,
            String roleName,
            String description
    ) {}

    public record UserSummaryResponse(
            Integer userId,
            String username,
            String email,
            Integer organizationId,
            String organizationName,
            LocalDateTime registrationDate,
            Set<String> roles
    ) {}

    public record AssignRoleRequest(
            @NotNull(message = "roleId is required")
            Integer roleId
    ) {}

    public record UpdateUserOrganizationRequest(
            Integer organizationId
    ) {}
}
