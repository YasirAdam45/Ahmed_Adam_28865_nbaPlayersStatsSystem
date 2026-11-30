-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- LOOKUP function. Name -> player_id (case-insensitive).
CREATE OR REPLACE FUNCTION get_player_id (
  p_player_name IN players.player_name%TYPE
) RETURN players.player_id%TYPE
IS
  v_id players.player_id%TYPE;
BEGIN
  SELECT player_id INTO v_id
  FROM players
  WHERE UPPER(player_name) = UPPER(TRIM(p_player_name));
  RETURN v_id;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20001, 'Unknown player: ' || p_player_name);
  WHEN TOO_MANY_ROWS THEN
    RAISE_APPLICATION_ERROR(-20002, 'More than one player named ' || p_player_name || '. Use the player id.');
END get_player_id;
/
SHOW ERRORS
