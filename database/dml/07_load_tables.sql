-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

SET SERVEROUTPUT ON
ALTER SESSION SET NLS_NUMERIC_CHARACTERS = '.,';

-- 1) DIVISIONS (parent)
INSERT INTO divisions (conference, division_name)
SELECT DISTINCT conference, division FROM stg_team_season_records ORDER BY 1, 2;

-- 2) POSITIONS (parent)
INSERT INTO positions (position_code, position_name)
SELECT code,
       CASE code WHEN 'PG' THEN 'Point Guard' WHEN 'SG' THEN 'Shooting Guard' WHEN 'SF' THEN 'Small Forward'
                 WHEN 'PF' THEN 'Power Forward' WHEN 'C' THEN 'Center' ELSE code END
FROM  (SELECT DISTINCT position AS code FROM stg_player_season_stats WHERE position IS NOT NULL)
ORDER BY 1;

-- 3) SEASONS (parent); era is the same for every row of a season
INSERT INTO seasons (season_year, era_name)
SELECT TO_NUMBER(season), MIN(era) FROM stg_team_season_records GROUP BY TO_NUMBER(season) ORDER BY 1;

-- 4) TEAMS (child of DIVISIONS)
INSERT INTO teams (team_code, team_name, division_id)
SELECT s.team_id, s.team_name, d.division_id
FROM  (SELECT team_id, MIN(team_name) AS team_name, MIN(conference) AS conference, MIN(division) AS division
       FROM stg_team_season_records GROUP BY team_id) s
JOIN  divisions d ON d.conference = s.conference AND d.division_name = s.division;

-- 5) PLAYERS (child of POSITIONS): one row per (raw player_id, player_name)
INSERT INTO players (source_player_code, player_name, position_id, is_legend)
SELECT s.player_id, s.player_name, ps.position_id, s.is_legend
FROM  (SELECT player_id, player_name, STATS_MODE(position) AS pos, MAX(TO_NUMBER(is_legend)) AS is_legend
       FROM stg_player_season_stats GROUP BY player_id, player_name) s
LEFT JOIN positions ps ON ps.position_code = s.pos;

-- 6) PLAYER_SEASON_STATS (child of PLAYERS, SEASONS, TEAMS)
INSERT INTO player_season_stats
  (player_id, season_id, team_id, age, games_played, minutes_per_game, points_per_game, assists_per_game,
   rebounds_per_game, steals_per_game, blocks_per_game, turnovers_per_game, fg_pct, fg3_pct, ft_pct,
   plus_minus, player_efficiency_rating, win_shares, box_plus_minus, vorp, salary_million_usd,
   mvp_award, all_star, all_nba, dpoy_award)
SELECT pl.player_id, se.season_id, t.team_id, TO_NUMBER(s.age), TO_NUMBER(s.games_played),
       TO_NUMBER(s.minutes_per_game), TO_NUMBER(s.points_per_game), TO_NUMBER(s.assists_per_game),
       TO_NUMBER(s.rebounds_per_game), TO_NUMBER(s.steals_per_game), TO_NUMBER(s.blocks_per_game),
       TO_NUMBER(s.turnovers_per_game), TO_NUMBER(s.fg_pct), TO_NUMBER(s.fg3_pct), TO_NUMBER(s.ft_pct),
       TO_NUMBER(s.plus_minus), TO_NUMBER(s.player_efficiency_rating), TO_NUMBER(s.win_shares),
       TO_NUMBER(s.box_plus_minus), TO_NUMBER(s.vorp), TO_NUMBER(s.salary_million_usd),
       NVL(TO_NUMBER(s.mvp_award),0), NVL(TO_NUMBER(s.all_star),0), NVL(TO_NUMBER(s.all_nba),0), NVL(TO_NUMBER(s.dpoy_award),0)
FROM   stg_player_season_stats s
JOIN   players pl ON pl.source_player_code = s.player_id AND pl.player_name = s.player_name
JOIN   seasons se ON se.season_year = TO_NUMBER(s.season)
JOIN   teams   t  ON t.team_code = s.team;

-- 7) TEAM_SEASON_STATS (child of TEAMS, SEASONS)
INSERT INTO team_season_stats
  (team_id, season_id, wins, losses, win_pct, made_playoffs, playoff_wins, won_championship, points_for,
   points_against, pace, offensive_rating, defensive_rating, net_rating, three_point_attempt_pct,
   true_shooting_pct, payroll_million_usd, home_attendance_avg)
SELECT t.team_id, se.season_id, TO_NUMBER(s.wins), TO_NUMBER(s.losses), TO_NUMBER(s.win_pct),
       NVL(TO_NUMBER(s.made_playoffs),0), NVL(TO_NUMBER(s.playoff_wins),0), NVL(TO_NUMBER(s.won_championship),0),
       TO_NUMBER(s.points_for), TO_NUMBER(s.points_against), TO_NUMBER(s.pace), TO_NUMBER(s.offensive_rating),
       TO_NUMBER(s.defensive_rating), TO_NUMBER(s.net_rating), TO_NUMBER(s.three_point_attempt_pct),
       TO_NUMBER(s.true_shooting_pct), TO_NUMBER(s.payroll_million_usd), TO_NUMBER(s.home_attendance_avg)
FROM   stg_team_season_records s
JOIN   teams   t  ON t.team_code = s.team_id
JOIN   seasons se ON se.season_year = TO_NUMBER(s.season);

COMMIT;
EXEC DBMS_STATS.GATHER_SCHEMA_STATS(USER);

SELECT 'divisions' tbl, COUNT(*) n FROM divisions UNION ALL SELECT 'positions', COUNT(*) FROM positions
UNION ALL SELECT 'seasons', COUNT(*) FROM seasons UNION ALL SELECT 'teams', COUNT(*) FROM teams
UNION ALL SELECT 'players', COUNT(*) FROM players UNION ALL SELECT 'player_season_stats', COUNT(*) FROM player_season_stats
UNION ALL SELECT 'team_season_stats', COUNT(*) FROM team_season_stats;
-- Expected: 6, 5, 47, 30, 8045, 50785, 1410
