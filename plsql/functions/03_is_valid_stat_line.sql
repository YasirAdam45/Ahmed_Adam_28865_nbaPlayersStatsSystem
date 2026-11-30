-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- VALIDATION function. Returns 'Y' or 'N' (usable in SQL, unlike BOOLEAN).
CREATE OR REPLACE FUNCTION is_valid_stat_line (
  p_games  IN NUMBER,
  p_mpg    IN NUMBER,
  p_ppg    IN NUMBER,
  p_fg_pct IN NUMBER
) RETURN VARCHAR2
IS
  v_max_games NUMBER;
  v_max_mpg   NUMBER;
BEGIN
  BEGIN
    SELECT TO_NUMBER(config_value) INTO v_max_games FROM app_config WHERE config_key = 'MAX_GAMES';
  EXCEPTION WHEN NO_DATA_FOUND THEN v_max_games := 82;
  END;
  BEGIN
    SELECT TO_NUMBER(config_value) INTO v_max_mpg FROM app_config WHERE config_key = 'MAX_MPG';
  EXCEPTION WHEN NO_DATA_FOUND THEN v_max_mpg := 48;
  END;

  IF p_games IS NULL OR p_games < 0 OR p_games > v_max_games THEN RETURN 'N'; END IF;
  IF p_mpg   IS NOT NULL AND (p_mpg < 0 OR p_mpg > v_max_mpg)  THEN RETURN 'N'; END IF;
  IF p_ppg   IS NOT NULL AND p_ppg < 0                         THEN RETURN 'N'; END IF;
  IF p_fg_pct IS NOT NULL AND (p_fg_pct < 0 OR p_fg_pct > 1)   THEN RETURN 'N'; END IF;
  RETURN 'Y';
EXCEPTION
  WHEN VALUE_ERROR THEN
    RETURN 'N';
END is_valid_stat_line;
/
SHOW ERRORS
