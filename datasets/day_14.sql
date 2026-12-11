CREATE TEMP TABLE transactions (transaction_id int, account_id text, amount numeric, is_fraud int);
INSERT INTO transactions VALUES
(1,'A101',8000,1),
(2,'A101',4000,1),
(3,'A102',9000,1),
(4,'A103',5000,1),
(5,'A104',2500,1),
(6,'A105',1000,1),
(7,'A106',500,1);
