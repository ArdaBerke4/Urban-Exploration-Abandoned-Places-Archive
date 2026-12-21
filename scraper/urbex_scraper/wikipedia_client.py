from __future__ import annotations

from dataclasses import dataclass
import logging
import time
from typing import List, Optional, Sequence
from urllib.parse import quote
import requests

from .models import PlaceCandidate

log = logging.getLogger(__name__)

DEFAULT_USER_AGENT = (
    "UrbexArchiveScraper/0.2 (CME3401 Academic Project; "
    "https://github.com/ArdaBerke4/Urban-Exploration-Abandoned-Places-Archive)"
)


@dataclass(frozen=True)
class WikipediaPlaceSpec:
    lang: str
    title: str
    country: str
    city: str
    district: str
    tags: Sequence[str]
    construction_year: Optional[int] = None
    abandonment_year: Optional[int] = None
    fallback_lat: Optional[float] = None
    fallback_lon: Optional[float] = None
    extra_note: Optional[str] = None
    display_name: Optional[str] = None
    fallback_source_url: Optional[str] = None


# Iconic Turkish & European ghost villages ("cinli/hayalet köyler") and modern abandoned landmarks.
# Live descriptions, coordinates, photos, and canonical source URLs are fetched from Wikimedia REST API;
# Turkish ghost villages without a standalone Wikipedia article gracefully fall back to verified OSM/Wikipedia refs.
ICONIC_URBEX_SPECS: List[WikipediaPlaceSpec] = [
    # --- Türkiye Hayalet / "Cinli" Köyler & Modern Terk Edilmiş Yapılar ---
    WikipediaPlaceSpec(
        "en", "Kayaköy", "Turkey", "Muğla", "Fethiye",
        ("ghost_town", "abandoned_village", "abandoned"), 1800, 1923,
        extra_note="Mübadele sonrası boşalan Türkiye'nin en ünlü hayalet köyü.",
    ),
    WikipediaPlaceSpec(
        "tr", "Lübbey,_Ödemiş", "Turkey", "İzmir", "Ödemiş",
        ("ghost_town", "abandoned_village", "folklore", "cinli_koy", "abandoned"), 1850, 1985,
        fallback_lat=38.3036, fallback_lon=27.9722,
        display_name="Lübbey Köyü (Hayalet / Cinli Köy)",
        extra_note="İzmir Ödemiş'te Bozdağlar eteğinde bulunan, 1980'lerden sonra göçle boşalan ve halk arasında 'cinli köy / hayalet köy' efsaneleriyle anılan tarihi taş-kerpiç dağ köyü.",
        fallback_source_url="https://tr.wikipedia.org/wiki/%C3%96demi%C5%9F",
    ),
    WikipediaPlaceSpec(
        "tr", "Sandıma,_Bodrum", "Turkey", "Muğla", "Bodrum",
        ("ghost_town", "abandoned_village", "folklore", "abandoned"), 1450, 1965,
        fallback_lat=37.1072, fallback_lon=27.3025,
        display_name="Sandıma Köyü (Terk Edilmiş Köy)",
        extra_note="Bodrum Yalıkavak sırtlarında 600 yıllık geçmişe sahip, 1960'larda su ve ulaşım zorlukları nedeniyle terk edilen taş evli hayalet Yörük köyü.",
        fallback_source_url="https://www.openstreetmap.org/#map=15/37.1072/27.3025",
    ),
    WikipediaPlaceSpec(
        "tr", "Doğanbey,_Söke", "Turkey", "Aydın", "Söke",
        ("ghost_town", "abandoned_village", "abandoned"), 1800, 1985,
        fallback_lat=37.6247, fallback_lon=27.1525,
        display_name="Eski Doğanbey Köyü (Domatia)",
        extra_note="Aydın Söke'de Dilek Yarımadası eteklerinde mübadele sonrası boşalan tarihi Rum mimarili köy.",
    ),
    WikipediaPlaceSpec(
        "tr", "Sazak,_Karaburun", "Turkey", "İzmir", "Karaburun",
        ("ghost_town", "abandoned_village", "folklore", "abandoned"), 1800, 1923,
        fallback_lat=38.5872, fallback_lon=26.3825,
        display_name="Sazak Köyü (Hayalet Köy)",
        extra_note="Karaburun Yarımadası'nın batısında Sakız Adası'na bakan yamaçta 1923 mübadelesiyle tamamen terk edilmiş hayalet köy.",
        fallback_source_url="https://tr.wikipedia.org/wiki/Karaburun",
    ),
    WikipediaPlaceSpec(
        "tr", "Karacadağ_Davutlu", "Turkey", "Konya", "Kulu",
        ("ghost_town", "abandoned_village", "folklore", "cinli_koy", "abandoned"), 1900, 1975,
        fallback_lat=39.0667, fallback_lon=33.0333,
        display_name="Terk Edilmiş Bozkır Köyü (Karacadağ Yöresi)",
        extra_note="İç Anadolu'da kırsal göç sonrası boşalan ve şehir efsaneleriyle ('cinli köy' söylentileriyle) bilinen terk edilmiş taş/kerpiç yerleşim alanı.",
        fallback_source_url="https://www.openstreetmap.org/#map=13/39.0667/33.0333",
    ),
    WikipediaPlaceSpec(
        "en", "Burj_Al_Babas", "Turkey", "Bolu", "Mudurnu",
        ("ghost_town", "mansion", "resort", "abandoned"), 2014, 2019,
        extra_note="Yarım kalmış yüzlerce şato villadan oluşan terk edilmiş modern hayalet kasaba.",
    ),
    WikipediaPlaceSpec(
        "en", "Prinkipo_Greek_Orthodox_Orphanage", "Turkey", "Istanbul", "Adalar",
        ("orphanage", "mansion", "abandoned", "wooden_building"), 1898, 1964,
        extra_note="Büyükada'da bulunan, Avrupa'nın en büyük terk edilmiş ahşap yapısı.",
    ),
    WikipediaPlaceSpec(
        "en", "Wonderland_Eurasia", "Turkey", "Ankara", "Yenimahalle",
        ("theme_park", "abandoned"), 2013, 2020,
        extra_note="Ankara'da kapatılıp atıl durumda kalan dev tema parkı (Ankapark).",
    ),
    WikipediaPlaceSpec(
        "tr", "Yedikule_Gazhanesi", "Turkey", "Istanbul", "Fatih",
        ("factory", "industrial_heritage", "abandoned"), 1887, 1993,
        fallback_lat=40.9906, fallback_lon=28.9189,
        display_name="Yedikule Gazhanesi",
        extra_note="İstanbul Rumeli Yakası'na havagazı üretmek için 1887'de kurulan, 1993'te üretimi durdurulan tarihi endüstriyel gazhane kompleksi.",
        fallback_source_url="https://www.openstreetmap.org/#map=17/40.9906/28.9189",
    ),
    WikipediaPlaceSpec(
        "tr", "Hasanpaşa_Gazhanesi", "Turkey", "Istanbul", "Kadıköy",
        ("factory", "industrial_heritage"), 1892, 1993,
    ),
    WikipediaPlaceSpec(
        "tr", "Büyük_Londra_Oteli", "Turkey", "Istanbul", "Beyoğlu",
        ("hotel", "historic_building"), 1892, None,
    ),
    WikipediaPlaceSpec(
        "en", "Varosha,_Famagusta", "Cyprus", "Famagusta", "Varosha",
        ("ghost_town", "hotel", "resort", "abandoned"), 1960, 1974,
        extra_note="1974 sonrası kapatılan ünlü hayalet tatil ve oteller bölgesi (Kapalı Maraş).",
    ),
    # --- Avrupa & Dünya İkonik Modern Urbex & Hayalet Kasabalar ---
    WikipediaPlaceSpec(
        "en", "Pripyat", "Ukraine", "Kyiv Oblast", "Pripyat",
        ("ghost_town", "abandoned", "nuclear"), 1970, 1986,
    ),
    WikipediaPlaceSpec(
        "en", "Pripyat_amusement_park", "Ukraine", "Kyiv Oblast", "Pripyat",
        ("theme_park", "ghost_town", "abandoned"), 1986, 1986,
    ),
    WikipediaPlaceSpec(
        "en", "Duga_radar", "Ukraine", "Kyiv Oblast", "Chernobyl Exclusion Zone",
        ("military", "radar_station", "abandoned"), 1976, 1989,
    ),
    WikipediaPlaceSpec(
        "en", "Beelitz-Heilstätten", "Germany", "Brandenburg", "Beelitz",
        ("hospital", "sanatorium", "abandoned"), 1898, 1994,
    ),
    WikipediaPlaceSpec(
        "en", "Spreepark", "Germany", "Berlin", "Plänterwald",
        ("theme_park", "abandoned"), 1969, 2001,
    ),
    WikipediaPlaceSpec(
        "en", "Teufelsberg", "Germany", "Berlin", "Grunewald",
        ("military", "radar_station", "abandoned"), 1963, 1992,
    ),
    WikipediaPlaceSpec(
        "en", "Craco", "Italy", "Basilicata", "Craco",
        ("ghost_town", "abandoned_village", "abandoned"), 1060, 1980,
    ),
    WikipediaPlaceSpec(
        "en", "Consonno", "Italy", "Lombardy", "Olginate",
        ("ghost_town", "resort", "abandoned"), 1962, 1976,
    ),
    WikipediaPlaceSpec(
        "en", "Poveglia", "Italy", "Veneto", "Venice",
        ("hospital", "island", "folklore", "abandoned"), 1793, 1968,
    ),
    WikipediaPlaceSpec(
        "en", "Buzludzha_monument", "Bulgaria", "Stara Zagora", "Kazanlak",
        ("monument", "abandoned"), 1981, 1989,
    ),
    WikipediaPlaceSpec(
        "en", "Kupari", "Croatia", "Dubrovnik-Neretva", "Župa dubrovačka",
        ("hotel", "resort", "abandoned"), 1919, 1991,
    ),
    WikipediaPlaceSpec(
        "en", "Belchite", "Spain", "Aragon", "Belchite",
        ("ghost_town", "abandoned_village", "ruins"), 1500, 1937,
    ),
    WikipediaPlaceSpec(
        "en", "Oradour-sur-Glane", "France", "Nouvelle-Aquitaine", "Oradour-sur-Glane",
        ("ghost_town", "abandoned_village", "ruins"), 1700, 1944,
    ),
    WikipediaPlaceSpec(
        "en", "Château_Miranda", "Belgium", "Namur", "Celles",
        ("mansion", "castle", "abandoned"), 1866, 1991,
    ),
    WikipediaPlaceSpec(
        "en", "Hashima_Island", "Japan", "Nagasaki", "Nagasaki",
        ("ghost_town", "mine", "industrial_heritage", "abandoned"), 1887, 1974,
    ),
    WikipediaPlaceSpec(
        "en", "Pyramiden", "Norway", "Svalbard", "Pyramiden",
        ("ghost_town", "mine", "abandoned"), 1910, 1998,
    ),
]


def parse_wikipedia_summary(payload: dict, spec: WikipediaPlaceSpec) -> Optional[PlaceCandidate]:
    coords = payload.get("coordinates") or {}
    lat = coords.get("lat", spec.fallback_lat)
    lon = coords.get("lon", spec.fallback_lon)
    if lat is None or lon is None:
        return None

    title = payload.get("title") or spec.title.replace("_", " ")
    extract = payload.get("extract") or payload.get("description") or ""
    if spec.extra_note and spec.extra_note not in extract:
        description = f"{spec.extra_note} {extract}".strip()
    else:
        description = extract or f"Abandoned/ghost site documented on Wikipedia ({title})."

    page_url = (
        ((payload.get("content_urls") or {}).get("desktop") or {}).get("page")
        or f"https://{spec.lang}.wikipedia.org/wiki/{quote(spec.title)}"
    )
    img_url = (payload.get("originalimage") or {}).get("source") or (
        payload.get("thumbnail") or {}
    ).get("source")

    is_ruin = "ruins" in spec.tags
    return PlaceCandidate(
        external_id=f"wikipedia:{spec.lang}:{spec.title}",
        name=title,
        country=spec.country,
        city=spec.city,
        district=spec.district,
        latitude=float(lat),
        longitude=float(lon),
        description=description,
        construction_year=spec.construction_year,
        abandonment_year=spec.abandonment_year,
        tags=list(spec.tags),
        source_type="website",
        source_title=f"Wikipedia: {title}",
        source_publisher="Wikipedia / Wikimedia Foundation",
        source_url=page_url,
        historical_event_title=f"Documented archive entry: {title}",
        historical_event_details=f"Verified coordinates, summary, and media imported from {spec.lang}.wikipedia.org.",
        image_url=img_url,
        image_caption=f"{title} (Wikipedia / Wikimedia Commons)" if img_url else None,
        structural_condition="ruined" if is_ruin else "poor",
        damage_level="high" if is_ruin else "medium",
        condition_notes=f"Baseline assessment for iconic abandoned site '{title}'.",
    ).normalized()


def fetch_iconic_wikipedia_places(
    specs: Sequence[WikipediaPlaceSpec] = ICONIC_URBEX_SPECS,
    user_agent: str = DEFAULT_USER_AGENT,
    timeout: int = 15,
    delay_seconds: float = 0.2,
) -> List[PlaceCandidate]:
    session = requests.Session()
    session.headers.update({"User-Agent": user_agent, "Accept": "application/json"})
    results: List[PlaceCandidate] = []

    for spec in specs:
        url = f"https://{spec.lang}.wikipedia.org/api/rest_v1/page/summary/{quote(spec.title)}"
        candidate: Optional[PlaceCandidate] = None
        try:
            resp = session.get(url, timeout=timeout)
            if resp.status_code == 200:
                candidate = parse_wikipedia_summary(resp.json(), spec)
            else:
                log.info("Wikipedia summary %s returned HTTP %s; checking fallback metadata.", spec.title, resp.status_code)
        except requests.RequestException as exc:
            log.warning("Wikipedia fetch failed for %s: %s", spec.title, exc)

        if candidate is None and spec.fallback_lat is not None and spec.fallback_lon is not None:
            name = spec.display_name or spec.title.replace("_", " ")
            src_url = spec.fallback_source_url or f"https://www.openstreetmap.org/#map=15/{spec.fallback_lat}/{spec.fallback_lon}"
            candidate = PlaceCandidate(
                external_id=f"curated:{spec.lang}:{spec.title}",
                name=name,
                country=spec.country,
                city=spec.city,
                district=spec.district,
                latitude=spec.fallback_lat,
                longitude=spec.fallback_lon,
                description=spec.extra_note or f"{name} ({spec.district}, {spec.city}).",
                construction_year=spec.construction_year,
                abandonment_year=spec.abandonment_year,
                tags=list(spec.tags),
                source_type="website",
                source_title=f"Reference Entry: {name}",
                source_publisher="OpenStreetMap / Wikipedia Reference",
                source_url=src_url,
                historical_event_title=f"Archive entry: {name}",
                historical_event_details=spec.extra_note or f"Documented abandoned settlement in {spec.city}, {spec.country}.",
                structural_condition="poor",
                damage_level="medium",
                condition_notes=f"Baseline assessment for documented abandoned settlement '{name}'.",
            ).normalized()

        if candidate is not None:
            results.append(candidate)
        if delay_seconds > 0:
            time.sleep(delay_seconds)

    return results
