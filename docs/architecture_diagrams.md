# Medallion Data Warehouse Architecture

## 1. Data Pipeline Flow

```mermaid
flowchart LR
    A[Source CSV\nprelim_science_students_marks.csv] --> B{Split by grade_band}
    B --> B10[Grade 10 subset]
    B --> B11[Grade 11 subset]
    B --> B12[Grade 12 subset]

    B10 --> S10[bronze.grade_10_raw]
    B11 --> S11[bronze.grade_11_raw]
    B12 --> S12[bronze.grade_12_raw]

    S10 --> C10[silver.grade_10_cleaned]
    S11 --> C11[silver.grade_11_cleaned]
    S12 --> C12[silver.grade_12_cleaned]

    C10 --> G1[gold.grade_summary]
    C11 --> G1
    C12 --> G1

    C10 --> G2[gold.subject_performance]
    C11 --> G2
    C12 --> G2
```

## 2. Entity-Relationship Diagram (Schema per Layer)

```mermaid
erDiagram
    BRONZE_GRADE_RAW {
        string student_id PK "Unique student identifier"
        string student_name "Full name as ingested from CSV"
        string grade "Raw grade string (10, 11, or 12)"
        int mathematics_mark "Raw mark out of 100"
        int physical_science_mark "Raw mark out of 100"
        int life_sciences_mark "Raw mark out of 100"
        int english_home_language_mark "Raw mark out of 100"
        int life_orientation_mark "Raw mark out of 100"
        int information_technology_mark "Raw mark out of 100"
        int agricultural_science_mark "Raw mark out of 100"
        int total_mark "Sum of all 7 subject marks"
        float average_mark "Mean mark across all 7 subjects"
    }

    SILVER_GRADE_CLEANED {
        string student_id PK, FK "References BRONZE_GRADE_RAW.student_id"
        string student_name "Standardized and trimmed full name"
        string grade "Validated numeric grade (10, 11, 12)"
        string grade_band FK "Standardized band (10, 11, 12)"
        int mathematics_mark "Validated mark (0-100)"
        int physical_science_mark "Validated mark (0-100)"
        int life_sciences_mark "Validated mark (0-100)"
        int english_home_language_mark "Validated mark (0-100)"
        int life_orientation_mark "Validated mark (0-100)"
        int information_technology_mark "Validated mark (0-100)"
        int agricultural_science_mark "Validated mark (0-100)"
        int total_mark "Recalculated sum of valid marks"
        float average_mark "Recalculated percentage average"
        int subjects_failed "Count of subjects with mark < 40"
        string overall_result "PASS or FAIL status"
    }

    GOLD_GRADE_SUMMARY {
        string grade_band PK "Grade cohort (10, 11, 12)"
        int student_count "Total students in grade band"
        float avg_of_averages "Cohort mean of student averages"
        int pass_count "Number of students who passed"
        int fail_count "Number of students who failed"
        float pass_rate_pct "Percentage of cohort passing"
    }

    GOLD_SUBJECT_PERFORMANCE {
        string grade_band PK, FK "References GOLD_GRADE_SUMMARY.grade_band"
        string subject PK "Subject name"
        float avg_mark "Mean subject mark for grade band"
        int min_mark "Lowest subject mark recorded"
        int max_mark "Highest subject mark recorded"
        int fail_count "Students failing this subject"
    }

    BRONZE_GRADE_RAW ||--|| SILVER_GRADE_CLEANED : "cleaned into"
    SILVER_GRADE_CLEANED }o--|| GOLD_GRADE_SUMMARY : "aggregated into"
    SILVER_GRADE_CLEANED }o--|| GOLD_SUBJECT_PERFORMANCE : "aggregated into"
```
