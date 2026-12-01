-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 

CREATE ROLE nba_viewer_role;
CREATE ROLE nba_clerk_role;

-- Viewer: read-only, reporting views only (no base tables, no audit table).
GRANT SELECT ON vw_team_season_summary  TO nba_viewer_role;
GRANT SELECT ON vw_season_leaders       TO nba_viewer_role;
GRANT SELECT ON vw_player_season_detail TO nba_viewer_role;
GRANT SELECT ON vw_rule_audit_summary   TO nba_viewer_role;

-- Clerk: reads the same views and changes data ONLY through the package.
-- No INSERT/UPDATE/DELETE on any table. The package runs with its owner's rights,
-- so the restriction triggers still fire.
GRANT nba_viewer_role TO nba_clerk_role;
GRANT EXECUTE ON nba_players_pkg TO nba_clerk_role;

CREATE USER nba_viewer   IDENTIFIED BY "ChangeMe_viewer1"   DEFAULT TABLESPACE users QUOTA 0 ON users;
CREATE USER nba_clerk    IDENTIFIED BY "ChangeMe_clerk1"    DEFAULT TABLESPACE users QUOTA 0 ON users;
CREATE USER nba_intruder IDENTIFIED BY "ChangeMe_intruder1" DEFAULT TABLESPACE users QUOTA 0 ON users;

GRANT CREATE SESSION TO nba_viewer, nba_clerk, nba_intruder;
GRANT nba_viewer_role TO nba_viewer;
GRANT nba_clerk_role  TO nba_clerk;
-- nba_intruder gets CREATE SESSION only: used to prove an unprivileged user is blocked.

-- Evidence for the report (screenshot):
SELECT grantee, privilege, table_name FROM dba_tab_privs
WHERE grantee IN ('NBA_VIEWER_ROLE','NBA_CLERK_ROLE') ORDER BY grantee, table_name;
SELECT grantee, granted_role FROM dba_role_privs
WHERE grantee IN ('NBA_VIEWER','NBA_CLERK','NBA_INTRUDER','NBA_CLERK_ROLE');
