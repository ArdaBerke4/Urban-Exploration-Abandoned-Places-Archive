package com.urbexarchive.service;

import com.urbexarchive.config.AppProperties;
import com.urbexarchive.dto.MediaDtos;
import com.urbexarchive.exception.ApiException;
import com.urbexarchive.repository.MediaRepository;
import com.urbexarchive.repository.PlaceRepository;
import com.urbexarchive.security.UserPrincipal;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.net.InetAddress;
import java.net.URI;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDate;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import java.util.regex.Pattern;

@Service
public class MediaService {

    private static final Pattern SAFE_FILENAME = Pattern.compile("^[a-f0-9-]{36}\\.(jpg|png|webp|mp4|webm)$");

    private final MediaRepository mediaRepository;
    private final PlaceRepository placeRepository;
    private final Path uploadRoot;
    private final long maxPhotoBytes;
    private final long maxVideoBytes;

    public MediaService(
            MediaRepository mediaRepository,
            PlaceRepository placeRepository,
            AppProperties appProperties
    ) {
        this.mediaRepository = mediaRepository;
        this.placeRepository = placeRepository;
        String dir = (appProperties.media() != null && appProperties.media().uploadDir() != null)
                ? appProperties.media().uploadDir()
                : "./uploads";
        this.uploadRoot = Paths.get(dir).toAbsolutePath().normalize();
        this.maxPhotoBytes = (appProperties.media() != null && appProperties.media().maxPhotoBytes() > 0)
                ? appProperties.media().maxPhotoBytes()
                : 10_485_760L;
        this.maxVideoBytes = (appProperties.media() != null && appProperties.media().maxVideoBytes() > 0)
                ? appProperties.media().maxVideoBytes()
                : 52_428_800L;
    }

    @Transactional(readOnly = true)
    public List<MediaDtos.MediaResponse> listByPlace(Integer placeId) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        return mediaRepository.findByPlaceId(placeId);
    }

    /**
     * Transaction T9 (URL-based): Validates URL scheme/host and inserts MEDIA row.
     */
    @Transactional
    public MediaDtos.MediaResponse addMediaByUrl(
            Integer placeId,
            MediaDtos.CreateMediaUrlRequest request,
            UserPrincipal uploader
    ) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        validateExternalUrl(request.fileUrl());

        Integer mediaId = mediaRepository.insertMedia(
                placeId,
                uploader.getUserId(),
                request.mediaType(),
                request.fileUrl().trim(),
                request.captureDate(),
                request.caption()
        );
        return mediaRepository.findById(mediaId).orElseThrow();
    }

    /**
     * Transaction T9 (Multipart upload): Validates magic bytes, size, generates UUID filename,
     * stores safely outside classpath, and inserts MEDIA row.
     */
    @Transactional
    public MediaDtos.MediaResponse uploadMediaFile(
            Integer placeId,
            MultipartFile file,
            LocalDate captureDate,
            String caption,
            UserPrincipal uploader
    ) {
        if (!placeRepository.existsActiveById(placeId)) {
            throw ApiException.notFound("Active place not found: " + placeId);
        }
        if (file == null || file.isEmpty()) {
            throw ApiException.badRequest("Uploaded file must not be empty");
        }
        if (captureDate != null && captureDate.isAfter(LocalDate.now())) {
            throw ApiException.badRequest("captureDate cannot be in the future (C-8)");
        }
        if (caption != null && caption.length() > 300) {
            throw ApiException.badRequest("caption must be at most 300 characters");
        }

        DetectedMedia detected = detectAndValidateFile(file);
        String storedFilename = UUID.randomUUID() + "." + detected.extension();
        Path destination = uploadRoot.resolve(storedFilename).normalize();
        if (!destination.startsWith(uploadRoot)) {
            throw ApiException.badRequest("Invalid target file path");
        }

        try {
            Files.createDirectories(uploadRoot);
            try (InputStream in = file.getInputStream()) {
                Files.copy(in, destination, StandardCopyOption.REPLACE_EXISTING);
            }
        } catch (IOException ex) {
            throw new IllegalStateException("Failed to store uploaded media file", ex);
        }

        String publicPath = "/api/media/files/" + storedFilename;
        Integer mediaId = mediaRepository.insertMedia(
                placeId,
                uploader.getUserId(),
                detected.mediaType(),
                publicPath,
                captureDate,
                caption
        );
        return mediaRepository.findById(mediaId).orElseThrow();
    }

    public LoadedFile loadUploadedFile(String filename) {
        if (filename == null || !SAFE_FILENAME.matcher(filename).matches()) {
            throw ApiException.badRequest("Invalid media filename");
        }
        Path filePath = uploadRoot.resolve(filename).normalize();
        if (!filePath.startsWith(uploadRoot) || !Files.exists(filePath) || !Files.isRegularFile(filePath)) {
            throw ApiException.notFound("Media file not found");
        }
        try {
            Resource resource = new UrlResource(filePath.toUri());
            String contentType = contentTypeForExtension(filename);
            return new LoadedFile(resource, contentType);
        } catch (IOException ex) {
            throw ApiException.notFound("Media file could not be read");
        }
    }

    @Transactional
    public void deleteMedia(Integer mediaId, UserPrincipal actor) {
        MediaDtos.MediaResponse media = mediaRepository.findById(mediaId)
                .orElseThrow(() -> ApiException.notFound("Media item not found: " + mediaId));
        boolean isOwner = media.uploadedBy().equals(actor.getUserId());
        boolean isModerator = actor.hasRole("Moderator") || actor.hasRole("Administrator");
        if (!isOwner && !isModerator) {
            throw ApiException.forbidden("Only the uploader or a moderator/administrator can delete this media");
        }
        mediaRepository.deleteById(mediaId);
    }

    private void validateExternalUrl(String rawUrl) {
        URI uri;
        try {
            uri = URI.create(rawUrl.trim());
        } catch (IllegalArgumentException ex) {
            throw ApiException.badRequest("Invalid fileUrl format");
        }
        String scheme = uri.getScheme() != null ? uri.getScheme().toLowerCase(Locale.ROOT) : "";
        if (!"http".equals(scheme) && !"https".equals(scheme)) {
            throw ApiException.badRequest("fileUrl must use http or https scheme");
        }
        String host = uri.getHost();
        if (host == null || host.isBlank()) {
            throw ApiException.badRequest("fileUrl must contain a valid host");
        }
        String lowerHost = host.toLowerCase(Locale.ROOT);
        if ("localhost".equals(lowerHost) || lowerHost.endsWith(".local") || lowerHost.endsWith(".internal")) {
            throw ApiException.badRequest("Local or internal URLs are not permitted");
        }
        try {
            InetAddress addr = InetAddress.getByName(host);
            if (addr.isLoopbackAddress() || addr.isSiteLocalAddress() || addr.isLinkLocalAddress() || addr.isAnyLocalAddress()) {
                throw ApiException.badRequest("Private or loopback network URLs are not permitted");
            }
        } catch (java.net.UnknownHostException ignored) {
            // Unresolvable hostname in offline/dev environments is allowed as long as it is not a private/loopback IP
        }
    }

    private DetectedMedia detectAndValidateFile(MultipartFile file) {
        byte[] header = new byte[16];
        int read;
        try (InputStream in = file.getInputStream()) {
            read = in.read(header);
        } catch (IOException ex) {
            throw ApiException.badRequest("Could not read uploaded file");
        }
        if (read < 12) {
            throw ApiException.badRequest("File is too small or corrupted");
        }

        // JPEG: FF D8 FF
        if ((header[0] & 0xFF) == 0xFF && (header[1] & 0xFF) == 0xD8 && (header[2] & 0xFF) == 0xFF) {
            ensureSize(file.getSize(), maxPhotoBytes, "photo");
            return new DetectedMedia("photo", "jpg");
        }
        // PNG: 89 50 4E 47 0D 0A 1A 0A
        if ((header[0] & 0xFF) == 0x89 && header[1] == 0x50 && header[2] == 0x4E && header[3] == 0x47) {
            ensureSize(file.getSize(), maxPhotoBytes, "photo");
            return new DetectedMedia("photo", "png");
        }
        // WebP: RIFF....WEBP
        if (header[0] == 'R' && header[1] == 'I' && header[2] == 'F' && header[3] == 'F'
                && header[8] == 'W' && header[9] == 'E' && header[10] == 'B' && header[11] == 'P') {
            ensureSize(file.getSize(), maxPhotoBytes, "photo");
            return new DetectedMedia("photo", "webp");
        }
        // MP4: ....ftyp
        if (header[4] == 'f' && header[5] == 't' && header[6] == 'y' && header[7] == 'p') {
            ensureSize(file.getSize(), maxVideoBytes, "video");
            return new DetectedMedia("video", "mp4");
        }
        // WebM / EBML: 1A 45 DF A3
        if ((header[0] & 0xFF) == 0x1A && (header[1] & 0xFF) == 0x45
                && (header[2] & 0xFF) == 0xDF && (header[3] & 0xFF) == 0xA3) {
            ensureSize(file.getSize(), maxVideoBytes, "video");
            return new DetectedMedia("video", "webm");
        }

        throw ApiException.badRequest("Unsupported file type. Allowed formats: JPEG, PNG, WebP, MP4, WebM");
    }

    private void ensureSize(long actualBytes, long maxBytes, String label) {
        if (actualBytes > maxBytes) {
            throw ApiException.badRequest("Uploaded " + label + " exceeds maximum allowed size of " + maxBytes + " bytes");
        }
    }

    private String contentTypeForExtension(String filename) {
        if (filename.endsWith(".jpg")) return "image/jpeg";
        if (filename.endsWith(".png")) return "image/png";
        if (filename.endsWith(".webp")) return "image/webp";
        if (filename.endsWith(".mp4")) return "video/mp4";
        if (filename.endsWith(".webm")) return "video/webm";
        return "application/octet-stream";
    }

    private record DetectedMedia(String mediaType, String extension) {}

    public record LoadedFile(Resource resource, String contentType) {}
}
