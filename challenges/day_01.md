# Day 01 — Above-average transactions

## Problem

Return transactions whose amount exceeds the average for their own account.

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
 SELECT account_id, AVG(amount) AS avg_amount
 FROM transactions GROUP BY account_id
)
SELECT t.*, a.avg_amount FROM transactions t
JOIN a USING (account_id)
WHERE t.amount > a.avg_amount
ORDER BY transaction_id;
```

## Interview notes

Aggregate before joining; a window average in a CTE is another option.

[Back to contents](../README.md)
