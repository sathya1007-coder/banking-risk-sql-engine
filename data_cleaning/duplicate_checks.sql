-- Duplicate and grain checks.

SET search_path TO banking_risk;

-- The credit risk dataset has no enterprise customer key; row ID is the source grain.
SELECT
    source_row_id,
    COUNT(*) AS duplicate_rows
FROM stg_credit_risk_loans
GROUP BY source_row_id
HAVING COUNT(*) > 1;

-- Transaction source row ID should be unique.
SELECT
    source_row_id,
    COUNT(*) AS duplicate_rows
FROM stg_financial_transactions
GROUP BY source_row_id
HAVING COUNT(*) > 1;

-- Business duplicate candidates: same customer, merchant, amount, and source time step.
SELECT
    source_customer_id,
    merchant_id,
    step,
    amount,
    COUNT(*) AS duplicate_candidate_count
FROM stg_financial_transactions
GROUP BY source_customer_id, merchant_id, step, amount
HAVING COUNT(*) > 1
ORDER BY duplicate_candidate_count DESC
LIMIT 100;

