package com.urbexarchive.controller;

import com.urbexarchive.dto.ImportDtos;
import com.urbexarchive.security.UserPrincipal;
import com.urbexarchive.service.PlaceImportService;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/admin/import")
@PreAuthorize("hasRole('ADMINISTRATOR')")
public class AdminImportController {

    private final PlaceImportService placeImportService;

    public AdminImportController(PlaceImportService placeImportService) {
        this.placeImportService = placeImportService;
    }

    @PostMapping("/overpass")
    public ResponseEntity<ImportDtos.ImportResultResponse> importFromOverpass(
            @Valid @RequestBody(required = false) ImportDtos.OverpassImportRequest request,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        ImportDtos.OverpassImportRequest effective = request != null
                ? request
                : new ImportDtos.OverpassImportRequest("TR", "Turkey", null, null, null, null, null, 25, false);
        return ResponseEntity.ok(placeImportService.importFromOverpass(effective, principal));
    }

    @PostMapping("/wikidata")
    public ResponseEntity<ImportDtos.ImportResultResponse> importFromWikidata(
            @Valid @RequestBody(required = false) ImportDtos.WikidataImportRequest request,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        ImportDtos.WikidataImportRequest effective = request != null
                ? request
                : new ImportDtos.WikidataImportRequest("TR", "Turkey", 25, true, false);
        return ResponseEntity.ok(placeImportService.importFromWikidata(effective, principal));
    }
}
