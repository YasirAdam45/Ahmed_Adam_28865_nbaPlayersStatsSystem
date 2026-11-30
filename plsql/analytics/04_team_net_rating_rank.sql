-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- BUSINESS QUESTION: How did teams rank by net rating in each season (ties share a rank)?
-- DECISION: front offices benchmark against the best-rated teams.
SELECT se.season_year, t.team_name, ts.net_rating,
       DENSE_RANK() OVER (PARTITION BY se.season_year ORDER BY ts.net_rating DESC) AS net_rtg_rank
FROM   team_season_stats ts
JOIN   teams t    ON t.team_id    = ts.team_id
JOIN   seasons se ON se.season_id = ts.season_id
ORDER  BY se.season_year DESC, net_rtg_rank;
