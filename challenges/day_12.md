# Day 12 — Point-in-time risk scores

## Problem

Attach the latest risk score at or before each transaction; preserve missing scores, break ties by highest risk ID, flag scores >=0.70.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-05 10:00',1000),
(2,'A','2026-01-15 12:00',5000),
(3,'B','2026-01-08 09:00',2000);
CREATE TEMP TABLE risk_history(risk_id int,account_id text,score_time timestamp,risk_score numeric);
INSERT INTO risk_history VALUES
(1,'A','2026-01-01',0.2),
(2,'A','2026-01-10',0.8),
(3,'B','2026-01-10',0.9);
```

## Expected results

IDs 1,2,3: scores 0.2,0.8,NULL; flags 0,1,0.

## Solution

```sql
SELECT t.*,r.risk_score,r.score_time,
 CASE WHEN r.risk_score>=0.7 THEN 1 ELSE 0 END AS risk_flag
FROM transactions t LEFT JOIN LATERAL (
 SELECT risk_score,score_time FROM risk_history r
 WHERE r.account_id=t.account_id AND r.score_time<=t.transaction_time
 ORDER BY score_time DESC,risk_id DESC LIMIT 1
) r ON TRUE ORDER BY t.transaction_id;
```

## Interview notes

If scores are published later than their effective time, also filter by availability time.

[Back to contents](../README.md)
