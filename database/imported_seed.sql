-- =====================================================================
--  Urban Exploration & Abandoned Places Archive
--  Auto-Generated PostgreSQL Seed Data (Idempotent / Schema-Verified)
--  Generated at : 2026-12-21 11:00:35 UTC
--  Total places : 111
--  Usage        : psql -U postgres -d urbex_archive -f database/imported_seed.sql
-- =====================================================================

BEGIN;

-- 1. Reference Locations
INSERT INTO location (country, city, district) VALUES
    ('Belgium', 'Namur', 'Celles'),
    ('Cyprus', 'Famagusta', 'Varosha'),
    ('France', 'Duranus', 'Duranus'),
    ('France', 'Haute-Corse', 'Haute-Corse'),
    ('France', 'Nohedes', 'Nohedes'),
    ('France', 'Nouvelle-Aquitaine', 'Oradour-sur-Glane'),
    ('France', 'Unknown', 'Unknown'),
    ('Germany', 'Berlin', 'Grunewald'),
    ('Germany', 'Berlin', 'Planterwald'),
    ('Germany', 'Brandenburg', 'Beelitz'),
    ('Germany', 'Buhla', 'Buhla'),
    ('Germany', 'Kleinmachnow', 'Kleinmachnow'),
    ('Germany', 'Leipzig', 'Leipzig'),
    ('Germany', 'Quedlinburg', 'Quedlinburg'),
    ('Germany', 'Schleiden', 'Schleiden'),
    ('Germany', 'Unknown', 'Unknown'),
    ('Greece', 'Alexandroupolis Municipality', 'Alexandroupolis Municipality'),
    ('Greece', 'Almopia Municipality', 'Almopia Municipality'),
    ('Greece', 'Amyndeo Municipality', 'Amyndeo Municipality'),
    ('Greece', 'Argos Orestiko Municipality', 'Argos Orestiko Municipality'),
    ('Greece', 'Commune of Kontopoulio', 'Commune of Kontopoulio'),
    ('Greece', 'Commune of Paos', 'Commune of Paos'),
    ('Greece', 'Drama Municipality', 'Drama Municipality'),
    ('Greece', 'Erymanthos Municipality', 'Erymanthos Municipality'),
    ('Greece', 'Faistos Municipality', 'Faistos Municipality'),
    ('Greece', 'Florina Municipality', 'Florina Municipality'),
    ('Greece', 'Kato Nevrokopi Municipality', 'Kato Nevrokopi Municipality'),
    ('Greece', 'Livadia Municipality', 'Livadia Municipality'),
    ('Greece', 'Naxos and Lesser Cyclades Municipality', 'Naxos and Lesser Cyclades Municipality'),
    ('Greece', 'Nestorio Municipality', 'Nestorio Municipality'),
    ('Greece', 'Paranesti Municipality', 'Paranesti Municipality'),
    ('Greece', 'Tripoli Municipality', 'Tripoli Municipality'),
    ('Greece', 'Unknown', 'Unknown'),
    ('Italy', 'Ascea', 'Ascea'),
    ('Italy', 'Basilicata', 'Craco'),
    ('Italy', 'Camugnano', 'Camugnano'),
    ('Italy', 'Canale Monterano', 'Canale Monterano'),
    ('Italy', 'Commezzadura', 'Commezzadura'),
    ('Italy', 'Feltre', 'Feltre'),
    ('Italy', 'Gioiosa Marea', 'Gioiosa Marea'),
    ('Italy', 'Lombardy', 'Olginate'),
    ('Italy', 'Pacentro', 'Pacentro'),
    ('Italy', 'Rocca Santa Maria', 'Rocca Santa Maria'),
    ('Italy', 'San Giovanni di Fassa', 'San Giovanni di Fassa'),
    ('Italy', 'San Giuliano Terme', 'San Giuliano Terme'),
    ('Italy', 'San Lorenzo al Mare', 'San Lorenzo al Mare'),
    ('Italy', 'Sankt Pankraz', 'Sankt Pankraz'),
    ('Italy', 'Unknown', 'Unknown'),
    ('Italy', 'Valbrenta', 'Valbrenta'),
    ('Italy', 'Veneto', 'Venice'),
    ('Japan', 'Nagasaki', 'Nagasaki'),
    ('Norway', 'Svalbard', 'Pyramiden'),
    ('Spain', 'Acoran', 'Acoran'),
    ('Spain', 'Aragon', 'Belchite'),
    ('Spain', 'Guadarrama', 'Guadarrama'),
    ('Spain', 'Soria', 'Soria'),
    ('Spain', 'Tortosa', 'Tortosa'),
    ('Turkey', 'Ankara', 'Ankara'),
    ('Turkey', 'Ankara', 'Yenimahalle'),
    ('Turkey', 'Aydin', 'Soke'),
    ('Turkey', 'Bolu', 'Mudurnu'),
    ('Turkey', 'Istanbul', 'Adalar'),
    ('Turkey', 'Istanbul', 'Beyoglu'),
    ('Turkey', 'Istanbul', 'Fatih'),
    ('Turkey', 'Istanbul', 'Kadikoy'),
    ('Turkey', 'Konya', 'Kulu'),
    ('Turkey', 'Mugla', 'Bodrum'),
    ('Turkey', 'Mugla', 'Fethiye'),
    ('Turkey', 'Izmir', 'Karaburun'),
    ('Turkey', 'Izmir', 'Odemis'),
    ('Ukraine', 'Chuhuiv Raion', 'Chuhuiv Raion'),
    ('Ukraine', 'Donetsk', 'Donetsk'),
    ('Ukraine', 'Ivankiv Raion', 'Ivankiv Raion'),
    ('Ukraine', 'Ivano-Frankivsk Oblast', 'Ivano-Frankivsk Oblast'),
    ('Ukraine', 'Kryvyi Rih', 'Kryvyi Rih'),
    ('Ukraine', 'Kyiv Oblast', 'Pripyat'),
    ('Ukraine', 'Pripyat', 'Pripyat'),
    ('Ukraine', 'Shcholkine', 'Shcholkine'),
    ('Ukraine', 'Unknown', 'Unknown'),
    ('Ukraine', 'Voroshylovskyi District (Donetsk)', 'Voroshylovskyi District (Donetsk)'),
    ('Ukraine', 'Vyshhorod Raion', 'Vyshhorod Raion'),
    ('Ukraine', 'Yavoriv Raion', 'Yavoriv Raion'),
    ('Ukraine', 'Zbarazh', 'Zbarazh'),
    ('United Kingdom', 'Unknown', 'Unknown')
ON CONFLICT (country, city, district) DO NOTHING;

-- 2. Reference Tags
INSERT INTO tag (tag_name) VALUES
    ('abandoned'),
    ('abandoned_village'),
    ('castle'),
    ('cinli_koy'),
    ('factory'),
    ('folklore'),
    ('ghost_town'),
    ('historic_building'),
    ('hospital'),
    ('hotel'),
    ('industrial_heritage'),
    ('island'),
    ('mansion'),
    ('military'),
    ('mine'),
    ('nuclear'),
    ('orphanage'),
    ('radar_station'),
    ('railway_station'),
    ('resort'),
    ('ruins'),
    ('sanatorium'),
    ('theme_park'),
    ('wooden_building')
ON CONFLICT (tag_name) DO NOTHING;

-- 3. Places, Tags, Verifiable Sources, Historical Records & Optional Media
-- [1] Kayaköy (wikipedia:en:Kayaköy)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Mugla'
       AND district = 'Fethiye';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Kayaköy')
       AND ABS(latitude - 36.575000) <= 0.01
       AND ABS(longitude - 29.091111) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Kayaköy', 'Mübadele sonrası boşalan Türkiye''nin en ünlü hayalet köyü. Kayaköy is a neighbourhood of the municipality and district of Fethiye, Muğla Province, Turkey. In 2022, its population was 975. Situated 8 kilometres (5.0 mi) south of Fethiye, it is mostly abandoned. It was anciently known in Greek as Karmylessos, shortened to Lebessos and pronounced in Modern Greek as Leivissi. From Ancient Greek the town name shifted to Koine Greek by the Roman period, evolved into Byzantine Greek in the Middle Ages, and finally became the Modern Greek name still used by its townspeople before their final evacuation in 1923.', 1800, 1923, 36.575000, 29.091111)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Kayak%C3%B6y' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Kayaköy') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Kayaköy', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Kayak%C3%B6y')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Kayaköy', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d1/Kayak%C3%B6y_Turkey.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/d/d1/Kayak%C3%B6y_Turkey.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Kayaköy (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [2] Lübbey Köyü (Hayalet / Cinli Köy) (curated:tr:Lübbey,_Ödemiş)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Izmir'
       AND district = 'Odemis';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Lübbey Köyü (Hayalet / Cinli Köy)')
       AND ABS(latitude - 38.303600) <= 0.01
       AND ABS(longitude - 27.972200) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Lübbey Köyü (Hayalet / Cinli Köy)', 'İzmir Ödemiş''te Bozdağlar eteğinde bulunan, 1980''lerden sonra göçle boşalan ve halk arasında ''cinli köy / hayalet köy'' efsaneleriyle anılan tarihi taş-kerpiç dağ köyü.', 1850, 1985, 38.303600, 27.972200)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'folklore', 'cinli_koy', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://tr.wikipedia.org/wiki/%C3%96demi%C5%9F' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Reference Entry: Lübbey Köyü (Hayalet / Cinli Köy)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Reference Entry: Lübbey Köyü (Hayalet / Cinli Köy)', 'OpenStreetMap / Wikipedia Reference', 'https://tr.wikipedia.org/wiki/%C3%96demi%C5%9F')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Archive entry: Lübbey Köyü (Hayalet / Cinli Köy)', NULL, 'İzmir Ödemiş''te Bozdağlar eteğinde bulunan, 1980''lerden sonra göçle boşalan ve halk arasında ''cinli köy / hayalet köy'' efsaneleriyle anılan tarihi taş-kerpiç dağ köyü.');
    END IF;
END $$;

-- [3] Sandıma Köyü (Terk Edilmiş Köy) (curated:tr:Sandıma,_Bodrum)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Mugla'
       AND district = 'Bodrum';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Sandıma Köyü (Terk Edilmiş Köy)')
       AND ABS(latitude - 37.107200) <= 0.01
       AND ABS(longitude - 27.302500) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Sandıma Köyü (Terk Edilmiş Köy)', 'Bodrum Yalıkavak sırtlarında 600 yıllık geçmişe sahip, 1960''larda su ve ulaşım zorlukları nedeniyle terk edilen taş evli hayalet Yörük köyü.', 1450, 1965, 37.107200, 27.302500)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'folklore', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.openstreetmap.org/#map=15/37.1072/27.3025' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Reference Entry: Sandıma Köyü (Terk Edilmiş Köy)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Reference Entry: Sandıma Köyü (Terk Edilmiş Köy)', 'OpenStreetMap / Wikipedia Reference', 'https://www.openstreetmap.org/#map=15/37.1072/27.3025')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Archive entry: Sandıma Köyü (Terk Edilmiş Köy)', NULL, 'Bodrum Yalıkavak sırtlarında 600 yıllık geçmişe sahip, 1960''larda su ve ulaşım zorlukları nedeniyle terk edilen taş evli hayalet Yörük köyü.');
    END IF;
END $$;

-- [4] Doğanbey, Söke (wikipedia:tr:Doğanbey,_Söke)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Aydin'
       AND district = 'Soke';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Doğanbey, Söke')
       AND ABS(latitude - 37.624700) <= 0.01
       AND ABS(longitude - 27.152500) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Doğanbey, Söke', 'Aydın Söke''de Dilek Yarımadası eteklerinde mübadele sonrası boşalan tarihi Rum mimarili köy. Doğanbey, Aydın ilinin Söke ilçesine bağlı bir köy ve mahalledir. Doğanbey ve Eski Doğanbey (Domatia) olarak ayrılır. Söke''ye 30 km mesafede Büyük Menderes deltasının en kuzey-batı ucunda bulunan köy, sırtını antik adıyla Mykale, günümüzdeki adıyla Dilek (Samsun) Dağları’na yaslar.', 1800, 1985, 37.624700, 27.152500)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://tr.wikipedia.org/wiki/Do%C4%9Fanbey%2C_S%C3%B6ke' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Doğanbey, Söke') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Doğanbey, Söke', 'Wikipedia / Wikimedia Foundation', 'https://tr.wikipedia.org/wiki/Do%C4%9Fanbey%2C_S%C3%B6ke')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Doğanbey, Söke', NULL, 'Verified coordinates, summary, and media imported from tr.wikipedia.org.');
    END IF;
END $$;

-- [5] Sazak Köyü (Hayalet Köy) (curated:tr:Sazak,_Karaburun)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Izmir'
       AND district = 'Karaburun';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Sazak Köyü (Hayalet Köy)')
       AND ABS(latitude - 38.587200) <= 0.01
       AND ABS(longitude - 26.382500) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Sazak Köyü (Hayalet Köy)', 'Karaburun Yarımadası''nın batısında Sakız Adası''na bakan yamaçta 1923 mübadelesiyle tamamen terk edilmiş hayalet köy.', 1800, 1923, 38.587200, 26.382500)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'folklore', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://tr.wikipedia.org/wiki/Karaburun' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Reference Entry: Sazak Köyü (Hayalet Köy)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Reference Entry: Sazak Köyü (Hayalet Köy)', 'OpenStreetMap / Wikipedia Reference', 'https://tr.wikipedia.org/wiki/Karaburun')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Archive entry: Sazak Köyü (Hayalet Köy)', NULL, 'Karaburun Yarımadası''nın batısında Sakız Adası''na bakan yamaçta 1923 mübadelesiyle tamamen terk edilmiş hayalet köy.');
    END IF;
END $$;

-- [6] Terk Edilmiş Bozkır Köyü (Karacadağ Yöresi) (curated:tr:Karacadağ_Davutlu)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Konya'
       AND district = 'Kulu';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Terk Edilmiş Bozkır Köyü (Karacadağ Yöresi)')
       AND ABS(latitude - 39.066700) <= 0.01
       AND ABS(longitude - 33.033300) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Terk Edilmiş Bozkır Köyü (Karacadağ Yöresi)', 'İç Anadolu''da kırsal göç sonrası boşalan ve şehir efsaneleriyle (''cinli köy'' söylentileriyle) bilinen terk edilmiş taş/kerpiç yerleşim alanı.', 1900, 1975, 39.066700, 33.033300)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'folklore', 'cinli_koy', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.openstreetmap.org/#map=13/39.0667/33.0333' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Reference Entry: Terk Edilmiş Bozkır Köyü (Karacadağ Yöresi)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Reference Entry: Terk Edilmiş Bozkır Köyü (Karacadağ Yöresi)', 'OpenStreetMap / Wikipedia Reference', 'https://www.openstreetmap.org/#map=13/39.0667/33.0333')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Archive entry: Terk Edilmiş Bozkır Köyü (Karacadağ Yöresi)', NULL, 'İç Anadolu''da kırsal göç sonrası boşalan ve şehir efsaneleriyle (''cinli köy'' söylentileriyle) bilinen terk edilmiş taş/kerpiç yerleşim alanı.');
    END IF;
END $$;

-- [7] Burj Al Babas (wikipedia:en:Burj_Al_Babas)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Bolu'
       AND district = 'Mudurnu';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Burj Al Babas')
       AND ABS(latitude - 40.444510) <= 0.01
       AND ABS(longitude - 31.202150) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Burj Al Babas', 'Yarım kalmış yüzlerce şato villadan oluşan terk edilmiş modern hayalet kasaba. Burj Al Babas is an abandoned residential development located near Mudurnu, Turkey with 732 nearly identical houses, each designed to resemble a miniature château. The site, under development by the Sarot Group, was abandoned in 2019 after the developers filed for bankruptcy with a debt of US$5 million.', 2014, 2019, 40.444510, 31.202150)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'mansion', 'resort', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Burj_Al_Babas' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Burj Al Babas') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Burj Al Babas', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Burj_Al_Babas')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Burj Al Babas', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;
END $$;

-- [8] Prinkipo Greek Orthodox Orphanage (wikipedia:en:Prinkipo_Greek_Orthodox_Orphanage)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Istanbul'
       AND district = 'Adalar';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Prinkipo Greek Orthodox Orphanage')
       AND ABS(latitude - 40.860833) <= 0.01
       AND ABS(longitude - 29.123333) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Prinkipo Greek Orthodox Orphanage', 'Büyükada''da bulunan, Avrupa''nın en büyük terk edilmiş ahşap yapısı. The Prinkipo Greek Orphanage is a historic 20,000-square-meter wooden building on Büyükada, one of the nine Princes'' Islands off the coast of Istanbul, Turkey, in the Sea of Marmara. It is considered the largest wooden building in Europe and second largest in the world. It served as an orphanage from 1903 to 1964.', 1898, 1964, 40.860833, 29.123333)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('orphanage', 'mansion', 'abandoned', 'wooden_building') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Prinkipo_Greek_Orthodox_Orphanage' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Prinkipo Greek Orthodox Orphanage') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Prinkipo Greek Orthodox Orphanage', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Prinkipo_Greek_Orthodox_Orphanage')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Prinkipo Greek Orthodox Orphanage', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Prinkipo_Greek_Orthodox_Orphanage_building_from_under_the_hill%2C_2024.jpg/3840px-Prinkipo_Greek_Orthodox_Orphanage_building_from_under_the_hill%2C_2024.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/ab/Prinkipo_Greek_Orthodox_Orphanage_building_from_under_the_hill%2C_2024.jpg/3840px-Prinkipo_Greek_Orthodox_Orphanage_building_from_under_the_hill%2C_2024.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', NULL, 'Prinkipo Greek Orthodox Orphanage (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [9] Ankapark (wikipedia:en:Wonderland_Eurasia)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Ankara'
       AND district = 'Yenimahalle';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Ankapark')
       AND ABS(latitude - 39.944900) <= 0.01
       AND ABS(longitude - 32.788600) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Ankapark', 'Ankara''da kapatılıp atıl durumda kalan dev tema parkı (Ankapark). Ankapark, officially Wonderland Eurasia, is an abandoned amusement park in Ankara, Turkey. Opened in 2019, the park had 17 roller coasters, the second-most worldwide. It was closed permanently in February 2020, though most of the permanent rides, and structures remain largely intact.', 2013, 2020, 39.944900, 32.788600)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('theme_park', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Ankapark' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Ankapark') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Ankapark', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Ankapark')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Ankapark', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;
END $$;

-- [10] Yedikule Gazhanesi (curated:tr:Yedikule_Gazhanesi)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Istanbul'
       AND district = 'Fatih';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Yedikule Gazhanesi')
       AND ABS(latitude - 40.990600) <= 0.01
       AND ABS(longitude - 28.918900) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Yedikule Gazhanesi', 'İstanbul Rumeli Yakası''na havagazı üretmek için 1887''de kurulan, 1993''te üretimi durdurulan tarihi endüstriyel gazhane kompleksi.', 1887, 1993, 40.990600, 28.918900)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('factory', 'industrial_heritage', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.openstreetmap.org/#map=17/40.9906/28.9189' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Reference Entry: Yedikule Gazhanesi') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Reference Entry: Yedikule Gazhanesi', 'OpenStreetMap / Wikipedia Reference', 'https://www.openstreetmap.org/#map=17/40.9906/28.9189')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Archive entry: Yedikule Gazhanesi', NULL, 'İstanbul Rumeli Yakası''na havagazı üretmek için 1887''de kurulan, 1993''te üretimi durdurulan tarihi endüstriyel gazhane kompleksi.');
    END IF;
END $$;

-- [11] Hasanpaşa Gazhanesi (wikipedia:tr:Hasanpaşa_Gazhanesi)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Istanbul'
       AND district = 'Kadikoy';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Hasanpaşa Gazhanesi')
       AND ABS(latitude - 40.997500) <= 0.01
       AND ABS(longitude - 29.043333) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Hasanpaşa Gazhanesi', 'Hasanpaşa Gazhanesi (Kurbağalıdere Gazhanesi ya da Kadıköy Gazhanesi olarak da bilinir), İstanbul''un Anadolu yakasına gaz tedariki için Kadıköy''de 1892''de inşa edilmiş olan, günümüzde kültür merkezi olarak kullanılan yapıdır.', 1892, 1993, 40.997500, 29.043333)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('factory', 'industrial_heritage') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://tr.wikipedia.org/wiki/Hasanpa%C5%9Fa_Gazhanesi' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Hasanpaşa Gazhanesi') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Hasanpaşa Gazhanesi', 'Wikipedia / Wikimedia Foundation', 'https://tr.wikipedia.org/wiki/Hasanpa%C5%9Fa_Gazhanesi')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Hasanpaşa Gazhanesi', NULL, 'Verified coordinates, summary, and media imported from tr.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e8/M%C3%BCze_Gazhane_%282%29.jpg/3840px-M%C3%BCze_Gazhane_%282%29.jpg?utm_source=tr.wikipedia.org&utm_campaign=api&utm_content=thumbnail'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/e8/M%C3%BCze_Gazhane_%282%29.jpg/3840px-M%C3%BCze_Gazhane_%282%29.jpg?utm_source=tr.wikipedia.org&utm_campaign=api&utm_content=thumbnail', NULL, 'Hasanpaşa Gazhanesi (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [12] Büyük Londra Oteli (wikipedia:tr:Büyük_Londra_Oteli)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Istanbul'
       AND district = 'Beyoglu';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Büyük Londra Oteli')
       AND ABS(latitude - 41.032500) <= 0.01
       AND ABS(longitude - 28.975278) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Büyük Londra Oteli', 'Büyük Londra Oteli veya Grand Hotel de Londres, İstanbul''un Rumeli yakasındaki Tepebaşı semtinde 1891 yılında konut olarak inşa edilmiş binada hizmet veren tarihi otel.', 1892, NULL, 41.032500, 28.975278)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('hotel', 'historic_building') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://tr.wikipedia.org/wiki/B%C3%BCy%C3%BCk_Londra_Oteli' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Büyük Londra Oteli') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Büyük Londra Oteli', 'Wikipedia / Wikimedia Foundation', 'https://tr.wikipedia.org/wiki/B%C3%BCy%C3%BCk_Londra_Oteli')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Büyük Londra Oteli', NULL, 'Verified coordinates, summary, and media imported from tr.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/B%C3%BCy%C3%BCk_Londra_Oteli%2C_Beyo%C4%9Flu.jpg/3840px-B%C3%BCy%C3%BCk_Londra_Oteli%2C_Beyo%C4%9Flu.jpg?utm_source=tr.wikipedia.org&utm_campaign=api&utm_content=thumbnail'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/b/bd/B%C3%BCy%C3%BCk_Londra_Oteli%2C_Beyo%C4%9Flu.jpg/3840px-B%C3%BCy%C3%BCk_Londra_Oteli%2C_Beyo%C4%9Flu.jpg?utm_source=tr.wikipedia.org&utm_campaign=api&utm_content=thumbnail', NULL, 'Büyük Londra Oteli (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [13] Varosha, Famagusta (wikipedia:en:Varosha,_Famagusta)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Cyprus'
       AND city = 'Famagusta'
       AND district = 'Varosha';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Varosha, Famagusta')
       AND ABS(latitude - 35.110833) <= 0.01
       AND ABS(longitude - 33.953611) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Varosha, Famagusta', '1974 sonrası kapatılan ünlü hayalet tatil ve oteller bölgesi (Kapalı Maraş). Varosha is the southern quarter of Famagusta, a de jure territory of Cyprus, currently under the control of Northern Cyprus. Varosha had a population of 226 in the 2011 Northern Cyprus census. The area of Varosha is 6.19 km2 (2.39 sq mi).', 1960, 1974, 35.110833, 33.953611)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'hotel', 'resort', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Varosha%2C_Famagusta' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Varosha, Famagusta') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Varosha, Famagusta', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Varosha%2C_Famagusta')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Varosha, Famagusta', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/8/89/Famagusta-Varosha_2007.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/8/89/Famagusta-Varosha_2007.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Varosha, Famagusta (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [14] Pripyat (wikipedia:en:Pripyat)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Kyiv Oblast'
       AND district = 'Pripyat';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Pripyat')
       AND ABS(latitude - 51.406111) <= 0.01
       AND ABS(longitude - 30.057222) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Pripyat', 'Pripyat, also known as Prypiat, is an abandoned industrial city in Kyiv Oblast, Ukraine, located near the border with Belarus. Named after the nearby river Pripyat, it was founded on 4 February 1970. Residents of Pripyat worked at the nearby Chernobyl Nuclear Power Plant, north of the abandoned city of Chernobyl, after which the power plant was named. Pripyat was officially proclaimed a city in 1979 and had grown to a population of 49,360 before it was evacuated on 27 April 1986, one day after the Chernobyl nuclear disaster. The entire population of Pripyat was moved to the purpose-built city of Slavutych.', 1970, 1986, 51.406111, 30.057222)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned', 'nuclear') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Pripyat' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Pripyat') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Pripyat', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Pripyat')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Pripyat', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/68/Pripyat_montage.jpg/3840px-Pripyat_montage.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/6/68/Pripyat_montage.jpg/3840px-Pripyat_montage.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', NULL, 'Pripyat (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [15] Pripyat amusement park (wikipedia:en:Pripyat_amusement_park)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Kyiv Oblast'
       AND district = 'Pripyat';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Pripyat amusement park')
       AND ABS(latitude - 51.408133) <= 0.01
       AND ABS(longitude - 30.057125) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Pripyat amusement park', 'The Pripyat amusement park is an abandoned amusement park located in Pripyat, Ukraine. It was to have its grand opening on 1 May 1986, in time for the May Day celebrations, but these plans were cancelled on 26 April, when the Chernobyl disaster occurred a few kilometers away. Several sources report that the park was opened for a short time on 27 April before the announcement to evacuate the city was made. These reports claim that the park was hurriedly opened to distract Pripyat residents from the unfolding disaster nearby. However, these claims remain largely unsubstantiated and unsupported. The park—and its Ferris wheel in particular—have become a symbol of the Chernobyl disaster.', 1986, 1986, 51.408133, 30.057125)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('theme_park', 'ghost_town', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Pripyat_amusement_park' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Pripyat amusement park') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Pripyat amusement park', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Pripyat_amusement_park')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Pripyat amusement park', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/f/f4/Pripyat_ferris_wheel_side.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/f/f4/Pripyat_ferris_wheel_side.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Pripyat amusement park (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [16] Beelitz (wikipedia:en:Beelitz-Heilstätten)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Brandenburg'
       AND district = 'Beelitz';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Beelitz')
       AND ABS(latitude - 52.237778) <= 0.01
       AND ABS(longitude - 12.968611) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Beelitz', 'Beelitz is a historic town in Potsdam-Mittelmark district, in Brandenburg, Germany. It is chiefly known for its cultivation of white asparagus.', 1898, 1994, 52.237778, 12.968611)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('hospital', 'sanatorium', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Beelitz' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Beelitz') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Beelitz', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Beelitz')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Beelitz', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/6/65/Beelitz_in_PM.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/6/65/Beelitz_in_PM.png?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Beelitz (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [17] Spreepark (wikipedia:en:Spreepark)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Berlin'
       AND district = 'Planterwald';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Spreepark')
       AND ABS(latitude - 52.485833) <= 0.01
       AND ABS(longitude - 13.487778) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Spreepark', 'Spreepark is a former amusement park in the north of the Plänterwald in the Berlin district Treptow-Köpenick. It was also known by its earlier name Kulturpark Plänterwald Berlin.', 1969, 2001, 52.485833, 13.487778)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('theme_park', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Spreepark' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Spreepark') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Spreepark', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Spreepark')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Spreepark', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/6/62/Bundesarchiv_Bild_183-1985-0404-021%2C_Berlin%2C_Kulturpark_Pl%C3%A4nterwald%2C_Riesenrad.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/6/62/Bundesarchiv_Bild_183-1985-0404-021%2C_Berlin%2C_Kulturpark_Pl%C3%A4nterwald%2C_Riesenrad.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Spreepark (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [18] Teufelsberg (wikipedia:en:Teufelsberg)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Berlin'
       AND district = 'Grunewald';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Teufelsberg')
       AND ABS(latitude - 52.497500) <= 0.01
       AND ABS(longitude - 13.241111) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Teufelsberg', 'Teufelsberg is a non-natural hill in Berlin, Germany, in the Grunewald locality of former West Berlin. It rises about 80 metres (260 ft) above the surrounding Teltow plateau and 120.1 metres (394 ft) above the sea level, in the north of Berlin''s Grunewald Forest. It was named after the Teufelssee in its southerly vicinity. The hill is made of debris and rubble, and covers an unfinished Nazi military-technical college. During the Cold War, there was a U.S. and British listening station on the hill, Field Station Berlin. The site of the former field station is now fenced off and is currently being managed by an organisation which charges 12 euros for public access.', 1963, 1992, 52.497500, 13.241111)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('military', 'radar_station', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Teufelsberg' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Teufelsberg') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Teufelsberg', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Teufelsberg')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Teufelsberg', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/6/60/Funkturm_Berlin_View_13.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/6/60/Funkturm_Berlin_View_13.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Teufelsberg (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [19] Craco (wikipedia:en:Craco)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Basilicata'
       AND district = 'Craco';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Craco')
       AND ABS(latitude - 40.378611) <= 0.01
       AND ABS(longitude - 16.440000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Craco', 'Craco is a ghost town and comune in the southern Italian region of Basilicata, abandoned after the 1980 Irpinia earthquake. It is a tourist attraction and a popular filming location. In 2010, Craco was included in the watch list of the World Monuments Fund.', 1060, 1980, 40.378611, 16.440000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Craco' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Craco') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Craco', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Craco')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Craco', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/Craco_il_paese_fantasma.jpg/3840px-Craco_il_paese_fantasma.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/Craco_il_paese_fantasma.jpg/3840px-Craco_il_paese_fantasma.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', NULL, 'Craco (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [20] Consonno (wikipedia:en:Consonno)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Lombardy'
       AND district = 'Olginate';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Consonno')
       AND ABS(latitude - 45.785278) <= 0.01
       AND ABS(longitude - 9.393333) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Consonno', 'Consonno is a ghost town and former village in the Olginate municipality of the province of Lecco, in Lombardy, northern Italy. The themed Città dei Balocchi resort was constructed at Consonno by entrepreneur and developer Mario Bagno in the 1960s and 1970s following the demolition of the previous village. After 1976 and 1977 landslides, Consonno became deserted.', 1962, 1976, 45.785278, 9.393333)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'resort', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Consonno' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Consonno') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Consonno', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Consonno')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Consonno', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d8/Minareto_Consonno_City_of_Toys_Lombardy_demisted_HDR.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/d/d8/Minareto_Consonno_City_of_Toys_Lombardy_demisted_HDR.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Consonno (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [21] Poveglia (wikipedia:en:Poveglia)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Veneto'
       AND district = 'Venice';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Poveglia')
       AND ABS(latitude - 45.381944) <= 0.01
       AND ABS(longitude - 12.331111) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Poveglia', 'Poveglia is a small island located between Venice and Lido in the Venetian Lagoon of northern Italy. Two small canals divide the island into three separate parts. The island first appears in the historical record in 421 and was populated and farmed until the residents fled warfare in 1379. For more than 100 years, beginning in 1776, the island was used as a quarantine station for incoming ships and their cargo, and later as a psychiatric hospital. The psychiatric hospital closed in 1968. After decades of neglect, the northern part of the island was granted as a concession to Poveglia per tutti in 2025 for development as a public park.', 1793, 1968, 45.381944, 12.331111)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('hospital', 'island', 'folklore', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Poveglia' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Poveglia') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Poveglia', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Poveglia')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Poveglia', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/4/46/Poveglia_Closeup_of_Hospital.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/4/46/Poveglia_Closeup_of_Hospital.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Poveglia (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [22] Belchite (wikipedia:en:Belchite)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Spain'
       AND city = 'Aragon'
       AND district = 'Belchite';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Belchite')
       AND ABS(latitude - 41.306389) <= 0.01
       AND ABS(longitude - -0.754167) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Belchite', 'Belchite is a municipality and town in the province of Zaragoza, Spain, about 40 km southeast of Zaragoza. It is the capital of Campo de Belchite comarca and is located in a plain surrounded by low hills, the highest of which is Lobo.', 1500, 1937, 41.306389, -0.754167)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'ruins') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Belchite' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Belchite') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Belchite', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Belchite')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Belchite', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Carrer_de_sant_Ramon_de_Belchit.JPG/3840px-Carrer_de_sant_Ramon_de_Belchit.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a7/Carrer_de_sant_Ramon_de_Belchit.JPG/3840px-Carrer_de_sant_Ramon_de_Belchit.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', NULL, 'Belchite (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [23] Oradour-sur-Glane (wikipedia:en:Oradour-sur-Glane)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'France'
       AND city = 'Nouvelle-Aquitaine'
       AND district = 'Oradour-sur-Glane';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Oradour-sur-Glane')
       AND ABS(latitude - 45.932800) <= 0.01
       AND ABS(longitude - 1.032500) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Oradour-sur-Glane', 'Oradour-sur-Glane is a commune in the Haute-Vienne department, Nouvelle-Aquitaine, west central France, as well as the name of the main village within the commune. It had a population of 2,477 as of 2019.', 1700, 1944, 45.932800, 1.032500)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'abandoned_village', 'ruins') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Oradour-sur-Glane' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Oradour-sur-Glane') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Oradour-sur-Glane', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Oradour-sur-Glane')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Oradour-sur-Glane', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/France_Occitanie_87_Oradour-sur-Glane_05.jpg/3840px-France_Occitanie_87_Oradour-sur-Glane_05.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/France_Occitanie_87_Oradour-sur-Glane_05.jpg/3840px-France_Occitanie_87_Oradour-sur-Glane_05.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail', NULL, 'Oradour-sur-Glane (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [24] Château Miranda (wikipedia:en:Château_Miranda)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Belgium'
       AND city = 'Namur'
       AND district = 'Celles';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Château Miranda')
       AND ABS(latitude - 50.221000) <= 0.01
       AND ABS(longitude - 4.990000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Château Miranda', 'Château Miranda, also known as Château de Noisy was a 19th-century neo-Gothic castle in Celles, province of Namur, Wallonia, Belgium, in the region of the Ardennes. Demolition of the château began in October 2016 and was completed by October 2017.', 1866, 1991, 50.221000, 4.990000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('mansion', 'castle', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Ch%C3%A2teau_Miranda' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Château Miranda') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Château Miranda', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Ch%C3%A2teau_Miranda')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Château Miranda', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/2/20/Castle_Miranda_front_side.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/2/20/Castle_Miranda_front_side.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Château Miranda (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [25] Hashima Island (wikipedia:en:Hashima_Island)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Japan'
       AND city = 'Nagasaki'
       AND district = 'Nagasaki';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Hashima Island')
       AND ABS(latitude - 32.627778) <= 0.01
       AND ABS(longitude - 129.738333) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Hashima Island', 'Hashima Island , commonly called Gunkanjima , is an abandoned island about 15 kilometres from the centre of Nagasaki, Japan. It is one of 505 uninhabited islands in Nagasaki Prefecture. The island''s most notable features are its abandoned concrete buildings, undisturbed except by nature, and the surrounding seawall. While the island is a symbol of the rapid industrialisation of Japan, it is also a reminder of Japanese war crimes as a site of forced labour prior to and during World War II.', 1887, 1974, 32.627778, 129.738333)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'mine', 'industrial_heritage', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Hashima_Island' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Hashima Island') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Hashima Island', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Hashima_Island')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Hashima Island', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/6/6b/Battle-Ship_Island_Nagasaki_Japan.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/6/6b/Battle-Ship_Island_Nagasaki_Japan.jpg?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Hashima Island (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [26] Pyramiden (wikipedia:en:Pyramiden)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Norway'
       AND city = 'Svalbard'
       AND district = 'Pyramiden';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Pyramiden')
       AND ABS(latitude - 78.656111) <= 0.01
       AND ABS(longitude - 16.325000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Pyramiden', 'Pyramiden is an abandoned Soviet coal mining settlement on the Norwegian archipelago of Svalbard, which has become a tourist destination. Founded by Sweden in 1910 and sold to the Soviet Union in 1927, Pyramiden was closed in 1998 and has since remained largely abandoned with most of its infrastructure and buildings still in place, the cold climate preserving much of the infrastructure left behind.', 1910, 1998, 78.656111, 16.325000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ghost_town', 'mine', 'abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Pyramiden' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Pyramiden') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Pyramiden', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Pyramiden')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Documented archive entry: Pyramiden', NULL, 'Verified coordinates, summary, and media imported from en.wikipedia.org.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://upload.wikimedia.org/wikipedia/commons/4/41/Piramida_Svalbard_IMG_7344.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://upload.wikimedia.org/wikipedia/commons/4/41/Piramida_Svalbard_IMG_7344.JPG?utm_source=en.wikipedia.org&utm_campaign=api&utm_content=thumbnail_unscaled', NULL, 'Pyramiden (Wikipedia / Wikimedia Commons)');
    END IF;
END $$;

-- [27] Agia Triada (wikidata:Q393614)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Faistos Municipality'
       AND district = 'Faistos Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Agia Triada')
       AND ABS(latitude - 35.057861) <= 0.01
       AND ABS(longitude - 24.790000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Agia Triada', 'abandoned settlement in Herakleion, Crete, Greece', NULL, NULL, 35.057861, 24.790000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q393614' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Agia Triada (Q393614)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Agia Triada (Q393614)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q393614')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q393614)', NULL, 'Imported from Wikidata entity Q393614.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Church%20of%20Agia%20Triada-Crete%201.JPG'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Church%20of%20Agia%20Triada-Crete%201.JPG', NULL, 'Agia Triada (Wikimedia Commons)');
    END IF;
END $$;

-- [28] Chiapporato (wikidata:Q2412727)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Camugnano'
       AND district = 'Camugnano';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Chiapporato')
       AND ABS(latitude - 44.094444) <= 0.01
       AND ABS(longitude - 11.067500) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Chiapporato', 'human settlement in Camugnano, Metropolitan City of Bologna, Emilia-Romagna, Italy', NULL, NULL, 44.094444, 11.067500)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q2412727' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Chiapporato (Q2412727)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Chiapporato (Q2412727)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q2412727')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q2412727)', NULL, 'Imported from Wikidata entity Q2412727.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Chiapporato%201.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Chiapporato%201.jpg', NULL, 'Chiapporato (Wikimedia Commons)');
    END IF;
END $$;

-- [29] Dimosia Lemnou (wikidata:Q3566920)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Commune of Kontopoulio'
       AND district = 'Commune of Kontopoulio';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Dimosia Lemnou')
       AND ABS(latitude - 39.966944) <= 0.01
       AND ABS(longitude - 25.378056) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Dimosia Lemnou', 'abandoned village in Greece', NULL, NULL, 39.966944, 25.378056)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q3566920' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Dimosia Lemnou (Q3566920)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Dimosia Lemnou (Q3566920)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q3566920')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q3566920)', NULL, 'Imported from Wikidata entity Q3566920.');
    END IF;
END $$;

-- [30] Castellammare della Bruca (wikidata:Q3662232)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Ascea'
       AND district = 'Ascea';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Castellammare della Bruca')
       AND ABS(latitude - 40.150000) <= 0.01
       AND ABS(longitude - 15.183333) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Castellammare della Bruca', 'medieval fortified village, now deserted town, built on the acropolis of the ancient Greek colony Elea-Velia, South Italy, Campania region', NULL, NULL, 40.150000, 15.183333)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q3662232' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Castellammare della Bruca (Q3662232)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Castellammare della Bruca (Q3662232)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q3662232')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q3662232)', NULL, 'Imported from Wikidata entity Q3662232.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Velia2.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Velia2.jpg', NULL, 'Castellammare della Bruca (Wikimedia Commons)');
    END IF;
END $$;

-- [31] Fiume (wikidata:Q3746228)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Rocca Santa Maria'
       AND district = 'Rocca Santa Maria';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Fiume')
       AND ABS(latitude - 42.664167) <= 0.01
       AND ABS(longitude - 13.511667) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Fiume', 'human settlement in Rocca Santa Maria, Province of Teramo, Abruzzo, Italy', NULL, NULL, 42.664167, 13.511667)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q3746228' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Fiume (Q3746228)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Fiume (Q3746228)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q3746228')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q3746228)', NULL, 'Imported from Wikidata entity Q3746228.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Fiumersmpanorama.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Fiumersmpanorama.jpg', NULL, 'Fiume (Wikimedia Commons)');
    END IF;
END $$;

-- [32] Gioiosa Guardia (wikidata:Q3765095)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Gioiosa Marea'
       AND district = 'Gioiosa Marea';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Gioiosa Guardia')
       AND ABS(latitude - 38.150735) <= 0.01
       AND ABS(longitude - 14.930507) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Gioiosa Guardia', 'Abandoned or ruined site cataloged via Wikidata (Q3765095).', NULL, NULL, 38.150735, 14.930507)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q3765095' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Gioiosa Guardia (Q3765095)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Gioiosa Guardia (Q3765095)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q3765095')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q3765095)', NULL, 'Imported from Wikidata entity Q3765095.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Gioiosa%20Guardia%2003.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Gioiosa%20Guardia%2003.jpg', NULL, 'Gioiosa Guardia (Wikimedia Commons)');
    END IF;
END $$;

-- [33] Monterano (wikidata:Q3862318)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Canale Monterano'
       AND district = 'Canale Monterano';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Monterano')
       AND ABS(latitude - 42.133534) <= 0.01
       AND ABS(longitude - 12.077963) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Monterano', 'Abandoned or ruined site cataloged via Wikidata (Q3862318).', NULL, NULL, 42.133534, 12.077963)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q3862318' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Monterano (Q3862318)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Monterano (Q3862318)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q3862318')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q3862318)', NULL, 'Imported from Wikidata entity Q3862318.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/San%20Bonaventura%20Monterano.JPG'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/San%20Bonaventura%20Monterano.JPG', NULL, 'Monterano (Wikimedia Commons)');
    END IF;
END $$;

-- [34] Rocca Falluca (wikidata:Q3939385)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Rocca Falluca')
       AND ABS(latitude - 38.908056) <= 0.01
       AND ABS(longitude - 16.542500) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Rocca Falluca', 'Abandoned or ruined site cataloged via Wikidata (Q3939385).', NULL, NULL, 38.908056, 16.542500)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q3939385' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Rocca Falluca (Q3939385)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Rocca Falluca (Q3939385)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q3939385')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q3939385)', NULL, 'Imported from Wikidata entity Q3939385.');
    END IF;
END $$;

-- [35] Kanakides (wikidata:Q6360434)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Kanakides')
       AND ABS(latitude - 37.702820) <= 0.01
       AND ABS(longitude - 23.518080) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Kanakides', 'Abandoned or ruined site cataloged via Wikidata (Q6360434).', NULL, NULL, 37.702820, 23.518080)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q6360434' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Kanakides (Q6360434)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Kanakides (Q6360434)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q6360434')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q6360434)', NULL, 'Imported from Wikidata entity Q6360434.');
    END IF;
END $$;

-- [36] Paos (wikidata:Q7132300)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Commune of Paos'
       AND district = 'Commune of Paos';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Paos')
       AND ABS(latitude - 37.856389) <= 0.01
       AND ABS(longitude - 21.981389) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Paos', 'abandoned village in Achaea, Greece', NULL, NULL, 37.856389, 21.981389)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q7132300' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Paos (Q7132300)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Paos (Q7132300)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q7132300')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q7132300)', NULL, 'Imported from Wikidata entity Q7132300.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Skoupi%20Achaias.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Skoupi%20Achaias.jpg', NULL, 'Paos (Wikimedia Commons)');
    END IF;
END $$;

-- [37] Potamos (wikidata:Q12272848)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Alexandroupolis Municipality'
       AND district = 'Alexandroupolis Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Potamos')
       AND ABS(latitude - 40.902400) <= 0.01
       AND ABS(longitude - 25.888300) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Potamos', 'abandoned village in Evros, Greece', NULL, NULL, 40.902400, 25.888300)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12272848' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Potamos (Q12272848)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Potamos (Q12272848)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12272848')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12272848)', NULL, 'Imported from Wikidata entity Q12272848.');
    END IF;
END $$;

-- [38] Trigono (wikidata:Q12273010)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Paranesti Municipality'
       AND district = 'Paranesti Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Trigono')
       AND ABS(latitude - 41.411850) <= 0.01
       AND ABS(longitude - 24.484360) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Trigono', 'abandoned village in Drama, Greece', NULL, NULL, 41.411850, 24.484360)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12273010' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Trigono (Q12273010)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Trigono (Q12273010)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12273010')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12273010)', NULL, 'Imported from Wikidata entity Q12273010.');
    END IF;
END $$;

-- [39] Vrachochori (wikidata:Q12273640)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Kato Nevrokopi Municipality'
       AND district = 'Kato Nevrokopi Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Vrachochori')
       AND ABS(latitude - 41.540000) <= 0.01
       AND ABS(longitude - 24.097778) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Vrachochori', 'abandoned settlement in Drama, Greece', NULL, NULL, 41.540000, 24.097778)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12273640' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Vrachochori (Q12273640)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Vrachochori (Q12273640)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12273640')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12273640)', NULL, 'Imported from Wikidata entity Q12273640.');
    END IF;
END $$;

-- [40] Oxya (wikidata:Q12273999)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Paranesti Municipality'
       AND district = 'Paranesti Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Oxya')
       AND ABS(latitude - 41.381494) <= 0.01
       AND ABS(longitude - 24.512000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Oxya', 'abandoned settlement in Drama, Greece', NULL, NULL, 41.381494, 24.512000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12273999' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Oxya (Q12273999)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Oxya (Q12273999)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12273999')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12273999)', NULL, 'Imported from Wikidata entity Q12273999.');
    END IF;
END $$;

-- [41] Cheimadi (wikidata:Q12275648)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Amyndeo Municipality'
       AND district = 'Amyndeo Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Cheimadi')
       AND ABS(latitude - 40.591920) <= 0.01
       AND ABS(longitude - 21.546940) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Cheimadi', 'former settlement in Florina, Greece', NULL, NULL, 40.591920, 21.546940)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12275648' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Cheimadi (Q12275648)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Cheimadi (Q12275648)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12275648')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12275648)', NULL, 'Imported from Wikidata entity Q12275648.');
    END IF;
END $$;

-- [42] Plakostroto (wikidata:Q12277030)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Drama Municipality'
       AND district = 'Drama Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Plakostroto')
       AND ABS(latitude - 41.378419) <= 0.01
       AND ABS(longitude - 24.275794) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Plakostroto', 'abandoned settlement in Drama, Greece', NULL, NULL, 41.378419, 24.275794)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12277030' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Plakostroto (Q12277030)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Plakostroto (Q12277030)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12277030')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12277030)', NULL, 'Imported from Wikidata entity Q12277030.');
    END IF;
END $$;

-- [43] Skiero (wikidata:Q12277124)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Argos Orestiko Municipality'
       AND district = 'Argos Orestiko Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Skiero')
       AND ABS(latitude - 40.366389) <= 0.01
       AND ABS(longitude - 21.139167) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Skiero', 'abandoned settlement of Greece, Western Macedonia', NULL, NULL, 40.366389, 21.139167)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12277124' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Skiero (Q12277124)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Skiero (Q12277124)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12277124')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12277124)', NULL, 'Imported from Wikidata entity Q12277124.');
    END IF;
END $$;

-- [44] Vounoplagia (wikidata:Q12277215)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Paranesti Municipality'
       AND district = 'Paranesti Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Vounoplagia')
       AND ABS(latitude - 41.335460) <= 0.01
       AND ABS(longitude - 24.517380) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Vounoplagia', 'abandoned village in Drama, Greece', NULL, NULL, 41.335460, 24.517380)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12277215' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Vounoplagia (Q12277215)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Vounoplagia (Q12277215)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12277215')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12277215)', NULL, 'Imported from Wikidata entity Q12277215.');
    END IF;
END $$;

-- [45] Magnisio (wikidata:Q12277302)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Drama Municipality'
       AND district = 'Drama Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Magnisio')
       AND ABS(latitude - 41.366670) <= 0.01
       AND ABS(longitude - 24.300000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Magnisio', 'abandoned settlement in Drama, Greece', NULL, NULL, 41.366670, 24.300000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12277302' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Magnisio (Q12277302)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Magnisio (Q12277302)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12277302')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12277302)', NULL, 'Imported from Wikidata entity Q12277302.');
    END IF;
END $$;

-- [46] Potamaki (wikidata:Q12277579)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Paranesti Municipality'
       AND district = 'Paranesti Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Potamaki')
       AND ABS(latitude - 41.333330) <= 0.01
       AND ABS(longitude - 24.600000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Potamaki', 'abandoned settlement in Drama, Greece', NULL, NULL, 41.333330, 24.600000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12277579' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Potamaki (Q12277579)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Potamaki (Q12277579)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12277579')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12277579)', NULL, 'Imported from Wikidata entity Q12277579.');
    END IF;
END $$;

-- [47] Dеrеköy (wikidata:Q12277891)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Drama Municipality'
       AND district = 'Drama Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Dеrеköy')
       AND ABS(latitude - 41.483333) <= 0.01
       AND ABS(longitude - 24.250000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Dеrеköy', 'human settlement in Greece', NULL, NULL, 41.483333, 24.250000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12277891' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Dеrеköy (Q12277891)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Dеrеköy (Q12277891)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12277891')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12277891)', NULL, 'Imported from Wikidata entity Q12277891.');
    END IF;
END $$;

-- [48] Lakkouda (wikidata:Q12278945)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Kato Nevrokopi Municipality'
       AND district = 'Kato Nevrokopi Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Lakkouda')
       AND ABS(latitude - 41.402750) <= 0.01
       AND ABS(longitude - 24.183440) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Lakkouda', 'abandoned settlement in Drama, Greece', NULL, NULL, 41.402750, 24.183440)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12278945' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Lakkouda (Q12278945)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Lakkouda (Q12278945)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12278945')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12278945)', NULL, 'Imported from Wikidata entity Q12278945.');
    END IF;
END $$;

-- [49] Diplochori, Drama (wikidata:Q12279260)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Kato Nevrokopi Municipality'
       AND district = 'Kato Nevrokopi Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Diplochori, Drama')
       AND ABS(latitude - 41.413250) <= 0.01
       AND ABS(longitude - 24.131640) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Diplochori, Drama', 'human settlement in Greece', NULL, NULL, 41.413250, 24.131640)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12279260' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Diplochori, Drama (Q12279260)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Diplochori, Drama (Q12279260)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12279260')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12279260)', NULL, 'Imported from Wikidata entity Q12279260.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Doblen.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Doblen.jpg', NULL, 'Diplochori, Drama (Wikimedia Commons)');
    END IF;
END $$;

-- [50] Konyari (wikidata:Q12283693)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Florina Municipality'
       AND district = 'Florina Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Konyari')
       AND ABS(latitude - 40.900000) <= 0.01
       AND ABS(longitude - 21.500000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Konyari', 'abandoned settlement in Florina, Greece', NULL, NULL, 40.900000, 21.500000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12283693' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Konyari (Q12283693)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Konyari (Q12283693)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12283693')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12283693)', NULL, 'Imported from Wikidata entity Q12283693.');
    END IF;
END $$;

-- [51] Eklisaki (wikidata:Q12285792)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Kato Nevrokopi Municipality'
       AND district = 'Kato Nevrokopi Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Eklisaki')
       AND ABS(latitude - 41.517125) <= 0.01
       AND ABS(longitude - 24.078512) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Eklisaki', 'human settlement in Greece', NULL, NULL, 41.517125, 24.078512)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12285792' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Eklisaki (Q12285792)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Eklisaki (Q12285792)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12285792')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12285792)', NULL, 'Imported from Wikidata entity Q12285792.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Manastirdzhik%2C%20Drama.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Manastirdzhik%2C%20Drama.jpg', NULL, 'Eklisaki (Wikimedia Commons)');
    END IF;
END $$;

-- [52] Korfoula (wikidata:Q12288912)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Nestorio Municipality'
       AND district = 'Nestorio Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Korfoula')
       AND ABS(latitude - 40.529167) <= 0.01
       AND ABS(longitude - 21.010833) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Korfoula', 'human settlement in Greece', NULL, NULL, 40.529167, 21.010833)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12288912' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Korfoula (Q12288912)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Korfoula (Q12288912)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12288912')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12288912)', NULL, 'Imported from Wikidata entity Q12288912.');
    END IF;
END $$;

-- [53] Nea Komi (wikidata:Q12288913)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Amyndeo Municipality'
       AND district = 'Amyndeo Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Nea Komi')
       AND ABS(latitude - 40.645317) <= 0.01
       AND ABS(longitude - 21.642723) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Nea Komi', 'abandoned village in Florina regional unit, Greece', NULL, NULL, 40.645317, 21.642723)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12288913' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Nea Komi (Q12288913)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Nea Komi (Q12288913)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12288913')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12288913)', NULL, 'Imported from Wikidata entity Q12288913.');
    END IF;
END $$;

-- [54] Myrsinero (wikidata:Q12290161)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Drama Municipality'
       AND district = 'Drama Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Myrsinero')
       AND ABS(latitude - 41.335479) <= 0.01
       AND ABS(longitude - 24.136748) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Myrsinero', 'abandoned settlement in Drama, Greece', NULL, NULL, 41.335479, 24.136748)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12290161' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Myrsinero (Q12290161)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Myrsinero (Q12290161)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12290161')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12290161)', NULL, 'Imported from Wikidata entity Q12290161.');
    END IF;
END $$;

-- [55] Papadia (wikidata:Q12291065)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Florina Municipality'
       AND district = 'Florina Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Papadia')
       AND ABS(latitude - 40.883300) <= 0.01
       AND ABS(longitude - 21.683300) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Papadia', 'abandoned settlement in Florina, Greece', NULL, NULL, 40.883300, 21.683300)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12291065' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Papadia (Q12291065)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Papadia (Q12291065)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12291065')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12291065)', NULL, 'Imported from Wikidata entity Q12291065.');
    END IF;
END $$;

-- [56] Pochen (wikidata:Q12291151)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Kato Nevrokopi Municipality'
       AND district = 'Kato Nevrokopi Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Pochen')
       AND ABS(latitude - 41.517142) <= 0.01
       AND ABS(longitude - 24.119126) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Pochen', 'human settlement in Greece', NULL, NULL, 41.517142, 24.119126)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12291151' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Pochen (Q12291151)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Pochen (Q12291151)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12291151')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12291151)', NULL, 'Imported from Wikidata entity Q12291151.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Pochen%20Stones.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Pochen%20Stones.jpg', NULL, 'Pochen (Wikimedia Commons)');
    END IF;
END $$;

-- [57] Sourdilovo (wikidata:Q12299424)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Kato Nevrokopi Municipality'
       AND district = 'Kato Nevrokopi Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Sourdilovo')
       AND ABS(latitude - 41.487267) <= 0.01
       AND ABS(longitude - 24.101644) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Sourdilovo', 'human settlement in Greece', NULL, NULL, 41.487267, 24.101644)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12299424' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Sourdilovo (Q12299424)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Sourdilovo (Q12299424)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12299424')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12299424)', NULL, 'Imported from Wikidata entity Q12299424.');
    END IF;
END $$;

-- [58] Agioi Apostoloi (Boeotia) (wikidata:Q12872087)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Agioi Apostoloi (Boeotia)')
       AND ABS(latitude - 38.535278) <= 0.01
       AND ABS(longitude - 22.851389) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Agioi Apostoloi (Boeotia)', 'village in Greece', NULL, NULL, 38.535278, 22.851389)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12872087' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Agioi Apostoloi (Boeotia) (Q12872087)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Agioi Apostoloi (Boeotia) (Q12872087)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12872087')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12872087)', NULL, 'Imported from Wikidata entity Q12872087.');
    END IF;
END $$;

-- [59] Anavra (wikidata:Q12873502)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Almopia Municipality'
       AND district = 'Almopia Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Anavra')
       AND ABS(latitude - 41.050000) <= 0.01
       AND ABS(longitude - 22.121194) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Anavra', 'former village in Pella, Greece', NULL, NULL, 41.050000, 22.121194)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12873502' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Anavra (Q12873502)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Anavra (Q12873502)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12873502')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12873502)', NULL, 'Imported from Wikidata entity Q12873502.');
    END IF;
END $$;

-- [60] Arkoudorema (wikidata:Q12874010)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Tripoli Municipality'
       AND district = 'Tripoli Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Arkoudorema')
       AND ABS(latitude - 37.570833) <= 0.01
       AND ABS(longitude - 22.190278) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Arkoudorema', 'abandoned settlement in Arcadia, Greece', NULL, NULL, 37.570833, 22.190278)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12874010' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Arkoudorema (Q12874010)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Arkoudorema (Q12874010)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12874010')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12874010)', NULL, 'Imported from Wikidata entity Q12874010.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/IMG%20Panagia%20in%20Arkoudorema.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/IMG%20Panagia%20in%20Arkoudorema.jpg', NULL, 'Arkoudorema (Wikimedia Commons)');
    END IF;
END $$;

-- [61] Kiveri (wikidata:Q12879080)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Livadia Municipality'
       AND district = 'Livadia Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Kiveri')
       AND ABS(latitude - 38.357222) <= 0.01
       AND ABS(longitude - 22.935000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Kiveri', 'abandoned village in Boeotia, Greece', NULL, NULL, 38.357222, 22.935000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12879080' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Kiveri (Q12879080)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Kiveri (Q12879080)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12879080')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12879080)', NULL, 'Imported from Wikidata entity Q12879080.');
    END IF;
END $$;

-- [62] Kourouni Lemnou (wikidata:Q12879308)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Kourouni Lemnou')
       AND ABS(latitude - 39.928611) <= 0.01
       AND ABS(longitude - 25.169444) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Kourouni Lemnou', 'abandoned village in Greece', NULL, NULL, 39.928611, 25.169444)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12879308' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Kourouni Lemnou (Q12879308)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Kourouni Lemnou (Q12879308)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12879308')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12879308)', NULL, 'Imported from Wikidata entity Q12879308.');
    END IF;
END $$;

-- [63] Sapia Vrysi (wikidata:Q12884262)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Sapia Vrysi')
       AND ABS(latitude - 38.121977) <= 0.01
       AND ABS(longitude - 21.862404) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Sapia Vrysi', 'abandoned village in Achaea, Greece', NULL, NULL, 38.121977, 21.862404)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12884262' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Sapia Vrysi (Q12884262)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Sapia Vrysi (Q12884262)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12884262')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12884262)', NULL, 'Imported from Wikidata entity Q12884262.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Sapia%20Vrysi%20Achaias%2007-02-2011.JPG'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Sapia%20Vrysi%20Achaias%2007-02-2011.JPG', NULL, 'Sapia Vrysi (Wikimedia Commons)');
    END IF;
END $$;

-- [64] Skeponi Naxou (wikidata:Q12884512)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Naxos and Lesser Cyclades Municipality'
       AND district = 'Naxos and Lesser Cyclades Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Skeponi Naxou')
       AND ABS(latitude - 37.153889) <= 0.01
       AND ABS(longitude - 25.500000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Skeponi Naxou', 'abandoned hamlet in Greece', NULL, NULL, 37.153889, 25.500000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12884512' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Skeponi Naxou (Q12884512)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Skeponi Naxou (Q12884512)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12884512')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12884512)', NULL, 'Imported from Wikidata entity Q12884512.');
    END IF;
END $$;

-- [65] Toskes (wikidata:Q12885563)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Erymanthos Municipality'
       AND district = 'Erymanthos Municipality';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Toskes')
       AND ABS(latitude - 38.040833) <= 0.01
       AND ABS(longitude - 21.716667) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Toskes', 'abandoned village in Achaea, Greece', NULL, NULL, 38.040833, 21.716667)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12885563' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Toskes (Q12885563)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Toskes (Q12885563)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12885563')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12885563)', NULL, 'Imported from Wikidata entity Q12885563.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Toskes%201.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Toskes%201.jpg', NULL, 'Toskes (Wikimedia Commons)');
    END IF;
END $$;

-- [66] Nea Pikerni (wikidata:Q15732422)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Greece'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Nea Pikerni')
       AND ABS(latitude - 38.009722) <= 0.01
       AND ABS(longitude - 21.372056) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Nea Pikerni', 'human settlement in Greece', NULL, NULL, 38.009722, 21.372056)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q15732422' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Nea Pikerni (Q15732422)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Nea Pikerni (Q15732422)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q15732422')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q15732422)', NULL, 'Imported from Wikidata entity Q15732422.');
    END IF;
END $$;

-- [67] Fuentebella, Spain (wikidata:Q131367281)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Spain'
       AND city = 'Soria'
       AND district = 'Soria';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Fuentebella, Spain')
       AND ABS(latitude - 42.033056) <= 0.01
       AND ABS(longitude - -2.155000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Fuentebella, Spain', 'ghost village in Castile and León, Spain', NULL, NULL, 42.033056, -2.155000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Fuentebella,_Spain' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Fuentebella, Spain (Q131367281)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Fuentebella, Spain (Q131367281)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Fuentebella,_Spain')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q131367281)', NULL, 'Imported from Wikidata entity Q131367281.');
    END IF;
END $$;

-- [68] Nezhdanovka (wikidata:Q4316167)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Chuhuiv Raion'
       AND district = 'Chuhuiv Raion';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Nezhdanovka')
       AND ABS(latitude - 50.298300) <= 0.01
       AND ABS(longitude - 37.231700) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Nezhdanovka', 'abandoned village in Ukraine', NULL, NULL, 50.298300, 37.231700)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q4316167' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Nezhdanovka (Q4316167)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Nezhdanovka (Q4316167)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q4316167')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q4316167)', NULL, 'Imported from Wikidata entity Q4316167.');
    END IF;
END $$;

-- [69] Rudnychne (wikidata:Q4399558)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Kryvyi Rih'
       AND district = 'Kryvyi Rih';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Rudnychne')
       AND ABS(latitude - 47.824492) <= 0.01
       AND ABS(longitude - 33.266409) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Rudnychne', 'Abandoned or ruined site cataloged via Wikidata (Q4399558).', NULL, 1997, 47.824492, 33.266409)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q4399558' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Rudnychne (Q4399558)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Rudnychne (Q4399558)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q4399558')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q4399558)', NULL, 'Imported from Wikidata entity Q4399558.');
    END IF;
END $$;

-- [70] Buriakivka (wikidata:Q12085863)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Ivankiv Raion'
       AND district = 'Ivankiv Raion';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Buriakivka')
       AND ABS(latitude - 51.382712) <= 0.01
       AND ABS(longitude - 29.913878) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Buriakivka', 'former village in Chornobyl Raion, Ukraine', NULL, NULL, 51.382712, 29.913878)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12085863' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Buriakivka (Q12085863)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Buriakivka (Q12085863)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12085863')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12085863)', NULL, 'Imported from Wikidata entity Q12085863.');
    END IF;
END $$;

-- [71] Hlynka (wikidata:Q12096111)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Hlynka')
       AND ABS(latitude - 51.235204) <= 0.01
       AND ABS(longitude - 29.909257) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Hlynka', 'former village in Chornobyl Raion, Ukraine', NULL, NULL, 51.235204, 29.909257)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12096111' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Hlynka (Q12096111)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Hlynka (Q12096111)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12096111')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12096111)', NULL, 'Imported from Wikidata entity Q12096111.');
    END IF;
END $$;

-- [72] Stechanka (wikidata:Q12157896)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Ivankiv Raion'
       AND district = 'Ivankiv Raion';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Stechanka')
       AND ABS(latitude - 51.303263) <= 0.01
       AND ABS(longitude - 29.927374) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Stechanka', 'former village in Chornobyl Raion, Ukraine', NULL, NULL, 51.303263, 29.927374)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q12157896' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Stechanka (Q12157896)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Stechanka (Q12157896)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q12157896')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q12157896)', NULL, 'Imported from Wikidata entity Q12157896.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/%D0%9F%D0%B0%D0%BC%27%D1%8F%D1%82%D0%BD%D0%B8%D0%BA%20%D0%92%D0%B5%D0%BB%D0%B8%D0%BA%D1%96%D0%B9%20%D0%92%D1%96%D1%82%D1%87%D0%B8%D0%B7%D0%BD%D1%8F%D0%BD%D1%96%D0%B9%20%D0%B2%D1%96%D0%B9%D0%BD%D1%96%2C%20%D1%81.%20%D0%A1%D1%82%D0%B5%D1%87%D0%B0%D0%BD%D0%BA%D0%B0.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/%D0%9F%D0%B0%D0%BC%27%D1%8F%D1%82%D0%BD%D0%B8%D0%BA%20%D0%92%D0%B5%D0%BB%D0%B8%D0%BA%D1%96%D0%B9%20%D0%92%D1%96%D1%82%D1%87%D0%B8%D0%B7%D0%BD%D1%8F%D0%BD%D1%96%D0%B9%20%D0%B2%D1%96%D0%B9%D0%BD%D1%96%2C%20%D1%81.%20%D0%A1%D1%82%D0%B5%D1%87%D0%B0%D0%BD%D0%BA%D0%B0.jpg', NULL, 'Stechanka (Wikimedia Commons)');
    END IF;
END $$;

-- [73] Wollseifen (wikidata:Q13105434)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Schleiden'
       AND district = 'Schleiden';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Wollseifen')
       AND ABS(latitude - 50.579500) <= 0.01
       AND ABS(longitude - 6.427000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Wollseifen', 'human settlement in Germany', NULL, NULL, 50.579500, 6.427000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q13105434' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Wollseifen (Q13105434)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Wollseifen (Q13105434)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q13105434')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q13105434)', NULL, 'Imported from Wikidata entity Q13105434.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Wollseifen%20Dreiborn%2005.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Wollseifen%20Dreiborn%2005.jpg', NULL, 'Wollseifen (Wikimedia Commons)');
    END IF;
END $$;

-- [74] Poblat de Fullola (wikidata:Q18005822)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Spain'
       AND city = 'Tortosa'
       AND district = 'Tortosa';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Poblat de Fullola')
       AND ABS(latitude - 40.863800) <= 0.01
       AND ABS(longitude - 0.645826) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Poblat de Fullola', 'human settlement in Tortosa, Baix Ebre, Terres de l''Ebre, Spain', NULL, NULL, 40.863800, 0.645826)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q18005822' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Poblat de Fullola (Q18005822)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Poblat de Fullola (Q18005822)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q18005822')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q18005822)', NULL, 'Imported from Wikidata entity Q18005822.');
    END IF;
END $$;

-- [75] Montellà (wikidata:Q24074717)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'France'
       AND city = 'Nohedes'
       AND district = 'Nohedes';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Montellà')
       AND ABS(latitude - 42.632544) <= 0.01
       AND ABS(longitude - 2.259119) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Montellà', 'human settlement in France', NULL, NULL, 42.632544, 2.259119)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q24074717' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Montellà (Q24074717)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Montellà (Q24074717)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q24074717')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q24074717)', NULL, 'Imported from Wikidata entity Q24074717.');
    END IF;
END $$;

-- [76] Bila Piskоva (wikidata:Q25435562)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Yavoriv Raion'
       AND district = 'Yavoriv Raion';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Bila Piskоva')
       AND ABS(latitude - 50.098889) <= 0.01
       AND ABS(longitude - 23.654722) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Bila Piskоva', 'Abandoned or ruined site cataloged via Wikidata (Q25435562).', NULL, NULL, 50.098889, 23.654722)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q25435562' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Bila Piskоva (Q25435562)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Bila Piskоva (Q25435562)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q25435562')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q25435562)', NULL, 'Imported from Wikidata entity Q25435562.');
    END IF;
END $$;

-- [77] Rocca Sparvièra (wikidata:Q29885666)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'France'
       AND city = 'Duranus'
       AND district = 'Duranus';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Rocca Sparvièra')
       AND ABS(latitude - 43.893000) <= 0.01
       AND ABS(longitude - 7.287000) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Rocca Sparvièra', 'ruined village in Duranus, France', NULL, NULL, 43.893000, 7.287000)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q29885666' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Rocca Sparvièra (Q29885666)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Rocca Sparvièra (Q29885666)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q29885666')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q29885666)', NULL, 'Imported from Wikidata entity Q29885666.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Rocca%20Sparviera%2015-08-2002.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Rocca%20Sparviera%2015-08-2002.jpg', NULL, 'Rocca Sparvièra (Wikimedia Commons)');
    END IF;
END $$;

-- [78] Occi (wikidata:Q109572977)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'France'
       AND city = 'Haute-Corse'
       AND district = 'Haute-Corse';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Occi')
       AND ABS(latitude - 42.584290) <= 0.01
       AND ABS(longitude - 8.838830) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Occi', 'former commune in Haute-Corse, France', NULL, 1852, 42.584290, 8.838830)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q109572977' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Occi (Q109572977)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Occi (Q109572977)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q109572977')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q109572977)', NULL, 'Imported from Wikidata entity Q109572977.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Occi%20ruines.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Occi%20ruines.jpg', NULL, 'Occi (Wikimedia Commons)');
    END IF;
END $$;

-- [79] Bad Finkenmühle (wikidata:Q124287116)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Bad Finkenmühle')
       AND ABS(latitude - 50.617600) <= 0.01
       AND ABS(longitude - 11.076400) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Bad Finkenmühle', 'Abandoned or ruined site cataloged via Wikidata (Q124287116).', NULL, NULL, 50.617600, 11.076400)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q124287116' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Bad Finkenmühle (Q124287116)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Bad Finkenmühle (Q124287116)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q124287116')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q124287116)', NULL, 'Imported from Wikidata entity Q124287116.');
    END IF;
END $$;

-- [80] Biały Słoń Observatory (wikidata:Q177817)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Ivano-Frankivsk Oblast'
       AND district = 'Ivano-Frankivsk Oblast';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Biały Słoń Observatory')
       AND ABS(latitude - 48.041944) <= 0.01
       AND ABS(longitude - 24.625556) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Biały Słoń Observatory', 'former Astronomical Observatory', 1938, NULL, 48.041944, 24.625556)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/White_Elephant_(building)' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Biały Słoń Observatory (Q177817)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Biały Słoń Observatory (Q177817)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/White_Elephant_(building)')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q177817)', DATE '1938-01-01', 'Imported from Wikidata entity Q177817.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/%D0%9F%D0%BE%D0%BA%D0%B8%D0%BD%D1%83%D1%82%D0%B0%20%D0%BE%D0%B1%D1%81%D0%B5%D1%80%D0%B2%D0%B0%D1%82%D0%BE%D1%80%D1%96%D1%8F.JPG'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/%D0%9F%D0%BE%D0%BA%D0%B8%D0%BD%D1%83%D1%82%D0%B0%20%D0%BE%D0%B1%D1%81%D0%B5%D1%80%D0%B2%D0%B0%D1%82%D0%BE%D1%80%D1%96%D1%8F.JPG', NULL, 'Biały Słoń Observatory (Wikimedia Commons)');
    END IF;
END $$;

-- [81] Shakhtar Stadium (wikidata:Q190796)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Voroshylovskyi District (Donetsk)'
       AND district = 'Voroshylovskyi District (Donetsk)';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Shakhtar Stadium')
       AND ABS(latitude - 47.994494) <= 0.01
       AND ABS(longitude - 37.785747) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Shakhtar Stadium', 'football stadium in Donetsk', NULL, NULL, 47.994494, 37.785747)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Shakhtar_Stadium_(Donetsk)' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Shakhtar Stadium (Q190796)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Shakhtar Stadium (Q190796)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Shakhtar_Stadium_(Donetsk)')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q190796)', NULL, 'Imported from Wikidata entity Q190796.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Shakhtar%20Stadium%20in%20Donetsk.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Shakhtar%20Stadium%20in%20Donetsk.jpg', NULL, 'Shakhtar Stadium (Wikimedia Commons)');
    END IF;
END $$;

-- [82] Duga radar (wikidata:Q902605)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Vyshhorod Raion'
       AND district = 'Vyshhorod Raion';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Duga radar')
       AND ABS(latitude - 51.304444) <= 0.01
       AND ABS(longitude - 30.064722) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Duga radar', 'over the horizon early warning radar', 1976, NULL, 51.304444, 30.064722)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Duga_radar' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Duga radar (Q902605)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Duga radar (Q902605)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Duga_radar')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q902605)', DATE '1976-01-01', 'Imported from Wikidata entity Q902605.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/DUGA%20Radar%20Array%20near%20Chernobyl%2C%20Ukraine%202014.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/DUGA%20Radar%20Array%20near%20Chernobyl%2C%20Ukraine%202014.jpg', NULL, 'Duga radar (Wikimedia Commons)');
    END IF;
END $$;

-- [83] Crimean Atomic Energy Station (wikidata:Q1121496)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Shcholkine'
       AND district = 'Shcholkine';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Crimean Atomic Energy Station')
       AND ABS(latitude - 45.391390) <= 0.01
       AND ABS(longitude - 35.801670) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Crimean Atomic Energy Station', 'unfinished, abandoned nuclear power plant in Crimea', NULL, NULL, 45.391390, 35.801670)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Crimean_Atomic_Energy_Station' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Crimean Atomic Energy Station (Q1121496)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Crimean Atomic Energy Station (Q1121496)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Crimean_Atomic_Energy_Station')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q1121496)', NULL, 'Imported from Wikidata entity Q1121496.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/%D0%9A%D1%80%D1%8B%D0%BC%D1%81%D0%BA%D0%B0%D1%8F%20%D0%90%D0%AD%D0%A1%201.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/%D0%9A%D1%80%D1%8B%D0%BC%D1%81%D0%BA%D0%B0%D1%8F%20%D0%90%D0%AD%D0%A1%201.jpg', NULL, 'Crimean Atomic Energy Station (Wikimedia Commons)');
    END IF;
END $$;

-- [84] Druzhba Arena (wikidata:Q1261394)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Donetsk'
       AND district = 'Donetsk';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Druzhba Arena')
       AND ABS(latitude - 48.001211) <= 0.01
       AND ABS(longitude - 37.844731) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Druzhba Arena', 'architectural structure', 1976, NULL, 48.001211, 37.844731)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Druzhba_Arena' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Druzhba Arena (Q1261394)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Druzhba Arena (Q1261394)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Druzhba_Arena')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q1261394)', DATE '1976-01-01', 'Imported from Wikidata entity Q1261394.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/2014-05-28.%20%D0%94%D0%BE%D0%BD%D0%B5%D1%86%D0%BA.%20%D0%94%D0%B2%D0%BE%D1%80%D0%B5%D1%86%20%D1%81%D0%BF%D0%BE%D1%80%D1%82%D0%B0%20%C2%AB%D0%94%D1%80%D1%83%D0%B6%D0%B1%D0%B0%C2%BB%20%D0%BF%D0%BE%D1%81%D0%BB%D0%B5%20%D0%BF%D0%BE%D0%B6%D0%B0%D1%80%D0%B0%20220.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/2014-05-28.%20%D0%94%D0%BE%D0%BD%D0%B5%D1%86%D0%BA.%20%D0%94%D0%B2%D0%BE%D1%80%D0%B5%D1%86%20%D1%81%D0%BF%D0%BE%D1%80%D1%82%D0%B0%20%C2%AB%D0%94%D1%80%D1%83%D0%B6%D0%B1%D0%B0%C2%BB%20%D0%BF%D0%BE%D1%81%D0%BB%D0%B5%20%D0%BF%D0%BE%D0%B6%D0%B0%D1%80%D0%B0%20220.jpg', NULL, 'Druzhba Arena (Wikimedia Commons)');
    END IF;
END $$;

-- [85] Polissya hotel (wikidata:Q4549571)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Pripyat'
       AND district = 'Pripyat';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Polissya hotel')
       AND ABS(latitude - 51.407150) <= 0.01
       AND ABS(longitude - 30.058230) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Polissya hotel', 'abandoned hotel in the ghost town of Pripyat, in Ukraine', NULL, NULL, 51.407150, 30.058230)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ghost_town') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Polissya_hotel' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Polissya hotel (Q4549571)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Polissya hotel (Q4549571)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Polissya_hotel')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q4549571)', NULL, 'Imported from Wikidata entity Q4549571.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Pripyat%20Hotel%20Polissya%202009.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Pripyat%20Hotel%20Polissya%202009.jpg', NULL, 'Polissya hotel (Wikimedia Commons)');
    END IF;
END $$;

-- [86] Cadishead Viaduct (wikidata:Q5016501)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'United Kingdom'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Cadishead Viaduct')
       AND ABS(latitude - 53.424600) <= 0.01
       AND ABS(longitude - -2.427900) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Cadishead Viaduct', 'bridge in United Kingdom', 1892, NULL, 53.424600, -2.427900)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Cadishead_Viaduct' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Cadishead Viaduct (Q5016501)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Cadishead Viaduct (Q5016501)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Cadishead_Viaduct')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q5016501)', DATE '1892-01-01', 'Imported from Wikidata entity Q5016501.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Cadishead%20Viaduct.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Cadishead%20Viaduct.jpg', NULL, 'Cadishead Viaduct (Wikimedia Commons)');
    END IF;
END $$;

-- [87] Azure Swimming Pool (wikidata:Q19602565)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Pripyat'
       AND district = 'Pripyat';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Azure Swimming Pool')
       AND ABS(latitude - 51.406670) <= 0.01
       AND ABS(longitude - 30.049440) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Azure Swimming Pool', 'Swimming pool in Pripyat, Ukraine', NULL, NULL, 51.406670, 30.049440)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Azure_Swimming_Pool' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Azure Swimming Pool (Q19602565)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Azure Swimming Pool (Q19602565)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Azure_Swimming_Pool')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q19602565)', NULL, 'Imported from Wikidata entity Q19602565.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/October%201996-Swimming%20Pool.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/October%201996-Swimming%20Pool.jpg', NULL, 'Azure Swimming Pool (Wikimedia Commons)');
    END IF;
END $$;

-- [88] Avanhard Stadium (wikidata:Q21994302)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Pripyat'
       AND district = 'Pripyat';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Avanhard Stadium')
       AND ABS(latitude - 51.410583) <= 0.01
       AND ABS(longitude - 30.054389) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Avanhard Stadium', 'abandoned football stadium in Pripyat, Ukraine', NULL, NULL, 51.410583, 30.054389)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Avanhard_Stadium_(Pripyat)' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Avanhard Stadium (Q21994302)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Avanhard Stadium (Q21994302)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Avanhard_Stadium_(Pripyat)')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q21994302)', NULL, 'Imported from Wikidata entity Q21994302.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Football%20Stadium%20Pripyat%20%2816159895485%29.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Football%20Stadium%20Pripyat%20%2816159895485%29.jpg', NULL, 'Avanhard Stadium (Wikimedia Commons)');
    END IF;
END $$;

-- [89] Palace of Culture Energetik (wikidata:Q24886644)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Pripyat'
       AND district = 'Pripyat';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Palace of Culture Energetik')
       AND ABS(latitude - 51.406720) <= 0.01
       AND ABS(longitude - 30.056550) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Palace of Culture Energetik', 'abandoned palace of culture in Pripyat, at the Chernobyl Exclusion Zone in Ukraine', 1972, NULL, 51.406720, 30.056550)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'mansion') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Palace_of_Culture_Energetik' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Palace of Culture Energetik (Q24886644)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Palace of Culture Energetik (Q24886644)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Palace_of_Culture_Energetik')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q24886644)', DATE '1972-01-01', 'Imported from Wikidata entity Q24886644.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/THE%20NOW%20ABANDONED%20TOWN%20OF%20CHERNOBYL%20UKRAINE%20SEP%202013%20%2810005231914%29.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/THE%20NOW%20ABANDONED%20TOWN%20OF%20CHERNOBYL%20UKRAINE%20SEP%202013%20%2810005231914%29.jpg', NULL, 'Palace of Culture Energetik (Wikimedia Commons)');
    END IF;
END $$;

-- [90] Hotel Añaza (wikidata:Q106352869)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Spain'
       AND city = 'Acoran'
       AND district = 'Acoran';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Hotel Añaza')
       AND ABS(latitude - 28.415944) <= 0.01
       AND ABS(longitude - -16.300333) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Hotel Añaza', 'building in Santa Cruz de Tenerife, Spain', 1973, NULL, 28.415944, -16.300333)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://en.wikipedia.org/wiki/Hotel_A%C3%B1aza' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikipedia: Hotel Añaza (Q106352869)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikipedia: Hotel Añaza (Q106352869)', 'Wikipedia / Wikimedia Foundation', 'https://en.wikipedia.org/wiki/Hotel_A%C3%B1aza')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q106352869)', DATE '1973-01-01', 'Imported from Wikidata entity Q106352869.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Acor%C3%A1n%2C%20Tenerife%202021%20008.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Acor%C3%A1n%2C%20Tenerife%202021%20008.jpg', NULL, 'Hotel Añaza (Wikimedia Commons)');
    END IF;
END $$;

-- [91] Untergrundmessehaus (wikidata:Q1483445)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Leipzig'
       AND district = 'Leipzig';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Untergrundmessehaus')
       AND ABS(latitude - 51.340000) <= 0.01
       AND ABS(longitude - 12.374800) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Untergrundmessehaus', 'building in Leipzig, Germany', NULL, NULL, 51.340000, 12.374800)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q1483445' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Untergrundmessehaus (Q1483445)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Untergrundmessehaus (Q1483445)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q1483445')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q1483445)', NULL, 'Imported from Wikidata entity Q1483445.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/J00%20223%20Eingang%20Untergrundmessehaus.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/J00%20223%20Eingang%20Untergrundmessehaus.jpg', NULL, 'Untergrundmessehaus (Wikimedia Commons)');
    END IF;
END $$;

-- [92] San Lorenzo-Cipressa railway station (wikidata:Q3970821)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'San Lorenzo al Mare'
       AND district = 'San Lorenzo al Mare';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('San Lorenzo-Cipressa railway station')
       AND ABS(latitude - 43.854200) <= 0.01
       AND ABS(longitude - 7.965980) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'San Lorenzo-Cipressa railway station', 'former railway station in Italy', NULL, 2001, 43.854200, 7.965980)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'railway_station') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q3970821' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: San Lorenzo-Cipressa railway station (Q3970821)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: San Lorenzo-Cipressa railway station (Q3970821)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q3970821')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q3970821)', NULL, 'Imported from Wikidata entity Q3970821.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/San%20Lorenzo-Cipressa%20staz%20ferr%20E.636.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/San%20Lorenzo-Cipressa%20staz%20ferr%20E.636.jpg', NULL, 'San Lorenzo-Cipressa railway station (Wikimedia Commons)');
    END IF;
END $$;

-- [93] Villa Belvedere (wikidata:Q4011802)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'San Giuliano Terme'
       AND district = 'San Giuliano Terme';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Villa Belvedere')
       AND ABS(latitude - 43.756084) <= 0.01
       AND ABS(longitude - 10.447724) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Villa Belvedere', 'building in San Giuliano Terme, Italy', NULL, NULL, 43.756084, 10.447724)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q4011802' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Villa Belvedere (Q4011802)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Villa Belvedere (Q4011802)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q4011802')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q4011802)', NULL, 'Imported from Wikidata entity Q4011802.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Villa%20Bosniascki.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Villa%20Bosniascki.jpg', NULL, 'Villa Belvedere (Wikimedia Commons)');
    END IF;
END $$;

-- [94] Mitterbad (wikidata:Q17386626)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Sankt Pankraz'
       AND district = 'Sankt Pankraz';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Mitterbad')
       AND ABS(latitude - 46.554400) <= 0.01
       AND ABS(longitude - 11.066500) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Mitterbad', 'Abandoned or ruined site cataloged via Wikidata (Q17386626).', NULL, NULL, 46.554400, 11.066500)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q17386626' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Mitterbad (Q17386626)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Mitterbad (Q17386626)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q17386626')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q17386626)', NULL, 'Imported from Wikidata entity Q17386626.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Mitterbad%201890.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Mitterbad%201890.jpg', NULL, 'Mitterbad (Wikimedia Commons)');
    END IF;
END $$;

-- [95] motorway bridge Dreilinden (wikidata:Q17483325)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Kleinmachnow'
       AND district = 'Kleinmachnow';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('motorway bridge Dreilinden')
       AND ABS(latitude - 52.396540) <= 0.01
       AND ABS(longitude - 13.168340) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'motorway bridge Dreilinden', 'abandoned motorway bridge in Kleinmachnow', 1940, 1971, 52.396540, 13.168340)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q17483325' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: motorway bridge Dreilinden (Q17483325)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: motorway bridge Dreilinden (Q17483325)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q17483325')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q17483325)', DATE '1940-01-01', 'Imported from Wikidata entity Q17483325.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Teltowkanal%2004%20Stillgelegte%20Bruecke.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Teltowkanal%2004%20Stillgelegte%20Bruecke.jpg', NULL, 'motorway bridge Dreilinden (Wikimedia Commons)');
    END IF;
END $$;

-- [96] Casilla de la Muerte (wikidata:Q30899521)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Spain'
       AND city = 'Guadarrama'
       AND district = 'Guadarrama';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Casilla de la Muerte')
       AND ABS(latitude - 40.709167) <= 0.01
       AND ABS(longitude - -4.128917) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Casilla de la Muerte', 'Abandoned or ruined site cataloged via Wikidata (Q30899521).', 1900, NULL, 40.709167, -4.128917)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'ruins') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q30899521' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Casilla de la Muerte (Q30899521)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Casilla de la Muerte (Q30899521)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q30899521')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q30899521)', DATE '1900-01-01', 'Imported from Wikidata entity Q30899521.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Casilla%20de%20la%20Muerte.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Casilla%20de%20la%20Muerte.jpg', NULL, 'Casilla de la Muerte (Wikimedia Commons)');
    END IF;
END $$;

-- [97] Pripyat City  Hospital (wikidata:Q105359125)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Pripyat'
       AND district = 'Pripyat';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Pripyat City  Hospital')
       AND ABS(latitude - 51.406417) <= 0.01
       AND ABS(longitude - 30.066028) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Pripyat City  Hospital', 'former hospital in Pripyat, Ukraine', 1980, NULL, 51.406417, 30.066028)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'hospital') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q105359125' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Pripyat City  Hospital (Q105359125)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Pripyat City  Hospital (Q105359125)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q105359125')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q105359125)', DATE '1980-01-01', 'Imported from Wikidata entity Q105359125.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Nemocni%C4%8Dn%C3%AD%20chodba%20-%20panoramio.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Nemocni%C4%8Dn%C3%AD%20chodba%20-%20panoramio.jpg', NULL, 'Pripyat City  Hospital (Wikimedia Commons)');
    END IF;
END $$;

-- [98] Tunnel Ferroviaire De Pissotte (wikidata:Q108078325)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'France'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Tunnel Ferroviaire De Pissotte')
       AND ABS(latitude - 46.505689) <= 0.01
       AND ABS(longitude - -0.806613) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Tunnel Ferroviaire De Pissotte', 'protected area in France', 2014, NULL, 46.505689, -0.806613)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q108078325' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Tunnel Ferroviaire De Pissotte (Q108078325)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Tunnel Ferroviaire De Pissotte (Q108078325)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q108078325')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q108078325)', DATE '2014-01-01', 'Imported from Wikidata entity Q108078325.');
    END IF;
END $$;

-- [99] Heidbergwarte (wikidata:Q115490306)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Quedlinburg'
       AND district = 'Quedlinburg';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Heidbergwarte')
       AND ABS(latitude - 51.841198) <= 0.01
       AND ABS(longitude - 11.137165) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Heidbergwarte', 'former observation tower as part of the defense systems of Quedlinburg (Quedlinburger Landgraben)', NULL, NULL, 51.841198, 11.137165)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q115490306' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Heidbergwarte (Q115490306)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Heidbergwarte (Q115490306)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q115490306')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q115490306)', NULL, 'Imported from Wikidata entity Q115490306.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Heidbergwarte%20bei%20Quedlinburg.png'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Heidbergwarte%20bei%20Quedlinburg.png', NULL, 'Heidbergwarte (Wikimedia Commons)');
    END IF;
END $$;

-- [100] Buhla Lower mill (wikidata:Q117377884)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Germany'
       AND city = 'Buhla'
       AND district = 'Buhla';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Buhla Lower mill')
       AND ABS(latitude - 51.447598) <= 0.01
       AND ABS(longitude - 10.507581) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Buhla Lower mill', 'former mill near Buhla, Eichsfeld district, Thuringia, Germany', NULL, NULL, 51.447598, 10.507581)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'factory') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q117377884' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Buhla Lower mill (Q117377884)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Buhla Lower mill (Q117377884)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q117377884')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q117377884)', NULL, 'Imported from Wikidata entity Q117377884.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Buhla%20Unterm%C3%BChle%201993-03-14%2002.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Buhla%20Unterm%C3%BChle%201993-03-14%2002.jpg', NULL, 'Buhla Lower mill (Wikimedia Commons)');
    END IF;
END $$;

-- [101] Guarnieri power plant (wikidata:Q118186149)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Valbrenta'
       AND district = 'Valbrenta';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Guarnieri power plant')
       AND ABS(latitude - 45.857146) <= 0.01
       AND ABS(longitude - 11.660989) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Guarnieri power plant', 'former hydroelectric power plant in Carpanè, Valbrenta', NULL, NULL, 45.857146, 11.660989)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q118186149' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Guarnieri power plant (Q118186149)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Guarnieri power plant (Q118186149)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q118186149')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q118186149)', NULL, 'Imported from Wikidata entity Q118186149.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Carpan%C3%A8%20-%20Ex%20centrale%20idroelettrica%2002.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Carpan%C3%A8%20-%20Ex%20centrale%20idroelettrica%2002.jpg', NULL, 'Guarnieri power plant (Wikimedia Commons)');
    END IF;
END $$;

-- [102] Latchford Viaduct (wikidata:Q123112394)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'United Kingdom'
       AND city = 'Unknown'
       AND district = 'Unknown';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Latchford Viaduct')
       AND ABS(latitude - 53.380140) <= 0.01
       AND ABS(longitude - -2.552110) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Latchford Viaduct', 'abandoned bridge in Latchford, Warrington, Cheshire, England, United Kingdom', 1894, NULL, 53.380140, -2.552110)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q123112394' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Latchford Viaduct (Q123112394)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Latchford Viaduct (Q123112394)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q123112394')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q123112394)', DATE '1894-01-01', 'Imported from Wikidata entity Q123112394.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Manchester%20Ship%20Canal%2C%20Latchford%20Viaduct%20and%20Locks%20-%20geograph.org.uk%20-%203060789.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Manchester%20Ship%20Canal%2C%20Latchford%20Viaduct%20and%20Locks%20-%20geograph.org.uk%20-%203060789.jpg', NULL, 'Latchford Viaduct (Wikimedia Commons)');
    END IF;
END $$;

-- [103] Hotel Celidonio (wikidata:Q128912289)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Pacentro'
       AND district = 'Pacentro';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Hotel Celidonio')
       AND ABS(latitude - 42.072693) <= 0.01
       AND ABS(longitude - 14.029861) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Hotel Celidonio', 'abandoned hotel on San Leonard pass, municipality of Pacentro', NULL, NULL, 42.072693, 14.029861)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q128912289' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Hotel Celidonio (Q128912289)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Hotel Celidonio (Q128912289)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q128912289')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q128912289)', NULL, 'Imported from Wikidata entity Q128912289.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Hotel%20Celidonio%2001.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Hotel%20Celidonio%2001.jpg', NULL, 'Hotel Celidonio (Wikimedia Commons)');
    END IF;
END $$;

-- [104] Kvantor (wikidata:Q131869839)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Zbarazh'
       AND district = 'Zbarazh';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Kvantor')
       AND ABS(latitude - 49.663096) <= 0.01
       AND ABS(longitude - 25.797864) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Kvantor', 'former semiconductor fab in Zbarazh, Ternopil Oblast, Ukraine', NULL, NULL, 49.663096, 25.797864)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q131869839' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Kvantor (Q131869839)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Kvantor (Q131869839)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q131869839')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q131869839)', NULL, 'Imported from Wikidata entity Q131869839.');
    END IF;
END $$;

-- [105] Villa Villabruna Bellati (wikidata:Q136736815)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Feltre'
       AND district = 'Feltre';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Villa Villabruna Bellati')
       AND ABS(latitude - 46.046884) <= 0.01
       AND ABS(longitude - 11.940159) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Villa Villabruna Bellati', 'abandoned villa in Cart, Feltre', NULL, NULL, 46.046884, 11.940159)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q136736815' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Villa Villabruna Bellati (Q136736815)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Villa Villabruna Bellati (Q136736815)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q136736815')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q136736815)', NULL, 'Imported from Wikidata entity Q136736815.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Cart%20-%20Villa%20Villabruna%20Bellati%2001.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Cart%20-%20Villa%20Villabruna%20Bellati%2001.jpg', NULL, 'Villa Villabruna Bellati (Wikimedia Commons)');
    END IF;
END $$;

-- [106] Cafe Pripyat (wikidata:Q138388609)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Ukraine'
       AND city = 'Pripyat'
       AND district = 'Pripyat';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Cafe Pripyat')
       AND ABS(latitude - 51.408030) <= 0.01
       AND ABS(longitude - 30.065054) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Cafe Pripyat', 'abandoned cafe in Pripyat', NULL, NULL, 51.408030, 30.065054)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q138388609' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Cafe Pripyat (Q138388609)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Cafe Pripyat (Q138388609)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q138388609')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q138388609)', NULL, 'Imported from Wikidata entity Q138388609.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Cafe%20Prype%C4%87.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Cafe%20Prype%C4%87.jpg', NULL, 'Cafe Pripyat (Wikimedia Commons)');
    END IF;
END $$;

-- [107] Hotel Costa Rotian (wikidata:Q138753410)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'Commezzadura'
       AND district = 'Commezzadura';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Hotel Costa Rotian')
       AND ABS(latitude - 46.319170) <= 0.01
       AND ABS(longitude - 10.863274) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Hotel Costa Rotian', 'abandoned hotel in Costa Rotian, Commezzadura', NULL, NULL, 46.319170, 10.863274)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q138753410' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Hotel Costa Rotian (Q138753410)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Hotel Costa Rotian (Q138753410)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q138753410')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q138753410)', NULL, 'Imported from Wikidata entity Q138753410.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Hotel%20Costa%20Rotian%2001.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Hotel%20Costa%20Rotian%2001.jpg', NULL, 'Hotel Costa Rotian (Wikimedia Commons)');
    END IF;
END $$;

-- [108] Catinaccio refuge (wikidata:Q140285594)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Italy'
       AND city = 'San Giovanni di Fassa'
       AND district = 'San Giovanni di Fassa';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Catinaccio refuge')
       AND ABS(latitude - 46.445070) <= 0.01
       AND ABS(longitude - 11.640573) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Catinaccio refuge', 'abandoned alpine refuge in San Giovanni di Fassa', NULL, NULL, 46.445070, 11.640573)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.wikidata.org/wiki/Q140285594' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('Wikidata: Catinaccio refuge (Q140285594)') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'Wikidata: Catinaccio refuge (Q140285594)', 'Wikidata / Wikimedia Foundation', 'https://www.wikidata.org/wiki/Q140285594')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from Wikidata (Q140285594)', NULL, 'Imported from Wikidata entity Q140285594.');
    END IF;

    SELECT user_id INTO v_uploader_id FROM users WHERE username = 'admin_demo' LIMIT 1;
    IF v_uploader_id IS NULL THEN
        SELECT user_id INTO v_uploader_id FROM users ORDER BY user_id ASC LIMIT 1;
    END IF;
    IF v_uploader_id IS NOT NULL AND NOT EXISTS (
        SELECT 1 FROM media WHERE place_id = v_place_id AND file_url = 'https://commons.wikimedia.org/wiki/Special:FilePath/Rifugio%20Catinaccio%2002.jpg'
    ) THEN
        INSERT INTO media (place_id, uploaded_by, media_type, file_url, capture_date, caption)
        VALUES (v_place_id, v_uploader_id, 'photo', 'https://commons.wikimedia.org/wiki/Special:FilePath/Rifugio%20Catinaccio%2002.jpg', NULL, 'Catinaccio refuge (Wikimedia Commons)');
    END IF;
END $$;

-- [109] Aziz Klemens Kilisesi (osm:node/12517990337)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Ankara'
       AND district = 'Ankara';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Aziz Klemens Kilisesi')
       AND ABS(latitude - 39.939025) <= 0.01
       AND ABS(longitude - 32.859675) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Aziz Klemens Kilisesi', 'Abandoned/ruined structure cataloged via OpenStreetMap (node/12517990337).', NULL, NULL, 39.939025, 32.859675)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ruins') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.openstreetmap.org/node/12517990337' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('OpenStreetMap Entry: Aziz Klemens Kilisesi') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'OpenStreetMap Entry: Aziz Klemens Kilisesi', 'OpenStreetMap Contributors', 'https://www.openstreetmap.org/node/12517990337')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from OpenStreetMap (node/12517990337)', NULL, 'Imported via Overpass API with tags: ruins.');
    END IF;
END $$;

-- [110] Demirlibahçe Tüneli (osm:way/1202577847)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Ankara'
       AND district = 'Ankara';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Demirlibahçe Tüneli')
       AND ABS(latitude - 39.939875) <= 0.01
       AND ABS(longitude - 32.888009) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Demirlibahçe Tüneli', 'Abandoned/ruined structure cataloged via OpenStreetMap (way/1202577847).', NULL, NULL, 39.939875, 32.888009)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('abandoned', 'military', 'railway_station') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.openstreetmap.org/way/1202577847' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('OpenStreetMap Entry: Demirlibahçe Tüneli') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'OpenStreetMap Entry: Demirlibahçe Tüneli', 'OpenStreetMap Contributors', 'https://www.openstreetmap.org/way/1202577847')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from OpenStreetMap (way/1202577847)', NULL, 'Imported via Overpass API with tags: abandoned, military, railway_station.');
    END IF;
END $$;

-- [111] Eski Salyangoz market inşaatı (osm:way/1377211034)
DO $$
DECLARE
    v_location_id INTEGER;
    v_place_id    INTEGER;
    v_source_id   INTEGER;
    v_tag_id      INTEGER;
    v_uploader_id INTEGER;
BEGIN
    SELECT location_id INTO v_location_id
      FROM location
     WHERE country = 'Turkey'
       AND city = 'Ankara'
       AND district = 'Ankara';

    SELECT place_id INTO v_place_id
      FROM place
     WHERE lower(name) = lower('Eski Salyangoz market inşaatı')
       AND ABS(latitude - 39.848472) <= 0.01
       AND ABS(longitude - 32.824209) <= 0.01
     LIMIT 1;

    IF v_place_id IS NULL THEN
        INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
        VALUES (v_location_id, 'Eski Salyangoz market inşaatı', 'Abandoned/ruined structure cataloged via OpenStreetMap (way/1377211034).', NULL, NULL, 39.848472, 32.824209)
        RETURNING place_id INTO v_place_id;
    END IF;

    FOR v_tag_id IN SELECT tag_id FROM tag WHERE tag_name IN ('ruins') LOOP
        INSERT INTO place_tag (place_id, tag_id) VALUES (v_place_id, v_tag_id)
        ON CONFLICT (place_id, tag_id) DO NOTHING;
    END LOOP;

    v_source_id := NULL;
    SELECT source_id INTO v_source_id FROM source WHERE source_url = 'https://www.openstreetmap.org/way/1377211034' LIMIT 1;
    IF v_source_id IS NULL THEN
        SELECT source_id INTO v_source_id FROM source WHERE lower(title) = lower('OpenStreetMap Entry: Eski Salyangoz market inşaatı') LIMIT 1;
    END IF;
    IF v_source_id IS NULL THEN
        INSERT INTO source (source_type, title, publisher, source_url)
        VALUES ('website', 'OpenStreetMap Entry: Eski Salyangoz market inşaatı', 'OpenStreetMap Contributors', 'https://www.openstreetmap.org/way/1377211034')
        RETURNING source_id INTO v_source_id;
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM historical_record WHERE place_id = v_place_id AND source_id = v_source_id
    ) THEN
        INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
        VALUES (v_place_id, v_source_id, 'Cataloged from OpenStreetMap (way/1377211034)', NULL, 'Imported via Overpass API with tags: ruins.');
    END IF;
END $$;

COMMIT;
