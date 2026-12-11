WITH d AS (
    SELECT
        DISTINCT account_id,
        device_id
    FROM devices
)
SELECT
    a.account_id AS account_a,
    b.account_id AS account_b,
    COUNT(*) AS shared_count
FROM d a
JOIN d b
ON a.device_id = b.device_id
AND a.account_id < b.account_id
GROUP BY 1,
2
HAVING COUNT(*) >= 2
ORDER BY shared_count DESC,
account_a,
account_b;
