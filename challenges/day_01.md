# Day 01 — Above-average transactions

## Problem

A fraud analyst wants to identify unusually large payments relative to each customer’s own spending habits, rather than apply a universal dollar threshold. An amount that is ordinary for one account may be exceptional for another.

**Your task.** Calculate the mean amount using all transactions belonging to each account, including the transaction being assessed. Return only transactions strictly above that mean, together with the account average; equality does not qualify.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, amount numeric);
INSERT INTO transactions VALUES
(1,'A',100),
(2,'A',300),
(3,'B',50);
```

## Expected results

Transaction 2, account A, amount 300, average 200.

## Solution

```sql
WITH a AS (
    SELECT
        account_id,
        AVG(amount) AS avg_amount
    FROM transactions
    GROUP BY account_id
)
SELECT
    t.*,
    a.avg_amount
FROM transactions t
JOIN a USING(account_id)
WHERE t.amount > a.avg_amount
ORDER BY transaction_id;
```

## Solution walkthrough

1. The CTE a groups transactions by account and calculates the average amount for each account.
2. JOIN attaches that account-level average to every original transaction, preserving transaction-level detail.
3. WHERE compares each amount with its own account average; the strict inequality excludes equal amounts.

## Interview notes

Aggregate before joining; a window average in a CTE is another option.

[Back to contents](../README.md)
