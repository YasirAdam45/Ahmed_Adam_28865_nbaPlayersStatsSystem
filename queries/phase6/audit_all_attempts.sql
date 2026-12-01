-- Name: Ahmed Adam | Student ID: 28865 | Group: <YOUR GROUP>
-- Project: NBA Players Stats System (Phase VI)
-- All attempts, newest first.
SELECT log_id, db_user, TO_CHAR(attempt_time,'YYYY-MM-DD HH24:MI:SS') AS attempt_time,
       table_name, operation, result, reason
FROM rule_audit_log
ORDER BY attempt_time DESC;
