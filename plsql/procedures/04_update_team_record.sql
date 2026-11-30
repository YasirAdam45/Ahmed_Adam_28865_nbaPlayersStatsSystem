-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- IN OUT demo: on entry p_wins/p_losses = results to ADD;
-- on exit they hold the team's NEW season totals.
CREATE OR REPLACE PROCEDURE update_team_record (
  p_team_id   IN     team_season_stats.team_id%TYPE,
  p_season_id IN     team_season_stats.season_id%TYPE,
  p_wins      IN OUT team_season_stats.wins%TYPE,
  p_losses    IN OUT team_season_stats.losses%TYPE
)
IS
  v_add_w     NUMBER := p_wins;
  v_add_l     NUMBER := p_losses;
  v_max_games NUMBER;
BEGIN
  SAVEPOINT sp_team;

  BEGIN
    SELECT TO_NUMBER(config_value) INTO v_max_games FROM app_config WHERE config_key = 'MAX_GAMES';
  EXCEPTION WHEN NO_DATA_FOUND THEN v_max_games := 82;
  END;

  IF v_add_w < 0 OR v_add_l < 0 THEN
    RAISE_APPLICATION_ERROR(-20008, 'Wins and losses to add cannot be negative.');
  END IF;

  -- Check the new totals BEFORE updating (wins/losses columns are NUMBER(2))
  DECLARE
    v_cur_w team_season_stats.wins%TYPE;
    v_cur_l team_season_stats.losses%TYPE;
  BEGIN
    SELECT wins, losses INTO v_cur_w, v_cur_l
    FROM team_season_stats WHERE team_id = p_team_id AND season_id = p_season_id FOR UPDATE;
    IF v_cur_w + v_cur_l + v_add_w + v_add_l > v_max_games THEN
      RAISE_APPLICATION_ERROR(-20008, 'Season total would exceed ' || v_max_games || ' games.');
    END IF;
  END;

  UPDATE team_season_stats
  SET wins    = wins   + v_add_w,
      losses  = losses + v_add_l,
      win_pct = team_win_pct(wins + v_add_w, losses + v_add_l)
  WHERE team_id = p_team_id AND season_id = p_season_id
  RETURNING wins, losses INTO p_wins, p_losses;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20006, 'No team record for team ' || p_team_id || ', season ' || p_season_id);
END update_team_record;
/
SHOW ERRORS
