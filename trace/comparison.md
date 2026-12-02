# TKPROF comparison: Transaction 1 vs Transaction 2

Name: Ahmed Adam | Student ID: 28865 | Project: NBA Players Stats System (Phase VI)

Both transactions ran as `AHMED_ADMIN` on the PDB `b_28865_ahmed_nba_db` (Oracle 21c XE), with the simulated date Saturday 2026-12-05 so the restriction triggers allowed them. Both were rolled back. Each was traced in its own session.

| | Transaction 1 | Transaction 2 |
|---|---|---|
| Statement | `UPDATE player_season_stats SET games_played = games_played WHERE ROWNUM = 1` | `UPDATE player_season_stats SET games_played = games_played` |
| Rows changed | 1 | 50,785 |
| Trace file | `xe_ora_1624_txn1_small.trc` | `xe_ora_16884_txn2_fresh.trc` |
| TKPROF file | `transaction1_tkprof.txt` | `transaction2_tkprof.txt` |

## 1. The UPDATE statement

| Call | T1 count | T1 cpu (s) | T1 elapsed (s) | T2 count | T2 cpu (s) | T2 elapsed (s) |
|---|---|---|---|---|---|---|
| Parse | 1 | 0.00 | 0.00 | 1 | 0.00 | 0.00 |
| Execute | 1 | 0.00 | 0.00 | 1 | 0.48 | 0.66 |
| Fetch | 0 | 0.00 | 0.00 | 0 | 0.00 | 0.00 |
| Rows processed | 1 | | | 50,785 | | |

| I/O | T1 | T2 |
|---|---|---|
| Disk reads | 0 | 0 |
| Buffers, consistent read (query) | 3 | 791 |
| Buffers, current mode | 3 | 51,637 |
| Plan | `TABLE ACCESS FULL`, stopped after 1 row (`COUNT STOPKEY`) | `TABLE ACCESS FULL`, all 50,785 rows |
| Waits | none | `Disk file operations I/O` once (0.01 s) |

Disk reads are 0 in both runs, so the table was probably already in the buffer cache. The cost of transaction 2 is therefore CPU and buffer work, not physical I/O.

## 2. Trigger statements (recursive)

| Statement | T1 | T2 |
|---|---|---|
| `SELECT COUNT(*) FROM HOLIDAYS ...` (day check) | parse 1, execute 1, fetch 1; cpu 0.00; 1 buffer | parse 1, execute 1, fetch 1; cpu 0.00; 1 buffer |
| Plan of the day check | `INDEX UNIQUE SCAN UQ_HOLIDAYS_HOLIDAY_DATE` | `INDEX UNIQUE SCAN UQ_HOLIDAYS_HOLIDAY_DATE` |
| `INSERT INTO RULE_AUDIT_LOG ...` (audit write) | parse 1, execute 1; 10 current buffers; 1 row | parse 1, execute 1; 1 query and 12 current buffers; 1 row |
| `COMMIT` (autonomous log procedure) | parse 1, execute 1; 1 current buffer | parse 1, execute 1; 1 current buffer |

| Recursive totals | T1 | T2 |
|---|---|---|
| Parse | 10 | 4 |
| Execute | 10 | 4 |
| Fetch | 8 | 1 |
| Buffers, query / current | 15 / 11 | 3 / 15 |

| Overall (non-recursive) | T1 | T2 |
|---|---|---|
| Execute count | 6 | 3 |
| cpu / elapsed (s) | 0.01 / 0.01 | 0.48 / 0.67 |
| Disk reads | 5 | 0 |
| Buffers, query / current | 81 / 3 | 791 / 51,637 |
| Rows | 6 | 50,787 |
| Elapsed seconds in trace file | 0 | 1 |

## 3. Comparison

- **What grew most:** execute. Parse is 1 in both and an UPDATE has no fetch of its own. Execute went from under 0.01 s to 0.66 s elapsed, and CPU from 0.00 s to 0.48 s, because 50,785 rows changed instead of 1. That is about 9 to 10 microseconds of CPU per row.
- **Buffer work:** transaction 2 used 51,637 current-mode buffers, about one per row, and 791 consistent-read buffers for the full scan. Transaction 1 used 3 of each.
- **The trigger runs its check once per statement, not once per row.** In both files the holiday lookup has exactly 1 execute and 1 fetch, and the audit insert has exactly 1 execute, even though transaction 2 changed 50,785 rows. This confirms the design: the check is in `BEFORE STATEMENT`, and one `ALLOWED` row is logged in `AFTER STATEMENT`.
- **The holiday lookup is cheap in both runs:** it reads 1 buffer through the unique index `UQ_HOLIDAYS_HOLIDAY_DATE`.
- **Why transaction 1 shows more recursive calls (10 vs 4):** it was the first statement in a new session, so its cursors and dictionary information were loaded for the first time. In transaction 2 the cursors were already parsed (0 library cache misses on the day check). This is the likely cause, and I did not verify it with a separate trace.
- **Cost of the compound trigger:** the trigger adds a row counter at row level and one log insert. I did not trace the same update with the trigger disabled, so I cannot separate its cost from the update itself.
- **What I would change:**
  - Do not run all-rows updates in one go. Split a large change into batches by season, with a commit after each batch.
  - Run large changes on weekends only, which the rule already enforces.
  - The holiday lookup needs no new index, because `UQ_HOLIDAYS_HOLIDAY_DATE` is already used.
  - The audit insert uses bind variables, so repeated attempts do not cause new hard parses.
  - If the per-row counter is suspected to matter, trace the same update with the trigger disabled and compare.
