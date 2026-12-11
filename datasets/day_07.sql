CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:01',100),
(2,'A','2026-01-01 09:02',100),
(3,'A','2026-01-01 09:03',100),
(4,'A','2026-01-01 09:04',100),
(5,'A','2026-01-01 09:05',100),
(6,'A','2026-01-01 09:06',100),
(7,'A','2026-01-01 09:07',100),
(8,'A','2026-01-01 09:08',100);
ALTER TABLE transactions ADD COLUMN is_fraud int;
UPDATE transactions SET is_fraud=CASE WHEN transaction_id IN (4,8) THEN 0 ELSE 1 END;
