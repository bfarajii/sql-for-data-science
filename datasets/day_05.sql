CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',100);
INSERT INTO transactions VALUES
(2,'A','2026-02-01',150),
(3,'A','2026-04-01',300);
