package com.urbexarchive.repository;

import com.urbexarchive.dto.RestorationDtos;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.sql.Date;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class RestorationRepository {

    private final NamedParameterJdbcTemplate jdbc;

    public RestorationRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<RestorationDtos.OrganizationResponse> findAllOrganizations() {
        String sql = "SELECT organization_id, organization_name, organization_type, contact_email FROM organization ORDER BY organization_name";
        return jdbc.query(sql, Map.of(), (rs, rowNum) -> new RestorationDtos.OrganizationResponse(
                rs.getInt("organization_id"),
                rs.getString("organization_name"),
                rs.getString("organization_type"),
                rs.getString("contact_email")
        ));
    }

    public Optional<RestorationDtos.OrganizationResponse> findOrganizationById(Integer orgId) {
        String sql = "SELECT organization_id, organization_name, organization_type, contact_email FROM organization WHERE organization_id = :id";
        List<RestorationDtos.OrganizationResponse> rows = jdbc.query(sql, Map.of("id", orgId), (rs, rowNum) ->
                new RestorationDtos.OrganizationResponse(
                        rs.getInt("organization_id"),
                        rs.getString("organization_name"),
                        rs.getString("organization_type"),
                        rs.getString("contact_email")
                ));
        return rows.stream().findFirst();
    }

    public Integer insertOrganization(String name, String type, String contactEmail) {
        String sql = """
                INSERT INTO organization (organization_name, organization_type, contact_email)
                VALUES (:name, :type, :contactEmail)
                RETURNING organization_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("name", name.trim())
                .addValue("type", type)
                .addValue("contactEmail", contactEmail != null && !contactEmail.isBlank() ? contactEmail.trim() : null);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public int updateOrganization(Integer orgId, String name, String type, String contactEmail) {
        String sql = """
                UPDATE organization
                   SET organization_name = :name,
                       organization_type = :type,
                       contact_email     = :contactEmail
                 WHERE organization_id = :id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("id", orgId)
                .addValue("name", name.trim())
                .addValue("type", type)
                .addValue("contactEmail", contactEmail != null && !contactEmail.isBlank() ? contactEmail.trim() : null);
        return jdbc.update(sql, params);
    }

    public Integer insertProject(
            Integer placeId,
            Integer organizationId,
            String projectName,
            LocalDate startDate,
            LocalDate endDate,
            String projectStatus
    ) {
        String sql = """
                INSERT INTO restoration_project (place_id, organization_id, project_name, start_date, end_date, project_status)
                VALUES (:placeId, :organizationId, :projectName, :startDate, :endDate, :projectStatus)
                RETURNING project_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("placeId", placeId)
                .addValue("organizationId", organizationId)
                .addValue("projectName", projectName.trim())
                .addValue("startDate", Date.valueOf(startDate))
                .addValue("endDate", endDate != null ? Date.valueOf(endDate) : null)
                .addValue("projectStatus", projectStatus != null ? projectStatus : "planned");
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public int updateProject(
            Integer projectId,
            String projectName,
            LocalDate startDate,
            LocalDate endDate,
            String projectStatus
    ) {
        String sql = """
                UPDATE restoration_project
                   SET project_name   = :projectName,
                       start_date     = :startDate,
                       end_date       = :endDate,
                       project_status = :projectStatus
                 WHERE project_id = :projectId
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("projectId", projectId)
                .addValue("projectName", projectName.trim())
                .addValue("startDate", Date.valueOf(startDate))
                .addValue("endDate", endDate != null ? Date.valueOf(endDate) : null)
                .addValue("projectStatus", projectStatus);
        return jdbc.update(sql, params);
    }

    public Optional<RestorationDtos.RestorationProjectResponse> findProjectById(Integer projectId) {
        String sql = """
                SELECT rp.project_id, rp.place_id, p.name AS place_name,
                       rp.organization_id, o.organization_name,
                       rp.project_name, rp.start_date, rp.end_date, rp.project_status
                  FROM restoration_project rp
                  JOIN place p ON p.place_id = rp.place_id
                  JOIN organization o ON o.organization_id = rp.organization_id
                 WHERE rp.project_id = :projectId
                """;
        List<RestorationDtos.RestorationProjectResponse> rows = jdbc.query(sql, Map.of("projectId", projectId), (rs, rowNum) -> {
            int id = rs.getInt("project_id");
            Date end = rs.getDate("end_date");
            return new RestorationDtos.RestorationProjectResponse(
                    id,
                    rs.getInt("place_id"),
                    rs.getString("place_name"),
                    rs.getInt("organization_id"),
                    rs.getString("organization_name"),
                    rs.getString("project_name"),
                    rs.getDate("start_date").toLocalDate(),
                    end != null ? end.toLocalDate() : null,
                    rs.getString("project_status"),
                    findActivitiesByProjectId(id)
            );
        });
        return rows.stream().findFirst();
    }

    public List<RestorationDtos.RestorationProjectResponse> findProjectsByPlaceId(Integer placeId) {
        String sql = """
                SELECT rp.project_id, rp.place_id, p.name AS place_name,
                       rp.organization_id, o.organization_name,
                       rp.project_name, rp.start_date, rp.end_date, rp.project_status
                  FROM restoration_project rp
                  JOIN place p ON p.place_id = rp.place_id
                  JOIN organization o ON o.organization_id = rp.organization_id
                 WHERE rp.place_id = :placeId
                 ORDER BY rp.start_date DESC, rp.project_id DESC
                """;
        return jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) -> {
            int id = rs.getInt("project_id");
            Date end = rs.getDate("end_date");
            return new RestorationDtos.RestorationProjectResponse(
                    id,
                    rs.getInt("place_id"),
                    rs.getString("place_name"),
                    rs.getInt("organization_id"),
                    rs.getString("organization_name"),
                    rs.getString("project_name"),
                    rs.getDate("start_date").toLocalDate(),
                    end != null ? end.toLocalDate() : null,
                    rs.getString("project_status"),
                    findActivitiesByProjectId(id)
            );
        });
    }

    public Integer insertActivity(Integer projectId, LocalDate activityDate, String activityType, String description) {
        String sql = """
                INSERT INTO restoration_activity (project_id, activity_date, activity_type, description)
                VALUES (:projectId, :activityDate, :activityType, :description)
                RETURNING activity_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("projectId", projectId)
                .addValue("activityDate", Date.valueOf(activityDate))
                .addValue("activityType", activityType)
                .addValue("description", description);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public List<RestorationDtos.ActivityResponse> findActivitiesByProjectId(Integer projectId) {
        String sql = """
                SELECT activity_id, project_id, activity_date, activity_type, description
                  FROM restoration_activity
                 WHERE project_id = :projectId
                 ORDER BY activity_date DESC, activity_id DESC
                """;
        return jdbc.query(sql, Map.of("projectId", projectId), (rs, rowNum) -> new RestorationDtos.ActivityResponse(
                rs.getInt("activity_id"),
                rs.getInt("project_id"),
                rs.getDate("activity_date").toLocalDate(),
                rs.getString("activity_type"),
                rs.getString("description")
        ));
    }

    public Optional<RestorationDtos.ActivityResponse> findActivityById(Integer activityId) {
        String sql = """
                SELECT activity_id, project_id, activity_date, activity_type, description
                  FROM restoration_activity
                 WHERE activity_id = :id
                """;
        List<RestorationDtos.ActivityResponse> rows = jdbc.query(sql, Map.of("id", activityId), (rs, rowNum) ->
                new RestorationDtos.ActivityResponse(
                        rs.getInt("activity_id"),
                        rs.getInt("project_id"),
                        rs.getDate("activity_date").toLocalDate(),
                        rs.getString("activity_type"),
                        rs.getString("description")
                ));
        return rows.stream().findFirst();
    }
}
