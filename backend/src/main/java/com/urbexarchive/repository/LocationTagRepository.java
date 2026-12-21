package com.urbexarchive.repository;

import com.urbexarchive.dto.LocationTagDtos;
import com.urbexarchive.util.LocationNormalizer;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;
import java.util.Optional;

@Repository
public class LocationTagRepository {

    private final NamedParameterJdbcTemplate jdbc;

    public LocationTagRepository(NamedParameterJdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public List<LocationTagDtos.LocationResponse> findAllLocations(String country, String city) {
        StringBuilder sql = new StringBuilder("""
                SELECT location_id, country, city, district
                  FROM location
                 WHERE 1=1
                """);
        MapSqlParameterSource params = new MapSqlParameterSource();
        if (country != null && !country.isBlank()) {
            sql.append(" AND lower(country) = lower(:country)");
            params.addValue("country", LocationNormalizer.normalize(country));
        }
        if (city != null && !city.isBlank()) {
            sql.append(" AND lower(city) = lower(:city)");
            params.addValue("city", LocationNormalizer.normalize(city));
        }
        sql.append(" ORDER BY country, city, district");

        return jdbc.query(sql.toString(), params, (rs, rowNum) -> new LocationTagDtos.LocationResponse(
                rs.getInt("location_id"),
                rs.getString("country"),
                rs.getString("city"),
                rs.getString("district")
        ));
    }

    public Optional<LocationTagDtos.LocationResponse> findLocationById(Integer locationId) {
        List<LocationTagDtos.LocationResponse> rows = jdbc.query(
                "SELECT location_id, country, city, district FROM location WHERE location_id = :id",
                Map.of("id", locationId),
                (rs, rowNum) -> new LocationTagDtos.LocationResponse(
                        rs.getInt("location_id"),
                        rs.getString("country"),
                        rs.getString("city"),
                        rs.getString("district")
                )
        );
        return rows.stream().findFirst();
    }

    public Integer findOrCreateLocation(String country, String city, String district) {
        String c = LocationNormalizer.normalize(country);
        String ci = LocationNormalizer.normalize(city);
        String d = LocationNormalizer.normalize(district);

        List<Integer> existing = jdbc.query(
                """
                SELECT location_id FROM location
                 WHERE lower(country) = lower(:country)
                   AND lower(city) = lower(:city)
                   AND lower(district) = lower(:district)
                """,
                Map.of("country", c, "city", ci, "district", d),
                (rs, rowNum) -> rs.getInt("location_id")
        );
        if (!existing.isEmpty()) {
            return existing.get(0);
        }

        return jdbc.queryForObject(
                """
                INSERT INTO location (country, city, district)
                VALUES (:country, :city, :district)
                RETURNING location_id
                """,
                Map.of("country", c, "city", ci, "district", d),
                Integer.class
        );
    }

    public List<LocationTagDtos.TagResponse> findAllTags() {
        return jdbc.query(
                "SELECT tag_id, tag_name FROM tag ORDER BY tag_name",
                Map.of(),
                (rs, rowNum) -> new LocationTagDtos.TagResponse(rs.getInt("tag_id"), rs.getString("tag_name"))
        );
    }

    public Optional<LocationTagDtos.TagResponse> findTagById(Integer tagId) {
        List<LocationTagDtos.TagResponse> rows = jdbc.query(
                "SELECT tag_id, tag_name FROM tag WHERE tag_id = :id",
                Map.of("id", tagId),
                (rs, rowNum) -> new LocationTagDtos.TagResponse(rs.getInt("tag_id"), rs.getString("tag_name"))
        );
        return rows.stream().findFirst();
    }

    public Integer findOrCreateTag(String tagName) {
        String normalized = tagName.trim().toLowerCase();
        List<Integer> existing = jdbc.query(
                "SELECT tag_id FROM tag WHERE lower(tag_name) = lower(:tagName)",
                Map.of("tagName", normalized),
                (rs, rowNum) -> rs.getInt("tag_id")
        );
        if (!existing.isEmpty()) {
            return existing.get(0);
        }
        return jdbc.queryForObject(
                "INSERT INTO tag (tag_name) VALUES (:tagName) RETURNING tag_id",
                Map.of("tagName", normalized),
                Integer.class
        );
    }

    public List<LocationTagDtos.TagResponse> findTagsByPlaceId(Integer placeId) {
        String sql = """
                SELECT t.tag_id, t.tag_name
                  FROM place_tag pt
                  JOIN tag t ON t.tag_id = pt.tag_id
                 WHERE pt.place_id = :placeId
                 ORDER BY t.tag_name
                """;
        return jdbc.query(sql, Map.of("placeId", placeId), (rs, rowNum) ->
                new LocationTagDtos.TagResponse(rs.getInt("tag_id"), rs.getString("tag_name")));
    }

    public void attachTagToPlace(Integer placeId, Integer tagId) {
        jdbc.update(
                """
                INSERT INTO place_tag (place_id, tag_id)
                VALUES (:placeId, :tagId)
                ON CONFLICT (place_id, tag_id) DO NOTHING
                """,
                Map.of("placeId", placeId, "tagId", tagId)
        );
    }

    public int detachTagFromPlace(Integer placeId, Integer tagId) {
        return jdbc.update(
                "DELETE FROM place_tag WHERE place_id = :placeId AND tag_id = :tagId",
                Map.of("placeId", placeId, "tagId", tagId)
        );
    }
}
