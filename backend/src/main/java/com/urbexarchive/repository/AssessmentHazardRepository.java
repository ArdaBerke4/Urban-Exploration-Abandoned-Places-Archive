package com.urbexarchive.repository;

import com.urbexarchive.dto.AssessmentHazardDtos;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Date;
import java.sql.Timestamp;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class AssessmentHazardRepository {

    private final NamedParameterJdbcTemplate jdbc;

    public AssessmentHazardRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public Integer insertAssessment(
            Integer placeId,
            Integer assessedBy,
            LocalDate assessmentDate,
            String structuralCondition,
            String damageLevel,
            String notes
    ) {
        String sql = """
                INSERT INTO condition_assessment (place_id, assessed_by, assessment_date, structural_condition, damage_level, notes)
                VALUES (:placeId, :assessedBy, :assessmentDate, :structuralCondition, :damageLevel, :notes)
                RETURNING assessment_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("placeId", placeId)
                .addValue("assessedBy", assessedBy)
                .addValue("assessmentDate", Date.valueOf(assessmentDate != null ? assessmentDate : LocalDate.now()))
                .addValue("structuralCondition", structuralCondition)
                .addValue("damageLevel", damageLevel)
                .addValue("notes", notes);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public List<AssessmentHazardDtos.AssessmentResponse> findAssessmentsByPlaceId(Integer placeId) {
        String sql = """
                SELECT ca.assessment_id, ca.place_id, ca.assessed_by, u.username AS assessed_by_username,
                       ca.assessment_date, ca.structural_condition, ca.damage_level, ca.notes
                  FROM condition_assessment ca
                  JOIN users u ON u.user_id = ca.assessed_by
                 WHERE ca.place_id = :placeId
                 ORDER BY ca.assessment_date DESC, ca.assessment_id DESC
                """;
        return jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) -> new AssessmentHazardDtos.AssessmentResponse(
                rs.getInt("assessment_id"),
                rs.getInt("place_id"),
                rs.getInt("assessed_by"),
                rs.getString("assessed_by_username"),
                rs.getDate("assessment_date").toLocalDate(),
                rs.getString("structural_condition"),
                rs.getString("damage_level"),
                rs.getString("notes")
        ));
    }

    public Optional<AssessmentHazardDtos.AssessmentResponse> findAssessmentById(Integer assessmentId) {
        String sql = """
                SELECT ca.assessment_id, ca.place_id, ca.assessed_by, u.username AS assessed_by_username,
                       ca.assessment_date, ca.structural_condition, ca.damage_level, ca.notes
                  FROM condition_assessment ca
                  JOIN users u ON u.user_id = ca.assessed_by
                 WHERE ca.assessment_id = :id
                """;
        List<AssessmentHazardDtos.AssessmentResponse> rows = jdbc.query(sql, Map.of("id", assessmentId), (rs, rowNum) ->
                new AssessmentHazardDtos.AssessmentResponse(
                        rs.getInt("assessment_id"),
                        rs.getInt("place_id"),
                        rs.getInt("assessed_by"),
                        rs.getString("assessed_by_username"),
                        rs.getDate("assessment_date").toLocalDate(),
                        rs.getString("structural_condition"),
                        rs.getString("damage_level"),
                        rs.getString("notes")
                ));
        return rows.stream().findFirst();
    }

    public Integer insertHazardReport(
            Integer placeId,
            Integer reportedBy,
            LocalDate reportDate,
            String hazardType,
            String severity,
            String description
    ) {
        String sql = """
                INSERT INTO hazard_report (place_id, reported_by, report_date, hazard_type, severity, description, report_status)
                VALUES (:placeId, :reportedBy, :reportDate, :hazardType, :severity, :description, 'open')
                RETURNING hazard_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("placeId", placeId)
                .addValue("reportedBy", reportedBy)
                .addValue("reportDate", Date.valueOf(reportDate != null ? reportDate : LocalDate.now()))
                .addValue("hazardType", hazardType)
                .addValue("severity", severity)
                .addValue("description", description.trim());
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public int reviewHazardReport(Integer hazardId, Integer reviewerId, String newStatus) {
        String sql = """
                UPDATE hazard_report
                   SET report_status = :status,
                       reviewed_by   = :reviewerId,
                       reviewed_at   = CURRENT_TIMESTAMP
                 WHERE hazard_id = :hazardId
                """;
        return jdbc.update(sql, Map.of(
                "hazardId", hazardId,
                "reviewerId", reviewerId,
                "status", newStatus
        ));
    }

    public List<AssessmentHazardDtos.HazardReportResponse> findHazardsByPlaceId(Integer placeId) {
        String sql = """
                SELECT hr.hazard_id, hr.place_id, p.name AS place_name,
                       hr.reported_by, rep.username AS reported_by_username,
                       hr.reviewed_by, rev.username AS reviewed_by_username,
                       hr.report_date, hr.hazard_type, hr.severity, hr.description,
                       hr.report_status, hr.reviewed_at
                  FROM hazard_report hr
                  JOIN place p ON p.place_id = hr.place_id
                  JOIN users rep ON rep.user_id = hr.reported_by
                  LEFT JOIN users rev ON rev.user_id = hr.reviewed_by
                 WHERE hr.place_id = :placeId
                 ORDER BY hr.report_date DESC, hr.hazard_id DESC
                """;
        return jdbc.query(sql, Map.of("placeId", placeId), this::mapHazardRow);
    }

    public List<AssessmentHazardDtos.HazardReportResponse> findHazardsByStatus(String status) {
        StringBuilder sql = new StringBuilder("""
                SELECT hr.hazard_id, hr.place_id, p.name AS place_name,
                       hr.reported_by, rep.username AS reported_by_username,
                       hr.reviewed_by, rev.username AS reviewed_by_username,
                       hr.report_date, hr.hazard_type, hr.severity, hr.description,
                       hr.report_status, hr.reviewed_at
                  FROM hazard_report hr
                  JOIN place p ON p.place_id = hr.place_id
                  JOIN users rep ON rep.user_id = hr.reported_by
                  LEFT JOIN users rev ON rev.user_id = hr.reviewed_by
                 WHERE p.is_active = TRUE
                """);
        MapSqlParameterSource params = new MapSqlParameterSource();
        if (status != null && !status.isBlank()) {
            sql.append(" AND hr.report_status = :status");
            params.addValue("status", status.trim().toLowerCase());
        } else {
            sql.append(" AND hr.report_status IN ('open', 'under_review')");
        }
        sql.append(" ORDER BY hr.report_date ASC, hr.hazard_id ASC");
        return jdbc.query(sql.toString(), params, this::mapHazardRow);
    }

    public Optional<AssessmentHazardDtos.HazardReportResponse> findHazardById(Integer hazardId) {
        String sql = """
                SELECT hr.hazard_id, hr.place_id, p.name AS place_name,
                       hr.reported_by, rep.username AS reported_by_username,
                       hr.reviewed_by, rev.username AS reviewed_by_username,
                       hr.report_date, hr.hazard_type, hr.severity, hr.description,
                       hr.report_status, hr.reviewed_at
                  FROM hazard_report hr
                  JOIN place p ON p.place_id = hr.place_id
                  JOIN users rep ON rep.user_id = hr.reported_by
                  LEFT JOIN users rev ON rev.user_id = hr.reviewed_by
                 WHERE hr.hazard_id = :hazardId
                """;
        List<AssessmentHazardDtos.HazardReportResponse> rows = jdbc.query(sql, Map.of("hazardId", hazardId), this::mapHazardRow);
        return rows.stream().findFirst();
    }

    private AssessmentHazardDtos.HazardReportResponse mapHazardRow(java.sql.ResultSet rs, int rowNum) throws java.sql.SQLException {
        Timestamp revAt = rs.getTimestamp("reviewed_at");
        return new AssessmentHazardDtos.HazardReportResponse(
                rs.getInt("hazard_id"),
                rs.getInt("place_id"),
                rs.getString("place_name"),
                rs.getInt("reported_by"),
                rs.getString("reported_by_username"),
                rs.getObject("reviewed_by", Integer.class),
                rs.getString("reviewed_by_username"),
                rs.getDate("report_date").toLocalDate(),
                rs.getString("hazard_type"),
                rs.getString("severity"),
                rs.getString("description"),
                rs.getString("report_status"),
                revAt != null ? revAt.toLocalDateTime() : null
        );
    }
}
