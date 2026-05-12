-- Customer risk scorecard.
-- Score range: 0-100. Higher scores indicate higher risk.

SET search_path TO banking_risk;

WITH transaction_watermark AS (
    SELECT MAX(transaction_time) AS max_transaction_time
    FROM fact_transaction
),
loan_features AS (
    SELECT
        dc.customer_key,
        MAX(CASE WHEN fl.loan_status = 'Default' THEN 1 ELSE 0 END) AS has_defaulted_loan,
        MAX(CASE WHEN fl.default_on_file THEN 1 ELSE 0 END) AS has_prior_default_file,
        MAX(fl.loan_percent_income) AS max_loan_percent_income,
        AVG(fl.interest_rate) AS avg_interest_rate,
        SUM(fl.loan_amount) AS total_loan_exposure,
        COUNT(*) AS loan_count
    FROM dim_customer dc
    JOIN fact_loan fl
        ON dc.customer_key = fl.customer_key
    GROUP BY dc.customer_key
),
transaction_features AS (
    SELECT
        ft.customer_key,
        COUNT(*) FILTER (
            WHERE ft.transaction_time >= tw.max_transaction_time - INTERVAL '30 days'
        ) AS transactions_30d,
        SUM(ft.amount) FILTER (
            WHERE ft.transaction_time >= tw.max_transaction_time - INTERVAL '30 days'
        ) AS transaction_value_30d,
        MAX(ft.amount) AS max_transaction_amount,
        SUM(CASE WHEN ft.is_fraud_label THEN 1 ELSE 0 END) AS labeled_fraud_transactions
    FROM fact_transaction ft
    CROSS JOIN transaction_watermark tw
    GROUP BY ft.customer_key
),
score_components AS (
    SELECT
        dc.customer_key,
        CASE
            WHEN COALESCE(lf.has_defaulted_loan, 0) = 1 THEN 30
            WHEN COALESCE(lf.has_prior_default_file, 0) = 1 THEN 20
            ELSE 0
        END AS default_risk_points,
        CASE
            WHEN COALESCE(lf.max_loan_percent_income, 0) >= 0.45 THEN 25
            WHEN COALESCE(lf.max_loan_percent_income, 0) >= 0.30 THEN 15
            WHEN COALESCE(lf.max_loan_percent_income, 0) >= 0.20 THEN 8
            ELSE 0
        END AS affordability_risk_points,
        CASE
            WHEN COALESCE(tf.labeled_fraud_transactions, 0) > 0 THEN 25
            WHEN COALESCE(tf.max_transaction_amount, 0) >= 100000 THEN 15
            WHEN COALESCE(tf.transactions_30d, 0) >= 50 THEN 10
            ELSE 0
        END AS behavior_risk_points
    FROM dim_customer dc
    LEFT JOIN loan_features lf
        ON dc.customer_key = lf.customer_key
    LEFT JOIN transaction_features tf
        ON dc.customer_key = tf.customer_key
)
SELECT
    customer_key,
    default_risk_points,
    affordability_risk_points,
    behavior_risk_points,
    LEAST(default_risk_points + affordability_risk_points + behavior_risk_points, 100) AS risk_score,
    CASE
        WHEN LEAST(default_risk_points + affordability_risk_points + behavior_risk_points, 100) >= 80 THEN 'CRITICAL'
        WHEN LEAST(default_risk_points + affordability_risk_points + behavior_risk_points, 100) >= 60 THEN 'HIGH'
        WHEN LEAST(default_risk_points + affordability_risk_points + behavior_risk_points, 100) >= 35 THEN 'MEDIUM'
        ELSE 'LOW'
    END AS risk_level
FROM score_components
ORDER BY risk_score DESC;
