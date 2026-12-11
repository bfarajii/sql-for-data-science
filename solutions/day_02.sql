WITH r AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY amount DESC,
            transaction_id
        ) AS rn
    FROM transactions
)
SELECT
    *
FROM r
WHERE rn <= 2
ORDER BY account_id,
rn;
