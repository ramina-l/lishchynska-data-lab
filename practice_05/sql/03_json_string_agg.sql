SET TIME ZONE 'UTC';

-- Завдання 3.1
SELECT 
product_id, name, COALESCE(attributes ->> 'chip',attributes ->> 'cpu') AS processor,
(attributes ->> 'ram_gb')::int AS ram_gb, 
(attributes ->> 'storage_gb')::int AS storage_gb, 
(attributes ->> 'screen_in')::numeric AS screen_in
FROM shop.products
WHERE category_id = 8
ORDER BY ram_gb DESC,
storage_gb DESC,
product_id;

-- Завдання 3.2
SELECT 
product_id, name, 
attributes ->> 'chip' AS chip,
(attributes ->> 'screen_in')::numeric AS screen_in,
(attributes ->> 'storage_gb')::int AS storage_gb
FROM shop.products
WHERE category_id = 9
AND (attributes ->> 'screen_in')::numeric >= 11
AND (attributes ->> 'storage_gb')::int >= 256
ORDER BY screen_in DESC,
storage_gb DESC,
product_id;

-- Завдання 3.3
SELECT 
product_id, name, 
attributes ->> 'color' AS color
FROM shop.products
WHERE category_id = 4
AND (attributes @> '{"lte": true}'
OR attributes @> '{"cellular": true}')
ORDER BY product_id;

-- Завдання 3.4
SELECT p.product_id, 
		jsonb_build_object('sku', p.sku, 'name', p.name,  'brand', b.name,
		'storage_gb', (p.attributes -> 'storage_gb'), 
		'read_mbps', (p.attributes -> 'read_mbps'),
		'interface', (p.attributes -> 'interface') 
		) AS card
FROM shop.products p
JOIN shop.brands b
ON b.brand_id = p.brand_id
WHERE p.category_id = 22

ORDER BY p.product_id;

-- Завдання 3.5
SELECT o.order_id, 
COUNT(oi.product_id) AS items_cnt,
string_agg(p.name, '; ' ORDER BY p.sku) AS products

FROM shop.orders o
LEFT JOIN shop.order_items AS oi
ON oi.order_id = o.order_id
LEFT JOIN shop.products p
ON oi.product_id = p.product_id
WHERE o.country_code = 'PL'
AND o.created_at::date = '2025-12-24'  
GROUP BY o.order_id
ORDER BY o.order_id;

-- Завдання 3.6
SELECT 
b.brand_id, b.name AS brand_name,
COUNT(p.product_id) AS products_cnt,
string_agg(DISTINCT c.name, ', ' ORDER BY c.name) AS categories
FROM shop.brands AS b

INNER JOIN shop.products AS p
ON b.brand_id = p.brand_id
LEFT JOIN shop.categories AS c
ON c.category_id = p.category_id

GROUP BY b.brand_id, b.name
ORDER BY b.brand_id;