WITH a AS (
    SELECT
        account_id,
        COUNT(*) AS fraud_count,
        SUM(amount) AS fraud_amount
    FROM transactions
    WHERE is_fraud = 1
    GROUP BY account_id
),
r AS (
    SELECT
        *,
        ROW_NUMBER() OVER w AS fraud_rank,
        SUM(fraud_amount) OVER () AS total,
        SUM(fraud_amount) OVER w AS cumulative_fraud_amount
    FROM a
    WINDOW w AS (
        ORDER BY fraud_amount DESC,
        account_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )
)
SELECT
    account_id,
    fraud_count,
    fraud_amount,
    fraud_rank,
    ROUND(100.0 * fraud_amount / total, 2) AS fraud_pct,
    cumulative_fraud_amount,
    ROUND(100.0 * cumulative_fraud_amount / total, 2) AS cumulative_fraud_pct
FROM r
WHERE cumulative_fraud_amount - fraud_amount < 0.8 * total
ORDER BY fraud_rank;
