# Day 03 — Rapid consecutive transactions

## Problem

Return transactions occurring within 10 minutes of the immediately preceding transaction for the same account, including exactly 10 minutes.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',100),
(2,'A','2026-01-01 09:10',200),
(3,'A','2026-01-01 09:30',300);
```

## Expected results

ID 2 only.

## Solution

```sql
WITH x AS (
 SELECT *, LAG(transaction_time) OVER (
  PARTITION BY account_id ORDER BY transaction_time, transaction_id
 ) AS previous_time FROM transactions
)
SELECT * FROM x
WHERE transaction_time - previous_time <= INTERVAL '10 minutes'
ORDER BY account_id, transaction_time, transaction_id;
```

## Interview notes

LAG avoids joining every historical pair. NULL previous timestamps fail the filter.

[Back to contents](../README.md)
