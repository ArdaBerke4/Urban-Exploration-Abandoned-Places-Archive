-- =====================================================================
--  Flyway Migration V2: Proximity SQL Function (FR-26, Phase 2 Table 5)
--  Returns active places within a given radius (km) using the Haversine formula.
-- =====================================================================

CREATE OR REPLACE FUNCTION fn_places_within_radius(
    p_lat DOUBLE PRECISION,
    p_lon DOUBLE PRECISION,
    p_km  DOUBLE PRECISION
)
RETURNS TABLE (
    place_id             INTEGER,
    name                 VARCHAR(150),
    country              VARCHAR(60),
    city                 VARCHAR(60),
    district             VARCHAR(60),
    construction_year    INTEGER,
    abandonment_year     INTEGER,
    latitude             DECIMAL(9,6),
    longitude            DECIMAL(9,6),
    distance_km          DOUBLE PRECISION,
    exploration_count    BIGINT,
    media_count          BIGINT,
    active_project_count BIGINT,
    legal_category       VARCHAR(30),
    active_hazard_count  BIGINT,
    max_severity_rank    INTEGER
)
LANGUAGE sql
STABLE
AS $$
    SELECT vps.place_id,
           vps.name,
           vps.country,
           vps.city,
           vps.district,
           vps.construction_year,
           vps.abandonment_year,
           vps.latitude,
           vps.longitude,
           (6371.0 * 2.0 * ASIN(SQRT(
               POWER(SIN(RADIANS(vps.latitude::DOUBLE PRECISION - p_lat) / 2.0), 2)
               + COS(RADIANS(p_lat)) * COS(RADIANS(vps.latitude::DOUBLE PRECISION))
               * POWER(SIN(RADIANS(vps.longitude::DOUBLE PRECISION - p_lon) / 2.0), 2)
           ))) AS distance_km,
           vps.exploration_count,
           vps.media_count,
           vps.active_project_count,
           vcls.legal_category,
           COALESCE(voh.active_hazard_count, 0) AS active_hazard_count,
           COALESCE(voh.max_severity_rank, 0)   AS max_severity_rank
      FROM v_place_summary vps
      LEFT JOIN v_place_current_legal_status vcls ON vcls.place_id = vps.place_id
      LEFT JOIN v_place_open_hazards voh          ON voh.place_id  = vps.place_id
     WHERE (6371.0 * 2.0 * ASIN(SQRT(
               POWER(SIN(RADIANS(vps.latitude::DOUBLE PRECISION - p_lat) / 2.0), 2)
               + COS(RADIANS(p_lat)) * COS(RADIANS(vps.latitude::DOUBLE PRECISION))
               * POWER(SIN(RADIANS(vps.longitude::DOUBLE PRECISION - p_lon) / 2.0), 2)
           ))) <= p_km
     ORDER BY distance_km ASC, vps.place_id ASC;
$$;
