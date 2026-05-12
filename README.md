# Financial Risk & Banking Analytics SQL Engine

Banking and financial risk analytics engine built using PostgreSQL with fraud detection, risk scoring, stored procedures, triggers, and advanced SQL reporting.

## Business Problem

A banking analytics team needs a SQL-first risk engine that combines loan default signals with transaction behavior. The objective is to support portfolio monitoring, customer risk segmentation, fraud triage, and regulatory-style reporting from a governed PostgreSQL layer.

## Datasets

Primary dataset: [Credit Risk Dataset](https://www.kaggle.com/datasets/laotse/credit-risk-dataset)

Additional transaction dataset: [Financial Fraud Detection Dataset](https://www.kaggle.com/datasets/rohit265/financial-fraud-detection-dataset)

The source datasets do not share a natural enterprise customer key, so this project models them as integrated banking source feeds with generated customer identifiers. The approach mirrors common enterprise data integration where source-specific keys are standardized into a conformed customer dimension.

## Architecture

```text
Credit risk CSV + transaction fraud CSV
    -> staging tables
    -> quality controls and normalization
    -> customer, account, loan, and transaction warehouse
    -> risk scoring and fraud rule procedures
    -> executive, risk, compliance, and operations reports
```

## Data Model

| Layer | Objects | Purpose |
| --- | --- | --- |
| Staging | `stg_credit_risk_loans`, `stg_financial_transactions` | Preserve raw loan and transaction records |
| Dimensions | `dim_customer`, `dim_account`, `dim_merchant` | Standardized reporting entities |
| Facts | `fact_loan`, `fact_transaction` | Loan exposure and transaction activity |
| Risk | `customer_risk_profile`, `fraud_alert`, `risk_score_snapshot` | Segmentation, fraud triage, and monitoring |
| Reporting | `vw_customer_risk_360`, `mv_daily_fraud_summary`, `mv_loan_portfolio_summary` | Dashboard and regulatory reporting |

See [images/er_diagram.mmd](images/er_diagram.mmd) and [images/schema_design.mmd](images/schema_design.mmd).

## SQL Skills Demonstrated

- Advanced CTEs and window functions
- Risk segmentation with CASE expressions and scorecards
- Fraud velocity rules and transaction anomaly detection
- Stored procedures for risk refresh and alert maintenance
- Triggers for large transaction logging
- Materialized views for executive reporting
- Query optimization through composite, partial, and time-series indexes
- Regulatory-style portfolio rollups and exception reporting

## Metrics Built

| Metric | Business Use |
| --- | --- |
| Loan default rate | Portfolio credit health |
| Exposure at default | Loss planning and risk appetite |
| High-risk customer share | Risk segmentation |
| Fraud alert volume | Financial crime operations |
| Suspicious transaction value | Loss prevention monitoring |
| Transaction velocity breaches | Fraud rule effectiveness |
| Default rate by income group | Underwriting policy review |
| Risk-adjusted portfolio value | Executive risk reporting |

## Major Query Areas

- [Risk scoring](risk_scoring/risk_scorecard.sql)
- [Customer segmentation](business_queries/customer_segmentation.sql)
- [Loan default analysis](business_queries/loan_default_analysis.sql)
- [Fraud velocity rules](fraud_detection/velocity_rules.sql)
- [Anomaly detection](fraud_detection/anomaly_detection.sql)
- [Stored procedures](stored_procedures/update_customer_risk.sql)
- [Triggers](triggers/suspicious_transaction_log.sql)
- [Optimization](optimization/explain_analysis.sql)

## Dashboard Preview

Dashboard documentation is available in [dashboards/README.md](dashboards/README.md).

| Page | Audience | Core Visuals |
| --- | --- | --- |
| Executive Risk Overview | CRO, finance leadership | KPI cards, default trend, exposure by risk level |
| Credit Portfolio | Credit risk | default rate by income, grade, intent, utilization |
| Fraud Operations | Fraud analysts | alert queue, velocity breaches, high-value anomalies |
| Regulatory Reporting | Compliance | risk band rollups, exception counts, audit log summary |

## Example Result Snapshots

- [Risk KPI snapshot](results/query_outputs/risk_kpi_snapshot.md)
- [Fraud alert snapshot](results/query_outputs/fraud_alert_snapshot.md)
- [Optimization benchmark](results/query_outputs/explain_benchmark.md)

## Business Insights

See [results/insights.md](results/insights.md) and [results/risk_recommendations.md](results/risk_recommendations.md).

Selected executive insights:

- Customers with high loan-to-income ratios and prior default flags should be separated from purely low-income customers because affordability and historical behavior create different risk profiles.
- Transaction velocity rules catch operationally urgent fraud patterns that would be missed by static high-value thresholds alone.
- Risk reporting should separate customer-level risk from account-level activity to avoid overreacting to isolated transactions from otherwise stable customers.

## Future Improvements

- Add dbt for transformation lineage and model tests.
- Replace rule-based fraud scoring with model-assisted anomaly thresholds.
- Add slowly changing dimensions for customer profile changes.
- Add PostgreSQL row-level security for fraud, risk, and executive roles.
- Schedule stored procedures through Airflow, pg_cron, or a managed orchestration service.

