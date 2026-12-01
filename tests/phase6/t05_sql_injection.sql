-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

-- TEST 5: an SQL injection attempt fails. The attack statements are in
-- plsql/security/sql_injection_demo.sql. Run that script and screenshot the output:
--   unsafe function + injection  -> returns every player (vulnerable)
--   safe function   + injection  -> returns 0 (attack fails)
--   count_by_column_safe with a malicious column name -> ORA-20910
@@../../plsql/security/sql_injection_demo.sql
