---
name: bi-data-analytics
description: >-
  Design BI dashboards, analytical SQL queries, data warehouses (Star schema,
  PostgreSQL, ClickHouse, DuckDB, BigQuery), Python data pipelines (Polars,
  Pandas), KPI definitions, A/B test evaluations, and executive reports.
  Activate whenever analyzing datasets, writing analytical SQL, or building BI views.
---

# BI, Data Analytics & Data Engineering Workflow

## 1. Data Understanding & Quality Audit First

Before computing any metric or chart, profile the source data:
1. **Define the Grain:** State explicitly what 1 row represents (e.g., *one order line item per `order_id + sku_id`*, *one daily active user snapshot*).
2. **Sanity & Integrity Checks:**
   - Row count, date range coverage (watch for partial current day/month!), and timezone alignment (UTC vs local `Asia/Tashkent`).
   - Primary-key uniqueness (prevent silent fan-out duplicates on `JOIN`s!).
   - Null/missing rates, negative/zero anomalies, currency/unit consistency, and outlier distribution (`min`, `p50`, `p90`, `p99`, `max`).

## 2. Analytical SQL & Warehouse Architecture

- **Dimensional Modeling:** Structure marts cleanly into **Fact tables** (immutable events/transactions with additive measures) and **Dimension tables** (attributes, SCD Type 1/2 history) with clear surrogate/natural keys.
- **Readable, Performant SQL:**
  - Use named CTEs (`WITH base AS (...), aggregated AS (...)`) instead of deeply nested subqueries; never `SELECT *` in production queries.
  - Guard division with `NULLIF(denominator, 0)` and explicit `COALESCE`.
  - Push filters (`WHERE` on partition/index columns) before joins/aggregations; avoid wrapping indexed columns in functions (`WHERE created_at >= ...` instead of `WHERE DATE(created_at) = ...`).
  - Inspect `EXPLAIN (ANALYZE, BUFFERS)` on heavy queries.
- **Python Analytics Stack:** Prefer vectorized **DuckDB / Polars / Pandas** operations over Python `for`-loops across rows; use Parquet/Arrow for intermediate storage.

## 3. Metric Rigor & Statistical Honesty

- Pair averages with **medians (`p50`) and percentiles (`p90`/`p95`)** whenever distributions are skewed (revenue, latency, session duration).
- Distinguish correlation from causation; for A/B tests and experiments, check sample size / statistical power, sample ratio mismatch (SRM), confidence intervals, and seasonality.
- Reconcile bottom-up breakdowns against top-line totals so numbers match 100% across every table and chart.

## 4. Executive BI Dashboard Craft

- **Top-to-Bottom Information Hierarchy:**
  1. **Context Bar:** Date range picker, segment filters, data freshness timestamp, and active filter pills.
  2. **Headline KPI Strip (3–5 metrics max):** Formatted value (`tabular-nums`), `%` / absolute delta vs comparison period, directional semantic badge, and trend sparkline.
  3. **Diagnostic Trends & Breakdowns:** Time-series lines, ranked horizontal bars, cohort retention heatmaps, or variance waterfalls (zero 3D charts, zero pie charts with >4 slices, bar baselines always at `0`).
  4. **Drill-Down Table & Export:** Sortable/searchable detail table with pagination and clean CSV/Excel export.

## References

- [data-quality-checks.sql](references/data-quality-checks.sql) — volume, PK uniqueness, null rates, distribution, join fan-out, orphans, freshness, and daily anomaly checks.
