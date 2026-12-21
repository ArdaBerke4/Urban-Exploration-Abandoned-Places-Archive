from __future__ import annotations

from datetime import date
import re
from typing import Dict, List, Optional, Tuple
import requests

from .models import PlaceCandidate, normalize_tag

DEFAULT_OVERPASS_URL = "https://overpass.kumi.systems/api/interpreter"
FALLBACK_OVERPASS_URLS = (
    "https://overpass.kumi.systems/api/interpreter",
    "https://overpass-api.de/api/interpreter",
    "https://maps.mail.ru/osm/tools/overpass/api/interpreter",
)
DEFAULT_USER_AGENT = "UrbexArchiveScraper/0.2 (CME3401 Academic Project)"
YEAR_RE = re.compile(r"(?<!\d)(1[0-9]{3}|20[0-9]{2})(?!\d)")
SAFE_CITY_RE = re.compile(r"[^\w\s\-']", re.UNICODE)

COUNTRY_NAMES = {
    "TR": "Turkey",
    "DE": "Germany",
    "FR": "France",
    "IT": "Italy",
    "ES": "Spain",
    "GB": "United Kingdom",
    "US": "United States",
    "GR": "Greece",
    "BG": "Bulgaria",
    "JP": "Japan",
}


def build_overpass_query(
    country_code: str = "TR",
    city: Optional[str] = None,
    bbox: Optional[Tuple[float, float, float, float]] = None,
    limit: int = 30,
    timeout: int = 25,
    mode: str = "all",
) -> str:
    safe_limit = max(1, min(limit, 200))
    safe_timeout = max(5, min(timeout, 60))

    if mode == "modern":
        selectors = [
            'nwr["abandoned:building"]["name"]',
            'nwr["disused:building"]["name"]',
            'nwr["abandoned:amenity"]["name"]',
            'nwr["abandoned:tourism"]["name"]',
            'nwr["abandoned:industrial"]["name"]',
            'nwr["abandoned:railway"]["name"]',
            'nwr["building"="ruins"]["name"]',
        ]
    else:
        selectors = [
            'nwr["abandoned:building"]["name"]',
            'nwr["building"="ruins"]["name"]',
            'nwr["disused:building"]["name"]',
            'nwr["historic"="ruins"]["name"]',
        ]

    if bbox is not None:
        min_lat, min_lon, max_lat, max_lon = bbox
        if not (min_lat < max_lat and min_lon < max_lon):
            raise ValueError("Bounding box must satisfy min_lat < max_lat and min_lon < max_lon")
        box = f"{min_lat},{min_lon},{max_lat},{max_lon}"
        body = "\n".join(f"  {sel}({box});" for sel in selectors)
        return (
            f"[out:json][timeout:{safe_timeout}];\n"
            "(\n"
            f"{body}\n"
            ");\n"
            f"out center tags {safe_limit};\n"
        )

    iso = re.sub(r"[^A-Za-z]", "", country_code or "TR").upper()[:2]
    if len(iso) != 2:
        raise ValueError("country_code must be a 2-letter ISO-3166-1 code (e.g. TR)")

    lines = [
        f"[out:json][timeout:{safe_timeout}];",
        f'area["ISO3166-1"="{iso}"][admin_level=2]->.country;',
    ]
    if city and city.strip():
        safe_city = SAFE_CITY_RE.sub("", city.strip())
        if safe_city:
            lines.extend(
                [
                    "(",
                    f'  area["name"~"^{safe_city}$",i](area.country);',
                    f'  area["name:en"~"^{safe_city}$",i](area.country);',
                    ")->.searchArea;",
                ]
            )
        else:
            lines.append(".country->.searchArea;")
    else:
        lines.append(".country->.searchArea;")

    lines.append("(")
    for sel in selectors:
        lines.append(f"  {sel}(area.searchArea);")
    lines.append(");")
    lines.append(f"out center tags {safe_limit};")
    return "\n".join(lines) + "\n"


def _parse_year(raw: Optional[str]) -> Optional[int]:
    if not raw:
        return None
    m = YEAR_RE.search(str(raw))
    if not m:
        return None
    year = int(m.group(1))
    return year if year <= date.today().year else None


def _map_osm_tags(tags: Dict[str, str]) -> List[str]:
    mapped: List[str] = []

    def add(t: str) -> None:
        nt = normalize_tag(t)
        if nt and nt not in mapped:
            mapped.append(nt)

    abandoned_b = (tags.get("abandoned:building") or "").lower()
    disused_b = (tags.get("disused:building") or "").lower()
    building = (tags.get("building") or "").lower()
    historic = (tags.get("historic") or "").lower()

    if abandoned_b or disused_b:
        add("abandoned")
    if building == "ruins" or historic == "ruins" or (tags.get("ruins") or "").lower() == "yes":
        add("ruins")
    if historic and historic != "ruins":
        add(historic)

    for val in (abandoned_b, disused_b, building):
        if val in {"industrial", "factory", "warehouse", "manufacture"}:
            add("factory")
            add("industrial_heritage")
        elif val == "hospital":
            add("hospital")
        elif val in {"school", "university", "college"}:
            add("school")
        elif val in {"train_station", "station"}:
            add("railway_station")
        elif val in {"house", "villa", "manor", "mansion", "palace"}:
            add("mansion")
        elif val in {"bunker", "barracks", "military"}:
            add("military")
        elif val in {"church", "chapel", "monastery", "mosque", "temple"}:
            add("religious_site")

    if tags.get("industrial"):
        add("factory")
        add("industrial_heritage")
    if (tags.get("amenity") or "").lower() in {"hospital", "clinic"}:
        add("hospital")
    if (tags.get("amenity") or "").lower() in {"school", "college", "university"}:
        add("school")
    if tags.get("railway"):
        add("railway_station")
    if tags.get("military"):
        add("military")

    return mapped or ["abandoned"]


def parse_overpass_payload(
    payload: dict,
    default_country: str = "Turkey",
    default_city: str = "Unknown",
) -> List[PlaceCandidate]:
    results: List[PlaceCandidate] = []
    for el in payload.get("elements", []):
        tags = el.get("tags") or {}
        if not isinstance(tags, dict):
            continue

        name = tags.get("name") or tags.get("name:en") or tags.get("official_name")
        if not name:
            continue

        lat = el.get("lat") if "lat" in el else (el.get("center") or {}).get("lat")
        lon = el.get("lon") if "lon" in el else (el.get("center") or {}).get("lon")
        if lat is None or lon is None:
            continue

        osm_type = el.get("type")
        osm_id = el.get("id")
        if not osm_type or not osm_id:
            continue

        raw_country = tags.get("addr:country") or default_country
        if len(raw_country.strip()) == 2:
            raw_country = COUNTRY_NAMES.get(raw_country.strip().upper(), default_country)

        city = (
            tags.get("addr:city")
            or tags.get("addr:province")
            or tags.get("addr:state")
            or default_city
            or "Unknown"
        )
        district = (
            tags.get("addr:district")
            or tags.get("addr:suburb")
            or tags.get("addr:town")
            or tags.get("addr:county")
            or city
            or "Unknown"
        )

        c_year = _parse_year(tags.get("start_date"))
        a_year = _parse_year(tags.get("abandoned:date") or tags.get("end_date"))
        mapped_tags = _map_osm_tags(tags)

        desc = (
            tags.get("description")
            or tags.get("description:en")
            or tags.get("note")
            or f"Abandoned/ruined structure cataloged via OpenStreetMap ({osm_type}/{osm_id})."
        )
        osm_url = f"https://www.openstreetmap.org/{osm_type}/{osm_id}"

        candidate = PlaceCandidate(
            external_id=f"osm:{osm_type}/{osm_id}",
            name=name,
            country=raw_country,
            city=city,
            district=district,
            latitude=float(lat),
            longitude=float(lon),
            description=desc,
            construction_year=c_year,
            abandonment_year=a_year,
            tags=mapped_tags,
            source_type="website",
            source_title=f"OpenStreetMap Entry: {name}",
            source_publisher="OpenStreetMap Contributors",
            source_url=osm_url,
            historical_event_title=f"Cataloged from OpenStreetMap ({osm_type}/{osm_id})",
            historical_event_details=f"Imported via Overpass API with tags: {', '.join(mapped_tags)}.",
        ).normalized()
        if candidate is not None:
            results.append(candidate)

    return results


def fetch_overpass_places(
    country_code: str = "TR",
    country_name: Optional[str] = None,
    city: Optional[str] = None,
    bbox: Optional[Tuple[float, float, float, float]] = None,
    limit: int = 30,
    overpass_url: str = DEFAULT_OVERPASS_URL,
    user_agent: str = DEFAULT_USER_AGENT,
    timeout: int = 30,
    mode: str = "all",
) -> List[PlaceCandidate]:
    query = build_overpass_query(
        country_code=country_code,
        city=city,
        bbox=bbox,
        limit=limit,
        timeout=min(timeout, 25),
        mode=mode,
    )
    resolved_country = country_name or COUNTRY_NAMES.get((country_code or "TR").upper(), country_code or "Turkey")
    endpoints = [overpass_url] + [u for u in FALLBACK_OVERPASS_URLS if u != overpass_url]
    last_error: Optional[Exception] = None

    for endpoint in endpoints:
        try:
            resp = requests.post(
                endpoint,
                data={"data": query},
                headers={"User-Agent": user_agent, "Accept": "application/json"},
                timeout=timeout,
            )
            resp.raise_for_status()
            if not resp.text.lstrip().startswith("{"):
                raise ValueError(f"Non-JSON response from {endpoint}")
            return parse_overpass_payload(
                resp.json(),
                default_country=resolved_country,
                default_city=city or "Unknown",
            )
        except (requests.RequestException, ValueError) as exc:
            last_error = exc
            continue

    assert last_error is not None
    raise last_error
