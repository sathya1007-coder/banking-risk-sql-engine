-- Performance tuning playbook for banking risk workloads.

SET search_path TO banking_risk;

-- 1. Refresh materialized views after risk procedure execution.
CALL update_customer_risk();
CALL refresh_daily_risk_snapshot(CURRENT_DATE);

REFRESH MATERIALIZED VIEW CONCURRENTLY mv_daily_fraud_summary;
REFRESH MATERIALIZED VIEW mv_loan_portfolio_summary;

-- 2. Candidate partitioning design for very large transaction volumes.
/*
CREATE TABLE fact_transaction_partitioned (
    LIKE fact_transaction INCLUDING ALL
) PARTITION BY RANGE (transaction_time);

CREATE TABLE fact_transaction_2024_01
    PARTITION OF fact_transaction_partitioned
    FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');
*/

-- 3. Identify slow scan candidates.
SELECT
    relname AS table_name,
    seq_scan,
    seq_tup_read,
    idx_scan,
    n_live_tup
FROM pg_stat_user_tables
WHERE schemaname = 'banking_risk'
ORDER BY seq_tup_read DESC;

-- 4. Identify unused indexes after representative dashboard usage.
SELECT
    relname AS table_name,
    indexrelname AS index_name,
    idx_scan,
    idx_tup_read,
    idx_tup_fetch
FROM pg_stat_user_indexes
WHERE schemaname = 'banking_risk'
ORDER BY idx_scan ASC, indexrelname;

