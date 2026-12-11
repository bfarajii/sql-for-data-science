CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',100),
(2,'A','2026-01-01 09:10',200),
(3,'A','2026-01-01 09:30',300);
