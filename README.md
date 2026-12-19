# Prelim Science Marks — Medallion Data Warehouse (SSIS & SQL Server)

An end-to-end Data Engineering practice project implementing a **Bronze → Silver → Gold Medallion Architecture** using **SQL Server (SSMS)**, **SQL Server Integration Services (SSIS)**, and **Windows Task Scheduler**.

## Architecture Overview
* **Bronze (`bronze.grade_10_raw`, `11_raw`, `12_raw`):** Raw CSV ingestion split by grade band via SSIS `Conditional Split` with all columns stored as `VARCHAR(50)` to preserve source fidelity.
* **Silver (`silver.grade_10_cleaned`, `11_cleaned`, `12_cleaned`):** Standardized Title Case names, `INT` subject mark casting, derived `grade_band`, `subjects_failed`, and `overall_result` (`PASS` / `FAIL`).
* **Gold (`gold.grade_summary`, `gold.subject_performance`):** Reporting-ready cohort and subject-level aggregations built via T-SQL `GROUP BY` and `CROSS APPLY` unpivoting.

See [`docs/architecture_diagrams.md`](docs/architecture_diagrams.md) for the full Mermaid pipeline flowchart and Entity-Relationship diagram.

## Pass/Fail Threshold Justification (40-Mark Rule)
In alignment with South Africa's **National Senior Certificate (NSC)** assessment standards, **40%** is the minimum pass requirement for Home Language and core gateway subjects required for a Bachelor's pass. A student is classified as `PASS` only if all 7 subjects meet or exceed 40 marks (`subjects_failed = 0`).

## Data Quality Audit Findings
* **Record Completeness:** All 100 student records (`33` Grade 10, `24` Grade 11, `43` Grade 12) ingested cleanly with `0` null or out-of-range (`< 0` or `> 100`) marks.
* **Uniqueness & Arithmetic Integrity:** `0` duplicate `student_id`s or `student_name`s detected; all source `total_mark` values matched the exact sum of the 7 individual subject marks.
* **Idempotency:** Both SSIS Bronze ingestion and T-SQL Silver/Gold stored procedures use `TRUNCATE` + reload patterns so scheduled runs never create duplicate records.

## Gold Summary Results (`gold.grade_summary`)
| Grade Band | Students | Avg of Averages | Pass Count | Fail Count | Pass Rate (%) |
| :---: | :---: | :---: | :---: | :---: | :---: |
| **10** | 33 | 46.10 | 1 | 32 | 3.03% |
| **11** | 24 | 49.23 | 2 | 22 | 8.33% |
| **12** | 43 | 51.05 | 3 | 40 | 6.98% |
