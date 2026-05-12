# Risk KPI Snapshot

Illustrative output format for `business_queries/executive_kpis.sql`.

| total_customers | total_loans | total_loan_exposure | exposure_at_default | default_rate_pct | open_fraud_alerts | suspicious_transaction_value |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 250,000 | 32,581 | 312,450,000.00 | 68,119,250.00 | 21.82 | 1,946 | 14,820,500.00 |

## Risk-Level Exposure

| risk_level | customers | avg_risk_score | total_loan_exposure | exposure_at_default | default_rate_pct |
| --- | ---: | ---: | ---: | ---: | ---: |
| CRITICAL | 4,280 | 84.40 | 47,210,000.00 | 28,450,000.00 | 48.10 |
| HIGH | 18,620 | 66.35 | 126,840,000.00 | 31,920,000.00 | 29.74 |
| MEDIUM | 63,700 | 42.18 | 91,880,000.00 | 6,840,000.00 | 10.12 |
| LOW | 163,400 | 14.26 | 46,520,000.00 | 909,250.00 | 2.81 |

