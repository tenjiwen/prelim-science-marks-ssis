USE prelim_science_dw;
GO

WITH all_bronze AS (
    SELECT '10' AS expected_band, * FROM bronze.grade_10_raw
    UNION ALL
    SELECT '11' AS expected_band, * FROM bronze.grade_11_raw
    UNION ALL
    SELECT '12' AS expected_band, * FROM bronze.grade_12_raw
)
SELECT
    expected_band,
    COUNT(*) AS row_count,
    COUNT(DISTINCT LTRIM(RTRIM(student_id))) AS distinct_ids,
    SUM(CASE WHEN student_name <> LTRIM(RTRIM(student_name)) THEN 1 ELSE 0 END) AS names_with_spaces,
    SUM(CASE WHEN TRY_CAST(mathematics_mark AS INT) IS NULL 
               OR TRY_CAST(mathematics_mark AS INT) NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS bad_math_marks,
    SUM(CASE WHEN TRY_CAST(physical_science_mark AS INT) IS NULL 
               OR TRY_CAST(physical_science_mark AS INT) NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS bad_phys_marks,
    SUM(CASE WHEN TRY_CAST(life_sciences_mark AS INT) IS NULL 
               OR TRY_CAST(life_sciences_mark AS INT) NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS bad_life_sci_marks,
    SUM(CASE WHEN TRY_CAST(english_home_language_mark AS INT) IS NULL 
               OR TRY_CAST(english_home_language_mark AS INT) NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS bad_eng_marks,
    SUM(CASE WHEN TRY_CAST(life_orientation_mark AS INT) IS NULL 
               OR TRY_CAST(life_orientation_mark AS INT) NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS bad_lo_marks,
    SUM(CASE WHEN TRY_CAST(information_technology_mark AS INT) IS NULL 
               OR TRY_CAST(information_technology_mark AS INT) NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS bad_it_marks,
    SUM(CASE WHEN TRY_CAST(agricultural_science_mark AS INT) IS NULL 
               OR TRY_CAST(agricultural_science_mark AS INT) NOT BETWEEN 0 AND 100 THEN 1 ELSE 0 END) AS bad_agri_marks
FROM all_bronze
GROUP BY expected_band
ORDER BY expected_band;
