-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B

CREATE TABLE stg_player_season_stats (
  player_id                 VARCHAR2(100),
  player_name               VARCHAR2(100),
  season                    VARCHAR2(100),
  age                       VARCHAR2(100),
  team                      VARCHAR2(100),
  position                  VARCHAR2(100),
  games_played              VARCHAR2(100),
  minutes_per_game          VARCHAR2(100),
  points_per_game           VARCHAR2(100),
  assists_per_game          VARCHAR2(100),
  rebounds_per_game         VARCHAR2(100),
  steals_per_game           VARCHAR2(100),
  blocks_per_game           VARCHAR2(100),
  turnovers_per_game        VARCHAR2(100),
  fg_pct                    VARCHAR2(100),
  fg3_pct                   VARCHAR2(100),
  ft_pct                    VARCHAR2(100),
  plus_minus                VARCHAR2(100),
  player_efficiency_rating  VARCHAR2(100),
  win_shares                VARCHAR2(100),
  box_plus_minus            VARCHAR2(100),
  vorp                      VARCHAR2(100),
  salary_million_usd        VARCHAR2(100),
  mvp_award                 VARCHAR2(100),
  all_star                  VARCHAR2(100),
  all_nba                   VARCHAR2(100),
  dpoy_award                VARCHAR2(100),
  is_legend                 VARCHAR2(100)
) TABLESPACE nba_data;

CREATE TABLE stg_team_season_records (
  season                    VARCHAR2(100),
  team_id                   VARCHAR2(100),
  team_name                 VARCHAR2(100),
  conference                VARCHAR2(100),
  division                  VARCHAR2(100),
  era                       VARCHAR2(100),
  wins                      VARCHAR2(100),
  losses                    VARCHAR2(100),
  win_pct                   VARCHAR2(100),
  made_playoffs             VARCHAR2(100),
  playoff_wins              VARCHAR2(100),
  won_championship          VARCHAR2(100),
  points_for                VARCHAR2(100),
  points_against            VARCHAR2(100),
  pace                      VARCHAR2(100),
  offensive_rating          VARCHAR2(100),
  defensive_rating          VARCHAR2(100),
  net_rating                VARCHAR2(100),
  three_point_attempt_pct   VARCHAR2(100),
  true_shooting_pct         VARCHAR2(100),
  payroll_million_usd       VARCHAR2(100),
  home_attendance_avg       VARCHAR2(100)
) TABLESPACE nba_data;

-- Cleaning log (used by 06_clean.sql)
CREATE TABLE stg_cleaning_log (
  step_no       NUMBER(3),
  step_desc     VARCHAR2(200),
  rows_changed  NUMBER(10),
  logged_at     TIMESTAMP DEFAULT SYSTIMESTAMP
) TABLESPACE nba_data;


-- Check the load (expected: 50785 and 1410)
SELECT 'stg_player_season_stats' AS tbl, COUNT(*) AS rows_loaded FROM stg_player_season_stats
UNION ALL
SELECT 'stg_team_season_records', COUNT(*) FROM stg_team_season_records;

SELECT * FROM stg_player_season_stats WHERE ROWNUM <= 5;
