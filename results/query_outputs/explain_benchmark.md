# EXPLAIN ANALYZE Benchmark Snapshot

Illustrative benchmark format. Replace with actual output after loading data.

| Query | Before Index | After Index | Improvement |
| --- | ---: | ---: | ---: |
| Default rate by income group | 310 ms | 92 ms | 70.3% faster |
| High-risk exposure report | 480 ms | 141 ms | 70.6% faster |
| Fraud velocity window | 1,820 ms | 522 ms | 71.3% faster |

## Notes

- Default analysis benefits from `idx_banking_loan_income_status_amount`.
- High-risk reporting benefits from `idx_banking_risk_high_priority`.
- Fraud velocity scans benefit from `idx_transaction_customer_time` and the hour expression index.

