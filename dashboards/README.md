# Dashboard Design

Suggested BI tool: Power BI or Tableau.

## Pages

| Page | Visuals | Source |
| --- | --- | --- |
| Executive Risk Overview | KPI cards, default trend, exposure by risk level | `business_queries/executive_kpis.sql` |
| Credit Portfolio | default rate by income group, grade, intent, credit history | `fact_loan`, `mv_loan_portfolio_summary` |
| Fraud Operations | alert queue, velocity breaches, anomaly value, severity trend | `fraud_alert`, `mv_daily_fraud_summary` |
| Regulatory Reporting | risk band exposure, exceptions, audit trail | `risk_score_snapshot`, `large_transaction_audit` |

## Screenshot Checklist

Save final screenshots in `dashboards/dashboard_screenshots/`:

- `executive_risk_overview.png`
- `credit_portfolio.png`
- `fraud_operations.png`
- `regulatory_reporting.png`
- `risk_kpi_cards.png`

## KPI Cards

| KPI | Definition |
| --- | --- |
| Total Customers | Distinct customers in conformed dimension |
| Total Loan Exposure | Sum of current loan amounts |
| Default Rate | Defaulted loans divided by total loans |
| High-Risk Customer Share | HIGH and CRITICAL customers divided by scored customers |
| Open Fraud Alerts | Alerts not closed or false positive |
| Suspicious Transaction Value | Value attached to open fraud alerts |

