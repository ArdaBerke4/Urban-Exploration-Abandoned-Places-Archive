from __future__ import annotations

from html.parser import HTMLParser
import json
import logging
import time
from typing import Dict, Iterable, List, Optional, Tuple
from urllib.parse import urlparse
from urllib.robotparser import RobotFileParser
import requests

from .models import PlaceCandidate, normalize_https_url

log = logging.getLogger(__name__)

DEFAULT_USER_AGENT = "UrbexArchiveScraper/0.1 (+https://github.com/ArdaBerke4/Urban-Exploration-Abandoned-Places-Archive)"

PLACE_SCHEMA_TYPES = {
    "place",
    "landmarksorhistoricalbuildings",
    "touristattraction",
    "civicstructure",
    "residence",
    "localbusiness",
    "accommodation",
    "hospital",
    "school",
}

CHALLENGE_MARKERS = (
    "cf-browser-verification",
    "challenge-platform",
    "just a moment...",
    "g-recaptcha",
    "h-captcha",
    "cf-turnstile",
)


class _JsonLdAndMetaParser(HTMLParser):
    """Stdlib HTML parser extracting <script type='application/ld+json'> and geo/OG meta tags."""

    def __init__(self) -> None:
        super().__init__()
        self._in_jsonld = False
        self._buffer: List[str] = []
        self.jsonld_blocks: List[str] = []
        self.meta: Dict[str, str] = {}

    def handle_starttag(self, tag: str, attrs: List[Tuple[str, Optional[str]]]) -> None:
        attr_map = {k.lower(): (v or "") for k, v in attrs}
        t = tag.lower()
        if t == "script" and "ld+json" in attr_map.get("type", "").lower():
            self._in_jsonld = True
            self._buffer = []
        elif t == "meta":
            key = (attr_map.get("property") or attr_map.get("name") or "").lower().strip()
            content = attr_map.get("content", "").strip()
            if key and content and key not in self.meta:
                self.meta[key] = content

    def handle_data(self, data: str) -> None:
        if self._in_jsonld:
            self._buffer.append(data)

    def handle_endtag(self, tag: str) -> None:
        if tag.lower() == "script" and self._in_jsonld:
            raw = "".join(self._buffer).strip()
            if raw:
                self.jsonld_blocks.append(raw)
            self._in_jsonld = False
            self._buffer = []


def _iter_jsonld_objects(obj: object) -> Iterable[dict]:
    if isinstance(obj, list):
        for item in obj:
            yield from _iter_jsonld_objects(item)
    elif isinstance(obj, dict):
        yield obj
        graph = obj.get("@graph")
        if graph is not None:
            yield from _iter_jsonld_objects(graph)
        main_entity = obj.get("mainEntity")
        if main_entity is not None:
            yield from _iter_jsonld_objects(main_entity)


def _has_place_type(node: dict) -> bool:
    raw_type = node.get("@type")
    if isinstance(raw_type, str):
        return raw_type.lower() in PLACE_SCHEMA_TYPES
    if isinstance(raw_type, list):
        return any(isinstance(t, str) and t.lower() in PLACE_SCHEMA_TYPES for t in raw_type)
    return False


def _extract_image_url(raw_image: object) -> Optional[str]:
    if isinstance(raw_image, str):
        return normalize_https_url(raw_image)
    if isinstance(raw_image, list) and raw_image:
        return _extract_image_url(raw_image[0])
    if isinstance(raw_image, dict):
        return normalize_https_url(raw_image.get("url") or raw_image.get("contentUrl"))
    return None


def parse_html_for_places(
    html: str,
    page_url: str,
    default_country: str = "Unknown",
) -> List[PlaceCandidate]:
    """Parse schema.org/Place JSON-LD blocks (or OpenGraph geo meta tags) from HTML."""
    parser = _JsonLdAndMetaParser()
    parser.feed(html)

    parsed_host = urlparse(page_url).netloc or "external"
    results: List[PlaceCandidate] = []

    for block in parser.jsonld_blocks:
        try:
            data = json.loads(block)
        except json.JSONDecodeError:
            continue

        for node in _iter_jsonld_objects(data):
            if not _has_place_type(node):
                continue
            geo = node.get("geo")
            if isinstance(geo, list) and geo:
                geo = geo[0]
            if not isinstance(geo, dict):
                continue
            lat = geo.get("latitude")
            lon = geo.get("longitude")
            name = node.get("name")
            if lat is None or lon is None or not name:
                continue

            addr = node.get("address") if isinstance(node.get("address"), dict) else {}
            country = addr.get("addressCountry") or default_country or "Unknown"
            if isinstance(country, dict):
                country = country.get("name") or default_country or "Unknown"
            city = addr.get("addressLocality") or addr.get("addressRegion") or "Unknown"
            district = addr.get("streetAddress") or addr.get("addressRegion") or city or "Unknown"

            raw_keywords = node.get("keywords")
            tags = ["abandoned"]
            if isinstance(raw_keywords, str):
                tags.extend(k.strip() for k in raw_keywords.split(",") if k.strip())
            elif isinstance(raw_keywords, list):
                tags.extend(str(k).strip() for k in raw_keywords if str(k).strip())

            img_url = _extract_image_url(node.get("image"))
            candidate = PlaceCandidate(
                external_id=f"web:{page_url}",
                name=str(name),
                country=str(country),
                city=str(city),
                district=str(district),
                latitude=float(lat),
                longitude=float(lon),
                description=node.get("description") or parser.meta.get("og:description"),
                tags=tags,
                source_type="website",
                source_title=f"{parsed_host}: {name}",
                source_publisher=parsed_host,
                source_url=page_url,
                historical_event_title=f"Cataloged from {parsed_host}",
                historical_event_details=f"Extracted from schema.org JSON-LD at {page_url}.",
                image_url=img_url,
                image_caption=f"{name} ({parsed_host})" if img_url else None,
            ).normalized()
            if candidate is not None:
                results.append(candidate)

    if not results:
        meta = parser.meta
        lat = meta.get("place:location:latitude") or meta.get("geo.position", "").split(";")[0].strip() or None
        lon = meta.get("place:location:longitude")
        if lon is None and ";" in meta.get("geo.position", ""):
            lon = meta["geo.position"].split(";")[1].strip()
        title = meta.get("og:title") or meta.get("twitter:title")
        if title and lat and lon:
            try:
                candidate = PlaceCandidate(
                    external_id=f"web:{page_url}",
                    name=title,
                    country=default_country or "Unknown",
                    city="Unknown",
                    district="Unknown",
                    latitude=float(lat),
                    longitude=float(lon),
                    description=meta.get("og:description") or meta.get("description"),
                    tags=["abandoned"],
                    source_type="website",
                    source_title=f"{parsed_host}: {title}",
                    source_publisher=parsed_host,
                    source_url=page_url,
                    historical_event_title=f"Cataloged from {parsed_host}",
                    historical_event_details=f"Extracted from page metadata at {page_url}.",
                    image_url=normalize_https_url(meta.get("og:image")),
                    image_caption=f"{title} ({parsed_host})" if meta.get("og:image") else None,
                ).normalized()
                if candidate is not None:
                    results.append(candidate)
            except ValueError:
                pass

    return results


class PoliteJsonLdScraper:
    """Fetches public pages strictly obeying robots.txt, crawl-delay, and stopping on bot challenges."""

    def __init__(
        self,
        user_agent: str = DEFAULT_USER_AGENT,
        delay_seconds: float = 2.0,
        timeout: int = 20,
    ) -> None:
        self.user_agent = user_agent
        self.delay_seconds = max(0.5, delay_seconds)
        self.timeout = timeout
        self._robots_cache: Dict[str, Optional[RobotFileParser]] = {}
        self._last_request_by_host: Dict[str, float] = {}
        self._session = requests.Session()
        self._session.headers.update({"User-Agent": user_agent, "Accept": "text/html,application/xhtml+xml"})

    def _get_robots(self, scheme: str, host: str) -> Optional[RobotFileParser]:
        origin = f"{scheme}://{host}"
        if origin in self._robots_cache:
            return self._robots_cache[origin]

        rp = RobotFileParser()
        robots_url = f"{origin}/robots.txt"
        try:
            resp = self._session.get(robots_url, timeout=min(self.timeout, 10))
            if resp.status_code == 200:
                rp.parse(resp.text.splitlines())
                self._robots_cache[origin] = rp
                return rp
            if resp.status_code in (401, 403):
                # Access restricted -> treat conservatively as disallowed
                rp.parse(["User-agent: *", "Disallow: /"])
                self._robots_cache[origin] = rp
                return rp
        except requests.RequestException as exc:
            log.warning("Could not fetch %s (%s); skipping host conservatively.", robots_url, exc)
            rp.parse(["User-agent: *", "Disallow: /"])
            self._robots_cache[origin] = rp
            return rp

        self._robots_cache[origin] = None
        return None

    def is_allowed(self, url: str) -> Tuple[bool, float]:
        parsed = urlparse(url)
        if parsed.scheme not in ("http", "https") or not parsed.netloc:
            return False, self.delay_seconds
        rp = self._get_robots(parsed.scheme, parsed.netloc)
        if rp is None:
            return True, self.delay_seconds
        allowed = rp.can_fetch(self.user_agent, url)
        crawl_delay = rp.crawl_delay(self.user_agent) or rp.crawl_delay("*")
        effective_delay = max(self.delay_seconds, float(crawl_delay)) if crawl_delay else self.delay_seconds
        return allowed, effective_delay

    def scrape_urls(
        self,
        urls: Iterable[str],
        default_country: str = "Unknown",
    ) -> Tuple[List[PlaceCandidate], List[str]]:
        places: List[PlaceCandidate] = []
        skipped: List[str] = []

        for raw_url in urls:
            url = raw_url.strip()
            if not url or url.startswith("#"):
                continue

            allowed, delay = self.is_allowed(url)
            if not allowed:
                msg = f"SKIPPED (robots.txt disallows): {url}"
                log.info(msg)
                skipped.append(msg)
                continue

            host = urlparse(url).netloc
            last_ts = self._last_request_by_host.get(host)
            if last_ts is not None:
                wait = delay - (time.monotonic() - last_ts)
                if wait > 0:
                    time.sleep(wait)

            try:
                resp = self._session.get(url, timeout=self.timeout)
                self._last_request_by_host[host] = time.monotonic()
            except requests.RequestException as exc:
                skipped.append(f"SKIPPED (network error: {exc}): {url}")
                continue

            if resp.status_code in (401, 403, 429):
                skipped.append(f"SKIPPED (HTTP {resp.status_code} access/rate restricted): {url}")
                continue
            if resp.status_code != 200:
                skipped.append(f"SKIPPED (HTTP {resp.status_code}): {url}")
                continue

            body_lower = resp.text.lower()
            if any(marker in body_lower for marker in CHALLENGE_MARKERS):
                skipped.append(f"SKIPPED (bot/CAPTCHA challenge detected; not bypassing): {url}")
                continue

            extracted = parse_html_for_places(resp.text, page_url=url, default_country=default_country)
            if not extracted:
                skipped.append(f"SKIPPED (no schema.org/Place JSON-LD or geo metadata found): {url}")
            else:
                places.extend(extracted)

        return places, skipped
