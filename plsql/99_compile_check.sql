-- Name       : Ahmed Adam
-- Student ID : 28865
-- Group      : B
-- Project    : NBA Players Stats System

-- Proof that every object compiled (design question 7).
SELECT object_name, object_type, status
FROM   user_objects
WHERE  object_type IN ('PROCEDURE','FUNCTION','PACKAGE','PACKAGE BODY')
ORDER  BY object_type, object_name;

SELECT name, type, line, text FROM user_errors ORDER BY name, sequence;   -- expect: no rows
