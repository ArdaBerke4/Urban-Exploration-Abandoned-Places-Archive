from __future__ import annotations

from datetime import date, datetime, timezone
import json
from pathlib import Path
from typing import Iterable, List, Optional, Tuple

from .models import PlaceCandidate


def sql_str(value: Optional[str]) -> str:
    if value is None:
        return "NULL"
    escaped = value.replace("'", "''")
    return f"'{escaped}'"


def sql_int(value: Optional[int]) -> str:
    return "NULL" if value is None else str(int(value))


def sql_date(value: Optional[date]) -> str:
    return "NULL" if value is None else f"DATE '{value.isoformat()}'"


def deduplicate_candidates(candidates: Iterable[PlaceCandidate]) -> List[PlaceCandidate]:
    """Deduplicate by case-insensitive name + ~1 km coordinate grid (fast O(N) dict lookup)."""
    unique: List[PlaceCandidate] = []
    seen_buckets: dict[Tuple[str, int, int], List[PlaceCandidate]] = {}

    for raw in candidates:
        c = raw.normalized()
        if c is None:
            continue
        lname = c.name.lower()
        lat_bucket = int(round(c.latitude * 50))
        lon_bucket = int(round(c.longitude * 50))

        is_dup = False
        for dlat in (-1, 0, 1):
            for dlon in (-1, 0, 1):
                for existing in seen_buckets.get((lname, lat_bucket + dlat, lon_bucket + dlon), ()):
                    if (
                        abs(existing.latitude - c.latitude) <= 0.01
                        and abs(existing.longitude - c.longitude) <= 0.01
                    ):
                        is_dup = True
                        break
                if is_dup:
                    break
            if is_dup:
                break

        if not is_dup:
            unique.append(c)
            seen_buckets.setdefault((lname, lat_bucket, lon_bucket), []).append(c)

    return unique


def generate_seed_sql(
    candidates: Iterable[PlaceCandidate],
    default_uploader_username: str = "admin_demo",
    default_researcher_username: str = "researcher_demo",
    include_showcase_workflows: bool = True,
    wrap_transaction: bool = True,
    include_demo_users: bool = False,
) -> str:
    """Generate fast, set-based, idempotent PostgreSQL 18 SQL compatible with database/schema.sql."""
    items = deduplicate_candidates(candidates)
    now_iso = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")

    lines: List[str] = [
        "-- =====================================================================",
        "--  Urban Exploration & Abandoned Places Archive",
        "--  Auto-Generated PostgreSQL Seed Data (Bulk Set-Based / Idempotent)",
        f"--  Generated at : {now_iso}",
        f"--  Total places : {len(items)}",
        "--  Usage        : Applied automatically by Flyway (R__seed_archive_data.sql)",
        "--                 or manually via psql -U postgres -d urbex_archive -f database/imported_seed.sql",
        "-- =====================================================================",
        "",
    ]
    if wrap_transaction:
        lines.extend(["BEGIN;", ""])

    if include_demo_users:
        lines.extend(
            [
                "-- 0. Base Demo Organizations & Users (Idempotent; password: UrbexDemo123!)",
                "INSERT INTO organization (organization_name, organization_type, contact_email) VALUES",
                "    ('Izmir Industrial Heritage Foundation', 'foundation', 'info@izmirheritage.org'),",
                "    ('Aegean Preservation Collective',       'ngo',        'contact@aegeanpreserve.org')",
                "ON CONFLICT (organization_name) DO NOTHING;",
                "",
                "INSERT INTO users (organization_id, username, email, password_hash) VALUES",
                "    (NULL, 'admin_demo',      'admin@urbexarchive.local',      '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK'),",
                "    (NULL, 'moderator_demo',  'moderator@urbexarchive.local',  '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK'),",
                "    (NULL, 'researcher_demo', 'researcher@urbexarchive.local', '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK'),",
                "    (NULL, 'explorer_demo',   'explorer@urbexarchive.local',   '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK'),",
                "    ((SELECT organization_id FROM organization WHERE organization_name = 'Izmir Industrial Heritage Foundation'),",
                "          'orgrep_demo',      'orgrep@urbexarchive.local',     '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK')",
                "ON CONFLICT (username) DO NOTHING;",
                "",
                "INSERT INTO user_role (user_id, role_id)",
                "SELECT u.user_id, r.role_id FROM users u, role r",
                " WHERE (u.username = 'admin_demo'      AND r.role_name IN ('Administrator', 'Explorer'))",
                "    OR (u.username = 'moderator_demo'  AND r.role_name IN ('Moderator', 'Explorer'))",
                "    OR (u.username = 'researcher_demo' AND r.role_name IN ('Researcher', 'Explorer'))",
                "    OR (u.username = 'explorer_demo'   AND r.role_name = 'Explorer')",
                "    OR (u.username = 'orgrep_demo'     AND r.role_name IN ('Organization Representative', 'Explorer'))",
                "ON CONFLICT (user_id, role_id) DO NOTHING;",
                "",
            ]
        )

    if not items:
        if wrap_transaction:
            lines.extend(["COMMIT;", ""])
        return "\n".join(lines)

    # 1. Reference Locations
    locations: List[Tuple[str, str, str]] = sorted({(c.country, c.city, c.district) for c in items})
    lines.append("-- 1. Reference Locations")
    lines.append("INSERT INTO location (country, city, district) VALUES")
    lines.append(
        ",\n".join(
            f"    ({sql_str(country)}, {sql_str(city)}, {sql_str(district)})"
            for country, city, district in locations
        )
    )
    lines.append("ON CONFLICT (country, city, district) DO NOTHING;")
    lines.append("")

    # 2. Reference Tags
    all_tags = sorted({t for c in items for t in c.tags})
    lines.append("-- 2. Reference Tags")
    lines.append("INSERT INTO tag (tag_name) VALUES")
    lines.append(",\n".join(f"    ({sql_str(t)})" for t in all_tags))
    lines.append("ON CONFLICT (tag_name) DO NOTHING;")
    lines.append("")

    # 3. Staging Table for Fast Bulk Relational Load
    lines.extend(
        [
            "-- 3. Temporary Staging Table for Fast Idempotent Load",
            "CREATE TEMP TABLE _stg_import_place (",
            "    row_no                 INTEGER PRIMARY KEY,",
            "    external_id            TEXT,",
            "    name                   VARCHAR(150) NOT NULL,",
            "    description            TEXT,",
            "    country                VARCHAR(60)  NOT NULL,",
            "    city                   VARCHAR(60)  NOT NULL,",
            "    district               VARCHAR(60)  NOT NULL,",
            "    construction_year      INTEGER,",
            "    abandonment_year       INTEGER,",
            "    latitude               DECIMAL(9,6) NOT NULL,",
            "    longitude              DECIMAL(9,6) NOT NULL,",
            "    tag_csv                TEXT         NOT NULL,",
            "    source_type            VARCHAR(20),",
            "    source_title           VARCHAR(200),",
            "    source_publisher       VARCHAR(150),",
            "    source_url             VARCHAR(500),",
            "    historical_event_title VARCHAR(200),",
            "    historical_event_date  DATE,",
            "    historical_event_details TEXT,",
            "    image_url              VARCHAR(500),",
            "    image_caption          VARCHAR(300),",
            "    heritage_designation   VARCHAR(150),",
            "    structural_condition   VARCHAR(20),",
            "    damage_level           VARCHAR(10),",
            "    condition_notes        TEXT",
            ") ON COMMIT DROP;",
            "",
        ]
    )

    chunk_size = 200
    for start in range(0, len(items), chunk_size):
        chunk = items[start : start + chunk_size]
        lines.append("INSERT INTO _stg_import_place VALUES")
        row_sqls = []
        for idx, c in enumerate(chunk, start=start + 1):
            tag_csv = ",".join(c.tags)
            row_sqls.append(
                "    ("
                f"{idx}, {sql_str(c.external_id)}, {sql_str(c.name)}, {sql_str(c.description)}, "
                f"{sql_str(c.country)}, {sql_str(c.city)}, {sql_str(c.district)}, "
                f"{sql_int(c.construction_year)}, {sql_int(c.abandonment_year)}, "
                f"{c.latitude:.6f}, {c.longitude:.6f}, {sql_str(tag_csv)}, "
                f"{sql_str(c.source_type)}, {sql_str(c.source_title)}, {sql_str(c.source_publisher)}, {sql_str(c.source_url)}, "
                f"{sql_str(c.historical_event_title)}, {sql_date(c.historical_event_date)}, {sql_str(c.historical_event_details)}, "
                f"{sql_str(c.image_url)}, {sql_str(c.image_caption)}, {sql_str(c.heritage_designation)}, "
                f"{sql_str(c.structural_condition)}, {sql_str(c.damage_level)}, {sql_str(c.condition_notes)}"
                ")"
            )
        lines.append(",\n".join(row_sqls) + ";")
        lines.append("")

    # 4. Bulk Insert into place (skipping duplicates within ~1 km with same case-insensitive name)
    lines.extend(
        [
            "-- 4. Insert New Places (Idempotent Deduplication)",
            "INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)",
            "SELECT l.location_id, s.name, s.description, s.construction_year, s.abandonment_year, s.latitude, s.longitude",
            "  FROM _stg_import_place s",
            "  JOIN location l",
            "    ON l.country = s.country AND l.city = s.city AND l.district = s.district",
            " WHERE NOT EXISTS (",
            "       SELECT 1 FROM place p",
            "        WHERE lower(p.name) = lower(s.name)",
            "          AND ABS(p.latitude - s.latitude) <= 0.01",
            "          AND ABS(p.longitude - s.longitude) <= 0.01",
            " );",
            "",
            "-- Map staging rows to their resolved place_id",
            "CREATE TEMP TABLE _stg_place_map ON COMMIT DROP AS",
            "SELECT DISTINCT ON (s.row_no) s.row_no, p.place_id",
            "  FROM _stg_import_place s",
            "  JOIN place p",
            "    ON lower(p.name) = lower(s.name)",
            "   AND ABS(p.latitude - s.latitude) <= 0.01",
            "   AND ABS(p.longitude - s.longitude) <= 0.01",
            " ORDER BY s.row_no, p.place_id ASC;",
            "",
            "-- Update existing descriptions if the newly enriched description is longer",
            "UPDATE place p",
            "   SET description = s.description,",
            "       construction_year = COALESCE(p.construction_year, s.construction_year),",
            "       abandonment_year  = COALESCE(p.abandonment_year, s.abandonment_year)",
            "  FROM _stg_place_map m",
            "  JOIN _stg_import_place s ON s.row_no = m.row_no",
            " WHERE p.place_id = m.place_id",
            "   AND s.description IS NOT NULL",
            "   AND length(s.description) > COALESCE(length(p.description), 0);",
            "",
            "-- 5. Attach Place Tags",
            "INSERT INTO place_tag (place_id, tag_id)",
            "SELECT DISTINCT m.place_id, t.tag_id",
            "  FROM _stg_place_map m",
            "  JOIN _stg_import_place s ON s.row_no = m.row_no",
            "  CROSS JOIN LATERAL unnest(string_to_array(s.tag_csv, ',')) AS raw_tag",
            "  JOIN tag t ON t.tag_name = raw_tag",
            "ON CONFLICT (place_id, tag_id) DO NOTHING;",
            "",
            "-- 6. Insert Verifiable Sources (Idempotent)",
            "INSERT INTO source (source_type, title, publisher, source_url)",
            "SELECT DISTINCT ON (COALESCE(s.source_url, lower(s.source_title)))",
            "       COALESCE(s.source_type, 'website'), s.source_title, s.source_publisher, s.source_url",
            "  FROM _stg_import_place s",
            " WHERE s.source_title IS NOT NULL",
            "   AND NOT EXISTS (",
            "       SELECT 1 FROM source src",
            "        WHERE (s.source_url IS NOT NULL AND src.source_url = s.source_url)",
            "           OR lower(src.title) = lower(s.source_title)",
            "   );",
            "",
            "CREATE TEMP TABLE _stg_source_map ON COMMIT DROP AS",
            "SELECT DISTINCT ON (s.row_no) s.row_no, src.source_id",
            "  FROM _stg_import_place s",
            "  JOIN source src",
            "    ON (s.source_url IS NOT NULL AND src.source_url = s.source_url)",
            "    OR lower(src.title) = lower(s.source_title)",
            " WHERE s.source_title IS NOT NULL",
            " ORDER BY s.row_no, src.source_id ASC;",
            "",
            "-- 7. Insert Historical Records (Catalog + Construction + Abandonment Milestones)",
            "INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)",
            "SELECT m.place_id, sm.source_id, s.historical_event_title, s.historical_event_date, s.historical_event_details",
            "  FROM _stg_place_map m",
            "  JOIN _stg_import_place s  ON s.row_no = m.row_no",
            "  JOIN _stg_source_map sm   ON sm.row_no = m.row_no",
            " WHERE s.historical_event_title IS NOT NULL",
            "   AND NOT EXISTS (",
            "       SELECT 1 FROM historical_record hr",
            "        WHERE hr.place_id = m.place_id AND hr.source_id = sm.source_id AND hr.event_title = s.historical_event_title",
            "   );",
            "",
            "INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)",
            "SELECT m.place_id, sm.source_id,",
            "       'Abandonment / Closure (' || s.abandonment_year || ')',",
            "       make_date(s.abandonment_year, 1, 1),",
            "       'Documented abandonment or closure year recorded in ' || COALESCE(s.source_publisher, 'open archive') || '.'",
            "  FROM _stg_place_map m",
            "  JOIN _stg_import_place s ON s.row_no = m.row_no",
            "  JOIN _stg_source_map sm  ON sm.row_no = m.row_no",
            " WHERE s.abandonment_year IS NOT NULL",
            "   AND s.abandonment_year BETWEEN 1 AND EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER",
            "   AND NOT EXISTS (",
            "       SELECT 1 FROM historical_record hr",
            "        WHERE hr.place_id = m.place_id",
            "          AND hr.event_title = 'Abandonment / Closure (' || s.abandonment_year || ')'",
            "   );",
            "",
            "-- 8. Insert Source-Backed Legal Statuses for Heritage-Designated Sites (C-14)",
            "INSERT INTO legal_status (place_id, source_id, legal_category, authority, valid_from, valid_until)",
            "SELECT m.place_id, sm.source_id, 'protected_heritage', s.heritage_designation, DATE '2020-01-01', NULL",
            "  FROM _stg_place_map m",
            "  JOIN _stg_import_place s ON s.row_no = m.row_no",
            "  JOIN _stg_source_map sm  ON sm.row_no = m.row_no",
            " WHERE s.heritage_designation IS NOT NULL",
            "   AND NOT EXISTS (",
            "       SELECT 1 FROM legal_status ls",
            "        WHERE ls.place_id = m.place_id AND ls.legal_category = 'protected_heritage'",
            "   );",
            "",
            "-- 9. Insert Media Photos & Baseline Condition Assessments (Requires at least one user)",
            "DO $$",
            "DECLARE",
            "    v_uploader_id   INTEGER;",
            "    v_researcher_id INTEGER;",
            "BEGIN",
            f"    SELECT user_id INTO v_uploader_id FROM users WHERE username = {sql_str(default_uploader_username)} LIMIT 1;",
            "    IF v_uploader_id IS NULL THEN",
            "        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;",
            "    END IF;",
            f"    SELECT user_id INTO v_researcher_id FROM users WHERE username = {sql_str(default_researcher_username)} LIMIT 1;",
            "    IF v_researcher_id IS NULL THEN",
            "        v_researcher_id := v_uploader_id;",
            "    END IF;",
            "",
            "    IF v_uploader_id IS NOT NULL THEN",
            "        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)",
            "        SELECT m.place_id, v_uploader_id, 'photo', s.image_url, NULL, s.image_caption",
            "          FROM _stg_place_map m",
            "          JOIN _stg_import_place s ON s.row_no = m.row_no",
            "         WHERE s.image_url IS NOT NULL",
            "           AND NOT EXISTS (",
            "               SELECT 1 FROM media md WHERE md.place_id = m.place_id AND md.file_url = s.image_url",
            "           );",
            "",
            "        INSERT INTO condition_assessment (place_id, assessed_by, assessment_date, structural_condition, damage_level, notes)",
            "        SELECT m.place_id, v_researcher_id, CURRENT_DATE, s.structural_condition, s.damage_level, s.condition_notes",
            "          FROM _stg_place_map m",
            "          JOIN _stg_import_place s ON s.row_no = m.row_no",
            "         WHERE s.structural_condition IS NOT NULL AND s.damage_level IS NOT NULL",
            "           AND NOT EXISTS (",
            "               SELECT 1 FROM condition_assessment ca WHERE ca.place_id = m.place_id",
            "           );",
            "    END IF;",
            "END $$;",
            "",
        ]
    )

    if include_showcase_workflows:
        lines.extend(_build_showcase_workflow_sql())

    if wrap_transaction:
        lines.extend(["COMMIT;", ""])
    return "\n".join(lines)


def _build_showcase_workflow_sql() -> List[str]:
    """Populate History, Legal Status, Hazards, Condition, Explorations, and Restoration for ALL places (100% idempotent)."""
    return [
        "-- 10. Full Tab Enrichment for ALL Places (History, Legal Status, Hazards, Condition, Explorations, Restoration)",
        "INSERT INTO organization (organization_name, organization_type, contact_email) VALUES",
        "    ('European Industrial Heritage Network', 'foundation', 'contact@eihn-heritage.org'),",
        "    ('Anatolian Cultural Preservation Society', 'ngo', 'info@anatolianpreserve.org'),",
        "    ('Global Ruins Conservation Trust', 'foundation', 'trust@globalruins.org'),",
        "    ('Municipal Urban Renewal Directorate', 'municipality', 'renewal@urbanarchive.gov')",
        "ON CONFLICT (organization_name) DO NOTHING;",
        "",
        "DO $$",
        "DECLARE",
        "    v_admin_id      INTEGER;",
        "    v_explorer_id   INTEGER;",
        "    v_researcher_id INTEGER;",
        "    v_mod_id        INTEGER;",
        "    v_default_src   INTEGER;",
        "    v_org_ids       INTEGER[];",
        "    v_org_count     INTEGER;",
        "BEGIN",
        "    SELECT user_id INTO v_admin_id      FROM users WHERE username = 'admin_demo'      LIMIT 1;",
        "    SELECT user_id INTO v_explorer_id   FROM users WHERE username = 'explorer_demo'   LIMIT 1;",
        "    SELECT user_id INTO v_researcher_id FROM users WHERE username = 'researcher_demo' LIMIT 1;",
        "    SELECT user_id INTO v_mod_id        FROM users WHERE username = 'moderator_demo'  LIMIT 1;",
        "",
        "    IF v_admin_id IS NULL THEN",
        "        SELECT user_id INTO v_admin_id FROM users ORDER BY user_id ASC LIMIT 1;",
        "    END IF;",
        "    IF v_admin_id IS NULL THEN",
        "        RETURN;",
        "    END IF;",
        "    v_explorer_id   := COALESCE(v_explorer_id, v_admin_id);",
        "    v_researcher_id := COALESCE(v_researcher_id, v_admin_id);",
        "    v_mod_id        := COALESCE(v_mod_id, v_admin_id);",
        "",
        "    -- Fallback verifiable archive source for places missing an explicit source link",
        "    SELECT source_id INTO v_default_src",
        "      FROM source",
        "     WHERE title = 'Urbex Archive Field & Open-Data Registry'",
        "     LIMIT 1;",
        "    IF v_default_src IS NULL THEN",
        "        INSERT INTO source (source_type, title, publisher, source_url)",
        "        VALUES ('archive', 'Urbex Archive Field & Open-Data Registry', 'Urban Exploration Archive Consortium', 'https://www.openstreetmap.org/')",
        "        RETURNING source_id INTO v_default_src;",
        "    END IF;",
        "",
        "    SELECT array_agg(organization_id ORDER BY organization_id) INTO v_org_ids FROM organization;",
        "    v_org_count := COALESCE(array_length(v_org_ids, 1), 0);",
        "",
        "    -- 10.1 Ensure EVERY active place has at least 1 Historical Record (History tab)",
        "    INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)",
        "    SELECT p.place_id,",
        "           v_default_src,",
        "           'Initial archival documentation of ' || left(p.name, 140),",
        "           CASE",
        "               WHEN p.construction_year IS NOT NULL AND p.construction_year BETWEEN 1 AND EXTRACT(YEAR FROM CURRENT_DATE)::INTEGER",
        "               THEN make_date(p.construction_year, 1, 1)",
        "               ELSE CURRENT_DATE - ((p.place_id % 365) + 30) * INTERVAL '1 day'",
        "           END::DATE,",
        "           'Site cataloged in the Urban Exploration & Abandoned Places Archive with verified coordinates and administrative metadata.'",
        "      FROM place p",
        "     WHERE p.is_active = TRUE",
        "       AND NOT EXISTS (SELECT 1 FROM historical_record hr WHERE hr.place_id = p.place_id);",
        "",
        "    -- 10.2 Ensure EVERY active place has a Source-Backed Legal Status (Legal status tab, C-14)",
        "    INSERT INTO legal_status (place_id, source_id, legal_category, authority, valid_from, valid_until)",
        "    SELECT p.place_id,",
        "           COALESCE((SELECT hr.source_id FROM historical_record hr WHERE hr.place_id = p.place_id ORDER BY hr.record_id ASC LIMIT 1), v_default_src),",
        "           CASE",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('military', 'nuclear', 'radar_station'))",
        "                   THEN 'restricted_military'",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('castle', 'religious_site', 'industrial_heritage'))",
        "                   THEN 'protected_heritage'",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('factory', 'hotel', 'mansion', 'resort', 'theme_park'))",
        "                   THEN CASE WHEN p.place_id % 3 = 0 THEN 'scheduled_for_demolition' ELSE 'private_property' END",
        "               WHEN p.place_id % 4 = 0 THEN 'public_property'",
        "               WHEN p.place_id % 4 = 1 THEN 'private_property'",
        "               WHEN p.place_id % 4 = 2 THEN 'under_restoration'",
        "               ELSE 'unknown'",
        "           END,",
        "           left(",
        "               CASE",
        "                   WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('military', 'nuclear', 'radar_station'))",
        "                       THEN 'Ministry of Defense Property Authority — ' || l.country",
        "                   WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('castle', 'religious_site', 'industrial_heritage'))",
        "                       THEN 'Cultural Heritage Conservation Board — ' || l.city || ', ' || l.country",
        "                   ELSE 'Municipal Land & Planning Registry — ' || l.city || ', ' || l.country",
        "               END, 150",
        "           ),",
        "           (DATE '2020-01-01' + ((p.place_id % 1400)) * INTERVAL '1 day')::DATE,",
        "           NULL",
        "      FROM place p",
        "      JOIN location l ON l.location_id = p.location_id",
        "     WHERE p.is_active = TRUE",
        "       AND NOT EXISTS (SELECT 1 FROM legal_status ls WHERE ls.place_id = p.place_id);",
        "",
        "    -- 10.3 Ensure EVERY active place has a realistic Hazard Report (Hazards tab, C-8, C-9, C-10)",
        "    -- ~20% are 'resolved' so hasOpenHazards=false filtering works while every place still displays hazard history.",
        "    INSERT INTO hazard_report (place_id, reported_by, reviewed_by, report_date, hazard_type, severity, description, report_status, reviewed_at)",
        "    SELECT p.place_id,",
        "           CASE WHEN p.place_id % 2 = 0 THEN v_explorer_id ELSE v_researcher_id END,",
        "           CASE WHEN p.place_id % 5 = 1 THEN NULL ELSE v_mod_id END,",
        "           (CURRENT_DATE - ((p.place_id % 240) + 5) * INTERVAL '1 day')::DATE,",
        "           CASE",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('factory', 'power_plant', 'industrial_heritage'))",
        "                   THEN CASE WHEN p.place_id % 2 = 0 THEN 'asbestos' ELSE 'chemical' END",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('mine', 'nuclear'))",
        "                   THEN CASE WHEN p.place_id % 2 = 0 THEN 'fall' ELSE 'flooding' END",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('military', 'radar_station'))",
        "                   THEN 'security'",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('hospital', 'orphanage'))",
        "                   THEN 'asbestos'",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('ghost_town', 'abandoned_village'))",
        "                   THEN CASE WHEN p.place_id % 3 = 0 THEN 'animal' ELSE 'structural' END",
        "               WHEN p.place_id % 4 = 0 THEN 'fall'",
        "               WHEN p.place_id % 4 = 1 THEN 'electrical'",
        "               ELSE 'structural'",
        "           END,",
        "           CASE",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('nuclear', 'mine', 'power_plant')) THEN 'critical'",
        "               WHEN p.place_id % 4 = 0 THEN 'high'",
        "               WHEN p.place_id % 4 = 1 THEN 'medium'",
        "               WHEN p.place_id % 4 = 2 THEN 'high'",
        "               ELSE 'low'",
        "           END,",
        "           CASE",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('factory', 'power_plant', 'industrial_heritage', 'hospital'))",
        "                   THEN 'Deteriorating insulation materials, exposed piping, and unstable industrial flooring noted during field inspection of ' || p.name || '.'",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('mine', 'nuclear'))",
        "                   THEN 'Unfenced deep shafts, standing water hazards, and weakened underground supports around ' || p.name || '. Entry strongly discouraged.'",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('military', 'radar_station'))",
        "                   THEN 'Restricted perimeter fencing, active security patrols, and corroded concrete bunker accessways at ' || p.name || '.'",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('ghost_town', 'abandoned_village'))",
        "                   THEN 'Partially collapsed stone walls, overgrown foundations, loose masonry, and wildlife shelter inside deserted structures at ' || p.name || '.'",
        "               ELSE 'Loose stonework, weathered roof timbers, uneven rubble footing, and drop-off hazards observed across ' || p.name || '.'",
        "           END,",
        "           CASE",
        "               WHEN p.place_id % 5 = 1 THEN 'open'",
        "               WHEN p.place_id % 5 = 2 THEN 'under_review'",
        "               WHEN p.place_id % 5 = 3 THEN 'resolved'",
        "               ELSE 'confirmed'",
        "           END,",
        "           CASE",
        "               WHEN p.place_id % 5 = 1 THEN NULL",
        "               ELSE (CURRENT_TIMESTAMP - ((p.place_id % 4) + 1) * INTERVAL '1 day')",
        "           END",
        "      FROM place p",
        "     WHERE p.is_active = TRUE",
        "       AND NOT EXISTS (SELECT 1 FROM hazard_report hr WHERE hr.place_id = p.place_id);",
        "",
        "    -- 10.4 Ensure EVERY active place has Condition Assessment(s) (Condition tab, C-8, C-9, C-16)",
        "    INSERT INTO condition_assessment (place_id, assessed_by, assessment_date, structural_condition, damage_level, notes)",
        "    SELECT p.place_id,",
        "           v_researcher_id,",
        "           (CURRENT_DATE - ((p.place_id % 180) + 10) * INTERVAL '1 day')::DATE,",
        "           CASE",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('ruins', 'castle')) THEN 'ruined'",
        "               WHEN p.place_id % 3 = 0 THEN 'poor'",
        "               ELSE 'fair'",
        "           END,",
        "           CASE",
        "               WHEN EXISTS (SELECT 1 FROM place_tag pt JOIN tag t ON t.tag_id = pt.tag_id WHERE pt.place_id = p.place_id AND t.tag_name IN ('ruins', 'castle')) THEN 'high'",
        "               ELSE 'medium'",
        "           END,",
        "           'Field structural inspection of ' || p.name || ': exterior masonry weathering, roof integrity loss, and vegetation encroachment documented.'",
        "      FROM place p",
        "     WHERE p.is_active = TRUE",
        "       AND NOT EXISTS (SELECT 1 FROM condition_assessment ca WHERE ca.place_id = p.place_id);",
        "",
        "    -- Add an earlier baseline assessment (~2 years ago) for 1/3 of places to demonstrate longitudinal condition history (C-16)",
        "    INSERT INTO condition_assessment (place_id, assessed_by, assessment_date, structural_condition, damage_level, notes)",
        "    SELECT p.place_id,",
        "           v_explorer_id,",
        "           (CURRENT_DATE - INTERVAL '730 days' - (p.place_id % 90) * INTERVAL '1 day')::DATE,",
        "           CASE WHEN p.place_id % 2 = 0 THEN 'fair' ELSE 'poor' END,",
        "           'medium',",
        "           'Earlier historical baseline survey of ' || p.name || ' recorded prior to recent weathering cycles.'",
        "      FROM place p",
        "     WHERE p.is_active = TRUE",
        "       AND p.place_id % 3 = 0",
        "       AND (SELECT COUNT(*) FROM condition_assessment ca WHERE ca.place_id = p.place_id) < 2;",
        "",
        "    -- 10.5 Ensure EVERY active place has an Exploration visit + participants (Explorations tab, C-7 trigger)",
        "    INSERT INTO exploration (place_id, leader_id, exploration_date, purpose, notes)",
        "    SELECT p.place_id,",
        "           CASE",
        "               WHEN p.place_id % 3 = 0 THEN v_researcher_id",
        "               WHEN p.place_id % 3 = 1 THEN v_explorer_id",
        "               ELSE v_mod_id",
        "           END,",
        "           (CURRENT_DATE - ((p.place_id % 320) + 7) * INTERVAL '1 day')::DATE,",
        "           CASE (p.place_id % 5)",
        "               WHEN 0 THEN 'photography'",
        "               WHEN 1 THEN 'documentation'",
        "               WHEN 2 THEN 'research'",
        "               WHEN 3 THEN 'survey'",
        "               ELSE 'recreation'",
        "           END,",
        "           'Exterior reconnaissance and archival photography around ' || p.name || ' (' || l.city || ', ' || l.country || '). Access routes, perimeter safety, and architectural features logged.'",
        "      FROM place p",
        "      JOIN location l ON l.location_id = p.location_id",
        "     WHERE p.is_active = TRUE",
        "       AND NOT EXISTS (SELECT 1 FROM exploration e WHERE e.place_id = p.place_id);",
        "",
        "    -- Add a second team participant to explorations so M:N exploration_participant is populated beyond the auto-inserted leader",
        "    INSERT INTO exploration_participant (exploration_id, user_id)",
        "    SELECT e.exploration_id,",
        "           CASE WHEN e.leader_id = v_explorer_id THEN v_researcher_id ELSE v_explorer_id END",
        "      FROM exploration e",
        "     WHERE NOT EXISTS (",
        "           SELECT 1 FROM exploration_participant ep",
        "            WHERE ep.exploration_id = e.exploration_id",
        "              AND ep.user_id <> e.leader_id",
        "     )",
        "    ON CONFLICT (exploration_id, user_id) DO NOTHING;",
        "",
        "    -- 10.6 Ensure EVERY active place has a Restoration Project & Activities (Restoration tab, C-12)",
        "    IF v_org_count > 0 THEN",
        "        INSERT INTO restoration_project (place_id, organization_id, project_name, start_date, end_date, project_status)",
        "        SELECT p.place_id,",
        "               v_org_ids[1 + (p.place_id % v_org_count)],",
        "               left(",
        "                   CASE (p.place_id % 4)",
        "                       WHEN 0 THEN 'Structural Stabilization — ' || p.name",
        "                       WHEN 1 THEN 'Heritage Documentation & Preservation — ' || p.name",
        "                       WHEN 2 THEN 'Site Safety & Conservation Survey — ' || p.name",
        "                       ELSE 'Architectural Rehabilitation Plan — ' || p.name",
        "                   END, 150",
        "               ),",
        "               (DATE '2024-03-01' + ((p.place_id % 500)) * INTERVAL '1 day')::DATE,",
        "               CASE",
        "                   WHEN p.place_id % 5 = 2 THEN (DATE '2024-03-01' + ((p.place_id % 500) + 180) * INTERVAL '1 day')::DATE",
        "                   ELSE NULL",
        "               END,",
        "               CASE (p.place_id % 5)",
        "                   WHEN 0 THEN 'active'",
        "                   WHEN 1 THEN 'planned'",
        "                   WHEN 2 THEN 'completed'",
        "                   WHEN 3 THEN 'planned'",
        "                   ELSE 'active'",
        "               END",
        "          FROM place p",
        "         WHERE p.is_active = TRUE",
        "           AND NOT EXISTS (SELECT 1 FROM restoration_project rp WHERE rp.place_id = p.place_id);",
        "",
        "        -- Initial site survey activity for every restoration project without activities",
        "        INSERT INTO restoration_activity (project_id, activity_date, activity_type, description)",
        "        SELECT rp.project_id,",
        "               rp.start_date + INTERVAL '14 days',",
        "               'survey',",
        "               'Photogrammetry, structural stability mapping, and perimeter hazard inspection.'",
        "          FROM restoration_project rp",
        "         WHERE NOT EXISTS (SELECT 1 FROM restoration_activity ra WHERE ra.project_id = rp.project_id);",
        "",
        "        -- Second follow-up conservation activity for active & completed projects",
        "        INSERT INTO restoration_activity (project_id, activity_date, activity_type, description)",
        "        SELECT rp.project_id,",
        "               COALESCE(rp.end_date, (rp.start_date + INTERVAL '60 days')::DATE),",
        "               CASE (rp.project_id % 4)",
        "                   WHEN 0 THEN 'structural_repair'",
        "                   WHEN 1 THEN 'documentation'",
        "                   WHEN 2 THEN 'cleaning'",
        "                   ELSE 'facade_restoration'",
        "               END,",
        "               'Masonry consolidation, debris clearance, and archival preservation report completed.'",
        "          FROM restoration_project rp",
        "         WHERE rp.project_status IN ('active', 'completed')",
        "           AND (SELECT COUNT(*) FROM restoration_activity ra WHERE ra.project_id = rp.project_id) < 2;",
        "    END IF;",
        "END $$;",
        "",
    ]


def load_candidates_from_json(json_path: Path) -> List[PlaceCandidate]:
    """Load previously scraped PlaceCandidate records from preview JSON for incremental expansion."""
    raw_items = json.loads(json_path.read_text(encoding="utf-8"))
    results: List[PlaceCandidate] = []
    for item in raw_items:
        ev_date = None
        if item.get("historical_event_date"):
            try:
                ev_date = date.fromisoformat(item["historical_event_date"])
            except ValueError:
                ev_date = None
        cand = PlaceCandidate(
            external_id=item.get("external_id") or "",
            name=item.get("name") or "",
            country=item.get("country") or "Unknown",
            city=item.get("city") or "Unknown",
            district=item.get("district") or "Unknown",
            latitude=float(item["latitude"]),
            longitude=float(item["longitude"]),
            description=item.get("description"),
            construction_year=item.get("construction_year"),
            abandonment_year=item.get("abandonment_year"),
            tags=list(item.get("tags") or []),
            source_type=item.get("source_type") or "website",
            source_title=item.get("source_title"),
            source_publisher=item.get("source_publisher"),
            source_url=item.get("source_url"),
            historical_event_title=item.get("historical_event_title"),
            historical_event_date=ev_date,
            historical_event_details=item.get("historical_event_details"),
            image_url=item.get("image_url"),
            image_caption=item.get("image_caption"),
            heritage_designation=item.get("heritage_designation"),
            architectural_style=item.get("architectural_style"),
            architect=item.get("architect"),
            structural_condition=item.get("structural_condition"),
            damage_level=item.get("damage_level"),
            condition_notes=item.get("condition_notes"),
        ).normalized()
        if cand is not None:
            results.append(cand)
    return results


def write_sql_and_json(
    candidates: Iterable[PlaceCandidate],
    sql_path: Path,
    json_path: Optional[Path] = None,
    flyway_sql_path: Optional[Path] = None,
) -> List[PlaceCandidate]:
    deduped = deduplicate_candidates(candidates)
    sql_path.parent.mkdir(parents=True, exist_ok=True)
    sql_path.write_text(generate_seed_sql(deduped), encoding="utf-8")

    if flyway_sql_path is not None:
        flyway_sql_path.parent.mkdir(parents=True, exist_ok=True)
        flyway_sql_path.write_text(
            generate_seed_sql(deduped, wrap_transaction=False, include_demo_users=True),
            encoding="utf-8",
        )

    if json_path is not None:
        json_path.parent.mkdir(parents=True, exist_ok=True)
        serializable = []
        for c in deduped:
            serializable.append(
                {
                    "external_id": c.external_id,
                    "name": c.name,
                    "country": c.country,
                    "city": c.city,
                    "district": c.district,
                    "latitude": c.latitude,
                    "longitude": c.longitude,
                    "description": c.description,
                    "construction_year": c.construction_year,
                    "abandonment_year": c.abandonment_year,
                    "tags": c.tags,
                    "source_type": c.source_type,
                    "source_title": c.source_title,
                    "source_publisher": c.source_publisher,
                    "source_url": c.source_url,
                    "historical_event_title": c.historical_event_title,
                    "historical_event_date": c.historical_event_date.isoformat()
                    if c.historical_event_date
                    else None,
                    "historical_event_details": c.historical_event_details,
                    "image_url": c.image_url,
                    "image_caption": c.image_caption,
                    "heritage_designation": c.heritage_designation,
                    "architectural_style": c.architectural_style,
                    "architect": c.architect,
                    "structural_condition": c.structural_condition,
                    "damage_level": c.damage_level,
                }
            )
        json_path.write_text(json.dumps(serializable, ensure_ascii=False, indent=2), encoding="utf-8")

    return deduped
