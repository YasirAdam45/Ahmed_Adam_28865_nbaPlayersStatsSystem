-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

CREATE OR REPLACE TRIGGER trg_players_restriction
BEFORE INSERT OR UPDATE OR DELETE ON players
DECLARE
  v_op VARCHAR2(10);
BEGIN
  v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  enforce_change_rule('PLAYERS', v_op);
END trg_players_restriction;
/

CREATE OR REPLACE TRIGGER trg_team_stats_restriction
BEFORE INSERT OR UPDATE OR DELETE ON team_season_stats
DECLARE
  v_op VARCHAR2(10);
BEGIN
  v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  enforce_change_rule('TEAM_SEASON_STATS', v_op);
END trg_team_stats_restriction;
/

SHOW ERRORS
