-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System
-- ==========================================================
-- Purpose: configuration table so business limits are NOT hard-coded in PL/SQL.
CREATE TABLE app_config (
  config_key   VARCHAR2(50)  CONSTRAINT pk_app_config PRIMARY KEY,
  config_value VARCHAR2(100) CONSTRAINT nn_app_config_value NOT NULL,
  description  VARCHAR2(200)
) TABLESPACE nba_data;

INSERT INTO app_config VALUES ('MAX_GAMES',         '82', 'Maximum games in a regular season');
INSERT INTO app_config VALUES ('MIN_GAMES_LEADER',  '58', 'Minimum games to qualify as a league leader');
INSERT INTO app_config VALUES ('MAX_MPG',           '48', 'Maximum possible minutes per game');
COMMIT;
