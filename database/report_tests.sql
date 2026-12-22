-- =====================================================================
--  Urban Exploration & Abandoned Places Archive
--  Phase III Database Verification Script (DB-1 through DB-12)
--  Verifies all 3 triggers, 3 views, CRUD & C-5 constraints,
--  cascading / SET NULL / RESTRICT foreign keys, 3 stored procedures,
--  and fn_places_within_radius.
--  Runs inside a single rolled-back transaction so live archive data
--  is never modified.
--
--  Usage: psql -v ON_ERROR_STOP=1 -U postgres -d urbex_archive -f database/report_tests.sql
-- =====================================================================

BEGIN;

DO $$
DECLARE
    v_explorer_id   INTEGER;
    v_researcher_id INTEGER;
    v_mod_id        INTEGER;
    v_orgrep_id     INTEGER;
    v_place_id      INTEGER;
    v_loc_id        INTEGER;
    v_org_id        INTEGER;
    v_exp_id        INTEGER;
    v_hazard_id     INTEGER;
    v_project_id    INTEGER;
    v_tmp_place_id  INTEGER;
    v_tmp_user_id   INTEGER;
    v_tmp_org_id    INTEGER;
    v_count         INTEGER;
    v_stamped       BOOLEAN;
    v_caught        BOOLEAN;
BEGIN
    SELECT user_id INTO v_explorer_id   FROM users WHERE username = 'explorer_demo'   LIMIT 1;
    SELECT user_id INTO v_researcher_id FROM users WHERE username = 'researcher_demo' LIMIT 1;
    SELECT user_id INTO v_mod_id        FROM users WHERE username = 'moderator_demo'  LIMIT 1;
    SELECT user_id INTO v_orgrep_id     FROM users WHERE username = 'orgrep_demo'     LIMIT 1;
    SELECT place_id INTO v_place_id     FROM place WHERE is_active = TRUE ORDER BY place_id ASC LIMIT 1;
    SELECT location_id INTO v_loc_id    FROM location ORDER BY location_id ASC LIMIT 1;
    SELECT organization_id INTO v_org_id FROM organization ORDER BY organization_id ASC LIMIT 1;

    IF v_explorer_id IS NULL OR v_mod_id IS NULL OR v_place_id IS NULL THEN
        RAISE EXCEPTION 'Seed users and places must be loaded before running report_tests.sql';
    END IF;

    -- -----------------------------------------------------------------
    -- DB-1: Trigger 1 (trg_exploration_leader_participant)
    -- -----------------------------------------------------------------
    INSERT INTO exploration (place_id, leader_id, exploration_date, purpose, notes)
    VALUES (v_place_id, v_explorer_id, CURRENT_DATE - 1, 'photography', 'DB-1 trigger test')
    RETURNING exploration_id INTO v_exp_id;

    SELECT COUNT(*) INTO v_count
      FROM exploration_participant
     WHERE exploration_id = v_exp_id AND user_id = v_explorer_id;
    IF v_count <> 1 THEN
        RAISE EXCEPTION 'DB-1 FAILED: leader was not auto-inserted into exploration_participant';
    END IF;
    RAISE NOTICE 'DB-1 PASSED: trg_exploration_leader_participant auto-enrolled leader % in exploration %', v_explorer_id, v_exp_id;

    -- -----------------------------------------------------------------
    -- DB-2: Trigger 2 (trg_exploration_participant_keep_leader)
    -- -----------------------------------------------------------------
    v_caught := FALSE;
    BEGIN
        DELETE FROM exploration_participant WHERE exploration_id = v_exp_id AND user_id = v_explorer_id;
    EXCEPTION WHEN OTHERS THEN
        v_caught := TRUE;
    END;
    IF NOT v_caught THEN
        RAISE EXCEPTION 'DB-2 FAILED: removing leader from exploration_participant should have failed';
    END IF;

    INSERT INTO exploration_participant (exploration_id, user_id) VALUES (v_exp_id, v_researcher_id);
    DELETE FROM exploration_participant WHERE exploration_id = v_exp_id AND user_id = v_researcher_id;
    RAISE NOTICE 'DB-2 PASSED: leader removal blocked, ordinary participant delete succeeded';

    -- -----------------------------------------------------------------
    -- DB-3: Trigger 3 (trg_hazard_report_review_stamp)
    -- -----------------------------------------------------------------
    INSERT INTO hazard_report (place_id, reported_by, hazard_type, severity, description)
    VALUES (v_place_id, v_explorer_id, 'structural', 'high', 'DB-3 trigger test')
    RETURNING hazard_id INTO v_hazard_id;

    UPDATE hazard_report
       SET reviewed_by = v_mod_id, report_status = 'confirmed'
     WHERE hazard_id = v_hazard_id;

    SELECT (reviewed_at IS NOT NULL) INTO v_stamped
      FROM hazard_report WHERE hazard_id = v_hazard_id;
    IF NOT v_stamped THEN
        RAISE EXCEPTION 'DB-3 FAILED: reviewed_at was not stamped by trg_hazard_report_review_stamp';
    END IF;
    RAISE NOTICE 'DB-3 PASSED: trg_hazard_report_review_stamp stamped reviewed_at on hazard %', v_hazard_id;

    -- -----------------------------------------------------------------
    -- DB-4: CRUD + Constraint C-5 (chk_place_years_order)
    -- -----------------------------------------------------------------
    INSERT INTO place (location_id, name, description, construction_year, abandonment_year, latitude, longitude)
    VALUES (v_loc_id, 'DB-4 Test Station', 'CRUD test place', 1925, 1992, 38.415000, 27.135000)
    RETURNING place_id INTO v_tmp_place_id;

    v_caught := FALSE;
    BEGIN
        UPDATE place SET abandonment_year = 1900 WHERE place_id = v_tmp_place_id;
    EXCEPTION WHEN check_violation THEN
        v_caught := TRUE;
    END;
    IF NOT v_caught THEN
        RAISE EXCEPTION 'DB-4 FAILED: chk_place_years_order did not reject abandonment_year < construction_year';
    END IF;
    RAISE NOTICE 'DB-4 PASSED: chk_place_years_order rejected inverted years (1900 < 1925)';

    -- -----------------------------------------------------------------
    -- DB-5: ON DELETE RESTRICT (exploration -> place)
    -- -----------------------------------------------------------------
    v_caught := FALSE;
    BEGIN
        DELETE FROM place WHERE place_id = v_place_id;
    EXCEPTION WHEN restrict_violation OR foreign_key_violation THEN
        v_caught := TRUE;
    END;
    IF NOT v_caught THEN
        RAISE EXCEPTION 'DB-5 FAILED: deleting referenced place should have been blocked by ON DELETE RESTRICT';
    END IF;
    RAISE NOTICE 'DB-5 PASSED: ON DELETE RESTRICT blocked physical delete of place %', v_place_id;

    -- -----------------------------------------------------------------
    -- DB-6: ON DELETE CASCADE (place_tag, exploration_participant, restoration_activity, user_role)
    -- -----------------------------------------------------------------
    INSERT INTO place_tag (place_id, tag_id)
    SELECT v_tmp_place_id, tag_id FROM tag LIMIT 2;
    DELETE FROM place WHERE place_id = v_tmp_place_id;
    SELECT COUNT(*) INTO v_count FROM place_tag WHERE place_id = v_tmp_place_id;
    IF v_count <> 0 THEN RAISE EXCEPTION 'DB-6 FAILED: place_tag cascade failed'; END IF;

    DELETE FROM exploration WHERE exploration_id = v_exp_id;
    SELECT COUNT(*) INTO v_count FROM exploration_participant WHERE exploration_id = v_exp_id;
    IF v_count <> 0 THEN RAISE EXCEPTION 'DB-6 FAILED: exploration_participant cascade failed'; END IF;

    INSERT INTO restoration_project (place_id, organization_id, project_name, start_date, project_status)
    VALUES (v_place_id, v_org_id, 'DB-6 Cascade Project', CURRENT_DATE - 30, 'active')
    RETURNING project_id INTO v_project_id;
    INSERT INTO restoration_activity (project_id, activity_date, activity_type, description)
    VALUES (v_project_id, CURRENT_DATE - 10, 'cleaning', 'DB-6 activity');
    DELETE FROM restoration_project WHERE project_id = v_project_id;
    SELECT COUNT(*) INTO v_count FROM restoration_activity WHERE project_id = v_project_id;
    IF v_count <> 0 THEN RAISE EXCEPTION 'DB-6 FAILED: restoration_activity cascade failed'; END IF;

    INSERT INTO users (username, email, password_hash)
    VALUES ('db6_tmp_user', 'db6_tmp@urbexarchive.local', '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK')
    RETURNING user_id INTO v_tmp_user_id;
    INSERT INTO user_role (user_id, role_id)
    SELECT v_tmp_user_id, role_id FROM role WHERE role_name IN ('Explorer', 'Researcher');
    DELETE FROM users WHERE user_id = v_tmp_user_id;
    SELECT COUNT(*) INTO v_count FROM user_role WHERE user_id = v_tmp_user_id;
    IF v_count <> 0 THEN RAISE EXCEPTION 'DB-6 FAILED: user_role cascade failed'; END IF;
    RAISE NOTICE 'DB-6 PASSED: all 4 ON DELETE CASCADE foreign keys verified';

    -- -----------------------------------------------------------------
    -- DB-7: ON DELETE SET NULL (users.organization_id -> organization)
    -- -----------------------------------------------------------------
    INSERT INTO organization (organization_name, organization_type, contact_email)
    VALUES ('DB-7 Temporary Org', 'ngo', 'db7@urbexarchive.local')
    RETURNING organization_id INTO v_tmp_org_id;

    INSERT INTO users (organization_id, username, email, password_hash)
    VALUES (v_tmp_org_id, 'db7_org_user', 'db7_user@urbexarchive.local', '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK')
    RETURNING user_id INTO v_tmp_user_id;

    DELETE FROM organization WHERE organization_id = v_tmp_org_id;
    SELECT COUNT(*) INTO v_count FROM users WHERE user_id = v_tmp_user_id AND organization_id IS NULL;
    IF v_count <> 1 THEN
        RAISE EXCEPTION 'DB-7 FAILED: users.organization_id was not set to NULL';
    END IF;
    RAISE NOTICE 'DB-7 PASSED: ON DELETE SET NULL preserved user % with NULL organization_id', v_tmp_user_id;

    -- -----------------------------------------------------------------
    -- DB-8: Known limitation (SET NULL on hazard_report.reviewed_by vs chk_hazard_report_review_consistency)
    -- -----------------------------------------------------------------
    INSERT INTO users (username, email, password_hash)
    VALUES ('db8_reviewer', 'db8_rev@urbexarchive.local', '$2a$12$8n7W4qN7V0hB8r0J4kF5vO4c0r9W9S8Y5K8Z2Q1J5x3X7y6W9K2aK')
    RETURNING user_id INTO v_tmp_user_id;
    INSERT INTO hazard_report (place_id, reported_by, reviewed_by, hazard_type, severity, description, report_status, reviewed_at)
    VALUES (v_place_id, v_explorer_id, v_tmp_user_id, 'structural', 'medium', 'DB-8 test', 'confirmed', CURRENT_TIMESTAMP);

    v_caught := FALSE;
    BEGIN
        DELETE FROM users WHERE user_id = v_tmp_user_id;
    EXCEPTION WHEN check_violation THEN
        v_caught := TRUE;
    END;
    IF NOT v_caught THEN
        RAISE EXCEPTION 'DB-8 FAILED: expected chk_hazard_report_review_consistency check violation';
    END IF;
    RAISE NOTICE 'DB-8 VERIFIED (Known limitation): deleting reviewer rejected by chk_hazard_report_review_consistency';

    -- -----------------------------------------------------------------
    -- DB-9: Stored Procedure 1 (sp_record_exploration)
    -- -----------------------------------------------------------------
    CALL sp_record_exploration(v_place_id, v_explorer_id, CURRENT_DATE - 1, 'documentation', 'DB-9 procedure test', ARRAY[v_researcher_id, v_orgrep_id], v_exp_id);
    SELECT COUNT(*) INTO v_count FROM exploration_participant WHERE exploration_id = v_exp_id;
    IF v_count <> 3 THEN
        RAISE EXCEPTION 'DB-9 FAILED: expected 3 participants (leader + 2), got %', v_count;
    END IF;

    v_caught := FALSE;
    BEGIN
        CALL sp_record_exploration(999999, v_explorer_id, CURRENT_DATE - 1, 'documentation', NULL, NULL, v_exp_id);
    EXCEPTION WHEN OTHERS THEN
        v_caught := TRUE;
    END;
    IF NOT v_caught THEN RAISE EXCEPTION 'DB-9 FAILED: unknown place should have failed'; END IF;
    RAISE NOTICE 'DB-9 PASSED: sp_record_exploration enrolled 3 participants and rejected invalid place';

    -- -----------------------------------------------------------------
    -- DB-10: Stored Procedure 2 (sp_review_hazard_report)
    -- -----------------------------------------------------------------
    INSERT INTO hazard_report (place_id, reported_by, hazard_type, severity, description)
    VALUES (v_place_id, v_explorer_id, 'fall', 'high', 'DB-10 procedure test')
    RETURNING hazard_id INTO v_hazard_id;

    v_caught := FALSE;
    BEGIN
        CALL sp_review_hazard_report(v_hazard_id, v_explorer_id, 'confirmed');
    EXCEPTION WHEN OTHERS THEN
        v_caught := TRUE;
    END;
    IF NOT v_caught THEN RAISE EXCEPTION 'DB-10 FAILED: Explorer should not be allowed to review'; END IF;

    v_caught := FALSE;
    BEGIN
        CALL sp_review_hazard_report(v_hazard_id, v_mod_id, 'bogus');
    EXCEPTION WHEN OTHERS THEN
        v_caught := TRUE;
    END;
    IF NOT v_caught THEN RAISE EXCEPTION 'DB-10 FAILED: bogus status should have been rejected'; END IF;

    CALL sp_review_hazard_report(v_hazard_id, v_mod_id, 'confirmed');
    SELECT COUNT(*) INTO v_count
      FROM hazard_report
     WHERE hazard_id = v_hazard_id AND report_status = 'confirmed' AND reviewed_by = v_mod_id AND reviewed_at IS NOT NULL;
    IF v_count <> 1 THEN RAISE EXCEPTION 'DB-10 FAILED: moderator review did not persist'; END IF;
    RAISE NOTICE 'DB-10 PASSED: sp_review_hazard_report enforced role/status validation and updated hazard %', v_hazard_id;

    -- -----------------------------------------------------------------
    -- DB-11: Stored Procedure 3 (sp_complete_restoration_project)
    -- -----------------------------------------------------------------
    INSERT INTO restoration_project (place_id, organization_id, project_name, start_date, project_status)
    VALUES (v_place_id, v_org_id, 'DB-11 Procedure Project', CURRENT_DATE - 20, 'active')
    RETURNING project_id INTO v_project_id;

    CALL sp_complete_restoration_project(v_project_id, CURRENT_DATE);
    SELECT COUNT(*) INTO v_count
      FROM restoration_project
     WHERE project_id = v_project_id AND project_status = 'completed' AND end_date = CURRENT_DATE;
    IF v_count <> 1 THEN RAISE EXCEPTION 'DB-11 FAILED: project was not marked completed'; END IF;

    v_caught := FALSE;
    BEGIN
        CALL sp_complete_restoration_project(v_project_id, CURRENT_DATE);
    EXCEPTION WHEN OTHERS THEN
        v_caught := TRUE;
    END;
    IF NOT v_caught THEN RAISE EXCEPTION 'DB-11 FAILED: re-completing project should have raised error'; END IF;
    RAISE NOTICE 'DB-11 PASSED: sp_complete_restoration_project completed project % and blocked duplicate completion', v_project_id;

    -- -----------------------------------------------------------------
    -- DB-12: Views & Proximity Function (fn_places_within_radius)
    -- -----------------------------------------------------------------
    SELECT COUNT(*) INTO v_count FROM fn_places_within_radius(38.44, 27.15, 30);
    IF v_count < 1 THEN
        RAISE EXCEPTION 'DB-12 FAILED: fn_places_within_radius returned 0 places near Izmir';
    END IF;
    RAISE NOTICE 'DB-12 PASSED: fn_places_within_radius(38.44, 27.15, 30) returned % nearby places', v_count;
END $$;

-- Print current database summary statistics across all core tables and views
SELECT 'place'                   AS object_name, COUNT(*) AS row_count FROM place
UNION ALL SELECT 'location',                COUNT(*) FROM location
UNION ALL SELECT 'tag',                     COUNT(*) FROM tag
UNION ALL SELECT 'place_tag',               COUNT(*) FROM place_tag
UNION ALL SELECT 'source',                  COUNT(*) FROM source
UNION ALL SELECT 'historical_record',       COUNT(*) FROM historical_record
UNION ALL SELECT 'legal_status',            COUNT(*) FROM legal_status
UNION ALL SELECT 'condition_assessment',    COUNT(*) FROM condition_assessment
UNION ALL SELECT 'hazard_report',           COUNT(*) FROM hazard_report
UNION ALL SELECT 'exploration',             COUNT(*) FROM exploration
UNION ALL SELECT 'exploration_participant', COUNT(*) FROM exploration_participant
UNION ALL SELECT 'media',                   COUNT(*) FROM media
UNION ALL SELECT 'restoration_project',     COUNT(*) FROM restoration_project
UNION ALL SELECT 'restoration_activity',    COUNT(*) FROM restoration_activity
UNION ALL SELECT 'users',                   COUNT(*) FROM users
UNION ALL SELECT 'role',                    COUNT(*) FROM role
UNION ALL SELECT 'user_role',               COUNT(*) FROM user_role
UNION ALL SELECT 'organization',            COUNT(*) FROM organization
UNION ALL SELECT 'v_place_current_legal_status', COUNT(*) FROM v_place_current_legal_status
UNION ALL SELECT 'v_place_open_hazards',    COUNT(*) FROM v_place_open_hazards
UNION ALL SELECT 'v_place_summary',         COUNT(*) FROM v_place_summary;

ROLLBACK;
