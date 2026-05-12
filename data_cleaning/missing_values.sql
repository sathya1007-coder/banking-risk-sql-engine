-- Missing value profiling for banking source feeds.

SET search_path TO banking_risk;

SELECT
    'stg_credit_risk_loans' AS table_name,
    COUNT(*) AS rows_checked,
    COUNT(*) FILTER (WHERE person_age IS NULL) AS missing_age,
    COUNT(*) FILTER (WHERE person_income IS NULL) AS missing_income,
    COUNT(*) FILTER (WHERE loan_amnt IS NULL) AS missing_loan_amount,
    COUNT(*) FILTER (WHERE loan_status IS NULL) AS missing_loan_status
FROM stg_credit_risk_loans
UNION ALL
SELECT
    'stg_financial_transactions',
    COUNT(*),
    COUNT(*) FILTER (WHERE source_customer_id IS NULL OR TRIM(source_customer_id) = ''),
    COUNT(*) FILTER (WHERE amount IS NULL),
    COUNT(*) FILTER (WHERE merchant_id IS NULL OR TRIM(merchant_id) = ''),
    COUNT(*) FILTER (WHERE is_fraud IS NULL)
FROM stg_financial_transactions;

-- Income and employment fields may contain nulls for thin-file customers.
SELECT
    loan_grade,
    COUNT(*) AS loan_count,
    COUNT(*) FILTER (WHERE person_income IS NULL) AS missing_income,
    COUNT(*) FILTER (WHERE person_emp_length IS NULL) AS missing_employment_length,
    ROUND(100.0 * COUNT(*) FILTER (WHERE person_income IS NULL) / NULLIF(COUNT(*), 0), 2) AS missing_income_pct
FROM stg_credit_risk_loans
GROUP BY loan_grade
ORDER BY loan_grade;

