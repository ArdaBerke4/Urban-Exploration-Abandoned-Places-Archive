package com.urbexarchive.repository;

import com.urbexarchive.util.LocationNormalizer;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class PlaceRepository {

    public record PlaceRow(
            Integer placeId,
            String name,
            String description,
            Integer constructionYear,
            Integer abandonmentYear,
            BigDecimal latitude,
            BigDecimal longitude,
            boolean isActive,
            Integer locationId,
            String country,
            String city,
            String district,
            long explorationCount,
            long mediaCount,
            long activeProjectCount,
            String currentLegalCategory,
            String currentLegalAuthority,
            long activeHazardCount,
            int maxHazardSeverityRank,
            Double distanceKm
    ) {}

    public record PlaceSearchFilter(
            String name,
            String country,
            String city,
            String tag,
            Integer minConstructionYear,
            Integer maxConstructionYear,
            Integer minAbandonmentYear,
            Integer maxAbandonmentYear,
            String hazardSeverity,
            Boolean hasOpenHazards,
            String legalCategory,
            String projectStatus,
            int page,
            int size
    ) {}

    private final NamedParameterJdbcTemplate jdbc;

    public PlaceRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public boolean existsActiveById(Integer placeId) {
        Integer count = jdbc.queryForObject(
                "SELECT COUNT(*) FROM place WHERE place_id = :placeId AND is_active = TRUE",
                Map.of("placeId", placeId),
                Integer.class
        );
        return count != null && count > 0;
    }

    public Optional<Integer> findExistingPlaceId(String name, BigDecimal latitude, BigDecimal longitude) {
        String sql = """
                SELECT place_id
                  FROM place
                 WHERE lower(name) = lower(:name)
                   AND ABS(latitude - :latitude) <= 0.01
                   AND ABS(longitude - :longitude) <= 0.01
                 LIMIT 1
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("name", name.trim())
                .addValue("latitude", latitude)
                .addValue("longitude", longitude);
        List<Integer> ids = jdbc.query(sql, params, (rs, rowNum) -> rs.getInt("place_id"));
        return ids.stream().findFirst();
    }

    public Integer insertPlace(
            Integer locationId,
            String name,
            String description,
            Integer constructionYear,
            Integer abandonmentYear,
            BigDecimal latitude,
            BigDecimal longitude
    ) {
        String sql = """
                INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
                VALUES (:locationId, :name, :description, :constructionYear, :abandonmentYear, :latitude, :longitude)
                RETURNING place_id
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("locationId", locationId)
                .addValue("name", name.trim())
                .addValue("description", description)
                .addValue("constructionYear", constructionYear)
                .addValue("abandonmentYear", abandonmentYear)
                .addValue("latitude", latitude)
                .addValue("longitude", longitude);
        return jdbc.queryForObject(sql, params, Integer.class);
    }

    public int updatePlace(
            Integer placeId,
            Integer locationId,
            String name,
            String description,
            Integer constructionYear,
            Integer abandonmentYear,
            BigDecimal latitude,
            BigDecimal longitude
    ) {
        String sql = """
                UPDATE place
                   SET location_id       = :locationId,
                       name              = :name,
                       description       = :description,
                       construction_year = :constructionYear,
                       abandonment_year  = :abandonmentYear,
                       latitude          = :latitude,
                       longitude         = :longitude
                 WHERE place_id = :placeId AND is_active = TRUE
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("placeId", placeId)
                .addValue("locationId", locationId)
                .addValue("name", name.trim())
                .addValue("description", description)
                .addValue("constructionYear", constructionYear)
                .addValue("abandonmentYear", abandonmentYear)
                .addValue("latitude", latitude)
                .addValue("longitude", longitude);
        return jdbc.update(sql, params);
    }

    /**
     * Transaction T10 / C-15: Soft delete place (never physically deletes dependent records).
     */
    public int softDeletePlace(Integer placeId) {
        return jdbc.update(
                "UPDATE place SET is_active = FALSE WHERE place_id = :placeId AND is_active = TRUE",
                Map.of("placeId", placeId)
        );
    }

    public Optional<PlaceRow> findDetailById(Integer placeId, boolean includeInactive) {
        String sql = """
                SELECT p.place_id, p.name, p.description, p.construction_year, p.abandonment_year,
                       p.latitude, p.longitude, p.is_active,
                       l.location_id, l.country, l.city, l.district,
                       (SELECT COUNT(*) FROM exploration e WHERE e.place_id = p.place_id) AS exploration_count,
                       (SELECT COUNT(*) FROM media m WHERE m.place_id = p.place_id) AS media_count,
                       (SELECT COUNT(*) FROM restoration_project rp
                         WHERE rp.place_id = p.place_id AND rp.project_status = 'active') AS active_project_count,
                       vcls.legal_category AS current_legal_category,
                       vcls.authority AS current_legal_authority,
                       COALESCE(voh.active_hazard_count, 0) AS active_hazard_count,
                       COALESCE(voh.max_severity_rank, 0) AS max_severity_rank
                  FROM place p
                  JOIN location l ON l.location_id = p.location_id
                  LEFT JOIN v_place_current_legal_status vcls ON vcls.place_id = p.place_id
                  LEFT JOIN v_place_open_hazards voh ON voh.place_id = p.place_id
                 WHERE p.place_id = :placeId
                """ + (includeInactive ? "" : " AND p.is_active = TRUE");

        List<PlaceRow> rows = jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) -> new PlaceRow(
                rs.getInt("place_id"),
                rs.getString("name"),
                rs.getString("description"),
                rs.getObject("construction_year", Integer.class),
                rs.getObject("abandonment_year", Integer.class),
                rs.getBigDecimal("latitude"),
                rs.getBigDecimal("longitude"),
                rs.getBoolean("is_active"),
                rs.getInt("location_id"),
                rs.getString("country"),
                rs.getString("city"),
                rs.getString("district"),
                rs.getLong("exploration_count"),
                rs.getLong("media_count"),
                rs.getLong("active_project_count"),
                rs.getString("current_legal_category"),
                rs.getString("current_legal_authority"),
                rs.getLong("active_hazard_count"),
                rs.getInt("max_severity_rank"),
                null
        ));
        return rows.stream().findFirst();
    }

    public List<PlaceRow> searchPlaces(PlaceSearchFilter filter) {
        StringBuilder where = new StringBuilder(" WHERE 1=1 ");
        MapSqlParameterSource params = new MapSqlParameterSource();
        appendSearchFilters(where, params, filter);

        String sql = """
                SELECT vps.place_id, vps.name, p.description, vps.construction_year, vps.abandonment_year,
                       vps.latitude, vps.longitude, p.is_active,
                       p.location_id, vps.country, vps.city, vps.district,
                       vps.exploration_count, vps.media_count, vps.active_project_count,
                       vcls.legal_category AS current_legal_category,
                       vcls.authority AS current_legal_authority,
                       COALESCE(voh.active_hazard_count, 0) AS active_hazard_count,
                       COALESCE(voh.max_severity_rank, 0) AS max_severity_rank
                  FROM v_place_summary vps
                  JOIN place p ON p.place_id = vps.place_id
                  LEFT JOIN v_place_current_legal_status vcls ON vcls.place_id = vps.place_id
                  LEFT JOIN v_place_open_hazards voh ON voh.place_id = vps.place_id
                """ + where + " ORDER BY vps.place_id DESC LIMIT :limit OFFSET :offset";

        params.addValue("limit", filter.size());
        params.addValue("offset", filter.page() * filter.size());

        return jdbc.query(sql, params, (rs, rowNum) -> new PlaceRow(
                rs.getInt("place_id"),
                rs.getString("name"),
                rs.getString("description"),
                rs.getObject("construction_year", Integer.class),
                rs.getObject("abandonment_year", Integer.class),
                rs.getBigDecimal("latitude"),
                rs.getBigDecimal("longitude"),
                rs.getBoolean("is_active"),
                rs.getInt("location_id"),
                rs.getString("country"),
                rs.getString("city"),
                rs.getString("district"),
                rs.getLong("exploration_count"),
                rs.getLong("media_count"),
                rs.getLong("active_project_count"),
                rs.getString("current_legal_category"),
                rs.getString("current_legal_authority"),
                rs.getLong("active_hazard_count"),
                rs.getInt("max_severity_rank"),
                null
        ));
    }

    public long countPlaces(PlaceSearchFilter filter) {
        StringBuilder where = new StringBuilder(" WHERE 1=1 ");
        MapSqlParameterSource params = new MapSqlParameterSource();
        appendSearchFilters(where, params, filter);

        String sql = """
                SELECT COUNT(*)
                  FROM v_place_summary vps
                  JOIN place p ON p.place_id = vps.place_id
                  LEFT JOIN v_place_current_legal_status vcls ON vcls.place_id = vps.place_id
                  LEFT JOIN v_place_open_hazards voh ON voh.place_id = vps.place_id
                """ + where;
        Long count = jdbc.queryForObject(sql, params, Long.class);
        return count != null ? count : 0L;
    }

    public List<PlaceRow> findNearbyPlaces(double lat, double lon, double radiusKm) {
        String sql = """
                SELECT f.place_id, f.name, f.country, f.city, f.district,
                       f.construction_year, f.abandonment_year,
                       f.latitude, f.longitude, f.distance_km,
                       f.exploration_count, f.media_count, f.active_project_count,
                       f.legal_category, f.active_hazard_count, f.max_severity_rank
                  FROM fn_places_within_radius(:lat, :lon, :radiusKm) f
                """;
        MapSqlParameterSource params = new MapSqlParameterSource()
                .addValue("lat", lat)
                .addValue("lon", lon)
                .addValue("radiusKm", radiusKm);

        return jdbc.query(sql, params, (rs, rowNum) -> new PlaceRow(
                rs.getInt("place_id"),
                rs.getString("name"),
                null,
                rs.getObject("construction_year", Integer.class),
                rs.getObject("abandonment_year", Integer.class),
                rs.getBigDecimal("latitude"),
                rs.getBigDecimal("longitude"),
                true,
                null,
                rs.getString("country"),
                rs.getString("city"),
                rs.getString("district"),
                rs.getLong("exploration_count"),
                rs.getLong("media_count"),
                rs.getLong("active_project_count"),
                rs.getString("legal_category"),
                null,
                rs.getLong("active_hazard_count"),
                rs.getInt("max_severity_rank"),
                rs.getDouble("distance_km")
        ));
    }

    private void appendSearchFilters(StringBuilder where, MapSqlParameterSource params, PlaceSearchFilter f) {
        if (f.name() != null && !f.name().isBlank()) {
            where.append(" AND lower(vps.name) LIKE lower(:namePattern)");
            params.addValue("namePattern", "%" + f.name().trim() + "%");
        }
        if (f.country() != null && !f.country().isBlank()) {
            where.append(" AND lower(vps.country) = lower(:country)");
            params.addValue("country", LocationNormalizer.normalize(f.country()));
        }
        if (f.city() != null && !f.city().isBlank()) {
            where.append(" AND lower(vps.city) = lower(:city)");
            params.addValue("city", LocationNormalizer.normalize(f.city()));
        }
        if (f.tag() != null && !f.tag().isBlank()) {
            where.append("""
                     AND EXISTS (
                         SELECT 1 FROM place_tag pt
                           JOIN tag t ON t.tag_id = pt.tag_id
                          WHERE pt.place_id = vps.place_id
                            AND lower(t.tag_name) = lower(:tag)
                     )
                    """);
            params.addValue("tag", f.tag().trim());
        }
        if (f.minConstructionYear() != null) {
            where.append(" AND vps.construction_year >= :minConstructionYear");
            params.addValue("minConstructionYear", f.minConstructionYear());
        }
        if (f.maxConstructionYear() != null) {
            where.append(" AND vps.construction_year <= :maxConstructionYear");
            params.addValue("maxConstructionYear", f.maxConstructionYear());
        }
        if (f.minAbandonmentYear() != null) {
            where.append(" AND vps.abandonment_year >= :minAbandonmentYear");
            params.addValue("minAbandonmentYear", f.minAbandonmentYear());
        }
        if (f.maxAbandonmentYear() != null) {
            where.append(" AND vps.abandonment_year <= :maxAbandonmentYear");
            params.addValue("maxAbandonmentYear", f.maxAbandonmentYear());
        }
        if (f.hazardSeverity() != null && !f.hazardSeverity().isBlank()) {
            where.append("""
                     AND EXISTS (
                         SELECT 1 FROM hazard_report hr
                          WHERE hr.place_id = vps.place_id
                            AND hr.report_status IN ('open', 'under_review', 'confirmed')
                            AND hr.severity = :hazardSeverity
                     )
                    """);
            params.addValue("hazardSeverity", f.hazardSeverity().trim().toLowerCase());
        }
        if (f.hasOpenHazards() != null) {
            if (f.hasOpenHazards()) {
                where.append(" AND COALESCE(voh.active_hazard_count, 0) > 0");
            } else {
                where.append(" AND COALESCE(voh.active_hazard_count, 0) = 0");
            }
        }
        if (f.legalCategory() != null && !f.legalCategory().isBlank()) {
            where.append(" AND vcls.legal_category = :legalCategory");
            params.addValue("legalCategory", f.legalCategory().trim().toLowerCase());
        }
        if (f.projectStatus() != null && !f.projectStatus().isBlank()) {
            where.append("""
                     AND EXISTS (
                         SELECT 1 FROM restoration_project rp
                          WHERE rp.place_id = vps.place_id
                            AND rp.project_status = :projectStatus
                     )
                    """);
            params.addValue("projectStatus", f.projectStatus().trim().toLowerCase());
        }
    }
}
