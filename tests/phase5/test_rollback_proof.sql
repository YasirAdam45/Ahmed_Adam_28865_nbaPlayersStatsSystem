-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- PROOF that a transaction failing part-way leaves the data unchanged.
-- trade_player first INSERTs a row in player_trade_log, then the UPDATE fails
-- (unknown team -1), so the log INSERT must be rolled back.
SET SERVEROUTPUT ON
DECLARE
  v_row       player_season_stats%ROWTYPE;
  v_team_aft  player_season_stats.team_id%TYPE;
  v_log_bef   NUMBER; v_log_aft NUMBER;
BEGIN
  SELECT * INTO v_row FROM player_season_stats FETCH FIRST 1 ROW ONLY;
  SELECT COUNT(*) INTO v_log_bef FROM player_trade_log;
  DBMS_OUTPUT.PUT_LINE('BEFORE: team_id = ' || v_row.team_id || ', trade log rows = ' || v_log_bef);

  BEGIN
    trade_player(v_row.player_id, v_row.season_id, -1);
  EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('Trade failed as expected: ' || SQLERRM); END;

  SELECT team_id INTO v_team_aft FROM player_season_stats WHERE stat_id = v_row.stat_id;
  SELECT COUNT(*) INTO v_log_aft FROM player_trade_log;
  DBMS_OUTPUT.PUT_LINE('AFTER : team_id = ' || v_team_aft || ', trade log rows = ' || v_log_aft);
  tst('R01','Failed trade leaves team_id unchanged', TO_CHAR(v_row.team_id), TO_CHAR(v_team_aft));
  tst('R02','Failed trade leaves trade log unchanged', TO_CHAR(v_log_bef),   TO_CHAR(v_log_aft));
  ROLLBACK;
END;
/
