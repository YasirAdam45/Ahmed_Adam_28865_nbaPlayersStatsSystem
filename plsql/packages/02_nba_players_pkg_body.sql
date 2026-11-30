-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

CREATE OR REPLACE PACKAGE BODY nba_players_pkg AS

  -- ---------- PRIVATE (not in the spec, invisible to other users) ----------
  FUNCTION f_config_number (p_key IN VARCHAR2, p_default IN NUMBER) RETURN NUMBER IS
    v_val NUMBER;
  BEGIN
    SELECT TO_NUMBER(config_value) INTO v_val FROM app_config WHERE config_key = p_key;
    RETURN v_val;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN RETURN p_default;
  END f_config_number;

  -- ---------- PUBLIC ----------
  PROCEDURE list_season_leaders (p_season_year IN NUMBER, p_top_n IN PLS_INTEGER DEFAULT 10) IS
    v_min_games NUMBER := f_config_number('MIN_GAMES_LEADER', 58);

    CURSOR cur_season_leaders (c_season_year IN NUMBER, c_min_games IN NUMBER) IS
      SELECT p.player_name, t.team_name, s.points_per_game, s.games_played
      FROM   player_season_stats s
      JOIN   players p  ON p.player_id  = s.player_id
      JOIN   teams   t  ON t.team_id    = s.team_id
      JOIN   seasons se ON se.season_id = s.season_id
      WHERE  se.season_year = c_season_year
      AND    s.games_played >= c_min_games
      ORDER  BY s.points_per_game DESC;

    TYPE t_leader_tab IS TABLE OF cur_season_leaders%ROWTYPE;
    v_leaders t_leader_tab;
  BEGIN
    IF p_top_n IS NULL OR p_top_n < 1 THEN
      RAISE_APPLICATION_ERROR(-20009, 'p_top_n must be 1 or greater.');
    END IF;

    OPEN cur_season_leaders(p_season_year, v_min_games);
    FETCH cur_season_leaders BULK COLLECT INTO v_leaders LIMIT p_top_n;
    CLOSE cur_season_leaders;

    IF v_leaders.COUNT = 0 THEN
      RAISE_APPLICATION_ERROR(-20006, 'No qualified players found for season ' || p_season_year);
    END IF;

    FOR i IN 1 .. v_leaders.COUNT LOOP
      DBMS_OUTPUT.PUT_LINE(LPAD(i, 2) || '. ' || RPAD(v_leaders(i).player_name, 28) ||
                           RPAD(v_leaders(i).team_name, 24) ||
                           v_leaders(i).points_per_game || ' ppg (' || v_leaders(i).games_played || ' GP)');
    END LOOP;
  EXCEPTION
    WHEN OTHERS THEN
      IF cur_season_leaders%ISOPEN THEN CLOSE cur_season_leaders; END IF;
      RAISE;
  END list_season_leaders;

  PROCEDURE recalc_win_pct (p_season_year IN NUMBER, p_rows_updated OUT PLS_INTEGER) IS
    TYPE t_id_tab  IS TABLE OF team_season_stats.team_season_id%TYPE;
    TYPE t_pct_tab IS TABLE OF NUMBER;
    v_ids  t_id_tab;
    v_pcts t_pct_tab;
  BEGIN
    SAVEPOINT sp_recalc;

    SELECT ts.team_season_id, team_win_pct(ts.wins, ts.losses)
    BULK COLLECT INTO v_ids, v_pcts
    FROM team_season_stats ts
    JOIN seasons se ON se.season_id = ts.season_id
    WHERE se.season_year = p_season_year;

    IF v_ids.COUNT = 0 THEN
      RAISE_APPLICATION_ERROR(-20006, 'No team records found for season ' || p_season_year);
    END IF;

    FORALL i IN 1 .. v_ids.COUNT
      UPDATE team_season_stats SET win_pct = v_pcts(i) WHERE team_season_id = v_ids(i);

    p_rows_updated := SQL%ROWCOUNT;
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO sp_recalc;
      RAISE;
  END recalc_win_pct;

  FUNCTION league_avg_ppg (p_season_year IN NUMBER) RETURN NUMBER IS
    v_avg       NUMBER;
    v_min_games NUMBER := f_config_number('MIN_GAMES_LEADER', 58);  -- read first: private functions cannot be called inside SQL
  BEGIN
    SELECT ROUND(AVG(s.points_per_game), 2) INTO v_avg
    FROM player_season_stats s
    JOIN seasons se ON se.season_id = s.season_id
    WHERE se.season_year = p_season_year
    AND   s.games_played >= v_min_games;

    IF v_avg IS NULL THEN
      RAISE_APPLICATION_ERROR(-20006, 'No qualified players found for season ' || p_season_year);
    END IF;
    RETURN v_avg;
  END league_avg_ppg;

END nba_players_pkg;
/
SHOW ERRORS
