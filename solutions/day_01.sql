WITH a AS (
    SELECT
        account_id,
        AVG(amount) AS avg_amount
    FROM transactions
    GROUP BY account_id
)
SELECT
    t.*,
    a.avg_amount
FROM transactions t
JOIN a USING(account_id)
WHERE t.amount > a.avg_amount
ORDER BY transaction_id;
