SELECT
    account_id,
    COUNT(*) AS total_count,
    SUM(is_fraud) AS fraud_count,
    ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS fraud_pct,
    SUM(amount) FILTER (
        WHERE is_fraud = 1
    ) AS fraud_amount
FROM transactions
GROUP BY account_id
HAVING COUNT(*) >= 3
AND AVG(is_fraud) >= 0.5
ORDER BY account_id;
