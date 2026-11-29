# Data Dictionary – NBA Players Stats System 

**Student:** Ahmed Adam | **ID:** 28865 | **Course:** INSY 8311 | **Group:** B

Eight tables in 3NF, built in the `nba_data` tablespace. Indexes live in `nba_idx`. Surrogate keys are identity columns. Every constraint is named (`pk_`, `fk_`, `uq_`, `ck_`, `nn_`).

> **Data finding that shaped the design:** in the raw file, `player_id` is not unique per player (for example `P00001` is shared by 46 different names). A player is therefore identified by the pair (`player_id`, `player_name`), which gives 8,045 distinct players. The raw `position` is constant per player, so it is stored on PLAYERS.

## DIVISIONS

**Purpose:** Stores the six NBA divisions and the conference each belongs to (East/West).

**Normalization (3NF):** Conference and division were repeated on every team row in the raw file. Division name determines conference (transitive dependency team -> division -> conference), so they move to their own table. Every non-key column depends only on division_id.

**Keys:** Surrogate key division_id (identity) because the natural key is a 2-column pair. UNIQUE (conference, division_name) stops duplicate divisions.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| division_id | NUMBER(10) | No | PK pk_divisions | Surrogate key; short, never changes, cheap to join on. |
| conference | VARCHAR2(10) | No | NOT NULL; CK in (East, West); part of UQ | Every division belongs to exactly one conference; the check blocks typos. |
| division_name | VARCHAR2(30) | No | NOT NULL; part of UQ uq_divisions_conf_name | Name of the division (Atlantic, Central, ...). Unique within a conference. |

## POSITIONS

**Purpose:** Lookup table of the five court positions (PG, SG, SF, PF, C).

**Normalization (3NF):** Position code and its full name are a lookup pair. Storing the name once removes repetition across 8,000+ players. All columns depend only on position_id.

**Keys:** Surrogate key position_id. position_code is UNIQUE because it is the value found in the raw file.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| position_id | NUMBER(10) | No | PK pk_positions | Surrogate key for joins. |
| position_code | VARCHAR2(3) | No | NOT NULL; UQ uq_positions_position_code | Short code from the raw data (PG, SG, ...). Unique so each position exists once. |
| position_name | VARCHAR2(30) | No | NOT NULL | Readable name shown in reports and the Streamlit app. |

## SEASONS

**Purpose:** One row per NBA season (1980-2026) with the basketball era it belongs to.

**Normalization (3NF):** Season and era were repeated on every team and player row. Era depends only on the season (verified: each season has exactly one era in the data), so season_year -> era_name is a clean 3NF dependency on the key.

**Keys:** Surrogate key season_id; season_year is the natural key and is UNIQUE.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| season_id | NUMBER(10) | No | PK pk_seasons | Surrogate key used by both stats tables. |
| season_year | NUMBER(4) | No | NOT NULL; UQ uq_seasons_season_year; CK 1946-2100 | Calendar year of the season as given in the raw file. Unique: one row per season. |
| era_name | VARCHAR2(40) | No | NOT NULL | Era label (Jordan Era, LeBron Era, ...) used for era comparisons. |

## TEAMS

**Purpose:** One row per franchise code (30 teams) with its current division.

**Normalization (3NF):** Team name and division were repeated 47 times per team (once per season). They depend only on the team, so they live here. In the data each team has exactly one name and one division, so there is no partial or transitive dependency left.

**Keys:** Surrogate key team_id. team_code (ATL, BOS...) and team_name are both UNIQUE natural identifiers.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| team_id | NUMBER(10) | No | PK pk_teams | Surrogate key; stable even if a franchise is renamed. |
| team_code | VARCHAR2(3) | No | NOT NULL; UQ uq_teams_team_code; CK length = 3 | Three-letter franchise abbreviation from the raw data; used to map staging rows. |
| team_name | VARCHAR2(60) | No | NOT NULL; UQ uq_teams_team_name | Full franchise name for reports. |
| division_id | NUMBER(10) | Yes | FK fk_teams_divisions (ON DELETE SET NULL) | Nullable so a team can stay on record if a division is restructured. |
| is_active | NUMBER(1) | No | NOT NULL; DEFAULT 1; CK in (0,1) | Flag for active franchises. DEFAULT 1 because new teams are active. |

## PLAYERS

**Purpose:** One row per distinct player with a primary court position.

**Normalization (3NF):** Name and position depend only on the player, not on a season, so they are separated from the seasonal stat lines (removes the repeating group of seasons per player). Verified: each (code, name) pair has exactly one position and one legend flag.

**Keys:** Surrogate key player_id. The raw player_id column is NOT unique on its own (code P00001 is shared by 46 different names), so the natural key is the pair (source_player_code, player_name), made UNIQUE.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| player_id | NUMBER(10) | No | PK pk_players | Surrogate key. Needed because the raw ID is reused by several players. |
| source_player_code | VARCHAR2(10) | No | NOT NULL; part of UQ uq_players_code_name | Original ID from the dataset (P00001 ...). Kept for traceability to the raw file. |
| player_name | VARCHAR2(80) | No | NOT NULL; part of UQ | Player name from the dataset. Together with the code it identifies the player. |
| position_id | NUMBER(10) | Yes | FK fk_players_positions (ON DELETE SET NULL) | Primary position. Nullable so a player survives if a position is removed. |
| is_legend | NUMBER(1) | No | NOT NULL; DEFAULT 0; CK in (0,1) | Dataset flag for all-time greats. DEFAULT 0 for ordinary players. |
| created_at | TIMESTAMP | No | NOT NULL; DEFAULT SYSTIMESTAMP | Row creation time; supports auditing in Phase VI. |

## PLAYER_SEASON_STATS

**Purpose:** One row per player per season: the player's statistical line, awards and salary.

**Normalization (3NF):** Every column depends on the whole key (player, season). Player details moved to PLAYERS, season details to SEASONS, team details to TEAMS, so no partial or transitive dependency remains. Verified: the data has exactly one row per (player, season).

**Keys:** Surrogate key stat_id. UNIQUE (player_id, season_id) = a player has one stat line per season. This is also the table loaded 50,785 times.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| stat_id | NUMBER(10) | No | PK pk_player_season_stats | Surrogate key; other tables and the audit log refer to a stat line by this id. |
| player_id | NUMBER(10) | No | NOT NULL; FK fk_player_season_stats_players (ON DELETE CASCADE); part of UQ | Which player the line belongs to. |
| season_id | NUMBER(10) | No | NOT NULL; FK fk_player_season_stats_seasons (NO ACTION); part of UQ | Which season. |
| team_id | NUMBER(10) | No | NOT NULL; FK fk_player_season_stats_teams (NO ACTION) | Team the player played for that season. |
| age | NUMBER(2) | No | NOT NULL; CK 15-50 | Age that season; the check blocks impossible ages. |
| games_played | NUMBER(2) | No | NOT NULL; CK 0-82 | A regular season has 82 games, so more is impossible (rule from the proposal). |
| minutes_per_game | NUMBER(4,1) | Yes | CK 0-48 | Average minutes; a game has 48 regulation minutes. |
| points_per_game | NUMBER(5,1) | Yes | CK >= 0 | Average points; cannot be negative. |
| assists_per_game | NUMBER(5,1) | Yes | CK >= 0 | Average assists. |
| rebounds_per_game | NUMBER(5,1) | Yes | CK >= 0 | Average rebounds. |
| steals_per_game | NUMBER(5,1) | Yes | CK >= 0 | Average steals. |
| blocks_per_game | NUMBER(5,1) | Yes | CK >= 0 | Average blocks. |
| turnovers_per_game | NUMBER(5,1) | Yes | CK >= 0 | Average turnovers. |
| fg_pct | NUMBER(4,3) | Yes | CK 0-1 | Field goal percentage stored as a fraction (0.463); a percentage cannot exceed 1. The dataset has no FGM/FGA counts, so this check replaces the "made > attempted" rule. |
| fg3_pct | NUMBER(4,3) | Yes | CK 0-1 | Three-point percentage as a fraction. |
| ft_pct | NUMBER(4,3) | Yes | CK 0-1 | Free-throw percentage as a fraction. |
| plus_minus | NUMBER(5,1) | Yes | — | Team point differential while the player is on court; can be negative, so no check. |
| player_efficiency_rating | NUMBER(5,1) | Yes | — | PER, an advanced efficiency metric. |
| win_shares | NUMBER(5,1) | Yes | — | Estimated wins contributed. |
| box_plus_minus | NUMBER(5,2) | Yes | — | BPM, can be negative. |
| vorp | NUMBER(5,2) | Yes | — | Value over replacement player, can be negative. |
| salary_million_usd | NUMBER(6,2) | Yes | CK >= 0 | Salary in millions of USD; cannot be negative. |
| mvp_award | NUMBER(1) | No | NOT NULL; DEFAULT 0; CK in (0,1) | 1 if the player won MVP that season. |
| all_star | NUMBER(1) | No | NOT NULL; DEFAULT 0; CK in (0,1) | 1 if selected All-Star. |
| all_nba | NUMBER(1) | No | NOT NULL; DEFAULT 0; CK in (0,1) | 1 if named All-NBA. |
| dpoy_award | NUMBER(1) | No | NOT NULL; DEFAULT 0; CK in (0,1) | 1 if Defensive Player of the Year. |
| created_at | TIMESTAMP | No | NOT NULL; DEFAULT SYSTIMESTAMP | Load/insert time for auditing. |

## TEAM_SEASON_STATS

**Purpose:** One row per team per season: record, playoff result, efficiency ratings, payroll and attendance.

**Normalization (3NF):** All columns depend on the whole key (team, season). Team name/division moved to TEAMS and era to SEASONS. Exactly one row exists per team per season (30 x 47 = 1,410).

**Keys:** Surrogate key team_season_id. UNIQUE (team_id, season_id) = one record per team per season.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| team_season_id | NUMBER(10) | No | PK pk_team_season_stats | Surrogate key. |
| team_id | NUMBER(10) | No | NOT NULL; FK fk_team_season_stats_teams (NO ACTION); part of UQ | Which team. |
| season_id | NUMBER(10) | No | NOT NULL; FK fk_team_season_stats_seasons (NO ACTION); part of UQ | Which season. |
| wins | NUMBER(2) | No | NOT NULL; CK 0-82 | Regular-season wins. |
| losses | NUMBER(2) | No | NOT NULL; CK 0-82; CK wins + losses <= 82 | Regular-season losses. The table-level check stops a team playing more than 82 games. |
| win_pct | NUMBER(4,3) | No | NOT NULL; CK 0-1 | Winning fraction. |
| made_playoffs | NUMBER(1) | No | NOT NULL; DEFAULT 0; CK in (0,1) | 1 if the team reached the playoffs. |
| playoff_wins | NUMBER(2) | No | NOT NULL; DEFAULT 0; CK 0-16 | Playoff wins; 16 is the most a champion can win in a 4-round best-of-7 format. |
| won_championship | NUMBER(1) | No | NOT NULL; DEFAULT 0; CK in (0,1); CK champion must have made playoffs | 1 if the team won the title. |
| points_for | NUMBER(5,1) | Yes | CK >= 0 | Average points scored per game. |
| points_against | NUMBER(5,1) | Yes | CK >= 0 | Average points allowed per game. |
| pace | NUMBER(5,1) | Yes | — | Possessions per 48 minutes. |
| offensive_rating | NUMBER(5,1) | Yes | — | Points scored per 100 possessions. |
| defensive_rating | NUMBER(5,1) | Yes | — | Points allowed per 100 possessions. |
| net_rating | NUMBER(5,1) | Yes | — | Offensive minus defensive rating; can be negative. |
| three_point_attempt_pct | NUMBER(4,3) | Yes | CK 0-1 | Share of shots that are three-pointers. |
| true_shooting_pct | NUMBER(4,3) | Yes | CK 0-1 | Team true shooting percentage as a fraction. |
| payroll_million_usd | NUMBER(6,1) | Yes | CK >= 0 | Team payroll in millions of USD. |
| home_attendance_avg | NUMBER(6) | Yes | CK >= 0 | Average home attendance. |

## STAT_AUDIT_LOG

**Purpose:** Append-only log of every INSERT, UPDATE and DELETE on the stats tables. It is filled by triggers in Phase VI.

**Normalization (3NF):** One row per change event. Every column describes that single event, so it is in 3NF. It has no foreign keys on purpose: log rows must survive even when the audited row is deleted.

**Keys:** Surrogate key audit_id (identity). No natural key exists for an event.

| Column | Data type | Null? | Constraint | Why / description |
|---|---|---|---|---|
| audit_id | NUMBER(12) | No | PK pk_stat_audit_log | Surrogate key; the log can grow large so NUMBER(12). |
| table_name | VARCHAR2(30) | No | NOT NULL | Which table was changed. |
| operation | VARCHAR2(6) | No | NOT NULL; CK in (INSERT, UPDATE, DELETE) | Type of change. |
| record_id | NUMBER(12) | Yes | — | Primary key value of the changed row (no FK so deleted rows can be logged). |
| old_values | VARCHAR2(4000) | Yes | — | Row values before an UPDATE/DELETE. NULL for INSERT. |
| new_values | VARCHAR2(4000) | Yes | — | Row values after an INSERT/UPDATE. NULL for DELETE. |
| changed_by | VARCHAR2(128) | No | NOT NULL; DEFAULT USER | Database user who made the change. |
| changed_at | TIMESTAMP | No | NOT NULL; DEFAULT SYSTIMESTAMP | When the change happened. |

## Referential action rules (Oracle)

| Rule | Oracle support | What happens to child rows | When and why to apply it |
|---|---|---|---|
| ON DELETE CASCADE | Supported | When the parent row is deleted, all its child rows are deleted automatically. | When a child row has no meaning without its parent, such as stat lines of a deleted player. Use with care: one delete can remove many rows. |
| ON DELETE SET NULL | Supported (FK column must be nullable) | The child row stays and its FK column becomes NULL. | When the child is still valuable on its own, such as a team whose division was restructured. |
| NO ACTION (default) | Supported; this is what Oracle does when no clause is written. RESTRICT keyword is not supported. | The delete is rejected with ORA-02292 while child rows exist. | When history must never be lost, such as seasons and teams that stat lines point to. |
| ON UPDATE CASCADE | Not supported in Oracle | Not available. | See the key-update note below. |

## Foreign-key decision table

| Foreign key name | Child table | Parent table | Rule chosen | Why this rule |
|---|---|---|---|---|
| fk_teams_divisions | TEAMS | DIVISIONS | ON DELETE SET NULL | A franchise must stay on record if a division is reorganised. |
| fk_players_positions | PLAYERS | POSITIONS | ON DELETE SET NULL | A player stays on record if a position label is removed. |
| fk_player_season_stats_players | PLAYER_SEASON_STATS | PLAYERS | ON DELETE CASCADE | A stat line cannot exist without its player. Deleting a player is rare and is recorded by the Phase VI audit trigger. |
| fk_player_season_stats_seasons | PLAYER_SEASON_STATS | SEASONS | NO ACTION | A season with player history must never be deleted. |
| fk_player_season_stats_teams | PLAYER_SEASON_STATS | TEAMS | NO ACTION | Team history must not be lost. |
| fk_team_season_stats_teams | TEAM_SEASON_STATS | TEAMS | NO ACTION | Season records of a franchise must never be lost silently. |
| fk_team_season_stats_seasons | TEAM_SEASON_STATS | SEASONS | NO ACTION | Same reason as above. |

**Handling key updates without ON UPDATE CASCADE.** Primary keys here are identity surrogate keys that are never updated, so the problem does not arise for normal work. If a key ever had to change, Oracle rejects the update with ORA-02292 while children exist. The safe way is to insert the new parent row, update the child rows to point to it, then delete the old parent. A PL/SQL procedure can do all three steps in one transaction.

## Indexes (justification is in `database/ddl/03_indexes.sql`)
All index objects are stored in `nba_idx`.

| Index | Table (columns) | Justification |
|---|---|---|
| idx_teams_division_id | TEAMS (division_id) | FK index: joins to divisions and SET NULL deletes. |
| idx_players_position_id | PLAYERS (position_id) | FK index: joins to positions. |
| idx_player_season_stats_team_id | PLAYER_SEASON_STATS (team_id) | FK index: roster of a team. |
| idx_team_season_stats_season_id | TEAM_SEASON_STATS (season_id) | FK index: all teams of a season. |
| idx_player_season_stats_season_team (composite) | PLAYER_SEASON_STATS (season_id, team_id) | Typical filter is season then team; also serves the season_id FK. |
| idx_player_season_stats_ppg | PLAYER_SEASON_STATS (points_per_game DESC) | Scoring-leader ORDER BY. |
| idx_players_upper_name (function-based) | PLAYERS (UPPER(player_name)) | Case-insensitive name search in the Streamlit app. |
| uq_* indexes (8, automatic) | all tables | Created by UNIQUE constraints, stored in nba_idx. `uq_player_season_stats_player_season` serves the player FK and `uq_team_season_stats_team_season` serves the team FK. |

## Views
| View | Type | Purpose |
|---|---|---|
| vw_player_season_report | Reporting (5-table join) | Readable player/season/team lines. |
| vw_season_scoring_summary | Summary (GROUP BY season) | League scoring and efficiency trend per season. |
| vw_team_franchise_summary | Summary (GROUP BY team) | All-time wins and titles per franchise. |
| vw_championship_history | Protected: WITH READ ONLY | Published champions list; no changes allowed through it. |
| vw_qualified_player_stats | Protected: WITH CHECK OPTION | Writes through the view must keep games_played >= 41. |
