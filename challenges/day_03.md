# Day 03 — Rapid consecutive transactions

## Problem

Several payments in quick succession may indicate automated abuse or a compromised account. The relevant comparison is with the immediately preceding payment by the same customer, not every earlier payment.

**Your task.** Sort each account by timestamp and transaction ID. Return transactions whose gap from the preceding transaction is at most ten minutes, including exactly ten minutes. The first transaction has no predecessor and is excluded.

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
    SELECT
        *,
        LAG(transaction_time) OVER (
            PARTITION BY account_id
            ORDER BY transaction_time,
            transaction_id
        ) AS previous_time
    FROM transactions
)
SELECT
    *
FROM x
WHERE transaction_time - previous_time <= INTERVAL '10 minutes'
ORDER BY account_id,
transaction_time,
transaction_id;
```

## Solution walkthrough

1. LAG retrieves the immediately preceding timestamp within each account, ordered by time and transaction ID.
2. Subtracting timestamps produces an interval; the filter retains gaps of at most ten minutes, including the boundary.
3. The first transaction has no previous timestamp, so its NULL comparison does not pass WHERE.

## Interview notes

LAG avoids joining every historical pair. NULL previous timestamps fail the filter.

[Back to contents](../README.md)
