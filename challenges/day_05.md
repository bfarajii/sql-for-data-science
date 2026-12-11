# Day 05 — Monthly transaction growth

## Problem

Calculate monthly totals, previous observed month total and percentage growth per account.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',100);
INSERT INTO transactions VALUES
(2,'A','2026-02-01',150),
(3,'A','2026-04-01',300);
```

## Expected results

January: 100, NULL; February: 150, 50%; April: 300, 100%.

## Solution

```sql
WITH m AS (
 SELECT account_id, DATE_TRUNC('month',transaction_time) AS month,
 SUM(amount) AS total FROM transactions GROUP BY 1,2
), x AS (
 SELECT *, LAG(total) OVER (PARTITION BY account_id ORDER BY month)
 AS previous_total FROM m
)
SELECT *, ROUND(100.0*(total-previous_total)/
 NULLIF(previous_total,0),2) AS growth_pct
FROM x ORDER BY account_id, month;
```

## Interview notes

LAG uses the previous observed month. For calendar-month comparisons, fill missing months using GENERATE_SERIES.

[Back to contents](../README.md)
