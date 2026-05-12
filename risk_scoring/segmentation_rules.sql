-- Risk segmentation rollup.

SET search_path TO banking_risk;

SELECT
    crp.risk_level,
    COUNT(*) AS customers,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS customer_share_pct,
    ROUND(AVG(crp.risk_score), 2) AS avg_risk_score,
    ROUND(SUM(fl.loan_amount), 2) AS total_loan_exposure,
    ROUND(SUM(fl.exposure_at_default), 2) AS exposure_at_default,
    ROUND(100.0 * AVG(CASE WHEN fl.loan_status = 'Default' THEN 1 ELSE 0 END), 2) AS observed_default_rate_pct
FROM customer_risk_profile crp
LEFT JOIN fact_loan fl
    ON crp.customer_key = fl.customer_key
GROUP BY crp.risk_level
ORDER BY avg_risk_score DESC;

