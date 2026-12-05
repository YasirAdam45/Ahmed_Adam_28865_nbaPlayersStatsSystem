-- ---------------------------------------------------------------------------
-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System
-- ---------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE update_player_stat (
    p_player_id IN NUMBER,
    p_season_id IN NUMBER,
    p_stat      IN VARCHAR2,   -- POINTS, REBOUNDS, ASSISTS, STEALS or BLOCKS
    p_value     IN NUMBER
) AS
    v_stat  VARCHAR2(10) := UPPER(TRIM(p_stat));
    v_max   NUMBER;
BEGIN
    v_max := CASE v_stat
                 WHEN 'POINTS'   THEN 60
                 WHEN 'REBOUNDS' THEN 30
                 WHEN 'ASSISTS'  THEN 20
                 WHEN 'STEALS'   THEN 6
                 WHEN 'BLOCKS'   THEN 6
             END;

    IF v_max IS NULL THEN
        RAISE_APPLICATION_ERROR(-20032, 'Unknown statistic: ' || p_stat);
    END IF;
    IF p_value IS NULL OR p_value < 0 OR p_value > v_max THEN
        RAISE_APPLICATION_ERROR(-20030,
            v_stat || ' per game must be between 0 and ' || v_max);
    END IF;

    UPDATE player_season_stats
       SET points_per_game   = CASE WHEN v_stat = 'POINTS'   THEN p_value ELSE points_per_game   END,
           rebounds_per_game = CASE WHEN v_stat = 'REBOUNDS' THEN p_value ELSE rebounds_per_game END,
           assists_per_game  = CASE WHEN v_stat = 'ASSISTS'  THEN p_value ELSE assists_per_game  END,
           steals_per_game   = CASE WHEN v_stat = 'STEALS'   THEN p_value ELSE steals_per_game   END,
           blocks_per_game   = CASE WHEN v_stat = 'BLOCKS'   THEN p_value ELSE blocks_per_game   END
     WHERE player_id = p_player_id
       AND season_id = p_season_id;

    IF SQL%ROWCOUNT = 0 THEN
        RAISE_APPLICATION_ERROR(-20031, 'No stat line found for this player and season');
    END IF;
END update_player_stat;
/

SHOW ERRORS PROCEDURE update_player_stat

GRANT EXECUTE ON update_player_stat TO nba_app;
