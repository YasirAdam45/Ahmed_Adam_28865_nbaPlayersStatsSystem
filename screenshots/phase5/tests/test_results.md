-- ==========================================================
-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : <YOUR GROUP>
-- Project    : NBA Players Stats System
-- Phase      : V - PL/SQL Development
-- ==========================================================
<!-- Fill the Actual and Pass/Fail columns from the output of the test scripts. -->
# Phase V Test Results

Run order: `00_test_helper.sql`, `test_functions.sql`, `test_procedures.sql`, `test_trade_player.sql`, `test_rollback_proof.sql`, `test_package_cursor.sql`.

| Test # | Input | Expected | Actual | Pass/Fail |
|---|---|---|---|---|
| F01 | true_shooting_pct(25,18,6) | 0.606 | | |
| F02 | true_shooting_pct(0,0,0) | NULL | | |
| F03 | true_shooting_pct(NULL,10,2) | NULL | | |
| F04 | true_shooting_pct(-5,10,2) | ORA-20010 | | |
| F05 | team_win_pct(60,22) | 0.732 | | |
| F06 | team_win_pct(0,0) | NULL | | |
| F07 | team_win_pct(82,0) | 1.000 | | |
| F08 | team_win_pct(-1,5) | ORA-20010 | | |
| F09 | is_valid_stat_line(70,34,25,.48) | Y | | |
| F10 | is_valid_stat_line(82,...) | Y | | |
| F11 | is_valid_stat_line(83,...) | N | | |
| F12 | is_valid_stat_line(...,FG% 1.2) | N | | |
| F13 | is_valid_stat_line(...,ppg -3,...) | N | | |
| F14 | get_player_id(lowercase name) | id found | | |
| F15 | get_player_id('Nobody Atall') | ORA-20001 | | |
| P01 | add_player_season_stat, valid | stat_id returned | | |
| P02 | add stat, games = 82 (another player) | success | | |
| P03 | add stat, duplicate | ORA-20003 | | |
| P04 | add stat, games = 83 | ORA-20004 | | |
| P05 | add stat, player -1 | ORA-20001 | | |
| P06 | add stat, team 'ZZZ' | ORA-20005 | | |
| P07 | get_player_summary, valid | seasons > 0 | | |
| P08 | get_player_summary(-1) | ORA-20001 | | |
| P09 | update_team_record +1 win | wins + 1 | | |
| P10 | update_team_record +100 wins | ORA-20008 | | |
| P11 | update_team_record team 'ZZZ' | ORA-20006 | | |
| T01 | trade_player to another team | team_id changed | | |
| T02 | trade_player: log row | log + 1 row | | |
| T03 | trade to same team | ORA-20007 | | |
| T04 | trade unknown player | ORA-20001 | | |
| T05 | trade unknown team | ORA-20005 | | |
| R01 | failed trade: team_id | unchanged | | |
| R02 | failed trade: trade log rows | unchanged | | |
| K01 | list_season_leaders(latest, 5) | 5 rows printed | | |
| K02 | recalc_win_pct(latest) | rows > 0 | | |
| K03 | league_avg_ppg(latest) | value > 0 | | |
| K04 | list_season_leaders(1900) | ORA-20006 | | |
| K05 | list_season_leaders(latest, 0) | ORA-20009 | | |
| K06 | recalc_win_pct(1900) | ORA-20006 | | |
