-- ============================================================
-- DATA CLEANING PIPELINE
-- Author: Mark Jesson Esparagoza
-- Description: Step-by-step SQL pipeline to clean raw customer
--              data before loading into analytics tables.
-- ============================================================


-- STEP 0: View the raw data to understand its state
SELECT * FROM raw_customers LIMIT 20;


-- ------------------------------------------------------------
-- STEP 1: Identify and Remove Duplicate Records
-- Issue: Same customer may appear multiple times
-- ------------------------------------------------------------
WITH deduped AS (
      SELECT
          *,
          ROW_NUMBER() OVER (
              PARTITION BY email
              ORDER BY created_at ASC  -- Keep the earliest record
          ) AS row_num
      FROM raw_customers
  )
SELECT * INTO staging_customers
FROM deduped
WHERE row_num = 1;

-- Verify: count should be less than raw if duplicates existed
SELECT
    (SELECT COUNT(*) FROM raw_customers)    AS raw_count,
    (SELECT COUNT(*) FROM staging_customers) AS deduped_count,
    (SELECT COUNT(*) FROM raw_customers) -
    (SELECT COUNT(*) FROM staging_customers) AS duplicates_removed;


-- ------------------------------------------------------------
-- STEP 2: Standardize Text Casing & Trim Whitespace
-- Issue: Inconsistent names and channel labels
-- ------------------------------------------------------------
UPDATE staging_customers
SET
    name               = INITCAP(TRIM(name)),
    acquisition_channel = INITCAP(TRIM(acquisition_channel)),
    email              = LOWER(TRIM(email));


-- ------------------------------------------------------------
-- STEP 3: Flag NULL or Invalid Email Addresses
-- Issue: Some records have missing or malformed emails
-- ------------------------------------------------------------
SELECT
    customer_id,
    name,
    email,
    CASE
        WHEN email IS NULL            THEN 'Missing'
        WHEN email NOT LIKE '%@%.%'   THEN 'Invalid Format'
        ELSE 'Valid'
    END AS email_status
FROM staging_customers
WHERE email IS NULL OR email NOT LIKE '%@%.%';

-- Move invalid emails to a review table
CREATE TABLE flagged_customers AS
SELECT *, 'Invalid or Missing Email' AS flag_reason
FROM staging_customers
WHERE email IS NULL OR email NOT LIKE '%@%.%';

-- Remove them from staging
DELETE FROM staging_customers
WHERE email IS NULL OR email NOT LIKE '%@%.%';


-- ------------------------------------------------------------
-- STEP 4: Standardize Phone Number Format
-- Issue: Phone numbers stored in various formats
-- ------------------------------------------------------------
UPDATE staging_customers
SET phone = REGEXP_REPLACE(phone, '[^0-9]', '', 'g');

-- Flag phone numbers that are too short or too long
SELECT customer_id, name, phone
FROM staging_customers
WHERE LENGTH(phone) NOT BETWEEN 10 AND 12;


-- ------------------------------------------------------------
-- STEP 5: Filter Out Invalid Signup Dates
-- Issue: Future dates or dates before 2010 are likely errors
-- ------------------------------------------------------------
SELECT customer_id, name, signup_date
FROM staging_customers
WHERE signup_date > CURRENT_DATE
   OR signup_date < '2010-01-01';

DELETE FROM staging_customers
WHERE signup_date > CURRENT_DATE
   OR signup_date < '2010-01-01';


-- ------------------------------------------------------------
-- STEP 6: Final Quality Check
-- Confirm the clean dataset is ready for analysis
-- ------------------------------------------------------------
SELECT
    COUNT(*)                                    AS total_clean_records,
    COUNT(CASE WHEN email IS NULL THEN 1 END)   AS null_emails,
    COUNT(CASE WHEN name IS NULL THEN 1 END)    AS null_names,
    COUNT(CASE WHEN phone IS NULL THEN 1 END)   AS null_phones,
    MIN(signup_date)                            AS earliest_signup,
    MAX(signup_date)                            AS latest_signup
FROM staging_customers;


-- ------------------------------------------------------------
-- STEP 7: Load Clean Data into Final Table
-- ------------------------------------------------------------
CREATE TABLE clean_customers AS
SELECT
    customer_id,
    name,
    email,
    phone,
    acquisition_channel,
    signup_date,
    CURRENT_TIMESTAMP AS cleaned_at
FROM staging_customers;
