-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

CREATE OR REPLACE PROCEDURE log_attempt (
  p_table_name IN VARCHAR2,
  p_operation  IN VARCHAR2,
  p_result     IN VARCHAR2,
  p_reason     IN VARCHAR2 DEFAULT NULL
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO rule_audit_log (db_user, table_name, operation, result, reason)
  VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'),
          UPPER(p_table_name), UPPER(p_operation), UPPER(p_result), p_reason);
  COMMIT;                      -- commits only this autonomous insert
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;                  -- fail closed: if the log cannot be written, the change is not allowed
    RAISE;
END log_attempt;
/

SHOW ERRORS
