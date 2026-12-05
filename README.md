# NBA Players Stats System: Player and Team Performance Database

**Student:** Ahmed Adam | **ID:** 28865 | **Group:** B  
**Course:** INSY 8311 – Database Development with PL/SQL | **Instructor:** Eric Maniraguha
**Repository:** `Ahmed_Adam_28865_nbaPlayersStatsSystem`

## Problem Statement

Public NBA statistics are published as wide flat files in which player, team and season details repeat on every row and nothing enforces integrity. The dataset chosen for this project (50,785 player rows and 1,410 team rows, 1980–2026) shows the consequences: one player identifier (`P00001`) is shared by 46 different players, which creates 143 duplicate keys; the stored win percentage disagrees with wins ÷ (wins + losses) in 1,227 of 1,410 team seasons; and no rule prevents impossible stat lines, such as more than 82 games or a shooting percentage above 1. Analysts, coaches and scouts therefore struggle to compare players and teams reliably across seasons. Existing portals such as Basketball-Reference are read-only and offer no custom integrity rules, controlled data entry or audit trail.

## Objectives

**Main objective:** Build a Third Normal Form (3NF) Oracle database with PL/SQL that makes multi-decade NBA player and team performance data reliable to store, query and compare.

**Specific objectives**

1. Design and build ten related 3NF tables with enforced constraints (eight core tables in Phase IV, plus `HOLIDAYS` and `RULE_AUDIT_LOG` in Phase VI).
2. Calculate team winning percentage and player scoring efficiency with stored functions, and rank seasonal league leaders with a parameterized cursor.
3. Deny changes on weekdays and holidays and block invalid stat values with triggers, and record every attempt, allowed or denied, in audit logs.
4. Provide a live Streamlit web app connected to the Oracle database (innovation).

## Data Source

Meruva, K. S. (2026). *NBA Player and Team Statistics (1980–2026)* [Data set]. Kaggle. https://www.kaggle.com/datasets/meruvakodandasuraj/nba-player-and-team-statistics-19802026

| File | Rows | Used for |
|---|---|---|
| `player_season_stats.csv` | 50,785 | Players, positions, player season statistics, awards, salary |
| `team_season_records.csv` | 1,410 | Teams, conferences, divisions, eras, team season records |
| `career_profiles.csv`, `era_summary.csv` | 39 / 7 | Not loaded. They are aggregates, rebuilt later as views |
| `mvp_winners.csv` | 0 | Not loaded. It is empty, and `mvp_award` is 0 in every row of the player file |

Licence: CC0: Public Domain (permits educational and academic use). The data holds public sports statistics and no private personal information. Player identifiers are replaced by anonymized `PLR_` codes when the data is loaded. See [`data/dataset_card.md`](data/dataset_card.md).

## Innovation

**Option:** User interface. **Tool:** Python + Streamlit (`python-oracledb`), connected live to the Oracle pluggable database. It is documented in the [innovation/](innovation/) folder.

| App page | What it shows or does | Oracle object used |
|---|---|---|
| Browse | Top scorers of a selected season and the league average points per game | `league_avg_ppg` |
| Compare | 2 to 4 players compared across seasons (bar, line and scatter charts) | Season statistics |
| Update | Corrects one statistic (points, rebounds, assists, steals or blocks) | `update_player_stat` |
| Audit | ALLOWED and DENIED attempts | `RULE_AUDIT_LOG` |

Business rules stay in PL/SQL. Streamlit only displays data and calls PL/SQL code, so it cannot bypass the Phase VI triggers. On a weekday an update is denied by the trigger and a DENIED row appears in `RULE_AUDIT_LOG`; the live demo shows this.

**Documentation (`innovation/` folder):** what the app does, how to connect and run it, the Streamlit code, and screenshots.

## Planned Tables

Seven tables are built from the data and `STAT_AUDIT_LOG` is added in Phase IV (eight tables). Phase VI adds `HOLIDAYS` and `RULE_AUDIT_LOG`, giving ten tables.

| Table | Purpose |
|---|---|
| `DIVISIONS` | Division and conference |
| `TEAMS` | The 30 franchises, each in one division |
| `SEASONS` | Seasons 1980–2026 with their era |
| `POSITIONS` | The five court positions |
| `PLAYERS` | One row per real player, with an anonymized code and primary position |
| `PLAYER_SEASON_STATS` | One stat line per player, season and team (junction table) |
| `TEAM_SEASON_STATS` | One record per team and season (junction table) |
| `STAT_AUDIT_LOG` | Old and new values of every INSERT, UPDATE and DELETE |
| `HOLIDAYS` | Public holidays used by the weekday and holiday rule (Phase VI) |
| `RULE_AUDIT_LOG` | Every attempt, ALLOWED or DENIED, with user, time, table and operation (Phase VI) |

## Planned PL/SQL Features

| Feature | Where it is used |
|---|---|
| Procedure `recalc_win_pct` | Recalculates win percentage for a season and returns the rows updated in an OUT parameter, because the stored `win_pct` is inconsistent |
| Procedure `list_season_leaders` | Lists the top N players of a season (N has a default value) |
| Procedure `update_player_stat` | Corrects one per-game statistic of a player-season; validates the player-season, the statistic name and the value |
| Function `league_avg_ppg` | Returns the league average points per game for a season |
| Cursor `cur_season_leaders` | Parameterized by season; ranks the qualified players of that season |
| Package `nba_players_pkg` | Groups all procedures, functions and the cursor |
| Trigger `trg_validate_stat_line` | Blocks games outside 1–82, minutes above 48 and percentages outside 0–1 |
| Trigger `trg_audit_stats` | Writes every INSERT, UPDATE and DELETE to `STAT_AUDIT_LOG` |
| Restriction trigger (simple and compound) | Denies INSERT, UPDATE and DELETE on weekdays and on holidays in `HOLIDAYS`; allows weekends |
| Custom exceptions | Unknown player-season, invalid statistic name and invalid value |

## Phase I - Business Process Modeling

**Process:** Correcting and validating a player season statistic. A clerk chooses a player, season and statistic in the Streamlit form, which calls `update_player_stat`. The Oracle database checks that the player-season exists and the statistic name is valid, applies the weekday and holiday rule, validates the value, updates the record and writes audit entries (ALLOWED or DENIED). The clerk corrects any rejected entry. Analysts, coaches and scouts retrieve the data, and the auditor reviews the audit log.

**Modeling tool:** draw.io (diagrams.net)

**Published diagram link:** [the diagram link](https://viewer.diagrams.net/?tags=%7B%7D&lightbox=1&viewer-ui=classic&highlight=0000ff&edit=_blank&layers=1&nav=1&title=business%20process%20diagram.drawio&dark=auto#Uhttps%3A%2F%2Fdrive.google.com%2Fuc%3Fid%3D1byglr146xGvUidh-VqZeRB7JG4TV_62q%26export%3Ddownload)

**Supporting documents:**

- [Business process diagram (PDF)](docs/business_process/business_process_diagram.pdf)
- [Business process explanation (PDF)](docs/business_process/business_process_explanation.pdf)

## Phase II - Data Sourcing, Normalization and Logical Design

| Deliverable | File |
|---|---|
| Raw data, unedited | [`data/raw/`](data/raw/) |
| Dataset card and data quality report | [`data/dataset_card.md`](data/dataset_card.md) |
| Quality check script (reproduces every count) | [`data/quality_check.py`](data/quality_check.py) |
| Normalization UNF → 1NF → 2NF → 3NF, field mapping, class demo | [`docs/design/normalization.md`](docs/design/normalization.md) |
| Logical ERD (crow's-foot) | [`docs/design/erd.png`](docs/design/erd.png) |
| Data dictionary | [`docs/design/data_dictionary.md`](docs/design/data_dictionary.md) |

![Logical ERD](docs/design/erd.png)

**Key findings from the data quality checks**

- One raw `player_id` (`P00001`) is shared by 46 players, so a player is identified by the pair (`player_id`, `player_name`): **8,045 players**, not 8,000.
- No player has two teams in one season, and there are no summary rows. The schema still allows trades because `team_id` is part of the unique key.
- `win_pct` is inconsistent in 1,227 of 1,410 rows and `net_rating` is derivable, so neither is stored.
- No MVP is recorded anywhere in the data (`mvp_award` is 0 in all rows).

Run the checks from the repository root: `python data/quality_check.py`

## Phase III - Database (PDB) Creation

| Item | Value |
|---|---|
| PDB name | `b_28865_ahmed_nba_db` |
| Admin user | `ahmed_admin` (DBA role) |
| Data tablespace | `nba_data` (100M, autoextend 10M, max 1G) |
| Index tablespace | `nba_idx` (50M, autoextend 10M, max 500M) |
| Temp tablespace | `nba_temp` (50M, autoextend 10M, max 500M) |
| EM Express | https://localhost:5565/em |

**Scripts:** [`database/setup/`](database/setup/)
01_create_pdb.sql, 02_create_user.sql, 03_tablespaces.sql, 04_archive_log.sql, 05_verify.sql

**Archive logging:** a CDB-wide setting (shared redo logs and control file), so it cannot be enabled for a single PDB. See the comment in 04_archive_log.sql.

**Evidence:** [`screenshots/`](screenshots/)

## Phase IV - Tables, Data Loading and Validation

Builds the 8 tables of the NBA Players Stats System in Third Normal Form, enforces data rules with named constraints, loads the real Kaggle data through a staging area, and validates the result.


### Tables
`DIVISIONS`, `POSITIONS`, `SEASONS`, `TEAMS`, `PLAYERS`, `PLAYER_SEASON_STATS`, `TEAM_SEASON_STATS`, `STAT_AUDIT_LOG`. All are stored in the `nba_data` tablespace, with indexes in `nba_idx`. Primary keys are identity columns.

Design note: `player_id` in the raw CSV is not unique per player (for example `P00001` is shared by 46 names), so a player is identified by the pair (`player_id`, `player_name`), giving 8,045 players.

### Constraints
All six types are used (PK, FK, NOT NULL, UNIQUE, CHECK, DEFAULT), every one is named (`pk_`, `fk_`, `uq_`, `ck_`, `nn_`), and all are ENABLED and VALIDATED. Project rules include `games_played BETWEEN 0 AND 82`, `fg_pct BETWEEN 0 AND 1`, `wins + losses <= 82`, and a champion must have made the playoffs.

### Referential actions
| Foreign key | Rule |
|---|---|
| fk_teams_divisions | ON DELETE SET NULL |
| fk_players_positions | ON DELETE SET NULL |
| fk_player_season_stats_players | ON DELETE CASCADE |
| fk_player_season_stats_seasons / _teams | NO ACTION |
| fk_team_season_stats_teams / _seasons | NO ACTION |

Oracle has no ON UPDATE CASCADE. Keys are never updated, and if one had to change, a procedure would insert the new parent, repoint the children, then delete the old parent.

### Indexes and views
- Indexes on every foreign key (some covered by unique indexes), one composite index `(season_id, team_id)`, one function-based index `UPPER(player_name)`, and an execution plan before and after.
- Views: `vw_player_season_report` (reporting), `vw_season_scoring_summary` and `vw_team_franchise_summary` (GROUP BY), `vw_championship_history` (WITH READ ONLY), `vw_qualified_player_stats` (WITH CHECK OPTION).

### Data loading
1. Raw CSV files loaded into text-only staging tables (`stg_player_season_stats`, `stg_team_season_records`) with SQL Developer Import Data.
2. Cleaning script trims spaces, merges franchise code variants, removes summary rows, invalid values and duplicates, and logs the rows changed per step in `stg_cleaning_log`.
3. Insert into the real tables, parents first, then children.

| Table | Rows |
|---|---|
| divisions | 6 |
| positions | 5 |
| seasons | 47 |
| teams | 30 |
| players | 8,045 |
| player_season_stats | 50,785 |
| team_season_stats | 1,410 |

### Scripts
| Folder | Scripts |
|---|---|
| `database/ddl/` | 01_create_tables, 02_constraints, 03_indexes, 04_views |
| `database/dml/` | 05_staging_load, 06_clean, 07_load_tables, two SQL*Loader `.ctl` files |
| `database/tests/` | 08_constraint_tests, 09_cascade_tests, 10_validation |
| `queries/` | 01_joins, 02_group_by, 03_subqueries, 04_view_queries |

Run order: 01, 02, 05, load CSVs, 06, 07, 03, 04, then 08, 09, 10 and the queries.

### Evidence
Screenshots of every test, with the PDB name visible, are in [screenshots/phase4/](screenshots/phase4/).

## Phase V - PL/SQL Development

Business logic for the NBA Players Stats System, built in Oracle PL/SQL.

| Component | Objects |
|---|---|
| Functions (1) | `league_avg_ppg` |
| Procedures (3) | `recalc_win_pct` (OUT parameter), `list_season_leaders` (default parameter), `update_player_stat` |
| Package | `nba_players_pkg` holds `recalc_win_pct`, `list_season_leaders` and `league_avg_ppg` (explicit cursor + BULK COLLECT, FORALL, private function). `update_player_stat` is a standalone procedure |
| Window functions (5) | RANK, LAG, running SUM, DENSE_RANK, AVG OVER |
| Transactions | SAVEPOINT / ROLLBACK with a rollback proof in the tests |

- Design answers: [plsql/README.md](plsql/README.md)
- Code: [plsql/procedures](plsql/procedures), [plsql/functions](plsql/functions), [plsql/packages](plsql/packages), [plsql/analytics](plsql/analytics)
- Test scripts : [tests/](tests/)
- Evidence: [screenshots/](screenshots/)

## Phase VI - Advanced Programming and Auditing

**Rule:** INSERT, UPDATE and DELETE are denied on weekdays (Monday to Friday) and on public holidays listed in `HOLIDAYS`. Every attempt, allowed or denied, is written to `RULE_AUDIT_LOG` with the user, date and time, table, operation and result.

| Item | Location |
|---|---|
| Holidays table, audit log, clock package, logging procedure, check function, simple triggers, compound trigger | `plsql/triggers/` (run 01 to 08 in order) |
| Roles, users and grants | `plsql/triggers/08_security_roles_grants.sql` |
| SQL injection demo (unsafe vs safe) | `plsql/security/sql_injection_demo.sql` |
| Tests | `tests/phase6/` |
| Audit queries | `queries/` |
| SQL Trace and TKPROF | `trace/` (TKPROF files and `comparison.md`) |
| Report | [docs/phase6_report.pdf](docs/phase6_report.pdf) |
| Screenshots (show PDB name) | `screenshots/phase6/` |

**Testing on a normal weekday:** `rule_clock_pkg.set_test_date(...)` sets a test date for the current session only, so weekend and holiday behaviour is tested without changing the system clock.


## Phase VII - Documentation, Innovation and Final Presentation

**PDB:** `b_28865_ahmed_nba_db` | **Group:** B

### How to run (in order)
1. `database/setup/01_create_pdb.sql` to `05_verify.sql` (PDB, admin user, tablespaces, archive log check, verification)
2. `database/ddl/01_create_tables.sql`, `02_constraints.sql`, `03_indexes.sql`, `04_views.sql`
3. `database/dml/05_staging_load.sql`, `06_clean.sql`, `07_load_tables.sql`
4. `database/tests/08_constraint_tests.sql`, `09_cascade_tests.sql`, `10_validation.sql`
5. `plsql/functions/`, `plsql/procedures/`, `plsql/packages/` (spec before body), then `plsql/analytics/`
6. `plsql/triggers/` (HOLIDAYS table, check function, simple and compound triggers)
7. `tests/` scripts, then the audit queries in `queries/`
8. Innovation: see [innovation/README.md](innovation/README.md)

Every script starts with a comment header with name, student ID, group and project name.

### PL/SQL, triggers and security
- **Package `nba_players_pkg`:** `recalc_win_pct` (procedure with an OUT parameter), `list_season_leaders` (procedure), `league_avg_ppg` (function). **Standalone procedure:** `update_player_stat` (corrects one per-game statistic after validating the value and the statistic name).
- **Triggers:** a weekday and holiday rule denies INSERT, UPDATE and DELETE; data changes are logged.
- **Audit logs:** `RULE_AUDIT_LOG` (user, time, table, operation, ALLOWED or DENIED, reason) and `STAT_AUDIT_LOG` (old and new values, changed by, changed at).
- **Access control:** the app uses a limited user `nba_app` with `SELECT` on six tables and `EXECUTE` on `nba_players_pkg` and `update_player_stat` only. It cannot insert, update or delete directly.
- **SQL injection:** all queries use bind variables.
- **Tracing:** two transactions traced with SQL Trace and TKPROF in `trace/`.
- Full report: [docs/phase6_report.pdf](docs/phase6_report.pdf)

### Innovation
**Option:** User interface. **Tool:** Python Streamlit with python-oracledb, connected to the real PDB.
- Browse a season's top scorers and the league average (calls `league_avg_ppg`).
- Compare 2 to 4 players across seasons with bar, line and scatter charts.
- Update one statistic (points, rebounds, assists, steals or blocks); the app calls `update_player_stat`. On a weekday the trigger denies it and a DENIED row appears in `RULE_AUDIT_LOG`.
- Audit page shows ALLOWED and DENIED attempts.

Details, setup and screenshots: [innovation/](innovation/)

### Data pipeline
![Data pipeline](docs/pipeline/data_pipeline.png)

Kaggle CSV (50,785 player rows, 1,410 team rows) → quality check and 3NF design → PDB → staging, cleaning and loading → PL/SQL logic → triggers and audit log → Streamlit app → results.

### Challenges
- 143 duplicate player-season-team keys appeared because one raw ID (`P00001`) is shared by 46 players. No rows were deleted: the key became the pair (`player_id`, `player_name`), so all 50,785 stat lines were kept.
- 600 player names are shared by more than one player ID, so a name is never a key, and the ID alone is not enough either; the pair (`player_id`, `player_name`) is used.
- `mvp_winners.csv` is empty and `mvp_award` is 0 in the source, so awards are not used in the analysis.
- The weekday rule is hard to test on a working day, so a date override was used for weekend and holiday tests.

### Future work
- Role-based logins for coaches and analysts.
- More metrics (PER, BPM) compared across eras.
- Host the app so users need no local setup.
- Forecast player trends with analytic SQL.

### Submission files
- Presentation: [docs/presentation/](docs/presentation/)
- Pipeline diagram: [docs/pipeline/data_pipeline.png](docs/pipeline/data_pipeline.png)
- Screenshots: [screenshots/](screenshots/)

## References

- Kubatko, J., Oliver, D., Pelton, K., & Rosenbaum, D. T. (2007). A starting point for analyzing basketball statistics. *Journal of Quantitative Analysis in Sports, 3*(3). https://doi.org/10.2202/1559-0410.1070
- Meruva, K. S. (2026). *NBA player and team statistics (1980–2026)* [Data set]. Kaggle. https://www.kaggle.com/datasets/meruvakodandasuraj/nba-player-and-team-statistics-19802026
- National Basketball Association. (2025). *NBA advanced stats official documentation and glossary*. NBA Media Central. https://www.nba.com/stats/help/glossary
- Oracle Corporation. (2024). *Oracle Database PL/SQL language reference (21c/23ai)*. Oracle Help Center. https://docs.oracle.com/en/database/oracle/oracle-database/
- Sarlis, V., & Tjortjis, C. (2020). Sports analytics: Evaluation of basketball players and team performance. *Information Systems, 93*, Article 101562. https://doi.org/10.1016/j.is.2020.101562
- Sports Reference LLC. (2026). *Basketball-Reference.com: Basketball statistics and history* [Website]. https://www.basketball-reference.com
