-- Banking source validation checks.

SET search_path TO banking_risk;

-- Credit risk business rule checks.
SELECT
    COUNT(*) AS invalid_credit_risk_rows
FROM stg_credit_risk_loans
WHERE person_age < 18
   OR person_income < 0
   OR loan_amnt < 0
   OR loan_int_rate < 0
   OR loan_percent_income < 0
   OR loan_status NOT IN (0, 1);

-- Transaction business rule checks.
SELECT
    COUNT(*) AS invalid_transaction_rows
FROM stg_financial_transactions
WHERE amount < 0
   OR is_fraud NOT IN (0, 1);

-- Loan affordability outliers.
SELECT
    source_row_id,
    person_income,
    loan_amnt,
    loan_percent_income,
    loan_grade,
    loan_status
FROM stg_credit_risk_loans
WHERE loan_percent_income > 1
   OR loan_amnt > person_income * 3
ORDER BY loan_percent_income DESC NULLS LAST
LIMIT 100;

-- Fraud label distribution by transaction category.
SELECT
    transaction_category,
    COUNT(*) AS transactions,
    SUM(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END) AS fraud_transactions,
    ROUND(100.0 * AVG(CASE WHEN is_fraud = 1 THEN 1 ELSE 0 END), 2) AS fraud_rate_pct
FROM stg_financial_transactions
GROUP BY transaction_category
ORDER BY fraud_rate_pct DESC, transactions DESC;

