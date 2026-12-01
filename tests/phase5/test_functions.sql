-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

SET SERVEROUTPUT ON
DECLARE
  v VARCHAR2(50);
BEGIN
  -- true_shooting_pct
  tst('F01','TS% normal (25 pts, 18 FGA, 6 FTA)','0.606', TO_CHAR(true_shooting_pct(25,18,6),'FM0.000'));
  tst('F02','TS% edge: no shots (0,0,0) -> NULL',NULL, TO_CHAR(true_shooting_pct(0,0,0)));
  tst('F03','TS% edge: NULL input -> NULL',NULL, TO_CHAR(true_shooting_pct(NULL,10,2)));
  BEGIN v := true_shooting_pct(-5,10,2); tst('F04','TS% invalid: negative points','-20010','no error');
  EXCEPTION WHEN OTHERS THEN tst('F04','TS% invalid: negative points','-20010',TO_CHAR(SQLCODE)); END;

  -- team_win_pct
  tst('F05','Win% normal 60-22','0.732', TO_CHAR(team_win_pct(60,22),'FM0.000'));
  tst('F06','Win% edge 0-0 -> NULL',NULL, TO_CHAR(team_win_pct(0,0)));
  tst('F07','Win% edge 82-0','1.000', TO_CHAR(team_win_pct(82,0),'FM0.000'));
  BEGIN v := team_win_pct(-1,5); tst('F08','Win% invalid: negative wins','-20010','no error');
  EXCEPTION WHEN OTHERS THEN tst('F08','Win% invalid: negative wins','-20010',TO_CHAR(SQLCODE)); END;

  -- is_valid_stat_line
  tst('F09','Valid normal (70 GP, 34 mpg, 25 ppg, .48)','Y', is_valid_stat_line(70,34,25,0.48));
  tst('F10','Valid edge: 82 games','Y', is_valid_stat_line(82,34,25,0.48));
  tst('F11','Invalid: 83 games','N', is_valid_stat_line(83,34,25,0.48));
  tst('F12','Invalid: FG% 1.2','N', is_valid_stat_line(70,34,25,1.2));
  tst('F13','Invalid: negative ppg','N', is_valid_stat_line(70,34,-3,0.48));

  -- get_player_id
  DECLARE v_name players.player_name%TYPE; v_id players.player_id%TYPE;
  BEGIN
    SELECT player_name INTO v_name FROM players FETCH FIRST 1 ROW ONLY;
    v_id := get_player_id(LOWER(v_name));
    tst('F14','Lookup normal (case-insensitive)','Y', CASE WHEN v_id IS NOT NULL THEN 'Y' END);
  END;
  BEGIN v := get_player_id('Nobody Atall'); tst('F15','Lookup invalid: unknown name','-20001','no error');
  EXCEPTION WHEN OTHERS THEN tst('F15','Lookup invalid: unknown name','-20001',TO_CHAR(SQLCODE)); END;
END;
/
