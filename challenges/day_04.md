# Day 04 — Customer fraud profiling

## Problem

A risk team wants to prioritize accounts with a substantial proportion of confirmed fraud, while avoiding conclusions based on very small samples. The denominator must include legitimate as well as fraudulent payments.

**Your task.** Return one row per account with at least three transactions and a fraud rate of at least 50%. Include total count, fraud count, fraud percentage and fraudulent amount. Assume binary fraud labels.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, amount numeric, is_fraud int);
INSERT INTO transactions VALUES
(1,'A',100,1),
(2,'A',200,0),
(3,'A',300,1),
(4,'B',500,1);
```

## Expected results

A: 3 transactions, 2 frauds, 66.67%, fraud amount 400.

## Solution

```sql
SELECT
    account_id,
    COUNT(*) AS total_count,
    SUM(is_fraud) AS fraud_count,
    ROUND(100.0 * SUM(is_fraud) / COUNT(*), 2) AS fraud_pct,
    SUM(amount) FILTER (
        WHERE is_fraud = 1
    ) AS fraud_amount
FROM transactions
GROUP BY account_id
HAVING COUNT(*) >= 3
AND AVG(is_fraud) >= 0.5
ORDER BY account_id;
```

## Solution walkthrough

1. GROUP BY produces one row per account. COUNT counts all transactions and SUM of binary labels counts frauds.
2. Conditional SUM includes only fraudulent amounts; multiplying by 100.0 gives a decimal percentage.
3. HAVING applies the minimum count and fraud-rate thresholds after aggregation, preserving the correct denominator.

## Interview notes

Do not filter fraud rows before computing the denominator. Labels are binary and non-null.

[Back to contents](../README.md)
