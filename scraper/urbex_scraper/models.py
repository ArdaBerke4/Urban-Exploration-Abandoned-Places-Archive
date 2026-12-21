from __future__ import annotations

from dataclasses import dataclass, field
from datetime import date
import re
from typing import List, Optional
import unicodedata

ALLOWED_SOURCE_TYPES = {
    "book",
    "article",
    "archive",
    "website",
    "official_document",
    "newspaper",
    "other",
}

ALLOWED_STRUCTURAL_CONDITIONS = {
    "intact",
    "good",
    "fair",
    "poor",
    "ruined",
    "demolished",
}

ALLOWED_DAMAGE_LEVELS = {
    "low",
    "medium",
    "high",
    "critical",
}


def clean_text(value: Optional[str]) -> Optional[str]:
    if value is None:
        return None
    cleaned = re.sub(r"[\x00-\x08\x0b\x0c\x0e-\x1f]", "", str(value)).strip()
    return cleaned if cleaned else None


def truncate(value: Optional[str], max_len: int) -> Optional[str]:
    cleaned = clean_text(value)
    if cleaned is None:
        return None
    return cleaned if len(cleaned) <= max_len else cleaned[:max_len].rstrip()


def normalize_location_name(value: Optional[str], max_len: int = 60) -> Optional[str]:
    """Fold Turkish/European diacritics to canonical ASCII so Izmir/İzmir never split."""
    cleaned = clean_text(value)
    if cleaned is None:
        return None
    cleaned = re.sub(r"\s+", " ", cleaned)
    cleaned = cleaned.replace("\u0130", "I").replace("\u0131", "i")
    decomposed = unicodedata.normalize("NFKD", cleaned)
    folded = "".join(ch for ch in decomposed if not unicodedata.combining(ch))
    return folded if len(folded) <= max_len else folded[:max_len].rstrip()


def normalize_tag(raw: str) -> str:
    cleaned = re.sub(r"[^a-z0-9]+", "_", raw.strip().lower()).strip("_")
    return cleaned[:50]


def normalize_https_url(raw: Optional[str], max_len: int = 500) -> Optional[str]:
    cleaned = clean_text(raw)
    if not cleaned:
        return None
    if cleaned.startswith("http://"):
        cleaned = "https://" + cleaned[len("http://") :]
    if not cleaned.startswith("https://"):
        return None
    return cleaned if len(cleaned) <= max_len else None


@dataclass
class PlaceCandidate:
    external_id: str
    name: str
    country: str
    city: str
    district: str
    latitude: float
    longitude: float
    description: Optional[str] = None
    construction_year: Optional[int] = None
    abandonment_year: Optional[int] = None
    tags: List[str] = field(default_factory=list)
    source_type: str = "website"
    source_title: Optional[str] = None
    source_publisher: Optional[str] = None
    source_url: Optional[str] = None
    historical_event_title: Optional[str] = None
    historical_event_date: Optional[date] = None
    historical_event_details: Optional[str] = None
    image_url: Optional[str] = None
    image_caption: Optional[str] = None
    heritage_designation: Optional[str] = None
    architectural_style: Optional[str] = None
    architect: Optional[str] = None
    structural_condition: Optional[str] = None
    damage_level: Optional[str] = None
    condition_notes: Optional[str] = None

    def normalized(self) -> Optional["PlaceCandidate"]:
        """Enforce database/schema.sql constraints (C-4, C-5, C-6, C-9, VARCHAR limits)."""
        name = truncate(self.name, 150)
        country = normalize_location_name(self.country or "Unknown", 60)
        city = normalize_location_name(self.city or "Unknown", 60)
        district = normalize_location_name(self.district or city or "Unknown", 60)
        if not name or not country or not city or not district:
            return None

        try:
            lat = round(float(self.latitude), 6)
            lon = round(float(self.longitude), 6)
        except (TypeError, ValueError):
            return None

        if not (-90.0 <= lat <= 90.0 and -180.0 <= lon <= 180.0):
            return None

        current_year = date.today().year
        c_year = self.construction_year
        a_year = self.abandonment_year
        if c_year is not None and (c_year < 1 or c_year > current_year):
            c_year = None
        if a_year is not None and (a_year < 1 or a_year > current_year):
            a_year = None
        if c_year is not None and a_year is not None and a_year < c_year:
            a_year = None

        ev_date = self.historical_event_date
        if ev_date is not None and ev_date > date.today():
            ev_date = None

        src_type = self.source_type if self.source_type in ALLOWED_SOURCE_TYPES else "website"
        norm_tags: List[str] = []
        seen = set()
        for t in self.tags:
            nt = normalize_tag(t)
            if nt and nt not in seen:
                seen.add(nt)
                norm_tags.append(nt)
        if not norm_tags:
            norm_tags = ["abandoned"]

        struct_cond = (
            self.structural_condition.lower()
            if self.structural_condition and self.structural_condition.lower() in ALLOWED_STRUCTURAL_CONDITIONS
            else None
        )
        dmg_lvl = (
            self.damage_level.lower()
            if self.damage_level and self.damage_level.lower() in ALLOWED_DAMAGE_LEVELS
            else None
        )
        if struct_cond and not dmg_lvl:
            dmg_lvl = "high" if struct_cond in ("ruined", "demolished") else "medium"
        if dmg_lvl and not struct_cond:
            struct_cond = "ruined" if dmg_lvl in ("high", "critical") else "poor"

        return PlaceCandidate(
            external_id=clean_text(self.external_id) or f"ext:{name.lower()}",
            name=name,
            country=country,
            city=city,
            district=district,
            latitude=lat,
            longitude=lon,
            description=clean_text(self.description),
            construction_year=c_year,
            abandonment_year=a_year,
            tags=norm_tags,
            source_type=src_type,
            source_title=truncate(self.source_title, 200),
            source_publisher=truncate(self.source_publisher, 150),
            source_url=normalize_https_url(self.source_url, 500),
            historical_event_title=truncate(self.historical_event_title, 200),
            historical_event_date=ev_date,
            historical_event_details=clean_text(self.historical_event_details),
            image_url=normalize_https_url(self.image_url, 500),
            image_caption=truncate(self.image_caption, 300),
            heritage_designation=truncate(self.heritage_designation, 150),
            architectural_style=truncate(self.architectural_style, 100),
            architect=truncate(self.architect, 100),
            structural_condition=struct_cond,
            damage_level=dmg_lvl,
            condition_notes=clean_text(self.condition_notes),
        )
