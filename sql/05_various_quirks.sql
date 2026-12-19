
USE prelim_science_dw;
GO

WITH all_bronze AS (
    SELECT * FROM bronze.grade_10_raw
    UNION ALL
    SELECT * FROM bronze.grade_11_raw
    UNION ALL
    SELECT * FROM bronze.grade_12_raw
)
SELECT
    -- 1. Check duplicate student names across different IDs
    (SELECT COUNT(*) FROM (
        SELECT LOWER(LTRIM(RTRIM(student_name))) AS clean_name
        FROM all_bronze
        GROUP BY LOWER(LTRIM(RTRIM(student_name)))
        HAVING COUNT(*) > 1
    ) d) AS duplicate_student_names,
    -- 2. Check names not in proper casing (e.g., all lowercase or ALL CAPS)
    SUM(CASE WHEN student_name = LOWER(student_name) COLLATE Latin1_General_CS_AS
               OR student_name = UPPER(student_name) COLLATE Latin1_General_CS_AS
             THEN 1 ELSE 0 END) AS unformatted_name_casing,
    -- 3. Check if CSV total_mark disagrees with the sum of the 7 subjects
    SUM(CASE WHEN TRY_CAST(total_mark AS INT) <> (
        TRY_CAST(mathematics_mark AS INT) + TRY_CAST(physical_science_mark AS INT) +
        TRY_CAST(life_sciences_mark AS INT) + TRY_CAST(english_home_language_mark AS INT) +
        TRY_CAST(life_orientation_mark AS INT) + TRY_CAST(information_technology_mark AS INT) +
        TRY_CAST(agricultural_science_mark AS INT)
    ) THEN 1 ELSE 0 END) AS mismatched_totals
FROM all_bronze;
