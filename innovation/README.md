# Innovation: Streamlit user interface for the NBA Players Stats System

**Author:** Ahmed Adam | **Student ID:** 28865 | **Group:** B
**Option chosen (Phase 0):** User interface
**Tool and versions:** Python 3.12, Streamlit 1.39.0, python-oracledb 2.5.0 (thin mode, no Oracle Client needed), pandas 2.2.3. Exact versions are in `requirements.txt`.
**Database:** Oracle PDB `b_28865_ahmed_nba_db`, schema `AHMED_ADMIN`

## What it does
A web app that reads the live Oracle data and calls PL/SQL in the database. It contains no business rules; the PL/SQL package and the Phase VI triggers enforce them.

| Tab | What the user sees | Oracle objects used |
|---|---|---|
| Browse seasons | Top 25 scorers of a chosen season, plus the league average points per game | `PLAYER_SEASON_STATS`, `PLAYERS`, `TEAMS`, `SEASONS`, function `nba_players_pkg.league_avg_ppg` |
| Compare players | Two players' points per game across seasons (chart and table) | `PLAYER_SEASON_STATS`, `PLAYERS`, `SEASONS` |
| Actions | "Run recalculation" button that calls `nba_players_pkg.recalc_win_pct` for a season and shows the rows updated | procedure `recalc_win_pct` |
| Audit log | Latest ALLOWED and DENIED attempts, and the latest data changes | `RULE_AUDIT_LOG`, `STAT_AUDIT_LOG` |

The Actions tab also holds an "Add stat line" form. It only works if your database has a matching add procedure; the current `nba_players_pkg` does not contain one, so this form is not part of the demo.

## How the rules still apply
The recalculation changes data. On a weekday or holiday the Phase VI trigger denies it, the app shows the Oracle error message, and a DENIED row appears in `RULE_AUDIT_LOG`. The app cannot bypass this because it only has the privileges below.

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
