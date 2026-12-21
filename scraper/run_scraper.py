#!/usr/bin/env python3
"""CLI runner for Urban Exploration & Abandoned Places Archive Python scraper.

Fetches abandoned/ruined place data from:
  - OpenStreetMap Overpass API (`--source osm`)
  - Wikidata SPARQL + Wikipedia/Wikimedia Commons (`--source wikidata`)
  - Public web pages via robots.txt-compliant schema.org/Place JSON-LD (`--source jsonld`)
  - Or combined (`--source all`)

Outputs idempotent PostgreSQL seed SQL compatible with `database/schema.sql`.
"""

from __future__ import annotations

import argparse
import logging
from pathlib import Path
import sys
import time
from typing import List, Optional, Tuple

from urbex_scraper.jsonld_scraper import PoliteJsonLdScraper
from urbex_scraper.models import PlaceCandidate
from urbex_scraper.overpass_client import fetch_overpass_places
from urbex_scraper.sql_exporter import write_sql_and_json
from urbex_scraper.wikidata_client import fetch_wikidata_places
from urbex_scraper.wikipedia_client import fetch_iconic_wikipedia_places

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_SQL_OUT = REPO_ROOT / "database" / "imported_seed.sql"

URBEX_OSM_REGIONS = [
    ("TR", "Turkey", "Istanbul", (40.82, 28.60, 41.22, 29.38), 25),
    ("TR", "Turkey", "Izmir", (38.20, 26.90, 38.60, 27.35), 25),
    ("TR", "Turkey", "Ankara", (39.75, 32.55, 40.10, 33.10), 20),
    ("DE", "Germany", "Berlin", (52.38, 13.15, 52.64, 13.65), 25),
]


def parse_bbox(raw: Optional[str]) -> Optional[Tuple[float, float, float, float]]:
    if not raw:
        return None
    parts = [p.strip() for p in raw.split(",")]
    if len(parts) != 4:
        raise argparse.ArgumentTypeError("bbox must be 'min_lat,min_lon,max_lat,max_lon'")
    try:
        vals = tuple(float(p) for p in parts)
    except ValueError as exc:
        raise argparse.ArgumentTypeError("bbox coordinates must be numeric") from exc
    return vals  # type: ignore[return-value]


def main(argv: Optional[List[str]] = None) -> int:
    parser = argparse.ArgumentParser(
        description="Scrape abandoned/ruined places and export PostgreSQL seed SQL."
    )
    parser.add_argument(
        "--source",
        choices=["all", "osm", "wikidata", "wikipedia", "jsonld", "urbex-tr-eu"],
        default="all",
        help="Data source(s) to fetch from (default: all). Use 'urbex-tr-eu' for 100+ modern urbex & ghost villages.",
    )
    parser.add_argument(
        "--osm-mode",
        choices=["all", "modern"],
        default="all",
        help="Overpass tag filter: 'modern' focuses on abandoned/disused buildings, hotels, factories, stations.",
    )
    parser.add_argument(
        "--wikidata-category",
        choices=["all", "ghost_towns", "modern_abandoned"],
        default="all",
        help="Wikidata category filter (default: all).",
    )
    parser.add_argument(
        "--country",
        default="TR",
        help="2-letter ISO-3166-1 country code for OSM/Wikidata (default: TR). Use '' for worldwide Wikidata.",
    )
    parser.add_argument(
        "--country-name",
        default=None,
        help="Explicit country display name (e.g. 'Turkey').",
    )
    parser.add_argument(
        "--city",
        default=None,
        help="Optional city filter for OpenStreetMap Overpass (e.g. 'Izmir').",
    )
    parser.add_argument(
        "--bbox",
        default=None,
        help="Optional bounding box for Overpass: 'min_lat,min_lon,max_lat,max_lon'.",
    )
    parser.add_argument(
        "--limit",
        type=int,
        default=25,
        help="Maximum items per source (1-200, default: 25).",
    )
    parser.add_argument(
        "--urls-file",
        type=Path,
        default=None,
        help="Text file with one URL per line for --source jsonld or --source all.",
    )
    parser.add_argument(
        "--url",
        action="append",
        default=[],
        help="Individual URL to scrape via JSON-LD (repeatable).",
    )
    parser.add_argument(
        "--delay",
        type=float,
        default=2.0,
        help="Minimum delay in seconds between requests to the same host (default: 2.0).",
    )
    parser.add_argument(
        "--sql-out",
        type=Path,
        default=DEFAULT_SQL_OUT,
        help=f"Output SQL file path (default: {DEFAULT_SQL_OUT}).",
    )
    parser.add_argument(
        "--json-out",
        type=Path,
        default=None,
        help="Optional JSON output file path for inspecting raw extracted places.",
    )
    parser.add_argument(
        "--timeout",
        type=int,
        default=30,
        help="HTTP timeout in seconds (default: 30).",
    )

    args = parser.parse_args(argv)
    logging.basicConfig(level=logging.INFO, format="[%(levelname)s] %(message)s")
    log = logging.getLogger("urbex_scraper")

    bbox = parse_bbox(args.bbox)
    collected: List[PlaceCandidate] = []

    if args.source == "urbex-tr-eu":
        log.info("Running 'urbex-tr-eu' preset (iconic TR/EU ghost villages + Wikidata + modern OSM)...")
        try:
            wiki_places = fetch_iconic_wikipedia_places(timeout=min(args.timeout, 20))
            log.info("Wikipedia iconic ghost villages & landmarks: %d places.", len(wiki_places))
            collected.extend(wiki_places)
        except Exception as exc:
            log.warning("Wikipedia iconic fetch failed: %s", exc)

        for label, category, codes, lim in [
            ("Ghost towns (TR + Mediterranean)", "ghost_towns", ["TR", "CY", "GR", "IT"], 40),
            ("Ghost towns (Western/Eastern Europe)", "ghost_towns", ["ES", "FR", "DE", "UA"], 40),
            ("Modern abandoned buildings (TR + Europe)", "modern_abandoned", ["TR", "DE", "IT", "FR", "GB", "PL", "UA", "ES", "GR"], 60),
        ]:
            log.info("Fetching Wikidata %s...", label)
            try:
                wd_batch = fetch_wikidata_places(
                    country_code=None,
                    country_codes=codes,
                    category=category,
                    limit=lim,
                    timeout=max(args.timeout, 40),
                )
                log.info("  -> %d valid places.", len(wd_batch))
                collected.extend(wd_batch)
            except Exception as exc:
                log.warning("Wikidata %s failed: %s", label, exc)
            time.sleep(1.0)

        for iso, cname, city_name, region_bbox, lim in URBEX_OSM_REGIONS:
            log.info("Fetching modern OSM urbex spots in %s (%s)...", city_name, cname)
            try:
                osm_batch = fetch_overpass_places(
                    country_code=iso,
                    country_name=cname,
                    city=city_name,
                    bbox=region_bbox,
                    limit=lim,
                    timeout=args.timeout,
                    mode="modern",
                )
                log.info("  -> %d valid places.", len(osm_batch))
                collected.extend(osm_batch)
            except Exception as exc:
                log.warning("OSM %s fetch failed: %s", city_name, exc)
            time.sleep(2.0)

    if args.source in ("all", "wikipedia"):
        log.info("Fetching iconic Turkish & European ghost villages / urbex landmarks from Wikipedia...")
        try:
            wiki_places = fetch_iconic_wikipedia_places(timeout=min(args.timeout, 20))
            log.info("Wikipedia returned %d valid places.", len(wiki_places))
            collected.extend(wiki_places)
        except Exception as exc:
            log.warning("Wikipedia fetch failed: %s", exc)
            if args.source == "wikipedia":
                return 1

    if args.source in ("all", "osm"):
        log.info("Fetching from OpenStreetMap Overpass API (country=%s, city=%s, mode=%s, limit=%d)...",
                 args.country, args.city or "-", args.osm_mode, args.limit)
        try:
            osm_places = fetch_overpass_places(
                country_code=args.country or "TR",
                country_name=args.country_name,
                city=args.city,
                bbox=bbox,
                limit=args.limit,
                timeout=args.timeout,
                mode=args.osm_mode,
            )
            log.info("Overpass returned %d valid places.", len(osm_places))
            collected.extend(osm_places)
        except Exception as exc:
            log.warning("Overpass fetch failed: %s", exc)
            if args.source == "osm":
                return 1

    if args.source in ("all", "wikidata"):
        log.info("Fetching from Wikidata SPARQL API (country=%s, category=%s, limit=%d)...",
                 args.country or "WORLDWIDE", args.wikidata_category, args.limit)
        try:
            wd_places = fetch_wikidata_places(
                country_code=args.country if args.country else None,
                country_name=args.country_name,
                limit=args.limit,
                timeout=args.timeout,
                category=args.wikidata_category,
            )
            log.info("Wikidata returned %d valid places.", len(wd_places))
            collected.extend(wd_places)
        except Exception as exc:
            log.warning("Wikidata fetch failed: %s", exc)
            if args.source == "wikidata":
                return 1

    urls: List[str] = list(args.url or [])
    if args.urls_file is not None:
        if not args.urls_file.exists():
            log.error("URLs file not found: %s", args.urls_file)
            return 1
        urls.extend(args.urls_file.read_text(encoding="utf-8").splitlines())

    if args.source == "jsonld" or (args.source == "all" and urls):
        if not urls:
            log.error("No URLs provided for --source jsonld. Pass --url or --urls-file.")
            return 1
        log.info("Scraping %d URL(s) with robots.txt compliance (delay=%.1fs)...", len(urls), args.delay)
        scraper = PoliteJsonLdScraper(delay_seconds=args.delay, timeout=args.timeout)
        web_places, skipped = scraper.scrape_urls(
            urls, default_country=args.country_name or "Turkey"
        )
        log.info("JSON-LD scraper extracted %d places (%d skipped).", len(web_places), len(skipped))
        for msg in skipped:
            log.info("  %s", msg)
        collected.extend(web_places)

    written = write_sql_and_json(collected, sql_path=args.sql_out, json_path=args.json_out)
    log.info("Wrote %d deduplicated places to %s", len(written), args.sql_out)
    if args.json_out:
        log.info("Wrote JSON preview to %s", args.json_out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
