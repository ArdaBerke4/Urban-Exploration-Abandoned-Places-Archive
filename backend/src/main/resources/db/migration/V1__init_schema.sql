-- =====================================================================
--  Urban Exploration & Abandoned Places Archive
--  Flyway Migration V1: Initial Relational Schema (PostgreSQL 18)
--  Derived directly from database/schema.sql (Phase 2 Report)
-- =====================================================================

-- 1. REFERENCE / LOOKUP TABLES

CREATE TABLE location (
    location_id   INTEGER      GENERATED ALWAYS AS IDENTITY,
    country       VARCHAR(60)  NOT NULL,
    city          VARCHAR(60)  NOT NULL,
    district      VARCHAR(60)  NOT NULL,

    CONSTRAINT pk_location PRIMARY KEY (location_id),
    CONSTRAINT uq_location_country_city_district UNIQUE (country, city, district)
);

CREATE TABLE role (
    role_id       INTEGER      GENERATED ALWAYS AS IDENTITY,
    role_name     VARCHAR(40)  NOT NULL,
    description   TEXT,

    CONSTRAINT pk_role PRIMARY KEY (role_id),
    CONSTRAINT uq_role_role_name UNIQUE (role_name)
);

CREATE TABLE tag (
    tag_id        INTEGER      GENERATED ALWAYS AS IDENTITY,
    tag_name      VARCHAR(50)  NOT NULL,

    CONSTRAINT pk_tag PRIMARY KEY (tag_id),
    CONSTRAINT uq_tag_tag_name UNIQUE (tag_name)
);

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

CREATE TABLE organization (
    organization_id    INTEGER      GENERATED ALWAYS AS IDENTITY,
    organization_name  VARCHAR(150) NOT NULL,
    organization_type  VARCHAR(30)  NOT NULL,
    contact_email      VARCHAR(254),

    CONSTRAINT pk_organization PRIMARY KEY (organization_id),
    CONSTRAINT uq_organization_name UNIQUE (organization_name),
    CONSTRAINT chk_organization_type CHECK (organization_type IN
        ('ngo', 'municipality', 'foundation', 'government', 'volunteer_group', 'company', 'other')),
    CONSTRAINT chk_organization_email CHECK (contact_email IS NULL
        OR contact_email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- 2. CORE TABLES

CREATE TABLE users (
    user_id            INTEGER      GENERATED ALWAYS AS IDENTITY,
    organization_id    INTEGER,
    username           VARCHAR(30)  NOT NULL,
    email              VARCHAR(254) NOT NULL,
    password_hash      VARCHAR(255) NOT NULL,
    registration_date  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_users PRIMARY KEY (user_id),
    CONSTRAINT uq_users_username UNIQUE (username),
    CONSTRAINT uq_users_email    UNIQUE (email),
    CONSTRAINT chk_users_email_format CHECK
        (email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'),
    CONSTRAINT chk_users_username_length CHECK (char_length(username) >= 3),
    CONSTRAINT fk_users_organization FOREIGN KEY (organization_id)
        REFERENCES organization (organization_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE place (
    place_id           INTEGER       GENERATED ALWAYS AS IDENTITY,
    location_id        INTEGER       NOT NULL,
    name               VARCHAR(150)  NOT NULL,
    description        TEXT,
    construction_year  INTEGER,
    abandonment_year   INTEGER,
    latitude           DECIMAL(9,6)  NOT NULL,
    longitude          DECIMAL(9,6)  NOT NULL,
    is_active          BOOLEAN       NOT NULL DEFAULT TRUE,

    CONSTRAINT pk_place PRIMARY KEY (place_id),
    CONSTRAINT fk_place_location FOREIGN KEY (location_id)
        REFERENCES location (location_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_place_latitude  CHECK (latitude  BETWEEN -90  AND 90),
    CONSTRAINT chk_place_longitude CHECK (longitude BETWEEN -180 AND 180),
    CONSTRAINT chk_place_years_order CHECK (
        construction_year IS NULL OR abandonment_year IS NULL
        OR abandonment_year >= construction_year),
    CONSTRAINT chk_place_construction_not_future CHECK (
        construction_year IS NULL
        OR construction_year <= EXTRACT(YEAR FROM CURRENT_DATE)),
    CONSTRAINT chk_place_abandonment_not_future CHECK (
        abandonment_year IS NULL
        OR abandonment_year <= EXTRACT(YEAR FROM CURRENT_DATE))
);

-- 3. JUNCTION TABLES

CREATE TABLE user_role (
    user_id       INTEGER NOT NULL,
    role_id       INTEGER NOT NULL,

    CONSTRAINT pk_user_role PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_user_role_user FOREIGN KEY (user_id)
        REFERENCES users (user_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_user_role_role FOREIGN KEY (role_id)
        REFERENCES role (role_id)  ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE place_tag (
    place_id      INTEGER NOT NULL,
    tag_id        INTEGER NOT NULL,

    CONSTRAINT pk_place_tag PRIMARY KEY (place_id, tag_id),
    CONSTRAINT fk_place_tag_place FOREIGN KEY (place_id)
        REFERENCES place (place_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_place_tag_tag FOREIGN KEY (tag_id)
        REFERENCES tag (tag_id)     ON UPDATE CASCADE ON DELETE CASCADE
);

-- 4. DEPENDENT TABLES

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
        CHECK (exploration_date <= CURRENT_DATE),
    CONSTRAINT chk_exploration_purpose CHECK (purpose IN
        ('photography', 'documentation', 'research', 'recreation', 'survey', 'other'))
);

CREATE TABLE exploration_participant (
    exploration_id  INTEGER NOT NULL,
    user_id         INTEGER NOT NULL,

    CONSTRAINT pk_exploration_participant PRIMARY KEY (exploration_id, user_id),
    CONSTRAINT fk_exploration_participant_exploration FOREIGN KEY (exploration_id)
        REFERENCES exploration (exploration_id) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_exploration_participant_user FOREIGN KEY (user_id)
        REFERENCES users (user_id)              ON UPDATE CASCADE ON DELETE RESTRICT
);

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
        CHECK (assessment_date <= CURRENT_DATE),
    CONSTRAINT chk_condition_assessment_structural CHECK (structural_condition IN
        ('intact', 'good', 'fair', 'poor', 'ruined', 'demolished')),
    CONSTRAINT chk_condition_assessment_damage CHECK (damage_level IN
        ('low', 'medium', 'high', 'critical'))
);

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
    CONSTRAINT chk_media_type CHECK (media_type IN ('photo', 'video')),
    CONSTRAINT chk_media_file_url_not_empty CHECK (btrim(file_url) <> ''),
    CONSTRAINT chk_media_capture_not_future
        CHECK (capture_date IS NULL OR capture_date <= CURRENT_DATE)
);

CREATE TABLE historical_record (
    record_id     INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id      INTEGER      NOT NULL,
    source_id     INTEGER      NOT NULL,
    event_title   VARCHAR(200) NOT NULL,
    event_date    DATE,
    details       TEXT,

    CONSTRAINT pk_historical_record PRIMARY KEY (record_id),
    CONSTRAINT fk_historical_record_place FOREIGN KEY (place_id)
        REFERENCES place (place_id)   ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_historical_record_source FOREIGN KEY (source_id)
        REFERENCES source (source_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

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
        CHECK (report_date <= CURRENT_DATE),
    CONSTRAINT chk_hazard_report_type CHECK (hazard_type IN
        ('structural', 'asbestos', 'chemical', 'flooding', 'fire', 'electrical',
         'fall', 'security', 'animal', 'other')),
    CONSTRAINT chk_hazard_report_severity CHECK (severity IN
        ('low', 'medium', 'high', 'critical')),
    CONSTRAINT chk_hazard_report_status CHECK (report_status IN
        ('open', 'under_review', 'confirmed', 'resolved', 'rejected')),
    CONSTRAINT chk_hazard_report_review_consistency CHECK (
        (reviewed_by IS NULL AND reviewed_at IS NULL)
        OR (reviewed_by IS NOT NULL AND reviewed_at IS NOT NULL AND report_status <> 'open'))
);

CREATE TABLE legal_status (
    legal_status_id  INTEGER      GENERATED ALWAYS AS IDENTITY,
    place_id         INTEGER      NOT NULL,
    source_id        INTEGER      NOT NULL,
    legal_category   VARCHAR(30)  NOT NULL,
    authority        VARCHAR(150) NOT NULL,
    valid_from       DATE         NOT NULL,
    valid_until      DATE,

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
        (valid_until IS NULL OR valid_until >= valid_from)
);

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
        (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT chk_restoration_project_status CHECK (project_status IN
        ('planned', 'active', 'completed', 'cancelled')),
    CONSTRAINT chk_restoration_project_completed_end CHECK
        (project_status <> 'completed' OR end_date IS NOT NULL)
);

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

-- 5. SYSTEM TABLE - SQL QUERY LOG

CREATE TABLE query_log (
    log_id       BIGINT     GENERATED ALWAYS AS IDENTITY,
    sql_query    TEXT       NOT NULL,
    executed_at  TIMESTAMP  NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_query_log PRIMARY KEY (log_id),
    CONSTRAINT chk_query_log_not_empty CHECK (btrim(sql_query) <> '')
);

-- 6. INDEXES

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

-- 7. TRIGGERS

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

-- 8. VIEWS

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

-- 9. REFERENCE DATA

INSERT INTO role (role_name, description) VALUES
    ('Explorer',                    'Registered user: adds places, records explorations, uploads media, reports hazards'),
    ('Researcher',                  'Adds historical records, sources, condition assessments and legal information'),
    ('Moderator',                   'Reviews submissions and hazard reports, removes inappropriate content'),
    ('Administrator',               'Manages users, roles, reference data and the system'),
    ('Organization Representative', 'Creates and manages restoration projects of his/her organization')
ON CONFLICT (role_name) DO NOTHING;
