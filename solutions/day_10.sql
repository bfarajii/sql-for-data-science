SELECT
    d.account_id,
    d.transaction_id AS deposit_id,
    d.transaction_time AS deposit_time,
    d.amount AS deposit_amount,
    COUNT(*) AS withdrawal_count,
    SUM(w.amount) AS withdrawal_amount,
    ROUND(100.0 * SUM(w.amount) / d.amount, 2) AS withdrawal_pct
FROM transactions d
JOIN transactions w
ON d.account_id = w.account_id
AND w.transaction_time > d.transaction_time
AND w.transaction_time <= d.transaction_time + INTERVAL '24 hours'
WHERE d.transaction_type = 'deposit'
AND w.transaction_type = 'withdrawal'
GROUP BY 1,
2,
3,
4
HAVING SUM(w.amount) >= 0.8 * d.amount
ORDER BY deposit_id;
