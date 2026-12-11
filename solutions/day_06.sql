WITH x AS (
    SELECT
        *,
        COUNT(*) OVER w AS history_count,
        AVG(amount) OVER w AS historical_avg
    FROM transactions
    WINDOW w AS (
        PARTITION BY account_id
        ORDER BY transaction_time,
        transaction_id
        ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
    )
)
SELECT
    *
FROM x
WHERE history_count = 3
AND amount > 2 * historical_avg
ORDER BY transaction_id;
