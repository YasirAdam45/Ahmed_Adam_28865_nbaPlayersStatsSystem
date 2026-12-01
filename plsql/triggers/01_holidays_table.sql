-- Name: Ahmed Adam 
-- Student ID: 28865
-- Group: B
-- Project: NBA Players Stats System 


CREATE TABLE holidays (
  holiday_id   NUMBER GENERATED ALWAYS AS IDENTITY,
  holiday_date DATE          NOT NULL,
  holiday_name VARCHAR2(100) NOT NULL,
  CONSTRAINT pk_holidays PRIMARY KEY (holiday_id),
  CONSTRAINT uq_holidays_holiday_date UNIQUE (holiday_date),
  CONSTRAINT ck_holidays_holiday_date CHECK (holiday_date = TRUNC(holiday_date))
);

-- Fixed-date Rwandan public holidays. Add movable ones (Good Friday, Easter Monday,
-- Eid) each year, and verify every date before you submit.
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2026-12-26', 'Boxing Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-01', 'New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-01-02', 'Day after New Year''s Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-02-01', 'Heroes Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-04-07', 'Genocide Memorial Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-05-01', 'Labour Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-01', 'Independence Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-07-04', 'Liberation Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-08-15', 'Assumption Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-12-25', 'Christmas Day');
INSERT INTO holidays (holiday_date, holiday_name) VALUES (DATE '2027-12-26', 'Boxing Day');
COMMIT;

SELECT holiday_date, TO_CHAR(holiday_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH') AS day_name, holiday_name
FROM holidays ORDER BY holiday_date;
