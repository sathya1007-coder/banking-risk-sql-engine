# Banking Risk Insights

The statements below are executive-ready insight examples. Recalculate final figures after loading source files and running the risk and fraud scripts.

## Credit Risk

- Default rate should be reviewed by income group, loan grade, and loan intent together. Income alone is not sufficient because high debt burden and weak loan grade can dominate nominal income.
- Customers with prior default flags and high loan-to-income ratios should receive elevated scorecard points even when transaction behavior appears normal.
- Exposure at default provides a more actionable risk view than default count alone because small defaulted loans and large defaulted loans have different capital impact.

## Fraud Risk

- High-value transaction rules catch immediate financial exposure, while velocity rules identify rapid behavior patterns that may involve smaller individual amounts.
- Category z-score analysis is useful because a high transaction amount can be normal in one category and unusual in another.
- Open alert age should be monitored because stale fraud alerts reduce operational confidence in the alert queue.

## Executive Reporting

- Risk-level exposure should be trended daily through `risk_score_snapshot`.
- HIGH and CRITICAL customers should be measured by both count and exposure.
- Fraud alert metrics should report volume, suspicious value, severity, and label match rate.

