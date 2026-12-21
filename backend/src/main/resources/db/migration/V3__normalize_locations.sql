-- =====================================================================
--  V3__normalize_locations.sql
--  Normalize diacritic variants in location (country, city, district)
--  e.g., "İzmir" -> "Izmir", "Aydın" -> "Aydin", "Muğla" -> "Mugla"
--  safely merging duplicate rows and repointing place.location_id.
-- =====================================================================

DO $$
DECLARE
    rec          RECORD;
    v_country    VARCHAR(60);
    v_city       VARCHAR(60);
    v_district   VARCHAR(60);
    v_existing   INTEGER;
BEGIN
    FOR rec IN
        SELECT location_id, country, city, district
          FROM location
         ORDER BY location_id ASC
    LOOP
        v_country := btrim(regexp_replace(
            translate(rec.country,
                'İıŞşĞğÜüÖöÇçÄäËëÏïÉéÈèÊêÁáÀàÂâÓóÒòÔôÚúÙùÛûÑñ',
                'IiSsGgUuOoCcAaEeIiEeEeEeAaAaAaOoOoOoUuUuUuNn'),
            '\s+', ' ', 'g'
        ));
        v_city := btrim(regexp_replace(
            translate(rec.city,
                'İıŞşĞğÜüÖöÇçÄäËëÏïÉéÈèÊêÁáÀàÂâÓóÒòÔôÚúÙùÛûÑñ',
                'IiSsGgUuOoCcAaEeIiEeEeEeAaAaAaOoOoOoUuUuUuNn'),
            '\s+', ' ', 'g'
        ));
        v_district := btrim(regexp_replace(
            translate(rec.district,
                'İıŞşĞğÜüÖöÇçÄäËëÏïÉéÈèÊêÁáÀàÂâÓóÒòÔôÚúÙùÛûÑñ',
                'IiSsGgUuOoCcAaEeIiEeEeEeAaAaAaOoOoOoUuUuUuNn'),
            '\s+', ' ', 'g'
        ));

        IF v_country = rec.country AND v_city = rec.city AND v_district = rec.district THEN
            CONTINUE;
        END IF;

        SELECT location_id INTO v_existing
          FROM location
         WHERE lower(country) = lower(v_country)
           AND lower(city) = lower(v_city)
           AND lower(district) = lower(v_district)
           AND location_id <> rec.location_id
         LIMIT 1;

        IF v_existing IS NOT NULL THEN
            UPDATE place SET location_id = v_existing WHERE location_id = rec.location_id;
            DELETE FROM location WHERE location_id = rec.location_id;
        ELSE
            UPDATE location
               SET country = v_country,
                   city = v_city,
                   district = v_district
             WHERE location_id = rec.location_id;
        END IF;
    END LOOP;
END $$;
