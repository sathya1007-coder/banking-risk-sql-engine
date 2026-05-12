-- Trigger large transaction audit and alert creation.

SET search_path TO banking_risk;

CREATE OR REPLACE FUNCTION suspicious_transaction_log()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO large_transaction_audit (
        transaction_key,
        customer_key,
        amount,
        audit_reason
    )
    VALUES (
        NEW.transaction_key,
        NEW.customer_key,
        NEW.amount,
        'Transaction amount exceeded high-value threshold'
    );

    INSERT INTO fraud_alert (
        customer_key,
        transaction_key,
        alert_type,
        severity,
        amount,
        details
    )
    VALUES (
        NEW.customer_key,
        NEW.transaction_key,
        'HIGH_VALUE_TRANSACTION',
        CASE WHEN NEW.amount >= 250000 THEN 'CRITICAL' ELSE 'HIGH' END,
        NEW.amount,
        JSONB_BUILD_OBJECT(
            'threshold', 100000,
            'transaction_time', NEW.transaction_time,
            'rule', 'amount >= 100000'
        )
    );

    RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS log_large_transaction ON fact_transaction;

CREATE TRIGGER log_large_transaction
AFTER INSERT ON fact_transaction
FOR EACH ROW
WHEN (NEW.amount >= 100000)
EXECUTE FUNCTION suspicious_transaction_log();

