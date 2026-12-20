package com.urbexarchive.controller;

import com.urbexarchive.dto.RestorationDtos;
import com.urbexarchive.security.UserPrincipal;
import com.urbexarchive.service.RestorationService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
public class RestorationController {

    private final RestorationService service;

    public RestorationController(RestorationService service) {
        this.service = service;
    }

    @GetMapping("/organizations")
    public ResponseEntity<List<RestorationDtos.OrganizationResponse>> listOrganizations() {
        return ResponseEntity.ok(service.listOrganizations());
    }

    @PostMapping("/organizations")
    @PreAuthorize("hasAnyRole('ORGANIZATION_REPRESENTATIVE','ADMINISTRATOR')")
    public ResponseEntity<RestorationDtos.OrganizationResponse> registerOrganization(
            @Valid @RequestBody RestorationDtos.OrganizationRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(service.registerOrganization(body, principal));
    }

    @PutMapping("/organizations/{orgId}")
    @PreAuthorize("hasAnyRole('ORGANIZATION_REPRESENTATIVE','ADMINISTRATOR')")
    public ResponseEntity<RestorationDtos.OrganizationResponse> updateOrganization(
            @PathVariable Integer orgId,
            @Valid @RequestBody RestorationDtos.OrganizationRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.ok(service.updateOrganization(orgId, body, principal));
    }

    @GetMapping("/places/{placeId}/restoration-projects")
    public ResponseEntity<List<RestorationDtos.RestorationProjectResponse>> listPlaceProjects(
            @PathVariable Integer placeId
    ) {
        return ResponseEntity.ok(service.listProjectsByPlace(placeId));
    }

    @GetMapping("/restoration-projects/{projectId}")
    public ResponseEntity<RestorationDtos.RestorationProjectResponse> getProject(@PathVariable Integer projectId) {
        return ResponseEntity.ok(service.getProject(projectId));
    }

    @PostMapping("/places/{placeId}/restoration-projects")
    @PreAuthorize("hasAnyRole('ORGANIZATION_REPRESENTATIVE','ADMINISTRATOR')")
    public ResponseEntity<RestorationDtos.RestorationProjectResponse> createProject(
            @PathVariable Integer placeId,
            @Valid @RequestBody RestorationDtos.CreateRestorationProjectRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(service.createProject(placeId, body, principal));
    }

    @PatchMapping("/restoration-projects/{projectId}")
    @PreAuthorize("hasAnyRole('ORGANIZATION_REPRESENTATIVE','ADMINISTRATOR')")
    public ResponseEntity<RestorationDtos.RestorationProjectResponse> updateProject(
            @PathVariable Integer projectId,
            @Valid @RequestBody RestorationDtos.UpdateRestorationProjectRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.ok(service.updateProject(projectId, body, principal));
    }

    @GetMapping("/restoration-projects/{projectId}/activities")
    public ResponseEntity<List<RestorationDtos.ActivityResponse>> listActivities(@PathVariable Integer projectId) {
        return ResponseEntity.ok(service.listActivities(projectId));
    }

    @PostMapping("/restoration-projects/{projectId}/activities")
    @PreAuthorize("hasAnyRole('ORGANIZATION_REPRESENTATIVE','ADMINISTRATOR')")
    public ResponseEntity<RestorationDtos.ActivityResponse> addActivity(
            @PathVariable Integer projectId,
            @Valid @RequestBody RestorationDtos.CreateActivityRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(service.addActivity(projectId, body, principal));
    }
}
