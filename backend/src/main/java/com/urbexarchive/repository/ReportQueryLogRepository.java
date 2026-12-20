package com.urbexarchive.repository;

import com.urbexarchive.dto.ReportDtos;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.util.List;
import java.util.Map;

@Repository
public class ReportQueryLogRepository {

    private final NamedParameterJdbcTemplate jdbc;

    public ReportQueryLogRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public long countActivePlaces() {
        Long v = jdbc.queryForObject("SELECT COUNT(*) FROM place WHERE is_active = TRUE", Map.of(), Long.class);
        return v != null ? v : 0L;
    }

    public long countExplorations() {
        Long v = jdbc.queryForObject("SELECT COUNT(*) FROM exploration", Map.of(), Long.class);
        return v != null ? v : 0L;
    }

    public long countMedia() {
        Long v = jdbc.queryForObject("SELECT COUNT(*) FROM media", Map.of(), Long.class);
        return v != null ? v : 0L;
    }

    public long countOpenHazards() {
        Long v = jdbc.queryForObject(
                "SELECT COUNT(*) FROM hazard_report WHERE report_status IN ('open', 'under_review', 'confirmed')",
                Map.of(),
                Long.class
        );
        return v != null ? v : 0L;
    }

    public long countActiveProjects() {
        Long v = jdbc.queryForObject(
                "SELECT COUNT(*) FROM restoration_project WHERE project_status = 'active'",
                Map.of(),
                Long.class
        );
        return v != null ? v : 0L;
    }

    public List<ReportDtos.MostExploredPlaceItem> findMostExploredPlaces(int limit) {
        String sql = """
                SELECT place_id, name, city, exploration_count, media_count
                  FROM v_place_summary
                 ORDER BY exploration_count DESC, media_count DESC, place_id ASC
                 LIMIT :limit
                """;
        return jdbc.query(sql, Map.of("limit", limit), (rs, rowNum) -> new ReportDtos.MostExploredPlaceItem(
                rs.getInt("place_id"),
                rs.getString("name"),
                rs.getString("city"),
                rs.getLong("exploration_count"),
                rs.getLong("media_count")
        ));
    }

    public List<ReportDtos.OpenHazardPlaceItem> findPlacesWithOpenHazards(int limit) {
        String sql = """
                SELECT place_id, place_name, active_hazard_count, max_severity_rank
                  FROM v_place_open_hazards
                 ORDER BY max_severity_rank DESC, active_hazard_count DESC, place_id ASC
                 LIMIT :limit
                """;
        return jdbc.query(sql, Map.of("limit", limit), (rs, rowNum) -> new ReportDtos.OpenHazardPlaceItem(
                rs.getInt("place_id"),
                rs.getString("place_name"),
                rs.getLong("active_hazard_count"),
                rs.getInt("max_severity_rank")
        ));
    }

    public List<ReportDtos.ActiveRestorationPlaceItem> findPlacesWithActiveRestorations(int limit) {
        String sql = """
                SELECT place_id, name, city, active_project_count
                  FROM v_place_summary
                 WHERE active_project_count > 0
                 ORDER BY active_project_count DESC, name ASC
                 LIMIT :limit
                """;
        return jdbc.query(sql, Map.of("limit", limit), (rs, rowNum) -> new ReportDtos.ActiveRestorationPlaceItem(
                rs.getInt("place_id"),
                rs.getString("name"),
                rs.getString("city"),
                rs.getLong("active_project_count")
        ));
    }

    public List<ReportDtos.CityCountItem> findPlacesPerCity() {
        String sql = """
                SELECT country, city, COUNT(*) AS place_count
                  FROM v_place_summary
                 GROUP BY country, city
                 ORDER BY place_count DESC, city ASC
                """;
        return jdbc.query(sql, Map.of(), (rs, rowNum) -> new ReportDtos.CityCountItem(
                rs.getString("country"),
                rs.getString("city"),
                rs.getLong("place_count")
        ));
    }

    public List<ReportDtos.QueryLogEntry> findQueryLogs(int limit, int offset) {
        String sql = """
                SELECT log_id, sql_query, executed_at
                  FROM query_log
                 ORDER BY executed_at DESC, log_id DESC
                 LIMIT :limit OFFSET :offset
                """;
        return jdbc.query(sql, Map.of("limit", limit, "offset", offset), (rs, rowNum) -> {
            Timestamp ts = rs.getTimestamp("executed_at");
            return new ReportDtos.QueryLogEntry(
                    rs.getLong("log_id"),
                    rs.getString("sql_query"),
                    ts != null ? ts.toLocalDateTime() : null
            );
        });
    }

    public long countQueryLogs() {
        Long v = jdbc.queryForObject("SELECT COUNT(*) FROM query_log", Map.of(), Long.class);
        return v != null ? v : 0L;
    }
}
