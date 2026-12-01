-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

EXEC rule_clock_pkg.set_test_date(DATE '2026-12-05');
SELECT check_day_type AS day_type FROM dual;      -- expect WEEKEND

INSERT INTO players (source_player_code, player_name, position_id, is_legend, created_at)
VALUES ('P99999', 'Test Player', 1, 0, SYSTIMESTAMP);
-- expect 1 row inserted

UPDATE player_season_stats SET games_played = games_played WHERE ROWNUM = 1;
-- expect 1 row updated

SELECT log_id, db_user, table_name, operation, result, reason
FROM rule_audit_log ORDER BY log_id DESC FETCH FIRST 5 ROWS ONLY;

ROLLBACK;
EXEC rule_clock_pkg.clear_test_date;
