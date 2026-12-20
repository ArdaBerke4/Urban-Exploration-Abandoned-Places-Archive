package com.urbexarchive.controller;

import com.urbexarchive.dto.LocationTagDtos;
import com.urbexarchive.dto.PlaceDtos;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.security.UserPrincipal;
import com.urbexarchive.service.PlaceService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/places")
public class PlaceController {

    private final PlaceService placeService;

    public PlaceController(PlaceService placeService) {
        this.placeService = placeService;
    }

    @GetMapping
    public ResponseEntity<PlaceDtos.PagedResponse<PlaceDtos.PlaceSummaryResponse>> searchPlaces(
            @RequestParam(required = false) String name,
            @RequestParam(required = false) String country,
            @RequestParam(required = false) String city,
            @RequestParam(required = false) String tag,
            @RequestParam(required = false) Integer minConstructionYear,
            @RequestParam(required = false) Integer maxConstructionYear,
            @RequestParam(required = false) Integer minAbandonmentYear,
            @RequestParam(required = false) Integer maxAbandonmentYear,
            @RequestParam(required = false) String hazardSeverity,
            @RequestParam(required = false) Boolean hasOpenHazards,
            @RequestParam(required = false) String legalCategory,
            @RequestParam(required = false) String projectStatus,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        PlaceRepository.PlaceSearchFilter filter = new PlaceRepository.PlaceSearchFilter(
                name, country, city, tag,
                minConstructionYear, maxConstructionYear,
                minAbandonmentYear, maxAbandonmentYear,
                hazardSeverity, hasOpenHazards,
                legalCategory, projectStatus,
                page, size
        );
        return ResponseEntity.ok(placeService.searchPlaces(filter, principal != null));
    }

    @GetMapping("/nearby")
    public ResponseEntity<List<PlaceDtos.PlaceSummaryResponse>> nearbyPlaces(
            @RequestParam double lat,
            @RequestParam double lon,
            @RequestParam(defaultValue = "25.0") double radiusKm,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.ok(placeService.findNearbyPlaces(lat, lon, radiusKm, principal != null));
    }

    @GetMapping("/{placeId}")
    public ResponseEntity<PlaceDtos.PlaceDetailResponse> getPlace(
            @PathVariable Integer placeId,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.ok(placeService.getPlaceDetail(placeId, principal != null));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<PlaceDtos.PlaceDetailResponse> createPlace(
            @Valid @RequestBody PlaceDtos.CreatePlaceRequest body
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(placeService.createPlace(body));
    }

    @PutMapping("/{placeId}")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<PlaceDtos.PlaceDetailResponse> updatePlace(
            @PathVariable Integer placeId,
            @Valid @RequestBody PlaceDtos.UpdatePlaceRequest body
    ) {
        return ResponseEntity.ok(placeService.updatePlace(placeId, body));
    }

    @DeleteMapping("/{placeId}")
    @PreAuthorize("hasAnyRole('MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<Void> deactivatePlace(@PathVariable Integer placeId) {
        placeService.deactivatePlace(placeId);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/{placeId}/tags")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<List<LocationTagDtos.TagResponse>> attachTags(
            @PathVariable Integer placeId,
            @Valid @RequestBody PlaceDtos.AttachTagsRequest body
    ) {
        return ResponseEntity.ok(placeService.attachTags(placeId, body));
    }

    @DeleteMapping("/{placeId}/tags/{tagId}")
    @PreAuthorize("hasAnyRole('MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<Void> detachTag(
            @PathVariable Integer placeId,
            @PathVariable Integer tagId
    ) {
        placeService.detachTag(placeId, tagId);
        return ResponseEntity.noContent().build();
    }
}
