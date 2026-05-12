# Banking Risk Engine Runbook

## Build Order

1. Run `schema/create_tables.sql`.
2. Load raw CSV files into staging tables using `datasets/README.md`.
3. Run `schema/constraints.sql`.
4. Run `schema/indexes.sql`.
5. Run `stored_procedures/update_customer_risk.sql`.
6. Run `triggers/suspicious_transaction_log.sql`.
7. Run `schema/load_warehouse.sql`.
8. Run `schema/views_materialized_views.sql`.
9. Run `CALL update_customer_risk();`.
10. Run fraud, risk, business, and optimization scripts as needed.

## Operating Notes

- Refresh `customer_risk_profile` after each loan portfolio refresh.
- Fraud alerts should be reviewed by status and severity.
- Materialized views should refresh after risk procedures complete.
- Trigger output is stored in `large_transaction_audit` and `fraud_alert`.
- Capture query plans from `optimization/explain_analysis.sql` before and after adding indexes.
