-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 


SELECT log_id, db_user, TO_CHAR(attempt_time, 'YYYY-MM-DD HH24:MI:SS') AS attempt_time,
       table_name, operation, result, reason
FROM rule_audit_log
ORDER BY log_id;

SELECT result, COUNT(*) AS attempts FROM rule_audit_log GROUP BY result;
