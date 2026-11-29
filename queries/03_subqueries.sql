-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

-- Q1: Players who scored more than the league average in 2020 (scalar subquery)
SELECT pl.player_name, pss.points_per_game
FROM   player_season_stats pss
JOIN   players pl ON pl.player_id = pss.player_id
WHERE  pss.season_id = (SELECT season_id FROM seasons WHERE season_year = 2020)
AND    pss.points_per_game > (SELECT AVG(p2.points_per_game) FROM player_season_stats p2 WHERE p2.season_id = pss.season_id)
ORDER  BY pss.points_per_game DESC;

-- Q2: Teams that have won at least one championship (IN subquery)
SELECT team_code, team_name FROM teams
WHERE  team_id IN (SELECT team_id FROM team_season_stats WHERE won_championship = 1)
ORDER  BY team_name;

-- Q3: Teams that never made the playoffs (NOT EXISTS)
SELECT t.team_name FROM teams t
WHERE  NOT EXISTS (SELECT 1 FROM team_season_stats ts WHERE ts.team_id = t.team_id AND ts.made_playoffs = 1);

-- Q4: Best scorer of every season (correlated subquery)
SELECT se.season_year, pl.player_name, pss.points_per_game
FROM   player_season_stats pss
JOIN   players pl ON pl.player_id = pss.player_id
JOIN   seasons se ON se.season_id = pss.season_id
WHERE  pss.points_per_game = (SELECT MAX(p2.points_per_game) FROM player_season_stats p2 WHERE p2.season_id = pss.season_id)
ORDER  BY se.season_year;
