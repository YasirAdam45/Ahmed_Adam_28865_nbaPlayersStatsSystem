-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

CREATE TABLE rule_audit_log (
  log_id       NUMBER GENERATED ALWAYS AS IDENTITY,
  db_user      VARCHAR2(128) NOT NULL,
  attempt_time TIMESTAMP DEFAULT SYSTIMESTAMP NOT NULL,
  table_name   VARCHAR2(128) NOT NULL,
  operation    VARCHAR2(10)  NOT NULL,
  result       VARCHAR2(7)   NOT NULL,
  reason       VARCHAR2(200),
  CONSTRAINT pk_rule_audit_log PRIMARY KEY (log_id),
  CONSTRAINT ck_rule_audit_log_operation CHECK (operation IN ('INSERT','UPDATE','DELETE')),
  CONSTRAINT ck_rule_audit_log_result CHECK (result IN ('ALLOWED','DENIED'))
);

CREATE INDEX idx_rule_audit_log_db_user ON rule_audit_log (db_user);
CREATE INDEX idx_rule_audit_log_attempt_time ON rule_audit_log (attempt_time);

-- Summary view for queries and the Streamlit audit page.
CREATE OR REPLACE VIEW vw_rule_audit_summary AS
SELECT db_user,
       TRUNC(attempt_time) AS attempt_day,
       table_name,
       operation,
       SUM(CASE WHEN result = 'ALLOWED' THEN 1 ELSE 0 END) AS allowed_count,
       SUM(CASE WHEN result = 'DENIED'  THEN 1 ELSE 0 END) AS denied_count
FROM rule_audit_log
GROUP BY db_user, TRUNC(attempt_time), table_name, operation;
