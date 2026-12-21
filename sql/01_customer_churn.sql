-- 01_customer_churn.sql
-- Module 1: customer churn (IBM Telco customer churn, 7,043 customers, 33 columns)
--
-- Load the raw file with psql (one line), after Part 1:
--   \copy churn.raw_telco FROM '<path>/IBM_Telco_customer_churn_IBM_dataset.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')
-- Verified load: 7,043 rows, 7,043 distinct customers, 1,869 churned (26.54%),
-- 11 blank total_charges (all tenure 0).

-- Part 1: raw table (every column TEXT, loaded untouched)
DROP TABLE IF EXISTS churn.raw_telco;

CREATE TABLE churn.raw_telco (
    customer_id TEXT, cnt TEXT, country TEXT, state TEXT, city TEXT, zip_code TEXT,
    lat_long TEXT, latitude TEXT, longitude TEXT, gender TEXT, senior_citizen TEXT,
    partner TEXT, dependents TEXT, tenure_months TEXT, phone_service TEXT,
    multiple_lines TEXT, internet_service TEXT, online_security TEXT, online_backup TEXT,
    device_protection TEXT, tech_support TEXT, streaming_tv TEXT, streaming_movies TEXT,
    contract TEXT, paperless_billing TEXT, payment_method TEXT, monthly_charges TEXT,
    total_charges TEXT, churn_label TEXT, churn_value TEXT, churn_score TEXT,
    cltv TEXT, churn_reason TEXT
);

-- Part 2: clean view
-- Assumptions: blank total_charges (new customers, tenure 0) become NULL.
-- churn_score is left out on purpose: IBM calculated it with a prediction model,
-- so using it to explain churn would be circular.
CREATE OR REPLACE VIEW churn.vw_telco_clean AS
SELECT
    customer_id,
    state,
    city,
    gender,
    senior_citizen                                   AS is_senior,
    partner,
    dependents,
    tenure_months::int                               AS tenure_months,
    CASE
        WHEN tenure_months::int <= 12 THEN '1. 0-12 months'
        WHEN tenure_months::int <= 24 THEN '2. 13-24 months'
        WHEN tenure_months::int <= 48 THEN '3. 25-48 months'
        ELSE                               '4. 49-72 months'
    END                                              AS tenure_band,
    phone_service,
    multiple_lines,
    internet_service,
    online_security,
    online_backup,
    device_protection,
    tech_support,
    streaming_tv,
    streaming_movies,
    (online_security  = 'Yes')::int
      + (online_backup = 'Yes')::int
      + (device_protection = 'Yes')::int
      + (tech_support = 'Yes')::int                  AS protection_services,
    contract,
    paperless_billing,
    payment_method,
    monthly_charges::numeric(10,2)                   AS monthly_charges,
    NULLIF(TRIM(total_charges), '')::numeric(10,2)   AS total_charges,
    CASE
        WHEN monthly_charges::numeric < 35 THEN '1. Under 35'
        WHEN monthly_charges::numeric < 70 THEN '2. 35-69.99'
        WHEN monthly_charges::numeric < 90 THEN '3. 70-89.99'
        ELSE                                    '4. 90 and above'
    END                                              AS charge_band,
    churn_value::int                                 AS churned,
    NULLIF(TRIM(churn_reason), '')                   AS churn_reason,
    cltv::int                                        AS cltv
FROM churn.raw_telco;

-- Check (verified): 7,043 customers, 1,869 churned, 26.54%, avg monthly charges 64.76,
-- tenure 0-72. Churn by contract: Month-to-month 42.71%, One year 11.27%, Two year 2.83%.
