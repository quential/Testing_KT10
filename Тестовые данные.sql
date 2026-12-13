-- Временные таблицы. Запускайте этот файл и Запросы.sql в одном сеансе psql.
-- Даты вычисляются относительно CURRENT_DATE. Будущая дата проверяет верхнюю границу месяца.
CREATE TEMP TABLE customers (
    customer_id integer PRIMARY KEY,
    full_name text NOT NULL
);

CREATE TEMP TABLE categories (
    category_id integer PRIMARY KEY,
    category_name text NOT NULL UNIQUE
);

CREATE TEMP TABLE products (
    product_id integer PRIMARY KEY,
    product_name text NOT NULL,
    category_id integer NOT NULL REFERENCES categories (category_id),
    price numeric(12, 2) NOT NULL CHECK (price >= 0)
);

CREATE TEMP TABLE orders (
    order_id integer PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers (customer_id),
    order_date date NOT NULL,
    total_amount numeric(12, 2) NOT NULL CHECK (total_amount >= 0)
);

CREATE TEMP TABLE order_items (
    order_id integer REFERENCES orders (order_id),
    product_id integer REFERENCES products (product_id),
    quantity integer NOT NULL CHECK (quantity > 0),
    unit_price numeric(12, 2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customers VALUES
    (1, 'Анна'), (2, 'Борис'), (3, 'Вера'), (4, 'Глеб'), (5, 'Дарья'),
    (6, 'Егор'), (7, 'Жанна'), (8, 'Ирина'), (9, 'Алёна');

INSERT INTO categories VALUES
    (1, 'Электроника'), (2, 'Канцтовары'), (3, 'Посуда');

INSERT INTO products VALUES
    (1, 'Кабель', 1, 100),
    (2, 'Наушники', 1, 300),
    (3, 'Монитор', 1, 500),
    (4, 'Бумага', 2, 50),
    (5, 'Папка', 2, 250),
    (6, 'Чашка', 3, 80);

WITH bounds AS (
    SELECT date_trunc('month', CURRENT_DATE::timestamp)::date AS month_start,
           date_trunc('year', CURRENT_DATE::timestamp)::date AS year_start
)
INSERT INTO orders (order_id, customer_id, order_date, total_amount)
SELECT fixture.order_id, fixture.customer_id, fixture.order_date, fixture.total_amount
FROM bounds AS b
CROSS JOIN LATERAL (
    VALUES
        (101, 1, b.month_start, 700),
        (102, 1, b.month_start, 100),
        (103, 2, b.month_start, 600),
        (104, 3, b.month_start - 1, 150),
        (105, 4, (b.month_start + INTERVAL '1 month')::date, 2000),
        (106, 5, (b.year_start - INTERVAL '1 year')::date, 100),
        (107, 2, b.year_start - 1, 300),
        (108, 6, (b.year_start - INTERVAL '1 year')::date - 1, 50),
        (109, 8, CURRENT_DATE, 600),
        (110, 7, b.year_start, 50)
) AS fixture(order_id, customer_id, order_date, total_amount);

INSERT INTO order_items VALUES
    (101, 1, 2, 100),
    (101, 3, 1, 500),
    (102, 4, 2, 50),
    (103, 2, 2, 300),
    (104, 4, 3, 50),
    (105, 3, 4, 500),
    (106, 1, 1, 100),
    (107, 2, 1, 300),
    (108, 4, 1, 50),
    (109, 4, 12, 50),
    (110, 4, 1, 50);
