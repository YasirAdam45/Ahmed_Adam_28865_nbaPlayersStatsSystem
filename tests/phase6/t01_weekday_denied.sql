-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

SET SERVEROUTPUT ON
EXEC rule_clock_pkg.set_test_date(DATE '2026-12-02');
SELECT check_day_type AS day_type FROM dual;      -- expect WEEKDAY

INSERT INTO players (source_player_code, player_name, position_id, is_legend, created_at)
VALUES ('P99999', 'Test Player', 1, 0, SYSTIMESTAMP);
-- expect ORA-20901

UPDATE players SET player_name = player_name
WHERE player_id = (SELECT MIN(player_id) FROM players);
-- expect ORA-20901

DELETE FROM players WHERE player_id = -1;
-- expect ORA-20901

UPDATE player_season_stats SET games_played = games_played WHERE ROWNUM = 1;
-- expect ORA-20901 (compound trigger)

EXEC rule_clock_pkg.clear_test_date;
