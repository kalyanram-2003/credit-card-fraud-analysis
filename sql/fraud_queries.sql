-- ============================================================
-- FRAUD ANALYSIS — SQL QUERIES
-- Credit Card Fraud Analysis | JPMorgan DA Portfolio Project
-- Database: fraud_analysis | Table: transactions
-- ============================================================


-- ============================================================
-- QUERY 1: Overall KPI Summary
-- ============================================================
SELECT
    COUNT(*)                                    AS total_transactions,
    SUM("Class")                                AS total_fraud,
    COUNT(*) - SUM("Class")                     AS total_legitimate,
    ROUND(AVG("Class") * 100, 3)                AS fraud_rate_pct,
    ROUND(AVG("Amount")::numeric, 2)            AS avg_transaction_amt,
    ROUND(MAX("Amount")::numeric, 2)            AS max_transaction_amt
FROM transactions;


-- ============================================================
-- QUERY 2: Fraud Rate by Hour of Day
-- Identifies peak fraud windows for risk monitoring
-- ============================================================
SELECT
    hour_of_day,
    COUNT(*)                                        AS total_transactions,
    SUM("Class")                                    AS fraud_count,
    ROUND(SUM("Class") * 100.0 / COUNT(*), 4)       AS fraud_rate_pct,
    ROUND(AVG("Amount")::numeric, 2)                AS avg_amount
FROM transactions
GROUP BY hour_of_day
ORDER BY fraud_rate_pct DESC;


-- ============================================================
-- QUERY 3: Fraud Rate by Amount Bucket
-- Shows which transaction size carries highest fraud risk
-- ============================================================
SELECT
    amount_bucket,
    COUNT(*)                                        AS total_transactions,
    SUM("Class")                                    AS fraud_count,
    ROUND(SUM("Class") * 100.0 / COUNT(*), 4)       AS fraud_rate_pct,
    ROUND(AVG("Amount")::numeric, 2)                AS avg_amount
FROM transactions
WHERE amount_bucket IS NOT NULL
GROUP BY amount_bucket
ORDER BY fraud_rate_pct DESC;


-- ============================================================
-- QUERY 4: Rolling 7-Hour Fraud Trend (Window Function)
-- Smooths fraud count to surface sustained risk windows
-- ============================================================
WITH hourly_fraud AS (
    SELECT
        hour_of_day,
        SUM("Class") AS fraud_count,
        COUNT(*)     AS total_count
    FROM transactions
    GROUP BY hour_of_day
)
SELECT
    hour_of_day,
    fraud_count,
    total_count,
    ROUND(
        AVG(fraud_count) OVER (
            ORDER BY hour_of_day
            ROWS BETWEEN 3 PRECEDING AND 3 FOLLOWING
        ), 2
    ) AS rolling_7hr_avg_fraud,
    ROUND(
        SUM(fraud_count) OVER (
            ORDER BY hour_of_day
        )::numeric, 0
    ) AS cumulative_fraud
FROM hourly_fraud
ORDER BY hour_of_day;


-- ============================================================
-- QUERY 5: Top 10 Highest-Risk Transactions
-- Flags individual transactions with highest fraud probability
-- ============================================================
SELECT
    "Time",
    "Amount",
    hour_of_day,
    amount_bucket,
    "Class"             AS is_fraud,
    ROUND("V1"::numeric, 4) AS v1_score,
    ROUND("V3"::numeric, 4) AS v3_score,
    ROUND("V4"::numeric, 4) AS v4_score,
    ROUND("V10"::numeric, 4) AS v10_score,
    ROUND("V14"::numeric, 4) AS v14_score
FROM transactions
WHERE "Class" = 1
ORDER BY "Amount" DESC
LIMIT 10;


-- ============================================================
-- QUERY 6: Fraud vs Legitimate — Amount Comparison
-- Compares statistical distribution of amounts by class
-- ============================================================
SELECT
    CASE WHEN "Class" = 1 THEN 'Fraud' ELSE 'Legitimate' END AS transaction_type,
    COUNT(*)                                AS count,
    ROUND(AVG("Amount")::numeric, 2)        AS avg_amount,
    ROUND(MIN("Amount")::numeric, 2)        AS min_amount,
    ROUND(MAX("Amount")::numeric, 2)        AS max_amount,
    ROUND(STDDEV("Amount")::numeric, 2)     AS stddev_amount,
    PERCENTILE_CONT(0.5) WITHIN GROUP
        (ORDER BY "Amount")                 AS median_amount
FROM transactions
GROUP BY "Class"
ORDER BY "Class" DESC;


-- ============================================================
-- QUERY 7: Hourly Transaction Volume with Fraud Rate
-- Used for Power BI time-series dashboard
-- ============================================================
SELECT
    hour_of_day,
    COUNT(*)                                        AS total_volume,
    SUM("Class")                                    AS fraud_volume,
    COUNT(*) - SUM("Class")                         AS legit_volume,
    ROUND(SUM("Class") * 100.0 / COUNT(*), 4)       AS fraud_rate_pct,
    ROUND(AVG("Amount")::numeric, 2)                AS avg_amount,
    ROUND(SUM("Amount")::numeric, 2)                AS total_amount
FROM transactions
GROUP BY hour_of_day
ORDER BY hour_of_day;


-- ============================================================
-- QUERY 8: Cumulative Fraud Exposure by Amount Bucket
-- Business use: prioritise which segments to monitor first
-- ============================================================
WITH bucket_stats AS (
    SELECT
        amount_bucket,
        COUNT(*)                            AS total_txns,
        SUM("Class")                        AS fraud_count,
        ROUND(SUM("Amount")::numeric, 2)    AS total_amount_at_risk
    FROM transactions
    WHERE "Class" = 1
        AND amount_bucket IS NOT NULL
    GROUP BY amount_bucket
)
SELECT
    amount_bucket,
    fraud_count,
    total_amount_at_risk,
    ROUND(fraud_count * 100.0 / SUM(fraud_count) OVER (), 2) AS pct_of_total_fraud,
    SUM(fraud_count) OVER (
        ORDER BY fraud_count DESC
    ) AS cumulative_fraud_count
FROM bucket_stats
ORDER BY fraud_count DESC;