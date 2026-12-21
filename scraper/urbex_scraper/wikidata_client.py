from __future__ import annotations

from datetime import date
import re
from typing import Dict, List, Optional
import requests

from .models import PlaceCandidate, normalize_https_url

DEFAULT_WIKIDATA_URL = "https://query.wikidata.org/sparql"
DEFAULT_USER_AGENT = (
    "UrbexArchiveScraper/0.1 (CME3401 Academic Project; "
    "https://github.com/ArdaBerke4/Urban-Exploration-Abandoned-Places-Archive)"
)
WKT_POINT_RE = re.compile(r"Point\(\s*([-+]?\d+(?:\.\d+)?)\s+([-+]?\d+(?:\.\d+)?)\s*\)", re.IGNORECASE)
QID_RE = re.compile(r"(Q\d+)$")
ISO_YEAR_RE = re.compile(r"^\+?(\d{4})")
ISO_DATE_RE = re.compile(r"^\+?(\d{4}-\d{2}-\d{2})")

COUNTRY_NAMES = {
    "TR": "Turkey",
    "CY": "Cyprus",
    "DE": "Germany",
    "FR": "France",
    "IT": "Italy",
    "ES": "Spain",
    "GB": "United Kingdom",
    "US": "United States",
    "GR": "Greece",
    "BG": "Bulgaria",
    "PL": "Poland",
    "UA": "Ukraine",
    "HR": "Croatia",
    "JP": "Japan",
}

COUNTRY_QIDS = {
    "TR": "wd:Q43",
    "CY": "wd:Q229",
    "DE": "wd:Q183",
    "FR": "wd:Q142",
    "IT": "wd:Q38",
    "ES": "wd:Q29",
    "GB": "wd:Q145",
    "US": "wd:Q30",
    "GR": "wd:Q41",
    "BG": "wd:Q219",
    "HR": "wd:Q224",
    "JP": "wd:Q17",
    "PL": "wd:Q36",
    "UA": "wd:Q212",
}

CATEGORY_QIDS = {
    "all": ("wd:Q106765618", "wd:Q109607", "wd:Q74047"),
    "ghost_towns": ("wd:Q74047",),
    "modern_abandoned": ("wd:Q106765618",),
}


def build_wikidata_sparql(
    country_code: Optional[str] = "TR",
    limit: int = 30,
    country_codes: Optional[List[str]] = None,
    category: str = "all",
) -> str:
    raw_limit = min(max(1, limit) * 2, 250)
    type_qids = " ".join(CATEGORY_QIDS.get(category, CATEGORY_QIDS["all"]))

    codes: List[str] = []
    if country_codes:
        codes = [re.sub(r"[^A-Za-z]", "", c).upper()[:2] for c in country_codes if c and c.strip()]
    elif country_code and country_code.strip():
        codes = [re.sub(r"[^A-Za-z]", "", country_code.strip()).upper()[:2]]

    codes = [c for c in codes if len(c) == 2]

    if len(codes) == 1:
        iso = codes[0]
        qid = COUNTRY_QIDS.get(iso)
        if qid:
            country_clause = f"      BIND({qid} AS ?country)\n      ?item wdt:P17 {qid} .\n"
        else:
            country_clause = (
                f'      ?country wdt:P297 "{iso}" .\n'
                "      ?item wdt:P17 ?country .\n"
            )
    elif len(codes) > 1:
        mapped_qids = [COUNTRY_QIDS[c] for c in codes if c in COUNTRY_QIDS]
        if mapped_qids:
            country_clause = (
                f"      VALUES ?country {{ {' '.join(mapped_qids)} }}\n"
                "      ?item wdt:P17 ?country .\n"
            )
        else:
            country_clause = "      OPTIONAL { ?item wdt:P17 ?country . }\n"
    else:
        country_clause = "      OPTIONAL { ?item wdt:P17 ?country . }\n"

    return (
        "SELECT ?item ?itemLabel ?itemDescription ?coord ?countryLabel "
        "?adminLabel ?inception ?dissolved ?image ?article ?typeLabel WHERE {\n"
        "  {\n"
        "    SELECT DISTINCT ?item ?type ?coord ?country WHERE {\n"
        f"      VALUES ?type {{ {type_qids} }}\n"
        f"{country_clause}"
        "      ?item wdt:P31 ?type .\n"
        "      ?item wdt:P625 ?coord .\n"
        "    }\n"
        f"    LIMIT {raw_limit}\n"
        "  }\n"
        "  OPTIONAL { ?item wdt:P131 ?admin . }\n"
        "  OPTIONAL { ?item wdt:P571 ?inception . }\n"
        "  OPTIONAL { ?item wdt:P576 ?dissolved . }\n"
        "  OPTIONAL { ?item wdt:P18 ?image . }\n"
        "  OPTIONAL {\n"
        "    ?article schema:about ?item ;\n"
        "             schema:isPartOf <https://en.wikipedia.org/> .\n"
        "  }\n"
        '  SERVICE wikibase:label { bd:serviceParam wikibase:language "en,tr" . }\n'
        "}\n"
    )


def _binding(row: dict, key: str) -> Optional[str]:
    val = (row.get(key) or {}).get("value")
    if not val:
        return None
    s = str(val).strip()
    return s if s else None


def _parse_year(raw: Optional[str]) -> Optional[int]:
    if not raw:
        return None
    m = ISO_YEAR_RE.match(raw.strip())
    return int(m.group(1)) if m else None


def _parse_date(raw: Optional[str]) -> Optional[date]:
    if not raw:
        return None
    m = ISO_DATE_RE.match(raw.strip())
    if not m:
        return None
    try:
        return date.fromisoformat(m.group(1))
    except ValueError:
        return None


def _derive_tags(type_label: Optional[str], description: Optional[str]) -> List[str]:
    tags = ["abandoned"]
    combined = f"{type_label or ''} {description or ''}".lower()
    keyword_map = [
        ("ruin", "ruins"),
        ("ghost town", "ghost_town"),
        ("factory", "factory"),
        ("mill", "factory"),
        ("industrial", "industrial_heritage"),
        ("hospital", "hospital"),
        ("sanatorium", "hospital"),
        ("railway", "railway_station"),
        ("train station", "railway_station"),
        ("school", "school"),
        ("castle", "castle"),
        ("fortress", "castle"),
        ("mansion", "mansion"),
        ("palace", "mansion"),
        ("military", "military"),
        ("bunker", "military"),
    ]
    for needle, tag in keyword_map:
        if needle in combined and tag not in tags:
            tags.append(tag)
    return tags


def parse_wikidata_payload(
    payload: dict,
    default_country: str = "Turkey",
    limit: int = 30,
) -> List[PlaceCandidate]:
    bindings = (payload.get("results") or {}).get("bindings") or []
    unique: Dict[str, PlaceCandidate] = {}

    for row in bindings:
        if len(unique) >= limit:
            break
        item_uri = _binding(row, "item")
        qid_match = QID_RE.search(item_uri or "")
        if not qid_match:
            continue
        qid = qid_match.group(1)
        if qid in unique:
            continue

        label = _binding(row, "itemLabel")
        if not label or re.fullmatch(r"Q\d+", label):
            continue

        coord_match = WKT_POINT_RE.search(_binding(row, "coord") or "")
        if not coord_match:
            continue
        lon = float(coord_match.group(1))
        lat = float(coord_match.group(2))

        country = _binding(row, "countryLabel") or default_country or "Unknown"
        if country.lower() == "türkiye":
            country = "Turkey"
        admin = _binding(row, "adminLabel") or "Unknown"

        description = _binding(row, "itemDescription") or f"Abandoned or ruined site cataloged via Wikidata ({qid})."
        inception = _binding(row, "inception")
        dissolved = _binding(row, "dissolved")

        article = normalize_https_url(_binding(row, "article"))
        wikidata_url = f"https://www.wikidata.org/wiki/{qid}"
        source_url = article or wikidata_url
        source_title = f"{'Wikipedia' if article else 'Wikidata'}: {label} ({qid})"
        source_publisher = "Wikipedia / Wikimedia Foundation" if article else "Wikidata / Wikimedia Foundation"

        raw_img = normalize_https_url(_binding(row, "image"))
        image_url = (
            raw_img
            if raw_img
            and (
                raw_img.startswith("https://commons.wikimedia.org/")
                or raw_img.startswith("https://upload.wikimedia.org/")
            )
            else None
        )

        candidate = PlaceCandidate(
            external_id=f"wikidata:{qid}",
            name=label,
            country=country,
            city=admin,
            district=admin,
            latitude=lat,
            longitude=lon,
            description=description,
            construction_year=_parse_year(inception),
            abandonment_year=_parse_year(dissolved),
            tags=_derive_tags(_binding(row, "typeLabel"), description),
            source_type="website",
            source_title=source_title,
            source_publisher=source_publisher,
            source_url=source_url,
            historical_event_title=f"Cataloged from Wikidata ({qid})",
            historical_event_date=_parse_date(inception),
            historical_event_details=f"Imported from Wikidata entity {qid}.",
            image_url=image_url,
            image_caption=f"{label} (Wikimedia Commons)" if image_url else None,
        ).normalized()
        if candidate is not None:
            unique[qid] = candidate

    return list(unique.values())


def fetch_wikidata_places(
    country_code: Optional[str] = "TR",
    country_name: Optional[str] = None,
    limit: int = 30,
    wikidata_url: str = DEFAULT_WIKIDATA_URL,
    user_agent: str = DEFAULT_USER_AGENT,
    timeout: int = 30,
    country_codes: Optional[List[str]] = None,
    category: str = "all",
) -> List[PlaceCandidate]:
    sparql = build_wikidata_sparql(
        country_code=country_code,
        limit=limit,
        country_codes=country_codes,
        category=category,
    )
    resolved_country = (
        country_name
        or (COUNTRY_NAMES.get(country_code.upper(), country_code) if country_code else "Unknown")
    )
    resp = requests.get(
        wikidata_url,
        params={"format": "json", "query": sparql},
        headers={
            "User-Agent": user_agent,
            "Accept": "application/sparql-results+json",
        },
        timeout=timeout,
    )
    resp.raise_for_status()
    return parse_wikidata_payload(resp.json(), default_country=resolved_country, limit=limit)
