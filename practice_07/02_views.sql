-- Завдання 1

CREATE VIEW public.events_flat AS
SELECT 
	event_id, user_id, event_type, event_time, product_id,
	properties ->> 'source' AS source
FROM public.site_events
;

SELECT
	source,
	COUNT(event_id) AS events_cnt
FROM public.events_flat
GROUP BY source
ORDER BY events_cnt DESC;


EXPLAIN
SELECT
	source,
	COUNT(event_id) AS events_cnt
FROM public.events_flat
GROUP BY source
ORDER BY events_cnt DESC;
-- База читає site_events


-- Завдання 2

CREATE VIEW public.daily_events AS
SELECT 
	event_time::date AS event_date,
	event_type,
	COUNT(event_id) AS events_cnt
FROM public.site_events
GROUP BY event_date,event_type
;

SELECT
	event_date, event_type, events_cnt
FROM public.daily_events
WHERE event_date >= '2025-11-28' AND event_date <= '2025-11-30'
ORDER BY event_date, event_type;
