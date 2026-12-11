# Day 09 — Capacity-constrained model evaluation

## Problem

An investigation team can review only three transactions per day. Model quality must therefore be measured at that operational capacity, rather than using a fixed score threshold.

**Your task.** Rank daily transactions by descending risk score and ascending transaction ID; investigate up to three. Report daily actual fraud count, reviewed count, captured fraud count, precision, recall and dollar recall. Dollar recall uses captured fraudulent amounts divided by all fraudulent amounts. Undefined ratios are NULL.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, amount numeric, is_fraud int);
INSERT INTO transactions VALUES
(1,'A',500,1),
(2,'B',200,0),
(3,'C',800,1),
(4,'D',300,1),
(5,'E',100,0);
ALTER TABLE transactions ADD COLUMN transaction_date date DEFAULT '2026-01-01';
ALTER TABLE transactions ADD COLUMN risk_score numeric;
UPDATE transactions SET risk_score=1-transaction_id*0.1;
```

## Expected results

3 actual frauds, 3 investigated, 2 captured; precision and recall 66.67%, dollar recall 81.25%.

## Solution

```sql
WITH r AS (
    SELECT
        *,
        ROW_NUMBER() OVER (
            PARTITION BY transaction_date
            ORDER BY risk_score DESC,
            transaction_id
        ) AS rn
    FROM transactions
),
a AS (
    SELECT
        transaction_date,
        SUM(is_fraud) AS total_fraud,
        COUNT(*) FILTER (
            WHERE rn <= 3
        ) AS investigated_count,
        COUNT(*) FILTER (
            WHERE rn <= 3
            AND is_fraud = 1
        ) AS captured_fraud,
        SUM(amount) FILTER (
            WHERE is_fraud = 1
        ) AS fraud_amount,
        COALESCE(SUM(amount) FILTER (
            WHERE rn <= 3
            AND is_fraud = 1
        ), 0) AS captured
    FROM r
    GROUP BY transaction_date
)
SELECT
    transaction_date,
    total_fraud,
    investigated_count,
    captured_fraud,
    ROUND(100.0 * captured_fraud / NULLIF(investigated_count, 0), 2) AS precision_pct,
    ROUND(100.0 * captured_fraud / NULLIF(total_fraud, 0), 2) AS recall_pct,
    ROUND(100.0 * captured / NULLIF(fraud_amount, 0), 2) AS dollar_recall_pct
FROM a
ORDER BY transaction_date;
```

## Solution walkthrough

1. Rank transactions within each day by descending risk score and ascending transaction ID.
2. Aggregate all daily rows, counting actual frauds and separately counting the top three investigated and captured transactions.
3. Divide captured frauds by investigated and actual fraud counts for precision and recall. Divide captured fraud amount by total actual fraud amount for dollar recall. NULLIF protects undefined ratios.

## Interview notes

Calculate denominators across all transactions, not only investigated ones.

[Back to contents](../README.md)
