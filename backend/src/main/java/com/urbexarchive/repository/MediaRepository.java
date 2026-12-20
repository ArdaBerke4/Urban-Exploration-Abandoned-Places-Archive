package com.urbexarchive.repository;

import com.urbexarchive.dto.MediaDtos;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Date;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class MediaRepository {

    private final NamedParameterJdbcTemplate jdbc;

    public MediaRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public Integer insertMedia(
            Integer placeId,
            Integer uploadedBy,
            String mediaType,
            String fileUrl,
            LocalDate captureDate,
            String caption
    ) {
        String sql = """
                INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
                VALUES (:placeId, :uploadedBy, :mediaType, :fileUrl, :captureDate, :caption)
                RETURNING media_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("placeId", placeId)
                .addValue("uploadedBy", uploadedBy)
                .addValue("mediaType", mediaType)
                .addValue("fileUrl", fileUrl)
                .addValue("captureDate", captureDate != null ? Date.valueOf(captureDate) : null)
                .addValue("caption", caption);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public Optional<MediaDtos.MediaResponse> findById(Integer mediaId) {
        String sql = """
                SELECT m.media_id, m.place_id, m.uploaded_by, u.username AS uploaded_by_username,
                       m.media_type, m.file_url, m.capture_date, m.caption
                  FROM media m
                  JOIN users u ON u.user_id = m.uploaded_by
                 WHERE m.media_id = :mediaId
                """;
        List<MediaDtos.MediaResponse> rows = jdbc.query(sql, Map.of("mediaId", mediaId), (rs, rowNum) -> {
            Date cap = rs.getDate("capture_date");
            return new MediaDtos.MediaResponse(
                    rs.getInt("media_id"),
                    rs.getInt("place_id"),
                    rs.getInt("uploaded_by"),
                    rs.getString("uploaded_by_username"),
                    rs.getString("media_type"),
                    rs.getString("file_url"),
                    cap != null ? cap.toLocalDate() : null,
                    rs.getString("caption")
            );
        });
        return rows.stream().findFirst();
    }

    public List<MediaDtos.MediaResponse> findByPlaceId(Integer placeId) {
        String sql = """
                SELECT m.media_id, m.place_id, m.uploaded_by, u.username AS uploaded_by_username,
                       m.media_type, m.file_url, m.capture_date, m.caption
                  FROM media m
                  JOIN users u ON u.user_id = m.uploaded_by
                 WHERE m.place_id = :placeId
                 ORDER BY m.capture_date DESC NULLS LAST, m.media_id DESC
                """;
        return jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) -> {
            Date cap = rs.getDate("capture_date");
            return new MediaDtos.MediaResponse(
                    rs.getInt("media_id"),
                    rs.getInt("place_id"),
                    rs.getInt("uploaded_by"),
                    rs.getString("uploaded_by_username"),
                    rs.getString("media_type"),
                    rs.getString("file_url"),
                    cap != null ? cap.toLocalDate() : null,
                    rs.getString("caption")
            );
        });
    }

    public int deleteById(Integer mediaId) {
        return jdbc.update("DELETE FROM media WHERE media_id = :mediaId", Map.of("mediaId", mediaId));
    }
}
