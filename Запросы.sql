-- 1. Клиенты с заказами в текущем календарном месяце
WITH bounds AS (
    SELECT date_trunc('month', CURRENT_DATE::timestamp)::date AS month_start
)
SELECT c.customer_id, c.full_name, SUM(o.total_amount) AS month_total
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
CROSS JOIN bounds AS b
WHERE o.order_date >= b.month_start
  AND o.order_date < (b.month_start + INTERVAL '1 month')::date
GROUP BY c.customer_id, c.full_name
ORDER BY month_total DESC, c.customer_id;

-- 2. Продукты с ценой строго выше средней в своей категории
WITH category_prices AS (
    SELECT category_id, AVG(price) AS average_price
    FROM products
    GROUP BY category_id
)
SELECT p.product_id, p.product_name, c.category_name, p.price
FROM products AS p
JOIN category_prices AS a ON a.category_id = p.category_id
JOIN categories AS c ON c.category_id = p.category_id
WHERE p.price > a.average_price
ORDER BY p.price, p.product_id;

-- 3. Заказы, в которых есть хотя бы один продукт из категории «Электроника»
SELECT o.order_id, o.customer_id, o.order_date, o.total_amount
FROM orders AS o
WHERE EXISTS (
    SELECT 1
    FROM order_items AS oi
    JOIN products AS p ON p.product_id = oi.product_id
    JOIN categories AS c ON c.category_id = p.category_id
    WHERE oi.order_id = o.order_id
      AND c.category_name = 'Электроника'
)
ORDER BY o.order_date, o.order_id;

-- 4. Клиенты без заказов в предыдущем календарном году
WITH bounds AS (
    SELECT date_trunc('year', CURRENT_DATE::timestamp)::date AS year_start
)
SELECT c.customer_id, c.full_name
FROM customers AS c
CROSS JOIN bounds AS b
WHERE NOT EXISTS (
    SELECT 1
    FROM orders AS o
    WHERE o.customer_id = c.customer_id
      AND o.order_date >= (b.year_start - INTERVAL '1 year')::date
      AND o.order_date < b.year_start
)
ORDER BY c.full_name, c.customer_id;

-- 5. Продукты, которые ни разу не встречались в заказах
SELECT p.product_id, p.product_name
FROM products AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items AS oi
    WHERE oi.product_id = p.product_id
)
ORDER BY p.product_name, p.product_id;
