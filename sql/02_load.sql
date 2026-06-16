-- ============================================================================
-- 02_load.sql — Load the Olist CSVs into PostgreSQL
-- ============================================================================
-- Run AFTER 01_schema.sql. Uses psql's client-side \copy so the paths are
-- resolved on your machine (no superuser / server-side file access needed).
--
--   psql -d ecommerce -f sql/01_schema.sql
--   psql -d ecommerce -f sql/02_load.sql
--
-- Assumes the CSVs live in data/raw/ relative to the repo root, and that you
-- run psql from the repo root. Adjust the paths if not.
--
-- Load order respects the foreign keys (parents before children).
--
-- DuckDB users: you don't need this file — run `python -m src.build_db`
-- instead, which builds data/processed/olist.duckdb directly from the CSVs.
-- ============================================================================

\copy customers                        FROM 'data/raw/olist_customers_dataset.csv'              WITH (FORMAT csv, HEADER true);
\copy sellers                          FROM 'data/raw/olist_sellers_dataset.csv'                WITH (FORMAT csv, HEADER true);
\copy product_category_name_translation FROM 'data/raw/product_category_name_translation.csv'    WITH (FORMAT csv, HEADER true);
\copy products                         FROM 'data/raw/olist_products_dataset.csv'               WITH (FORMAT csv, HEADER true);
\copy geolocation                      FROM 'data/raw/olist_geolocation_dataset.csv'            WITH (FORMAT csv, HEADER true);
\copy orders                           FROM 'data/raw/olist_orders_dataset.csv'                 WITH (FORMAT csv, HEADER true);
\copy order_items                      FROM 'data/raw/olist_order_items_dataset.csv'            WITH (FORMAT csv, HEADER true);
\copy order_payments                   FROM 'data/raw/olist_order_payments_dataset.csv'         WITH (FORMAT csv, HEADER true);
\copy order_reviews                    FROM 'data/raw/olist_order_reviews_dataset.csv'          WITH (FORMAT csv, HEADER true);

-- Quick sanity check: row counts per table.
SELECT 'customers'      AS table, count(*) FROM customers
UNION ALL SELECT 'sellers',                 count(*) FROM sellers
UNION ALL SELECT 'products',                count(*) FROM products
UNION ALL SELECT 'category_translation',    count(*) FROM product_category_name_translation
UNION ALL SELECT 'geolocation',             count(*) FROM geolocation
UNION ALL SELECT 'orders',                  count(*) FROM orders
UNION ALL SELECT 'order_items',             count(*) FROM order_items
UNION ALL SELECT 'order_payments',          count(*) FROM order_payments
UNION ALL SELECT 'order_reviews',           count(*) FROM order_reviews;
