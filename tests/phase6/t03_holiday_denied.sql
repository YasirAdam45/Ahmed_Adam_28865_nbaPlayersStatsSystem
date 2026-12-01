-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 


EXEC rule_clock_pkg.set_test_date(DATE '2027-01-02');
SELECT check_day_type AS day_type FROM dual;      -- expect HOLIDAY

INSERT INTO players (source_player_code, player_name, position_id, is_legend, created_at)
VALUES ('P99999', 'Test Player', 1, 0, SYSTIMESTAMP);
-- expect ORA-20902

-- Year-end check for report question 1: December -> January
EXEC rule_clock_pkg.set_test_date(DATE '2026-12-15');
SELECT holiday_date, holiday_name FROM vw_upcoming_holidays;
-- expect 2027-01-01 and 2027-01-02

EXEC rule_clock_pkg.clear_test_date;
