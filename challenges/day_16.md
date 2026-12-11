# Day 16 — Model evaluation with delayed labels

## Problem

As of April 1, 2026, evaluate transactions at least 30 days old with labels available by that date. Report monthly coverage, confusion matrix, precision, recall, F1 and dollar recall at threshold 0.7.

## Sample data

```sql
CREATE TEMP TABLE transactions(transaction_id int,transaction_date date,amount numeric,risk_score numeric);
INSERT INTO transactions VALUES
(1,'2026-01-05',1000,.9),
(2,'2026-01-10',2000,.8),
(3,'2026-01-15',3000,.3),
(4,'2026-01-20',4000,.2),
(5,'2026-01-25',5000,.95),
(6,'2026-02-05',2000,.85),
(7,'2026-02-10',3000,.75),
(8,'2026-02-15',4000,.4),
(9,'2026-02-20',1000,.1),
(10,'2026-02-25',6000,.9),
(11,'2026-03-15',5000,.95),
(12,'2026-03-20',2000,.2);
CREATE TEMP TABLE fraud_labels(transaction_id int,is_fraud int,label_date date);
INSERT INTO fraud_labels VALUES
(1,1,'2026-01-20'),
(2,0,'2026-01-25'),
(3,1,'2026-02-10'),
(4,0,'2026-02-15'),
(5,1,'2026-04-05'),
(6,1,'2026-02-20'),
(7,1,'2026-03-10'),
(8,1,'2026-03-15'),
(9,0,'2026-03-20'),
(11,1,'2026-03-25'),
(12,0,'2026-03-28');
```

## Expected results

January: mature 5, evaluated 4, coverage 80%, TP/FP/TN/FN 1/1/1/1, precision 50%, recall 50%, F1 .50, dollar recall 25%. February: 5,4,80%, 2/0/1/1, 100%,66.67%, .80,55.56%.

## Solution

```sql
WITH a AS (
 SELECT DATE_TRUNC('month',t.transaction_date) AS transaction_month,
 COUNT(*) AS mature_count,COUNT(l.is_fraud) AS evaluated_count,
 COUNT(*) FILTER (WHERE is_fraud=1 AND risk_score>=0.7) AS tp,
 COUNT(*) FILTER (WHERE is_fraud=0 AND risk_score>=0.7) AS fp,
 COUNT(*) FILTER (WHERE is_fraud=0 AND risk_score<0.7) AS tn,
 COUNT(*) FILTER (WHERE is_fraud=1 AND risk_score<0.7) AS fn,
 COALESCE(SUM(amount) FILTER (WHERE is_fraud=1 AND risk_score>=0.7),0) AS captured,
 SUM(amount) FILTER (WHERE is_fraud=1) AS fraud_amount
 FROM transactions t LEFT JOIN fraud_labels l ON t.transaction_id=l.transaction_id
 AND l.label_date<=DATE '2026-04-01'
 WHERE t.transaction_date<=DATE '2026-04-01'-30 GROUP BY 1
)
SELECT transaction_month,mature_count,evaluated_count,
 ROUND(100.0*evaluated_count/NULLIF(mature_count,0),2) AS label_coverage_pct,
 tp,fp,tn,fn,ROUND(100.0*tp/NULLIF(tp+fp,0),2) AS precision_pct,
 ROUND(100.0*tp/NULLIF(tp+fn,0),2) AS recall_pct,
 ROUND(2.0*tp/NULLIF(2*tp+fp+fn,0),2) AS f1_score,
 ROUND(100.0*captured/NULLIF(fraud_amount,0),2) AS dollar_recall_pct
FROM a ORDER BY transaction_month;
```

## Interview notes

Put label availability in ON, not WHERE. One label per transaction assumed. Missing labels can still cause selection bias.

[Back to contents](../README.md)
