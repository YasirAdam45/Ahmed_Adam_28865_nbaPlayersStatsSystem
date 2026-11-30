-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

CREATE OR REPLACE PROCEDURE tst (p_id VARCHAR2, p_desc VARCHAR2, p_expected VARCHAR2, p_actual VARCHAR2) IS
BEGIN
  DBMS_OUTPUT.PUT_LINE(RPAD(p_id,5) || RPAD(p_desc,46) ||
    ' expected=' || RPAD(NVL(p_expected,'NULL'),10) || ' actual=' || RPAD(NVL(p_actual,'NULL'),10) ||
    CASE WHEN NVL(p_expected,'~') = NVL(p_actual,'~') THEN ' PASS' ELSE ' FAIL' END);
END;
/
