-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- BUSINESS QUESTION: How does a player's career win-shares accumulate season by season?
-- DECISION: compare career trajectories for Hall-of-Fame / contract evaluation.
SELECT p.player_name, se.season_year, s.win_shares,
       ROUND(SUM(s.win_shares) OVER (PARTITION BY s.player_id ORDER BY se.season_year
                                     ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW), 1) AS running_career_ws
FROM   player_season_stats s
JOIN   players p  ON p.player_id  = s.player_id
JOIN   seasons se ON se.season_id = s.season_id
ORDER  BY p.player_name, se.season_year;
