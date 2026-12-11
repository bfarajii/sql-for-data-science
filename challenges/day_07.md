# Day 07 — Consecutive fraud streaks

## Problem

A sequence of confirmed fraudulent payments may represent a sustained compromise. The analyst wants to distinguish separate episodes rather than combine all fraudulent payments for an account.

**Your task.** Within each account, order transactions by timestamp and ID. A legitimate transaction breaks a streak; elapsed time alone does not. Return each uninterrupted fraud streak containing at least three transactions, with start, end and count.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:01',100),
(2,'A','2026-01-01 09:02',100),
(3,'A','2026-01-01 09:03',100),
(4,'A','2026-01-01 09:04',100),
(5,'A','2026-01-01 09:05',100),
(6,'A','2026-01-01 09:06',100),
(7,'A','2026-01-01 09:07',100),
(8,'A','2026-01-01 09:08',100);
ALTER TABLE transactions ADD COLUMN is_fraud int;
UPDATE transactions SET is_fraud=CASE WHEN transaction_id IN (4,8) THEN 0 ELSE 1 END;
```

## Expected results

A: 09:01–09:03 and 09:05–09:07, three each.

## Solution

```sql
WITH x AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY transaction_time,
            transaction_id
        ) - ROW_NUMBER() OVER (
            PARTITION BY account_id,
            is_fraud
            ORDER BY transaction_time,
            transaction_id
        ) AS island
    FROM transactions
)
SELECT
    account_id,
    MIN(transaction_time) AS streak_start,
    MAX(transaction_time) AS streak_end,
    COUNT(*) AS fraud_count
FROM x
WHERE is_fraud = 1
GROUP BY account_id,
island
HAVING COUNT(*) >= 3
ORDER BY account_id,
streak_start;
```

## Solution walkthrough

1. Compute two row numbers: one across all transactions and another within each account and fraud label.
2. Their difference stays constant within a consecutive run of identical labels, forming an island identifier.
3. Filter fraudulent rows only after computing the identifiers, then group by account and island to obtain start, end and count. HAVING keeps runs of at least three.

## Interview notes

Compute both row numbers before filtering fraud rows.

[Back to contents](../README.md)
