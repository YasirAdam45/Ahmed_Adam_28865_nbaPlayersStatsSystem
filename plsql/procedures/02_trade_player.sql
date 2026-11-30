-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- Trade = ONE unit of work (your table allows one stat row per player per season):
--   (1) log the trade in player_trade_log, (2) move the season row to the new team.
-- If step 2 fails (e.g. unknown team), step 1 is undone with ROLLBACK TO SAVEPOINT.
-- NO COMMIT here: the caller commits.
CREATE OR REPLACE PROCEDURE trade_player (
  p_player_id IN players.player_id%TYPE,
  p_season_id IN player_season_stats.season_id%TYPE,
  p_to_team   IN player_season_stats.team_id%TYPE
)
IS
  v_stat_id   player_season_stats.stat_id%TYPE;
  v_from_team player_season_stats.team_id%TYPE;
  e_parent_missing EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_parent_missing, -2291);
BEGIN
  SAVEPOINT sp_trade;

  SELECT stat_id, team_id INTO v_stat_id, v_from_team
  FROM player_season_stats
  WHERE player_id = p_player_id AND season_id = p_season_id
  FOR UPDATE;

  IF v_from_team = p_to_team THEN
    RAISE_APPLICATION_ERROR(-20007, 'Trade rejected: player is already on that team.');
  END IF;

  INSERT INTO player_trade_log (player_id, season_id, from_team_id, to_team_id)
  VALUES (p_player_id, p_season_id, v_from_team, p_to_team);              -- step 1

  UPDATE player_season_stats SET team_id = p_to_team WHERE stat_id = v_stat_id;   -- step 2 (FK checked here)
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    ROLLBACK TO sp_trade;
    RAISE_APPLICATION_ERROR(-20001, 'No stat line found for that player and season.');
  WHEN e_parent_missing THEN
    ROLLBACK TO sp_trade;      -- undo the log row
    RAISE_APPLICATION_ERROR(-20005, 'Unknown destination team: ' || p_to_team);
  WHEN OTHERS THEN
    ROLLBACK TO sp_trade;
    RAISE;
END trade_player;
/
SHOW ERRORS
