# Day 10 — Rapid deposit-to-withdrawal movement

## Problem

Find deposits with withdrawals strictly after and within 24 hours totaling at least 80% of the deposit. Assume one deposit per account.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',10000),
(2,'A','2026-01-01 11:00',5000),
(3,'A','2026-01-01 15:00',4000),
(4,'A','2026-01-02 12:00',1000);
ALTER TABLE transactions ADD COLUMN transaction_type text;
UPDATE transactions SET transaction_type=CASE WHEN transaction_id=1 THEN 'deposit' ELSE 'withdrawal' END;
```

## Expected results

Deposit 1: two withdrawals, 9000, 90%.

## Solution

```sql
SELECT d.account_id,d.transaction_id AS deposit_id,
 d.transaction_time AS deposit_time,d.amount AS deposit_amount,
 COUNT(*) AS withdrawal_count,SUM(w.amount) AS withdrawal_amount,
 ROUND(100.0*SUM(w.amount)/d.amount,2) AS withdrawal_pct
FROM transactions d JOIN transactions w ON d.account_id=w.account_id
 AND w.transaction_time>d.transaction_time
 AND w.transaction_time<=d.transaction_time+INTERVAL '24 hours'
WHERE d.transaction_type='deposit' AND w.transaction_type='withdrawal'
GROUP BY 1,2,3,4 HAVING SUM(w.amount)>=0.8*d.amount
ORDER BY deposit_id;
```

## Interview notes

Positive amounts assumed. Multiple overlapping deposits require an explicit allocation rule.

[Back to contents](../README.md)
