# Dataset Instructions

Download the source datasets from Kaggle:

- Credit risk: https://www.kaggle.com/datasets/laotse/credit-risk-dataset
- Financial fraud detection: https://www.kaggle.com/datasets/rohit265/financial-fraud-detection-dataset

Place raw files in:

```text
banking-risk-sql-engine/datasets/raw/
```

Expected files:

| File | Target staging table |
| --- | --- |
| `credit_risk_dataset.csv` | `banking_risk.stg_credit_risk_loans` |
| `financial_fraud_detection.csv` | `banking_risk.stg_financial_transactions` |

Example load pattern:

```sql
\copy banking_risk.stg_credit_risk_loans (
    person_age,
    person_income,
    person_home_ownership,
    person_emp_length,
    loan_intent,
    loan_grade,
    loan_amnt,
    loan_int_rate,
    loan_status,
    loan_percent_income,
    cb_person_default_on_file,
    cb_person_cred_hist_length
)
FROM 'datasets/raw/credit_risk_dataset.csv'
WITH (FORMAT csv, HEADER true, ENCODING 'UTF8');
```

