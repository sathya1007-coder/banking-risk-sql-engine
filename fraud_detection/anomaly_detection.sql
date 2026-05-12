-- Fraud anomaly detection rules.

SET search_path TO banking_risk;

-- 1. Category-level amount z-score.
WITH category_stats AS (
    SELECT
        transaction_category,
        AVG(amount) AS avg_amount,
        STDDEV_POP(amount) AS stddev_amount
    FROM fact_transaction
    GROUP BY transaction_category
),
scored_transactions AS (
    SELECT
        ft.transaction_key,
        ft.customer_key,
        ft.transaction_time,
        ft.transaction_category,
        ft.amount,
        cs.avg_amount,
        cs.stddev_amount,
        (ft.amount - cs.avg_amount) / NULLIF(cs.stddev_amount, 0) AS amount_z_score
    FROM fact_transaction ft
    JOIN category_stats cs
        ON ft.transaction_category = cs.transaction_category
)
SELECT
    transaction_key,
    customer_key,
    transaction_time,
    transaction_category,
    ROUND(amount, 2) AS amount,
    ROUND(amount_z_score, 2) AS amount_z_score
FROM scored_transactions
WHERE amount_z_score >= 4
ORDER BY amount_z_score DESC;

-- 2. Cross-region merchant mismatch signals.
SELECT
    ft.transaction_key,
    ft.customer_key,
    ft.transaction_time,
    ft.origin_zip_code,
    dm.merchant_zip_code,
    ft.transaction_category,
    ft.amount
FROM fact_transaction ft
JOIN dim_merchant dm
    ON ft.merchant_key = dm.merchant_key
WHERE ft.origin_zip_code IS NOT NULL
  AND dm.merchant_zip_code IS NOT NULL
  AND ft.origin_zip_code <> dm.merchant_zip_code
  AND ft.amount >= 5000
ORDER BY ft.amount DESC;

-- 3. Insert high-value category outlier alerts.
INSERT INTO fraud_alert (
    customer_key,
    transaction_key,
    alert_type,
    severity,
    amount,
    details
)
WITH category_stats AS (
    SELECT
        transaction_category,
        AVG(amount) AS avg_amount,
        STDDEV_POP(amount) AS stddev_amount
    FROM fact_transaction
    GROUP BY transaction_category
),
scored_transactions AS (
    SELECT
        ft.transaction_key,
        ft.customer_key,
        ft.transaction_category,
        ft.amount,
        (ft.amount - cs.avg_amount) / NULLIF(cs.stddev_amount, 0) AS amount_z_score
    FROM fact_transaction ft
    JOIN category_stats cs
        ON ft.transaction_category = cs.transaction_category
)
SELECT
    customer_key,
    transaction_key,
    'CATEGORY_AMOUNT_OUTLIER' AS alert_type,
    CASE
        WHEN amount_z_score >= 6 THEN 'CRITICAL'
        WHEN amount_z_score >= 5 THEN 'HIGH'
        ELSE 'MEDIUM'
    END AS severity,
    amount,
    JSONB_BUILD_OBJECT(
        'transaction_category', transaction_category,
        'amount_z_score', ROUND(amount_z_score::NUMERIC, 2),
        'rule', 'category amount z-score >= 4'
    ) AS details
FROM scored_transactions st
WHERE amount_z_score >= 4
  AND NOT EXISTS (
      SELECT 1
      FROM fraud_alert fa
      WHERE fa.transaction_key = st.transaction_key
        AND fa.alert_type = 'CATEGORY_AMOUNT_OUTLIER'
  );

