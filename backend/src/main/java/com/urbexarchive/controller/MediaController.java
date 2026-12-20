package com.urbexarchive.controller;

import com.urbexarchive.dto.MediaDtos;
import com.urbexarchive.security.UserPrincipal;
import com.urbexarchive.service.MediaService;
import jakarta.validation.Valid;
import org.springframework.core.io.Resource;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api")
public class MediaController {

    private final MediaService mediaService;

    public MediaController(MediaService mediaService) {
        this.mediaService = mediaService;
    }

    @GetMapping("/places/{placeId}/media")
    public ResponseEntity<List<MediaDtos.MediaResponse>> listPlaceMedia(@PathVariable Integer placeId) {
        return ResponseEntity.ok(mediaService.listByPlace(placeId));
    }

    @PostMapping("/places/{placeId}/media")
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<MediaDtos.MediaResponse> addMediaUrl(
            @PathVariable Integer placeId,
            @Valid @RequestBody MediaDtos.CreateMediaUrlRequest body,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(mediaService.addMediaByUrl(placeId, body, principal));
    }

    @PostMapping(value = "/places/{placeId}/media/upload", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @PreAuthorize("hasAnyRole('EXPLORER','RESEARCHER','MODERATOR','ADMINISTRATOR')")
    public ResponseEntity<MediaDtos.MediaResponse> uploadMediaFile(
            @PathVariable Integer placeId,
            @RequestPart("file") MultipartFile file,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate captureDate,
            @RequestParam(required = false) String caption,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(mediaService.uploadMediaFile(placeId, file, captureDate, caption, principal));
    }

    @GetMapping("/media/files/{filename}")
    public ResponseEntity<Resource> serveUploadedFile(@PathVariable String filename) {
        MediaService.LoadedFile loaded = mediaService.loadUploadedFile(filename);
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_TYPE, loaded.contentType())
                .header("X-Content-Type-Options", "nosniff")
                .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + filename + "\"")
                .body(loaded.resource());
    }

    @DeleteMapping("/media/{mediaId}")
    @PreAuthorize("isAuthenticated()")
    public ResponseEntity<Void> deleteMedia(
            @PathVariable Integer mediaId,
            @AuthenticationPrincipal UserPrincipal principal
    ) {
        mediaService.deleteMedia(mediaId, principal);
        return ResponseEntity.noContent().build();
    }
}
