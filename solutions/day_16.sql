WITH a AS (
    SELECT
        DATE_TRUNC('month', t.transaction_date) AS transaction_month,
        COUNT(*) AS mature_count,
        COUNT(l.is_fraud) AS evaluated_count,
        COUNT(*) FILTER (
            WHERE is_fraud = 1
            AND risk_score >= 0.7
        ) AS tp,
        COUNT(*) FILTER (
            WHERE is_fraud = 0
            AND risk_score >= 0.7
        ) AS fp,
        COUNT(*) FILTER (
            WHERE is_fraud = 0
            AND risk_score < 0.7
        ) AS tn,
        COUNT(*) FILTER (
            WHERE is_fraud = 1
            AND risk_score < 0.7
        ) AS fn,
        COALESCE(SUM(amount) FILTER (
            WHERE is_fraud = 1
            AND risk_score >= 0.7
        ), 0) AS captured,
        SUM(amount) FILTER (
            WHERE is_fraud = 1
        ) AS fraud_amount
    FROM transactions t
    LEFT JOIN fraud_labels l
    ON t.transaction_id = l.transaction_id
    AND l.label_date <= DATE '2026-04-01'
    WHERE t.transaction_date <= DATE '2026-04-01' - 30
    GROUP BY 1
)
SELECT
    transaction_month,
    mature_count,
    evaluated_count,
    ROUND(100.0 * evaluated_count / NULLIF(mature_count, 0), 2) AS label_coverage_pct,
    tp,
    fp,
    tn,
    fn,
    ROUND(100.0 * tp / NULLIF(tp + fp, 0), 2) AS precision_pct,
    ROUND(100.0 * tp / NULLIF(tp + fn, 0), 2) AS recall_pct,
    ROUND(2.0 * tp / NULLIF(2 * tp + fp + fn, 0), 2) AS f1_score,
    ROUND(100.0 * captured / NULLIF(fraud_amount, 0), 2) AS dollar_recall_pct
FROM a
ORDER BY transaction_month;
