-- Data quality audit template (PostgreSQL dialect).
-- Adapt names for your dataset; for ClickHouse/BigQuery/DuckDB swap
-- percentile_cont / FILTER / date_trunc with the dialect equivalents.
-- Example dataset: analytics.orders (grain: one row per order_id),
--                  analytics.customers (grain: one row per customer_id).

-- 1. Volume and time coverage (watch for a partial current day/month).
SELECT count(*)                                   AS row_count,
       min(created_at)                            AS first_ts,
       max(created_at)                            AS last_ts,
       count(DISTINCT date_trunc('day', created_at)) AS distinct_days
FROM analytics.orders;

-- 2. Primary-key uniqueness (must return zero rows).
SELECT order_id, count(*) AS dup_count
FROM analytics.orders
GROUP BY order_id
HAVING count(*) > 1
ORDER BY dup_count DESC
LIMIT 20;

-- 3. Null rates per critical column.
SELECT round(count(*) FILTER (WHERE customer_id IS NULL)::numeric / NULLIF(count(*), 0), 4) AS customer_id_null_rate,
       round(count(*) FILTER (WHERE amount IS NULL)::numeric      / NULLIF(count(*), 0), 4) AS amount_null_rate,
       round(count(*) FILTER (WHERE created_at IS NULL)::numeric  / NULLIF(count(*), 0), 4) AS created_at_null_rate
FROM analytics.orders;

-- 4. Distribution and anomalies of a measure.
SELECT min(amount)                                            AS min_amount,
       percentile_cont(0.5)  WITHIN GROUP (ORDER BY amount)  AS p50,
       percentile_cont(0.9)  WITHIN GROUP (ORDER BY amount)  AS p90,
       percentile_cont(0.99) WITHIN GROUP (ORDER BY amount)  AS p99,
       max(amount)                                            AS max_amount,
       count(*) FILTER (WHERE amount <= 0)                    AS non_positive_rows
FROM analytics.orders;

-- 5. Join fan-out guard: a many-to-one join must not change the row count.
SELECT (SELECT count(*) FROM analytics.orders) AS base_rows,
       (SELECT count(*)
          FROM analytics.orders o
          LEFT JOIN analytics.customers c ON c.customer_id = o.customer_id) AS joined_rows;

-- 6. Orphaned foreign keys.
SELECT count(*) AS orphan_orders
FROM analytics.orders o
LEFT JOIN analytics.customers c ON c.customer_id = o.customer_id
WHERE o.customer_id IS NOT NULL
  AND c.customer_id IS NULL;

-- 7. Freshness lag.
SELECT now() - max(created_at) AS freshness_lag
FROM analytics.orders;

-- 8. Daily volume vs trailing 7-day average (flag drops/spikes > 40%).
WITH daily AS (
    SELECT date_trunc('day', created_at)::date AS day,
           count(*)                            AS orders
    FROM analytics.orders
    WHERE created_at >= now() - interval '60 days'
    GROUP BY 1
), scored AS (
    SELECT day,
           orders,
           avg(orders) OVER (ORDER BY day ROWS BETWEEN 7 PRECEDING AND 1 PRECEDING) AS trailing_avg
    FROM daily
)
SELECT day,
       orders,
       round(trailing_avg, 1)                                   AS trailing_avg,
       round((orders - trailing_avg) / NULLIF(trailing_avg, 0), 3) AS deviation
FROM scored
WHERE abs((orders - trailing_avg) / NULLIF(trailing_avg, 0)) > 0.4
ORDER BY day DESC;
