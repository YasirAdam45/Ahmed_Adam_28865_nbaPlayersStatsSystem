-- SQL*Loader control file for player_season_stats.csv
OPTIONS (SKIP=1, ERRORS=100)
LOAD DATA
INFILE 'player_season_stats.csv'
APPEND
INTO TABLE stg_player_season_stats
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
TRAILING NULLCOLS
(
  player_id,
  player_name,
  season,
  age,
  team,
  position,
  games_played,
  minutes_per_game,
  points_per_game,
  assists_per_game,
  rebounds_per_game,
  steals_per_game,
  blocks_per_game,
  turnovers_per_game,
  fg_pct,
  fg3_pct,
  ft_pct,
  plus_minus,
  player_efficiency_rating,
  win_shares,
  box_plus_minus,
  vorp,
  salary_million_usd,
  mvp_award,
  all_star,
  all_nba,
  dpoy_award,
  is_legend
)
