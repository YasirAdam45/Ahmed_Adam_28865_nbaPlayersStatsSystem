-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

SET SERVEROUTPUT ON
DECLARE
  v_row     player_season_stats%ROWTYPE;
  v_to_team teams.team_id%TYPE;
  v_team_after player_season_stats.team_id%TYPE;
  v_log_bef NUMBER; v_log_aft NUMBER;
BEGIN
  SELECT * INTO v_row FROM player_season_stats FETCH FIRST 1 ROW ONLY;
  SELECT MIN(team_id) INTO v_to_team FROM teams WHERE team_id <> v_row.team_id;
  SELECT COUNT(*) INTO v_log_bef FROM player_trade_log;

  trade_player(v_row.player_id, v_row.season_id, v_to_team);
  SELECT team_id INTO v_team_after FROM player_season_stats WHERE stat_id = v_row.stat_id;
  SELECT COUNT(*) INTO v_log_aft FROM player_trade_log;
  tst('T01','trade normal: team changed', TO_CHAR(v_to_team), TO_CHAR(v_team_after));
  tst('T02','trade normal: log row added', TO_CHAR(v_log_bef + 1), TO_CHAR(v_log_aft));

  BEGIN trade_player(v_row.player_id, v_row.season_id, v_to_team);
        tst('T03','trade invalid: already on that team','-20007','no error');
  EXCEPTION WHEN OTHERS THEN tst('T03','trade invalid: already on that team','-20007',TO_CHAR(SQLCODE)); END;
  BEGIN trade_player(-1, v_row.season_id, v_to_team);
        tst('T04','trade invalid: unknown player','-20001','no error');
  EXCEPTION WHEN OTHERS THEN tst('T04','trade invalid: unknown player','-20001',TO_CHAR(SQLCODE)); END;
  BEGIN trade_player(v_row.player_id, v_row.season_id, -1);
        tst('T05','trade invalid: unknown team','-20005','no error');
  EXCEPTION WHEN OTHERS THEN tst('T05','trade invalid: unknown team','-20005',TO_CHAR(SQLCODE)); END;
  ROLLBACK;
END;
/
