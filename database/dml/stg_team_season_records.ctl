-- SQL*Loader control file for team_season_records.csv
OPTIONS (SKIP=1, ERRORS=100)
LOAD DATA
INFILE 'team_season_records.csv'
APPEND
INTO TABLE stg_team_season_records
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  season,
  team_id,
  team_name,
  conference,
  division,
  era,
  wins,
  losses,
  win_pct,
  made_playoffs,
  playoff_wins,
  won_championship,
  points_for,
  points_against,
  pace,
  offensive_rating,
  defensive_rating,
  net_rating,
  three_point_attempt_pct,
  true_shooting_pct,
  payroll_million_usd,
  home_attendance_avg
)
