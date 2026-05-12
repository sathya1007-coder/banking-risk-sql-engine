# Banking Risk Recommendations

## 1. Separate Affordability Risk From Historical Default Risk

The scorecard assigns independent points for prior defaults and high loan-to-income ratios. This gives credit teams a cleaner explanation of why a customer is considered risky.

## 2. Use Fraud Alerts as an Operational Queue

Alerts include status, severity, amount, transaction key, and JSON details. This structure supports analyst triage, escalation, and audit history.

## 3. Refresh Risk Scores Before Executive Reporting

Run `CALL update_customer_risk();` and `CALL refresh_daily_risk_snapshot(CURRENT_DATE);` before dashboard refreshes so reported risk distribution matches the latest facts.

## 4. Benchmark Before Adding Indexes

Use `optimization/explain_analysis.sql` before and after running `optimization/indexing_strategy.sql`. Capture timing and buffer changes in the benchmark snapshot.

## 5. Treat Kaggle Integration as a Source-System Simulation

The two public datasets do not share a true customer key. The warehouse keeps `source_system` and `source_customer_id` explicit so the integration is transparent and auditable.

