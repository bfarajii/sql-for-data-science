# Day 13 — Daily statistical anomaly detection

## Problem

Aggregate daily amounts; calculate sample standard deviation and Z-score using exactly three previous active days. Flag unrounded Z >2; undefined Z is NULL.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',1000),
(2,'A','2026-01-02 09:00',1200),
(3,'A','2026-01-03 09:00',800),
(4,'A','2026-01-04 09:00',5000),
(5,'A','2026-01-05 09:00',1500);
```

## Expected results

Day 4: mean 1000, sample SD 200, Z=20, flagged. Day 5: Z=-0.36, not flagged. Days 1–3: NULL Z.

## Solution

```sql
WITH d AS (
 SELECT account_id,transaction_time::date AS day,SUM(amount) AS daily_amount
 FROM transactions GROUP BY 1,2
), h AS (
 SELECT *,COUNT(*) OVER w AS historical_count,
 AVG(daily_amount) OVER w AS historical_avg,
 STDDEV_SAMP(daily_amount) OVER w AS historical_std
 FROM d WINDOW w AS (PARTITION BY account_id ORDER BY day
 ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING)
), z AS (
 SELECT *,CASE WHEN historical_count=3 THEN
 (daily_amount-historical_avg)/NULLIF(historical_std,0) END AS z_score
 FROM h
)
SELECT account_id,day,daily_amount,historical_count,
 ROUND(historical_avg,2) AS historical_avg,
 ROUND(historical_std,2) AS historical_std,ROUND(z_score,2) AS z_score,
 CASE WHEN z_score>2 THEN 1 ELSE 0 END AS anomaly_flag
FROM z ORDER BY account_id,day;
```

## Interview notes

Round only for display. Active days differ from calendar days.

[Back to contents](../README.md)
