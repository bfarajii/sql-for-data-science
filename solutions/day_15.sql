WITH l AS (
    SELECT
        *,
        LAG(transaction_time) OVER (
            PARTITION BY account_id
            ORDER BY transaction_time,
            transaction_id
        ) AS prev_time
    FROM transactions
),
s AS (
    SELECT
        *,
        SUM(CASE
            WHEN prev_time IS NULL OR transaction_time - prev_time > INTERVAL '30 minutes'
            THEN 1
            ELSE 0
        END) OVER (
            PARTITION BY account_id
            ORDER BY transaction_time,
            transaction_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS session_id
    FROM l
)
SELECT
    account_id,
    session_id,
    MIN(transaction_time) AS session_start,
    MAX(transaction_time) AS session_end,
    EXTRACT(EPOCH FROM MAX(transaction_time) - MIN(transaction_time)) / 60 AS session_duration_min,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount,
    CASE
        WHEN COUNT(*) >= 3
        AND SUM(amount) >= 5000
        THEN 1
        ELSE 0
    END AS suspicious_flag
FROM s
GROUP BY account_id,
session_id
ORDER BY account_id,
session_id;
