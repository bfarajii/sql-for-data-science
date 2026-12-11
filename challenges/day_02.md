# Day 02 — Top two transactions per account

## Problem

Return up to two largest transactions per account; break ties by ascending transaction ID.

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
 SELECT *, ROW_NUMBER() OVER (
  PARTITION BY account_id ORDER BY amount DESC, transaction_id
 ) AS rn FROM transactions
)
SELECT * FROM r WHERE rn <= 2 ORDER BY account_id, rn;
```

## Interview notes

ROW_NUMBER gives exactly two at most; RANK can include additional ties.

[Back to contents](../README.md)
