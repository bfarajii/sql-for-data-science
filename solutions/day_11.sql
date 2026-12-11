WITH x AS (
    SELECT
        *,
        COUNT(*) OVER w AS prev_count,
        COALESCE(SUM(amount) OVER w, 0) AS prev_amount
    FROM transactions
    WINDOW w AS (
        PARTITION BY account_id
        ORDER BY transaction_time
        RANGE BETWEEN INTERVAL '60 minutes' PRECEDING AND CURRENT ROW
        EXCLUDE CURRENT ROW
    )
)
SELECT
    *,
    CASE
        WHEN prev_count >= 3
        AND prev_amount >= 5000
        THEN 1
        ELSE 0
    END AS fraud_flag
FROM x
ORDER BY account_id,
transaction_time;
