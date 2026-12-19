-- ============================================================================
-- 02_sp_load_silver.sql
-- Idempotent stored procedure to clean, type, and enrich Bronze -> Silver
-- ============================================================================

USE prelim_science_dw;
GO

CREATE OR ALTER PROCEDURE silver.usp_load_silver
AS
BEGIN
    SET NOCOUNT ON;

    -- Reusable helper to convert trimmed names to Title Case (First Last)
    -- and load each grade band cleanly into its target Silver table
    TRUNCATE TABLE silver.grade_10_cleaned;
    INSERT INTO silver.grade_10_cleaned (
        student_id, student_name, grade, grade_band,
        mathematics_mark, physical_science_mark, life_sciences_mark,
        english_home_language_mark, life_orientation_mark,
        information_technology_mark, agricultural_science_mark,
        total_mark, average_mark, subjects_failed, overall_result
    )
    SELECT
        LTRIM(RTRIM(b.student_id)) AS student_id,
        tc.title_cased_name AS student_name,
        LTRIM(RTRIM(b.grade)) AS grade,
        LEFT(LTRIM(RTRIM(b.grade)), 2) AS grade_band,
        m.math_mark,
        m.phys_mark,
        m.life_sci_mark,
        m.eng_mark,
        m.lo_mark,
        m.it_mark,
        m.agri_mark,
        TRY_CAST(b.total_mark AS INT) AS total_mark,
        TRY_CAST(b.average_mark AS DECIMAL(5,2)) AS average_mark,
        f.subjects_failed,
        CASE WHEN f.subjects_failed > 0 THEN 'FAIL' ELSE 'PASS' END AS overall_result
    FROM bronze.grade_10_raw b
    CROSS APPLY (
        SELECT
            TRY_CAST(b.mathematics_mark AS INT)            AS math_mark,
            TRY_CAST(b.physical_science_mark AS INT)       AS phys_mark,
            TRY_CAST(b.life_sciences_mark AS INT)          AS life_sci_mark,
            TRY_CAST(b.english_home_language_mark AS INT)  AS eng_mark,
            TRY_CAST(b.life_orientation_mark AS INT)       AS lo_mark,
            TRY_CAST(b.information_technology_mark AS INT) AS it_mark,
            TRY_CAST(b.agricultural_science_mark AS INT)   AS agri_mark
    ) m
    CROSS APPLY (
        SELECT
            (CASE WHEN m.math_mark     < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.phys_mark     < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.life_sci_mark < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.eng_mark      < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.lo_mark       < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.it_mark       < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.agri_mark     < 40 THEN 1 ELSE 0 END) AS subjects_failed
    ) f
    CROSS APPLY (
        SELECT STRING_AGG(
            UPPER(LEFT(value, 1)) + LOWER(SUBSTRING(value, 2, LEN(value))),
            ' '
        ) AS title_cased_name
        FROM STRING_SPLIT(LTRIM(RTRIM(b.student_name)), ' ')
        WHERE value <> ''
    ) tc;

    -- Grade 11
    TRUNCATE TABLE silver.grade_11_cleaned;
    INSERT INTO silver.grade_11_cleaned (
        student_id, student_name, grade, grade_band,
        mathematics_mark, physical_science_mark, life_sciences_mark,
        english_home_language_mark, life_orientation_mark,
        information_technology_mark, agricultural_science_mark,
        total_mark, average_mark, subjects_failed, overall_result
    )
    SELECT
        LTRIM(RTRIM(b.student_id)),
        tc.title_cased_name,
        LTRIM(RTRIM(b.grade)),
        LEFT(LTRIM(RTRIM(b.grade)), 2),
        m.math_mark, m.phys_mark, m.life_sci_mark,
        m.eng_mark, m.lo_mark, m.it_mark, m.agri_mark,
        TRY_CAST(b.total_mark AS INT),
        TRY_CAST(b.average_mark AS DECIMAL(5,2)),
        f.subjects_failed,
        CASE WHEN f.subjects_failed > 0 THEN 'FAIL' ELSE 'PASS' END
    FROM bronze.grade_11_raw b
    CROSS APPLY (
        SELECT
            TRY_CAST(b.mathematics_mark AS INT)            AS math_mark,
            TRY_CAST(b.physical_science_mark AS INT)       AS phys_mark,
            TRY_CAST(b.life_sciences_mark AS INT)          AS life_sci_mark,
            TRY_CAST(b.english_home_language_mark AS INT)  AS eng_mark,
            TRY_CAST(b.life_orientation_mark AS INT)       AS lo_mark,
            TRY_CAST(b.information_technology_mark AS INT) AS it_mark,
            TRY_CAST(b.agricultural_science_mark AS INT)   AS agri_mark
    ) m
    CROSS APPLY (
        SELECT
            (CASE WHEN m.math_mark     < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.phys_mark     < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.life_sci_mark < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.eng_mark      < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.lo_mark       < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.it_mark       < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.agri_mark     < 40 THEN 1 ELSE 0 END) AS subjects_failed
    ) f
    CROSS APPLY (
        SELECT STRING_AGG(
            UPPER(LEFT(value, 1)) + LOWER(SUBSTRING(value, 2, LEN(value))),
            ' '
        ) AS title_cased_name
        FROM STRING_SPLIT(LTRIM(RTRIM(b.student_name)), ' ')
        WHERE value <> ''
    ) tc;

    -- Grade 12
    TRUNCATE TABLE silver.grade_12_cleaned;
    INSERT INTO silver.grade_12_cleaned (
        student_id, student_name, grade, grade_band,
        mathematics_mark, physical_science_mark, life_sciences_mark,
        english_home_language_mark, life_orientation_mark,
        information_technology_mark, agricultural_science_mark,
        total_mark, average_mark, subjects_failed, overall_result
    )
    SELECT
        LTRIM(RTRIM(b.student_id)),
        tc.title_cased_name,
        LTRIM(RTRIM(b.grade)),
        LEFT(LTRIM(RTRIM(b.grade)), 2),
        m.math_mark, m.phys_mark, m.life_sci_mark,
        m.eng_mark, m.lo_mark, m.it_mark, m.agri_mark,
        TRY_CAST(b.total_mark AS INT),
        TRY_CAST(b.average_mark AS DECIMAL(5,2)),
        f.subjects_failed,
        CASE WHEN f.subjects_failed > 0 THEN 'FAIL' ELSE 'PASS' END
    FROM bronze.grade_12_raw b
    CROSS APPLY (
        SELECT
            TRY_CAST(b.mathematics_mark AS INT)            AS math_mark,
            TRY_CAST(b.physical_science_mark AS INT)       AS phys_mark,
            TRY_CAST(b.life_sciences_mark AS INT)          AS life_sci_mark,
            TRY_CAST(b.english_home_language_mark AS INT)  AS eng_mark,
            TRY_CAST(b.life_orientation_mark AS INT)       AS lo_mark,
            TRY_CAST(b.information_technology_mark AS INT) AS it_mark,
            TRY_CAST(b.agricultural_science_mark AS INT)   AS agri_mark
    ) m
    CROSS APPLY (
        SELECT
            (CASE WHEN m.math_mark     < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.phys_mark     < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.life_sci_mark < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.eng_mark      < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.lo_mark       < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.it_mark       < 40 THEN 1 ELSE 0 END) +
            (CASE WHEN m.agri_mark     < 40 THEN 1 ELSE 0 END) AS subjects_failed
    ) f
    CROSS APPLY (
        SELECT STRING_AGG(
            UPPER(LEFT(value, 1)) + LOWER(SUBSTRING(value, 2, LEN(value))),
            ' '
        ) AS title_cased_name
        FROM STRING_SPLIT(LTRIM(RTRIM(b.student_name)), ' ')
        WHERE value <> ''
    ) tc;
END;
GO
