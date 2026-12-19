-- ============================================================================
-- 01_create_schemas_and_tables.sql
-- Idempotent DDL script for prelim_science_dw (Medallion Architecture)
-- ============================================================================

IF DB_ID(N'prelim_science_dw') IS NULL
BEGIN
    CREATE DATABASE prelim_science_dw;
END;
GO

USE prelim_science_dw;
GO

-- Create Medallion schemas if they do not exist
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'bronze')
    EXEC(N'CREATE SCHEMA bronze');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'silver')
    EXEC(N'CREATE SCHEMA silver');
GO

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = N'gold')
    EXEC(N'CREATE SCHEMA gold');
GO

-- ============================================================================
-- 1. BRONZE TABLES (All VARCHAR so raw CSV data lands untouched)
-- ============================================================================
DROP TABLE IF EXISTS bronze.grade_10_raw;
CREATE TABLE bronze.grade_10_raw (
    student_id                    VARCHAR(50),
    student_name                  VARCHAR(150),
    grade                         VARCHAR(20),
    mathematics_mark              VARCHAR(20),
    physical_science_mark         VARCHAR(20),
    life_sciences_mark            VARCHAR(20),
    english_home_language_mark    VARCHAR(20),
    life_orientation_mark         VARCHAR(20),
    information_technology_mark   VARCHAR(20),
    agricultural_science_mark     VARCHAR(20),
    total_mark                    VARCHAR(20),
    average_mark                  VARCHAR(20)
);
GO

DROP TABLE IF EXISTS bronze.grade_11_raw;
CREATE TABLE bronze.grade_11_raw (
    student_id                    VARCHAR(50),
    student_name                  VARCHAR(150),
    grade                         VARCHAR(20),
    mathematics_mark              VARCHAR(20),
    physical_science_mark         VARCHAR(20),
    life_sciences_mark            VARCHAR(20),
    english_home_language_mark    VARCHAR(20),
    life_orientation_mark         VARCHAR(20),
    information_technology_mark   VARCHAR(20),
    agricultural_science_mark     VARCHAR(20),
    total_mark                    VARCHAR(20),
    average_mark                  VARCHAR(20)
);
GO

DROP TABLE IF EXISTS bronze.grade_12_raw;
CREATE TABLE bronze.grade_12_raw (
    student_id                    VARCHAR(50),
    student_name                  VARCHAR(150),
    grade                         VARCHAR(20),
    mathematics_mark              VARCHAR(20),
    physical_science_mark         VARCHAR(20),
    life_sciences_mark            VARCHAR(20),
    english_home_language_mark    VARCHAR(20),
    life_orientation_mark         VARCHAR(20),
    information_technology_mark   VARCHAR(20),
    agricultural_science_mark     VARCHAR(20),
    total_mark                    VARCHAR(20),
    average_mark                  VARCHAR(20)
);
GO

-- ============================================================================
-- 2. SILVER TABLES (Typed, cleaned, and enriched)
-- ============================================================================
DROP TABLE IF EXISTS silver.grade_10_cleaned;
CREATE TABLE silver.grade_10_cleaned (
    student_id                    VARCHAR(50)  NOT NULL,
    student_name                  VARCHAR(150) NULL,
    grade                         VARCHAR(20)  NULL,
    grade_band                    VARCHAR(10)  NULL,
    mathematics_mark              INT          NULL,
    physical_science_mark         INT          NULL,
    life_sciences_mark            INT          NULL,
    english_home_language_mark    INT          NULL,
    life_orientation_mark         INT          NULL,
    information_technology_mark   INT          NULL,
    agricultural_science_mark     INT          NULL,
    total_mark                    INT          NULL,
    average_mark                  DECIMAL(5,2) NULL,
    subjects_failed               INT          NULL,
    overall_result                VARCHAR(10)  NULL,
    CONSTRAINT pk_silver_grade_10_cleaned PRIMARY KEY (student_id)
);
GO

DROP TABLE IF EXISTS silver.grade_11_cleaned;
CREATE TABLE silver.grade_11_cleaned (
    student_id                    VARCHAR(50)  NOT NULL,
    student_name                  VARCHAR(150) NULL,
    grade                         VARCHAR(20)  NULL,
    grade_band                    VARCHAR(10)  NULL,
    mathematics_mark              INT          NULL,
    physical_science_mark         INT          NULL,
    life_sciences_mark            INT          NULL,
    english_home_language_mark    INT          NULL,
    life_orientation_mark         INT          NULL,
    information_technology_mark   INT          NULL,
    agricultural_science_mark     INT          NULL,
    total_mark                    INT          NULL,
    average_mark                  DECIMAL(5,2) NULL,
    subjects_failed               INT          NULL,
    overall_result                VARCHAR(10)  NULL,
    CONSTRAINT pk_silver_grade_11_cleaned PRIMARY KEY (student_id)
);
GO

DROP TABLE IF EXISTS silver.grade_12_cleaned;
CREATE TABLE silver.grade_12_cleaned (
    student_id                    VARCHAR(50)  NOT NULL,
    student_name                  VARCHAR(150) NULL,
    grade                         VARCHAR(20)  NULL,
    grade_band                    VARCHAR(10)  NULL,
    mathematics_mark              INT          NULL,
    physical_science_mark         INT          NULL,
    life_sciences_mark            INT          NULL,
    english_home_language_mark    INT          NULL,
    life_orientation_mark         INT          NULL,
    information_technology_mark   INT          NULL,
    agricultural_science_mark     INT          NULL,
    total_mark                    INT          NULL,
    average_mark                  DECIMAL(5,2) NULL,
    subjects_failed               INT          NULL,
    overall_result                VARCHAR(10)  NULL,
    CONSTRAINT pk_silver_grade_12_cleaned PRIMARY KEY (student_id)
);
GO

-- ============================================================================
-- 3. GOLD TABLES (Aggregated reporting tables)
-- ============================================================================
DROP TABLE IF EXISTS gold.grade_summary;
CREATE TABLE gold.grade_summary (
    grade_band                    VARCHAR(10)  NOT NULL,
    student_count                 INT          NULL,
    avg_of_averages               DECIMAL(5,2) NULL,
    pass_count                    INT          NULL,
    fail_count                    INT          NULL,
    pass_rate_pct                 DECIMAL(5,2) NULL,
    CONSTRAINT pk_gold_grade_summary PRIMARY KEY (grade_band)
);
GO

DROP TABLE IF EXISTS gold.subject_performance;
CREATE TABLE gold.subject_performance (
    grade_band                    VARCHAR(10)  NOT NULL,
    subject                       VARCHAR(50)  NOT NULL,
    avg_mark                      DECIMAL(5,2) NULL,
    min_mark                      INT          NULL,
    max_mark                      INT          NULL,
    fail_count                    INT          NULL,
    CONSTRAINT pk_gold_subject_performance PRIMARY KEY (grade_band, subject)
);
GO
