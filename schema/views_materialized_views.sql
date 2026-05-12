-- Reporting views and materialized views.

SET search_path TO banking_risk;

CREATE OR REPLACE VIEW vw_customer_risk_360 AS
WITH loan_rollup AS (
    SELECT
        customer_key,
        COUNT(*) AS loan_count,
        SUM(loan_amount) AS total_loan_amount,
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
)
SELECT
    dc.customer_key,
    dc.source_system,
    dc.source_customer_id,
    dc.age,
    dc.age_band,
    dc.annual_income,
    dc.prior_default_flag,
    COALESCE(crp.risk_level, 'UNSCORED') AS risk_level,
    crp.risk_score,
    COALESCE(lr.loan_count, 0) AS loan_count,
    COALESCE(lr.total_loan_amount, 0) AS total_loan_amount,
    COALESCE(lr.exposure_at_default, 0) AS exposure_at_default,
    COALESCE(tr.transaction_count, 0) AS transaction_count,
    COALESCE(tr.transaction_value, 0) AS transaction_value,
    COALESCE(ar.open_alerts, 0) AS open_alerts
FROM dim_customer dc
LEFT JOIN loan_rollup lr
    ON dc.customer_key = lr.customer_key
LEFT JOIN transaction_rollup tr
    ON dc.customer_key = tr.customer_key
LEFT JOIN alert_rollup ar
    ON dc.customer_key = ar.customer_key
LEFT JOIN customer_risk_profile crp
    ON dc.customer_key = crp.customer_key;

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_daily_fraud_summary AS
SELECT
    DATE_TRUNC('day', created_at)::DATE AS alert_date,
    alert_type,
    severity,
    alert_status,
    COUNT(*) AS alerts,
    SUM(amount) AS alert_amount
FROM fraud_alert
GROUP BY 1, 2, 3, 4;

CREATE UNIQUE INDEX IF NOT EXISTS ux_mv_daily_fraud_summary
    ON mv_daily_fraud_summary(alert_date, alert_type, severity, alert_status);

CREATE MATERIALIZED VIEW IF NOT EXISTS mv_loan_portfolio_summary AS
SELECT
    fl.loan_grade,
    fl.loan_intent,
    fl.income_group,
    COALESCE(crp.risk_level, 'UNSCORED') AS risk_level,
    COUNT(*) AS loan_count,
    SUM(fl.loan_amount) AS total_loan_amount,
    SUM(fl.exposure_at_default) AS exposure_at_default,
    ROUND(100.0 * AVG(CASE WHEN fl.loan_status = 'Default' THEN 1 ELSE 0 END), 2) AS default_rate_pct,
    ROUND(AVG(fl.interest_rate), 4) AS avg_interest_rate
FROM fact_loan fl
JOIN dim_customer dc
    ON fl.customer_key = dc.customer_key
LEFT JOIN customer_risk_profile crp
    ON dc.customer_key = crp.customer_key
GROUP BY
    fl.loan_grade,
    fl.loan_intent,
    fl.income_group,
    COALESCE(crp.risk_level, 'UNSCORED');

CREATE INDEX IF NOT EXISTS idx_mv_loan_portfolio_summary
    ON mv_loan_portfolio_summary(loan_grade, income_group, risk_level);
