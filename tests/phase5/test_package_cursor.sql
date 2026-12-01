-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

SET SERVEROUTPUT ON
DECLARE
  v_season NUMBER; v_rows PLS_INTEGER; v_avg NUMBER;
BEGIN
  SELECT MAX(se.season_year) INTO v_season
  FROM team_season_stats ts JOIN seasons se ON se.season_id = ts.season_id;
  DBMS_OUTPUT.PUT_LINE('--- Top 5 leaders, season ' || v_season || ' ---');
  nba_players_pkg.list_season_leaders(v_season, 5);
  tst('K01','list_season_leaders normal (no error)','Y','Y');

  nba_players_pkg.recalc_win_pct(v_season, v_rows);
  tst('K02','recalc_win_pct updated rows > 0','Y', CASE WHEN v_rows > 0 THEN 'Y' END);

  v_avg := nba_players_pkg.league_avg_ppg(v_season);
  tst('K03','league_avg_ppg returns a value','Y', CASE WHEN v_avg > 0 THEN 'Y' END);

  BEGIN nba_players_pkg.list_season_leaders(1900, 5); tst('K04','leaders invalid: season 1900','-20006','no error');
  EXCEPTION WHEN OTHERS THEN tst('K04','leaders invalid: season 1900','-20006',TO_CHAR(SQLCODE)); END;
  BEGIN nba_players_pkg.list_season_leaders(v_season, 0); tst('K05','leaders invalid: top_n = 0','-20009','no error');
  EXCEPTION WHEN OTHERS THEN tst('K05','leaders invalid: top_n = 0','-20009',TO_CHAR(SQLCODE)); END;
  BEGIN nba_players_pkg.recalc_win_pct(1900, v_rows); tst('K06','recalc invalid: season 1900','-20006','no error');
  EXCEPTION WHEN OTHERS THEN tst('K06','recalc invalid: season 1900','-20006',TO_CHAR(SQLCODE)); END;
  ROLLBACK;
END;
/
