# Day 11 — Transaction velocity

## Problem

A burst of payments may reveal abnormal transaction velocity. At the moment a payment arrives, a model should use only the preceding activity, not the current payment or future payments.

**Your task.** For every transaction, count and sum same-account payments in the preceding 60 minutes, including the lower boundary but excluding the current row. Assume unique timestamps per account. Use zero for empty history and flag rows with at least three prior payments and at least 5000 in prior amounts.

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
    SELECT
        *,
        COUNT(*) OVER w AS prev_count,
        COALESCE(SUM(amount) OVER w, 0) AS prev_amount
    FROM transactions
    WINDOW w AS (
        PARTITION BY account_id
        ORDER BY transaction_time
        RANGE BETWEEN INTERVAL '60 minutes' PRECEDING AND CURRENT ROW
        EXCLUDE CURRENT ROW
    )
)
SELECT
    *,
    CASE
        WHEN prev_count >= 3
        AND prev_amount >= 5000
        THEN 1
        ELSE 0
    END AS fraud_flag
FROM x
ORDER BY account_id,
transaction_time;
```

## Solution walkthrough

1. The named RANGE window uses elapsed time rather than a fixed number of rows, reaching back 60 minutes.
2. EXCLUDE CURRENT ROW removes the transaction being scored; COUNT returns zero for an empty frame and COALESCE converts an empty SUM to zero.
3. The final CASE flags a transaction only when both historical thresholds are met, while retaining all transactions.

## Interview notes

RANGE measures elapsed time; EXCLUDE GROUP excludes all same-time peers if timestamps repeat.

[Back to contents](../README.md)
