# Day 02 — Top two transactions per account

## Problem

An investigation team has limited capacity and wants to inspect the two largest payments for each customer. The ranking must restart for each account, not across the entire bank.

**Your task.** Return up to two transaction rows per account, ordered by descending amount and ascending transaction ID for ties. An account with only one payment still appears. Include the rank.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, amount numeric);
INSERT INTO transactions VALUES
(1,'A',100),
(2,'A',300),
(3,'A',300),
(4,'B',50);
```

## Expected results

A: IDs 2, 3; B: ID 4.

## Solution

```sql
WITH r AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY account_id
            ORDER BY amount DESC,
            transaction_id
        ) AS rn
    FROM transactions
)
SELECT
    *
FROM r
WHERE rn <= 2
ORDER BY account_id,
rn;
```

## Solution walkthrough

1. ROW_NUMBER assigns a unique rank inside each account, starting at one.
2. Descending amount puts the largest transaction first; ascending transaction ID resolves equal amounts deterministically.
3. The outer WHERE keeps ranks one and two. Accounts with fewer than two transactions retain all their rows.

## Interview notes

ROW_NUMBER gives exactly two at most; RANK can include additional ties.

[Back to contents](../README.md)
