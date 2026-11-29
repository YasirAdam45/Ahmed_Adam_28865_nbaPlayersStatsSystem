-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B

SET SERVEROUTPUT ON
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';
TRUNCATE TABLE stg_cleaning_log;

DECLARE
  v_step NUMBER := 0;
  PROCEDURE log_step(p_desc VARCHAR2, p_rows NUMBER) IS
  BEGIN
    v_step := v_step + 1;
    INSERT INTO stg_cleaning_log (step_no, step_desc, rows_changed) VALUES (v_step, p_desc, p_rows);
    DBMS_OUTPUT.PUT_LINE('Step '||v_step||': '||p_desc||' -> '||p_rows||' rows');
  END;
BEGIN
  -- 1. Trim spaces and collapse repeated spaces (player file)
  UPDATE stg_player_season_stats
  SET    player_id   = TRIM(player_id),
         player_name = TRIM(REGEXP_REPLACE(player_name, '\s+', ' ')),
         team        = TRIM(team),
         position    = TRIM(position)
  WHERE  player_id   <> TRIM(player_id)
      OR player_name <> TRIM(REGEXP_REPLACE(player_name, '\s+', ' '))
      OR team        <> TRIM(team)
      OR position    <> TRIM(position);
  log_step('Trim spaces in player file text columns', SQL%ROWCOUNT);

  -- 2. Trim spaces (team file)
  UPDATE stg_team_season_records
  SET    team_id=TRIM(team_id), team_name=TRIM(team_name), conference=TRIM(conference),
         division=TRIM(division), era=TRIM(era)
  WHERE  team_id<>TRIM(team_id) OR team_name<>TRIM(team_name) OR conference<>TRIM(conference)
      OR division<>TRIM(division) OR era<>TRIM(era);
  log_step('Trim spaces in team file text columns', SQL%ROWCOUNT);

  -- 3. Upper-case codes
  UPDATE stg_player_season_stats SET team = UPPER(team), position = UPPER(position)
  WHERE  team <> UPPER(team) OR position <> UPPER(position);
  log_step('Upper-case team and position codes (player file)', SQL%ROWCOUNT);
  UPDATE stg_team_season_records SET team_id = UPPER(team_id) WHERE team_id <> UPPER(team_id);
  log_step('Upper-case team_id (team file)', SQL%ROWCOUNT);

  -- 4. Merge spelling variants / old franchise abbreviations into the current code
  UPDATE stg_player_season_stats
  SET    team = CASE team WHEN 'NJN' THEN 'BKN' WHEN 'SEA' THEN 'OKC' WHEN 'NOH' THEN 'NOP'
                          WHEN 'NOK' THEN 'NOP' WHEN 'CHH' THEN 'CHA' WHEN 'CHO' THEN 'CHA'
                          WHEN 'VAN' THEN 'MEM' WHEN 'WSB' THEN 'WAS' WHEN 'PHO' THEN 'PHX'
                          WHEN 'GS'  THEN 'GSW' WHEN 'SA'  THEN 'SAS' WHEN 'NY'  THEN 'NYK'
                          WHEN 'NO'  THEN 'NOP' ELSE team END
  WHERE  team IN ('NJN','SEA','NOH','NOK','CHH','CHO','VAN','WSB','PHO','GS','SA','NY','NO');
  log_step('Merge old/variant franchise codes (player file)', SQL%ROWCOUNT);
  UPDATE stg_team_season_records
  SET    team_id = CASE team_id WHEN 'NJN' THEN 'BKN' WHEN 'SEA' THEN 'OKC' WHEN 'NOH' THEN 'NOP'
                          WHEN 'NOK' THEN 'NOP' WHEN 'CHH' THEN 'CHA' WHEN 'CHO' THEN 'CHA'
                          WHEN 'VAN' THEN 'MEM' WHEN 'WSB' THEN 'WAS' WHEN 'PHO' THEN 'PHX'
                          WHEN 'GS'  THEN 'GSW' WHEN 'SA'  THEN 'SAS' WHEN 'NY'  THEN 'NYK'
                          WHEN 'NO'  THEN 'NOP' ELSE team_id END
  WHERE  team_id IN ('NJN','SEA','NOH','NOK','CHH','CHO','VAN','WSB','PHO','GS','SA','NY','NO');
  log_step('Merge old/variant franchise codes (team file)', SQL%ROWCOUNT);

  -- 5. Remove summary rows for traded players (TOT, 2TM, 3TM) and rows with no team
  DELETE FROM stg_player_season_stats WHERE team IN ('TOT','2TM','3TM','4TM') OR team IS NULL;
  log_step('Delete traded-player summary rows (TOT/2TM/3TM) and rows with no team', SQL%ROWCOUNT);

  -- 6. Remove rows whose numeric text cannot be converted (checked column by column)
  DECLARE v_n NUMBER; v_total NUMBER := 0;
    TYPE t_cols IS TABLE OF VARCHAR2(40);
    pc t_cols := t_cols('season','age','games_played','minutes_per_game','points_per_game','assists_per_game','rebounds_per_game','steals_per_game','blocks_per_game','turnovers_per_game','fg_pct','fg3_pct','ft_pct','plus_minus','player_efficiency_rating','win_shares','box_plus_minus','vorp','salary_million_usd','mvp_award','all_star','all_nba','dpoy_award','is_legend');
    tc t_cols := t_cols('season','wins','losses','win_pct','made_playoffs','playoff_wins','won_championship','points_for','points_against','pace','offensive_rating','defensive_rating','net_rating','three_point_attempt_pct','true_shooting_pct','payroll_million_usd','home_attendance_avg');
  BEGIN
    FOR i IN 1..pc.COUNT LOOP
      EXECUTE IMMEDIATE 'DELETE FROM stg_player_season_stats WHERE '||pc(i)||' IS NOT NULL AND VALIDATE_CONVERSION('||pc(i)||' AS NUMBER) = 0';
      v_total := v_total + SQL%ROWCOUNT;
    END LOOP;
    log_step('Delete player rows with non-numeric text in a numeric column', v_total);
    v_total := 0;
    FOR i IN 1..tc.COUNT LOOP
      EXECUTE IMMEDIATE 'DELETE FROM stg_team_season_records WHERE '||tc(i)||' IS NOT NULL AND VALIDATE_CONVERSION('||tc(i)||' AS NUMBER) = 0';
      v_total := v_total + SQL%ROWCOUNT;
    END LOOP;
    log_step('Delete team rows with non-numeric text in a numeric column', v_total);
  END;

  -- 7. Remove rows that break business rules (they would be rejected by the CHECK constraints)
  DELETE FROM stg_player_season_stats
  WHERE  TO_NUMBER(games_played) NOT BETWEEN 0 AND 82 OR TO_NUMBER(age) NOT BETWEEN 15 AND 50
      OR TO_NUMBER(fg_pct) NOT BETWEEN 0 AND 1 OR TO_NUMBER(fg3_pct) NOT BETWEEN 0 AND 1
      OR TO_NUMBER(ft_pct) NOT BETWEEN 0 AND 1;
  log_step('Delete player rows that violate business rules (games > 82, pct > 1, bad age)', SQL%ROWCOUNT);
  DELETE FROM stg_team_season_records
  WHERE  TO_NUMBER(wins) + TO_NUMBER(losses) > 82 OR TO_NUMBER(win_pct) NOT BETWEEN 0 AND 1;
  log_step('Delete team rows that violate business rules (more than 82 games, bad win_pct)', SQL%ROWCOUNT);

  -- 8. Remove duplicates: one row per (player_id, player_name, season) and per (season, team_id)
  DELETE FROM stg_player_season_stats WHERE ROWID IN (
    SELECT rid FROM (SELECT ROWID rid, ROW_NUMBER() OVER (PARTITION BY player_id, player_name, season ORDER BY ROWID) rn
                     FROM stg_player_season_stats) WHERE rn > 1);
  log_step('Remove duplicate player-season rows', SQL%ROWCOUNT);
  DELETE FROM stg_team_season_records WHERE ROWID IN (
    SELECT rid FROM (SELECT ROWID rid, ROW_NUMBER() OVER (PARTITION BY season, team_id ORDER BY ROWID) rn
                     FROM stg_team_season_records) WHERE rn > 1);
  log_step('Remove duplicate team-season rows', SQL%ROWCOUNT);
  COMMIT;
END;
/

SELECT step_no, step_desc, rows_changed FROM stg_cleaning_log ORDER BY step_no;
SELECT 'stg_player_season_stats' tbl, COUNT(*) rows_after_cleaning FROM stg_player_season_stats
UNION ALL SELECT 'stg_team_season_records', COUNT(*) FROM stg_team_season_records;
-- Type conversion (text -> NUMBER) happens during the insert in 07_load_tables.sql.
-- Expected on the Kaggle file: most steps change 0 rows because the file is already tidy (profiling showed
-- no blanks, no duplicate player-seasons and 30 consistent team codes). Report the real counts you get.
