-- Name    : Ahmed Adam
-- Student : 28865
-- Group   : B
-- Project : NBA Players Stats System (nba)
SET LINESIZE 200 PAGESIZE 100
COLUMN name FORMAT A30
COLUMN username FORMAT A15
COLUMN tablespace_name FORMAT A12
COLUMN file_name FORMAT A60

-- 1) PDB exists and is open  (run in CDB$ROOT)
SELECT name, open_mode, SYSDATE AS checked_at FROM v$pdbs;

-- 2) Admin user's default and temporary tablespaces (run in the PDB)
SELECT SYS_CONTEXT('USERENV','CON_NAME') AS pdb, username,
       default_tablespace, temporary_tablespace
FROM   dba_users WHERE username = 'AHMED_ADMIN';

-- 3) Each tablespace: size, autoextend, max size
SELECT tablespace_name, file_name,
       ROUND(bytes/1024/1024)    AS size_mb,
       autoextensible,
       ROUND(maxbytes/1024/1024) AS max_mb,
       ROUND(increment_by * (SELECT value FROM v$parameter WHERE name='db_block_size')/1024/1024) AS next_mb
FROM   dba_data_files
WHERE  tablespace_name IN ('NBA_DATA','NBA_IDX')
UNION ALL
SELECT tablespace_name, file_name,
       ROUND(bytes/1024/1024), autoextensible, ROUND(maxbytes/1024/1024),
       ROUND(increment_by * (SELECT value FROM v$parameter WHERE name='db_block_size')/1024/1024)
FROM   dba_temp_files
WHERE  tablespace_name = 'NBA_TEMP';

-- 4) Archive log mode (the CDB-wide setting)
SELECT name, log_mode FROM v$database;

-- 5) Quotas
SELECT tablespace_name, max_bytes, username FROM dba_ts_quotas WHERE username = 'AHMED_ADMIN';
