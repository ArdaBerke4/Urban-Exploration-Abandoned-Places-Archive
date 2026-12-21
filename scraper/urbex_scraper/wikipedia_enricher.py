from __future__ import annotations

import logging
import re
import time
from typing import Dict, List, Optional, Tuple
from urllib.parse import unquote, urlparse
import requests

from .models import PlaceCandidate, clean_text, normalize_https_url

log = logging.getLogger(__name__)

DEFAULT_USER_AGENT = (
    "UrbexArchiveScraper/0.3 (CME3401 Academic Project; "
    "https://github.com/ArdaBerke4/Urban-Exploration-Abandoned-Places-Archive)"
)

WIKI_URL_RE = re.compile(r"^https?://([a-z]{2})\.wikipedia\.org/wiki/(.+)$")


def extract_wiki_lang_title(url: Optional[str]) -> Optional[Tuple[str, str]]:
    if not url:
        return None
    m = WIKI_URL_RE.match(url.strip())
    if not m:
        return None
    lang = m.group(1).lower()
    raw_title = m.group(2).split("#", 1)[0]
    title = unquote(raw_title).replace("_", " ").strip()
    if not title:
        return None
    return lang, title


def enrich_places_with_wikipedia(
    places: List[PlaceCandidate],
    batch_size: int = 40,
    max_sentences: int = 3,
    user_agent: str = DEFAULT_USER_AGENT,
    timeout: int = 25,
    delay_seconds: float = 0.25,
) -> int:
    """Batch-enrich descriptions and missing photos via MediaWiki Action API (40-50 titles/request)."""
    by_lang: Dict[str, List[Tuple[str, PlaceCandidate]]] = {}
    for p in places:
        # Skip places that already have a rich multi-sentence description AND an image
        if p.description and len(p.description) >= 220 and p.image_url:
            continue
        parsed = extract_wiki_lang_title(p.source_url)
        if not parsed:
            continue
        lang, title = parsed
        by_lang.setdefault(lang, []).append((title, p))

    session = requests.Session()
    session.headers.update({"User-Agent": user_agent, "Accept": "application/json"})
    enriched_count = 0

    for lang, items in by_lang.items():
        api_url = f"https://{lang}.wikipedia.org/w/api.php"
        for start in range(0, len(items), batch_size):
            chunk = items[start : start + batch_size]
            titles_map: Dict[str, List[PlaceCandidate]] = {}
            for title, cand in chunk:
                titles_map.setdefault(title, []).append(cand)

            params = {
                "action": "query",
                "format": "json",
                "formatversion": "2",
                "prop": "extracts|pageimages",
                "exintro": "1",
                "explaintext": "1",
                "exsentences": str(max_sentences),
                "exlimit": "max",
                "piprop": "original|thumbnail",
                "pithumbsize": "800",
                "redirects": "1",
                "titles": "|".join(titles_map.keys()),
            }
            try:
                resp = session.get(api_url, params=params, timeout=timeout)
                if resp.status_code != 200:
                    log.warning("Wikipedia batch API (%s) returned HTTP %s", lang, resp.status_code)
                    continue
                data = resp.json()
            except (requests.RequestException, ValueError) as exc:
                log.warning("Wikipedia batch enrich error (%s): %s", lang, exc)
                continue

            query = data.get("query") or {}
            # Resolve normalized & redirected title aliases back to our requested keys
            alias_to_orig: Dict[str, str] = {t: t for t in titles_map}
            for norm in query.get("normalized") or []:
                frm, to = norm.get("from"), norm.get("to")
                if frm in alias_to_orig and to:
                    alias_to_orig[to] = alias_to_orig[frm]
            for redir in query.get("redirects") or []:
                frm, to = redir.get("from"), redir.get("to")
                if frm in alias_to_orig and to:
                    alias_to_orig[to] = alias_to_orig[frm]

            for page in query.get("pages") or []:
                if page.get("missing"):
                    continue
                page_title = page.get("title")
                orig_key = alias_to_orig.get(page_title)
                if not orig_key or orig_key not in titles_map:
                    continue

                extract = clean_text(page.get("extract"))
                img = normalize_https_url(
                    (page.get("original") or {}).get("source")
                    or (page.get("thumbnail") or {}).get("source")
                )

                for cand in titles_map[orig_key]:
                    updated = False
                    if extract and len(extract) > len(cand.description or ""):
                        meta_suffix_parts = []
                        if cand.architectural_style and cand.architectural_style.lower() not in extract.lower():
                            meta_suffix_parts.append(f"Architectural style: {cand.architectural_style}.")
                        if cand.heritage_designation and cand.heritage_designation.lower() not in extract.lower():
                            meta_suffix_parts.append(f"Heritage status: {cand.heritage_designation}.")
                        full_desc = extract + (" " + " ".join(meta_suffix_parts) if meta_suffix_parts else "")
                        cand.description = full_desc[:1800]
                        updated = True
                    if img and not cand.image_url:
                        cand.image_url = img
                        cand.image_caption = f"{cand.name} (Wikipedia / Wikimedia Commons)"[:300]
                        updated = True
                    if updated:
                        enriched_count += 1

            if delay_seconds > 0:
                time.sleep(delay_seconds)

    return enriched_count
