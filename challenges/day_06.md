# Day 06 — Rolling historical averages

## Problem

A fixed spending threshold ignores customer history. A rolling baseline adapts to recent behaviour and can identify a sudden payment spike without using future information.

**Your task.** For each transaction, calculate the average of the immediately preceding three transactions in the same account, excluding the current transaction. Return only rows with all three predecessors and an amount strictly greater than twice their average. Order ties by transaction ID.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:01',100),
(2,'A','2026-01-01 09:02',200),
(3,'A','2026-01-01 09:03',300),
(4,'A','2026-01-01 09:04',500);
```

## Expected results

ID 4: amount 500, historical average 200.

## Solution

```sql
WITH x AS (
    SELECT
        *,
        COUNT(*) OVER w AS history_count,
        AVG(amount) OVER w AS historical_avg
    FROM transactions
    WINDOW w AS (
        PARTITION BY account_id
        ORDER BY transaction_time,
        transaction_id
        ROWS BETWEEN 3 PRECEDING AND 1 PRECEDING
    )
)
SELECT
    *
FROM x
WHERE history_count = 3
AND amount > 2 * historical_avg
ORDER BY transaction_id;
```

## Solution walkthrough

1. The named window orders transactions within each account and selects the three rows before the current row.
2. COUNT and AVG calculate the available history size and its mean without including the transaction being evaluated.
3. The outer filter requires a complete three-transaction baseline and an amount strictly above twice that mean.

## Interview notes

Exclude the current row to prevent contamination of the historical baseline.

[Back to contents](../README.md)
