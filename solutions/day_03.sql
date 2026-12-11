WITH x AS (
    SELECT
        *,
        LAG(transaction_time) OVER (
            PARTITION BY account_id
            ORDER BY transaction_time,
            transaction_id
        ) AS previous_time
    FROM transactions
)
SELECT
    *
FROM x
WHERE transaction_time - previous_time <= INTERVAL '10 minutes'
ORDER BY account_id,
transaction_time,
transaction_id;
