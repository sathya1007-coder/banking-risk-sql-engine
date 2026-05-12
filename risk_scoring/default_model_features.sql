-- SQL feature engineering for downstream default-risk modeling.

SET search_path TO banking_risk;

SELECT
    fl.loan_key,
    dc.customer_key,
    dc.age,
    dc.annual_income,
    dc.home_ownership,
    dc.employment_length_years,
    fl.loan_intent,
    fl.loan_grade,
    fl.loan_amount,
    fl.interest_rate,
    fl.loan_percent_income,
    fl.default_on_file,
    fl.credit_history_years,
    crp.risk_score,
    crp.risk_level,
    CASE WHEN fl.loan_status = 'Default' THEN 1 ELSE 0 END AS default_target,
    RANK() OVER (
        PARTITION BY fl.loan_grade
        ORDER BY fl.loan_percent_income DESC
    ) AS affordability_rank_within_grade,
    AVG(fl.loan_percent_income) OVER (
        PARTITION BY fl.loan_grade, fl.loan_intent
    ) AS avg_lti_by_grade_intent,
    fl.loan_percent_income
        - AVG(fl.loan_percent_income) OVER (
            PARTITION BY fl.loan_grade, fl.loan_intent
        ) AS loan_percent_income_delta
FROM fact_loan fl
JOIN dim_customer dc
    ON fl.customer_key = dc.customer_key
LEFT JOIN customer_risk_profile crp
    ON dc.customer_key = crp.customer_key;

