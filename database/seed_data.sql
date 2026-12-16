-- =====================================================================
--  Urban Exploration & Abandoned Places Archive
--  Sample Seed Dataset (Development / Demo Only)
--  Default password for all demo users: UrbexDemo123!
-- =====================================================================

-- Organizations
INSERT INTO organization (organization_name, organization_type, contact_email) VALUES
    ('Izmir Industrial Heritage Foundation', 'foundation', 'info@izmirheritage.org'),
    ('Aegean Preservation Collective',       'ngo',        'contact@aegeanpreserve.org')
ON CONFLICT (organization_name) DO NOTHING;

-- Demo Users (BCrypt hash of 'UrbexDemo123!')
INSERT INTO users (organization_id, username, email, password_hash) VALUES
    (NULL, 'admin_demo',      'admin@urbexarchive.local',      '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK'),
    (NULL, 'moderator_demo',  'moderator@urbexarchive.local',  '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK'),
    (NULL, 'researcher_demo', 'researcher@urbexarchive.local', '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK'),
    (NULL, 'explorer_demo',   'explorer@urbexarchive.local',   '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK'),
    ((SELECT organization_id FROM organization WHERE organization_name = 'Izmir Industrial Heritage Foundation'),
          'orgrep_demo',      'orgrep@urbexarchive.local',     '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK')
ON CONFLICT (username) DO NOTHING;

-- Assign Roles
INSERT INTO user_role (user_id, role_id)
SELECT u.user_id, r.role_id FROM users u, role r
 WHERE (u.username = 'admin_demo'      AND r.role_name IN ('Administrator', 'Explorer'))
    OR (u.username = 'moderator_demo'  AND r.role_name IN ('Moderator', 'Explorer'))
    OR (u.username = 'researcher_demo' AND r.role_name IN ('Researcher', 'Explorer'))
    OR (u.username = 'explorer_demo'   AND r.role_name = 'Explorer')
    OR (u.username = 'orgrep_demo'     AND r.role_name IN ('Organization Representative', 'Explorer'))
ON CONFLICT (user_id, role_id) DO NOTHING;

-- Locations
INSERT INTO location (country, city, district) VALUES
    ('Turkey', 'Izmir',    'Konak'),
    ('Turkey', 'Izmir',    'Bornova'),
    ('Turkey', 'Istanbul', 'Beykoz'),
    ('Turkey', 'Ankara',   'Altindag')
ON CONFLICT (country, city, district) DO NOTHING;

-- Tags
INSERT INTO tag (tag_name) VALUES
    ('factory'),
    ('industrial_heritage'),
    ('hospital'),
    ('railway_station'),
    ('mansion')
ON CONFLICT (tag_name) DO NOTHING;

-- Places
INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
VALUES
    ((SELECT location_id FROM location WHERE country='Turkey' AND city='Izmir' AND district='Konak'),
     'Alsancak Old Flour Mill',
     'Early 20th-century brick flour mill complex near the historic port railway line.',
     1912, 1988, 38.438200, 27.148900),
    ((SELECT location_id FROM location WHERE country='Turkey' AND city='Izmir' AND district='Bornova'),
     'Bornova Sanatorium Pavilion',
     'Former hillside medical pavilion surrounded by pine trees, partially collapsed roof.',
     1936, 1995, 38.469100, 27.221500),
    ((SELECT location_id FROM location WHERE country='Turkey' AND city='Istanbul' AND district='Beykoz'),
     'Beykoz Old Glassworks Annex',
     'Decommissioned industrial glassmaking warehouse along the Bosphorus shore.',
     1934, 2002, 41.132400, 29.095600);

-- Place Tags
INSERT INTO place_tag (place_id, tag_id)
SELECT p.place_id, t.tag_id FROM place p, tag t
 WHERE (p.name = 'Alsancak Old Flour Mill'     AND t.tag_name IN ('factory', 'industrial_heritage'))
    OR (p.name = 'Bornova Sanatorium Pavilion' AND t.tag_name = 'hospital')
    OR (p.name = 'Beykoz Old Glassworks Annex' AND t.tag_name IN ('factory', 'industrial_heritage'))
ON CONFLICT (place_id, tag_id) DO NOTHING;

-- Sources
INSERT INTO source (source_type, title, publisher, source_url) VALUES
    ('archive', 'Izmir Municipal Industrial Inventory 1910-1950', 'Izmir City Archive', 'https://example.org/archive/izmir-industry'),
    ('official_document', 'Cultural Heritage Protection Decree #2021-44', 'Ministry of Culture and Tourism', 'https://example.org/decrees/2021-44');

-- Historical Records
INSERT INTO historical_record (place_id, source_id, event_title, event_date, details)
VALUES (
    (SELECT place_id FROM place WHERE name = 'Alsancak Old Flour Mill' LIMIT 1),
    (SELECT source_id FROM source WHERE title LIKE 'Izmir Municipal%' LIMIT 1),
    'Opening of steam-powered milling wing',
    '1912-06-15',
    'Commissioned to supply grain milling capacity adjacent to the Aydin Railway terminus.'
);

-- Legal Status
INSERT INTO legal_status (place_id, source_id, legal_category, authority, valid_from, valid_until)
VALUES (
    (SELECT place_id FROM place WHERE name = 'Alsancak Old Flour Mill' LIMIT 1),
    (SELECT source_id FROM source WHERE title LIKE 'Cultural Heritage%' LIMIT 1),
    'protected_heritage',
    'Izmir Regional Heritage Conservation Board',
    '2021-05-01',
    NULL
);

-- Explorations (leader automatically added to exploration_participant via trigger!)
INSERT INTO exploration (place_id, leader_id, exploration_date, purpose, notes)
VALUES (
    (SELECT place_id FROM place WHERE name = 'Alsancak Old Flour Mill' LIMIT 1),
    (SELECT user_id FROM users WHERE username = 'explorer_demo'),
    '2025-10-12',
    'documentation',
    'Exterior facade and masonry documentation from public perimeter.'
);

-- Condition Assessment
INSERT INTO condition_assessment (place_id, assessed_by, assessment_date, structural_condition, damage_level, notes)
VALUES (
    (SELECT place_id FROM place WHERE name = 'Bornova Sanatorium Pavilion' LIMIT 1),
    (SELECT user_id FROM users WHERE username = 'researcher_demo'),
    '2025-11-02',
    'poor',
    'high',
    'North wing timber trusses show severe moisture decay.'
);

-- Hazard Report
INSERT INTO hazard_report (place_id, reported_by, reviewed_by, report_date, hazard_type, severity, description, report_status, reviewed_at)
VALUES (
    (SELECT place_id FROM place WHERE name = 'Bornova Sanatorium Pavilion' LIMIT 1),
    (SELECT user_id FROM users WHERE username = 'explorer_demo'),
    (SELECT user_id FROM users WHERE username = 'moderator_demo'),
    '2025-11-03',
    'structural',
    'high',
    'Unstable stairwell and loose roof tiles in the north wing.',
    'confirmed',
    CURRENT_TIMESTAMP
);

-- Restoration Project & Activity
INSERT INTO restoration_project (place_id, organization_id, project_name, start_date, end_date, project_status)
VALUES (
    (SELECT place_id FROM place WHERE name = 'Alsancak Old Flour Mill' LIMIT 1),
    (SELECT organization_id FROM organization WHERE organization_name = 'Izmir Industrial Heritage Foundation'),
    'Alsancak Mill Structural Stabilization Phase 1',
    '2026-03-01',
    NULL,
    'active'
);

INSERT INTO restoration_activity (project_id, activity_date, activity_type, description)
VALUES (
    (SELECT project_id FROM restoration_project WHERE project_name LIKE 'Alsancak Mill%' LIMIT 1),
    '2026-04-10',
    'survey',
    'Laser scanning of load-bearing brick walls and roof trusses.'
);
