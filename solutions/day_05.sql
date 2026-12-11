WITH m AS (
    SELECT
        account_id,
        DATE_TRUNC('month', transaction_time) AS month,
        SUM(amount) AS total
    FROM transactions
    GROUP BY 1,
    2
),
x AS (
    SELECT
        *,
        LAG(total) OVER (
            PARTITION BY account_id
            ORDER BY month
        ) AS previous_total
    FROM m
)
SELECT
    *,
    ROUND(100.0 *(total - previous_total) / NULLIF(previous_total, 0), 2) AS growth_pct
FROM x
ORDER BY account_id,
month;
