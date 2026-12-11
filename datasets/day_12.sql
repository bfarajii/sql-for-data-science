CREATE TEMP TABLE transactions (transaction_id int, account_id text, transaction_time timestamp, amount numeric);
INSERT INTO transactions VALUES
(1,'A','2026-01-05 10:00',1000),
(2,'A','2026-01-15 12:00',5000),
(3,'B','2026-01-08 09:00',2000);
CREATE TEMP TABLE risk_history(risk_id int,account_id text,score_time timestamp,risk_score numeric);
INSERT INTO risk_history VALUES
(1,'A','2026-01-01',0.2),
(2,'A','2026-01-10',0.8),
(3,'B','2026-01-10',0.9);
