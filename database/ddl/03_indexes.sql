-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

-- FK indexes
CREATE INDEX idx_teams_division_id           ON teams (division_id)                TABLESPACE nba_idx;  -- joins/deletes on divisions
CREATE INDEX idx_players_position_id         ON players (position_id)              TABLESPACE nba_idx;  -- joins/deletes on positions
CREATE INDEX idx_player_season_stats_team_id ON player_season_stats (team_id)      TABLESPACE nba_idx;  -- "all players of a team"
CREATE INDEX idx_team_season_stats_season_id ON team_season_stats (season_id)      TABLESPACE nba_idx;  -- "all teams in a season"

-- COMPOSITE index: most queries filter by season and then team (league leaders, roster per season)
CREATE INDEX idx_player_season_stats_season_team
  ON player_season_stats (season_id, team_id) TABLESPACE nba_idx;

-- Search/sort columns
CREATE INDEX idx_player_season_stats_ppg ON player_season_stats (points_per_game DESC) TABLESPACE nba_idx;  -- scoring leaders (ORDER BY)

-- UNIQUE indexes already exist through the UNIQUE constraints (uq_*), created in 02_constraints.sql
-- in the index tablespace, so no extra unique index is needed.

-- FUNCTION-BASED index: case-insensitive player search in the Streamlit app
CREATE INDEX idx_players_upper_name ON players (UPPER(player_name)) TABLESPACE nba_idx;

-- ---------------------------------------------------------------
-- EXECUTION PLAN: BEFORE and AFTER (run AFTER the data is loaded)
-- ---------------------------------------------------------------
SET LINESIZE 200
SET PAGESIZE 100
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

-- BEFORE: drop the function-based index and show the plan (expect TABLE ACCESS FULL on PLAYERS)
DROP INDEX idx_players_upper_name;
EXPLAIN PLAN FOR SELECT * FROM players WHERE UPPER(player_name) = 'LEBRON JAMES';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- AFTER: recreate it and show the plan again (expect INDEX RANGE SCAN idx_players_upper_name)
CREATE INDEX idx_players_upper_name ON players (UPPER(player_name)) TABLESPACE nba_idx;
EXEC DBMS_STATS.GATHER_TABLE_STATS(USER,'PLAYERS');
EXPLAIN PLAN FOR SELECT * FROM players WHERE UPPER(player_name) = 'LEBRON JAMES';
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY);

-- Confirm the indexes are in the index tablespace
SELECT index_name, table_name, uniqueness, tablespace_name
FROM   user_indexes
WHERE  table_name IN ('DIVISIONS','POSITIONS','SEASONS','TEAMS','PLAYERS','PLAYER_SEASON_STATS','TEAM_SEASON_STATS','STAT_AUDIT_LOG')
ORDER  BY table_name, index_name;
