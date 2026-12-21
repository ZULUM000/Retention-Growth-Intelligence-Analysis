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

-- Part 3: insight views (one per business question)

-- Q1: headline numbers
CREATE OR REPLACE VIEW churn.vw_churn_kpis AS
SELECT
    COUNT(*)                                                          AS customers,
    SUM(churned)                                                      AS churned_customers,
    ROUND(100.0 * SUM(churned) / COUNT(*), 2)                         AS churn_rate_pct,
    ROUND(SUM(monthly_charges) FILTER (WHERE churned = 1), 2)         AS monthly_revenue_lost,
    ROUND(SUM(monthly_charges), 2)                                    AS total_monthly_revenue,
    ROUND(100.0 * SUM(monthly_charges) FILTER (WHERE churned = 1)
          / SUM(monthly_charges), 2)                                  AS revenue_lost_pct,
    ROUND(AVG(tenure_months) FILTER (WHERE churned = 1), 1)           AS avg_tenure_churned,
    ROUND(AVG(tenure_months) FILTER (WHERE churned = 0), 1)           AS avg_tenure_retained
FROM churn.vw_telco_clean;

-- Q2: contract type
CREATE OR REPLACE VIEW churn.vw_churn_by_contract AS
SELECT
    contract,
    COUNT(*)                                                          AS customers,
    SUM(churned)                                                      AS churned,
    ROUND(100.0 * SUM(churned) / COUNT(*), 2)                         AS churn_rate_pct,
    ROUND(100.0 * SUM(SUM(churned)) OVER (PARTITION BY contract)
          / SUM(SUM(churned)) OVER (), 2)                             AS share_of_all_churners_pct
FROM churn.vw_telco_clean
GROUP BY contract;

-- Q3: tenure bands
CREATE OR REPLACE VIEW churn.vw_churn_by_tenure_band AS
SELECT
    tenure_band,
    COUNT(*)                                                          AS customers,
    SUM(churned)                                                      AS churned,
    ROUND(100.0 * SUM(churned) / COUNT(*), 2)                         AS churn_rate_pct,
    ROUND(100.0 * SUM(churned) / SUM(SUM(churned)) OVER (), 2)        AS share_of_all_churners_pct
FROM churn.vw_telco_clean
GROUP BY tenure_band;

-- Q4: services and add-ons (one block per service, stacked with UNION ALL)
CREATE OR REPLACE VIEW churn.vw_churn_by_service AS
WITH long_form AS (
    SELECT 'Phone service'      AS service, phone_service      AS option, churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Multiple lines',     multiple_lines,     churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Internet service',   internet_service,   churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Online security',    online_security,    churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Online backup',      online_backup,      churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Device protection',  device_protection,  churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Tech support',       tech_support,       churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Streaming TV',       streaming_tv,       churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Streaming movies',   streaming_movies,   churned FROM churn.vw_telco_clean
)
SELECT
    service,
    option,
    COUNT(*)                                          AS customers,
    SUM(churned)                                      AS churned,
    ROUND(100.0 * SUM(churned) / COUNT(*), 2)         AS churn_rate_pct
FROM long_form
GROUP BY service, option;

-- Extra: number of protection add-ons held (0 to 4), internet customers only
CREATE OR REPLACE VIEW churn.vw_churn_by_protection AS
SELECT
    protection_services,
    COUNT(*)                                          AS customers,
    SUM(churned)                                      AS churned,
    ROUND(100.0 * SUM(churned) / COUNT(*), 2)         AS churn_rate_pct
FROM churn.vw_telco_clean
WHERE internet_service <> 'No'
GROUP BY protection_services;

-- Q5: payment method and paperless billing
CREATE OR REPLACE VIEW churn.vw_churn_by_payment AS
WITH long_form AS (
    SELECT 'Payment method'     AS factor, payment_method     AS option, churned FROM churn.vw_telco_clean
    UNION ALL SELECT 'Paperless billing', paperless_billing,   churned FROM churn.vw_telco_clean
)
SELECT
    factor,
    option,
    COUNT(*)                                          AS customers,
    SUM(churned)                                      AS churned,
    ROUND(100.0 * SUM(churned) / COUNT(*), 2)         AS churn_rate_pct
FROM long_form
GROUP BY factor, option;

-- Q6: monthly charge bands
CREATE OR REPLACE VIEW churn.vw_churn_by_charge_band AS
SELECT
    charge_band,
    COUNT(*)                                          AS customers,
    SUM(churned)                                      AS churned,
    ROUND(100.0 * SUM(churned) / COUNT(*), 2)         AS churn_rate_pct,
    ROUND(AVG(monthly_charges), 2)                    AS avg_monthly_charges
FROM churn.vw_telco_clean
GROUP BY charge_band;

-- Extra: why churners say they left
CREATE OR REPLACE VIEW churn.vw_churn_reasons AS
SELECT
    churn_reason,
    COUNT(*)                                          AS churned_customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_of_churners_pct,
    ROUND(SUM(monthly_charges), 2)                    AS monthly_revenue_lost
FROM churn.vw_telco_clean
WHERE churned = 1
GROUP BY churn_reason;

-- Verified results: baseline 26.54%; revenue lost 139,130.85 of 456,116.60 (30.50%);
-- avg tenure churned 18.0 vs retained 37.6 months.
-- Contract 42.71 / 11.27 / 2.83; tenure 47.44 / 28.71 / 20.39 / 9.51;
-- fiber 41.89 vs DSL 18.96; protection add-ons 0 to 4: 56.67 / 38.85 / 23.76 / 12.43 / 5.32;
-- electronic check 45.29; paperless 33.57 vs 16.33.

-- Part 4: risk tiers and revenue scenario
-- Rule-based score, one point each: month-to-month contract, tenure of 12 months or less,
-- fiber optic, electronic check, internet customer with neither online security nor tech support.
-- The rules were chosen from the same data they describe, so tier rates are descriptive,
-- not a measure of predictive accuracy.
CREATE OR REPLACE VIEW churn.vw_churn_scored AS
SELECT
    c.*,
    s.risk_score,
    CASE
        WHEN s.risk_score <= 1 THEN '1. Low (0-1)'
        WHEN s.risk_score <= 3 THEN '2. Medium (2-3)'
        ELSE                        '3. High (4-5)'
    END AS risk_tier
FROM churn.vw_telco_clean c
CROSS JOIN LATERAL (
    SELECT
        (c.contract = 'Month-to-month')::int
      + (c.tenure_months <= 12)::int
      + (c.internet_service = 'Fiber optic')::int
      + (c.payment_method = 'Electronic check')::int
      + (c.internet_service <> 'No'
         AND c.online_security = 'No'
         AND c.tech_support = 'No')::int AS risk_score
) s;

CREATE OR REPLACE VIEW churn.vw_churn_risk_tiers AS
SELECT
    risk_tier,
    COUNT(*)                                                       AS customers,
    SUM(churned)                                                   AS churned,
    ROUND(100.0 * SUM(churned) / COUNT(*), 2)                      AS churn_rate_pct,
    ROUND(100.0 * SUM(churned) / SUM(SUM(churned)) OVER (), 2)     AS share_of_all_churners_pct,
    ROUND(SUM(monthly_charges) FILTER (WHERE churned = 1), 2)      AS monthly_revenue_lost
FROM churn.vw_churn_scored
GROUP BY risk_tier;

-- Scenario (an assumption, not a forecast): High-tier churners cut by 10, 20 or 30 percent,
-- each saved customer keeps paying the same monthly charge.
CREATE OR REPLACE VIEW churn.vw_churn_revenue_scenario AS
WITH high AS (
    SELECT
        COUNT(*) FILTER (WHERE churned = 1)                         AS churners,
        SUM(monthly_charges) FILTER (WHERE churned = 1)             AS monthly_lost
    FROM churn.vw_churn_scored
    WHERE risk_tier = '3. High (4-5)'
),
s(reduction_pct) AS (VALUES (10), (20), (30))
SELECT
    reduction_pct,
    ROUND(churners * reduction_pct / 100.0)                         AS customers_retained,
    ROUND(monthly_lost * reduction_pct / 100.0, 2)                  AS monthly_revenue_saved,
    ROUND(monthly_lost * reduction_pct / 100.0 * 12, 2)             AS annual_revenue_saved
FROM high CROSS JOIN s;

-- Verified results: Low 2,998 customers, 5.30%; Medium 2,557, 29.57%; High 1,488, 64.11%
-- (51.04% of churners, 76,014.10 monthly revenue lost). Score 0 to 5: 2.52 / 8.96 / 21.27 /
-- 39.40 / 58.16 / 74.45%. Scenario at 10 / 20 / 30%: 7,601.41 / 15,202.82 / 22,804.23 a month.
