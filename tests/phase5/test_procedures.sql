-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

SET SERVEROUTPUT ON
DECLARE
  v_player  players.player_id%TYPE;
  v_player2 players.player_id%TYPE;
  v_season  seasons.season_id%TYPE;
  v_season2 seasons.season_id%TYPE;
  v_team1   teams.team_id%TYPE;
  v_team2   teams.team_id%TYPE;
  v_id      player_season_stats.stat_id%TYPE;
  v_name    players.player_name%TYPE;
  v_n NUMBER; v_ppg NUMBER; v_peak NUMBER; v_ws NUMBER;
  v_w NUMBER; v_l NUMBER; v_old_w NUMBER; v_tid team_season_stats.team_id%TYPE; v_sid NUMBER;
BEGIN
  SELECT MIN(player_id) INTO v_player FROM players;
  SELECT MIN(player_id) INTO v_player2 FROM players WHERE player_id <> v_player;
  SELECT MIN(team_id), MAX(team_id) INTO v_team1, v_team2 FROM teams;
  SELECT MIN(season_id) INTO v_season FROM seasons s
   WHERE NOT EXISTS (SELECT 1 FROM player_season_stats x WHERE x.player_id = v_player AND x.season_id = s.season_id);
  SELECT MIN(season_id) INTO v_season2 FROM seasons s
   WHERE NOT EXISTS (SELECT 1 FROM player_season_stats x WHERE x.player_id = v_player2 AND x.season_id = s.season_id);

  -- add_player_season_stat: unknown team first (player/season still has no row)
  BEGIN add_player_season_stat(v_player, v_season, -1, 25, 70, 34, 22.5, 5, 6, 0.46, v_id);
        tst('P06','add stat invalid: unknown team','-20005','no error');
  EXCEPTION WHEN OTHERS THEN tst('P06','add stat invalid: unknown team','-20005',TO_CHAR(SQLCODE)); END;

  add_player_season_stat(v_player, v_season, v_team1, 25, 70, 34, 22.5, 5, 6, 0.46, v_id);
  tst('P01','add stat normal','Y', CASE WHEN v_id IS NOT NULL THEN 'Y' END);
  add_player_season_stat(v_player2, v_season2, v_team2, 25, 82, 34, 22.5, 5, 6, 0.46, v_id);
  tst('P02','add stat edge: games = 82 (another player)','Y', CASE WHEN v_id IS NOT NULL THEN 'Y' END);
  BEGIN add_player_season_stat(v_player, v_season, v_team1, 25, 70, 34, 22.5, 5, 6, 0.46, v_id);
        tst('P03','add stat invalid: duplicate','-20003','no error');
  EXCEPTION WHEN OTHERS THEN tst('P03','add stat invalid: duplicate','-20003',TO_CHAR(SQLCODE)); END;
  BEGIN add_player_season_stat(v_player, v_season, v_team1, 25, 83, 34, 22.5, 5, 6, 0.46, v_id);
        tst('P04','add stat invalid: games = 83','-20004','no error');
  EXCEPTION WHEN OTHERS THEN tst('P04','add stat invalid: games = 83','-20004',TO_CHAR(SQLCODE)); END;
  BEGIN add_player_season_stat(-1, v_season, v_team1, 25, 70, 34, 22.5, 5, 6, 0.46, v_id);
        tst('P05','add stat invalid: unknown player','-20001','no error');
  EXCEPTION WHEN OTHERS THEN tst('P05','add stat invalid: unknown player','-20001',TO_CHAR(SQLCODE)); END;

  -- get_player_summary
  get_player_summary(v_player, v_name, v_n, v_ppg, v_peak, v_ws);
  tst('P07','summary normal (seasons > 0)','Y', CASE WHEN v_n > 0 THEN 'Y' END);
  BEGIN get_player_summary(-1, v_name, v_n, v_ppg, v_peak, v_ws);
        tst('P08','summary invalid: unknown player','-20001','no error');
  EXCEPTION WHEN OTHERS THEN tst('P08','summary invalid: unknown player','-20001',TO_CHAR(SQLCODE)); END;

  -- update_team_record (IN OUT)
  SELECT team_id, season_id, wins INTO v_tid, v_sid, v_old_w
  FROM team_season_stats WHERE wins + losses <= 80 FETCH FIRST 1 ROW ONLY;
  v_w := 1; v_l := 1;
  update_team_record(v_tid, v_sid, v_w, v_l);
  tst('P09','team record normal: wins increased by 1', TO_CHAR(v_old_w + 1), TO_CHAR(v_w));
  v_w := 80; v_l := 0;
  BEGIN update_team_record(v_tid, v_sid, v_w, v_l);
        tst('P10','team record invalid: exceeds 82 games','-20008','no error');
  EXCEPTION WHEN OTHERS THEN tst('P10','team record invalid: exceeds 82 games','-20008',TO_CHAR(SQLCODE)); END;
  v_w := 1; v_l := 0;
  BEGIN update_team_record(-1, v_sid, v_w, v_l);
        tst('P11','team record invalid: unknown team','-20006','no error');
  EXCEPTION WHEN OTHERS THEN tst('P11','team record invalid: unknown team','-20006',TO_CHAR(SQLCODE)); END;

  ROLLBACK;   -- leave the data untouched
END;
/
