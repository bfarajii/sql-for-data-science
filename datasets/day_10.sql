CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',10000),
(2,'A','2026-01-01 11:00',5000),
(3,'A','2026-01-01 15:00',4000),
(4,'A','2026-01-02 12:00',1000);
ALTER TABLE transactions ADD COLUMN transaction_type text;
UPDATE transactions SET transaction_type=CASE WHEN transaction_id=1 THEN 'deposit' ELSE 'withdrawal' END;
