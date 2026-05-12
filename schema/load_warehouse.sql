-- Loads staging data into the banking analytical warehouse.

SET search_path TO banking_risk;

-- Credit risk source creates customer records from row-level applicants.
INSERT INTO dim_customer (
    source_system,
    source_customer_id,
    age,
    annual_income,
    home_ownership,
    employment_length_years,
    credit_history_years,
    prior_default_flag
)
SELECT
    'credit_risk_dataset' AS source_system,
    'LOAN-' || source_row_id::TEXT AS source_customer_id,
    person_age,
    person_income,
    person_home_ownership,
    person_emp_length,
    cb_person_cred_hist_length,
    UPPER(COALESCE(cb_person_default_on_file, 'N')) = 'Y' AS prior_default_flag
FROM stg_credit_risk_loans
ON CONFLICT (source_system, source_customer_id) DO UPDATE SET
    age = EXCLUDED.age,
    annual_income = EXCLUDED.annual_income,
    home_ownership = EXCLUDED.home_ownership,
    employment_length_years = EXCLUDED.employment_length_years,
    credit_history_years = EXCLUDED.credit_history_years,
    prior_default_flag = EXCLUDED.prior_default_flag,
    updated_at = CURRENT_TIMESTAMP;

-- Transaction source keeps its customer identifier when present.
INSERT INTO dim_customer (
    source_system,
    source_customer_id,
    age_band,
    gender
)
SELECT DISTINCT
    'financial_fraud_dataset' AS source_system,
    COALESCE(NULLIF(source_customer_id, ''), 'TXN-CUSTOMER-' || source_row_id::TEXT) AS source_customer_id,
    customer_age_band,
    customer_gender
FROM stg_financial_transactions
ON CONFLICT (source_system, source_customer_id) DO UPDATE SET
    age_band = EXCLUDED.age_band,
    gender = EXCLUDED.gender,
    updated_at = CURRENT_TIMESTAMP;

INSERT INTO dim_account (
    customer_key,
    account_number,
    account_type,
    account_status
)
SELECT
    customer_key,
    'CHK-' || customer_key::TEXT AS account_number,
    'CHECKING' AS account_type,
    'ACTIVE' AS account_status
FROM dim_customer
ON CONFLICT (account_number) DO NOTHING;

INSERT INTO dim_merchant (
    merchant_id,
    merchant_zip_code,
    merchant_category
)
SELECT DISTINCT
    COALESCE(NULLIF(merchant_id, ''), 'UNKNOWN') AS merchant_id,
    merchant_zip_code,
    transaction_category
FROM stg_financial_transactions
ON CONFLICT (merchant_id) DO UPDATE SET
    merchant_zip_code = EXCLUDED.merchant_zip_code,
    merchant_category = EXCLUDED.merchant_category;

INSERT INTO fact_loan (
    customer_key,
    source_row_id,
    loan_intent,
    loan_grade,
    loan_amount,
    interest_rate,
    loan_status,
    loan_percent_income,
    default_on_file,
    credit_history_years,
    income_group,
    exposure_at_default
)
SELECT
    dc.customer_key,
    l.source_row_id,
    l.loan_intent,
    l.loan_grade,
    l.loan_amnt,
    l.loan_int_rate,
    CASE WHEN l.loan_status = 1 THEN 'Default' ELSE 'Current' END AS loan_status,
    l.loan_percent_income,
    UPPER(COALESCE(l.cb_person_default_on_file, 'N')) = 'Y' AS default_on_file,
    l.cb_person_cred_hist_length,
    CASE
        WHEN l.person_income < 40000 THEN 'Low Income'
        WHEN l.person_income < 90000 THEN 'Middle Income'
        WHEN l.person_income < 150000 THEN 'Upper Middle Income'
        ELSE 'High Income'
    END AS income_group,
    CASE WHEN l.loan_status = 1 THEN l.loan_amnt ELSE l.loan_amnt * 0.35 END AS exposure_at_default
FROM stg_credit_risk_loans l
JOIN dim_customer dc
    ON dc.source_system = 'credit_risk_dataset'
   AND dc.source_customer_id = 'LOAN-' || l.source_row_id::TEXT
ON CONFLICT (source_row_id) DO UPDATE SET
    loan_intent = EXCLUDED.loan_intent,
    loan_grade = EXCLUDED.loan_grade,
    loan_amount = EXCLUDED.loan_amount,
    interest_rate = EXCLUDED.interest_rate,
    loan_status = EXCLUDED.loan_status,
    loan_percent_income = EXCLUDED.loan_percent_income,
    default_on_file = EXCLUDED.default_on_file,
    credit_history_years = EXCLUDED.credit_history_years,
    income_group = EXCLUDED.income_group,
    exposure_at_default = EXCLUDED.exposure_at_default;

INSERT INTO fact_transaction (
    customer_key,
    account_key,
    merchant_key,
    source_row_id,
    transaction_time,
    origin_zip_code,
    transaction_category,
    amount,
    is_fraud_label
)
SELECT
    dc.customer_key,
    da.account_key,
    dm.merchant_key,
    t.source_row_id,
    TIMESTAMP '2024-01-01 00:00:00' + (COALESCE(t.step, 0) * INTERVAL '1 hour') AS transaction_time,
    t.origin_zip_code,
    t.transaction_category,
    t.amount,
    t.is_fraud = 1 AS is_fraud_label
FROM stg_financial_transactions t
JOIN dim_customer dc
    ON dc.source_system = 'financial_fraud_dataset'
   AND dc.source_customer_id = COALESCE(NULLIF(t.source_customer_id, ''), 'TXN-CUSTOMER-' || t.source_row_id::TEXT)
LEFT JOIN dim_account da
    ON dc.customer_key = da.customer_key
LEFT JOIN dim_merchant dm
    ON COALESCE(NULLIF(t.merchant_id, ''), 'UNKNOWN') = dm.merchant_id
ON CONFLICT (source_row_id) DO UPDATE SET
    transaction_time = EXCLUDED.transaction_time,
    origin_zip_code = EXCLUDED.origin_zip_code,
    transaction_category = EXCLUDED.transaction_category,
    amount = EXCLUDED.amount,
    is_fraud_label = EXCLUDED.is_fraud_label;
