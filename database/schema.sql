-- =====================================================================
--  Urban Exploration & Abandoned Places Archive
--  CME3401 Database Management Systems - Term Project (Phase 2)
--  Relational schema for PostgreSQL (tested on PostgreSQL 18)
--
--  Team : Arda Berke Aday (2024510008), Baran Öztürk (2024510100),
--         Kamil Irmak (2023510154)
--  Date : 26.11.2026
--
--  Contents
--    0. Clean-up (drop existing objects)
--    1. Reference / lookup tables : location, role, tag, source, organization
--    2. Core tables               : users, place
--    3. Junction tables (M:N)     : user_role, place_tag
--                                   (exploration_participant is in section 4
--                                    because it references exploration)
--    4. Dependent tables          : exploration, exploration_participant,
--                                   condition_assessment, media,
--                                   historical_record, hazard_report,
--                                   legal_status, restoration_project,
--                                   restoration_activity
--    5. System table              : query_log
--    6. Indexes
--    7. Triggers (business rules that cannot be expressed with CHECK)
--    8. Views
--    9. Reference data (roles)
--
--  Naming conventions
--    * table and column names : lower_snake_case, singular nouns
--    * "users" is used instead of "user" because USER is a reserved word
--    * primary keys           : <table>_id (surrogate, identity)
--    * foreign keys           : fk_<table>_<referenced table / role>
--    * check constraints      : chk_<table>_<rule>
--    * unique constraints     : uq_<table>_<column(s)>
--
--  Constraint references (C-x) point to Section 9.1 of the Phase 1 report.
-- =====================================================================


-- =====================================================================
-- 0. CLEAN-UP
-- =====================================================================
DROP VIEW  IF EXISTS v_place_current_legal_status CASCADE;
DROP VIEW  IF EXISTS v_place_open_hazards         CASCADE;
DROP VIEW  IF EXISTS v_place_summary              CASCADE;

DROP TABLE IF EXISTS query_log               CASCADE;
DROP TABLE IF EXISTS restoration_activity    CASCADE;
DROP TABLE IF EXISTS restoration_project     CASCADE;
DROP TABLE IF EXISTS legal_status            CASCADE;
DROP TABLE IF EXISTS hazard_report           CASCADE;
DROP TABLE IF EXISTS historical_record       CASCADE;
DROP TABLE IF EXISTS media                   CASCADE;
DROP TABLE IF EXISTS condition_assessment    CASCADE;
DROP TABLE IF EXISTS exploration_participant CASCADE;
DROP TABLE IF EXISTS exploration             CASCADE;
DROP TABLE IF EXISTS place_tag               CASCADE;
DROP TABLE IF EXISTS user_role               CASCADE;
DROP TABLE IF EXISTS place                   CASCADE;
DROP TABLE IF EXISTS users                   CASCADE;
DROP TABLE IF EXISTS organization            CASCADE;
DROP TABLE IF EXISTS source                  CASCADE;
DROP TABLE IF EXISTS tag                     CASCADE;
DROP TABLE IF EXISTS role                    CASCADE;
DROP TABLE IF EXISTS location                CASCADE;

DROP FUNCTION IF EXISTS fn_add_leader_as_participant() CASCADE;
DROP FUNCTION IF EXISTS fn_prevent_leader_removal()    CASCADE;


-- =====================================================================
-- 1. REFERENCE / LOOKUP TABLES
-- =====================================================================

-- Administrative location of a place (country / city / district)
CREATE TABLE location (
    location_id   INTEGER      GENERATED ALWAYS AS IDENTITY,
    country       VARCHAR(60)  NOT NULL,
    city          VARCHAR(60)  NOT NULL,
    district      VARCHAR(60)  NOT NULL,

    CONSTRAINT pk_location PRIMARY KEY (location_id),
    CONSTRAINT uq_location_country_city_district UNIQUE (country, city, district)
);

-- User roles (Explorer, Researcher, Moderator, ...)
CREATE TABLE role (
    role_id       INTEGER      GENERATED ALWAYS AS IDENTITY,
    role_name     VARCHAR(40)  NOT NULL,
    description   TEXT,

    CONSTRAINT pk_role PRIMARY KEY (role_id),
    CONSTRAINT uq_role_role_name UNIQUE (role_name)                 -- C-3
);

-- Classification labels for places (factory, hospital, ...)
CREATE TABLE tag (
    tag_id        INTEGER      GENERATED ALWAYS AS IDENTITY,
    tag_name      VARCHAR(50)  NOT NULL,

    CONSTRAINT pk_tag PRIMARY KEY (tag_id),
    CONSTRAINT uq_tag_tag_name UNIQUE (tag_name)                    -- C-3
);

-- Reference that supports historical records and legal status records
CREATE TABLE source (
    source_id     INTEGER      GENERATED ALWAYS AS IDENTITY,
    source_type   VARCHAR(20)  NOT NULL,
    title         VARCHAR(200) NOT NULL,
    publisher     VARCHAR(150),
    source_url    VARCHAR(500),

    CONSTRAINT pk_source PRIMARY KEY (source_id),
    CONSTRAINT chk_source_type CHECK (source_type IN
        ('book', 'article', 'archive', 'website', 'official_document', 'newspaper', 'other'))
);

-- NGOs, municipalities, heritage foundations, ...
CREATE TABLE organization (
    organization_id    INTEGER      GENERATED ALWAYS AS IDENTITY,
    organization_name  VARCHAR(150) NOT NULL,
    organization_type  VARCHAR(30)  NOT NULL,
    contact_email      VARCHAR(254),

    CONSTRAINT pk_organization PRIMARY KEY (organization_id),
    CONSTRAINT uq_organization_name UNIQUE (organization_name),     -- C-3
    CONSTRAINT chk_organization_type CHECK (organization_type IN
        ('ngo', 'municipality', 'foundation', 'government', 'volunteer_group', 'company', 'other')),
    CONSTRAINT chk_organization_email CHECK (contact_email IS NULL
        OR contact_email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);


-- =====================================================================
-- 2. CORE TABLES
-- =====================================================================

-- Registered users. organization_id implements the REPRESENTS (N:1)
-- relationship: it is NULL for ordinary users and filled only for
-- Organization Representatives (used to enforce C-17).
CREATE TABLE users (
    user_id            INTEGER      GENERATED ALWAYS AS IDENTITY,
    organization_id    INTEGER,
    username           VARCHAR(30)  NOT NULL,
    email              VARCHAR(254) NOT NULL,
    password_hash      VARCHAR(255) NOT NULL,                       -- BCrypt hash, never plain text
    registration_date  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_users PRIMARY KEY (user_id),
    CONSTRAINT uq_users_username UNIQUE (username),                 -- C-2
    CONSTRAINT uq_users_email    UNIQUE (email),                    -- C-2
    CONSTRAINT chk_users_email_format CHECK
        (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),  -- C-2
    CONSTRAINT chk_users_username_length CHECK (char_length(username) >= 3),
    CONSTRAINT fk_users_organization FOREIGN KEY (organization_id)
        REFERENCES organization (organization_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

-- The abandoned place itself
CREATE TABLE place (
    place_id           INTEGER       GENERATED ALWAYS AS IDENTITY,
    location_id        INTEGER       NOT NULL,                      -- C-6
    name               VARCHAR(150)  NOT NULL,                      -- C-4
    description        TEXT,
    construction_year  INTEGER,
    abandonment_year   INTEGER,
    latitude           DECIMAL(9,6)  NOT NULL,                      -- C-4
    longitude          DECIMAL(9,6)  NOT NULL,                      -- C-4
    is_active          BOOLEAN       NOT NULL DEFAULT TRUE,         -- C-15 (soft delete)

    CONSTRAINT pk_place PRIMARY KEY (place_id),
    CONSTRAINT fk_place_location FOREIGN KEY (location_id)
        REFERENCES location (location_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_place_latitude  CHECK (latitude  BETWEEN -90  AND 90),   -- C-4
    CONSTRAINT chk_place_longitude CHECK (longitude BETWEEN -180 AND 180),  -- C-4
    CONSTRAINT chk_place_years_order CHECK (                                -- C-5
        construction_year IS NULL OR abandonment_year IS NULL
        OR abandonment_year >= construction_year),
    CONSTRAINT chk_place_construction_not_future CHECK (                    -- C-5
        construction_year IS NULL
        OR construction_year <= EXTRACT(YEAR FROM CURRENT_DATE)),
    CONSTRAINT chk_place_abandonment_not_future CHECK (                     -- C-5
        abandonment_year IS NULL
        OR abandonment_year <= EXTRACT(YEAR FROM CURRENT_DATE))
);


-- =====================================================================
-- 3. JUNCTION TABLES (resolve M:N relationships)
-- =====================================================================

-- USER  M:N  ROLE  (HAS_ROLE)
CREATE TABLE user_role (
    user_id       INTEGER NOT NULL,
    role_id       INTEGER NOT NULL,

    CONSTRAINT pk_user_role PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_user_role_user FOREIGN KEY (user_id)
        REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_user_role_role FOREIGN KEY (role_id)
        REFERENCES role (role_id)  ON UPDATE CASCADE ON DELETE RESTRICT
);

-- PLACE  M:N  TAG  (TAGGED_WITH)
CREATE TABLE place_tag (
    place_id      INTEGER NOT NULL,
    tag_id        INTEGER NOT NULL,

    CONSTRAINT pk_place_tag PRIMARY KEY (place_id, tag_id),
    CONSTRAINT fk_place_tag_place FOREIGN KEY (place_id)
        REFERENCES place (place_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_place_tag_tag FOREIGN KEY (tag_id)
        REFERENCES tag (tag_id)     ON UPDATE CASCADE ON DELETE CASCADE
);


-- =====================================================================
-- 4. DEPENDENT TABLES
-- =====================================================================

-- A visit to a place. leader_id implements the LEADS (1:N) relationship.
CREATE TABLE exploration (
    exploration_id    INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id          INTEGER      NOT NULL,
    leader_id         INTEGER      NOT NULL,
    exploration_date  DATE         NOT NULL,
    purpose           VARCHAR(30)  NOT NULL,
    notes             TEXT,

    CONSTRAINT pk_exploration PRIMARY KEY (exploration_id),
    CONSTRAINT fk_exploration_place FOREIGN KEY (place_id)
        REFERENCES place (place_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_exploration_leader FOREIGN KEY (leader_id)
        REFERENCES users (user_id)  ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_exploration_date_not_future
        CHECK (exploration_date <= CURRENT_DATE),                   -- C-8
    CONSTRAINT chk_exploration_purpose CHECK (purpose IN
        ('photography', 'documentation', 'research', 'recreation', 'survey', 'other'))
);

-- USER  M:N  EXPLORATION  (PARTICIPATES_IN)
CREATE TABLE exploration_participant (
    exploration_id  INTEGER NOT NULL,
    user_id         INTEGER NOT NULL,

    CONSTRAINT pk_exploration_participant PRIMARY KEY (exploration_id, user_id),  -- C-7
    CONSTRAINT fk_exploration_participant_exploration FOREIGN KEY (exploration_id)
        REFERENCES exploration (exploration_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_exploration_participant_user FOREIGN KEY (user_id)
        REFERENCES users (user_id)              ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Physical condition of a place at a point in time (history is kept, C-16)
CREATE TABLE condition_assessment (
    assessment_id         INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id              INTEGER      NOT NULL,
    assessed_by           INTEGER      NOT NULL,
    assessment_date       DATE         NOT NULL DEFAULT CURRENT_DATE,
    structural_condition  VARCHAR(20)  NOT NULL,
    damage_level          VARCHAR(10)  NOT NULL,
    notes                 TEXT,

    CONSTRAINT pk_condition_assessment PRIMARY KEY (assessment_id),
    CONSTRAINT fk_condition_assessment_place FOREIGN KEY (place_id)
        REFERENCES place (place_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_condition_assessment_user FOREIGN KEY (assessed_by)
        REFERENCES users (user_id)  ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_condition_assessment_date_not_future
        CHECK (assessment_date <= CURRENT_DATE),                    -- C-8
    CONSTRAINT chk_condition_assessment_structural CHECK (structural_condition IN
        ('intact', 'good', 'fair', 'poor', 'ruined', 'demolished')),
    CONSTRAINT chk_condition_assessment_damage CHECK (damage_level IN
        ('low', 'medium', 'high', 'critical'))                      -- C-9
);

-- Photos and videos of a place
CREATE TABLE media (
    media_id      INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id      INTEGER      NOT NULL,
    uploaded_by   INTEGER      NOT NULL,
    media_type    VARCHAR(10)  NOT NULL,
    file_url      VARCHAR(500) NOT NULL,
    capture_date  DATE,
    caption       VARCHAR(300),

    CONSTRAINT pk_media PRIMARY KEY (media_id),
    CONSTRAINT fk_media_place FOREIGN KEY (place_id)
        REFERENCES place (place_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_media_user FOREIGN KEY (uploaded_by)
        REFERENCES users (user_id)  ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_media_type CHECK (media_type IN ('photo', 'video')),          -- C-13
    CONSTRAINT chk_media_file_url_not_empty CHECK (btrim(file_url) <> ''),       -- C-13
    CONSTRAINT chk_media_capture_not_future
        CHECK (capture_date IS NULL OR capture_date <= CURRENT_DATE)             -- C-8
);

-- Historical events of a place; every record must cite a source (C-14)
CREATE TABLE historical_record (
    record_id     INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id      INTEGER      NOT NULL,
    source_id     INTEGER      NOT NULL,                            -- C-14
    event_title   VARCHAR(200) NOT NULL,
    event_date    DATE,
    details       TEXT,

    CONSTRAINT pk_historical_record PRIMARY KEY (record_id),
    CONSTRAINT fk_historical_record_place FOREIGN KEY (place_id)
        REFERENCES place (place_id)   ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_historical_record_source FOREIGN KEY (source_id)
        REFERENCES source (source_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Hazards reported for a place.
-- reported_by -> REPORTS (1:N, mandatory)
-- reviewed_by -> REVIEWS (1:N, optional; filled by a moderator)
CREATE TABLE hazard_report (
    hazard_id      INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id       INTEGER      NOT NULL,
    reported_by    INTEGER      NOT NULL,
    reviewed_by    INTEGER,
    report_date    DATE         NOT NULL DEFAULT CURRENT_DATE,
    hazard_type    VARCHAR(30)  NOT NULL,
    severity       VARCHAR(10)  NOT NULL,
    description    TEXT         NOT NULL,
    report_status  VARCHAR(15)  NOT NULL DEFAULT 'open',
    reviewed_at    TIMESTAMP,

    CONSTRAINT pk_hazard_report PRIMARY KEY (hazard_id),
    CONSTRAINT fk_hazard_report_place FOREIGN KEY (place_id)
        REFERENCES place (place_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_hazard_report_reporter FOREIGN KEY (reported_by)
        REFERENCES users (user_id)  ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_hazard_report_reviewer FOREIGN KEY (reviewed_by)
        REFERENCES users (user_id)  ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_hazard_report_date_not_future
        CHECK (report_date <= CURRENT_DATE),                        -- C-8
    CONSTRAINT chk_hazard_report_type CHECK (hazard_type IN
        ('structural', 'asbestos', 'chemical', 'flooding', 'fire', 'electrical',
         'fall', 'security', 'animal', 'other')),
    CONSTRAINT chk_hazard_report_severity CHECK (severity IN
        ('low', 'medium', 'high', 'critical')),                     -- C-9
    CONSTRAINT chk_hazard_report_status CHECK (report_status IN
        ('open', 'under_review', 'confirmed', 'resolved', 'rejected')),  -- C-10
    -- a reviewer and review time exist together, and only after the report left 'open'
    CONSTRAINT chk_hazard_report_review_consistency CHECK (
        (reviewed_by IS NULL AND reviewed_at IS NULL)
        OR (reviewed_by IS NOT NULL AND reviewed_at IS NOT NULL AND report_status <> 'open'))
);

-- Legal situation of a place over time; must cite a source (C-14)
CREATE TABLE legal_status (
    legal_status_id  INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id         INTEGER      NOT NULL,
    source_id        INTEGER      NOT NULL,                         -- C-14
    legal_category   VARCHAR(30)  NOT NULL,
    authority        VARCHAR(150) NOT NULL,
    valid_from       DATE         NOT NULL,
    valid_until      DATE,                                          -- NULL = still valid

    CONSTRAINT pk_legal_status PRIMARY KEY (legal_status_id),
    CONSTRAINT fk_legal_status_place FOREIGN KEY (place_id)
        REFERENCES place (place_id)   ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_legal_status_source FOREIGN KEY (source_id)
        REFERENCES source (source_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_legal_status_category CHECK (legal_category IN
        ('private_property', 'public_property', 'protected_heritage',
         'scheduled_for_demolition', 'under_restoration', 'restricted_military',
         'unknown')),
    CONSTRAINT chk_legal_status_validity CHECK
        (valid_until IS NULL OR valid_until >= valid_from)          -- C-11
);

-- Restoration projects of a place, managed by an organization
CREATE TABLE restoration_project (
    project_id       INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id         INTEGER      NOT NULL,
    organization_id  INTEGER      NOT NULL,
    project_name     VARCHAR(150) NOT NULL,
    start_date       DATE         NOT NULL,
    end_date         DATE,
    project_status   VARCHAR(15)  NOT NULL DEFAULT 'planned',

    CONSTRAINT pk_restoration_project PRIMARY KEY (project_id),
    CONSTRAINT fk_restoration_project_place FOREIGN KEY (place_id)
        REFERENCES place (place_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_restoration_project_organization FOREIGN KEY (organization_id)
        REFERENCES organization (organization_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_restoration_project_dates CHECK
        (end_date IS NULL OR end_date >= start_date),               -- C-12
    CONSTRAINT chk_restoration_project_status CHECK (project_status IN
        ('planned', 'active', 'completed', 'cancelled')),           -- C-12
    -- a completed project must have an end date
    CONSTRAINT chk_restoration_project_completed_end CHECK
        (project_status <> 'completed' OR end_date IS NOT NULL)
);

-- Tasks performed within a restoration project
CREATE TABLE restoration_activity (
    activity_id    INTEGER      GENERATED ALWAYS AS IDENTITY,
    project_id     INTEGER      NOT NULL,
    activity_date  DATE         NOT NULL,
    activity_type  VARCHAR(30)  NOT NULL,
    description    TEXT,

    CONSTRAINT pk_restoration_activity PRIMARY KEY (activity_id),
    CONSTRAINT fk_restoration_activity_project FOREIGN KEY (project_id)
        REFERENCES restoration_project (project_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_restoration_activity_type CHECK (activity_type IN
        ('cleaning', 'structural_repair', 'roof_repair', 'facade_restoration',
         'documentation', 'survey', 'landscaping', 'other'))
);


-- =====================================================================
-- 5. SYSTEM TABLE - SQL QUERY LOG
-- Every SQL statement executed by the web application is written here
-- together with its execution timestamp (term project requirement).
-- Inserts into query_log itself are not logged to avoid recursion.
-- =====================================================================
CREATE TABLE query_log (
    log_id       BIGINT     GENERATED ALWAYS AS IDENTITY,
    sql_query    TEXT       NOT NULL,
    executed_at  TIMESTAMP  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_query_log PRIMARY KEY (log_id),
    CONSTRAINT chk_query_log_not_empty CHECK (btrim(sql_query) <> '')
);


-- =====================================================================
-- 6. INDEXES
-- PostgreSQL indexes primary keys and unique constraints automatically.
-- Additional indexes support foreign-key joins and frequent searches
-- (FR-25, FR-26, non-functional requirement "Performance").
-- =====================================================================
CREATE INDEX idx_users_organization            ON users (organization_id);
CREATE INDEX idx_user_role_role                ON user_role (role_id);

CREATE INDEX idx_place_location                ON place (location_id);
CREATE INDEX idx_place_name                    ON place (lower(name));
CREATE INDEX idx_place_coordinates             ON place (latitude, longitude);
CREATE INDEX idx_place_years                   ON place (construction_year, abandonment_year);
CREATE INDEX idx_place_active                  ON place (is_active);
CREATE INDEX idx_location_city                 ON location (city);
CREATE INDEX idx_place_tag_tag                 ON place_tag (tag_id);

CREATE INDEX idx_exploration_place             ON exploration (place_id);
CREATE INDEX idx_exploration_leader            ON exploration (leader_id);
CREATE INDEX idx_exploration_participant_user  ON exploration_participant (user_id);

CREATE INDEX idx_condition_assessment_place    ON condition_assessment (place_id, assessment_date DESC);
CREATE INDEX idx_condition_assessment_user     ON condition_assessment (assessed_by);

CREATE INDEX idx_media_place                   ON media (place_id);
CREATE INDEX idx_media_user                    ON media (uploaded_by);

CREATE INDEX idx_historical_record_place       ON historical_record (place_id);
CREATE INDEX idx_historical_record_source      ON historical_record (source_id);

CREATE INDEX idx_hazard_report_place_status    ON hazard_report (place_id, report_status);
CREATE INDEX idx_hazard_report_status          ON hazard_report (report_status);
CREATE INDEX idx_hazard_report_reporter        ON hazard_report (reported_by);
CREATE INDEX idx_hazard_report_reviewer        ON hazard_report (reviewed_by);

CREATE INDEX idx_legal_status_place            ON legal_status (place_id, valid_from DESC);
CREATE INDEX idx_legal_status_source           ON legal_status (source_id);

CREATE INDEX idx_restoration_project_place     ON restoration_project (place_id);
CREATE INDEX idx_restoration_project_org       ON restoration_project (organization_id);
CREATE INDEX idx_restoration_project_status    ON restoration_project (project_status);
CREATE INDEX idx_restoration_activity_project  ON restoration_activity (project_id);

CREATE INDEX idx_query_log_executed_at         ON query_log (executed_at);


-- =====================================================================
-- 7. TRIGGERS
-- =====================================================================

-- C-7: The leader of an exploration must also be listed as a participant.
-- After an exploration is inserted (or its leader changes), the leader is
-- added to exploration_participant automatically.
CREATE FUNCTION fn_add_leader_as_participant()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO exploration_participant (exploration_id, user_id)
    VALUES (NEW.exploration_id, NEW.leader_id)
    ON CONFLICT (exploration_id, user_id) DO NOTHING;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_exploration_leader_participant
AFTER INSERT OR UPDATE OF leader_id ON exploration
FOR EACH ROW
EXECUTE FUNCTION fn_add_leader_as_participant();

-- C-7: The leader cannot be removed from the participant list while
-- he/she is still the leader of the exploration.
CREATE FUNCTION fn_prevent_leader_removal()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (SELECT 1
                 FROM exploration e
                WHERE e.exploration_id = OLD.exploration_id
                  AND e.leader_id      = OLD.user_id) THEN
        RAISE EXCEPTION 'User % is the leader of exploration % and cannot be removed from its participants',
                        OLD.user_id, OLD.exploration_id;
    END IF;
    RETURN OLD;
END;
$$;

CREATE TRIGGER trg_exploration_participant_keep_leader
BEFORE DELETE ON exploration_participant
FOR EACH ROW
EXECUTE FUNCTION fn_prevent_leader_removal();


-- =====================================================================
-- 8. VIEWS
-- =====================================================================

-- FR-21: current legal status of each place (latest record still valid today)
CREATE VIEW v_place_current_legal_status AS
SELECT DISTINCT ON (ls.place_id)
       ls.place_id,
       p.name        AS place_name,
       ls.legal_status_id,
       ls.legal_category,
       ls.authority,
       ls.valid_from,
       ls.valid_until,
       s.title       AS source_title
  FROM legal_status ls
  JOIN place  p ON p.place_id  = ls.place_id
  JOIN source s ON s.source_id = ls.source_id
 WHERE ls.valid_from <= CURRENT_DATE
   AND (ls.valid_until IS NULL OR ls.valid_until >= CURRENT_DATE)
 ORDER BY ls.place_id, ls.valid_from DESC;

-- FR-27: places that have open / confirmed hazards (shown as warnings)
CREATE VIEW v_place_open_hazards AS
SELECT p.place_id,
       p.name                          AS place_name,
       COUNT(*)                        AS active_hazard_count,
       MAX(CASE h.severity
               WHEN 'critical' THEN 4
               WHEN 'high'     THEN 3
               WHEN 'medium'   THEN 2
               ELSE 1
           END)                        AS max_severity_rank
  FROM place p
  JOIN hazard_report h ON h.place_id = p.place_id
 WHERE h.report_status IN ('open', 'under_review', 'confirmed')
   AND p.is_active
 GROUP BY p.place_id, p.name;

-- FR-27: summary of each active place (used by list and report pages)
CREATE VIEW v_place_summary AS
SELECT p.place_id,
       p.name,
       l.country,
       l.city,
       l.district,
       p.construction_year,
       p.abandonment_year,
       p.latitude,
       p.longitude,
       (SELECT COUNT(*) FROM exploration e   WHERE e.place_id = p.place_id) AS exploration_count,
       (SELECT COUNT(*) FROM media m         WHERE m.place_id = p.place_id) AS media_count,
       (SELECT COUNT(*) FROM restoration_project rp
         WHERE rp.place_id = p.place_id AND rp.project_status = 'active')   AS active_project_count
  FROM place p
  JOIN location l ON l.location_id = p.location_id
 WHERE p.is_active;


-- =====================================================================
-- 9. REFERENCE DATA
-- =====================================================================
INSERT INTO role (role_name, description) VALUES
    ('Explorer',                    'Registered user: adds places, records explorations, uploads media, reports hazards'),
    ('Researcher',                  'Adds historical records, sources, condition assessments and legal information'),
    ('Moderator',                   'Reviews submissions and hazard reports, removes inappropriate content'),
    ('Administrator',               'Manages users, roles, reference data and the system'),
    ('Organization Representative', 'Creates and manages restoration projects of his/her organization');

-- =====================================================================
-- END OF SCHEMA
-- =====================================================================
