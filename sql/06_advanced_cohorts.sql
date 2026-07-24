-- ============================================================================
-- SQL Script 06: Advanced Retention Cohorts & Customer Lifetime Value (LTV)
-- Compatible with PostgreSQL 14+ and DuckDB
-- ============================================================================

-- 1. Monthly Cohort Retention Matrix
WITH first_purchases AS (
    SELECT
        c.customer_unique_id,
        MIN(DATE_TRUNC('month', o.order_purchase_timestamp)) AS cohort_month
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
customer_orders AS (
    SELECT
        c.customer_unique_id,
        fp.cohort_month,
        DATE_TRUNC('month', o.order_purchase_timestamp) AS order_month,
        (EXTRACT(YEAR FROM DATE_TRUNC('month', o.order_purchase_timestamp)) - EXTRACT(YEAR FROM fp.cohort_month)) * 12 +
        (EXTRACT(MONTH FROM DATE_TRUNC('month', o.order_purchase_timestamp)) - EXTRACT(MONTH FROM fp.cohort_month)) AS period_number
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN first_purchases fp ON c.customer_unique_id = fp.customer_unique_id
    WHERE o.order_status = 'delivered'
)
SELECT
    cohort_month,
    COUNT(DISTINCT customer_unique_id) AS cohort_size,
    COUNT(DISTINCT CASE WHEN period_number = 0 THEN customer_unique_id END) AS m0_active,
    COUNT(DISTINCT CASE WHEN period_number = 1 THEN customer_unique_id END) AS m1_active,
    COUNT(DISTINCT CASE WHEN period_number = 2 THEN customer_unique_id END) AS m2_active,
    COUNT(DISTINCT CASE WHEN period_number = 3 THEN customer_unique_id END) AS m3_active,
    COUNT(DISTINCT CASE WHEN period_number = 6 THEN customer_unique_id END) AS m6_active,
    ROUND(COUNT(DISTINCT CASE WHEN period_number = 1 THEN customer_unique_id END) * 100.0 / COUNT(DISTINCT customer_unique_id), 2) AS m1_retention_pct
FROM customer_orders
GROUP BY cohort_month
ORDER BY cohort_month ASC;


-- 2. Seller SLA On-Time Fulfillment & Bad Review Rate Analysis
SELECT
    s.seller_id,
    s.seller_state,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_sales,
    ROUND(AVG(DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 2) AS avg_delivery_days,
    ROUND(SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(DISTINCT oi.order_id), 2) AS delayed_orders_pct,
    ROUND(AVG(r.review_score), 2) AS avg_review_score
FROM order_items oi
JOIN sellers s ON oi.seller_id = s.seller_id
JOIN orders o ON oi.order_id = o.order_id
LEFT JOIN order_reviews r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_state
HAVING COUNT(DISTINCT oi.order_id) >= 20
ORDER BY total_sales DESC
LIMIT 20;


-- 3. Customer Pareto Analysis (Revenue Concentration)
WITH customer_revenue AS (
    SELECT
        c.customer_unique_id,
        SUM(oi.price) AS total_spent,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
ranked_customers AS (
    SELECT
        customer_unique_id,
        total_spent,
        order_count,
        PERCENT_RANK() OVER (ORDER BY total_spent DESC) AS revenue_percentile
    FROM customer_revenue
)
SELECT
    CASE
        WHEN revenue_percentile <= 0.05 THEN 'Top 5% Spenders'
        WHEN revenue_percentile <= 0.20 THEN 'Top 20% Spenders (6-20%)'
        ELSE 'Bottom 80% Spenders'
    END AS customer_tier,
    COUNT(*) AS total_customers,
    ROUND(SUM(total_spent), 2) AS tier_revenue,
    ROUND(SUM(total_spent) * 100.0 / (SELECT SUM(total_spent) FROM customer_revenue), 2) AS pct_of_total_revenue,
    ROUND(AVG(total_spent), 2) AS avg_customer_spend
FROM ranked_customers
GROUP BY 1
ORDER BY tier_revenue DESC;
