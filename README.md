# Prelim Science Marks — Medallion Data Warehouse (SSIS & SQL Server)

An end-to-end Data Engineering project implementing a **Bronze → Silver → Gold Medallion Architecture** using **SQL Server (SSMS)**, **SQL Server Integration Services (SSIS)**, **SSIS Catalog (`SSISDB`)**, and **SQL Server Agent**.

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Tech Stack](#tech-stack)
3. [Repository Structure](#repository-structure)
4. [Medallion Architecture](#medallion-architecture)
5. [Pass/Fail Threshold Justification (40-Mark Rule)](#passfail-threshold-justification-40-mark-rule)
6. [Data Quality Audit Findings](#data-quality-audit-findings)
7. [Gold Summary & Validation Results](#gold-summary--validation-results)
8. [Deployment & Automation (`SSISDB` + SQL Server Agent)](#deployment--automation-ssisdb--sql-server-agent)

---

## Project Overview

This pipeline ingests raw Grade 10, 11, and 12 preliminary science student marks from CSV, routes records by grade band into a raw **Bronze** layer, cleans and enriches student-level performance metrics in the **Silver** layer, and builds reporting-ready cohort and subject-level aggregations in the **Gold** layer.

## Tech Stack

* **ETL & Orchestration:** SQL Server Integration Services (SSIS / Visual Studio)
* **Deployment & Scheduling:** SSIS Catalog (`SSISDB`), SQL Server Agent & Windows Task Scheduler (`DTExec.exe`)
* **Database & Transformations:** Microsoft SQL Server & T-SQL (SSMS)
* **Documentation & Version Control:** Markdown, Mermaid Diagrams, Git & GitHub

## Repository Structure

```text
prelim-science-marks-ssis/
├── data/
│   └── prelim_science_students_marks.csv
├── docs/
│   ├── PNG/
│   │   ├── 01_gold_validation_row_recon_brnz_slvr_gold.png
│   │   ├── 02_gold_validation_cohort_summary_by_grade.png
│   │   ├── 03_gold_validation_subj_difficulty_per_grade.png
│   │   ├── 04_gold_validation_silver_top3_students_per_grade.png
│   │   └── 05_gold_validation_students_failed_1subject.png
│   └── architecture_diagrams.md
├── sql/
│   ├── 01_create_schemas_and_tables.sql
│   ├── 02_sp_load_silver.sql
│   ├── 03_sp_load_gold.sql
│   ├── 04_gold_validation_queries.sql
│   ├── 05_gold_validation_queries.sql
│   └── 06_gold_validation_queries.sql
├── ssis/
│   └── prelim_science_etl/
├── .gitignore
└── README.md
```

---


## Medallion Architecture

• Bronze (bronze.grade_10_raw, 11_raw, 12_raw): Raw CSV ingestion split by grade band via SSIS Conditional Split with all columns stored as VARCHAR(50) to preserve source fidelity.
• Silver (silver.grade_10_cleaned, 11_cleaned, 12_cleaned): Standardized Title Case names, INT subject mark casting, derived grade_band, subjects_failed, and overall_result (PASS / FAIL).
• Gold (gold.grade_summary, gold.subject_performance): Reporting-ready cohort and subject-level aggregations built via T-SQL GROUP BY and CROSS APPLY unpivoting.
View the full Mermaid pipeline flowchart and Entity-Relationship diagram in `docs/architecture_diagrams.md`.

## Pass/Fail Threshold Justification (40-Mark Rule)

In alignment with South Africa's National Senior Certificate (NSC) assessment standards, 40% is the minimum pass requirement for Home Language and core gateway subjects required for a Bachelor's pass. A student is classified as PASS only if all 7 subjects meet or exceed 40 marks (subjects_failed = 0).

## Data Quality Audit Findings

• Record Completeness: All 100 student records (33 Grade 10, 24 Grade 11, 43 Grade 12) ingested cleanly with 0 null or out-of-range (< 0 or > 100) marks.
• Uniqueness & Arithmetic Integrity: 0 duplicate student_ids or student_names detected; all source total_mark values matched the exact sum of the 7 individual subject marks.
• Idempotency: Both SSIS Bronze ingestion and T-SQL Silver/Gold stored procedures use TRUNCATE + reload patterns so scheduled runs never create duplicate records.

## Gold Summary & Validation Results


Cohort Summary (gold.grade_summary)


Grade Band	Students	Avg of Averages	Pass Count	Fail Count	Pass Rate (%)
10       	33	        46.10	        1	        32	        3.03%
11      	24	        49.23	        2	        22	        8.33%
12      	43	        51.05	        3	        40	        6.98%


Validation & Analytical Query Outputs

1. End-to-End Row Reconciliation:
2. Cohort Summary by Grade:
3. Subject Difficulty Ranking per Grade:
4. Top 3 Performing Students per Grade:
5. Borderline Intervention Candidates (Failed Only 1 Subject):

## Deployment & Automation (SSISDB + SQL Server Agent)

1. Database Setup: Execute sql/01_create_schemas_and_tables.sql, sql/02_sp_load_silver.sql, and sql/03_sp_load_gold.sql in SSMS to initialize prelim_science_dw and the Medallion stored procedures.
2. SSIS Catalog Deployment (SSISDB): Built and deployed ssis/prelim_science_etl using the Project Deployment Model (.ispac) to /SSISDB/PrelimScience_Folder/prelim_science_etl on SQL Server, enabling built-in execution logging and Overview Reports.
3. Production Scheduling: Configured a SQL Server Agent Job (PrelimScience_Medallion_Daily_Job) pointing to /SSISDB/PrelimScience_Folder/prelim_science_etl/Package.dtsx with a daily schedule (also tested via Windows Task Scheduler using DTExec.exe).