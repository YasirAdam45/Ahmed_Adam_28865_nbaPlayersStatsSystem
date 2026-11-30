# Phase V — PL/SQL Design Answers

**Student:** Ahmed Adam (28865) · **Project:** NBA Players Stats System

## Actual schema used (from DESC in SQL Developer)
`players(player_id, source_player_code, player_name, position_id, is_legend, created_at)` · `teams(team_id NUMBER, team_code, team_name, division_id, is_active)` · `seasons(season_id, season_year, era_name)` ·
`player_season_stats(stat_id, player_id, season_id, team_id, age, games_played, minutes_per_game, points_per_game, ... win_shares, vorp, ..., mvp_award, all_star, all_nba, dpoy_award, created_at)` ·
`team_season_stats(team_season_id, team_id, season_id, wins, losses, win_pct, ..., net_rating, ...)`.
Run order: `00_app_config.sql`, `00_trade_log_table.sql` -> functions -> procedures -> package spec -> package body -> `99_compile_check.sql`.

## Error code map
| Code | Meaning | Code | Meaning |
|---|---|---|---|
| -20001 | Unknown player / no stat line | -20007 | Invalid trade |
| -20002 | Ambiguous player name | -20008 | Invalid wins/losses or > max games |
| -20003 | Duplicate player-season-team | -20009 | Invalid top-N |
| -20004 | Invalid stat line | -20010/11 | Invalid calculation input |
| -20005 | Unknown team/season (FK) | -20006 | No data for season/team |

## Design questions
**1. Business problem per subprogram, and why in the database?**
`add_player_season_stat` stops impossible stat lines (83 games, FG% above 100%). `trade_player` moves a player to another franchise and records it in `player_trade_log` as one unit (both steps succeed or neither does; `player_season_stats` allows one row per player per season). `get_player_summary` gives a career card for scouts. `update_team_record` adds game results and keeps win % correct. `true_shooting_pct`, `team_win_pct`, `is_valid_stat_line` and `get_player_id` calculate, validate and look up. The logic lives in Oracle because the Streamlit app, SQL Developer and any future tool all go through the same rules, so none can bypass them, and it runs next to the data (no network round trips).

**2. Surviving column type/size changes?**
Parameters and variables use `%TYPE` (e.g. `player_season_stats.games_played%TYPE`) and `%ROWTYPE` (in `trade_player` and the cursor collection), so changing a column automatically changes the code after recompilation.

**3. Values that may change?**
The 82-game limit, the 58-game leader qualification and the 48 minutes-per-game cap are stored in `app_config` and read at run time (private `f_config_number` in the package). Each lookup has a safe fallback default.

**4. Oracle errors and user messages?**
`NO_DATA_FOUND`, `TOO_MANY_ROWS`, `DUP_VAL_ON_INDEX`, `ZERO_DIVIDE`, `VALUE_ERROR` and FK error ORA-02291 (mapped with `PRAGMA EXCEPTION_INIT` to `e_parent_missing`). Each is converted with `RAISE_APPLICATION_ERROR` to a clear message from the table above.

**5. Where does COMMIT go?**
In the caller, not in the procedures. `add_player_season_stat` is reused inside `trade_player`; a commit inside it would make the trade impossible to roll back. Procedures only use `SAVEPOINT`/`ROLLBACK TO` for their own unit of work. The Streamlit app commits after a successful call.

**6. What do the window functions tell the business?**
`RANK` (01): top scorers per season → scouting shortlist. `LAG` (02): scoring change vs. last season → spot breakouts/decline. Running `SUM` (03): career win-shares curve → contract/legacy evaluation. `DENSE_RANK` (04): team net-rating ranking → benchmark against best teams. `AVG OVER` (05): PPG vs. league average → fair comparison across eras.

**7. Proof everything compiled?**
`plsql/99_compile_check.sql`: all objects `VALID` in `user_objects`, zero rows in `user_errors`, plus `SHOW ERRORS` after every script. Screenshot included.

**8. Naming convention?**
Parameters `p_`, local variables `v_`, constants `c_`, cursors `cur_` (cursor parameters `c_`), exceptions `e_`, types `t_`, packages `_pkg`, procedures as verb phrases, functions as nouns/questions (`is_`, `get_`). A convention makes code readable at a glance and prevents column/variable name clashes inside SQL statements.

## Testing
See `tests/test_results.md` (Test # | Input | Expected | Actual | Pass/Fail). Normal, edge (82 vs 83 games, 0/0 division) and invalid cases are covered; `tests/test_rollback_proof.sql` shows a failed trade leaving data unchanged.
