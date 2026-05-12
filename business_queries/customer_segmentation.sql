-- Customer segmentation for risk and portfolio management.

SET search_path TO banking_risk;

WITH loan_rollup AS (
    SELECT
        customer_key,
        COUNT(*) AS loan_count,
        SUM(loan_amount) AS loan_exposure,
        SUM(exposure_at_default) AS exposure_at_default
    FROM fact_loan
    GROUP BY customer_key
),
transaction_rollup AS (
    SELECT
        customer_key,
        COUNT(*) AS transaction_count,
        SUM(amount) AS transaction_value
    FROM fact_transaction
    GROUP BY customer_key
),
alert_rollup AS (
    SELECT
        customer_key,
        COUNT(*) FILTER (WHERE alert_status <> 'CLOSED') AS open_alerts
    FROM fraud_alert
    GROUP BY customer_key
),
customer_metrics AS (
    SELECT
        dc.customer_key,
        dc.annual_income,
        dc.prior_default_flag,
        crp.risk_score,
        crp.risk_level,
        COALESCE(lr.loan_count, 0) AS loan_count,
        COALESCE(lr.loan_exposure, 0) AS loan_exposure,
        COALESCE(lr.exposure_at_default, 0) AS exposure_at_default,
        COALESCE(tr.transaction_count, 0) AS transaction_count,
        COALESCE(tr.transaction_value, 0) AS transaction_value,
        COALESCE(ar.open_alerts, 0) AS open_alerts
    FROM dim_customer dc
    LEFT JOIN customer_risk_profile crp
        ON dc.customer_key = crp.customer_key
    LEFT JOIN loan_rollup lr
        ON dc.customer_key = lr.customer_key
    LEFT JOIN transaction_rollup tr
        ON dc.customer_key = tr.customer_key
    LEFT JOIN alert_rollup ar
        ON dc.customer_key = ar.customer_key
),
segmented AS (
    SELECT
        *,
        NTILE(5) OVER (ORDER BY COALESCE(loan_exposure, 0)) AS exposure_quintile,
        NTILE(5) OVER (ORDER BY COALESCE(transaction_value, 0)) AS transaction_value_quintile
    FROM customer_metrics
)
SELECT
    customer_key,
    annual_income,
    prior_default_flag,
    risk_score,
    risk_level,
    loan_count,
    ROUND(loan_exposure, 2) AS loan_exposure,
    ROUND(exposure_at_default, 2) AS exposure_at_default,
    transaction_count,
    ROUND(transaction_value, 2) AS transaction_value,
    open_alerts,
    CASE
        WHEN risk_level IN ('CRITICAL', 'HIGH') AND exposure_quintile >= 4 THEN 'high_risk_high_exposure'
        WHEN risk_level IN ('LOW', 'MEDIUM') AND exposure_quintile >= 4 THEN 'valuable_managed_risk'
        WHEN open_alerts > 0 THEN 'fraud_review'
        WHEN transaction_value_quintile >= 5 THEN 'high_activity'
        ELSE 'standard'
    END AS customer_segment
FROM segmented
ORDER BY risk_score DESC NULLS LAST, loan_exposure DESC NULLS LAST;
