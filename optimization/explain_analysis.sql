-- EXPLAIN ANALYZE templates for banking risk workloads.

SET search_path TO banking_risk;

-- Benchmark 1: Default rate by income group.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT
    income_group,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) AS defaults,
    ROUND(100.0 * AVG(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END), 2) AS default_rate_pct
FROM fact_loan
GROUP BY income_group
ORDER BY default_rate_pct DESC;

-- Benchmark 2: High-risk exposure report.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT
    crp.risk_level,
    COUNT(DISTINCT crp.customer_key) AS customers,
    SUM(fl.loan_amount) AS total_loan_exposure,
    SUM(fl.exposure_at_default) AS exposure_at_default
FROM customer_risk_profile crp
LEFT JOIN fact_loan fl
    ON crp.customer_key = fl.customer_key
WHERE crp.risk_level IN ('HIGH', 'CRITICAL')
GROUP BY crp.risk_level;

-- Benchmark 3: Fraud velocity window.
EXPLAIN (ANALYZE, BUFFERS, FORMAT TEXT)
SELECT
    customer_key,
    DATE_TRUNC('hour', transaction_time) AS transaction_hour,
    COUNT(*) AS transactions_per_hour,
    SUM(amount) AS hourly_amount
FROM fact_transaction
GROUP BY customer_key, DATE_TRUNC('hour', transaction_time)
HAVING COUNT(*) > 20
ORDER BY transactions_per_hour DESC;

