package com.urbexarchive.service.importer;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public record ExternalPlaceCandidate(
        String externalId,
        String name,
        String description,
        String country,
        String city,
        String district,
        BigDecimal latitude,
        BigDecimal longitude,
        Integer constructionYear,
        Integer abandonmentYear,
        List<String> tags,
        String sourceType,
        String sourceTitle,
        String sourcePublisher,
        String sourceUrl,
        String historicalEventTitle,
        LocalDate historicalEventDate,
        String historicalEventDetails,
        String imageUrl,
        String imageCaption
) {}
