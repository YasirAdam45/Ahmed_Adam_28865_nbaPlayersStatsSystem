-- Name: Ahmed Adam | Student ID: 28865 | Group: <YOUR GROUP>
-- Project: NBA Players Stats System (Phase VI)
-- SQL Trace for two different transactions. Run as the admin user. Both run on a
-- simulated weekend so the triggers allow them. Both are rolled back afterwards.
EXEC rule_clock_pkg.set_test_date(DATE '2026-12-05');

-- Transaction 1: small, one row
ALTER SESSION SET tracefile_identifier = 'txn1_small';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
UPDATE player_season_stats SET games_played = games_played WHERE ROWNUM = 1;
ROLLBACK;
EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE;
SELECT value AS trace_file_1 FROM v$diag_info WHERE name = 'Default Trace File';

-- Transaction 2: large, every row of the table (the row-level section of the compound trigger runs per row)
ALTER SESSION SET tracefile_identifier = 'txn2_large';
EXEC DBMS_MONITOR.SESSION_TRACE_ENABLE(waits => TRUE, binds => FALSE);
UPDATE player_season_stats SET games_played = games_played;
ROLLBACK;
EXEC DBMS_MONITOR.SESSION_TRACE_DISABLE;
SELECT value AS trace_file_2 FROM v$diag_info WHERE name = 'Default Trace File';

EXEC rule_clock_pkg.clear_test_date;

-- Then, in an OS shell, from inside the trace/ folder (use the two file names printed above):
--   tkprof "<trace_file_1>" transaction1_tkprof.txt sys=no
--   tkprof "<trace_file_2>" transaction2_tkprof.txt sys=no
-- Only the two TKPROF output files go into the repo. The raw .trc files stay on the server.
