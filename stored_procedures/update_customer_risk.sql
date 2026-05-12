-- Enterprise-style stored procedures for risk refresh and snapshots.

SET search_path TO banking_risk;

CREATE OR REPLACE PROCEDURE update_customer_risk()
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO customer_risk_profile (
        customer_key,
        risk_score,
        risk_level,
        default_risk_points,
        affordability_risk_points,
        behavior_risk_points,
        last_scored_at
    )
    WITH transaction_watermark AS (
        SELECT MAX(transaction_time) AS max_transaction_time
        FROM fact_transaction
    ),
    loan_features AS (
        SELECT
            dc.customer_key,
            MAX(CASE WHEN fl.loan_status = 'Default' THEN 1 ELSE 0 END) AS has_defaulted_loan,
            MAX(CASE WHEN fl.default_on_file THEN 1 ELSE 0 END) AS has_prior_default_file,
            MAX(fl.loan_percent_income) AS max_loan_percent_income
        FROM dim_customer dc
        LEFT JOIN fact_loan fl
            ON dc.customer_key = fl.customer_key
        GROUP BY dc.customer_key
    ),
    transaction_features AS (
        SELECT
            ft.customer_key,
            COUNT(*) FILTER (
                WHERE ft.transaction_time >= tw.max_transaction_time - INTERVAL '30 days'
            ) AS transactions_30d,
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
    ),
    final_scores AS (
        SELECT
            customer_key,
            default_risk_points,
            affordability_risk_points,
            behavior_risk_points,
            LEAST(default_risk_points + affordability_risk_points + behavior_risk_points, 100) AS risk_score
        FROM score_components
    )
    SELECT
        customer_key,
        risk_score,
        CASE
            WHEN risk_score >= 80 THEN 'CRITICAL'
            WHEN risk_score >= 60 THEN 'HIGH'
            WHEN risk_score >= 35 THEN 'MEDIUM'
            ELSE 'LOW'
        END AS risk_level,
        default_risk_points,
        affordability_risk_points,
        behavior_risk_points,
        CURRENT_TIMESTAMP
    FROM final_scores
    ON CONFLICT (customer_key) DO UPDATE SET
        risk_score = EXCLUDED.risk_score,
        risk_level = EXCLUDED.risk_level,
        default_risk_points = EXCLUDED.default_risk_points,
        affordability_risk_points = EXCLUDED.affordability_risk_points,
        behavior_risk_points = EXCLUDED.behavior_risk_points,
        last_scored_at = CURRENT_TIMESTAMP;
END;
$$;

CREATE OR REPLACE PROCEDURE refresh_daily_risk_snapshot(snapshot_as_of DATE DEFAULT CURRENT_DATE)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO risk_score_snapshot (
        snapshot_date,
        customer_key,
        risk_score,
        risk_level,
        total_loan_exposure,
        suspicious_transaction_value,
        open_fraud_alerts
    )
    WITH loan_exposure AS (
        SELECT
            customer_key,
            SUM(loan_amount) AS total_loan_exposure
        FROM fact_loan
        GROUP BY customer_key
    ),
    alert_exposure AS (
        SELECT
            customer_key,
            SUM(amount) FILTER (WHERE alert_status <> 'CLOSED') AS suspicious_transaction_value,
            COUNT(*) FILTER (WHERE alert_status <> 'CLOSED') AS open_fraud_alerts
        FROM fraud_alert
        GROUP BY customer_key
    )
    SELECT
        snapshot_as_of,
        crp.customer_key,
        crp.risk_score,
        crp.risk_level,
        COALESCE(le.total_loan_exposure, 0) AS total_loan_exposure,
        COALESCE(ae.suspicious_transaction_value, 0) AS suspicious_transaction_value,
        COALESCE(ae.open_fraud_alerts, 0) AS open_fraud_alerts
    FROM customer_risk_profile crp
    LEFT JOIN loan_exposure le
        ON crp.customer_key = le.customer_key
    LEFT JOIN alert_exposure ae
        ON crp.customer_key = ae.customer_key
    ON CONFLICT (snapshot_date, customer_key) DO UPDATE SET
        risk_score = EXCLUDED.risk_score,
        risk_level = EXCLUDED.risk_level,
        total_loan_exposure = EXCLUDED.total_loan_exposure,
        suspicious_transaction_value = EXCLUDED.suspicious_transaction_value,
        open_fraud_alerts = EXCLUDED.open_fraud_alerts,
        created_at = CURRENT_TIMESTAMP;
END;
$$;

CREATE OR REPLACE PROCEDURE close_stale_fraud_alerts(days_open INTEGER DEFAULT 90)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE fraud_alert
    SET
        alert_status = 'CLOSED',
        resolved_at = CURRENT_TIMESTAMP
    WHERE alert_status IN ('OPEN', 'IN_REVIEW')
      AND created_at < CURRENT_TIMESTAMP - (days_open || ' days')::INTERVAL;
END;
$$;
