-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
ALTER TABLE divisions ADD CONSTRAINT uq_divisions_conf_name UNIQUE (conference, division_name)
  USING INDEX TABLESPACE nba_idx ENABLE VALIDATE;
ALTER TABLE positions ADD CONSTRAINT uq_positions_position_code UNIQUE (position_code)
  USING INDEX TABLESPACE nba_idx ENABLE VALIDATE;
ALTER TABLE seasons ADD CONSTRAINT uq_seasons_season_year UNIQUE (season_year)
  USING INDEX TABLESPACE nba_idx ENABLE VALIDATE;
ALTER TABLE teams ADD CONSTRAINT uq_teams_team_code UNIQUE (team_code)
  USING INDEX TABLESPACE nba_idx ENABLE VALIDATE;
ALTER TABLE teams ADD CONSTRAINT uq_teams_team_name UNIQUE (team_name)
  USING INDEX TABLESPACE nba_idx ENABLE VALIDATE;
ALTER TABLE players ADD CONSTRAINT uq_players_code_name UNIQUE (source_player_code, player_name)
  USING INDEX TABLESPACE nba_idx ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT uq_player_season_stats_player_season UNIQUE (player_id, season_id)
  USING INDEX TABLESPACE nba_idx ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT uq_team_season_stats_team_season UNIQUE (team_id, season_id)
  USING INDEX TABLESPACE nba_idx ENABLE VALIDATE;

-- FOREIGN KEY constraints
ALTER TABLE teams ADD CONSTRAINT fk_teams_divisions
  FOREIGN KEY (division_id) REFERENCES divisions (division_id) ON DELETE SET NULL ENABLE VALIDATE;
ALTER TABLE players ADD CONSTRAINT fk_players_positions
  FOREIGN KEY (position_id) REFERENCES positions (position_id) ON DELETE SET NULL ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT fk_player_season_stats_players
  FOREIGN KEY (player_id) REFERENCES players (player_id) ON DELETE CASCADE ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT fk_player_season_stats_seasons
  FOREIGN KEY (season_id) REFERENCES seasons (season_id)  ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT fk_player_season_stats_teams
  FOREIGN KEY (team_id) REFERENCES teams (team_id)  ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT fk_team_season_stats_teams
  FOREIGN KEY (team_id) REFERENCES teams (team_id)  ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT fk_team_season_stats_seasons
  FOREIGN KEY (season_id) REFERENCES seasons (season_id)  ENABLE VALIDATE;

-- CHECK constraints
ALTER TABLE divisions ADD CONSTRAINT ck_divisions_conference
  CHECK (conference IN ('East','West')) ENABLE VALIDATE;
ALTER TABLE seasons ADD CONSTRAINT ck_seasons_season_year
  CHECK (season_year BETWEEN 1946 AND 2100) ENABLE VALIDATE;
ALTER TABLE teams ADD CONSTRAINT ck_teams_team_code
  CHECK (LENGTH(team_code) = 3) ENABLE VALIDATE;
ALTER TABLE teams ADD CONSTRAINT ck_teams_is_active
  CHECK (is_active IN (0,1)) ENABLE VALIDATE;
ALTER TABLE players ADD CONSTRAINT ck_players_is_legend
  CHECK (is_legend IN (0,1)) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_age
  CHECK (age BETWEEN 15 AND 50) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_games_played
  CHECK (games_played BETWEEN 0 AND 82) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_minutes_per_game
  CHECK (minutes_per_game BETWEEN 0 AND 48) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_points_per_game
  CHECK (points_per_game >= 0) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_assists_per_game
  CHECK (assists_per_game >= 0) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_rebounds_per_game
  CHECK (rebounds_per_game >= 0) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_steals_per_game
  CHECK (steals_per_game >= 0) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_blocks_per_game
  CHECK (blocks_per_game >= 0) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_turnovers_per_game
  CHECK (turnovers_per_game >= 0) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_fg_pct
  CHECK (fg_pct BETWEEN 0 AND 1) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_fg3_pct
  CHECK (fg3_pct BETWEEN 0 AND 1) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_ft_pct
  CHECK (ft_pct BETWEEN 0 AND 1) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_salary_million_usd
  CHECK (salary_million_usd >= 0) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_mvp_award
  CHECK (mvp_award IN (0,1)) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_all_star
  CHECK (all_star IN (0,1)) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_all_nba
  CHECK (all_nba IN (0,1)) ENABLE VALIDATE;
ALTER TABLE player_season_stats ADD CONSTRAINT ck_player_season_stats_dpoy_award
  CHECK (dpoy_award IN (0,1)) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_wins
  CHECK (wins BETWEEN 0 AND 82) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_losses
  CHECK (losses BETWEEN 0 AND 82) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_record
  CHECK (wins + losses <= 82) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_win_pct
  CHECK (win_pct BETWEEN 0 AND 1) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_made_playoffs
  CHECK (made_playoffs IN (0,1)) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_playoff_wins
  CHECK (playoff_wins BETWEEN 0 AND 16) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_won_championship
  CHECK (won_championship IN (0,1)) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_champion
  CHECK (won_championship = 0 OR made_playoffs = 1) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_points_for
  CHECK (points_for >= 0) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_points_against
  CHECK (points_against >= 0) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_three_point_attempt_pct
  CHECK (three_point_attempt_pct BETWEEN 0 AND 1) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_true_shooting_pct
  CHECK (true_shooting_pct BETWEEN 0 AND 1) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_payroll_million_usd
  CHECK (payroll_million_usd >= 0) ENABLE VALIDATE;
ALTER TABLE team_season_stats ADD CONSTRAINT ck_team_season_stats_home_attendance_avg
  CHECK (home_attendance_avg >= 0) ENABLE VALIDATE;
ALTER TABLE stat_audit_log ADD CONSTRAINT ck_stat_audit_log_operation
  CHECK (operation IN ('INSERT','UPDATE','DELETE')) ENABLE VALIDATE;

-- Confirm everything is ENABLED and VALIDATED and that no SYS_C names exist
SET LINESIZE 200
COLUMN constraint_name FORMAT A48
COLUMN table_name FORMAT A22
SELECT constraint_name, constraint_type, table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('DIVISIONS','POSITIONS','SEASONS','TEAMS','PLAYERS','PLAYER_SEASON_STATS','TEAM_SEASON_STATS','STAT_AUDIT_LOG')
ORDER  BY table_name, constraint_type, constraint_name;

SELECT COUNT(*) AS system_named_constraints FROM user_constraints WHERE constraint_name LIKE 'SYS\_C%' ESCAPE '\';
