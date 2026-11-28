
-- Name    : Ahmed Adam
-- Student : 28865
-- Group   : B
-- Project : NBA Players Stats System (nba)

ALTER SESSION SET CONTAINER = b_28865_ahmed_nba_db;
SHOW CON_NAME;


CREATE USER ahmed_admin IDENTIFIED BY ahmed;
GRANT DBA TO ahmed_admin;
GRANT CREATE SESSION TO ahmed_admin;


ALTER SESSION SET CONTAINER = b_28865_ahmed_nba_db;
ALTER USER ahmed_admin IDENTIFIED BY ahmed ACCOUNT UNLOCK;