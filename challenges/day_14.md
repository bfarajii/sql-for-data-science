# Day 14 — Fraud concentration and Pareto analysis

## Problem

A fraud operations manager wants to concentrate investigations on the smallest number of accounts responsible for most confirmed fraud losses. Ranking accounts by fraudulent dollars reveals whether losses are concentrated.

**Your task.** Aggregate positive fraudulent amounts and fraud counts by account. Rank by fraud amount descending and account ID ascending. Return the shortest ranked prefix reaching at least 80% of total fraudulent dollars, including the account that crosses the threshold. Show individual and cumulative amounts and percentages; filter before rounding.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, amount numeric, is_fraud int);
INSERT INTO transactions VALUES
(1,'A101',8000,1),
(2,'A101',4000,1),
(3,'A102',9000,1),
(4,'A103',5000,1),
(5,'A104',2500,1),
(6,'A105',1000,1),
(7,'A106',500,1);
```

## Expected results

A101, A102, A103: cumulative amounts 12000,21000,26000; coverage 40%,70%,86.67%.

## Solution

```sql
WITH a AS (
    SELECT
        account_id,
        COUNT(*) AS fraud_count,
        SUM(amount) AS fraud_amount
    FROM transactions
    WHERE is_fraud = 1
    GROUP BY account_id
),
r AS (
    SELECT
        *,
        ROW_NUMBER() OVER w AS fraud_rank,
        SUM(fraud_amount) OVER () AS total,
        SUM(fraud_amount) OVER w AS cumulative_fraud_amount
    FROM a
    WINDOW w AS (
        ORDER BY fraud_amount DESC,
        account_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    )
)
SELECT
    account_id,
    fraud_count,
    fraud_amount,
    fraud_rank,
    ROUND(100.0 * fraud_amount / total, 2) AS fraud_pct,
    cumulative_fraud_amount,
    ROUND(100.0 * cumulative_fraud_amount / total, 2) AS cumulative_fraud_pct
FROM r
WHERE cumulative_fraud_amount - fraud_amount < 0.8 * total
ORDER BY fraud_rank;
```

## Solution walkthrough

1. Filter fraudulent transactions and aggregate counts and amounts by account.
2. Rank accounts by descending fraudulent amount, calculate the grand total, and accumulate amounts in the same deterministic order.
3. Subtract the current amount from the cumulative amount to obtain prior coverage. Keep rows whose prior coverage is below 80%, including the row that crosses the threshold.

## Interview notes

Compare the previous cumulative amount with the target using strict <. Positive amounts assumed.

[Back to contents](../README.md)
