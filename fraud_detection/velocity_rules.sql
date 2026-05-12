-- Fraud velocity rules: rapid transaction bursts and unusual short-window activity.

SET search_path TO banking_risk;

-- 1. Customers with more than 20 transactions in a single hour.
WITH hourly_velocity AS (
    SELECT
        customer_key,
        DATE_TRUNC('hour', transaction_time) AS transaction_hour,
        COUNT(*) AS transactions_per_hour,
        SUM(amount) AS hourly_amount,
        MAX(amount) AS max_transaction_amount
    FROM fact_transaction
    GROUP BY customer_key, DATE_TRUNC('hour', transaction_time)
)
SELECT
    customer_key,
    transaction_hour,
    transactions_per_hour,
    ROUND(hourly_amount, 2) AS hourly_amount,
    ROUND(max_transaction_amount, 2) AS max_transaction_amount
FROM hourly_velocity
WHERE transactions_per_hour > 20
ORDER BY transactions_per_hour DESC, hourly_amount DESC;

-- 2. Insert operational alerts for velocity breaches.
INSERT INTO fraud_alert (
    customer_key,
    alert_type,
    severity,
    amount,
    details
)
WITH hourly_velocity AS (
    SELECT
        customer_key,
        DATE_TRUNC('hour', transaction_time) AS transaction_hour,
        COUNT(*) AS transactions_per_hour,
        SUM(amount) AS hourly_amount
    FROM fact_transaction
    GROUP BY customer_key, DATE_TRUNC('hour', transaction_time)
)
SELECT
    customer_key,
    'TRANSACTION_VELOCITY' AS alert_type,
    CASE
        WHEN transactions_per_hour >= 50 THEN 'CRITICAL'
        WHEN transactions_per_hour >= 30 THEN 'HIGH'
        ELSE 'MEDIUM'
    END AS severity,
    hourly_amount,
    JSONB_BUILD_OBJECT(
        'transaction_hour', transaction_hour,
        'transactions_per_hour', transactions_per_hour,
        'rule', 'transactions_per_hour > 20'
    ) AS details
FROM hourly_velocity hv
WHERE transactions_per_hour > 20
  AND NOT EXISTS (
      SELECT 1
      FROM fraud_alert fa
      WHERE fa.customer_key = hv.customer_key
        AND fa.alert_type = 'TRANSACTION_VELOCITY'
        AND fa.details ->> 'transaction_hour' = hv.transaction_hour::TEXT
  );

