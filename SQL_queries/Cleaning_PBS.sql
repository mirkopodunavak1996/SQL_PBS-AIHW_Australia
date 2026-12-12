-- CLEANING PBS DATA

-- TABLE 1: PBS 2023 - 2024

SHOW TABLES;

DESCRIBE SELECT * FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/PBS/dos-jul-2023-to-jun-2024-phrmcy-type.csv');

SELECT * FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/PBS/dos-jul-2023-to-jun-2024-phrmcy-type.csv');

SELECT COUNT(*) FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/PBS/dos-jul-2023-to-jun-2024-phrmcy-type.csv');

CREATE OR REPLACE TABLE pbs_raw_test AS
SELECT * FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/PBS/dos-jul-2023-to-jun-2024-phrmcy-type.csv');

SELECT * FROM pbs_raw_test;

-- STEP 1: INSPECTION ---

-- 1. All column names look usable and understandable, so they will be kept the same
-- 2. There is no row as a header, so in that sense the structure is clean
-- 3. Each row represent one drug made up of item code, grug type, patient category and pharmacy category, showing the month it was supplied, the amount of scripts, cost and source of contribution

DESCRIBE SELECT * FROM pbs_raw_test;

-- 4. All columns that are VARCHAR are ok, so there is no need to change them. Same as the ones with numbers
-- 5. All column data types are ok, except of month of supply, which is a date and it is loeaded as big integer. I have to split the data (integer to date) and turn it into date

SELECT
    COUNT(DISTINCT ITEM_CODE)   AS item_codes,
    COUNT(DISTINCT DRUG_TYPE)   AS drug_types,
    COUNT(DISTINCT PATIENT_CAT) AS patient_cats,
    COUNT(DISTINCT PHRMCY_TYPE) AS pharmacy_types,
    COUNT(DISTINCT SCRIPT_TYPE) AS script_types
FROM pbs_raw_test;


SELECT ITEM_CODE, COUNT(*) AS row_count
FROM pbs_raw_test
GROUP BY ITEM_CODE
ORDER BY lower(trim(ITEM_CODE));

SELECT
    lower(trim(ITEM_CODE)) AS cleaned,
    COUNT(DISTINCT ITEM_CODE) AS variants
FROM pbs_raw_test
GROUP BY cleaned
HAVING COUNT(DISTINCT ITEM_CODE) > 1;

--6. There are more distinct values for item_code, but less than 10 for the rest. No duplicates by spelling or case


SELECT PRESCRIPTIONS FROM pbs_raw_test ORDER BY PRESCRIPTIONS DESC;
SELECT PRESCRIPTIONS FROM pbs_raw_test ORDER BY PRESCRIPTIONS ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_test
WHERE PRESCRIPTIONS IS NULL;


SELECT PATIENT_CONTRIB FROM pbs_raw_test ORDER BY PATIENT_CONTRIB DESC;
SELECT PATIENT_CONTRIB FROM pbs_raw_test ORDER BY PATIENT_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_test
WHERE PATIENT_CONTRIB IS NULL;

SELECT GOVT_CONTRIB FROM pbs_raw_test ORDER BY GOVT_CONTRIB DESC;
SELECT GOVT_CONTRIB FROM pbs_raw_test ORDER BY GOVT_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_test
WHERE GOVT_CONTRIB IS NULL;

SELECT TOTAL_COST FROM pbs_raw_test ORDER BY TOTAL_COST DESC;
SELECT TOTAL_COST FROM pbs_raw_test ORDER BY TOTAL_COST ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_test
WHERE TOTAL_COST IS NULL;

SELECT RETAIL_MARKUP FROM pbs_raw_test ORDER BY RETAIL_MARKUP DESC;
SELECT RETAIL_MARKUP FROM pbs_raw_test ORDER BY RETAIL_MARKUP ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_test
WHERE RETAIL_MARKUP IS NULL;

SELECT PATIENT_NET_CONTRIB FROM pbs_raw_test ORDER BY PATIENT_NET_CONTRIB DESC;
SELECT PATIENT_NET_CONTRIB FROM pbs_raw_test ORDER BY PATIENT_NET_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_test
WHERE PATIENT_NET_CONTRIB IS NULL;

-- 7. Nothing negative or absurde. Also, there are no nulls
-- 8. No nulls as palceholders (-, n.p., NA, blank)

SELECT
    (SELECT COUNT(*) FROM pbs_raw_test) AS total_rows,
    (SELECT COUNT(*) FROM (
        SELECT DISTINCT MONTH_OF_SUPPLY, ITEM_CODE, DRUG_TYPE, PATIENT_CAT, PHRMCY_TYPE, SCRIPT_TYPE
        FROM pbs_raw_test
    ) AS t) AS unique_combos;

-- 9. Is there a column (or combination) that should uniquely identify a row? Test it: does COUNT(*) equal COUNT(DISTINCT ...) on that combination? 
-- Yes. ITEM_CODE, DRUG_TYPE, PATIENT_CAT, PHRMCY_TYPE, SCRIPT_TYPE and month of supply together uniquely identify a row: COUNT(*) equals the distinct count of the combination (about 359,000).


-- 10. There are no total or sub_ttoal mixed as rows


-- TABLE 2: PBS 2022 - 2023

CREATE OR REPLACE TABLE pbs_raw_22_23 AS
SELECT * FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/PBS/dos-jul-2022-to-jun-2023-phrmcy-type.csv');

SHOW TABLES;

SELECT * FROM pbs_raw_22_23;

DESCRIBE SELECT * FROM pbs_raw_22_23;

SELECT COUNT(*) FROM pbs_raw_22_23;


-- STEP 1: INSPECTION ---


-- STEP 1: INSPECTION ---

-- 1. All column names look usable and understandable, so they will be kept the same
-- 2. There is no row as a header, so in that sense the structure is clean
-- 3. Each row represent one drug made up of item code, drug type, patient category and pharmacy category, showing the month it was supplied, the amount of scripts, cost and source of contribution

DESCRIBE SELECT * FROM pbs_raw_22_23;

-- 4. All columns that are VARCHAR are ok, so there is no need to change them. Same as the ones with numbers
-- 5. All column data types are ok, except of month of supply, which is a date and it is loeaded as big integer. I have to split the data (integer to date) and turn it into date

SELECT
    COUNT(DISTINCT ITEM_CODE)   AS item_codes,
    COUNT(DISTINCT DRUG_TYPE)   AS drug_types,
    COUNT(DISTINCT PATIENT_CAT) AS patient_cats,
    COUNT(DISTINCT PHRMCY_TYPE) AS pharmacy_types,
    COUNT(DISTINCT SCRIPT_TYPE) AS script_types
FROM pbs_raw_22_23;


SELECT ITEM_CODE, COUNT(*) AS row_count
FROM pbs_raw_22_23
GROUP BY ITEM_CODE
ORDER BY lower(trim(ITEM_CODE));

SELECT
    lower(trim(ITEM_CODE)) AS cleaned,
    COUNT(DISTINCT ITEM_CODE) AS variants
FROM pbs_raw_22_23
GROUP BY cleaned
HAVING COUNT(DISTINCT ITEM_CODE) > 1;

--6. There are more distinct values for item_code, but less than 10 for the rest. No duplicates by spelling or case


-- Max and Min values showing top/bottom 10
SELECT PRESCRIPTIONS FROM pbs_raw_22_23 ORDER BY PRESCRIPTIONS DESC;
SELECT PRESCRIPTIONS FROM pbs_raw_22_23 ORDER BY PRESCRIPTIONS ASC;

-- Count null prescriptions
SELECT COUNT(*) AS null_count
FROM pbs_raw_22_23
WHERE PRESCRIPTIONS IS NULL;


SELECT PATIENT_CONTRIB FROM pbs_raw_22_23 ORDER BY PATIENT_CONTRIB DESC;
SELECT PATIENT_CONTRIB FROM pbs_raw_22_23 ORDER BY PATIENT_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_22_23
WHERE PATIENT_CONTRIB IS NULL;

SELECT GOVT_CONTRIB FROM pbs_raw_22_23 ORDER BY GOVT_CONTRIB DESC;
SELECT GOVT_CONTRIB FROM pbs_raw_22_23 ORDER BY GOVT_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_22_23
WHERE GOVT_CONTRIB IS NULL;

SELECT TOTAL_COST FROM pbs_raw_22_23 ORDER BY TOTAL_COST DESC;
SELECT TOTAL_COST FROM pbs_raw_22_23 ORDER BY TOTAL_COST ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_22_23
WHERE TOTAL_COST IS NULL;

SELECT RETAIL_MARKUP FROM pbs_raw_22_23 ORDER BY RETAIL_MARKUP DESC;
SELECT RETAIL_MARKUP FROM pbs_raw_22_23 ORDER BY RETAIL_MARKUP ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_22_23
WHERE RETAIL_MARKUP IS NULL;

SELECT PATIENT_NET_CONTRIB FROM pbs_raw_22_23 ORDER BY PATIENT_NET_CONTRIB DESC;
SELECT PATIENT_NET_CONTRIB FROM pbs_raw_22_23 ORDER BY PATIENT_NET_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_22_23
WHERE PATIENT_NET_CONTRIB IS NULL;

-- 7. Nothing negative or absurde. Also, there are no nulls
-- 8. No nulls as palceholders (-, n.p., NA, blank)

SELECT
    (SELECT COUNT(*) FROM pbs_raw_22_23) AS total_rows,
    (SELECT COUNT(*) FROM (
        SELECT DISTINCT MONTH_OF_SUPPLY, ITEM_CODE, DRUG_TYPE, PATIENT_CAT, PHRMCY_TYPE, SCRIPT_TYPE
        FROM pbs_raw_22_23
    ) AS t) AS unique_combos;

-- 9. Is there a column (or combination) that should uniquely identify a row? Test it: does COUNT(*) equal COUNT(DISTINCT ...) on that combination? 
-- Yes. ITEM_CODE, DRUG_TYPE, PATIENT_CAT, PHRMCY_TYPE, SCRIPT_TYPE and month of supply together uniquely identify a row: COUNT(*) equals the distinct count of the combination (about 342,000).


-- 10. There are no total or sub_ttoal mixed as rows

-- TABLE 3: PBS 2021 - 2022

CREATE OR REPLACE TABLE pbs_raw_21_22 AS
SELECT * FROM read_csv('C:/Users/mpodu/Desktop/SQL/Data Raw/PBS/dos-jul-2021-to-jun-2022-phrmcy-type.csv');

SHOW TABLES;

SELECT * FROM pbs_raw_21_22;

DESCRIBE SELECT * FROM pbs_raw_21_22;

SELECT COUNT(*) FROM pbs_raw_21_22;


-- STEP 1: INSPECTION ---


-- STEP 1: INSPECTION ---

-- 1. All column names look usable and understandable, so they will be kept the same
-- 2. There is no row as a header, so in that sense the structure is clean
-- 3. Each row represent one drug made up of item code, drug type, patient category and pharmacy category, showing the month it was supplied, the amount of scripts, cost and source of contribution

DESCRIBE SELECT * FROM pbs_raw_21_22;

-- 4. All columns that are VARCHAR are ok, so there is no need to change them. Same as the ones with numbers
-- 5. All column data types are ok, except of month of supply, which is a date and it is loaded as big integer. I have to split the data (integer to date) and turn it into date

SELECT
    COUNT(DISTINCT ITEM_CODE)   AS item_codes,
    COUNT(DISTINCT DRUG_TYPE)   AS drug_types,
    COUNT(DISTINCT PATIENT_CAT) AS patient_cats,
    COUNT(DISTINCT PHRMCY_TYPE) AS pharmacy_types,
    COUNT(DISTINCT SCRIPT_TYPE) AS script_types
FROM pbs_raw_21_22;


SELECT ITEM_CODE, COUNT(*) AS row_count
FROM pbs_raw_21_22
GROUP BY ITEM_CODE
ORDER BY lower(trim(ITEM_CODE));

SELECT
    lower(trim(ITEM_CODE)) AS cleaned,
    COUNT(DISTINCT ITEM_CODE) AS variants
FROM pbs_raw_21_22
GROUP BY cleaned
HAVING COUNT(DISTINCT ITEM_CODE) > 1;

--6. There are more distinct values for item_code, but less than 10 for the rest. No duplicates by spelling or case


-- Max and Min values showing top/bottom 10
SELECT PRESCRIPTIONS FROM pbs_raw_21_22 ORDER BY PRESCRIPTIONS DESC;
SELECT PRESCRIPTIONS FROM pbs_raw_21_22 ORDER BY PRESCRIPTIONS ASC;

-- Count null prescriptions
SELECT COUNT(*) AS null_count
FROM pbs_raw_21_22
WHERE PRESCRIPTIONS IS NULL;


SELECT PATIENT_CONTRIB FROM pbs_raw_21_22 ORDER BY PATIENT_CONTRIB DESC;
SELECT PATIENT_CONTRIB FROM pbs_raw_21_22 ORDER BY PATIENT_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_21_22
WHERE PATIENT_CONTRIB IS NULL;

SELECT GOVT_CONTRIB FROM pbs_raw_21_22 ORDER BY GOVT_CONTRIB DESC;
SELECT GOVT_CONTRIB FROM pbs_raw_21_22 ORDER BY GOVT_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_21_22
WHERE GOVT_CONTRIB IS NULL;

SELECT TOTAL_COST FROM pbs_raw_21_22 ORDER BY TOTAL_COST DESC;
SELECT TOTAL_COST FROM pbs_raw_21_22 ORDER BY TOTAL_COST ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_21_22
WHERE TOTAL_COST IS NULL;

SELECT RETAIL_MARKUP FROM pbs_raw_21_22 ORDER BY RETAIL_MARKUP DESC;
SELECT RETAIL_MARKUP FROM pbs_raw_21_22 ORDER BY RETAIL_MARKUP ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_21_22
WHERE RETAIL_MARKUP IS NULL;

SELECT PATIENT_NET_CONTRIB FROM pbs_raw_21_22 ORDER BY PATIENT_NET_CONTRIB DESC;
SELECT PATIENT_NET_CONTRIB FROM pbs_raw_21_22 ORDER BY PATIENT_NET_CONTRIB ASC;

SELECT COUNT(*) AS null_count
FROM pbs_raw_21_22
WHERE PATIENT_NET_CONTRIB IS NULL;

-- 7. Nothing negative or absurde. Also, there are no nulls
-- 8. No nulls as palceholders (-, n.p., NA, blank)

SELECT
    (SELECT COUNT(*) FROM pbs_raw_21_22) AS total_rows,
    (SELECT COUNT(*) FROM (
        SELECT DISTINCT MONTH_OF_SUPPLY, ITEM_CODE, DRUG_TYPE, PATIENT_CAT, PHRMCY_TYPE, SCRIPT_TYPE
        FROM pbs_raw_21_22
    ) AS t) AS unique_combos;

-- 9. Is there a column (or combination) that should uniquely identify a row? Test it: does COUNT(*) equal COUNT(DISTINCT ...) on that combination? 
-- Yes. ITEM_CODE, DRUG_TYPE, PATIENT_CAT, PHRMCY_TYPE, SCRIPT_TYPE and month of supply together uniquely identify a row: COUNT(*) equals the distinct count of the combination (about 332,000).


-- 10. There are no total or sub_total mixed as rows










