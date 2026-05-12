-- Fraud operations KPI queries.

SET search_path TO banking_risk;

-- 1. Fraud alert queue by severity and status.
SELECT
    severity,
    alert_status,
    COUNT(*) AS alerts,
    ROUND(SUM(amount), 2) AS suspicious_value,
    MIN(created_at) AS oldest_alert_at,
    MAX(created_at) AS newest_alert_at
FROM fraud_alert
GROUP BY severity, alert_status
ORDER BY
    CASE severity
        WHEN 'CRITICAL' THEN 1
        WHEN 'HIGH' THEN 2
        WHEN 'MEDIUM' THEN 3
        ELSE 4
    END,
    alert_status;

-- 2. Fraud label precision proxy for rule-generated alerts.
SELECT
    fa.alert_type,
    COUNT(*) AS alerts,
    COUNT(*) FILTER (WHERE ft.is_fraud_label) AS matched_fraud_labels,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE ft.is_fraud_label)
        / NULLIF(COUNT(*), 0),
        2
    ) AS label_match_rate_pct
FROM fraud_alert fa
LEFT JOIN fact_transaction ft
    ON fa.transaction_key = ft.transaction_key
GROUP BY fa.alert_type
ORDER BY label_match_rate_pct DESC NULLS LAST;

-- 3. Suspicious value trend.
SELECT
    DATE_TRUNC('day', created_at)::DATE AS alert_date,
    COUNT(*) AS alerts,
    ROUND(SUM(amount), 2) AS suspicious_value,
    COUNT(*) FILTER (WHERE severity IN ('HIGH', 'CRITICAL')) AS high_priority_alerts
FROM fraud_alert
GROUP BY 1
ORDER BY alert_date;

