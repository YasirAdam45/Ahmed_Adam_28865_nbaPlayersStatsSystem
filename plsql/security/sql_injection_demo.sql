-- Name: Ahmed Adam | Student ID: 28865 | Group: <YOUR GROUP>
-- Project: NBA Players Stats System (Phase VI)
-- Purpose: show where SQL injection can happen and how it is prevented.
-- Column name PLAYER_NAME is assumed: adjust to your PLAYERS table.
-- The UNSAFE function is for the demo only: DROP it at the end of this script.

-- 1) UNSAFE: user input concatenated into dynamic SQL.
CREATE OR REPLACE FUNCTION find_player_unsafe (p_name IN VARCHAR2) RETURN NUMBER IS
  v_count NUMBER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM players WHERE player_name = ''' || p_name || ''''
    INTO v_count;
  RETURN v_count;
END find_player_unsafe;
/

-- 2) SAFE: bind variable. The input is always treated as data, never as SQL.
CREATE OR REPLACE FUNCTION find_player_safe (p_name IN VARCHAR2) RETURN NUMBER IS
  v_count NUMBER;
BEGIN
  EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM players WHERE player_name = :1'
    INTO v_count USING p_name;
  RETURN v_count;
END find_player_safe;
/

-- 3) SAFE identifier: a column name cannot be a bind variable, so whitelist it
--    and validate it with DBMS_ASSERT.
CREATE OR REPLACE FUNCTION count_by_column_safe (p_column IN VARCHAR2) RETURN NUMBER IS
  v_col   VARCHAR2(128);
  v_count NUMBER;
BEGIN
  IF UPPER(p_column) NOT IN ('PLAYER_NAME','POSITION_ID') THEN      -- whitelist
    RAISE_APPLICATION_ERROR(-20910, 'Column not allowed: ' || SUBSTR(p_column, 1, 30));
  END IF;
  v_col := DBMS_ASSERT.SIMPLE_SQL_NAME(p_column);                   -- must be one plain name
  EXECUTE IMMEDIATE 'SELECT COUNT(DISTINCT ' || v_col || ') FROM players' INTO v_count;
  RETURN v_count;
END count_by_column_safe;
/

-- ATTACK TESTS (screenshot these)
SELECT find_player_unsafe('Nobody')          AS normal_input    FROM dual;  -- 0
SELECT find_player_unsafe('x'' OR ''1''=''1') AS injection_works FROM dual;  -- ALL players: injection succeeds
SELECT find_player_safe('x'' OR ''1''=''1')   AS injection_fails FROM dual;  -- 0: injection fails
SELECT count_by_column_safe('player_name')    AS valid_column    FROM dual;
SELECT count_by_column_safe('player_name FROM dual --') AS bad_column FROM dual;  -- ORA-20910

-- Clean up: never leave the unsafe function in the database.
DROP FUNCTION find_player_unsafe;
