package com.urbexarchive.controller;

import com.urbexarchive.dto.LocationTagDtos;
import com.urbexarchive.service.LocationTagService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api")
public class LocationTagController {

    private final LocationTagService service;

    public LocationTagController(LocationTagService service) {
        this.service = service;
    }

    @GetMapping("/locations")
    public ResponseEntity<List<LocationTagDtos.LocationResponse>> listLocations(
            @RequestParam(required = false) String country,
            @RequestParam(required = false) String city
    ) {
        return ResponseEntity.ok(service.listLocations(country, city));
    }

    @PostMapping("/locations")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<LocationTagDtos.LocationResponse> createLocation(
            @Valid @RequestBody LocationTagDtos.LocationRequest body
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.createOrFindLocation(body));
    }

    @GetMapping("/tags")
    public ResponseEntity<List<LocationTagDtos.TagResponse>> listTags() {
        return ResponseEntity.ok(service.listTags());
    }

    @PostMapping("/tags")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<LocationTagDtos.TagResponse> createTag(
            @Valid @RequestBody LocationTagDtos.TagRequest body
    ) {
        return ResponseEntity.status(HttpStatus.CREATED).body(service.createOrFindTag(body));
    }
}
