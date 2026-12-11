CREATE TEMP TABLE transactions (transaction_id int, account_id text, amount numeric, is_fraud int);
INSERT INTO transactions VALUES
(1,'A',100,1),
(2,'A',200,0),
(3,'A',300,1),
(4,'B',500,1);
