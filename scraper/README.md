# Urbex Archive — Python Scraper & PostgreSQL Seed Generator

Modüler Python aracı; **OpenStreetMap Overpass API**, **Wikidata SPARQL + Wikimedia Commons** ve **`robots.txt` uyumlu JSON-LD (`schema.org/Place`)** kaynaklarından terk edilmiş mekan verisi çekip `database/schema.sql` ile birebir uyumlu, idempotent PostgreSQL SQL dosyası (`database/imported_seed.sql`) üretir.

## Kurulum
Standart kütüphane + yalnızca `requests` kullanır:
```powershell
pip install -r scraper/requirements.txt
```

## Kullanım Örnekleri

### 1. Hazır Geniş Paket: Türkiye + Avrupa Modern Urbex & Hayalet/Cinli Köyler (100+ Mekan)
```powershell
python scraper/run_scraper.py --source urbex-tr-eu --json-out scraper/preview.json
```

### 2. OpenStreetMap + Wikidata (Tek Ülke)
```powershell
python scraper/run_scraper.py --source all --country TR --limit 25 --json-out scraper/preview.json
```

### 2. Sadece belirli bir şehir veya harita kutusu (OpenStreetMap Overpass)
```powershell
python scraper/run_scraper.py --source osm --country TR --city Izmir --limit 20
python scraper/run_scraper.py --source osm --bbox 38.30,27.00,38.55,27.30 --limit 20
```

### 3. Verilen URL listesinden `robots.txt` uyumlu JSON-LD (`schema.org/Place`) çekimi
URL'leri `scraper/sample_urls.txt` dosyasına satır satır yazıp çalıştır:
```powershell
python scraper/run_scraper.py --source jsonld --urls-file scraper/sample_urls.txt --delay 2.0
```
> Script her alan adı için önce `/robots.txt` kontrolü yapar, `Crawl-delay` kuralına uyar ve bot/CAPTCHA engeli (`403`/`429`/Turnstile/reCAPTCHA) gördüğünde atlayıp raporlar.

## Üretilen SQL'i PostgreSQL'e Yükleme
```powershell
psql -U postgres -d urbex_archive -f database/imported_seed.sql
```
*(Üretilen SQL idempotenttir; birden fazla kez çalıştırılsa bile aynı mekanı, lokasyonu, etiketi veya kaynağı tekrar eklemez.)*

## Testleri Çalıştırma
```powershell
python -m unittest discover -s scraper/tests -v
```
