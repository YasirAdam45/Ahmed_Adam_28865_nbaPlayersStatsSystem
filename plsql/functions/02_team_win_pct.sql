-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- CALCULATION function. Win % = wins / (wins + losses).
CREATE OR REPLACE FUNCTION team_win_pct (
  p_wins   IN NUMBER,
  p_losses IN NUMBER
) RETURN NUMBER DETERMINISTIC
IS
BEGIN
  IF p_wins IS NULL OR p_losses IS NULL THEN
    RETURN NULL;
  END IF;
  IF p_wins < 0 OR p_losses < 0 THEN
    RAISE_APPLICATION_ERROR(-20010, 'team_win_pct: wins/losses cannot be negative.');
  END IF;
  RETURN ROUND(p_wins / (p_wins + p_losses), 3);
EXCEPTION
  WHEN ZERO_DIVIDE THEN
    RETURN NULL;                          -- team has played no games
END team_win_pct;
/
SHOW ERRORS
