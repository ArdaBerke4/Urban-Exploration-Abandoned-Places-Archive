package com.urbexarchive.controller;

import com.urbexarchive.dto.HistoryLegalDtos;
import com.urbexarchive.service.HistoryLegalService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
public class HistoryLegalController {

    private final HistoryLegalService service;

    public HistoryLegalController(HistoryLegalService service) {
        this.service = service;
    }

    @GetMapping("/sources")
    public ResponseEntity<List<HistoryLegalDtos.SourceResponse>> listSources() {
        return ResponseEntity.ok(service.listSources());
    }

    @PostMapping("/sources")
    @PreAuthorize("hasAnyRole('RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<HistoryLegalDtos.SourceResponse> createSource(
            @Valid @RequestBody HistoryLegalDtos.SourceRequest body
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.createSource(body));
    }

    @PutMapping("/sources/{sourceId}")
    @PreAuthorize("hasAnyRole('RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<HistoryLegalDtos.SourceResponse> updateSource(
            @PathVariable Integer sourceId,
            @Valid @RequestBody HistoryLegalDtos.SourceRequest body
    ) {
        return ResponseEntity.ok(service.updateSource(sourceId, body));
    }

    @GetMapping("/places/{placeId}/history")
    public ResponseEntity<List<HistoryLegalDtos.HistoricalRecordResponse>> listHistory(@PathVariable Integer placeId) {
        return ResponseEntity.ok(service.listHistory(placeId));
    }

    @PostMapping("/places/{placeId}/history")
    @PreAuthorize("hasAnyRole('RESEARCHER','ADMINISTRATOR')")
    public ResponseEntity<HistoryLegalDtos.HistoricalRecordResponse> addHistory(
            @PathVariable Integer placeId,
            @Valid @RequestBody HistoryLegalDtos.CreateHistoricalRecordRequest body
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.addHistoricalRecord(placeId, body));
    }

    @GetMapping("/places/{placeId}/legal-statuses")
    public ResponseEntity<HistoryLegalDtos.PlaceLegalStatusHistoryResponse> getLegalStatuses(
            @PathVariable Integer placeId
    ) {
        return ResponseEntity.ok(service.getLegalStatuses(placeId));
    }

    @PostMapping("/places/{placeId}/legal-statuses")
    @PreAuthorize("hasAnyRole('RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<HistoryLegalDtos.LegalStatusResponse> addLegalStatus(
            @PathVariable Integer placeId,
            @Valid @RequestBody HistoryLegalDtos.CreateLegalStatusRequest body
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.addLegalStatus(placeId, body));
    }
}
