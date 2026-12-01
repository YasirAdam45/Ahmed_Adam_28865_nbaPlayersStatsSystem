-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

CREATE OR REPLACE PACKAGE rule_clock_pkg AS
  FUNCTION  get_today RETURN DATE;
  PROCEDURE set_test_date (p_date IN DATE);
  PROCEDURE clear_test_date;
END rule_clock_pkg;
/

CREATE OR REPLACE PACKAGE BODY rule_clock_pkg AS
  g_test_date DATE;   -- NULL means "use the real clock"

  FUNCTION get_today RETURN DATE IS
  BEGIN
    RETURN NVL(g_test_date, SYSDATE);
  END get_today;

  PROCEDURE set_test_date (p_date IN DATE) IS
  BEGIN
    g_test_date := p_date;
  END set_test_date;

  PROCEDURE clear_test_date IS
  BEGIN
    g_test_date := NULL;
  END clear_test_date;
END rule_clock_pkg;
/

SHOW ERRORS
