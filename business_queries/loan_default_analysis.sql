-- Loan default and underwriting analysis.

SET search_path TO banking_risk;

-- 1. Default rate by income group.
SELECT
    income_group,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) AS defaults,
    ROUND(
        100.0 * SUM(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) / NULLIF(COUNT(*), 0),
        2
    ) AS default_rate_pct,
    ROUND(AVG(loan_percent_income), 4) AS avg_loan_percent_income,
    ROUND(AVG(interest_rate), 4) AS avg_interest_rate
FROM fact_loan
GROUP BY income_group
ORDER BY default_rate_pct DESC;

-- 2. Default rate by loan grade and intent.
SELECT
    loan_grade,
    loan_intent,
    COUNT(*) AS loans,
    ROUND(SUM(loan_amount), 2) AS total_loan_amount,
    ROUND(100.0 * AVG(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END), 2) AS default_rate_pct,
    RANK() OVER (
        PARTITION BY loan_grade
        ORDER BY AVG(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END) DESC
    ) AS risk_rank_within_grade
FROM fact_loan
GROUP BY loan_grade, loan_intent
ORDER BY loan_grade, risk_rank_within_grade;

-- 3. Vintage-style default analysis by credit history age.
WITH credit_history_bands AS (
    SELECT
        CASE
            WHEN credit_history_years < 3 THEN '0-2 years'
            WHEN credit_history_years < 7 THEN '3-6 years'
            WHEN credit_history_years < 12 THEN '7-11 years'
            ELSE '12+ years'
        END AS credit_history_band,
        loan_status,
        loan_amount
    FROM fact_loan
)
SELECT
    credit_history_band,
    COUNT(*) AS loans,
    ROUND(SUM(loan_amount), 2) AS loan_amount,
    ROUND(100.0 * AVG(CASE WHEN loan_status = 'Default' THEN 1 ELSE 0 END), 2) AS default_rate_pct
FROM credit_history_bands
GROUP BY credit_history_band
ORDER BY credit_history_band;

