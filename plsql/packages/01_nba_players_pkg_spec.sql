-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

CREATE OR REPLACE PACKAGE nba_players_pkg AS
  -- Prints the top N qualified scorers of a season (explicit cursor + BULK COLLECT).
  PROCEDURE list_season_leaders (p_season_year IN NUMBER, p_top_n IN PLS_INTEGER DEFAULT 10);

  -- Recalculates win_pct for every team in a season (BULK COLLECT + FORALL).
  PROCEDURE recalc_win_pct (p_season_year IN NUMBER, p_rows_updated OUT PLS_INTEGER);

  -- League average PPG among qualified players.
  FUNCTION league_avg_ppg (p_season_year IN NUMBER) RETURN NUMBER;
END nba_players_pkg;
/
SHOW ERRORS
