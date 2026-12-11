# Day 05 — Monthly transaction growth

## Problem

A financial analyst wants to measure how customer activity changes over time. Individual payments must first be combined into monthly totals before comparing spending across periods.

**Your task.** Return one row per account and observed calendar month, with monthly total, previous observed month total and percentage growth. The first month and a zero prior total have undefined growth. Missing calendar months are not filled in this version.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',100);
INSERT INTO transactions VALUES
(2,'A','2026-02-01',150),
(3,'A','2026-04-01',300);
```

## Expected results

January: 100, NULL; February: 150, 50%; April: 300, 100%.

## Solution

```sql
WITH m AS (
    SELECT
        account_id,
        DATE_TRUNC('month', transaction_time) AS month,
        SUM(amount) AS total
    FROM transactions
    GROUP BY 1,
    2
),
x AS (
    SELECT
        *,
        LAG(total) OVER (
            PARTITION BY account_id
            ORDER BY month
        ) AS previous_total
    FROM m
)
SELECT
    *,
    ROUND(100.0 *(total - previous_total) / NULLIF(previous_total, 0), 2) AS growth_pct
FROM x
ORDER BY account_id,
month;
```

## Solution walkthrough

1. The first CTE truncates timestamps to month boundaries and sums amounts by account and month.
2. LAG retrieves the preceding observed monthly total independently for each account.
3. The final calculation divides the change by the previous total; NULLIF protects against zero and the first month has no baseline.

## Interview notes

LAG uses the previous observed month. For calendar-month comparisons, fill missing months using GENERATE_SERIES.

[Back to contents](../README.md)
