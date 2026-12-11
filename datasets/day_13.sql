CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',1000),
(2,'A','2026-01-02 09:00',1200),
(3,'A','2026-01-03 09:00',800),
(4,'A','2026-01-04 09:00',5000),
(5,'A','2026-01-05 09:00',1500);
