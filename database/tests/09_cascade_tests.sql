-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 200

-- ====== TEST A: ON DELETE SET NULL (teams -> divisions) ======
INSERT INTO divisions (conference, division_name) VALUES ('East', 'TestDivision');
INSERT INTO teams (team_code, team_name, division_id)
  VALUES ('TST', 'Test Team', (SELECT division_id FROM divisions WHERE division_name = 'TestDivision'));
PROMPT BEFORE delete: team TST has a division
SELECT team_code, division_id FROM teams WHERE team_code = 'TST';
DELETE FROM divisions WHERE division_name = 'TestDivision';
PROMPT AFTER delete: team TST still exists, division_id is NULL
SELECT team_code, division_id FROM teams WHERE team_code = 'TST';

-- ====== TEST B: ON DELETE CASCADE (player_season_stats -> players) ======
INSERT INTO players (source_player_code, player_name, position_id)
  VALUES ('TEST01', 'Cascade Test Player', (SELECT position_id FROM positions WHERE position_code = 'PG'));
INSERT INTO player_season_stats (player_id, season_id, team_id, age, games_played, points_per_game)
  VALUES ((SELECT player_id FROM players WHERE source_player_code = 'TEST01'),
          (SELECT season_id FROM seasons WHERE season_year = 2026),
          (SELECT team_id FROM teams WHERE team_code = 'TST'), 25, 60, 20.5);
PROMPT BEFORE delete: stat lines of the test player
SELECT COUNT(*) AS stat_lines FROM player_season_stats
WHERE  player_id = (SELECT player_id FROM players WHERE source_player_code = 'TEST01');
DELETE FROM players WHERE source_player_code = 'TEST01';
PROMPT AFTER delete: the stat lines were deleted automatically (expect 0)
SELECT COUNT(*) AS stat_lines FROM player_season_stats
WHERE  player_id NOT IN (SELECT player_id FROM players);

-- ====== TEST C: NO ACTION (delete is rejected while children exist) ======
BEGIN
  DELETE FROM teams WHERE team_code = 'ATL';
  DBMS_OUTPUT.PUT_LINE('C1: NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('C1 delete team ATL (has stats): rejected -> ' || SQLERRM);
END;
/
BEGIN
  DELETE FROM seasons WHERE season_year = 2026;
  DBMS_OUTPUT.PUT_LINE('C2: NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('C2 delete season 2026 (has stats): rejected -> ' || SQLERRM);
END;
/

-- ====== TEST D: key update without ON UPDATE CASCADE ======
BEGIN
  UPDATE teams SET team_id = 9999 WHERE team_code = 'ATL';
  DBMS_OUTPUT.PUT_LINE('D: NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('D update parent key of ATL: rejected -> ' || SQLERRM);
END;
/
ROLLBACK;
PROMPT All test rows rolled back.
