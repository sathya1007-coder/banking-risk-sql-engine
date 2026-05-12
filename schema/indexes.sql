-- Indexing strategy for risk, fraud, and reporting queries.

SET search_path TO banking_risk;

CREATE INDEX IF NOT EXISTS idx_customer_source_lookup
    ON dim_customer(source_system, source_customer_id);

CREATE INDEX IF NOT EXISTS idx_customer_income_default
    ON dim_customer(annual_income, prior_default_flag);

CREATE INDEX IF NOT EXISTS idx_loan_customer_status
    ON fact_loan(customer_key, loan_status);

CREATE INDEX IF NOT EXISTS idx_loan_grade_intent
    ON fact_loan(loan_grade, loan_intent);

CREATE INDEX IF NOT EXISTS idx_loan_income_group_status
    ON fact_loan(income_group, loan_status);

CREATE INDEX IF NOT EXISTS idx_transaction_customer_time
    ON fact_transaction(customer_key, transaction_time DESC);

CREATE INDEX IF NOT EXISTS idx_transaction_time_amount
    ON fact_transaction(transaction_time DESC, amount);

CREATE INDEX IF NOT EXISTS idx_transaction_fraud_label
    ON fact_transaction(is_fraud_label)
    WHERE is_fraud_label = true;

CREATE INDEX IF NOT EXISTS idx_fraud_alert_status_severity
    ON fraud_alert(alert_status, severity, created_at DESC);

CREATE INDEX IF NOT EXISTS idx_risk_profile_level_score
    ON customer_risk_profile(risk_level, risk_score DESC);

CREATE INDEX IF NOT EXISTS idx_snapshot_date_level
    ON risk_score_snapshot(snapshot_date, risk_level);

