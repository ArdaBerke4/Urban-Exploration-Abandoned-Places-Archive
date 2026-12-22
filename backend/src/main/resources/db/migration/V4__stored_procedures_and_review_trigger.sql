-- =====================================================================
--  Urban Exploration & Abandoned Places Archive
--  Flyway Migration V4: Review Audit Trigger & Core Stored Procedures
--  Adds Trigger 3 (C-10) and 3 atomic PL/pgSQL stored procedures
--  (T3, T7/C-10, C-12) for Phase III database verification.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Trigger 3: trg_hazard_report_review_stamp (Constraint C-10)
-- Automatically stamps reviewed_at with CURRENT_TIMESTAMP whenever a
-- moderator is assigned to a hazard report without an explicit timestamp,
-- guaranteeing consistency with chk_hazard_report_review_consistency.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION fn_hazard_report_review_stamp()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.reviewed_by IS NOT NULL AND NEW.reviewed_at IS NULL THEN
        NEW.reviewed_at := CURRENT_TIMESTAMP;
    END IF;
    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_hazard_report_review_stamp ON hazard_report;
CREATE TRIGGER trg_hazard_report_review_stamp
BEFORE INSERT OR UPDATE OF reviewed_by, report_status ON hazard_report
FOR EACH ROW
EXECUTE FUNCTION fn_hazard_report_review_stamp();


-- ---------------------------------------------------------------------
-- Stored Procedure 1: sp_record_exploration (Transaction T3)
-- Atomically verifies that the target place is active, inserts the
-- exploration (Trigger 1 auto-enrolls the leader as a participant),
-- and attaches any additional participant IDs.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_record_exploration(
    IN    p_place_id         INTEGER,
    IN    p_leader_id        INTEGER,
    IN    p_exploration_date DATE,
    IN    p_purpose          VARCHAR,
    IN    p_notes            TEXT,
    IN    p_participant_ids  INTEGER[],
    INOUT p_exploration_id   INTEGER DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_uid INTEGER;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM place WHERE place_id = p_place_id AND is_active) THEN
        RAISE EXCEPTION 'Place % does not exist or is inactive', p_place_id;
    END IF;

    INSERT INTO exploration (place_id, leader_id, exploration_date, purpose, notes)
    VALUES (p_place_id, p_leader_id, p_exploration_date, p_purpose, p_notes)
    RETURNING exploration_id INTO p_exploration_id;

    IF p_participant_ids IS NOT NULL THEN
        FOREACH v_uid IN ARRAY p_participant_ids LOOP
            INSERT INTO exploration_participant (exploration_id, user_id)
            VALUES (p_exploration_id, v_uid)
            ON CONFLICT (exploration_id, user_id) DO NOTHING;
        END LOOP;
    END IF;
END;
$$;


-- ---------------------------------------------------------------------
-- Stored Procedure 2: sp_review_hazard_report (Transaction T7 / C-10)
-- Validates the target review status and verifies that the reviewer
-- holds the Moderator or Administrator role before updating the report.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_review_hazard_report(
    IN p_hazard_id   INTEGER,
    IN p_reviewer_id INTEGER,
    IN p_new_status  VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_new_status NOT IN ('under_review', 'confirmed', 'resolved', 'rejected') THEN
        RAISE EXCEPTION 'Invalid review status: %', p_new_status;
    END IF;

    IF NOT EXISTS (
        SELECT 1
          FROM user_role ur
          JOIN role r ON r.role_id = ur.role_id
         WHERE ur.user_id = p_reviewer_id
           AND r.role_name IN ('Moderator', 'Administrator')
    ) THEN
        RAISE EXCEPTION 'User % is not a Moderator or Administrator (C-10)', p_reviewer_id;
    END IF;

    UPDATE hazard_report
       SET report_status = p_new_status,
           reviewed_by   = p_reviewer_id,
           reviewed_at   = CURRENT_TIMESTAMP
     WHERE hazard_id = p_hazard_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Hazard report % not found', p_hazard_id;
    END IF;
END;
$$;


-- ---------------------------------------------------------------------
-- Stored Procedure 3: sp_complete_restoration_project (Constraint C-12)
-- Locks the restoration_project row, rejects already completed/cancelled
-- projects, and atomically sets project_status = 'completed' with end_date.
-- ---------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE sp_complete_restoration_project(
    IN p_project_id INTEGER,
    IN p_end_date   DATE DEFAULT CURRENT_DATE
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_status VARCHAR(15);
BEGIN
    SELECT project_status INTO v_status
      FROM restoration_project
     WHERE project_id = p_project_id
       FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Restoration project % not found', p_project_id;
    END IF;

    IF v_status IN ('completed', 'cancelled') THEN
        RAISE EXCEPTION 'Project % is already %', p_project_id, v_status;
    END IF;

    UPDATE restoration_project
       SET project_status = 'completed',
           end_date       = p_end_date
     WHERE project_id = p_project_id;
END;
$$;
