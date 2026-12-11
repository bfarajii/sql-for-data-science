CREATE TEMP TABLE transactions (transaction_id int, account_id text, amount numeric, is_fraud int);
INSERT INTO transactions VALUES
(1,'A',500,1),
(2,'B',200,0),
(3,'C',800,1),
(4,'D',300,1),
(5,'E',100,0);
ALTER TABLE transactions ADD COLUMN transaction_date date DEFAULT '2026-01-01';
ALTER TABLE transactions ADD COLUMN risk_score numeric;
UPDATE transactions SET risk_score=1-transaction_id*0.1;
