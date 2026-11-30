-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- BUSINESS QUESTION: How far above/below the league average is each player's scoring that season?
-- DECISION: normalises across eras so players from 1985 and 2024 can be compared fairly.
SELECT se.season_year, p.player_name, s.points_per_game,
       ROUND(AVG(s.points_per_game) OVER (PARTITION BY se.season_year), 2) AS league_avg_ppg,
       ROUND(s.points_per_game - AVG(s.points_per_game) OVER (PARTITION BY se.season_year), 2) AS diff_vs_avg
FROM   player_season_stats s
JOIN   players p  ON p.player_id  = s.player_id
JOIN   seasons se ON se.season_id = s.season_id
WHERE  s.games_played >= 58
ORDER  BY se.season_year DESC, diff_vs_avg DESC;
