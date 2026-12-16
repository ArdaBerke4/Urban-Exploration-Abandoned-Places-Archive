package com.urbexarchive.controller;

import com.urbexarchive.dto.AssessmentHazardDtos;
import com.urbexarchive.security.UserPrincipal;
import com.urbexarchive.service.AssessmentHazardService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
public class AssessmentHazardController {

    private final AssessmentHazardService service;

    public AssessmentHazardController(AssessmentHazardService service) {
        this.service = service;
    }

    @GetMapping("/places/{placeId}/assessments")
    public ResponseEntity<List<AssessmentHazardDtos.AssessmentResponse>> listAssessments(@PathVariable Integer placeId) {
        return ResponseEntity.ok(service.listAssessments(placeId));
    }

    @PostMapping("/places/{placeId}/assessments")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<AssessmentHazardDtos.AssessmentResponse> createAssessment(
            @PathVariable Integer placeId,
            @Valid @RequestBody AssessmentHazardDtos.CreateAssessmentRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(service.createAssessment(placeId, body, principal));
    }

    @GetMapping("/places/{placeId}/hazards")
    public ResponseEntity<List<AssessmentHazardDtos.HazardReportResponse>> listPlaceHazards(
            @PathVariable Integer placeId
    ) {
        return ResponseEntity.ok(service.listHazardsByPlace(placeId));
    }

    @PostMapping("/places/{placeId}/hazards")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<AssessmentHazardDtos.HazardReportResponse> submitHazard(
            @PathVariable Integer placeId,
            @Valid @RequestBody AssessmentHazardDtos.CreateHazardReportRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(service.submitHazardReport(placeId, body, principal));
    }

    @GetMapping("/hazards/moderation-queue")
    @PreAuthorize("hasAnyRole('MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<List<AssessmentHazardDtos.HazardReportResponse>> moderationQueue(
            @RequestParam(required = false) String status
    ) {
        return ResponseEntity.ok(service.listModerationQueue(status));
    }

    @PatchMapping("/hazards/{hazardId}/review")
    @PreAuthorize("hasAnyRole('MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<AssessmentHazardDtos.HazardReportResponse> reviewHazard(
            @PathVariable Integer hazardId,
            @Valid @RequestBody AssessmentHazardDtos.ReviewHazardReportRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.ok(service.reviewHazardReport(hazardId, body, principal));
    }
}
