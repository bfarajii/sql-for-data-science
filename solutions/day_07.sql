WITH x AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY transaction_time,
            transaction_id
        ) - ROW_NUMBER() OVER (
            PARTITION BY account_id,
            is_fraud
            ORDER BY transaction_time,
            transaction_id
        ) AS island
    FROM transactions
)
SELECT
    account_id,
    MIN(transaction_time) AS streak_start,
    MAX(transaction_time) AS streak_end,
    COUNT(*) AS fraud_count
FROM x
WHERE is_fraud = 1
GROUP BY account_id,
island
HAVING COUNT(*) >= 3
ORDER BY account_id,
streak_start;
