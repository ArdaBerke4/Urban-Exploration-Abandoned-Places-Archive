from datetime import date
import unittest
from unittest.mock import MagicMock, patch

from urbex_scraper.jsonld_scraper import PoliteJsonLdScraper, parse_html_for_places
from urbex_scraper.models import PlaceCandidate
from urbex_scraper.overpass_client import build_overpass_query, parse_overpass_payload
from urbex_scraper.sql_exporter import deduplicate_candidates, generate_seed_sql
from urbex_scraper.wikidata_client import build_wikidata_sparql, parse_wikidata_payload
from urbex_scraper.wikipedia_client import WikipediaPlaceSpec, parse_wikipedia_summary
from urbex_scraper.wikipedia_enricher import extract_wiki_lang_title


class ScraperTests(unittest.TestCase):
    def test_overpass_query_sanitizes_city_and_parses_elements(self) -> None:
        query = build_overpass_query(country_code="tr", city='Izmir"; out; //', limit=10)
        self.assertIn('area["ISO3166-1"="TR"]', query)
        self.assertNotIn('"; out;', query)
        self.assertIn("out center tags 10;", query)

        payload = {
            "elements": [
                {
                    "type": "way",
                    "id": 1001,
                    "center": {"lat": 38.4382195, "lon": 27.1489124},
                    "tags": {
                        "name": "Alsancak Textile Mill",
                        "abandoned:building": "factory",
                        "start_date": "1915",
                        "end_date": "1992",
                        "addr:city": "Izmir",
                        "addr:district": "Konak",
                    },
                },
                {
                    "type": "node",
                    "id": 1002,
                    "lat": 41.02,
                    "lon": 28.98,
                    "tags": {
                        "name": "Inverted Year Ruin",
                        "historic": "ruins",
                        "start_date": "1985",
                        "end_date": "1950",
                    },
                },
            ]
        }
        places = parse_overpass_payload(payload, default_country="Turkey", default_city="Istanbul")
        self.assertEqual(len(places), 2)
        self.assertEqual(places[0].construction_year, 1915)
        self.assertEqual(places[0].abandonment_year, 1992)
        self.assertIn("factory", places[0].tags)
        self.assertIn("industrial_heritage", places[0].tags)
        self.assertIsNone(places[1].abandonment_year)  # C-5 guard

    def test_wikidata_sparql_and_payload_parsing(self) -> None:
        sparql_tr = build_wikidata_sparql(country_code="TR", limit=15)
        self.assertIn("?item wdt:P17 wd:Q43", sparql_tr)
        self.assertIn("wd:Q106765618", sparql_tr)

        sparql_is = build_wikidata_sparql(country_code="IS", limit=15)
        self.assertIn('?country wdt:P297 "IS"', sparql_is)

        payload = {
            "results": {
                "bindings": [
                    {
                        "item": {"value": "http://www.wikidata.org/entity/Q1754822"},
                        "itemLabel": {"value": "Kayaköy"},
                        "itemDescription": {"value": "abandoned ghost town in southwestern Turkey"},
                        "coord": {"value": "Point(29.088611 36.574722)"},
                        "countryLabel": {"value": "Türkiye"},
                        "adminLabel": {"value": "Fethiye"},
                        "inception": {"value": "1800-01-01T00:00:00Z"},
                        "dissolved": {"value": "1923-01-01T00:00:00Z"},
                        "image": {"value": "http://commons.wikimedia.org/wiki/Special:FilePath/Kayakoy.jpg"},
                        "article": {"value": "https://en.wikipedia.org/wiki/Kayak%C3%B6y"},
                        "typeLabel": {"value": "ghost town"},
                    },
                    {
                        "item": {"value": "http://www.wikidata.org/entity/Q1754822"},
                        "itemLabel": {"value": "Kayaköy"},
                        "coord": {"value": "Point(29.088611 36.574722)"},
                    },
                    {
                        "item": {"value": "http://www.wikidata.org/entity/Q999999"},
                        "itemLabel": {"value": "Q999999"},
                        "coord": {"value": "Point(29.0 36.0)"},
                    },
                ]
            }
        }
        places = parse_wikidata_payload(payload, default_country="Turkey", limit=10)
        self.assertEqual(len(places), 1)
        p = places[0]
        self.assertEqual(p.country, "Turkey")
        self.assertAlmostEqual(p.latitude, 36.574722)
        self.assertAlmostEqual(p.longitude, 29.088611)
        self.assertEqual(p.historical_event_date, date(1800, 1, 1))
        self.assertEqual(p.image_url, "https://commons.wikimedia.org/wiki/Special:FilePath/Kayakoy.jpg")
        self.assertIn("ghost_town", p.tags)

    def test_jsonld_html_parser_extracts_place_schema(self) -> None:
        html = """
        <html><head>
          <script type="application/ld+json">
          {
            "@context": "https://schema.org",
            "@type": "Place",
            "name": "Old Iron Foundry",
            "description": "Derelict 1930s foundry.",
            "geo": {"@type": "GeoCoordinates", "latitude": "38.4512", "longitude": "27.1823"},
            "address": {"@type": "PostalAddress", "addressCountry": "Turkey", "addressLocality": "Izmir"},
            "keywords": "factory, industrial"
          }
          </script>
        </head><body></body></html>
        """
        places = parse_html_for_places(html, page_url="https://example.org/places/foundry")
        self.assertEqual(len(places), 1)
        self.assertEqual(places[0].name, "Old Iron Foundry")
        self.assertEqual(places[0].city, "Izmir")
        self.assertIn("factory", places[0].tags)

    def test_polite_scraper_respects_robots_txt_disallow(self) -> None:
        scraper = PoliteJsonLdScraper(delay_seconds=0.5)
        robots_resp = MagicMock(status_code=200, text="User-agent: *\nDisallow: /private/\n")
        with patch.object(scraper._session, "get", return_value=robots_resp) as mock_get:
            places, skipped = scraper.scrape_urls(["https://example.org/private/spot1"])
            self.assertEqual(places, [])
            self.assertEqual(len(skipped), 1)
            self.assertIn("robots.txt disallows", skipped[0])
            # Only robots.txt was requested, never the disallowed page
            self.assertEqual(mock_get.call_count, 1)

    def test_sql_exporter_escapes_quotes_and_deduplicates(self) -> None:
        c1 = PlaceCandidate(
            external_id="osm:way/1",
            name="O'Connor's Old Mill",
            country="Turkey",
            city="Izmir",
            district="Konak",
            latitude=38.4382,
            longitude=27.1489,
            description="Brick mill's ruin",
            construction_year=1910,
            abandonment_year=1985,
            tags=["factory", "abandoned"],
            source_title="OSM: O'Connor's Old Mill",
            source_publisher="OpenStreetMap Contributors",
            source_url="https://www.openstreetmap.org/way/1",
            historical_event_title="Cataloged from OSM",
        )
        c2 = PlaceCandidate(
            external_id="wikidata:Q1",
            name="o'connor's old mill",
            country="Turkey",
            city="Izmir",
            district="Konak",
            latitude=38.4385,
            longitude=27.1490,
        )
        deduped = deduplicate_candidates([c1, c2])
        self.assertEqual(len(deduped), 1)

        sql = generate_seed_sql(deduped)
        self.assertIn("O''Connor''s Old Mill", sql)
        self.assertIn("ON CONFLICT (country, city, district) DO NOTHING;", sql)
        self.assertIn("ON CONFLICT (tag_name) DO NOTHING;", sql)
        self.assertIn("CREATE TEMP TABLE _stg_import_place", sql)
        self.assertIn("INSERT INTO place", sql)
        self.assertIn("INSERT INTO historical_record", sql)
        self.assertIn("INSERT INTO legal_status", sql)
        self.assertIn("INSERT INTO condition_assessment", sql)

        self.assertEqual(
            extract_wiki_lang_title("https://en.wikipedia.org/wiki/Kayak%C3%B6y"),
            ("en", "Kayaköy"),
        )

    def test_wikipedia_summary_and_modern_urbex_modes(self) -> None:
        modern_q = build_overpass_query(country_code="TR", mode="modern", limit=15)
        self.assertIn('nwr["abandoned:tourism"]["name"]', modern_q)
        self.assertNotIn('historic"="ruins', modern_q)

        ghost_q = build_wikidata_sparql(country_codes=["TR", "IT"], category="ghost_towns", limit=20)
        self.assertIn("VALUES ?type { wd:Q74047 }", ghost_q)
        self.assertIn("VALUES ?country { wd:Q43 wd:Q38 }", ghost_q)

        spec = WikipediaPlaceSpec(
            "tr", "Lübbey,_Ödemiş", "Turkey", "İzmir", "Ödemiş",
            ("ghost_town", "folklore"), 1850, 1985,
            extra_note="Cinli köy / hayalet köy efsaneleriyle bilinen dağ köyü.",
        )
        payload = {
            "title": "Lübbey, Ödemiş",
            "extract": "İzmir ilinin Ödemiş ilçesine bağlı bir mahalledir.",
            "coordinates": {"lat": 38.3036, "lon": 27.9722},
            "originalimage": {"source": "https://upload.wikimedia.org/wikipedia/commons/lubbey.jpg"},
            "content_urls": {"desktop": {"page": "https://tr.wikipedia.org/wiki/L%C3%BCbbey,_%C3%96demi%C5%9F"}},
        }
        place = parse_wikipedia_summary(payload, spec)
        self.assertIsNotNone(place)
        assert place is not None
        self.assertEqual(place.city, "Izmir")
        self.assertEqual(place.district, "Odemis")
        self.assertIn("folklore", place.tags)
        self.assertIn("Cinli köy", place.description or "")
        self.assertEqual(place.image_url, "https://upload.wikimedia.org/wikipedia/commons/lubbey.jpg")


if __name__ == "__main__":
    unittest.main()
