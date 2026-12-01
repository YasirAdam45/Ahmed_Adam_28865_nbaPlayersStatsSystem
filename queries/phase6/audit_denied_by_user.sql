-- Name: Ahmed Adam | Student ID: 28865 | Group: <YOUR GROUP>
-- Project: NBA Players Stats System (Phase VI)
-- Denied attempts per user and reason.
SELECT db_user, reason, COUNT(*) AS denied_attempts
FROM rule_audit_log
WHERE result = 'DENIED'
GROUP BY db_user, reason
ORDER BY denied_attempts DESC;
