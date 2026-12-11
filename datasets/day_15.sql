CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-01 09:00',1000),
(2,'A','2026-01-01 09:15',2000),
(3,'A','2026-01-01 09:40',3000),
(4,'A','2026-01-01 11:00',500),
(5,'A','2026-01-01 11:20',1500),
(6,'A','2026-01-01 14:00',4000);
