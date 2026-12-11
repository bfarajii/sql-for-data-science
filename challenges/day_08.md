# Day 08 — Shared devices

## Problem

Fraud rings may reuse devices across multiple accounts. A single shared device can be coincidental, but repeated overlap can provide a useful investigation signal.

**Your task.** Return each unordered pair of distinct accounts sharing at least two distinct devices. Repeated observations of the same account-device combination must not inflate the count. Sort by shared count descending and account IDs ascending.

## Sample data

```sql
CREATE TEMP TABLE devices(account_id text,device_id text);
INSERT INTO devices VALUES
('A','x'),
('A','x'),
('A','y'),
('B','x'),
('B','y'),
('C','x');
```

## Expected results

A, B: two shared devices.

## Solution

```sql
WITH d AS (
    SELECT
        DISTINCT account_id,
        device_id
    FROM devices
)
SELECT
    a.account_id AS account_a,
    b.account_id AS account_b,
    COUNT(*) AS shared_count
FROM d a
JOIN d b
ON a.device_id = b.device_id
AND a.account_id < b.account_id
GROUP BY 1,
2
HAVING COUNT(*) >= 2
ORDER BY shared_count DESC,
account_a,
account_b;
```

## Solution walkthrough

1. The CTE removes duplicate account-device combinations so repeated device usage cannot inflate shared counts.
2. Self-join on device ID pairs accounts using the same device. The strict account ordering removes self-pairs and mirrored pairs.
3. Group by the account pair and count shared devices; HAVING retains pairs sharing at least two.

## Interview notes

Deduplicate first; account ordering eliminates self-pairs and mirrored pairs.

[Back to contents](../README.md)
