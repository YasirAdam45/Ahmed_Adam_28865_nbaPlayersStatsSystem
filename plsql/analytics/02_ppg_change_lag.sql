-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- BUSINESS QUESTION: How did each player's scoring change versus the previous season?
-- DECISION: a big drop may signal injury/decline (contract risk); a big jump signals a breakout.
SELECT p.player_name, se.season_year, s.points_per_game,
       LAG(s.points_per_game) OVER (PARTITION BY s.player_id ORDER BY se.season_year) AS prev_ppg,
       ROUND(s.points_per_game -
             LAG(s.points_per_game) OVER (PARTITION BY s.player_id ORDER BY se.season_year), 1) AS ppg_change
FROM   player_season_stats s
JOIN   players p  ON p.player_id  = s.player_id
JOIN   seasons se ON se.season_id = s.season_id
ORDER  BY p.player_name, se.season_year;
