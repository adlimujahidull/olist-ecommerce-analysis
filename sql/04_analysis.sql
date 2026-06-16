-- ============================================================================
-- 04_analysis.sql — the analysis questions, one query each
-- ============================================================================
-- Run after 03_cleaning.sql. Each query is self-contained and commented.
-- Demonstrates JOINs, GROUP BY, CTEs, window functions, and subqueries.
-- Cross-engine (PostgreSQL 14+ / DuckDB).
--
-- Revenue convention: item revenue = price + freight_value, restricted to
-- orders with status 'delivered' unless noted, so cancellations don't inflate
-- the totals. Run each query block on its own to inspect the result.
-- ============================================================================


-- Q1 ------------------------------------------------------------------------
-- Monthly revenue trend + running cumulative total. Is there seasonality?
WITH monthly AS (
    SELECT date_trunc('month', o.order_purchase_timestamp) AS month,
           SUM(oi.price + oi.freight_value)                AS revenue,
           COUNT(DISTINCT o.order_id)                      AS orders
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY date_trunc('month', o.order_purchase_timestamp)
)
SELECT month,
       revenue,
       orders,
       SUM(revenue) OVER (ORDER BY month) AS cumulative_revenue
FROM monthly
ORDER BY month;


-- Q2 ------------------------------------------------------------------------
-- Which product categories drive the most revenue and order volume?
SELECT pe.category,
       SUM(oi.price + oi.freight_value)  AS revenue,
       COUNT(DISTINCT oi.order_id)       AS orders,
       COUNT(*)                          AS items_sold
FROM order_items oi
JOIN orders o          ON o.order_id    = oi.order_id
JOIN products_enriched pe ON pe.product_id = oi.product_id
WHERE o.order_status = 'delivered'
GROUP BY pe.category
ORDER BY revenue DESC
LIMIT 15;


-- Q3 ------------------------------------------------------------------------
-- Geographic distribution: revenue, orders, and unique customers by state.
SELECT c.customer_state                       AS state,
       COUNT(DISTINCT c.customer_unique_id)   AS customers,
       COUNT(DISTINCT o.order_id)             AS orders,
       SUM(oi.price + oi.freight_value)       AS revenue
FROM orders o
JOIN customers c    ON c.customer_id = o.customer_id
JOIN order_items oi ON oi.order_id   = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC;


-- Q4 ------------------------------------------------------------------------
-- Delivery time vs review score: does slower delivery mean worse reviews?
-- Uses the cleaned (one-per-order) reviews and the derived delivery_days.
SELECT r.review_score,
       COUNT(*)                 AS reviews,
       ROUND(AVG(oe.delivery_days), 1) AS avg_delivery_days
FROM order_reviews_clean r
JOIN orders_enriched oe ON oe.order_id = r.order_id
WHERE oe.delivery_days IS NOT NULL
  AND oe.order_status = 'delivered'
GROUP BY r.review_score
ORDER BY r.review_score;


-- Q5 ------------------------------------------------------------------------
-- Payment types: share of orders, total value, and average order value (AOV).
-- AOV here = total payment value / distinct orders for that payment type.
WITH by_type AS (
    SELECT p.payment_type,
           COUNT(DISTINCT p.order_id) AS orders,
           SUM(p.payment_value)       AS total_value
    FROM order_payments p
    GROUP BY p.payment_type
)
SELECT payment_type,
       orders,
       total_value,
       ROUND(total_value / orders, 2)                              AS avg_order_value,
       ROUND(100.0 * orders / SUM(orders) OVER (), 1)              AS pct_of_orders
FROM by_type
ORDER BY orders DESC;


-- Q6 ------------------------------------------------------------------------
-- Repeat vs one-time buyers (by the real person, customer_unique_id).
-- Subquery counts distinct orders per customer; outer query buckets them.
SELECT CASE WHEN order_count = 1 THEN 'one-time' ELSE 'repeat' END AS customer_type,
       COUNT(*)                                                    AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)          AS pct_of_customers,
       SUM(order_count)                                            AS total_orders
FROM (
    SELECT c.customer_unique_id,
           COUNT(DISTINCT o.order_id) AS order_count
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    GROUP BY c.customer_unique_id
) per_customer
GROUP BY CASE WHEN order_count = 1 THEN 'one-time' ELSE 'repeat' END
ORDER BY customers DESC;


-- Q7 ------------------------------------------------------------------------
-- Best and worst categories by average review score (min 50 reviews so a
-- handful of orders can't dominate the ranking).
WITH category_scores AS (
    SELECT pe.category,
           COUNT(*)                  AS reviews,
           ROUND(AVG(r.review_score), 2) AS avg_score
    FROM order_reviews_clean r
    JOIN order_items oi       ON oi.order_id   = r.order_id
    JOIN products_enriched pe ON pe.product_id = oi.product_id
    GROUP BY pe.category
    HAVING COUNT(*) >= 50
)
SELECT category, reviews, avg_score
FROM category_scores
ORDER BY avg_score DESC;
-- (Top rows = best-reviewed categories; bottom rows = worst.)


-- Q8 ------------------------------------------------------------------------
-- My own question: which categories carry the heaviest shipping burden,
-- measured as freight as a share of item price? High freight share can hurt
-- conversion and margin — useful for logistics/pricing decisions.
SELECT pe.category,
       COUNT(*)                                              AS items,
       ROUND(SUM(oi.freight_value), 2)                       AS total_freight,
       ROUND(SUM(oi.price), 2)                               AS total_price,
       ROUND(100.0 * SUM(oi.freight_value)
                   / NULLIF(SUM(oi.price), 0), 1)            AS freight_pct_of_price
FROM order_items oi
JOIN orders o             ON o.order_id    = oi.order_id
JOIN products_enriched pe ON pe.product_id = oi.product_id
WHERE o.order_status = 'delivered'
GROUP BY pe.category
HAVING COUNT(*) >= 100
ORDER BY freight_pct_of_price DESC
LIMIT 15;
