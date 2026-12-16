package com.urbexarchive.service;

import com.urbexarchive.dto.HistoryLegalDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.repository.SourceHistoryLegalRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class HistoryLegalService {

    private final SourceHistoryLegalRepository repository;
    private final PlaceRepository placeRepository;

    public HistoryLegalService(SourceHistoryLegalRepository repository, PlaceRepository placeRepository) {
        this.repository = repository;
        this.placeRepository = placeRepository;
    }

    @Transactional(readOnly = true)
    public List<HistoryLegalDtos.SourceResponse> listSources() {
        return repository.findAllSources();
    }

    @Transactional
    public HistoryLegalDtos.SourceResponse createSource(HistoryLegalDtos.SourceRequest request) {
        Integer id = repository.insertSource(
                request.sourceType(), request.title(), request.publisher(), request.sourceUrl());
        return repository.findSourceById(id).orElseThrow();
    }

    @Transactional
    public HistoryLegalDtos.SourceResponse updateSource(Integer sourceId, HistoryLegalDtos.SourceRequest request) {
        int updated = repository.updateSource(
                sourceId, request.sourceType(), request.title(), request.publisher(), request.sourceUrl());
        if (updated == 0) {
            throw ApiException.notFound("Source not found: " + sourceId);
        }
        return repository.findSourceById(sourceId).orElseThrow();
    }

    @Transactional(readOnly = true)
    public List<HistoryLegalDtos.HistoricalRecordResponse> listHistory(Integer placeId) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        return repository.findHistoryByPlaceId(placeId);
    }

    /**
     * Transaction T4: Find or insert SOURCE, then insert HISTORICAL_RECORD atomically (C-14).
     */
    @Transactional
    public HistoryLegalDtos.HistoricalRecordResponse addHistoricalRecord(
            Integer placeId,
            HistoryLegalDtos.CreateHistoricalRecordRequest request
    ) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        Integer sourceId = resolveSourceId(request.sourceId(), request.source());
        Integer recordId = repository.insertHistoricalRecord(
                placeId, sourceId, request.eventTitle(), request.eventDate(), request.details());
        return repository.findHistoryById(recordId).orElseThrow();
    }

    @Transactional(readOnly = true)
    public HistoryLegalDtos.PlaceLegalStatusHistoryResponse getLegalStatuses(Integer placeId) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        HistoryLegalDtos.LegalStatusResponse current = repository.findCurrentLegalStatusByPlaceId(placeId).orElse(null);
        List<HistoryLegalDtos.LegalStatusResponse> history = repository.findLegalStatusHistoryByPlaceId(placeId);
        return new HistoryLegalDtos.PlaceLegalStatusHistoryResponse(current, history);
    }

    /**
     * Transaction T5: Find or insert SOURCE, then insert LEGAL_STATUS atomically (C-11, C-14, C-16).
     */
    @Transactional
    public HistoryLegalDtos.LegalStatusResponse addLegalStatus(
            Integer placeId,
            HistoryLegalDtos.CreateLegalStatusRequest request
    ) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        if (request.validUntil() != null && request.validUntil().isBefore(request.validFrom())) {
            throw ApiException.badRequest("validUntil cannot be earlier than validFrom (C-11)");
        }
        Integer sourceId = resolveSourceId(request.sourceId(), request.source());
        Integer id = repository.insertLegalStatus(
                placeId,
                sourceId,
                request.legalCategory(),
                request.authority(),
                request.validFrom(),
                request.validUntil()
        );
        return repository.findLegalStatusById(id).orElseThrow();
    }

    private Integer resolveSourceId(Integer sourceId, HistoryLegalDtos.SourceRequest sourceReq) {
        if (sourceId != null) {
            return repository.findSourceById(sourceId)
                    .map(HistoryLegalDtos.SourceResponse::sourceId)
                    .orElseThrow(() -> ApiException.notFound("Source not found: " + sourceId));
        }
        if (sourceReq != null) {
            return repository.insertSource(
                    sourceReq.sourceType(), sourceReq.title(), sourceReq.publisher(), sourceReq.sourceUrl());
        }
        throw ApiException.badRequest("Either sourceId or new source details must be provided (C-14)");
    }
}
