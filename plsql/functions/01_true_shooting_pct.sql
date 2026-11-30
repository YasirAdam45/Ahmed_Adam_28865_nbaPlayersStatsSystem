-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System
-- ==========================================================
-- CALCULATION function. TS% = PTS / (2 * (FGA + 0.44 * FTA)).
CREATE OR REPLACE FUNCTION true_shooting_pct (
  p_points IN NUMBER,
  p_fga    IN NUMBER,
  p_fta    IN NUMBER
) RETURN NUMBER DETERMINISTIC
IS
  v_den NUMBER;
BEGIN
  IF p_points IS NULL OR p_fga IS NULL OR p_fta IS NULL THEN
    RETURN NULL;
  END IF;
  IF p_points < 0 OR p_fga < 0 OR p_fta < 0 THEN
    RAISE_APPLICATION_ERROR(-20010, 'true_shooting_pct: negative inputs are not allowed.');
  END IF;
  v_den := 2 * (p_fga + 0.44 * p_fta);
  RETURN ROUND(p_points / v_den, 3);
EXCEPTION
  WHEN ZERO_DIVIDE THEN
    RETURN NULL;                          -- no shots taken: TS% undefined
  WHEN VALUE_ERROR THEN
    RAISE_APPLICATION_ERROR(-20011, 'true_shooting_pct: invalid numeric input.');
END true_shooting_pct;
/
SHOW ERRORS
