SET TIME ZONE 'UTC';
-- Завдання 1.1

WITH cte AS (SELECT 
					AVG(total_amount) AS avg_amount
					FROM shop.orders
					WHERE country_code = 'PL'
					AND (created_at >= '2025-12-01'  AND  created_at < '2026-01-01'))

SELECT order_id, 

created_at,
total_amount,
(SELECT ROUND(avg_amount,2) FROM cte) AS avg_amount

FROM shop.orders
WHERE country_code = 'PL'
AND (created_at >= '2025-12-01'  AND  created_at < '2026-01-01')
AND total_amount / (SELECT avg_amount FROM cte)	> 5

ORDER BY total_amount DESC, order_id;

-- Завдання 1.2
WITH 
cte AS (
SELECT country_code, 
customer_id,
COUNT(order_id) AS cnt_orders
FROM shop.orders
WHERE created_at >= '2025-01-01'  AND  created_at < '2026-01-01'
GROUP BY 1,2)

SELECT country_code, 
COUNT(customer_id) AS customers_cnt,
COUNT(CASE WHEN cnt_orders >=2 THEN customer_id END) AS repeat_customers_cnt,
ROUND(AVG(cnt_orders), 2) AS avg_orders
FROM cte
GROUP BY country_code
ORDER BY country_code;

-- Завдання 1.3
WITH 
o AS (
	SELECT 
	DISTINCT customer_id
	FROM shop.orders
	WHERE created_at >= '2025-11-01'  AND  created_at < '2025-12-01'
	AND country_code IN ('UA')
	AND status = 'returned_to_sender'
	)

SELECT c.customer_id, c.first_name, c.last_name, c.phone

FROM shop.customers c
JOIN o ON c.customer_id = o.customer_id
ORDER BY c.customer_id;

-- Завдання 1.4
WITH cte AS (
	SELECT category_id, AVG(weight_kg) category_avg_weight
	FROM shop.products
	WHERE category_id in (8,9)
	GROUP BY category_id
	)

SELECT p.product_id, p.sku, p.name, p.category_id,  p.weight_kg, ROUND(ct.category_avg_weight,3) AS category_avg_weight
FROM shop.products AS p
JOIN cte AS ct on ct.category_id = p.category_id
WHERE p.category_id in (8,9)
AND p.weight_kg > ct.category_avg_weight
ORDER BY p.category_id, p.weight_kg DESC, p.product_id;

-- Завдання 1.5
SELECT pp.point_id, pp.point_type, pp.number, pp.address
FROM shop.pickup_points AS pp
WHERE pp.city_id = (SELECT ci.city_id FROM shop.cities AS ci WHERE ci.name = 'Ужгород')
AND NOT EXISTS 
		(SELECT 1 FROM shop.orders AS o WHERE o.pickup_point_id = pp.point_id 
		AND o.created_at >= '2025-12-01'  AND  o.created_at < '2026-01-01')
ORDER BY pp.point_id;


-- Завдання 1.6
WITH CTE AS 
(SELECT SUM(o2.total_amount)/COUNT(DISTINCT o2.created_at::date) AS avg_daily_amount
        FROM shop.orders AS o2
        WHERE o2.created_at >= '2025-12-01'  AND  o2.created_at < '2026-01-01'
        AND o2.status <> 'cancelled'
        AND o2.country_code = 'PL')
SELECT 
created_at::date AS order_date, 
COUNT(order_id) AS orders_cnt, 
SUM(total_amount) AS amount,
ROUND((SELECT avg_daily_amount
        FROM CTE),2) AS avg_daily_amount
FROM shop.orders AS o
WHERE created_at >= '2025-12-01'  AND  created_at < '2026-01-01'
AND status <> 'cancelled'
AND country_code = 'PL'
GROUP BY order_date
HAVING SUM(total_amount) > (SELECT avg_daily_amount FROM CTE)
ORDER BY order_date;

-- Завдання 1.7
WITH RECURSIVE tree AS (
    SELECT c.category_id, c.category_id AS section_id, c.name AS section_name
    FROM shop.categories AS c
    INNER JOIN shop.categories AS root ON root.category_id = c.parent_id
    WHERE root.parent_id IS NULL

    UNION ALL
    SELECT ch.category_id, t.section_id, t.section_name
    FROM shop.categories AS ch
    INNER JOIN tree AS t ON ch.parent_id = t.category_id
)

SELECT t.section_id, t.section_name, COUNT(p.product_id) AS products_cnt
FROM tree AS t
LEFT JOIN shop.products AS p
ON p.category_id = t.category_id
GROUP BY t.section_id, t.section_name
ORDER BY products_cnt DESC, t.section_id;