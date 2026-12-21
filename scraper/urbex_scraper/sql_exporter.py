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
    """Deduplicate by case-insensitive name within ~1 km coordinate tolerance."""
    unique: List[PlaceCandidate] = []
    for raw in candidates:
        c = raw.normalized()
        if c is None:
            continue
        is_dup = any(
            existing.name.lower() == c.name.lower()
            and abs(existing.latitude - c.latitude) <= 0.01
            and abs(existing.longitude - c.longitude) <= 0.01
            for existing in unique
        )
        if not is_dup:
            unique.append(c)
    return unique


def generate_seed_sql(
    candidates: Iterable[PlaceCandidate],
    default_uploader_username: str = "admin_demo",
) -> str:
    items = deduplicate_candidates(candidates)
    now_iso = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")

    lines: List[str] = [
        "-- =====================================================================",
        "--  Urban Exploration & Abandoned Places Archive",
        "--  Auto-Generated PostgreSQL Seed Data (Idempotent / Schema-Verified)",
        f"--  Generated at : {now_iso}",
        f"--  Total places : {len(items)}",
        "--  Usage        : psql -U postgres -d urbex_archive -f database/imported_seed.sql",
        "-- =====================================================================",
        "",
        "BEGIN;",
        "",
    ]

    # 1. Locations
    locations: List[Tuple[str, str, str]] = sorted({(c.country, c.city, c.district) for c in items})
    if locations:
        lines.append("-- 1. Reference Locations")
        lines.append("INSERT INTO location (country, city, district) VALUES")
        loc_rows = [
            f"    ({sql_str(country)}, {sql_str(city)}, {sql_str(district)})"
            for country, city, district in locations
        ]
        lines.append(",\n".join(loc_rows))
        lines.append("ON CONFLICT (country, city, district) DO NOTHING;")
        lines.append("")

    # 2. Tags
    all_tags = sorted({t for c in items for t in c.tags})
    if all_tags:
        lines.append("-- 2. Reference Tags")
        lines.append("INSERT INTO tag (tag_name) VALUES")
        lines.append(",\n".join(f"    ({sql_str(t)})" for t in all_tags))
        lines.append("ON CONFLICT (tag_name) DO NOTHING;")
        lines.append("")

    # 3. Places + Place Tags + Sources + Historical Records + Optional Media
    lines.append("-- 3. Places, Tags, Verifiable Sources, Historical Records & Optional Media")
    for idx, c in enumerate(items, start=1):
        tag_list_sql = ", ".join(sql_str(t) for t in c.tags)
        lines.extend(
            [
                f"-- [{idx}] {c.name} ({c.external_id})",
                "DO $$",
                "DECLARE",
                "    v_location_id INTEGER;",
                "    v_place_id    INTEGER;",
                "    v_source_id   INTEGER;",
                "    v_tag_id      INTEGER;",
                "    v_uploader_id INTEGER;",
                "BEGIN",
                "    SELECT location_id INTO v_location_id",
                "      FROM location",
                f"     WHERE country = {sql_str(c.country)}",
                f"       AND city = {sql_str(c.city)}",
                f"       AND district = {sql_str(c.district)};",
                "",
                "    SELECT place_id INTO v_place_id",
                "      FROM place",
                f"     WHERE lower(name) = lower({sql_str(c.name)})",
                f"       AND ABS(latitude - {c.latitude:.6f}) <= 0.01",
                f"       AND ABS(longitude - {c.longitude:.6f}) <= 0.01",
                "     LIMIT 1;",
                "",
                "    IF v_place_id IS NULL THEN",
                "        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)",
                f"        VALUES (v_location_id, {sql_str(c.name)}, {sql_str(c.description)}, "
                f"{sql_int(c.construction_year)}, {sql_int(c.abandonment_year)}, {c.latitude:.6f}, {c.longitude:.6f})",
                "        RETURNING place_id INTO v_place_id;",
                "    END IF;",
                "",
                f"    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ({tag_list_sql}) LOOP",
                "        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)",
                "        ON CONFLICT (place_id, tag_id) DO NOTHING;",
                "    END LOOP;",
            ]
        )

        if c.source_title:
            lines.extend(
                [
                    "",
                    "    v_source_id := NULL;",
                ]
            )
            if c.source_url:
                lines.append(
                    f"    SELECT source_id INTO v_source_id FROM source WHERE source_url = {sql_str(c.source_url)} LIMIT 1;"
                )
            lines.extend(
                [
                    "    IF v_source_id IS NULL THEN",
                    f"        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower({sql_str(c.source_title)}) LIMIT 1;",
                    "    END IF;",
                    "    IF v_source_id IS NULL THEN",
                    "        INSERT INTO source (source_type, title, publisher, source_url)",
                    f"        VALUES ({sql_str(c.source_type)}, {sql_str(c.source_title)}, {sql_str(c.source_publisher)}, {sql_str(c.source_url)})",
                    "        RETURNING source_id INTO v_source_id;",
                    "    END IF;",
                ]
            )
            if c.historical_event_title:
                lines.extend(
                    [
                        "",
                        "    IF NOT EXISTS (",
                        "        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id",
                        "    ) THEN",
                        "        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)",
                        f"        VALUES (v_place_id, v_source_id, {sql_str(c.historical_event_title)}, "
                        f"{sql_date(c.historical_event_date)}, {sql_str(c.historical_event_details)});",
                        "    END IF;",
                    ]
                )

        if c.image_url:
            lines.extend(
                [
                    "",
                    f"    SELECT user_id INTO v_uploader_id FROM users WHERE username = {sql_str(default_uploader_username)} LIMIT 1;",
                    "    IF v_uploader_id IS NULL THEN",
                    "        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;",
                    "    END IF;",
                    "    IF v_uploader_id IS NOT NULL AND NOT EXISTS (",
                    f"        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = {sql_str(c.image_url)}",
                    "    ) THEN",
                    "        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)",
                    f"        VALUES (v_place_id, v_uploader_id, 'photo', {sql_str(c.image_url)}, NULL, {sql_str(c.image_caption)});",
                    "    END IF;",
                ]
            )

        lines.extend(["END $$;", ""])

    lines.append("COMMIT;")
    lines.append("")
    return "\n".join(lines)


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
                }
            )
        json_path.write_text(json.dumps(serializable, ensure_ascii=False, indent=2), encoding="utf-8")

    return deduped
