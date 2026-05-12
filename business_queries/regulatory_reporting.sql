-- Regulatory-style reporting extracts.

SET search_path TO banking_risk;

-- 1. Risk band capital exposure summary.
SELECT
    CURRENT_DATE AS report_date,
    COALESCE(crp.risk_level, 'UNSCORED') AS risk_level,
    fl.loan_grade,
    COUNT(*) AS loans,
    COUNT(DISTINCT fl.customer_key) AS customers,
    ROUND(SUM(fl.loan_amount), 2) AS outstanding_exposure,
    ROUND(SUM(fl.exposure_at_default), 2) AS exposure_at_default,
    ROUND(100.0 * AVG(CASE WHEN fl.loan_status = 'Default' THEN 1 ELSE 0 END), 2) AS observed_default_rate_pct
FROM fact_loan fl
LEFT JOIN customer_risk_profile crp
    ON fl.customer_key = crp.customer_key
GROUP BY COALESCE(crp.risk_level, 'UNSCORED'), fl.loan_grade
ORDER BY risk_level, fl.loan_grade;

-- 2. Open fraud exception report.
SELECT
    fa.alert_id,
    fa.created_at,
    fa.severity,
    fa.alert_type,
    fa.alert_status,
    fa.customer_key,
    fa.transaction_key,
    ROUND(fa.amount, 2) AS amount,
    crp.risk_level,
    crp.risk_score
FROM fraud_alert fa
LEFT JOIN customer_risk_profile crp
    ON fa.customer_key = crp.customer_key
WHERE fa.alert_status IN ('OPEN', 'IN_REVIEW', 'ESCALATED')
ORDER BY
    CASE fa.severity
        WHEN 'CRITICAL' THEN 1
        WHEN 'HIGH' THEN 2
        WHEN 'MEDIUM' THEN 3
        ELSE 4
    END,
    fa.created_at;

