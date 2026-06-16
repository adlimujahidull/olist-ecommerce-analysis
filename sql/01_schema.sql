-- ============================================================================
-- 01_schema.sql — Olist Brazilian E-Commerce: table definitions
-- ============================================================================
-- One table per source CSV, using the dataset's original column names.
-- Types, primary keys, and foreign keys are chosen to model the real
-- relationships in the data.
--
-- Target: PostgreSQL 14+ (also runs on DuckDB — see sql/duckdb/ if present).
--
-- Load order matters because of the foreign keys below. Parent tables
-- (customers, sellers, products, geolocation, category translation) must be
-- loaded before child tables (orders, order_items, order_payments, reviews).
-- See 02_load.sql.
--
-- Note on data quality: a few referential gaps exist in the raw Olist data
-- (e.g. some product/seller dimensions). The FKs below cover the clean,
-- well-populated relationships. If a load fails on a FK, load the parent
-- table first or temporarily comment the constraint, then re-validate.
-- ============================================================================

-- Run idempotently: drop in reverse-dependency order.
DROP TABLE IF EXISTS order_reviews            CASCADE;
DROP TABLE IF EXISTS order_payments           CASCADE;
DROP TABLE IF EXISTS order_items              CASCADE;
DROP TABLE IF EXISTS orders                   CASCADE;
DROP TABLE IF EXISTS products                 CASCADE;
DROP TABLE IF EXISTS sellers                  CASCADE;
DROP TABLE IF EXISTS customers                CASCADE;
DROP TABLE IF EXISTS geolocation              CASCADE;
DROP TABLE IF EXISTS product_category_name_translation CASCADE;


-- ----------------------------------------------------------------------------
-- Dimension: customers
-- customer_id is unique per order (the "order customer"). customer_unique_id
-- identifies the real person across orders — used to find repeat buyers.
-- ----------------------------------------------------------------------------
CREATE TABLE customers (
    customer_id              TEXT PRIMARY KEY,
    customer_unique_id       TEXT NOT NULL,
    customer_zip_code_prefix INTEGER,
    customer_city            TEXT,
    customer_state           CHAR(2)
);


-- ----------------------------------------------------------------------------
-- Dimension: sellers
-- ----------------------------------------------------------------------------
CREATE TABLE sellers (
    seller_id              TEXT PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city            TEXT,
    seller_state           CHAR(2)
);


-- ----------------------------------------------------------------------------
-- Reference: product category name translation (PT -> EN)
-- ----------------------------------------------------------------------------
CREATE TABLE product_category_name_translation (
    product_category_name         TEXT PRIMARY KEY,
    product_category_name_english TEXT
);


-- ----------------------------------------------------------------------------
-- Dimension: products
-- NOTE: "lenght" is misspelled in the source CSV header — kept verbatim so
-- the raw COPY/load matches the file. Cleaned/renamed later in 03_cleaning.sql.
-- ----------------------------------------------------------------------------
CREATE TABLE products (
    product_id                 TEXT PRIMARY KEY,
    product_category_name      TEXT,
    product_name_lenght        INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty         INTEGER,
    product_weight_g           INTEGER,
    product_length_cm          INTEGER,
    product_height_cm          INTEGER,
    product_width_cm           INTEGER
);


-- ----------------------------------------------------------------------------
-- Reference: geolocation (zip prefix -> lat/lng/city/state)
-- No natural primary key: a zip prefix maps to many coordinate rows.
-- Not foreign-keyed from customers/sellers because not every zip prefix in
-- those tables appears here.
-- ----------------------------------------------------------------------------
CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat             DOUBLE PRECISION,
    geolocation_lng             DOUBLE PRECISION,
    geolocation_city            TEXT,
    geolocation_state           CHAR(2)
);


-- ----------------------------------------------------------------------------
-- Fact: orders (one row per order)
-- ----------------------------------------------------------------------------
CREATE TABLE orders (
    order_id                      TEXT PRIMARY KEY,
    customer_id                   TEXT NOT NULL REFERENCES customers (customer_id),
    order_status                  TEXT,
    order_purchase_timestamp      TIMESTAMP,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP
);


-- ----------------------------------------------------------------------------
-- Fact: order_items (one row per item line within an order)
-- Composite PK: an order can have several item lines.
-- ----------------------------------------------------------------------------
CREATE TABLE order_items (
    order_id            TEXT    NOT NULL REFERENCES orders (order_id),
    order_item_id       INTEGER NOT NULL,
    product_id          TEXT    REFERENCES products (product_id),
    seller_id           TEXT    REFERENCES sellers (seller_id),
    shipping_limit_date TIMESTAMP,
    price               NUMERIC(10, 2),
    freight_value       NUMERIC(10, 2),
    PRIMARY KEY (order_id, order_item_id)
);


-- ----------------------------------------------------------------------------
-- Fact: order_payments (one row per payment record on an order)
-- Composite PK: an order may be split across multiple payment records.
-- ----------------------------------------------------------------------------
CREATE TABLE order_payments (
    order_id             TEXT    NOT NULL REFERENCES orders (order_id),
    payment_sequential   INTEGER NOT NULL,
    payment_type         TEXT,
    payment_installments INTEGER,
    payment_value        NUMERIC(10, 2),
    PRIMARY KEY (order_id, payment_sequential)
);


-- ----------------------------------------------------------------------------
-- Fact: order_reviews (one row per review)
-- NOTE: review_id is NOT unique in the raw data (a few review_ids attach to
-- multiple orders, and a few orders have multiple reviews), so it is not used
-- as a primary key here. Deduplication is handled in 03_cleaning.sql.
-- ----------------------------------------------------------------------------
CREATE TABLE order_reviews (
    review_id               TEXT,
    order_id                TEXT REFERENCES orders (order_id),
    review_score            SMALLINT,
    review_comment_title    TEXT,
    review_comment_message  TEXT,
    review_creation_date    TIMESTAMP,
    review_answer_timestamp TIMESTAMP
);

-- Helpful secondary indexes for the analysis queries in 04_analysis.sql.
CREATE INDEX idx_orders_purchase_ts   ON orders (order_purchase_timestamp);
CREATE INDEX idx_orders_customer_id   ON orders (customer_id);
CREATE INDEX idx_order_items_product  ON order_items (product_id);
CREATE INDEX idx_order_items_seller   ON order_items (seller_id);
CREATE INDEX idx_payments_order_id    ON order_payments (order_id);
CREATE INDEX idx_reviews_order_id     ON order_reviews (order_id);
