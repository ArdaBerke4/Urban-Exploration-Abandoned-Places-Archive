from __future__ import annotations

from datetime import date
import re
import time
from typing import Dict, List, Optional, Tuple
import requests

from .models import PlaceCandidate, normalize_https_url

DEFAULT_WIKIDATA_URL = "https://query.wikidata.org/sparql"
DEFAULT_USER_AGENT = (
    "UrbexArchiveScraper/0.3 (CME3401 Academic Project; "
    "https://github.com/ArdaBerke4/Urban-Exploration-Abandoned-Places-Archive)"
)
WKT_POINT_RE = re.compile(r"Point\(\s*([-+]?\d+(?:\.\d+)?)\s+([-+]?\d+(?:\.\d+)?)\s*\)", re.IGNORECASE)
QID_RE = re.compile(r"(Q\d+)$")
ISO_YEAR_RE = re.compile(r"^\+?(\d{4})")
ISO_DATE_RE = re.compile(r"^\+?(\d{4}-\d{2}-\d{2})")

COUNTRY_NAMES = {
    "TR": "Turkey", "CY": "Cyprus", "DE": "Germany", "FR": "France",
    "IT": "Italy", "ES": "Spain", "GB": "United Kingdom", "US": "United States",
    "CA": "Canada", "MX": "Mexico", "AU": "Australia", "NZ": "New Zealand",
    "PG": "Papua New Guinea", "FJ": "Fiji", "GR": "Greece", "BG": "Bulgaria",
    "PL": "Poland", "UA": "Ukraine", "HR": "Croatia", "AT": "Austria",
    "BE": "Belgium", "CZ": "Czech Republic", "RU": "Russia", "RO": "Romania",
    "PT": "Portugal",
    # Asia
    "JP": "Japan", "CN": "China", "IN": "India", "IR": "Iran", "JO": "Jordan",
    "KR": "South Korea", "KH": "Cambodia", "ID": "Indonesia", "TH": "Thailand",
    "KZ": "Kazakhstan", "UZ": "Uzbekistan", "VN": "Vietnam", "SA": "Saudi Arabia",
    "PH": "Philippines", "GE": "Georgia", "AM": "Armenia", "AZ": "Azerbaijan",
    # South America
    "BR": "Brazil", "AR": "Argentina", "CL": "Chile", "PE": "Peru",
    "CO": "Colombia", "BO": "Bolivia", "EC": "Ecuador", "VE": "Venezuela",
    "UY": "Uruguay", "PY": "Paraguay",
    # Africa
    "EG": "Egypt", "MA": "Morocco", "TN": "Tunisia", "DZ": "Algeria",
    "ZA": "South Africa", "NA": "Namibia", "LY": "Libya", "SD": "Sudan",
    "ET": "Ethiopia", "KE": "Kenya", "TZ": "Tanzania", "ZW": "Zimbabwe",
    "GH": "Ghana", "ML": "Mali", "NG": "Nigeria",
}

COUNTRY_QIDS = {
    "TR": "wd:Q43", "CY": "wd:Q229", "DE": "wd:Q183", "FR": "wd:Q142",
    "IT": "wd:Q38", "ES": "wd:Q29", "GB": "wd:Q145", "US": "wd:Q30",
    "CA": "wd:Q16", "MX": "wd:Q96", "AU": "wd:Q408", "NZ": "wd:Q664",
    "PG": "wd:Q691", "FJ": "wd:Q712", "GR": "wd:Q41", "BG": "wd:Q219",
    "HR": "wd:Q224", "AT": "wd:Q40", "BE": "wd:Q31", "CZ": "wd:Q213",
    "RU": "wd:Q159", "PL": "wd:Q36", "UA": "wd:Q212", "RO": "wd:Q218",
    "PT": "wd:Q45",
    # Asia
    "JP": "wd:Q17", "CN": "wd:Q148", "IN": "wd:Q668", "IR": "wd:Q794",
    "JO": "wd:Q810", "KR": "wd:Q884", "KH": "wd:Q424", "ID": "wd:Q252",
    "TH": "wd:Q869", "KZ": "wd:Q232", "UZ": "wd:Q265", "VN": "wd:Q881",
    "SA": "wd:Q851", "PH": "wd:Q928", "GE": "wd:Q230", "AM": "wd:Q399",
    "AZ": "wd:Q227",
    # South America
    "BR": "wd:Q155", "AR": "wd:Q414", "CL": "wd:Q298", "PE": "wd:Q419",
    "CO": "wd:Q739", "BO": "wd:Q750", "EC": "wd:Q736", "VE": "wd:Q717",
    "UY": "wd:Q77", "PY": "wd:Q733",
    # Africa
    "EG": "wd:Q79", "MA": "wd:Q1028", "TN": "wd:Q948", "DZ": "wd:Q262",
    "ZA": "wd:Q258", "NA": "wd:Q1030", "LY": "wd:Q1016", "SD": "wd:Q1049",
    "ET": "wd:Q115", "KE": "wd:Q114", "TZ": "wd:Q924", "ZW": "wd:Q954",
    "GH": "wd:Q117", "ML": "wd:Q912", "NG": "wd:Q1033",
}

CATEGORY_QIDS = {
    "all": ("wd:Q106765618", "wd:Q109607", "wd:Q74047"),
    "ghost_towns": ("wd:Q74047",),
    "modern_abandoned": ("wd:Q106765618",),
    "abandoned_stations": ("wd:Q5547285", "wd:Q1513689"),
    "abandoned_mines": ("wd:Q10565257",),
    "castle_ruins": ("wd:Q1513511",),
    "ruins": ("wd:Q109607",),
    "historic_ruins": ("wd:Q839954",),
}


def build_wikidata_sparql(
    country_code: Optional[str] = "TR",
    limit: int = 30,
    country_codes: Optional[List[str]] = None,
    category: str = "all",
    offset: int = 0,
) -> str:
    raw_limit = min(max(1, limit) + max(20, int(limit * 0.2)), 1200)
    type_tuple = CATEGORY_QIDS.get(category, CATEGORY_QIDS["all"])
    if len(type_tuple) == 1:
        single_type = type_tuple[0]
        type_clause = f"      BIND({single_type} AS ?type)\n      ?item wdt:P31 {single_type} .\n"
    else:
        type_qids = " ".join(type_tuple)
        type_clause = f"      VALUES ?type {{ {type_qids} }}\n      ?item wdt:P31 ?type .\n"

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

    offset_clause = f"    OFFSET {int(offset)}\n" if offset > 0 else ""

    return (
        "SELECT ?item ?itemLabel ?itemDescription ?coord ?countryLabel "
        "?adminLabel ?inception ?dissolved ?image ?article "
        "?typeLabel ?heritageLabel ?styleLabel WHERE {\n"
        "  {\n"
        "    SELECT DISTINCT ?item ?type ?coord ?country WHERE {\n"
        f"{type_clause}"
        f"{country_clause}"
        "      ?item wdt:P625 ?coord .\n"
        "    }\n"
        f"    LIMIT {raw_limit}\n"
        f"{offset_clause}"
        "  }\n"
        "  OPTIONAL { ?item wdt:P131 ?admin . }\n"
        "  OPTIONAL { ?item wdt:P571 ?inception . }\n"
        "  OPTIONAL { ?item wdt:P576 ?dissolved . }\n"
        "  OPTIONAL { ?item wdt:P18 ?image . }\n"
        "  OPTIONAL { ?item wdt:P1435 ?heritage . }\n"
        "  OPTIONAL { ?item wdt:P149 ?style . }\n"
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


def _derive_tags_and_condition(
    type_label: Optional[str],
    description: Optional[str],
    category: str,
) -> Tuple[List[str], str, str]:
    tags = ["abandoned"]
    combined = f"{type_label or ''} {description or ''} {category}".lower()

    keyword_map = [
        ("ruin", "ruins"),
        ("ghost town", "ghost_town"),
        ("ghost_town", "ghost_town"),
        ("ghost station", "railway_station"),
        ("railway station", "railway_station"),
        ("train station", "railway_station"),
        ("abandoned_stations", "railway_station"),
        ("metro station", "railway_station"),
        ("mine", "mine"),
        ("quarry", "mine"),
        ("factory", "factory"),
        ("mill", "factory"),
        ("power station", "power_plant"),
        ("power plant", "power_plant"),
        ("industrial", "industrial_heritage"),
        ("hospital", "hospital"),
        ("sanatorium", "hospital"),
        ("asylum", "hospital"),
        ("school", "school"),
        ("college", "school"),
        ("university", "school"),
        ("castle", "castle"),
        ("fortress", "castle"),
        ("citadel", "castle"),
        ("mansion", "mansion"),
        ("palace", "mansion"),
        ("villa", "mansion"),
        ("hotel", "hotel"),
        ("resort", "resort"),
        ("military", "military"),
        ("bunker", "military"),
        ("radar", "military"),
        ("monastery", "religious_site"),
        ("church", "religious_site"),
        ("cathedral", "religious_site"),
        ("mosque", "religious_site"),
        ("temple", "religious_site"),
        ("stadium", "stadium"),
        ("airport", "airport"),
        ("village", "abandoned_village"),
    ]
    for needle, tag in keyword_map:
        if needle in combined and tag not in tags:
            tags.append(tag)

    if "ruin" in combined or category in ("ruins", "castle_ruins"):
        return tags, "ruined", "high"
    if "ghost" in combined or "mine" in combined or category in ("ghost_towns", "abandoned_mines"):
        return tags, "poor", "medium"
    return tags, "fair", "medium"


def parse_wikidata_payload(
    payload: dict,
    default_country: str = "Turkey",
    limit: int = 30,
    category: str = "all",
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
        if country.lower() in ("türkiye", "republic of turkey"):
            country = "Turkey"
        elif country.lower() == "people's republic of china":
            country = "China"
        if re.fullmatch(r"Q\d+", country):
            country = default_country or "Unknown"

        admin = _binding(row, "adminLabel") or "Unknown"
        if re.fullmatch(r"Q\d+", admin):
            admin = "Unknown"

        raw_desc = _binding(row, "itemDescription")
        type_label = _binding(row, "typeLabel")
        heritage = _binding(row, "heritageLabel")
        if heritage and re.fullmatch(r"Q\d+", heritage):
            heritage = None
        style = _binding(row, "styleLabel")
        if style and re.fullmatch(r"Q\d+", style):
            style = None
        architect = _binding(row, "architectLabel")
        if architect and re.fullmatch(r"Q\d+", architect):
            architect = None

        inception = _binding(row, "inception")
        dissolved = _binding(row, "dissolved") or _binding(row, "closure")
        c_year = _parse_year(inception)
        a_year = _parse_year(dissolved)

        desc_parts = []
        if raw_desc:
            desc_parts.append(raw_desc[0].upper() + raw_desc[1:] + ("." if not raw_desc.endswith(".") else ""))
        else:
            desc_parts.append(f"Abandoned or ruined site ({type_label or category.replace('_', ' ')}) located in {admin}, {country}.")
        if style:
            desc_parts.append(f"Architectural style: {style}.")
        if architect:
            desc_parts.append(f"Architect: {architect}.")
        if heritage:
            desc_parts.append(f"Heritage designation: {heritage}.")
        if c_year and a_year:
            desc_parts.append(f"Constructed around {c_year} and abandoned/closed around {a_year}.")
        elif c_year:
            desc_parts.append(f"Constructed/established around {c_year}.")
        elif a_year:
            desc_parts.append(f"Abandoned/closed around {a_year}.")
        description = " ".join(desc_parts)

        en_article = normalize_https_url(_binding(row, "article"))
        tr_article = normalize_https_url(_binding(row, "trArticle"))
        article = en_article or tr_article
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

        tags, struct_cond, dmg_lvl = _derive_tags_and_condition(type_label, raw_desc, category)
        cond_note = f"Baseline structural classification ({struct_cond}) derived from Wikidata category '{type_label or category}'."

        candidate = PlaceCandidate(
            external_id=f"wikidata:{qid}",
            name=label,
            country=country,
            city=admin,
            district=admin,
            latitude=lat,
            longitude=lon,
            description=description,
            construction_year=c_year,
            abandonment_year=a_year,
            tags=tags,
            source_type="website",
            source_title=source_title,
            source_publisher=source_publisher,
            source_url=source_url,
            historical_event_title=f"Cataloged from Wikidata ({qid})",
            historical_event_date=_parse_date(inception),
            historical_event_details=f"Verified Wikidata entity {qid} ({type_label or category}).",
            image_url=image_url,
            image_caption=f"{label} (Wikimedia Commons)" if image_url else None,
            heritage_designation=heritage,
            architectural_style=style,
            architect=architect,
            structural_condition=struct_cond,
            damage_level=dmg_lvl,
            condition_notes=cond_note,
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
    timeout: int = 45,
    country_codes: Optional[List[str]] = None,
    category: str = "all",
    offset: int = 0,
) -> List[PlaceCandidate]:
    sparql = build_wikidata_sparql(
        country_code=country_code,
        limit=limit,
        country_codes=country_codes,
        category=category,
        offset=offset,
    )
    resolved_country = (
        country_name
        or (COUNTRY_NAMES.get(country_code.upper(), country_code) if country_code else "Unknown")
    )
    last_exc: Optional[Exception] = None
    for attempt in range(2):
        try:
            resp = requests.get(
                wikidata_url,
                params={"format": "json", "query": sparql},
                headers={
                    "User-Agent": user_agent,
                    "Accept": "application/sparql-results+json",
                },
                timeout=timeout,
            )
            if resp.status_code in (429, 502, 503, 504) and attempt == 0:
                time.sleep(3.5)
                continue
            resp.raise_for_status()
            return parse_wikidata_payload(
                resp.json(),
                default_country=resolved_country,
                limit=limit,
                category=category,
            )
        except requests.Timeout:
            raise
        except requests.RequestException as exc:
            last_exc = exc
            if attempt == 0:
                time.sleep(2.5)
                continue
            raise
    assert last_exc is not None
    raise last_exc
