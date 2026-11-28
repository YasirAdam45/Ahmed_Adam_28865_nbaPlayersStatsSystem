-- Name    : Ahmed Adam
-- Student : 28865
-- Group   : B
-- Project : NBA Players Stats System (nba)
SET VERIFY OFF
COLUMN dir NEW_VALUE dbf_dir NOPRINT
SELECT REGEXP_REPLACE(name, '[^/\\]+$', '') AS dir
FROM   v$datafile
WHERE  UPPER(name) LIKE '%SYSTEM%' AND ROWNUM = 1;

-- Data tablespace
CREATE TABLESPACE nba_data
  DATAFILE '&dbf_dir.nba_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

-- Index tablespace
CREATE TABLESPACE nba_idx
  DATAFILE '&dbf_dir.nba_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Temporary tablespace
CREATE TEMPORARY TABLESPACE nba_temp
  TEMPFILE '&dbf_dir.nba_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

-- Defaults and quotas for the admin user
ALTER USER ahmed_admin DEFAULT TABLESPACE nba_data;
ALTER USER ahmed_admin TEMPORARY TABLESPACE nba_temp;
ALTER USER ahmed_admin QUOTA UNLIMITED ON nba_data;
ALTER USER ahmed_admin QUOTA UNLIMITED ON nba_idx;
