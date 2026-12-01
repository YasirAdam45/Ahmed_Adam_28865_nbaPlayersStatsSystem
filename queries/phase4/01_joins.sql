-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

-- Q1: Top 10 scoring seasons ever (5-table join)
SELECT * FROM (
  SELECT pl.player_name, se.season_year, t.team_name, pos.position_code, pss.points_per_game
  FROM   player_season_stats pss
  JOIN   players pl ON pl.player_id = pss.player_id
  JOIN   seasons se ON se.season_id = pss.season_id
  JOIN   teams t    ON t.team_id    = pss.team_id
  LEFT JOIN positions pos ON pos.position_id = pl.position_id
  ORDER  BY pss.points_per_game DESC, pl.player_name)
WHERE ROWNUM <= 10;

-- Q2: Champions with their division and conference
SELECT se.season_year, t.team_name, d.conference, d.division_name, ts.wins, ts.losses
FROM   team_season_stats ts
JOIN   teams t     ON t.team_id = ts.team_id
JOIN   seasons se  ON se.season_id = ts.season_id
LEFT JOIN divisions d ON d.division_id = t.division_id
WHERE  ts.won_championship = 1
ORDER  BY se.season_year;

-- Q3: Players and the team record in the same season (joins both stats tables)
SELECT pl.player_name, se.season_year, t.team_code, pss.points_per_game, ts.wins, ts.losses
FROM   player_season_stats pss
JOIN   players pl ON pl.player_id = pss.player_id
JOIN   seasons se ON se.season_id = pss.season_id
JOIN   teams t    ON t.team_id    = pss.team_id
JOIN   team_season_stats ts ON ts.team_id = pss.team_id AND ts.season_id = pss.season_id
WHERE  se.season_year = 2020 AND pss.all_star = 1
ORDER  BY pss.points_per_game DESC;
