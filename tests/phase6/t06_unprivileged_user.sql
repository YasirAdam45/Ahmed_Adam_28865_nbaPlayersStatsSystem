-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

-- A. NBA_INTRUDER (CREATE SESSION only)
CONNECT nba_intruder/ChangeMe_intruder1@localhost:1521/b_28865_ahmed_nba_db
SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

SELECT * FROM ahmed_admin.players;                    -- expect ORA-00942
INSERT INTO ahmed_admin.players (source_player_code, player_name, position_id, is_legend, created_at)
VALUES ('P99998', 'Intruder', 1, 0, SYSTIMESTAMP);    -- expect ORA-00942
SELECT * FROM ahmed_admin.rule_audit_log;             -- expect ORA-00942
BEGIN
  ahmed_admin.nba_players_pkg.add_player_season_stat(NULL);   -- expect PLS-00201
END;
/

-- B. NBA_VIEWER (read-only)
CONNECT nba_viewer/ChangeMe_viewer1@localhost:1521/b_28865_ahmed_nba_db
SELECT SYS_CONTEXT('USERENV','SESSION_USER') AS db_user,
       SYS_CONTEXT('USERENV','CON_NAME') AS pdb FROM dual;

SELECT COUNT(*) FROM ahmed_admin.vw_season_scoring_summary;   -- works
INSERT INTO ahmed_admin.players (source_player_code, player_name, position_id, is_legend, created_at)
VALUES ('P99998', 'Viewer', 1, 0, SYSTIMESTAMP);      -- expect ORA-00942