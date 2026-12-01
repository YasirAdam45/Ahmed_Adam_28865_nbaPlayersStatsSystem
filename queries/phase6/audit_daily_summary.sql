-- Name: Ahmed Adam | Student ID: 28865 | Group: <YOUR GROUP>
-- Project: NBA Players Stats System (Phase VI)
-- Allowed vs denied per user per day (uses the summary view).
SELECT attempt_day, db_user, SUM(allowed_count) AS allowed, SUM(denied_count) AS denied
FROM vw_rule_audit_summary
GROUP BY attempt_day, db_user
ORDER BY attempt_day DESC, db_user;
