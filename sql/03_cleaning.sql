-- ============================================================================
-- 03_cleaning.sql — clean & enrich the raw Olist tables
-- ============================================================================
-- Run ONCE after a fresh load (01_schema + 02_load, or `python -m src.build_db`).
-- Every decision is commented so it can be defended in an interview.
--
-- Cross-engine: runs on both PostgreSQL 14+ and DuckDB. It avoids dialect-only
-- syntax (no CREATE OR REPLACE TABLE, no engine-specific date functions).
--
-- What this does:
--   1. Build a deduplicated geolocation lookup (one row per zip prefix).
--   2. Build a deduplicated reviews table (one review per order).
--   3. Add convenience views with corrected/English names and delivery times.
-- The raw tables are left intact; cleaned outputs are new tables/views so the
-- pipeline stays reproducible and auditable.
--
-- Note: the source CSV misspells two product columns ("lenght"). We surface
-- corrected names through the products_enriched view (step 3) instead of
-- ALTER-renaming the raw table, because DuckDB forbids altering a table that
-- other tables reference via a foreign key. Keeping it in a view is portable
-- and lets the cleaning script run idempotently.
-- ============================================================================


-- 1. ------------------------------------------------------------------------
-- Geolocation has many rows per zip prefix (one per captured coordinate).
-- Collapse to one representative row per prefix so it can be joined cleanly.
-- State is effectively constant within a prefix; we average the coordinates.
DROP TABLE IF EXISTS geolocation_clean;
CREATE TABLE geolocation_clean AS
SELECT geolocation_zip_code_prefix          AS zip_code_prefix,
       AVG(geolocation_lat)                 AS lat,
       AVG(geolocation_lng)                 AS lng,
       MIN(geolocation_state)               AS state
FROM geolocation
GROUP BY geolocation_zip_code_prefix;


-- 2. ------------------------------------------------------------------------
-- review_id is not unique and some orders carry more than one review.
-- Keep the most recent review per order (latest answer, then latest creation).
DROP TABLE IF EXISTS order_reviews_clean;
CREATE TABLE order_reviews_clean AS
WITH ranked AS (
    SELECT review_id,
           order_id,
           review_score,
           review_comment_title,
           review_comment_message,
           review_creation_date,
           review_answer_timestamp,
           ROW_NUMBER() OVER (
               PARTITION BY order_id
               ORDER BY review_answer_timestamp DESC NULLS LAST,
                        review_creation_date    DESC NULLS LAST
           ) AS rn
    FROM order_reviews
)
SELECT review_id,
       order_id,
       review_score,
       review_comment_title,
       review_comment_message,
       review_creation_date,
       review_answer_timestamp
FROM ranked
WHERE rn = 1;


-- 3. ------------------------------------------------------------------------
-- Convenience views used by 04_analysis.sql.

-- Products with a human-readable English category (falls back to the
-- Portuguese name, then 'unknown' when the category is missing).
DROP VIEW IF EXISTS products_enriched;
CREATE VIEW products_enriched AS
SELECT p.product_id,
       COALESCE(t.product_category_name_english,
                p.product_category_name,
                'unknown')                  AS category,
       p.product_category_name              AS category_pt,
       p.product_name_lenght                AS product_name_length,        -- corrected name
       p.product_description_lenght         AS product_description_length, -- corrected name
       p.product_weight_g,
       p.product_photos_qty
FROM products p
LEFT JOIN product_category_name_translation t
       ON t.product_category_name = p.product_category_name;

-- Orders with derived delivery metrics (in whole days). NULL when an order
-- was never delivered. Casting to DATE keeps the day math identical on both
-- PostgreSQL and DuckDB.
DROP VIEW IF EXISTS orders_enriched;
CREATE VIEW orders_enriched AS
SELECT o.order_id,
       o.customer_id,
       o.order_status,
       o.order_purchase_timestamp,
       o.order_delivered_customer_date,
       o.order_estimated_delivery_date,
       CAST(o.order_delivered_customer_date AS DATE)
           - CAST(o.order_purchase_timestamp AS DATE)        AS delivery_days,
       CAST(o.order_estimated_delivery_date AS DATE)
           - CAST(o.order_delivered_customer_date AS DATE)   AS days_early_vs_estimate
FROM orders o;
