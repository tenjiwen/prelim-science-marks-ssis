-- ============================================================================
-- 06_gold_validation_queries.sql
-- Pipeline row-count reconciliation & analytical reporting queries
-- ============================================================================

USE prelim_science_dw;
GO

-- ============================================================================
-- 1. END-TO-END ROW RECONCILIATION (Bronze vs. Silver vs. Gold)
-- ============================================================================
SELECT 'bronze.grade_10_raw'        AS table_name, COUNT(*) AS row_count FROM bronze.grade_10_raw
UNION ALL
SELECT 'bronze.grade_11_raw',                      COUNT(*) FROM bronze.grade_11_raw
UNION ALL
SELECT 'bronze.grade_12_raw',                      COUNT(*) FROM bronze.grade_12_raw
UNION ALL
SELECT 'silver.grade_10_cleaned',                  COUNT(*) FROM silver.grade_10_cleaned
UNION ALL
SELECT 'silver.grade_11_cleaned',                  COUNT(*) FROM silver.grade_11_cleaned
UNION ALL
SELECT 'silver.grade_12_cleaned',                  COUNT(*) FROM silver.grade_12_cleaned
UNION ALL
SELECT 'gold.grade_summary',                       COUNT(*) FROM gold.grade_summary
UNION ALL
SELECT 'gold.subject_performance',                 COUNT(*) FROM gold.subject_performance;
GO

-- ============================================================================
-- 2. COHORT SUMMARY OVERVIEW (Ordered by Grade Band)
-- ============================================================================
SELECT
    grade_band,
    student_count,
    avg_of_averages,
    pass_count,
    fail_count,
    pass_rate_pct
FROM gold.grade_summary
ORDER BY grade_band;
GO

-- ============================================================================
-- 3. SUBJECT DIFFICULTY RANKING PER GRADE (Highest Failure Count First)
-- ============================================================================
SELECT
    sp.grade_band,
    DENSE_RANK() OVER (
        PARTITION BY sp.grade_band
        ORDER BY sp.fail_count DESC, sp.avg_mark ASC
    ) AS difficulty_rank,
    sp.subject,
    sp.avg_mark,
    sp.min_mark,
    sp.max_mark,
    sp.fail_count,
    CAST(100.0 * sp.fail_count / gs.student_count AS DECIMAL(5,2)) AS subject_fail_rate_pct
FROM gold.subject_performance sp
INNER JOIN gold.grade_summary gs
    ON sp.grade_band = gs.grade_band
ORDER BY sp.grade_band, difficulty_rank;
GO

-- ============================================================================
-- 4. TOP 3 PERFORMING STUDENTS PER GRADE BAND (From Silver Layer)
-- ============================================================================
WITH all_silver AS (
    SELECT * FROM silver.grade_10_cleaned
    UNION ALL
    SELECT * FROM silver.grade_11_cleaned
    UNION ALL
    SELECT * FROM silver.grade_12_cleaned
),
ranked_students AS (
    SELECT
        grade_band,
        student_id,
        student_name,
        total_mark,
        average_mark,
        subjects_failed,
        overall_result,
        ROW_NUMBER() OVER (
            PARTITION BY grade_band
            ORDER BY average_mark DESC, total_mark DESC
        ) AS grade_rank
    FROM all_silver
)
SELECT
    grade_band,
    grade_rank,
    student_id,
    student_name,
    total_mark,
    average_mark,
    overall_result
FROM ranked_students
WHERE grade_rank <= 3
ORDER BY grade_band, grade_rank;
GO

-- ============================================================================
-- 5. BORDERLINE STUDENTS (Failed Only 1 Subject — Intervention Candidates)
-- ============================================================================
WITH all_silver AS (
    SELECT * FROM silver.grade_10_cleaned
    UNION ALL
    SELECT * FROM silver.grade_11_cleaned
    UNION ALL
    SELECT * FROM silver.grade_12_cleaned
)
SELECT
    s.grade_band,
    s.student_id,
    s.student_name,
    s.subjects_failed,
    fs.failed_subjects,
    s.average_mark,
    s.overall_result
FROM all_silver s
CROSS APPLY (
    SELECT STRING_AGG(
        CONCAT(v.subject_name, ' (', v.mark, ')'),
        ', '
    ) AS failed_subjects
    FROM (
        VALUES
            ('Mathematics',             s.mathematics_mark),
            ('Physical Science',        s.physical_science_mark),
            ('Life Sciences',           s.life_sciences_mark),
            ('English Home Language',   s.english_home_language_mark),
            ('Life Orientation',        s.life_orientation_mark),
            ('Information Technology',  s.information_technology_mark),
            ('Agricultural Science',    s.agricultural_science_mark)
    ) v (subject_name, mark)
    WHERE v.mark < 40
) fs
WHERE s.subjects_failed = 1
ORDER BY s.grade_band, s.average_mark DESC;
GO
