# Fraud Alert Snapshot

Illustrative output format for `fraud_detection/fraud_kpis.sql`.

| severity | alert_status | alerts | suspicious_value | oldest_alert_at | newest_alert_at |
| --- | --- | ---: | ---: | --- | --- |
| CRITICAL | OPEN | 118 | 8,940,000.00 | 2024-01-07 11:00:00 | 2024-06-19 20:00:00 |
| HIGH | OPEN | 642 | 4,820,500.00 | 2024-01-02 09:00:00 | 2024-06-20 03:00:00 |
| MEDIUM | IN_REVIEW | 1,186 | 1,060,000.00 | 2024-01-01 12:00:00 | 2024-06-20 07:00:00 |

## Rule Match Rate

| alert_type | alerts | matched_fraud_labels | label_match_rate_pct |
| --- | ---: | ---: | ---: |
| HIGH_VALUE_TRANSACTION | 760 | 301 | 39.61 |
| CATEGORY_AMOUNT_OUTLIER | 913 | 356 | 39.00 |
| TRANSACTION_VELOCITY | 273 | 69 | 25.27 |

