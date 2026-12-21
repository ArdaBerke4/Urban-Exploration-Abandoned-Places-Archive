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
        "--  Usage        : psql -U postgres -d urbex_archive -f database/imported_seed.sql",
        "-- =====================================================================",
        "",
        "BEGIN;",
        "",
    ]

    if not items:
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

    lines.extend(["COMMIT;", ""])
    return "\n".join(lines)


def _build_showcase_workflow_sql() -> List[str]:
    """Add rich demo hazard reports, explorations & restoration projects on iconic sites for dashboards/demos."""
    return [
        "-- 10. Rich Showcase Hazard Reports, Explorations & Restoration Projects for Demo Views",
        "DO $$",
        "DECLARE",
        "    v_explorer_id  INTEGER;",
        "    v_mod_id       INTEGER;",
        "    v_org_id       INTEGER;",
        "    v_place_id     INTEGER;",
        "    v_exp_id       INTEGER;",
        "BEGIN",
        "    SELECT user_id INTO v_explorer_id FROM users WHERE username = 'explorer_demo' LIMIT 1;",
        "    SELECT user_id INTO v_mod_id      FROM users WHERE username = 'moderator_demo' LIMIT 1;",
        "    SELECT organization_id INTO v_org_id FROM organization ORDER BY organization_id ASC LIMIT 1;",
        "    IF v_explorer_id IS NULL THEN RETURN; END IF;",
        "",
        "    -- Confirmed & open hazards on famous abandoned landmarks",
        "    FOR v_place_id IN",
        "        SELECT place_id FROM place",
        "         WHERE name IN ('Prinkipo Greek Orthodox Orphanage', 'Burj Al Babas', 'Lübbey Köyü (Hayalet / Cinli Köy)', 'Pripyat', 'Beelitz', 'Craco', 'Yedikule Gazhanesi', 'Kupari')",
        "    LOOP",
        "        IF NOT EXISTS (SELECT 1 FROM hazard_report WHERE place_id = v_place_id) THEN",
        "            INSERT INTO hazard_report (place_id, reported_by, reviewed_by, report_date, hazard_type, severity, description, report_status, reviewed_at)",
        "            VALUES (",
        "                v_place_id, v_explorer_id, v_mod_id, CURRENT_DATE - INTERVAL '14 days',",
        "                'structural', 'high',",
        "                'Unstable masonry, collapsing floors/roof sections, and restricted access zones observed during field survey.',",
        "                CASE WHEN v_mod_id IS NOT NULL THEN 'confirmed' ELSE 'open' END,",
        "                CASE WHEN v_mod_id IS NOT NULL THEN CURRENT_TIMESTAMP - INTERVAL '10 days' ELSE NULL END",
        "            );",
        "        END IF;",
        "    END LOOP;",
        "",
        "    -- Sample field explorations (leader automatically added to exploration_participant via trigger)",
        "    FOR v_place_id IN",
        "        SELECT place_id FROM place",
        "         WHERE name IN ('Kayaköy', 'Lübbey Köyü (Hayalet / Cinli Köy)', 'Burj Al Babas', 'Prinkipo Greek Orthodox Orphanage', 'Spreepark', 'Teufelsberg')",
        "    LOOP",
        "        IF NOT EXISTS (SELECT 1 FROM exploration WHERE place_id = v_place_id) THEN",
        "            INSERT INTO exploration (place_id, leader_id, exploration_date, purpose, notes)",
        "            VALUES (v_place_id, v_explorer_id, CURRENT_DATE - INTERVAL '21 days', 'documentation', 'Photographic survey and exterior structural documentation.')",
        "            RETURNING exploration_id INTO v_exp_id;",
        "        END IF;",
        "    END LOOP;",
        "",
        "    -- Sample restoration projects for active/planned heritage tracking",
        "    IF v_org_id IS NOT NULL THEN",
        "        FOR v_place_id IN",
        "            SELECT place_id FROM place WHERE name IN ('Prinkipo Greek Orthodox Orphanage', 'Yedikule Gazhanesi', 'Kayaköy')",
        "        LOOP",
        "            IF NOT EXISTS (SELECT 1 FROM restoration_project WHERE place_id = v_place_id) THEN",
        "                INSERT INTO restoration_project (place_id, organization_id, project_name, start_date, end_date, project_status)",
        "                VALUES (v_place_id, v_org_id, 'Heritage Structural Stabilization Initiative', DATE '2025-03-01', NULL, 'active');",
        "            END IF;",
        "        END LOOP;",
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
) -> List[PlaceCandidate]:
    deduped = deduplicate_candidates(candidates)
    sql_path.parent.mkdir(parents=True, exist_ok=True)
    sql_path.write_text(generate_seed_sql(deduped), encoding="utf-8")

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
