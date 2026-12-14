-- Завдання 1
EXPLAIN ANALYZE
SELECT 
event_id, event_type, event_time, product_id
FROM public.site_events
WHERE user_id = 1234
ORDER BY event_time;

-- Seq Scan (Parallel Seq Scan): так

CREATE INDEX site_events_user_id_idx ON public.site_events (user_id);
EXPLAIN ANALYZE
SELECT 
event_id, event_type, event_time, product_id
FROM public.site_events
WHERE user_id = 1234
ORDER BY event_time;

-- Seq Scan (Parallel Seq Scan): ні

-- Завдання 2
EXPLAIN ANALYZE
SELECT 
event_id, user_id, event_time
FROM public.site_events
WHERE event_type = 'payment_failed'
ORDER BY event_time DESC
LIMIT 30;

-- Sort: так

CREATE INDEX site_events_type_time_idx ON public.site_events (event_type, event_time);

EXPLAIN ANALYZE
SELECT 
event_id, user_id, event_time
FROM public.site_events
WHERE event_type = 'payment_failed'
ORDER BY event_time DESC
LIMIT 30;

-- Sort: ні

-- Завдання 3
CREATE INDEX site_events_event_time_idx ON public.site_events (event_time);

EXPLAIN ANALYZE
SELECT 
event_id, user_id, event_type, event_time
FROM public.site_events
WHERE date(event_time) = '2025-11-28';

-- Filter

EXPLAIN ANALYZE
SELECT 
event_id, user_id, event_type, event_time
FROM public.site_events
WHERE event_time >= '2025-11-28' and event_time < '2025-11-29';

-- Index Cond

-- Завдання 4
CREATE INDEX site_events_event_time_brin ON public.site_events USING brin (event_time);

SELECT
pg_size_pretty(pg_relation_size('public.site_events_event_time_idx')) AS btree_size,
pg_size_pretty(pg_relation_size('public.site_events_event_time_brin'))  AS brin_size;

-- BRIN (24 kB) менший за B-tree (11 MB)

-- Завдання 5
EXPLAIN ANALYZE
SELECT 
event_id, user_id, event_type, event_time
FROM public.site_events
WHERE properties @> '{"campaign": "black_friday"}';

-- Seq Scan: так 

CREATE INDEX site_events_properties_idx ON public.site_events USING gin (properties);

EXPLAIN ANALYZE
SELECT 
event_id, user_id, event_type, event_time
FROM public.site_events
WHERE properties @> '{"campaign": "black_friday"}';

-- Seq Scan: ні 

