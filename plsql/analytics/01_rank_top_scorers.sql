-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- BUSINESS QUESTION: Who were the top 10 scorers each season?
-- DECISION: scouts shortlist consistently top-ranked players.
SELECT * FROM (
  SELECT se.season_year, p.player_name, s.points_per_game,
         RANK() OVER (PARTITION BY se.season_year ORDER BY s.points_per_game DESC) AS scoring_rank
  FROM   player_season_stats s
  JOIN   players p  ON p.player_id  = s.player_id
  JOIN   seasons se ON se.season_id = s.season_id
  WHERE  s.games_played >= 58
) WHERE scoring_rank <= 10
ORDER BY season_year DESC, scoring_rank;
