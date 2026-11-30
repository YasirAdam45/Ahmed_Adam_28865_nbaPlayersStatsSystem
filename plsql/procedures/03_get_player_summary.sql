-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- Career summary using OUT parameters.
CREATE OR REPLACE PROCEDURE get_player_summary (
  p_player_id  IN  players.player_id%TYPE,
  p_name       OUT players.player_name%TYPE,
  p_seasons    OUT NUMBER,
  p_career_ppg OUT NUMBER,
  p_peak_ppg   OUT NUMBER,
  p_career_ws  OUT NUMBER
)
IS
BEGIN
  SELECT p.player_name,
         COUNT(DISTINCT s.season_id),
         ROUND(AVG(s.points_per_game), 1),
         MAX(s.points_per_game),
         ROUND(SUM(s.win_shares), 1)
  INTO   p_name, p_seasons, p_career_ppg, p_peak_ppg, p_career_ws
  FROM   players p
  LEFT JOIN player_season_stats s ON s.player_id = p.player_id
  WHERE  p.player_id = p_player_id
  GROUP BY p.player_name;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Unknown player id ' || p_player_id);
END get_player_summary;
/
SHOW ERRORS
