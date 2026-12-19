-- ============================================================================
-- 03_sp_load_gold.sql
-- Idempotent stored procedure to aggregate Silver -> Gold reporting tables
-- ============================================================================

USE prelim_science_dw;
GO

CREATE OR ALTER PROCEDURE gold.usp_load_gold
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Load gold.grade_summary (3 rows: one per grade_band)
    TRUNCATE TABLE gold.grade_summary;

    WITH all_silver AS (
        SELECT * FROM silver.grade_10_cleaned
        UNION ALL
        SELECT * FROM silver.grade_11_cleaned
        UNION ALL
        SELECT * FROM silver.grade_12_cleaned
    )
    INSERT INTO gold.grade_summary (
        grade_band, student_count, avg_of_averages,
        pass_count, fail_count, pass_rate_pct
    )
    SELECT
        grade_band,
        COUNT(*) AS student_count,
        CAST(AVG(average_mark) AS DECIMAL(5,2)) AS avg_of_averages,
        SUM(CASE WHEN overall_result = 'PASS' THEN 1 ELSE 0 END) AS pass_count,
        SUM(CASE WHEN overall_result = 'FAIL' THEN 1 ELSE 0 END) AS fail_count,
        CAST(
            100.0 * SUM(CASE WHEN overall_result = 'PASS' THEN 1 ELSE 0 END) / COUNT(*)
            AS DECIMAL(5,2)
        ) AS pass_rate_pct
    FROM all_silver
    GROUP BY grade_band
    ORDER BY grade_band;

    -- 2. Load gold.subject_performance (21 rows: 3 grade bands x 7 subjects)
    TRUNCATE TABLE gold.subject_performance;

    WITH all_silver AS (
        SELECT * FROM silver.grade_10_cleaned
        UNION ALL
        SELECT * FROM silver.grade_11_cleaned
        UNION ALL
        SELECT * FROM silver.grade_12_cleaned
    )
    INSERT INTO gold.subject_performance (
        grade_band, subject, avg_mark, min_mark, max_mark, fail_count
    )
    SELECT
        s.grade_band,
        u.subject,
        CAST(AVG(CAST(u.mark AS DECIMAL(5,2))) AS DECIMAL(5,2)) AS avg_mark,
        MIN(u.mark) AS min_mark,
        MAX(u.mark) AS max_mark,
        SUM(CASE WHEN u.mark < 40 THEN 1 ELSE 0 END) AS fail_count
    FROM all_silver s
    CROSS APPLY (
        VALUES
            ('Mathematics',             s.mathematics_mark),
            ('Physical Science',        s.physical_science_mark),
            ('Life Sciences',           s.life_sciences_mark),
            ('English Home Language',   s.english_home_language_mark),
            ('Life Orientation',        s.life_orientation_mark),
            ('Information Technology',  s.information_technology_mark),
            ('Agricultural Science',    s.agricultural_science_mark)
    ) u (subject, mark)
    GROUP BY s.grade_band, u.subject
    ORDER BY s.grade_band, u.subject;
END;
GO
