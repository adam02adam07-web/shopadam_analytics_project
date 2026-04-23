-- Таблица клиентов
CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    full_name VARCHAR(255),
    age INTEGER,
    income NUMERIC(12, 2),
    occupation VARCHAR(100),
    credit_score INTEGER
);

-- Таблица кредитов
CREATE TABLE loans (
    loan_id SERIAL PRIMARY KEY,
    client_id INTEGER REFERENCES clients(client_id),
    loan_amount NUMERIC(15, 2),
    interest_rate NUMERIC(5, 2),
    loan_date DATE,
    status VARCHAR(20) -- 'Active', 'Closed', 'Default'
);

-- Таблица платежей
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    loan_id INTEGER REFERENCES loans(loan_id),
    payment_date DATE,
    amount_paid NUMERIC(15, 2),
    is_late BOOLEAN
);

DO $$
DECLARE
    i INT;
    v_client_id INT;
    v_loan_id INT;
    v_loan_amount NUMERIC;
    v_random_income NUMERIC;
BEGIN
    -- 1. ГЕНЕРИРУЕМ 500 КЛИЕНТОВ
    FOR i IN 1..500 LOOP
        v_random_income := floor(random() * (250000 - 35000) + 35000);
        INSERT INTO clients (full_name, age, income, occupation, credit_score)
        VALUES (
            'Клиент №' || i,
            floor(random() * (65 - 21) + 21)::int,
            v_random_income,
            (ARRAY['IT', 'Медицина', 'Стройка', 'Ритейл', 'Госслужба'])[floor(random() * 5 + 1)],
            floor(random() * (850 - 300) + 300)::int
        );
    END LOOP;

    -- 2. ГЕНЕРИРУЕМ 1000 КРЕДИТОВ
    FOR i IN 1..1000 LOOP
        v_client_id := floor(random() * 499 + 1)::int;
        v_loan_amount := floor(random() * (1500000 - 50000) + 50000);
        
        INSERT INTO loans (client_id, loan_amount, interest_rate, loan_date, status)
        VALUES (
            v_client_id,
            v_loan_amount,
            round((random() * (28 - 10) + 10)::numeric, 1),
            timestamp '2022-01-01' + random() * (timestamp '2024-04-01' - timestamp '2022-01-01'),
            (ARRAY['Active', 'Closed', 'Default'])[floor(random() * 3 + 1)]
        );
    END LOOP;

    -- 3. ГЕНЕРИРУЕМ 2000 ПЛАТЕЖЕЙ
    FOR i IN 1..2000 LOOP
        v_loan_id := floor(random() * 999 + 1)::int;
        
        INSERT INTO payments (loan_id, payment_date, amount_paid, is_late)
        VALUES (
            v_loan_id,
            timestamp '2023-01-01' + random() * (timestamp '2024-04-20' - timestamp '2023-01-01'),
            floor(random() * (50000 - 5000) + 5000),
            (random() > 0.85) -- 15% шанс просрочки
        );
    END LOOP;

    RAISE NOTICE 'Данные успешно сгенерированы: 500 клиентов, 1000 кредитов, 2000 платежей';
END $$;