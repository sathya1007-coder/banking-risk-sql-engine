-- Constraints for the banking risk analytical layer.

SET search_path TO banking_risk;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_account_customer') THEN
        ALTER TABLE dim_account
            ADD CONSTRAINT fk_account_customer
            FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_loan_customer') THEN
        ALTER TABLE fact_loan
            ADD CONSTRAINT fk_loan_customer
            FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_transaction_customer') THEN
        ALTER TABLE fact_transaction
            ADD CONSTRAINT fk_transaction_customer
            FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_transaction_account') THEN
        ALTER TABLE fact_transaction
            ADD CONSTRAINT fk_transaction_account
            FOREIGN KEY (account_key) REFERENCES dim_account(account_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_transaction_merchant') THEN
        ALTER TABLE fact_transaction
            ADD CONSTRAINT fk_transaction_merchant
            FOREIGN KEY (merchant_key) REFERENCES dim_merchant(merchant_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_risk_profile_customer') THEN
        ALTER TABLE customer_risk_profile
            ADD CONSTRAINT fk_risk_profile_customer
            FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_fraud_alert_customer') THEN
        ALTER TABLE fraud_alert
            ADD CONSTRAINT fk_fraud_alert_customer
            FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_fraud_alert_transaction') THEN
        ALTER TABLE fraud_alert
            ADD CONSTRAINT fk_fraud_alert_transaction
            FOREIGN KEY (transaction_key) REFERENCES fact_transaction(transaction_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_large_transaction_audit_transaction') THEN
        ALTER TABLE large_transaction_audit
            ADD CONSTRAINT fk_large_transaction_audit_transaction
            FOREIGN KEY (transaction_key) REFERENCES fact_transaction(transaction_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_large_transaction_audit_customer') THEN
        ALTER TABLE large_transaction_audit
            ADD CONSTRAINT fk_large_transaction_audit_customer
            FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'fk_snapshot_customer') THEN
        ALTER TABLE risk_score_snapshot
            ADD CONSTRAINT fk_snapshot_customer
            FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_fact_loan_amounts') THEN
        ALTER TABLE fact_loan
            ADD CONSTRAINT chk_fact_loan_amounts
            CHECK (loan_amount >= 0 AND exposure_at_default >= 0);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_fact_transaction_amount') THEN
        ALTER TABLE fact_transaction
            ADD CONSTRAINT chk_fact_transaction_amount
            CHECK (amount >= 0);
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_risk_level') THEN
        ALTER TABLE customer_risk_profile
            ADD CONSTRAINT chk_risk_level
            CHECK (risk_level IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL'));
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_alert_status') THEN
        ALTER TABLE fraud_alert
            ADD CONSTRAINT chk_alert_status
            CHECK (alert_status IN ('OPEN', 'IN_REVIEW', 'ESCALATED', 'CLOSED', 'FALSE_POSITIVE'));
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'chk_alert_severity') THEN
        ALTER TABLE fraud_alert
            ADD CONSTRAINT chk_alert_severity
            CHECK (severity IN ('LOW', 'MEDIUM', 'HIGH', 'CRITICAL'));
    END IF;
END $$;

