WITH r AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY transaction_date
            ORDER BY risk_score DESC,
            transaction_id
        ) AS rn
    FROM transactions
),
a AS (
    SELECT
        transaction_date,
        SUM(is_fraud) AS total_fraud,
        COUNT(*) FILTER (
            WHERE rn <= 3
        ) AS investigated_count,
        COUNT(*) FILTER (
            WHERE rn <= 3
            AND is_fraud = 1
        ) AS captured_fraud,
        SUM(amount) FILTER (
            WHERE is_fraud = 1
        ) AS fraud_amount,
        COALESCE(SUM(amount) FILTER (
            WHERE rn <= 3
            AND is_fraud = 1
        ), 0) AS captured
    FROM r
    GROUP BY transaction_date
)
SELECT
    transaction_date,
    total_fraud,
    investigated_count,
    captured_fraud,
    ROUND(100.0 * captured_fraud / NULLIF(investigated_count, 0), 2) AS precision_pct,
    ROUND(100.0 * captured_fraud / NULLIF(total_fraud, 0), 2) AS recall_pct,
    ROUND(100.0 * captured / NULLIF(fraud_amount, 0), 2) AS dollar_recall_pct
FROM a
ORDER BY transaction_date;
