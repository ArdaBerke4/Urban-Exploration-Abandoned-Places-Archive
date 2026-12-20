package com.urbexarchive.controller;

import com.urbexarchive.dto.ExplorationDtos;
import com.urbexarchive.security.UserPrincipal;
import com.urbexarchive.service.ExplorationService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
public class ExplorationController {

    private final ExplorationService service;

    public ExplorationController(ExplorationService service) {
        this.service = service;
    }

    @GetMapping("/places/{placeId}/explorations")
    public ResponseEntity<List<ExplorationDtos.ExplorationResponse>> listByPlace(@PathVariable Integer placeId) {
        return ResponseEntity.ok(service.listByPlace(placeId));
    }

    @GetMapping("/explorations/me")
    @PreAuthorize("isAuthenticated()")
    public ResponseEntity<List<ExplorationDtos.ExplorationResponse>> myExplorations(
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.ok(service.listMyExplorations(principal.getUserId()));
    }

    @GetMapping("/explorations/{explorationId}")
    @PreAuthorize("isAuthenticated()")
    public ResponseEntity<ExplorationDtos.ExplorationResponse> getExploration(@PathVariable Integer explorationId) {
        return ResponseEntity.ok(service.getById(explorationId));
    }

    @PostMapping("/places/{placeId}/explorations")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<ExplorationDtos.ExplorationResponse> createExploration(
            @PathVariable Integer placeId,
            @Valid @RequestBody ExplorationDtos.CreateExplorationRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(service.createExploration(placeId, body, principal));
    }

    @PostMapping("/explorations/{explorationId}/participants")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<ExplorationDtos.ExplorationResponse> addParticipant(
            @PathVariable Integer explorationId,
            @Valid @RequestBody ExplorationDtos.AddParticipantRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.ok(service.addParticipant(explorationId, body.userId(), principal));
    }

    @DeleteMapping("/explorations/{explorationId}/participants/{userId}")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<Void> removeParticipant(
            @PathVariable Integer explorationId,
            @PathVariable Integer userId,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        service.removeParticipant(explorationId, userId, principal);
        return ResponseEntity.noContent().build();
    }
}
