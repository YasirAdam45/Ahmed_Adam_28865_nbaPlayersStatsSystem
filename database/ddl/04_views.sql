-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

-- 1) REPORTING view: joins five tables into one readable result
CREATE OR REPLACE VIEW vw_player_season_report AS
SELECT pl.player_name, pos.position_code, se.season_year, se.era_name,
       t.team_code, t.team_name, pss.age, pss.games_played,
       pss.points_per_game, pss.assists_per_game, pss.rebounds_per_game,
       pss.player_efficiency_rating, pss.salary_million_usd, pss.all_star
FROM   player_season_stats pss
JOIN   players pl       ON pl.player_id   = pss.player_id
LEFT JOIN positions pos ON pos.position_id = pl.position_id
JOIN   seasons se       ON se.season_id   = pss.season_id
JOIN   teams t          ON t.team_id      = pss.team_id;

-- 2) SUMMARY view: GROUP BY season (league scoring trend)
CREATE OR REPLACE VIEW vw_season_scoring_summary AS
SELECT se.season_year, se.era_name,
       COUNT(*)                                   AS player_lines,
       ROUND(AVG(pss.points_per_game), 2)         AS avg_ppg,
       MAX(pss.points_per_game)                   AS max_ppg,
       ROUND(AVG(pss.player_efficiency_rating),2) AS avg_per,
       SUM(pss.all_star)                          AS all_stars
FROM   player_season_stats pss
JOIN   seasons se ON se.season_id = pss.season_id
GROUP  BY se.season_year, se.era_name;

-- 2b) SUMMARY view: GROUP BY franchise (all-time team record)
CREATE OR REPLACE VIEW vw_team_franchise_summary AS
SELECT t.team_code, t.team_name,
       COUNT(*)                     AS seasons_played,
       SUM(ts.wins)                 AS total_wins,
       SUM(ts.losses)               AS total_losses,
       ROUND(AVG(ts.win_pct), 3)    AS avg_win_pct,
       SUM(ts.won_championship)     AS titles
FROM   team_season_stats ts
JOIN   teams t ON t.team_id = ts.team_id
GROUP  BY t.team_code, t.team_name;

-- 3) PROTECTED view WITH READ ONLY: champions list is published for analysts; nobody may change data through it
CREATE OR REPLACE VIEW vw_championship_history AS
SELECT se.season_year, t.team_name, ts.wins, ts.losses, ts.net_rating
FROM   team_season_stats ts
JOIN   seasons se ON se.season_id = ts.season_id
JOIN   teams t    ON t.team_id    = ts.team_id
WHERE  ts.won_championship = 1
WITH READ ONLY;

-- 4) PROTECTED view WITH CHECK OPTION: only "qualified" lines (41+ games) can be inserted or updated through it
CREATE OR REPLACE VIEW vw_qualified_player_stats AS
SELECT stat_id, player_id, season_id, team_id, age, games_played, points_per_game
FROM   player_season_stats
WHERE  games_played >= 41
WITH CHECK OPTION CONSTRAINT ck_vw_qualified_games;
-- Why: WITH READ ONLY protects published history completely. WITH CHECK OPTION lets the app write through
-- the view but stops anyone from creating a row that the view itself would hide.
