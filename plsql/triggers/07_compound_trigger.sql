-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

CREATE OR REPLACE TRIGGER trg_pss_restriction
FOR INSERT OR UPDATE OR DELETE ON player_season_stats
COMPOUND TRIGGER

  g_operation VARCHAR2(10);
  g_rows      PLS_INTEGER := 0;

  BEFORE STATEMENT IS
    v_day_type VARCHAR2(10);
  BEGIN
    g_rows := 0;
    g_operation := CASE WHEN INSERTING THEN 'INSERT'
                        WHEN UPDATING  THEN 'UPDATE'
                        ELSE 'DELETE' END;
    v_day_type := check_day_type;

    IF v_day_type = 'HOLIDAY' THEN
      log_attempt('PLAYER_SEASON_STATS', g_operation, 'DENIED', 'HOLIDAY');
      RAISE_APPLICATION_ERROR(-20902,
        g_operation || ' on PLAYER_SEASON_STATS is not allowed on a public holiday.');
    ELSIF v_day_type = 'WEEKDAY' THEN
      log_attempt('PLAYER_SEASON_STATS', g_operation, 'DENIED', 'WEEKDAY');
      RAISE_APPLICATION_ERROR(-20901,
        g_operation || ' on PLAYER_SEASON_STATS is not allowed on weekdays (Monday to Friday). Please try again on a weekend.');
    END IF;
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    g_rows := g_rows + 1;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    log_attempt('PLAYER_SEASON_STATS', g_operation, 'ALLOWED', g_rows || ' row(s) changed');
  END AFTER STATEMENT;

END trg_pss_restriction;
/

SHOW ERRORS

-- Prove everything compiled (screenshot this):
SELECT object_name, object_type, status
FROM user_objects
WHERE object_name IN ('CHECK_DAY_TYPE','ENFORCE_CHANGE_RULE','LOG_ATTEMPT','RULE_CLOCK_PKG',
                      'TRG_PLAYERS_RESTRICTION','TRG_TEAM_STATS_RESTRICTION','TRG_PSS_RESTRICTION')
ORDER BY object_type, object_name;
