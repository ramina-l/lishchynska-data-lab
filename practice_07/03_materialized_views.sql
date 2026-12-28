-- Завдання 3

CREATE MATERIALIZED VIEW public.source_stats_mv AS
SELECT
	source,
	COUNT(event_id) AS events_cnt
FROM public.events_flat
GROUP BY source;

 
EXPLAIN ANALYZE
SELECT
	source,
	COUNT(event_id) AS events_cnt
FROM public.events_flat
GROUP BY source
ORDER BY events_cnt DESC;
-- Execution Time: 68.582 ms


EXPLAIN ANALYZE
SELECT
	source,
	events_cnt
FROM public.source_stats_mv
ORDER BY events_cnt DESC;
-- Execution Time: 0.021 ms; запит до source_stats_mv виконався швидше

-- Завдання 4

INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
VALUES (500001, 1234, 'page_view',   '2026-01-05 10:00', 15, '{"source": "tiktok", "campaign": "launch"}'),
       (500002, 1234, 'add_to_cart', '2026-01-05 10:02', 15, '{"source": "tiktok", "campaign": "launch"}'),
       (500003, 1234, 'checkout',    '2026-01-05 10:05', 15, '{"source": "tiktok", "campaign": "launch"}');

SELECT
	source,
	COUNT(event_id) AS events_cnt
FROM public.events_flat
WHERE source = 'tiktok'
GROUP BY source
ORDER BY events_cnt DESC;
-- tiktok: так

SELECT
	source,
	events_cnt
FROM public.source_stats_mv
WHERE source = 'tiktok'
ORDER BY events_cnt DESC;
-- tiktok: ні

REFRESH MATERIALIZED VIEW public.source_stats_mv;


SELECT
	source,
	events_cnt
FROM public.source_stats_mv
WHERE source = 'tiktok'
ORDER BY events_cnt DESC;
-- tiktok: так


-- Завдання 5.1

REFRESH MATERIALIZED VIEW CONCURRENTLY public.source_stats_mv;

CREATE UNIQUE INDEX source_stats_mv_key ON public.source_stats_mv (source);

-- Завдання 5.2
INSERT INTO site_events (event_id, user_id, event_type, event_time, product_id, properties)
VALUES (500004, 2001, 'page_view', '2026-01-06 18:30', 42, '{"source": "instagram", "campaign": "launch"}');

REFRESH MATERIALIZED VIEW CONCURRENTLY public.source_stats_mv;

SELECT
	source,
	events_cnt
FROM public.source_stats_mv
ORDER BY source;