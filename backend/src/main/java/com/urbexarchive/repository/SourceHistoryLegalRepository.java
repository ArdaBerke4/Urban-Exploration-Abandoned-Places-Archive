package com.urbexarchive.repository;

import com.urbexarchive.dto.HistoryLegalDtos;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Date;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class SourceHistoryLegalRepository {

    private final NamedParameterJdbcTemplate jdbc;

    public SourceHistoryLegalRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<HistoryLegalDtos.SourceResponse> findAllSources() {
        String sql = "SELECT source_id, source_type, title, publisher, source_url FROM source ORDER BY source_id DESC";
        return jdbc.query(sql, Map.of(), (rs, rowNum) -> new HistoryLegalDtos.SourceResponse(
                rs.getInt("source_id"),
                rs.getString("source_type"),
                rs.getString("title"),
                rs.getString("publisher"),
                rs.getString("source_url")
        ));
    }

    public Optional<HistoryLegalDtos.SourceResponse> findSourceById(Integer sourceId) {
        String sql = "SELECT source_id, source_type, title, publisher, source_url FROM source WHERE source_id = :id";
        List<HistoryLegalDtos.SourceResponse> rows = jdbc.query(sql, Map.of("id", sourceId), (rs, rowNum) ->
                new HistoryLegalDtos.SourceResponse(
                        rs.getInt("source_id"),
                        rs.getString("source_type"),
                        rs.getString("title"),
                        rs.getString("publisher"),
                        rs.getString("source_url")
                ));
        return rows.stream().findFirst();
    }

    public Integer insertSource(String sourceType, String title, String publisher, String sourceUrl) {
        String sql = """
                INSERT INTO source (source_type, title, publisher, source_url)
                VALUES (:sourceType, :title, :publisher, :sourceUrl)
                RETURNING source_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("sourceType", sourceType)
                .addValue("title", title.trim())
                .addValue("publisher", publisher)
                .addValue("sourceUrl", sourceUrl);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public Integer findOrCreateSource(String sourceType, String title, String publisher, String sourceUrl) {
        if (sourceUrl != null && !sourceUrl.isBlank()) {
            List<Integer> byUrl = jdbc.query(
                    "SELECT source_id FROM source WHERE source_url = :sourceUrl LIMIT 1",
                    Map.of("sourceUrl", sourceUrl.trim()),
                    (rs, rowNum) -> rs.getInt("source_id")
            );
            if (!byUrl.isEmpty()) {
                return byUrl.get(0);
            }
        }
        List<Integer> byTitle = jdbc.query(
                "SELECT source_id FROM source WHERE lower(title) = lower(:title) LIMIT 1",
                Map.of("title", title.trim()),
                (rs, rowNum) -> rs.getInt("source_id")
        );
        if (!byTitle.isEmpty()) {
            return byTitle.get(0);
        }
        return insertSource(sourceType, title, publisher, sourceUrl != null ? sourceUrl.trim() : null);
    }

    public int updateSource(Integer sourceId, String sourceType, String title, String publisher, String sourceUrl) {
        String sql = """
                UPDATE source
                   SET source_type = :sourceType,
                       title       = :title,
                       publisher   = :publisher,
                       source_url  = :sourceUrl
                 WHERE source_id = :sourceId
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("sourceId", sourceId)
                .addValue("sourceType", sourceType)
                .addValue("title", title.trim())
                .addValue("publisher", publisher)
                .addValue("sourceUrl", sourceUrl);
        return jdbc.update(sql, params);
    }

    public Integer insertHistoricalRecord(Integer placeId, Integer sourceId, String eventTitle, LocalDate eventDate, String details) {
        String sql = """
                INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
                VALUES (:placeId, :sourceId, :eventTitle, :eventDate, :details)
                RETURNING record_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("placeId", placeId)
                .addValue("sourceId", sourceId)
                .addValue("eventTitle", eventTitle.trim())
                .addValue("eventDate", eventDate != null ? Date.valueOf(eventDate) : null)
                .addValue("details", details);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public List<HistoryLegalDtos.HistoricalRecordResponse> findHistoryByPlaceId(Integer placeId) {
        String sql = """
                SELECT hr.record_id, hr.place_id, hr.event_title, hr.event_date, hr.details,
                       s.source_id, s.source_type, s.title AS source_title, s.publisher, s.source_url
                  FROM historical_record hr
                  JOIN source s ON s.source_id = hr.source_id
                 WHERE hr.place_id = :placeId
                 ORDER BY hr.event_date ASC NULLS LAST, hr.record_id ASC
                """;
        return jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) -> {
            Date evDate = rs.getDate("event_date");
            return new HistoryLegalDtos.HistoricalRecordResponse(
                    rs.getInt("record_id"),
                    rs.getInt("place_id"),
                    rs.getString("event_title"),
                    evDate != null ? evDate.toLocalDate() : null,
                    rs.getString("details"),
                    new HistoryLegalDtos.SourceResponse(
                            rs.getInt("source_id"),
                            rs.getString("source_type"),
                            rs.getString("source_title"),
                            rs.getString("publisher"),
                            rs.getString("source_url")
                    )
            );
        });
    }

    public Optional<HistoryLegalDtos.HistoricalRecordResponse> findHistoryById(Integer recordId) {
        String sql = """
                SELECT hr.record_id, hr.place_id, hr.event_title, hr.event_date, hr.details,
                       s.source_id, s.source_type, s.title AS source_title, s.publisher, s.source_url
                  FROM historical_record hr
                  JOIN source s ON s.source_id = hr.source_id
                 WHERE hr.record_id = :recordId
                """;
        List<HistoryLegalDtos.HistoricalRecordResponse> rows = jdbc.query(sql, Map.of("recordId", recordId), (rs, rowNum) -> {
            Date evDate = rs.getDate("event_date");
            return new HistoryLegalDtos.HistoricalRecordResponse(
                    rs.getInt("record_id"),
                    rs.getInt("place_id"),
                    rs.getString("event_title"),
                    evDate != null ? evDate.toLocalDate() : null,
                    rs.getString("details"),
                    new HistoryLegalDtos.SourceResponse(
                            rs.getInt("source_id"),
                            rs.getString("source_type"),
                            rs.getString("source_title"),
                            rs.getString("publisher"),
                            rs.getString("source_url")
                    )
            );
        });
        return rows.stream().findFirst();
    }

    public Integer insertLegalStatus(
            Integer placeId,
            Integer sourceId,
            String legalCategory,
            String authority,
            LocalDate validFrom,
            LocalDate validUntil
    ) {
        String sql = """
                INSERT INTO legal_status (place_id, source_id, legal_category, authority, valid_from, valid_until)
                VALUES (:placeId, :sourceId, :legalCategory, :authority, :validFrom, :validUntil)
                RETURNING legal_status_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("placeId", placeId)
                .addValue("sourceId", sourceId)
                .addValue("legalCategory", legalCategory)
                .addValue("authority", authority.trim())
                .addValue("validFrom", Date.valueOf(validFrom))
                .addValue("validUntil", validUntil != null ? Date.valueOf(validUntil) : null);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public List<HistoryLegalDtos.LegalStatusResponse> findLegalStatusHistoryByPlaceId(Integer placeId) {
        String sql = """
                SELECT ls.legal_status_id, ls.place_id, ls.legal_category, ls.authority,
                       ls.valid_from, ls.valid_until,
                       s.source_id, s.source_type, s.title AS source_title, s.publisher, s.source_url
                  FROM legal_status ls
                  JOIN source s ON s.source_id = ls.source_id
                 WHERE ls.place_id = :placeId
                 ORDER BY ls.valid_from DESC, ls.legal_status_id DESC
                """;
        return jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) -> {
            Date until = rs.getDate("valid_until");
            return new HistoryLegalDtos.LegalStatusResponse(
                    rs.getInt("legal_status_id"),
                    rs.getInt("place_id"),
                    rs.getString("legal_category"),
                    rs.getString("authority"),
                    rs.getDate("valid_from").toLocalDate(),
                    until != null ? until.toLocalDate() : null,
                    new HistoryLegalDtos.SourceResponse(
                            rs.getInt("source_id"),
                            rs.getString("source_type"),
                            rs.getString("source_title"),
                            rs.getString("publisher"),
                            rs.getString("source_url")
                    )
            );
        });
    }

    public Optional<HistoryLegalDtos.LegalStatusResponse> findCurrentLegalStatusByPlaceId(Integer placeId) {
        String sql = """
                SELECT v.legal_status_id, v.place_id, v.legal_category, v.authority,
                       v.valid_from, v.valid_until,
                       s.source_id, s.source_type, s.title AS source_title, s.publisher, s.source_url
                  FROM v_place_current_legal_status v
                  JOIN legal_status ls ON ls.legal_status_id = v.legal_status_id
                  JOIN source s ON s.source_id = ls.source_id
                 WHERE v.place_id = :placeId
                """;
        List<HistoryLegalDtos.LegalStatusResponse> rows = jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) -> {
            Date until = rs.getDate("valid_until");
            return new HistoryLegalDtos.LegalStatusResponse(
                    rs.getInt("legal_status_id"),
                    rs.getInt("place_id"),
                    rs.getString("legal_category"),
                    rs.getString("authority"),
                    rs.getDate("valid_from").toLocalDate(),
                    until != null ? until.toLocalDate() : null,
                    new HistoryLegalDtos.SourceResponse(
                            rs.getInt("source_id"),
                            rs.getString("source_type"),
                            rs.getString("source_title"),
                            rs.getString("publisher"),
                            rs.getString("source_url")
                    )
            );
        });
        return rows.stream().findFirst();
    }

    public Optional<HistoryLegalDtos.LegalStatusResponse> findLegalStatusById(Integer legalStatusId) {
        String sql = """
                SELECT ls.legal_status_id, ls.place_id, ls.legal_category, ls.authority,
                       ls.valid_from, ls.valid_until,
                       s.source_id, s.source_type, s.title AS source_title, s.publisher, s.source_url
                  FROM legal_status ls
                  JOIN source s ON s.source_id = ls.source_id
                 WHERE ls.legal_status_id = :id
                """;
        List<HistoryLegalDtos.LegalStatusResponse> rows = jdbc.query(sql, Map.of("id", legalStatusId), (rs, rowNum) -> {
            Date until = rs.getDate("valid_until");
            return new HistoryLegalDtos.LegalStatusResponse(
                    rs.getInt("legal_status_id"),
                    rs.getInt("place_id"),
                    rs.getString("legal_category"),
                    rs.getString("authority"),
                    rs.getDate("valid_from").toLocalDate(),
                    until != null ? until.toLocalDate() : null,
                    new HistoryLegalDtos.SourceResponse(
                            rs.getInt("source_id"),
                            rs.getString("source_type"),
                            rs.getString("source_title"),
                            rs.getString("publisher"),
                            rs.getString("source_url")
                    )
            );
        });
        return rows.stream().findFirst();
    }
}
