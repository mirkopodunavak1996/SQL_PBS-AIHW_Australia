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
 
 SELECT 9770 - 3682; -- 6.088 rows have at least one real value and one n.p placeholder in the numeric columns 
 
 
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
 
-- 54.533(n.a) + 3682(n.p) = 58.215 --> rows with all palceholders n.p or n.a that fail to be converted using "TRY_CAST"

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
 
 
 -- Check if n.p. is remaining only in expenditure per 100.000 population --
 SELECT * 
 FROM AIHW_clean_20_21
 WHERE total_expenditure_per100000_currentprices LIKE '%n.p.%';
 
 
 

-- 3. rows with n.p just in expenditure per 100.000 habitants will be kept and those values will be turned to NULL, 
-- as they still have data about total expenditure.
 
 -- n.p values turned to null
 
 SELECT *
 FROM AIHW_clean_20_21;
 
 
 -- Count rows with n.p
 SELECT  COUNT(total_expenditure_per100000_currentprices) as count_of_np
 FROM AIHW_clean_20_21
 WHERE total_expenditure_per100000_currentprices LIKE '%n.p%';-- 6.088
 
 -- visualize column with nulls
 SELECT NULLIF(total_expenditure_per100000_currentprices,' n.p. ')
 FROM AIHW_clean_20_21
 WHERE total_expenditure_per100000_currentprices LIKE '%n.p%'; --6.088
 
 -- Actually perform the transformation to nulls
UPDATE AIHW_clean_20_21
SET total_expenditure_per100000_currentprices = NULL
WHERE total_expenditure_per100000_currentprices LIKE '%n.p.%'; -- 6.088 null values
 
 
  -- visualize column with nulls
 SELECT NULLIF(total_expenditure_per100000_constantprices,' n.p. ')
 FROM AIHW_clean_20_21
 WHERE total_expenditure_per100000_constantprices LIKE '%n.p%';
 
   -- Actually perform the transformation to nulls
UPDATE AIHW_clean_20_21
SET total_expenditure_per100000_constantprices = NULL
WHERE total_expenditure_per100000_constantprices LIKE '%n.p.%'; -- 6.088 null values
 
 


-- Turn numerical columns into a proper data type

SELECT COUNT (*) as nullrows
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_constantprices IS NULL OR
total_expenditure_per100000_currentprices IS NULL OR
total_expenditure_currentprices IS NULL OR
total_expenditure_constantprices IS NULL; -- 6.088 null rows

SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_constantprices IS NOT NULL
  AND TRY_CAST(total_expenditure_per100000_constantprices AS NUMERIC) IS NULL; -- 119.210/143.828 rows cant be converted, why?
  
SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_currentprices IS NOT NULL
  AND TRY_CAST(total_expenditure_per100000_currentprices AS NUMERIC) IS NULL; -- 117.894 failed conversions

SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_constantprices IS NOT NULL
  AND TRY_CAST(total_expenditure_constantprices AS NUMERIC) IS NULL;  -- 137.850 failed conversions

SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices IS NOT NULL
  AND TRY_CAST(total_expenditure_currentprices AS NUMERIC) IS NULL;  -- 137.165 failed conversions
  
SELECT * FROM AIHW_clean_20_21;

-- 1. Total_expenditure_currentprices

-- Delete commas

-- total_expenditure_currentprices
UPDATE AIHW_clean_20_21
SET total_expenditure_currentprices = REPLACE (total_expenditure_currentprices, ',', '')
WHERE total_expenditure_currentprices LIKE '%,%';

SELECT COUNT(*) AS rows_with_comma
FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices LIKE '%,%';


-- total_expenditure_constantprices
UPDATE AIHW_clean_20_21
SET total_expenditure_constantprices = REPLACE (total_expenditure_constantprices, ',', '')
WHERE total_expenditure_constantprices LIKE '%,%';

SELECT COUNT(*) AS rows_with_comma
FROM AIHW_clean_20_21
WHERE total_expenditure_constantprices LIKE '%,%';

-- total_expenditure_per100000_currentprices
UPDATE AIHW_clean_20_21
SET total_expenditure_per100000_currentprices = REPLACE (total_expenditure_per100000_currentprices, ',', '')
WHERE total_expenditure_per100000_currentprices LIKE '%,%';

SELECT COUNT(*) AS rows_with_comma
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_currentprices LIKE '%,%';

-- total_expenditure_per100000_constantprices
UPDATE AIHW_clean_20_21
SET total_expenditure_per100000_constantprices = REPLACE (total_expenditure_per100000_constantprices, ',', '')
WHERE total_expenditure_per100000_constantprices LIKE '%,%';

SELECT COUNT(*) AS rows_with_comma
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_constantprices LIKE '%,%';


-- Turn values into a numeric column --> count failed conversions before converting

SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_constantprices IS NOT NULL
  AND TRY_CAST(total_expenditure_per100000_constantprices AS NUMERIC) IS NULL; -- 0 failed conversions
  
SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_currentprices IS NOT NULL
  AND TRY_CAST(total_expenditure_per100000_currentprices AS NUMERIC) IS NULL; -- 0 failed conversions

SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_constantprices IS NOT NULL
  AND TRY_CAST(total_expenditure_constantprices AS NUMERIC) IS NULL;  -- 0 failed conversions

SELECT COUNT(*) AS failed_conversions
FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices IS NOT NULL
  AND TRY_CAST(total_expenditure_currentprices AS NUMERIC) IS NULL;  -- 0 failed conversions
  

-- Convert numeric columns
  
-- Create new table with numerical columns converted
CREATE TABLE AIHW_clean_20_21_final AS
SELECT bod_conditions, broad_area, areas_of_expenditure, sex, age_groups, bod_group,
CAST(total_expenditure_per100000_constantprices AS DECIMAL (18,2)) AS total_expenditure_per100000_constantprices,
CAST(total_expenditure_per100000_currentprices AS DECIMAL (18,2)) AS total_expenditure_per100000_currentprices,
CAST(total_expenditure_constantprices AS DECIMAL (18,2)) AS total_expenditure_constantprices,
CAST(total_expenditure_currentprices AS DECIMAL (18,2)) AS total_expenditure_currentprices
FROM AIHW_clean_20_21;

-- Check table

-- Check view
SELECT *
FROM AIHW_clean_20_21_final;


-- Check column data types
DESCRIBE SELECT *
FROM AIHW_clean_20_21_final;


-- Check row count
SELECT COUNT(*)
FROM AIHW_clean_20_21_final; -- 143.828 rows

-- NUll count in AIHW_clean_20_21_final table

SELECT COUNT(*)
FROM AIHW_clean_20_21_final
WHERE total_expenditure_per100000_constantprices IS NULL;-- 6088 nulls

SELECT COUNT(*)
FROM AIHW_clean_20_21_final
WHERE total_expenditure_per100000_currentprices IS NULL; -- 6088 nulls

SELECT COUNT(*)
FROM AIHW_clean_20_21_final
WHERE total_expenditure_constantprices IS NULL; -- 0  nulls

SELECT COUNT(*)
FROM AIHW_clean_20_21_final
WHERE total_expenditure_currentprices IS NULL; -- 0 nulls

-- NUll count in AIHW_clean_20_21 table

SELECT COUNT(*)
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_constantprices IS NULL;-- 6088 nulls

SELECT COUNT(*)
FROM AIHW_clean_20_21
WHERE total_expenditure_per100000_currentprices IS NULL; -- 6088 nulls

SELECT COUNT(*)
FROM AIHW_clean_20_21
WHERE total_expenditure_constantprices IS NULL; -- 0  nulls

SELECT COUNT(*)
FROM AIHW_clean_20_21
WHERE total_expenditure_currentprices IS NULL; -- 0 nulls



/* Consequences of keeping nulls: those 6,088 rows have a real total but no published rate,
 so any analysis using the per-100,000 columns silently excludes them.*/

-- Total values in each label column ---

-- Find count of distinct values
SELECT bod_conditions, COUNT(bod_conditions) AS count_conditions
FROM AIHW_clean_20_21_final
GROUP BY bod_conditions
ORDER BY count_conditions DESC; -- which values are the total: all conditions

SELECT broad_area, COUNT(broad_area) AS count_broad_area
FROM AIHW_clean_20_21_final
GROUP BY broad_area
ORDER BY count_broad_area DESC; -- which values are the total: all areas

SELECT areas_of_expenditure, COUNT(areas_of_expenditure) AS count_areas_of_expenditure
FROM AIHW_clean_20_21_final
GROUP BY areas_of_expenditure
ORDER BY count_areas_of_expenditure DESC; -- which values are the total: all areas

SELECT sex, COUNT(sex) AS count_sex
FROM AIHW_clean_20_21_final
GROUP BY sex
ORDER BY count_sex DESC; -- which values are the total:total persons

SELECT age_groups, COUNT(age_groups) AS count_age_groups
FROM AIHW_clean_20_21_final
GROUP BY age_groups
ORDER BY count_age_groups DESC; -- which values are the total: all ages

SELECT bod_group, COUNT(bod_group) AS count_bod_group
FROM AIHW_clean_20_21_final
GROUP BY bod_group
ORDER BY count_bod_group DESC; -- which values are the total: all groups

-- Analyse if values in label columns interact as a hierarchy or side to side (independently)

-- Select the distinct bod_conditions for the rows where bod_group is "All groups".
SELECT DISTINCT bod_conditions
FROM AIHW_clean_20_21_final
WHERE bod_group = 'All groups';

-- Conclusions about the hierarchy:

-- The total value in each of the 6 label columns.
-- areas_of_expenditure has only "All areas" as a total, with the other 11 as detail.
-- bod_group has "All groups" as the total, and it pairs only with "All conditions".*/

-- Check if each group contain a total fo the group (subtotal or all conditions) aside of the individual conditions
SELECT DISTINCT bod_conditions
FROM AIHW_clean_20_21_final
WHERE bod_group = 'Infectious diseases'; -- rows with a group paired with "all conditions" are the group subtotal. Avoid double counting

/* A row is fully detailed only when none of its columns holds a total value:

- bod_conditions is not "All conditions"
- bod_group is not "All groups"
- broad_area is not "All areas"
- areas_of_expenditure is not "All areas"
- sex is not "Total persons"
- age_groups is not "All ages" */


-- Flag when a row is a subtotal or not (detail row)---

-- Create a new table with the flag column
CREATE TABLE AIHW_clean_20_21_final_flagged AS
SELECT bod_conditions, broad_area, areas_of_expenditure, sex, age_groups, bod_group,
CAST(total_expenditure_per100000_constantprices AS DECIMAL (18,2)) AS total_expenditure_per100000_constantprices,
CAST(total_expenditure_per100000_currentprices AS DECIMAL (18,2)) AS total_expenditure_per100000_currentprices,
CAST(total_expenditure_constantprices AS DECIMAL (18,2)) AS total_expenditure_constantprices,
CAST(total_expenditure_currentprices AS DECIMAL (18,2)) AS total_expenditure_currentprices,
CAST(NULL AS VARCHAR(255)) AS row_level
FROM AIHW_clean_20_21_final;


SELECT *
FROM AIHW_clean_20_21_final_flagged;

-- SEGUIR DESDE ACA CON FLAGS, VER ULTIMO MENSAJE DE CLAUDE
-- Assing values evaluating if the row is a subtotal or detail
SELECT areas_of_expenditure, sex, age_groups, bod_conditions, bod_group, broad_area,
total_expenditure_per100000_constantprices, total_expenditure_per100000_currentprices, total_expenditure_constantprices,
total_expenditure_currentprices, CASE
	WHEN bod_group = 'All groups' THEN 'Subtotal'
	WHEN broad_area = 'All areas' THEN 'Subtotal'
	WHEN bod_conditions = 'All conditions' THEN 'Subtotal'
	WHEN areas_of_expenditure = 'All areas' THEN 'Subtotal'
	WHEN sex = 'Total Persons' THEN 'Subtotal'
	WHEN age_groups = 'All ages' THEN 'Subtotal'
	ELSE 'Detail'
	END AS row_level
FROM AIHW_clean_20_21_final_flagged;

-- Checking the flagginf process: ---

-- Row count: the new table should still have 143,828 rows. This shows you didn't lose or duplicate anything.
SELECT COUNT(*)
FROM AIHW_clean_20_21_final_flagged;

-- Count per flag value: group by the flag and count. You should see both 'Subtotal' and 'Detail', each with more than 0 rows.
-- If 'Detail' is nearly everything, a total is probably being missed.
SELECT COUNT (*) AS row_count, CASE
	WHEN bod_group = 'All groups' THEN 'Subtotal'
	WHEN broad_area = 'All areas' THEN 'Subtotal'
	WHEN bod_conditions = 'All conditions' THEN 'Subtotal'
	WHEN areas_of_expenditure = 'All areas' THEN 'Subtotal'
	WHEN sex = 'Total Persons' THEN 'Subtotal'
	WHEN age_groups = 'All ages' THEN 'Subtotal'
	ELSE 'Detail'
	END AS row_type
FROM AIHW_clean_20_21_final_flagged
GROUP BY row_type;


-- Typo test, one column at a time: for each of the 6 columns, count the rows holding its total value 
-- (for example, rows where sex is 'Total persons'). If any count is 0, that spelling is wrong.
-- Compare the result with the GROUP BY counts you already ran.

SELECT COUNT(bod_group)
FROM AIHW_clean_20_21_final_flagged
WHERE bod_group = 'All groups'; -- 926 subtotals

SELECT COUNT(broad_area)
FROM AIHW_clean_20_21_final_flagged
WHERE broad_area = 'All areas'; -- 16.484 subtotals

SELECT COUNT(age_groups)
FROM AIHW_clean_20_21_final_flagged
WHERE age_groups = 'All ages'; -- 8.629 subtotals

SELECT COUNT(bod_conditions)
FROM AIHW_clean_20_21_final_flagged
WHERE bod_conditions = 'All conditions'; -- 16.790 subtotals

SELECT COUNT(areas_of_expenditure)
FROM AIHW_clean_20_21_final_flagged
WHERE areas_of_expenditure = 'All areas'; -- 16.484 subtotals

SELECT COUNT(sex)
FROM AIHW_clean_20_21_final_flagged
WHERE sex = 'Total Persons'; -- 48.094 subtotals

-- Check if when always there is a subtotal in areas_of _expenditure also there is in borad_area : YES
SELECT areas_of_expenditure, sex, age_groups, bod_conditions, bod_group, broad_area,
total_expenditure_per100000_constantprices, total_expenditure_per100000_currentprices, total_expenditure_constantprices,
total_expenditure_currentprices
FROM AIHW_clean_20_21_final_flagged
WHERE areas_of_expenditure = 'All areas';

-- Always when there is a subtotal in one of the column thre is the same in the other column
SELECT COUNT(*)
FROM AIHW_clean_20_21_final_flagged
WHERE areas_of_expenditure = 'All areas' OR broad_area = 'All areas';

-- Analyze how the distinct values interact between both columns

SELECT DISTINCT areas_of_expenditure
FROM AIHW_clean_20_21_final_flagged;

SELECT DISTINCT broad_area
FROM AIHW_clean_20_21_final_flagged;

-- Select distinct values from noth columns at the same time
SELECT DISTINCT areas_of_expenditure, broad_area
FROM AIHW_clean_20_21_final_flagged; -- 12 pairs and correctly related between both columns


-- Spot check: pick one row where you can see a total, such as sex = 'Total persons', and confirm its flag says 'Subtotal'.
-- Then pick one row with a specific condition, sex, age and area, and confirm it says 'Detail'.

-- All good

-- Conclusions about the flagging --- 

-- 1. There are subtotals and detailed rows about expenses and they are clearly labeled on each column
-- 2. Subtotals match in 2 columns: broad_area and areas_of_expenditure, which is more detailed, so I decide to keep it for the analysis
-- 3. Pharmaceutical benefits scheme (PBS) it is related to primary health care (broad_area), which could be the connection with PBS tables







