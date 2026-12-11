# Day 11 — Transaction velocity

## Problem

For every transaction, count and sum earlier transactions in the previous 60 minutes, including the lower boundary. Flag count >=3 and amount >=5000. Assume unique timestamps per account.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',1000),
(2,'A','2026-01-01 09:15',2000),
(3,'A','2026-01-01 09:30',3000),
(4,'A','2026-01-01 09:45',500);
```

## Expected results

IDs 1–4: prior counts 0,1,2,3; prior amounts 0,1000,3000,6000; only ID 4 flagged.

## Solution

```sql
WITH x AS (
 SELECT *,COUNT(*) OVER w AS prev_count,
 COALESCE(SUM(amount) OVER w,0) AS prev_amount
 FROM transactions WINDOW w AS (PARTITION BY account_id
 ORDER BY transaction_time RANGE BETWEEN INTERVAL '60 minutes'
 PRECEDING AND CURRENT ROW EXCLUDE CURRENT ROW)
)
SELECT *,CASE WHEN prev_count>=3 AND prev_amount>=5000
 THEN 1 ELSE 0 END AS fraud_flag
FROM x ORDER BY account_id,transaction_time;
```

## Interview notes

RANGE measures elapsed time; EXCLUDE GROUP excludes all same-time peers if timestamps repeat.

[Back to contents](../README.md)
