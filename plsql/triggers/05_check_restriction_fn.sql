-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

CREATE OR REPLACE FUNCTION check_day_type (p_date IN DATE DEFAULT NULL)
  RETURN VARCHAR2
IS
  v_ref     DATE := TRUNC(rule_clock_pkg.get_today);   -- reference "today"
  v_day     DATE := TRUNC(NVL(p_date, rule_clock_pkg.get_today));
  v_win_beg DATE := TRUNC(v_ref, 'MM');
  v_win_end DATE := LAST_DAY(ADD_MONTHS(v_ref, 1));     -- last day of upcoming month
  v_count   NUMBER;
  v_dy      VARCHAR2(3);
BEGIN
  SELECT COUNT(*) INTO v_count
  FROM holidays
  WHERE holiday_date = v_day
    AND holiday_date BETWEEN v_win_beg AND v_win_end;

  IF v_count > 0 THEN
    RETURN 'HOLIDAY';
  END IF;

  -- NLS-independent day name
  v_dy := TO_CHAR(v_day, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
  IF v_dy IN ('MON','TUE','WED','THU','FRI') THEN
    RETURN 'WEEKDAY';
  END IF;
  RETURN 'WEEKEND';
END check_day_type;
/

-- Shared by the simple triggers: deny (and log) or allow (and log).
CREATE OR REPLACE PROCEDURE enforce_change_rule (
  p_table_name IN VARCHAR2,
  p_operation  IN VARCHAR2
) IS
  v_day_type VARCHAR2(10) := check_day_type;
BEGIN
  IF v_day_type = 'HOLIDAY' THEN
    log_attempt(p_table_name, p_operation, 'DENIED', 'HOLIDAY');
    RAISE_APPLICATION_ERROR(-20902,
      p_operation || ' on ' || p_table_name || ' is not allowed on a public holiday.');
  ELSIF v_day_type = 'WEEKDAY' THEN
    log_attempt(p_table_name, p_operation, 'DENIED', 'WEEKDAY');
    RAISE_APPLICATION_ERROR(-20901,
      p_operation || ' on ' || p_table_name ||
      ' is not allowed on weekdays (Monday to Friday). Please try again on a weekend.');
  END IF;
  log_attempt(p_table_name, p_operation, 'ALLOWED', 'WEEKEND');
END enforce_change_rule;
/

-- Upcoming-month holidays, for the report (Question 1).
CREATE OR REPLACE VIEW vw_upcoming_holidays AS
SELECT holiday_date, holiday_name
FROM holidays
WHERE holiday_date BETWEEN TRUNC(ADD_MONTHS(rule_clock_pkg.get_today, 1), 'MM')
                       AND LAST_DAY(ADD_MONTHS(rule_clock_pkg.get_today, 1));

SHOW ERRORS
