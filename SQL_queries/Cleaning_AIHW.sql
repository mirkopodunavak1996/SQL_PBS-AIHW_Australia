-- Questions before importing data:

/* 
1. Which sheet holds the data you want, rather than notes or a contents page?
Table 1 holds the data

2. Where does the table start and end? Look for title rows above the header, and totals or footnotes below the data.
Column names are in row 2 below the header. It finishes in cell 202045, below that are the totals for erach column

3. What does one row represent? Say it in one sentence, such as "one row is one ___ in one ___".
One row shows Health expenditure by disease group, condition, age group, sex and area of expenditure, Australia, 
current and constant prices, 2020–21

4. Which cells would break a numeric column? Look for symbols, text placeholders and footnote markers.
n.p = Expenditure less than $100
n.a = Not applicable 
nec = Not elsewhere classified

*/


-- Step 0: Importing data

SHOW TABLES;

DESCRIBE SELECT * FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/AIHW/AIHW-HWE-106-Health-system-spending-on-disease-and-injury-in-Australia-2020-21.csv', skip = 1);

SELECT * FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/AIHW/AIHW-HWE-106-Health-system-spending-on-disease-and-injury-in-Australia-2020-21.csv', skip = 1);

SELECT COUNT(*) FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/AIHW/AIHW-HWE-106-Health-system-spending-on-disease-and-injury-in-Australia-2020-21.csv', skip = 1);

CREATE OR REPLACE TABLE AIHW_raw_20_21 AS
SELECT * FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/AIHW/AIHW-HWE-106-Health-system-spending-on-disease-and-injury-in-Australia-2020-21.csv', skip = 1);

SELECT * FROM AIHW_raw_20_21;

SELECT COUNT(*) FROM AIHW_raw_20_21;

--- Step 1: DELETE last row ---

/* Sorting and limiting (ORDER BY, LIMIT)
Filtering with WHERE
DELETE
COUNT

Find the label in the totals row, test your WHERE with a SELECT, delete, then count. Tell me the label and the count.*/


-- It is not present only in the last row, so I have to filter multiple columns to select the "totals" row
SELECT * FROM AIHW_raw_20_21
WHERE "BoD conditions" = 'All conditions';


-- Select multiple value columns to find the 'totals' row
SELECT *
FROM AIHW_raw_20_21
WHERE "BoD conditions" = 'All conditions'
  AND "Broad area" = 'All areas'
  AND "Areas of expenditure" = 'All areas'
  AND "Sex" = 'Total Persons'
  AND "Age groups" = 'All ages'
  AND "BoD group" = 'All groups';

-- Delete the selected row
DELETE FROM AIHW_raw_20_21
WHERE "BoD conditions" = 'All conditions'
  AND "Broad area" = 'All areas'
  AND "Areas of expenditure" = 'All areas'
  AND "Sex" = 'Total Persons'
  AND "Age groups" = 'All ages'
  AND "BoD group" = 'All groups';

-- COUNT to check row was deleted
SELECT COUNT(*) FROM AIHW_raw_20_21;

--- Step 2: Check columns and data type in the table

DESCRIBE FROM AIHW_raw_20_21;
-- All the columns are varchar, so the expenditure columns have to be changed to numeric ones

-- Look at the first 10 rows to have an idea of the table
SELECT * FROM AIHW_raw_20_21
LIMIT 10;

-- Step 3: Change column names to delete backspace

-- Change column names and create table
CREATE TABLE AIHW_clean_20_21 AS 
SELECT "BoD conditions" as bod_conditions, "Broad area" as broad_area,
"Areas of expenditure" as areas_of_expenditure,
"Sex" as sex, "Age groups" as age_groups, "BoD group" as bod_group,
"Total expenditure $ (current prices)" as total_expenditure_currentprices,
"Total expenditure per 100,000 population $ (current prices)" as total_expenditure_per100000_currentprices,
"Total expenditure $ (constant prices)" as total_expenditure_constantprices,
"Total expenditure per 100,000 population $ (constant prices)" as total_expenditure_per100000_constantprices 
FROM AIHW_raw_20_21;

-- Check table with new column names
DESCRIBE SELECT * FROM AIHW_clean_20_21;


-- Managing numeric columns

-- 1. Total_expenditure_currentprices

-- Check distinct values for numerical columns
SELECT DISTINCT total_expenditure_currentprices
FROM AIHW_clean_20_21;

-- Delete commas
UPDATE AIHW_clean_20_21
SET total_expenditure_currentprices = REPLACE (total_expenditure_currentprices, ',', '')
WHERE total_expenditure_currentprices LIKE '%,%';

SELECT COUNT(*) AS rows_with_comma
FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices LIKE '%,%';


-- Turn values into a numeric column --> count failed conversions before converting
SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices IS NOT NULL
  AND TRY_CAST(total_expenditure_currentprices AS DECIMAL(18,2)) IS NULL;


SELECT * 
FROM AIHW_clean_20_21; --  general view of the table

SELECT *
FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices IS NULL; -- There are no NULL values, just placeholders

-- Count rows where at least one numeric column is a placeholder n.p.
 SELECT COUNT(*)
 FROM AIHW_clean_20_21
 WHERE total_expenditure_currentprices LIKE '%n.p.%' OR total_expenditure_per100000_currentprices LIKE '%n.p.%'
 OR total_expenditure_constantprices LIKE '%n.p.%' OR total_expenditure_per100000_constantprices LIKE '%n.p.%'; -- 9.770
 
 
 -- rows where all of the values are palceholders n.p.
 SELECT COUNT(*)
 FROM AIHW_clean_20_21
 WHERE total_expenditure_currentprices LIKE '%n.p.%' AND total_expenditure_per100000_currentprices LIKE '%n.p.%'
 AND total_expenditure_constantprices LIKE '%n.p.%' AND total_expenditure_per100000_constantprices LIKE '%n.p.%'; --3.682
 
 -- Possible reasons for why there is data for total expenditure, but not per 100.000 habitants
-- 1. There's no matching population, for example in "unknown", "not stated" or "other" groups.
-- 2. The population is very small, so the rate would be unstable or misleading. (Less than $100 per 100.000 makes sense)
-- 3. The population estimate isn't reliable or available for that particular breakdown.
 
 -- Count rows where at least one numeric column is a placeholder n.a.
 SELECT COUNT(*)
 FROM AIHW_clean_20_21
 WHERE total_expenditure_currentprices LIKE '%n.a.%' OR total_expenditure_per100000_currentprices LIKE '%n.a.%'
 OR total_expenditure_constantprices LIKE '%n.a.%' OR total_expenditure_per100000_constantprices LIKE '%n.a.%'; -- 54.533
 
 
 -- rows where all of the values are palceholders n.a.
 SELECT COUNT(*)
 FROM AIHW_clean_20_21
 WHERE total_expenditure_currentprices LIKE '%n.a.%' AND total_expenditure_per100000_currentprices LIKE '%n.a.%'
 AND total_expenditure_constantprices LIKE '%n.a.%' AND total_expenditure_per100000_constantprices LIKE '%n.a.%'; --54.533
 
 -- n.a. is in all the 4 rows when present
 
 
 
 -- Rows that mix n.p and n.a
 
 SELECT COUNT(*) AS mixed_rows
FROM AIHW_clean_20_21
-- every column is either n.a. or n.p.
WHERE (total_expenditure_currentprices LIKE '%n.a.%'
       OR total_expenditure_currentprices LIKE '%n.p.%')
  AND (total_expenditure_per100000_currentprices LIKE '%n.a.%'
       OR total_expenditure_per100000_currentprices LIKE '%n.p.%')
  AND (total_expenditure_constantprices LIKE '%n.a.%'
       OR total_expenditure_constantprices LIKE '%n.p.%')
  AND (total_expenditure_per100000_constantprices LIKE '%n.a.%'
       OR total_expenditure_per100000_constantprices LIKE '%n.p.%')
  -- at least one n.a.
  AND (total_expenditure_currentprices LIKE '%n.a.%'
       OR total_expenditure_per100000_currentprices LIKE '%n.a.%'
       OR total_expenditure_constantprices LIKE '%n.a.%'
       OR total_expenditure_per100000_constantprices LIKE '%n.a.%')
  -- at least one n.p.
  AND (total_expenditure_currentprices LIKE '%n.p.%'
       OR total_expenditure_per100000_currentprices LIKE '%n.p.%'
       OR total_expenditure_constantprices LIKE '%n.p.%'
       OR total_expenditure_per100000_constantprices LIKE '%n.p.%');
 

 -- "nec" palceholder is not present in the table
 SELECT *
FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices LIKE '%nec%'; -- "nec" palceholder is not present in the table
 
-- 54.533 + 3682 = 58.215 --> rows with at least one palceholder match with rows that fail to be converted using "TRY_CAST"

-- DECISIONS AND LIMITATIONS ABOUT PLACEHOLDERS (NULLS)-- 

-- 1. rows with n.a. will be deleted as they do not give any information regarding expenditure

DELETE FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices LIKE '%n.a.%' AND total_expenditure_per100000_currentprices LIKE '%n.a.%'
AND total_expenditure_constantprices LIKE '%n.a.%' AND total_expenditure_per100000_constantprices LIKE '%n.a.%'; --54.533 rows deleted

-- 2. rows with n.p. in all the 4 expenditure columns will be deleted, noting that some undetermined amount of expenditure will not be
--  tracked, because n.p. represents expenditures less than $100.

 DELETE
 FROM AIHW_clean_20_21
 WHERE total_expenditure_currentprices LIKE '%n.p.%' AND total_expenditure_per100000_currentprices LIKE '%n.p.%'
 AND total_expenditure_constantprices LIKE '%n.p.%' AND total_expenditure_per100000_constantprices LIKE '%n.p.%'; --3.682 rows deleted
 
 
 -- Check if n.p. is remaining only in expenditure per 100.000 population --  SEGUIR ACAAAAAAAAAAAA
 
 
 
 

-- 3. rows with n.p just in expenditure per 100.000 habitants will be kept and those values will be turned to NULL, 
-- as they still have data about total expenditure.
 
 -- SEGUIR ACAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
 SELECT NULLIF(total_expenditure_per100000_currentprices,'n.p.')
 FROM AIHW_clean_20_21;


-- Turn numerical columns into a proper data type
 
 


