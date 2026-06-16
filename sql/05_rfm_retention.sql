-- ============================================================================
-- 05_rfm_retention.sql — customer value (RFM) & cohort retention
-- ============================================================================
-- A deeper dive beyond the descriptive questions in 04_analysis.sql:
--   * RFM segmentation: score every customer on Recency, Frequency, Monetary
--     and bucket them into actionable segments.
--   * Cohort retention: track what share of each acquisition-month cohort
--     comes back in later months.
--
-- Run after 03_cleaning.sql. Cross-engine (PostgreSQL 14+ / DuckDB).
-- Customer identity = customer_unique_id (the real person across orders).
-- ============================================================================


-- RFM ------------------------------------------------------------------------
-- Recency  = days since the customer's last order (snapshot = latest order date)
-- Frequency= distinct orders
-- Monetary = total amount paid
-- Scores use NTILE(5): r_score is inverted so "more recent" = higher score.
WITH snap AS (
    SELECT CAST(MAX(order_purchase_timestamp) AS DATE) AS snap_date FROM orders
),
cust AS (
    SELECT c.customer_unique_id                        AS cust,
           MAX(CAST(o.order_purchase_timestamp AS DATE)) AS last_order,
           COUNT(DISTINCT o.order_id)                  AS frequency,
           SUM(p.payment_value)                        AS monetary
    FROM orders o
    JOIN customers c       ON c.customer_id = o.customer_id
    JOIN order_payments p  ON p.order_id    = o.order_id
    GROUP BY c.customer_unique_id
),
rfm AS (
    SELECT cust, frequency, monetary,
           (SELECT snap_date FROM snap) - last_order AS recency_days
    FROM cust
),
scored AS (
    SELECT cust, frequency, monetary, recency_days,
           6 - NTILE(5) OVER (ORDER BY recency_days) AS r_score,  -- recent = high
           NTILE(5) OVER (ORDER BY monetary)         AS m_score,
           CASE WHEN frequency > 1 THEN 2 ELSE 1 END AS f_tier
    FROM rfm
),
segmented AS (
    SELECT *,
           CASE
             WHEN f_tier = 2 AND m_score >= 4 THEN 'Champions (repeat, high value)'
             WHEN f_tier = 2                  THEN 'Loyal (repeat)'
             WHEN r_score >= 4 AND m_score >= 4 THEN 'Recent big spenders'
             WHEN r_score >= 4                THEN 'Recent / promising'
             WHEN r_score <= 2 AND m_score >= 4 THEN 'At risk (high value, lapsed)'
             WHEN r_score <= 2                THEN 'Hibernating'
             ELSE 'Needs attention'
           END AS segment
    FROM scored
)
SELECT segment,
       COUNT(*)                                                   AS customers,
       ROUND(SUM(monetary), 2)                                    AS revenue,
       ROUND(100.0 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS revenue_pct
FROM segmented
GROUP BY segment
ORDER BY revenue DESC;


-- Cohort retention -----------------------------------------------------------
-- Long-form (cohort_month, period_number, active_customers). The notebook
-- pivots this into a retention heatmap (active / cohort size in period 0).
WITH firsts AS (
    SELECT c.customer_unique_id AS cust,
           MIN(date_trunc('month', o.order_purchase_timestamp)) AS cohort_month
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
),
acts AS (
    SELECT c.customer_unique_id AS cust,
           date_trunc('month', o.order_purchase_timestamp) AS order_month
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
),
joined AS (
    SELECT f.cohort_month,
           f.cust,
           (EXTRACT(YEAR FROM a.order_month) * 12 + EXTRACT(MONTH FROM a.order_month))
         - (EXTRACT(YEAR FROM f.cohort_month) * 12 + EXTRACT(MONTH FROM f.cohort_month))
               AS period_number
    FROM firsts f
    JOIN acts a ON a.cust = f.cust
)
SELECT cohort_month,
       period_number,
       COUNT(DISTINCT cust) AS active_customers
FROM joined
GROUP BY cohort_month, period_number
ORDER BY cohort_month, period_number;
