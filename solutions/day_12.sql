SELECT
    t.*,
    r.risk_score,
    r.score_time,
    CASE
        WHEN r.risk_score >= 0.7
        THEN 1
        ELSE 0
    END AS risk_flag
FROM transactions t
LEFT JOIN LATERAL(
    SELECT
        risk_score,
        score_time
    FROM risk_history r
    WHERE r.account_id = t.account_id
    AND r.score_time <= t.transaction_time
    ORDER BY score_time DESC,
    risk_id DESC
    LIMIT 1
) r
ON TRUE
ORDER BY t.transaction_id;
