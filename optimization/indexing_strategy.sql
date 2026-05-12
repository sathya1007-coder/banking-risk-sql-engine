-- Banking risk indexing strategy.

SET search_path TO banking_risk;

-- Credit risk reporting.
CREATE INDEX IF NOT EXISTS idx_banking_loan_income_status_amount
    ON fact_loan(income_group, loan_status, loan_amount);

CREATE INDEX IF NOT EXISTS idx_banking_loan_grade_default
    ON fact_loan(loan_grade, loan_status)
    WHERE loan_status = 'Default';

-- Risk segmentation.
CREATE INDEX IF NOT EXISTS idx_banking_risk_high_priority
    ON customer_risk_profile(risk_level, risk_score DESC)
    WHERE risk_level IN ('HIGH', 'CRITICAL');

-- Fraud operations.
CREATE INDEX IF NOT EXISTS idx_banking_transaction_hour_customer
    ON fact_transaction(customer_key, (DATE_TRUNC('hour', transaction_time)));

CREATE INDEX IF NOT EXISTS idx_banking_alert_open_priority
    ON fraud_alert(severity, created_at)
    WHERE alert_status IN ('OPEN', 'IN_REVIEW', 'ESCALATED');

ANALYZE dim_customer;
ANALYZE fact_loan;
ANALYZE fact_transaction;
ANALYZE customer_risk_profile;
ANALYZE fraud_alert;
