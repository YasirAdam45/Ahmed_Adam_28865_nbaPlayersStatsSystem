-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

SET SERVEROUTPUT ON
SELECT * FROM vw_player_season_report WHERE season_year = 2020 AND ROWNUM <= 10;
SELECT * FROM vw_season_scoring_summary ORDER BY season_year;
SELECT * FROM vw_team_franchise_summary ORDER BY titles DESC, total_wins DESC;
SELECT * FROM vw_championship_history ORDER BY season_year;

-- Protected view tests (errors are expected)
BEGIN
  DELETE FROM vw_championship_history WHERE season_year = 2020;
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('READ ONLY view: ' || SQLERRM);   -- ORA-42399
END;
/
BEGIN
  UPDATE vw_qualified_player_stats SET games_played = 10 WHERE ROWNUM = 1;
EXCEPTION WHEN OTHERS THEN DBMS_OUTPUT.PUT_LINE('CHECK OPTION view: ' || SQLERRM); -- ORA-01402
END;
/
ROLLBACK;
