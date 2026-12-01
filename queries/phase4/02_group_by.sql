-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System (Ahmed_Adam_28865_nbaPlayesStatsSystem)

-- Q1: Average scoring per season
SELECT se.season_year, ROUND(AVG(pss.points_per_game),2) AS avg_ppg, COUNT(*) AS lines
FROM   player_season_stats pss JOIN seasons se ON se.season_id = pss.season_id
GROUP  BY se.season_year ORDER BY se.season_year;

-- Q2: Players per position and average efficiency
SELECT pos.position_name, COUNT(*) AS players
FROM   players pl JOIN positions pos ON pos.position_id = pl.position_id
GROUP  BY pos.position_name ORDER BY players DESC;

-- Q3: Titles and wins per team, only teams with at least 3 titles (HAVING)
SELECT t.team_name, SUM(ts.won_championship) AS titles, SUM(ts.wins) AS total_wins
FROM   team_season_stats ts JOIN teams t ON t.team_id = ts.team_id
GROUP  BY t.team_name HAVING SUM(ts.won_championship) >= 3
ORDER  BY titles DESC;

-- Q4: Average payroll and wins per era
SELECT se.era_name, ROUND(AVG(ts.payroll_million_usd),1) AS avg_payroll, ROUND(AVG(ts.wins),1) AS avg_wins
FROM   team_season_stats ts JOIN seasons se ON se.season_id = ts.season_id
GROUP  BY se.era_name ORDER BY MIN(se.season_year);
