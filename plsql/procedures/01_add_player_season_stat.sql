-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : <YOUR GROUP>
-- Project    : NBA Players Stats System

-- Inserts one validated stat line. IN parameters + OUT p_stat_id.
-- NO COMMIT here: the caller decides.
CREATE OR REPLACE PROCEDURE add_player_season_stat (
  p_player_id   IN  players.player_id%TYPE,
  p_season_id   IN  player_season_stats.season_id%TYPE,
  p_team_id     IN  player_season_stats.team_id%TYPE,
  p_age         IN  player_season_stats.age%TYPE,
  p_games       IN  player_season_stats.games_played%TYPE,
  p_mpg         IN  player_season_stats.minutes_per_game%TYPE,
  p_ppg         IN  player_season_stats.points_per_game%TYPE,
  p_apg         IN  player_season_stats.assists_per_game%TYPE,
  p_rpg         IN  player_season_stats.rebounds_per_game%TYPE,
  p_fg_pct      IN  player_season_stats.fg_pct%TYPE,
  p_stat_id     OUT player_season_stats.stat_id%TYPE
)
IS
  v_count          PLS_INTEGER;
  e_unknown_player EXCEPTION;
  e_invalid_stat   EXCEPTION;
  e_parent_missing EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_parent_missing, -2291);   -- FK parent (team/season) not found
BEGIN
  SELECT COUNT(*) INTO v_count FROM players WHERE player_id = p_player_id;
  IF v_count = 0 THEN RAISE e_unknown_player; END IF;

  IF is_valid_stat_line(p_games, p_mpg, p_ppg, p_fg_pct) <> 'Y' THEN
    RAISE e_invalid_stat;
  END IF;

  INSERT INTO player_season_stats
    (player_id, season_id, team_id, age, games_played,
     minutes_per_game, points_per_game, assists_per_game, rebounds_per_game, fg_pct,
     mvp_award, all_star, all_nba, dpoy_award, created_at)
  VALUES
    (p_player_id, p_season_id, p_team_id, p_age, p_games,
     p_mpg, p_ppg, p_apg, p_rpg, p_fg_pct,
     0, 0, 0, 0, SYSTIMESTAMP)
  RETURNING stat_id INTO p_stat_id;
EXCEPTION
  WHEN e_unknown_player THEN
    RAISE_APPLICATION_ERROR(-20001, 'Unknown player id ' || p_player_id);
  WHEN e_invalid_stat THEN
    RAISE_APPLICATION_ERROR(-20004, 'Invalid stat line: check games (max per app_config), minutes, points and FG%.');
  WHEN DUP_VAL_ON_INDEX THEN
    RAISE_APPLICATION_ERROR(-20003, 'Duplicate: this player already has a stat line for that season.');
  WHEN e_parent_missing THEN
    RAISE_APPLICATION_ERROR(-20005, 'Unknown team or season: ' || p_team_id || ' / ' || p_season_id);
END add_player_season_stat;
/
SHOW ERRORS
