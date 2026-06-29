# Data Cleaning Pipeline

A practical ETL (Extract, Transform, Load) project demonstrating how to take raw, messy data and transform it into a clean, analysis-ready format using SQL.

This is one of the most critical skills in data analytics and data engineering — real-world data is almost never clean out of the box.

---

## The Problem

Raw data from operational systems often contains:
- Duplicate records
- Inconsistent formatting (e.g., phone numbers, dates)
- NULL / missing values
- Invalid entries (e.g., negative prices, future birthdates)
- Inconsistent category labels (e.g., 'email' vs 'Email' vs 'EMAIL')

---

## Project Structure

```
data-cleaning-pipeline/
├── README.md
├── raw/
│   └── raw_customers.json       # Messy source data
└── sql/
    └── cleaning_pipeline.sql    # Step-by-step cleaning queries
    ```

    ---

    ## Cleaning Steps Applied

    | Step | Issue | Fix |
    |---|---|---|
    | 1 | Duplicate customer records | Deduplicate using ROW_NUMBER() |
    | 2 | Inconsistent channel casing | Standardize with UPPER() / INITCAP() |
    | 3 | NULL email addresses | Flag and isolate for review |
    | 4 | Phone number formatting | Strip non-numeric characters |
    | 5 | Invalid signup dates | Filter out future-dated records |
    | 6 | Whitespace in name fields | TRIM() all string columns |

    ---

    ## Tools Used

    - **SQL** (PostgreSQL-compatible)
    - **JSON** for raw data input
    - Applicable to any SQL-based environment (BigQuery, Snowflake, PostgreSQL, MySQL)

    ---

    *Part of my data analyst portfolio. Connect with me on [LinkedIn](https://linkedin.com/in/esparagoza-mark).*
