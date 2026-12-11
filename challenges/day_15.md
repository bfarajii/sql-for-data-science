# Day 15 — Transaction sessionization

## Problem

A customer may make several payments during one burst of activity, then return hours later. Sessionization groups these bursts so investigators can assess the behaviour of an entire episode rather than isolated payments.

**Your task.** Within each account, sort by timestamp and transaction ID. Start session 1 at the first payment; start another only when the gap from the preceding payment exceeds 30 minutes. A gap of exactly 30 minutes stays in the session. Return one row per session with start, end, duration in minutes, count, amount and a flag for count at least three AND amount at least 5000. Keep unflagged sessions too.

## Sample data

```sql
CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',1000),
(2,'A','2026-01-01 09:15',2000),
(3,'A','2026-01-01 09:40',3000),
(4,'A','2026-01-01 11:00',500),
(5,'A','2026-01-01 11:20',1500),
(6,'A','2026-01-01 14:00',4000);
```

## Expected results

Sessions 1,2,3: counts 3,2,1; amounts 6000,2000,4000; durations 40,20,0 minutes; flags 1,0,0.

## Solution

```sql
WITH l AS (
    SELECT
        *,
        LAG(transaction_time) OVER (
            PARTITION BY account_id
            ORDER BY transaction_time,
            transaction_id
        ) AS prev_time
    FROM transactions
),
s AS (
    SELECT
        *,
        SUM(CASE
            WHEN prev_time IS NULL OR transaction_time - prev_time > INTERVAL '30 minutes'
            THEN 1
            ELSE 0
        END) OVER (
            PARTITION BY account_id
            ORDER BY transaction_time,
            transaction_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS session_id
    FROM l
)
SELECT
    account_id,
    session_id,
    MIN(transaction_time) AS session_start,
    MAX(transaction_time) AS session_end,
    EXTRACT(EPOCH FROM MAX(transaction_time) - MIN(transaction_time)) / 60 AS session_duration_min,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount,
    CASE
        WHEN COUNT(*) >= 3
        AND SUM(amount) >= 5000
        THEN 1
        ELSE 0
    END AS suspicious_flag
FROM s
GROUP BY account_id,
session_id
ORDER BY account_id,
session_id;
```

## Solution walkthrough

1. LAG retrieves the preceding transaction timestamp for each account.
2. Mark the first transaction and gaps greater than 30 minutes as new sessions; a running SUM converts these markers into sequential session IDs.
3. GROUP BY account and session collapses transactions into session-level rows. MIN and MAX give boundaries; COUNT and SUM determine the suspicious flag.

## Interview notes

Use GROUP BY to collapse transaction rows; LAST_VALUE defaults to a running frame.

[Back to contents](../README.md)
