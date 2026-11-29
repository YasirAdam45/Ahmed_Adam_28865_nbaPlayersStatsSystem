-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 220
-- Run after the data is loaded. Every test is rolled back at the end.

BEGIN
  INSERT INTO positions (position_id, position_code, position_name) SELECT position_id, 'ZZ', 'Duplicate id' FROM positions WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('1 PRIMARY KEY (duplicate id): NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('1 PRIMARY KEY (duplicate id): rejected -> ' || SQLERRM);
END;
/

BEGIN
  INSERT INTO teams (team_code, team_name, division_id) VALUES ('XXX', 'Bad Team', 999999);
  DBMS_OUTPUT.PUT_LINE('2 FOREIGN KEY (division 999999 does not exist): NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('2 FOREIGN KEY (division 999999 does not exist): rejected -> ' || SQLERRM);
END;
/

BEGIN
  INSERT INTO players (source_player_code, player_name) VALUES ('TEST01', NULL);
  DBMS_OUTPUT.PUT_LINE('3 NOT NULL (player without a name): NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('3 NOT NULL (player without a name): rejected -> ' || SQLERRM);
END;
/

BEGIN
  INSERT INTO teams (team_code, team_name) VALUES ('ATL', 'Another Atlanta');
  DBMS_OUTPUT.PUT_LINE('4 UNIQUE (team_code ATL already exists): NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('4 UNIQUE (team_code ATL already exists): rejected -> ' || SQLERRM);
END;
/

-- Test setup: a private test team and player so the CHECK tests cannot collide with real rows
INSERT INTO teams (team_code, team_name) VALUES ('TS3', 'Check Test Team');
INSERT INTO players (source_player_code, player_name) VALUES ('TEST03', 'Check Test Player');

BEGIN
  INSERT INTO player_season_stats (player_id, season_id, team_id, age, games_played) SELECT (SELECT player_id FROM players WHERE source_player_code='TEST03'), (SELECT MIN(season_id) FROM seasons), (SELECT team_id FROM teams WHERE team_code='TS3'), 25, 95 FROM dual;
  DBMS_OUTPUT.PUT_LINE('5a CHECK (games_played = 95, max is 82): NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('5a CHECK (games_played = 95, max is 82): rejected -> ' || SQLERRM);
END;
/

BEGIN
  INSERT INTO player_season_stats (player_id, season_id, team_id, age, games_played, fg_pct) SELECT (SELECT player_id FROM players WHERE source_player_code='TEST03'), (SELECT MIN(season_id) FROM seasons), (SELECT team_id FROM teams WHERE team_code='TS3'), 25, 40, 1.4 FROM dual;
  DBMS_OUTPUT.PUT_LINE('5b CHECK (fg_pct = 1.4, max is 1): NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('5b CHECK (fg_pct = 1.4, max is 1): rejected -> ' || SQLERRM);
END;
/

BEGIN
  INSERT INTO team_season_stats (team_id, season_id, wins, losses, win_pct) SELECT (SELECT team_id FROM teams WHERE team_code='TS3'), (SELECT MIN(season_id) FROM seasons), 50, 40, 0.5 FROM dual;
  DBMS_OUTPUT.PUT_LINE('5c CHECK (wins + losses = 90, max is 82): NOT rejected (problem!)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('5c CHECK (wins + losses = 90, max is 82): rejected -> ' || SQLERRM);
END;
/

-- 6 DEFAULT: is_active and is_legend are not supplied, Oracle fills them
INSERT INTO teams (team_code, team_name) VALUES ('TS2', 'Default Test Team');
INSERT INTO players (source_player_code, player_name) VALUES ('TEST02', 'Default Test Player');
SELECT team_code, is_active FROM teams WHERE team_code = 'TS2';
SELECT player_name, is_legend, created_at FROM players WHERE source_player_code = 'TEST02';
ROLLBACK;

-- Status of every constraint (name, type, table, status, validated)
-- type: P = primary key, R = foreign key, U = unique, C = check / not null
COLUMN constraint_name FORMAT A50
COLUMN table_name FORMAT A22
SELECT constraint_name, constraint_type, table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('DIVISIONS','POSITIONS','SEASONS','TEAMS','PLAYERS','PLAYER_SEASON_STATS','TEAM_SEASON_STATS','STAT_AUDIT_LOG')
ORDER  BY table_name, constraint_type, constraint_name;

SELECT status, validated, COUNT(*) AS n FROM user_constraints
WHERE  table_name IN ('DIVISIONS','POSITIONS','SEASONS','TEAMS','PLAYERS','PLAYER_SEASON_STATS','TEAM_SEASON_STATS','STAT_AUDIT_LOG')
GROUP  BY status, validated;   -- expect only ENABLED / VALIDATED
