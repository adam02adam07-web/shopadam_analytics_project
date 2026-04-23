SELECT * FROM clients WHERE age > 50;
SELECT * FROM loans WHERE status = 'Active';
SELECT * FROM clients WHERE occupation = 'IT' AND income > 150000;
SELECT * FROM payments WHERE is_late = TRUE;
SELECT * FROM loans WHERE loan_amount BETWEEN 1000000 AND 2000000;


SELECT occupation, AVG(income) FROM clients GROUP BY occupation;
SELECT status, COUNT(*) FROM loans GROUP BY status;
SELECT age, MAX(loan_amount) FROM clients JOIN loans USING(client_id) GROUP BY age;
SELECT SUM(loan_amount) FROM loans;
SELECT occupation, AVG(credit_score) FROM clients GROUP BY occupation HAVING AVG(credit_score) > 600;

SELECT c.full_name, l.loan_amount FROM clients c JOIN loans l ON c.client_id = l.client_id;
SELECT c.full_name, p.amount_paid, p.payment_date FROM clients c JOIN loans l ON c.client_id = l.client_id JOIN payments p ON l.loan_id = p.loan_id WHERE c.client_id = 10;
SELECT c.full_name, l.loan_amount FROM clients c JOIN loans l USING(client_id) ORDER BY l.loan_amount DESC LIMIT 10;
SELECT p.* FROM payments p JOIN loans l USING(loan_id) WHERE l.status = 'Default';
SELECT c.occupation, AVG(l.interest_rate) FROM clients c JOIN loans l USING(client_id) GROUP BY c.occupation;
SELECT c.full_name, COUNT(l.loan_id) FROM clients c JOIN loans l USING(client_id) GROUP BY c.full_name HAVING COUNT(l.loan_id) > 2;
SELECT loan_id, SUM(amount_paid) FROM payments GROUP BY loan_id;
SELECT DISTINCT c.full_name FROM clients c JOIN loans l USING(client_id) JOIN payments p USING(loan_id) WHERE p.is_late = TRUE;
SELECT c.occupation, COUNT(*) FROM clients c JOIN loans l USING(client_id) WHERE l.status = 'Default' GROUP BY c.occupation;
SELECT c.full_name, (l.loan_amount / c.income) as debt_load FROM clients c JOIN loans l USING(client_id);


SELECT full_name, occupation, income, RANK() OVER(PARTITION BY occupation ORDER BY income DESC) FROM clients;
SELECT loan_date, loan_amount, SUM(loan_amount) OVER(ORDER BY loan_date) as running_total FROM loans;
SELECT full_name, occupation, loan_amount, AVG(loan_amount) OVER(PARTITION BY occupation) as sector_avg FROM clients JOIN loans USING(client_id);
SELECT loan_id, amount_paid, amount_paid - LAG(amount_paid) OVER(PARTITION BY loan_id ORDER BY payment_date) as diff FROM payments;
SELECT * FROM (SELECT status, loan_amount, ROW_NUMBER() OVER(PARTITION BY status ORDER BY loan_amount DESC) as rn FROM loans) t WHERE rn <= 3;


SELECT full_name FROM clients WHERE income > (SELECT AVG(income) FROM clients);
WITH JobDebt AS (SELECT occupation, loan_amount FROM clients JOIN loans USING(client_id)) SELECT occupation, SUM(loan_amount) FROM JobDebt GROUP BY occupation;
SELECT * FROM loans WHERE loan_id NOT IN (SELECT loan_id FROM payments);
SELECT full_name FROM clients c JOIN loans l USING(client_id) WHERE l.loan_amount > (c.income * 12);
WITH LateCounts AS (SELECT loan_id, COUNT(*) as total, SUM(CASE WHEN is_late THEN 1 ELSE 0 END) as late FROM payments GROUP BY loan_id) SELECT loan_id, (late::float / total * 100) as late_percent FROM LateCounts;