WITH d AS (
    SELECT
        account_id,
        transaction_time::date AS day,
        SUM(amount) AS daily_amount
    FROM transactions
    GROUP BY 1,
    2
),
h AS (
    SELECT
        *,
        COUNT(*) OVER w AS historical_count,
        AVG(daily_amount) OVER w AS historical_avg,
        STDDEV_SAMP(daily_amount) OVER w AS historical_std
    FROM d
    WINDOW w AS (
        PARTITION BY account_id
        ORDER BY day
        ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
    )
),
z AS (
    SELECT
        *,
        CASE
            WHEN historical_count = 3
            THEN(daily_amount - historical_avg) / NULLIF(historical_std, 0)
        END AS z_score
    FROM h
)
SELECT
    account_id,
    day,
    daily_amount,
    historical_count,
    ROUND(historical_avg, 2) AS historical_avg,
    ROUND(historical_std, 2) AS historical_std,
    ROUND(z_score, 2) AS z_score,
    CASE
        WHEN z_score > 2
        THEN 1
        ELSE 0
    END AS anomaly_flag
FROM z
ORDER BY account_id,
day;
