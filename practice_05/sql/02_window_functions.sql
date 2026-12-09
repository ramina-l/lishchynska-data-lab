SET TIME ZONE 'UTC';
-- Завдання 2.1
SELECT order_id, 
created_at::date AS order_date, 
total_amount,
SUM(total_amount) OVER (PARTITION BY created_at::date) AS day_amount,
ROUND(total_amount/SUM(total_amount) OVER (PARTITION BY created_at::date)*100,2) AS share_pct

FROM shop.orders
WHERE country_code = 'PL'
AND (created_at >= '2025-12-01'  AND  created_at < '2025-12-04')
AND status <> 'cancelled'
ORDER BY order_date, share_pct DESC, order_id;

-- Завдання 2.2
SELECT country_code,
       created_at::date AS order_date,
       SUM(total_amount) AS amount,
       SUM(SUM(total_amount)) OVER (PARTITION BY country_code
                                    ORDER BY created_at::date) AS running_amount
FROM shop.orders
WHERE created_at >= '2025-12-01'
  AND created_at < '2026-01-01'
  AND status <> 'cancelled'
GROUP BY country_code, created_at::date
ORDER BY country_code, order_date;

-- Завдання 2.3
SELECT created_at::date AS order_date,
       SUM(total_amount) AS amount,
       ROUND(AVG(SUM(total_amount)) OVER (ORDER BY created_at::date  ROWS BETWEEN 6 PRECEDING AND CURRENT ROW),2) AS avg_7d
FROM shop.orders
WHERE country_code = 'PL'
	AND created_at >= '2025-12-01'
	AND created_at < '2026-01-01'
	AND status <> 'cancelled'
GROUP BY created_at::date
ORDER BY order_date;

-- Завдання 2.4
SELECT pp.product_id, pp.valid_from, pp.price,
FIRST_VALUE(pp.price) OVER (PARTITION BY pp.product_id ORDER BY pp.valid_from) AS first_price,
LAST_VALUE(pp.price) OVER (PARTITION BY pp.product_id ORDER BY pp.valid_from 
													ROWS BETWEEN UNBOUNDED PRECEDING
                                            		AND UNBOUNDED FOLLOWING) AS last_price

FROM shop.product_prices pp
INNER JOIN shop.products p
ON p.product_id = pp.product_id
WHERE p.category_id = 9
  AND pp.valid_from >= '2025-01-01'
  AND pp.valid_from < '2026-01-01'
  AND pp.price IS NOT NULL
  AND pp.country_code = 'PL'
ORDER BY pp.product_id, pp.valid_from;

-- Завдання 2.5
SELECT product_id, name, weight_kg, 
RANK() OVER (ORDER BY weight_kg) AS weight_rank, 
DENSE_RANK() OVER (ORDER BY weight_kg) AS weight_dense_rank

FROM shop.products 
WHERE category_id = 8
ORDER BY weight_kg, product_id;

-- Завдання 2.6
SELECT country_code,
       date_trunc('month', created_at)::date AS month,
       SUM(total_amount) AS amount,
       LAG(SUM(total_amount)) OVER wnd AS prev_amount,
       ROUND((SUM(total_amount)-LAG(SUM(total_amount)) OVER wnd)*100/LAG(SUM(total_amount)) OVER wnd,1) AS change_pct          
FROM shop.orders
WHERE created_at >= '2025-01-01'
  AND created_at < '2026-01-01'
  AND status <> 'cancelled'
GROUP BY country_code, date_trunc('month', created_at)::date
WINDOW wnd AS (PARTITION BY country_code ORDER BY date_trunc('month', created_at)::date)
ORDER BY country_code, month;

-- Завдання 2.7
WITH ranked AS(
    SELECT p.category_id, c.name AS category_name,
        ROW_NUMBER() OVER (PARTITION BY p.category_id ORDER BY SUM(oi.quantity) DESC, oi.product_id) AS place, 
        oi.product_id, p.name AS product_name, 
        SUM(oi.quantity) AS units_sold         
    FROM shop.order_items oi
    INNER JOIN shop.orders o
    ON o.order_id = oi.order_id
    INNER JOIN shop.products p
    ON p.product_id = oi.product_id
    INNER JOIN shop.categories c
    ON p.category_id = c.category_id
    WHERE o.country_code = 'UA'
      AND o.created_at >= '2025-12-01'
      AND o.created_at < '2026-01-01'
      AND o.status <> 'cancelled'
    GROUP BY p.category_id, c.name,
    oi.product_id, p.name 
    )
SELECT category_id, category_name, place, product_id, product_name, units_sold
FROM ranked
WHERE place <= 3
ORDER BY category_id, place;

-- Завдання 2.8
WITH ranked AS(
SELECT p.order_id, p.payment_id, p.installment_no, p.amount, p.created_at,
ROW_NUMBER() OVER (PARTITION BY p.order_id ORDER BY p.created_at DESC, p.payment_id DESC) AS place
FROM shop.payments p
WHERE p.status = 'succeeded'
AND p.payment_type = 'payment'
AND EXISTS (SELECT 1 
			FROM shop.orders AS o
			WHERE o.order_id = p.order_id
			AND o.country_code = 'PL'
			AND o.created_at >= '2025-10-01'
			AND o.created_at < '2025-11-01'
			AND o.payment_method = 'installments')
			
)
SELECT order_id, payment_id, installment_no, amount, created_at
FROM ranked
WHERE place = 1
ORDER BY order_id
;