-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- History of player trades. Written by trade_player in the SAME transaction as the team change.
CREATE TABLE player_trade_log (
  trade_id     NUMBER GENERATED ALWAYS AS IDENTITY CONSTRAINT pk_player_trade_log PRIMARY KEY,
  player_id    NUMBER(10) NOT NULL CONSTRAINT fk_player_trade_log_players REFERENCES players(player_id),
  season_id    NUMBER(10) NOT NULL,
  from_team_id NUMBER(10) NOT NULL,
  to_team_id   NUMBER(10) NOT NULL,
  trade_date   DATE DEFAULT SYSDATE NOT NULL
) TABLESPACE nba_data;

CREATE INDEX idx_player_trade_log_player_id ON player_trade_log(player_id) TABLESPACE nba_idx;
