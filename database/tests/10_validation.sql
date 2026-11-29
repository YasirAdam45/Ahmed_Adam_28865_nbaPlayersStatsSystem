-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

SET LINESIZE 200
SET PAGESIZE 100
COLUMN check_name FORMAT A55

-- 1. Staging vs table row counts
SELECT 'player rows: staging vs player_season_stats' AS check_name,
       (SELECT COUNT(*) FROM stg_player_season_stats) AS staging_rows,
       (SELECT COUNT(*) FROM player_season_stats)     AS table_rows,
       (SELECT COUNT(*) FROM stg_player_season_stats) - (SELECT COUNT(*) FROM player_season_stats) AS difference
FROM dual
UNION ALL
SELECT 'team rows: staging vs team_season_stats',
       (SELECT COUNT(*) FROM stg_team_season_records), (SELECT COUNT(*) FROM team_season_stats),
       (SELECT COUNT(*) FROM stg_team_season_records) - (SELECT COUNT(*) FROM team_season_stats) FROM dual
UNION ALL
SELECT 'distinct players: staging vs players',
       (SELECT COUNT(*) FROM (SELECT DISTINCT player_id, player_name FROM stg_player_season_stats)),
       (SELECT COUNT(*) FROM players),
       (SELECT COUNT(*) FROM (SELECT DISTINCT player_id, player_name FROM stg_player_season_stats)) - (SELECT COUNT(*) FROM players) FROM dual
UNION ALL
SELECT 'distinct teams: staging vs teams',
       (SELECT COUNT(DISTINCT team_id) FROM stg_team_season_records), (SELECT COUNT(*) FROM teams),
       (SELECT COUNT(DISTINCT team_id) FROM stg_team_season_records) - (SELECT COUNT(*) FROM teams) FROM dual;
-- Explanation to write: staging has one row per CSV line; players is a distinct list (many lines per player),
-- so a difference there is expected. Lines vs player_season_stats must be 0 unless the cleaning step removed rows
-- (see stg_cleaning_log), and cleaned rows are already out of staging, so the difference should be 0.

-- 2. Row counts of every table (main tables should hold 100-500+ rows)
SELECT 'divisions' tbl, COUNT(*) n FROM divisions UNION ALL SELECT 'positions', COUNT(*) FROM positions
UNION ALL SELECT 'seasons', COUNT(*) FROM seasons UNION ALL SELECT 'teams', COUNT(*) FROM teams
UNION ALL SELECT 'players', COUNT(*) FROM players UNION ALL SELECT 'player_season_stats', COUNT(*) FROM player_season_stats
UNION ALL SELECT 'team_season_stats', COUNT(*) FROM team_season_stats UNION ALL SELECT 'stat_audit_log', COUNT(*) FROM stat_audit_log;

-- 3. Orphan checks (every result must be 0)
SELECT 'stats without player' AS check_name, COUNT(*) AS orphans FROM player_season_stats s LEFT JOIN players p ON p.player_id = s.player_id WHERE p.player_id IS NULL
UNION ALL SELECT 'stats without season', COUNT(*) FROM player_season_stats s LEFT JOIN seasons x ON x.season_id = s.season_id WHERE x.season_id IS NULL
UNION ALL SELECT 'stats without team', COUNT(*) FROM player_season_stats s LEFT JOIN teams t ON t.team_id = s.team_id WHERE t.team_id IS NULL
UNION ALL SELECT 'team records without team', COUNT(*) FROM team_season_stats s LEFT JOIN teams t ON t.team_id = s.team_id WHERE t.team_id IS NULL
UNION ALL SELECT 'team records without season', COUNT(*) FROM team_season_stats s LEFT JOIN seasons x ON x.season_id = s.season_id WHERE x.season_id IS NULL
UNION ALL SELECT 'teams without division', COUNT(*) FROM teams WHERE division_id IS NULL
UNION ALL SELECT 'players without position', COUNT(*) FROM players WHERE position_id IS NULL;

-- 4. Constraints still ENABLED and VALIDATED (expect only one row: ENABLED / VALIDATED)
SELECT status, validated, COUNT(*) AS n
FROM   user_constraints
WHERE  table_name IN ('DIVISIONS','POSITIONS','SEASONS','TEAMS','PLAYERS','PLAYER_SEASON_STATS','TEAM_SEASON_STATS','STAT_AUDIT_LOG')
GROUP  BY status, validated;

-- 5. Cleaning log
SELECT step_no, step_desc, rows_changed FROM stg_cleaning_log ORDER BY step_no;
