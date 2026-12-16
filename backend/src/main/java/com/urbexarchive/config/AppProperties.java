package com.urbexarchive.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

import java.util.List;

@ConfigurationProperties(prefix = "app")
public record AppProperties(
        Jwt jwt,
        Cors cors,
        Media media,
        RateLimit rateLimit,
        QueryLogging queryLogging
) {
    public record Jwt(
            String secret,
            long expirationMs,
            String issuer
    ) {}

    public record Cors(
            List<String> allowedOrigins
    ) {}

    public record Media(
            String uploadDir,
            long maxPhotoBytes,
            long maxVideoBytes
    ) {}

    public record RateLimit(
            int authRequestsPerMinute
    ) {}

    public record QueryLogging(
            boolean enabled
    ) {}
}
