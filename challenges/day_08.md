# Day 08 — Shared devices

## Problem

Find unique account pairs sharing at least two distinct devices.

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
WITH d AS (SELECT DISTINCT account_id,device_id FROM devices)
SELECT a.account_id AS account_a,b.account_id AS account_b,
 COUNT(*) AS shared_count FROM d a JOIN d b
 ON a.device_id=b.device_id AND a.account_id<b.account_id
GROUP BY 1,2 HAVING COUNT(*)>=2
ORDER BY shared_count DESC,account_a,account_b;
```

## Interview notes

Deduplicate first; account ordering eliminates self-pairs and mirrored pairs.

[Back to contents](../README.md)
