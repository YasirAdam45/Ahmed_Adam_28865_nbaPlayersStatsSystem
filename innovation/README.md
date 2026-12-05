# Innovation: Streamlit user interface for the NBA Players Stats System

**Author:** Ahmed Adam | **Student ID:** 28865 | **Group:** B
**Option chosen (Phase 0):** User interface
**Tool and versions:** Python 3.12, Streamlit 1.39.0, python-oracledb 2.5.0 (thin mode, no Oracle Client needed), pandas 2.2.3. Exact versions are in `requirements.txt`.
**Database:** Oracle PDB `b_28865_ahmed_nba_db`, schema `AHMED_ADMIN`

## What it does
A web app that reads the live Oracle data and calls PL/SQL in the database. It contains no business rules; the PL/SQL package and the Phase VI triggers enforce them.

A sidebar menu switches between four pages:

| Menu page | What the user sees | Oracle objects used |
|---|---|---|
| Season overview | League average points per game; top 10 players for any statistic (bar chart and table, ranked with the `RANK()` window function); the leader of every statistic at a glance | `PLAYER_SEASON_STATS`, `PLAYERS`, `TEAMS`, `SEASONS`, function `nba_players_pkg.league_avg_ppg` |
| Compare players | Choose 2 to 4 players and any statistics. Grouped bar charts of career averages (per-game stats, shooting percentages and advanced metrics each on their own axis), a line chart of a statistic by season, a scatter plot of two statistics, and a best-season table | `PLAYER_SEASON_STATS`, `PLAYERS`, `SEASONS`, `TEAMS` |
| Actions | Choose a player, a season and a statistic (points, rebounds, assists, steals or blocks per game) and update its value with `update_player_stat` | procedure `update_player_stat` |
| Audit log | Latest ALLOWED and DENIED attempts, and the latest data changes | `RULE_AUDIT_LOG`, `STAT_AUDIT_LOG` |

Players are identified by player ID (the label also shows the source code), because 600 names in the data belong to more than one ID.

## How the rules still apply
Both actions change data. On a weekday or holiday the Phase VI trigger denies it, the app shows the Oracle error message, and a DENIED row appears in `RULE_AUDIT_LOG`. The app cannot bypass this because it only has the privileges below.

## Connect the app to the PDB
1. As `ahmed_admin` (connected to the PDB, `SHOW CON_NAME` must show `B_28865_AHMED_NBA_DB`), create the limited app user:
```sql
CREATE USER nba_app IDENTIFIED BY "<your_password>" QUOTA 0 ON users;
GRANT CREATE SESSION TO nba_app;
GRANT SELECT ON ahmed_admin.players TO nba_app;
GRANT SELECT ON ahmed_admin.player_season_stats TO nba_app;
GRANT SELECT ON ahmed_admin.teams TO nba_app;
GRANT SELECT ON ahmed_admin.seasons TO nba_app;
GRANT SELECT ON ahmed_admin.stat_audit_log TO nba_app;
GRANT SELECT ON ahmed_admin.rule_audit_log TO nba_app;
GRANT EXECUTE ON ahmed_admin.nba_players_pkg TO nba_app;
GRANT EXECUTE ON ahmed_admin.update_player_stat TO nba_app;
```
The app does not run as `ahmed_admin` or with the DBA role.

2. Set the connection variables in PowerShell (single quotes, so special characters are kept). Use placeholders here; never commit real values:
```powershell
$env:ORA_USER='nba_app'
$env:ORA_PASSWORD='<your_password>'
$env:ORA_DSN='localhost:1521/b_28865_ahmed_nba_db'
$env:ORA_SCHEMA='AHMED_ADMIN'
```

## Run
```powershell
cd innovation
python -m venv venv
venv\Scripts\Activate.ps1
pip install -r requirements.txt
streamlit run app.py
```
Open http://localhost:8501. The variables only last for the terminal window where they were set.

## Security
- Credentials come from environment variables and are never stored in the code or in GitHub (`.env` and `venv/` are in `.gitignore`; only `.env.example` with placeholders is committed).
- Every query uses bind variables, so SQL injection input is treated as plain text.
- The app user has `SELECT` on six tables and `EXECUTE` on one package. It cannot insert, update or delete directly, so it cannot get around the PL/SQL rules.
- Oracle errors are caught and shown as a short message instead of a stack trace.

## Common errors
| Error | Cause and fix |
|---|---|
| `ORA-01017` | Wrong user or password, or the variables were not set in this terminal. Reset with `ALTER USER nba_app IDENTIFIED BY "<new_password>" ACCOUNT UNLOCK;` |
| `ORA-12514` | The service name in `ORA_DSN` is wrong. Check with `SELECT name FROM v$services;` |
| `ORA-00942` | A table is missing a `GRANT` to `nba_app`, or `ORA_SCHEMA` is not set to `AHMED_ADMIN` |
| `ORA-00904` | A column name in `app.py` does not match the table; check with `DESC` |

## Screenshots (`innovation/screenshots/`)
Add these before submitting, each showing the app and the PDB name where possible:
- [ ] `01_browse_seasons.png`
- [ ] `02_compare_players.png`
- [ ] `03_recalc_allowed.png` (weekend or holiday)
- [ ] `04_recalc_denied_weekday.png`
- [ ] `05_audit_log_denied_row.png`
- [ ] `06_nba_app_blocked_delete.png` (user without privileges blocked)