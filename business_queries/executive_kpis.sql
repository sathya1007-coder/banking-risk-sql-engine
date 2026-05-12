-- Executive banking risk KPI queries.

SET search_path TO banking_risk;

-- 1. Portfolio KPI cards.
WITH customer_metrics AS (
    SELECT COUNT(*) AS total_customers
    FROM dim_customer
),
loan_metrics AS (
    SELECT
        COUNT(*) AS total_loans,
        SUM(loan_amount) AS total_loan_exposure,
        SUM(exposure_at_default) AS exposure_at_default,
        100.0 * AVG(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) AS default_rate_pct
    FROM fact_loan
),
alert_metrics AS (
    SELECT
        COUNT(*) FILTER (WHERE alert_status <> 'CLOSED') AS open_fraud_alerts,
        SUM(amount) FILTER (WHERE alert_status <> 'CLOSED') AS suspicious_transaction_value
    FROM fraud_alert
)
SELECT
    cm.total_customers,
    lm.total_loans,
    ROUND(lm.total_loan_exposure, 2) AS total_loan_exposure,
    ROUND(lm.exposure_at_default, 2) AS exposure_at_default,
    ROUND(lm.default_rate_pct, 2) AS default_rate_pct,
    am.open_fraud_alerts,
    ROUND(am.suspicious_transaction_value, 2) AS suspicious_transaction_value
FROM customer_metrics cm
CROSS JOIN loan_metrics lm
CROSS JOIN alert_metrics am;

-- 2. Risk-level exposure summary.
SELECT
    crp.risk_level,
    COUNT(DISTINCT crp.customer_key) AS customers,
    ROUND(AVG(crp.risk_score), 2) AS avg_risk_score,
    ROUND(SUM(fl.loan_amount), 2) AS total_loan_exposure,
    ROUND(SUM(fl.exposure_at_default), 2) AS exposure_at_default,
    ROUND(100.0 * AVG(CASE WHEN fl.loan_status = 'Default' THEN 1 ELSE 0 END), 2) AS default_rate_pct
FROM customer_risk_profile crp
LEFT JOIN fact_loan fl
    ON crp.customer_key = fl.customer_key
GROUP BY crp.risk_level
ORDER BY avg_risk_score DESC;

-- 3. Alert trend for operations leadership.
SELECT
    alert_date,
    SUM(alerts) AS alerts,
    ROUND(SUM(alert_amount), 2) AS alert_amount,
    SUM(alerts) FILTER (WHERE severity IN ('HIGH', 'CRITICAL')) AS high_priority_alerts
FROM mv_daily_fraud_summary
GROUP BY alert_date
ORDER BY alert_date;
