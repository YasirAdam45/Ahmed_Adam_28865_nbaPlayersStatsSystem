-- Name    : Ahmed Adam
-- Student : 28865
-- Group   : B
-- Project : NBA Players Stats System (nba)
SHOW CON_NAME;
CREATE PLUGGABLE DATABASE b_28865_ahmed_nba_db
  ADMIN USER pdb_tmp_admin IDENTIFIED BY "Tmp_Admin_2026"
  FILE_NAME_CONVERT = ('pdbseed', 'b_28865_ahmed_nba_db');
  
ALTER PLUGGABLE DATABASE b_28865_ahmed_nba_db OPEN;
ALTER PLUGGABLE DATABASE b_28865_ahmed_nba_db SAVE STATE;

SELECT name, open_mode FROM v$pdbs WHERE name = UPPER('b_28865_ahmed_nba_db');
SELECT con_name, state FROM dba_pdb_saved_states WHERE con_name = UPPER('b_28865_ahmed_nba_db');
