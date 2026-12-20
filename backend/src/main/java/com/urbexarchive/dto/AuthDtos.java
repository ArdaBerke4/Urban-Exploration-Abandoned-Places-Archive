package com.urbexarchive.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.time.LocalDateTime;
import java.util.Set;

public final class AuthDtos {

    private AuthDtos() {}

    public record RegisterRequest(
            @NotBlank(message = "Username is required")
            @Size(min = 3, max = 30, message = "Username must be between 3 and 30 characters")
            @Pattern(regexp = "^[A-Za-z0-9_.-]+$", message = "Username may only contain letters, digits, _, ., and -")
            String username,

            @NotBlank(message = "Email is required")
            @Email(message = "Email must be valid")
            @Size(max = 254, message = "Email must be at most 254 characters")
            String email,

            @NotBlank(message = "Password is required")
            @Size(min = 8, max = 128, message = "Password must be between 8 and 128 characters")
            @Pattern(
                    regexp = "^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d)(?=.*[^A-Za-z\\d]).+$",
                    message = "Password must include uppercase, lowercase, digit, and special character"
            )
            String password
    ) {}

    public record LoginRequest(
            @NotBlank(message = "Username or email is required")
            @Size(max = 254)
            String usernameOrEmail,

            @NotBlank(message = "Password is required")
            @Size(max = 128)
            String password
    ) {}

    public record UserProfileResponse(
            Integer userId,
            String username,
            String email,
            Integer organizationId,
            LocalDateTime registrationDate,
            Set<String> roles
    ) {}

    public record AuthResponse(
            String accessToken,
            String tokenType,
            long expiresInMs,
            UserProfileResponse user
    ) {}
}
