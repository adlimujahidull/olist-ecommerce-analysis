"""
Analytics and Insights module for Olist E-Commerce dataset.
Provides reusable SQL-powered data aggregations and metrics via DuckDB.
"""

from pathlib import Path
import duckdb
import pandas as pd

DEFAULT_DB_PATH = Path(__file__).resolve().parents[1] / "data" / "processed" / "olist.duckdb"


def get_db_connection(db_path: Path = DEFAULT_DB_PATH) -> duckdb.DuckDBPyConnection:
    """Returns a DuckDB connection to the processed Olist database."""
    if not db_path.exists():
        raise FileNotFoundError(f"Database file not found at {db_path}. Run python -m src.build_db first.")
    return duckdb.connect(str(db_path), read_only=True)


def get_executive_kpis(con: duckdb.DuckDBPyConnection = None) -> dict:
    """Calculates top-level executive KPIs across the dataset."""
    close_con = False
    if con is None:
        con = get_db_connection()
        close_con = True

    try:
        query = """
        SELECT
            COUNT(DISTINCT oi.order_id) AS total_orders,
            COUNT(DISTINCT o.customer_id) AS total_customers,
            ROUND(SUM(oi.price), 2) AS total_item_revenue,
            ROUND(SUM(oi.freight_value), 2) AS total_freight_revenue,
            ROUND(AVG(oi.price), 2) AS avg_item_price,
            ROUND(AVG(oi.freight_value), 2) AS avg_freight_cost
        FROM order_items oi
        JOIN orders o ON oi.order_id = o.order_id
        WHERE o.order_status = 'delivered';
        """
        res = con.execute(query).df().iloc[0].to_dict()

        reviews_query = "SELECT ROUND(AVG(review_score), 2) AS avg_review_score FROM order_reviews;"
        res["avg_review_score"] = float(con.execute(reviews_query).fetchone()[0])
        return res
    finally:
        if close_con:
            con.close()


def get_monthly_revenue_trend(con: duckdb.DuckDBPyConnection = None) -> pd.DataFrame:
    """Returns Month-over-Month Revenue and Order Volume trend."""
    close_con = False
    if con is None:
        con = get_db_connection()
        close_con = True

    try:
        query = """
        SELECT
            STRFTIME(o.order_purchase_timestamp, '%Y-%m') AS year_month,
            COUNT(DISTINCT o.order_id) AS total_orders,
            ROUND(SUM(oi.price), 2) AS total_revenue,
            ROUND(SUM(oi.freight_value), 2) AS total_freight,
            ROUND(AVG(oi.price), 2) AS avg_order_value
        FROM orders o
        JOIN order_items oi ON o.order_id = oi.order_id
        WHERE o.order_status = 'delivered'
          AND o.order_purchase_timestamp >= '2017-01-01'
          AND o.order_purchase_timestamp < '2018-09-01'
        GROUP BY 1
        ORDER BY 1;
        """
        return con.execute(query).df()
    finally:
        if close_con:
            con.close()


def get_category_performance(top_n: int = 15, con: duckdb.DuckDBPyConnection = None) -> pd.DataFrame:
    """Returns top N revenue-generating product categories with order volumes and review scores."""
    close_con = False
    if con is None:
        con = get_db_connection()
        close_con = True

    try:
        query = f"""
        SELECT
            COALESCE(t.product_category_name_english, p.product_category_name, 'unknown') AS category_name,
            COUNT(DISTINCT oi.order_id) AS order_count,
            ROUND(SUM(oi.price), 2) AS total_revenue,
            ROUND(AVG(oi.price), 2) AS avg_item_price,
            ROUND(AVG(r.review_score), 2) AS avg_review_score
        FROM order_items oi
        JOIN products p ON oi.product_id = p.product_id
        LEFT JOIN product_category_name_translation t ON p.product_category_name = t.product_category_name
        JOIN orders o ON oi.order_id = o.order_id
        LEFT JOIN order_reviews r ON o.order_id = r.order_id
        WHERE o.order_status = 'delivered'
        GROUP BY 1
        ORDER BY total_revenue DESC
        LIMIT {top_n};
        """
        return con.execute(query).df()
    finally:
        if close_con:
            con.close()


def get_state_revenue_distribution(con: duckdb.DuckDBPyConnection = None) -> pd.DataFrame:
    """Returns revenue, customer volume, and average freight by customer state."""
    close_con = False
    if con is None:
        con = get_db_connection()
        close_con = True

    try:
        query = """
        SELECT
            c.customer_state,
            COUNT(DISTINCT c.customer_unique_id) AS total_customers,
            COUNT(DISTINCT o.order_id) AS total_orders,
            ROUND(SUM(oi.price), 2) AS total_revenue,
            ROUND(AVG(oi.freight_value), 2) AS avg_freight
        FROM orders o
        JOIN customers c ON o.customer_id = c.customer_id
        JOIN order_items oi ON o.order_id = oi.order_id
        WHERE o.order_status = 'delivered'
        GROUP BY 1
        ORDER BY total_revenue DESC;
        """
        return con.execute(query).df()
    finally:
        if close_con:
            con.close()


def get_delivery_vs_review_correlation(con: duckdb.DuckDBPyConnection = None) -> pd.DataFrame:
    """Calculates average delivery duration and delay days grouped by review score (1 to 5 stars)."""
    close_con = False
    if con is None:
        con = get_db_connection()
        close_con = True

    try:
        query = """
        SELECT
            r.review_score,
            COUNT(DISTINCT o.order_id) AS order_count,
            ROUND(AVG(DATE_DIFF('day', o.order_purchase_timestamp, o.order_delivered_customer_date)), 2) AS avg_actual_days,
            ROUND(AVG(DATE_DIFF('day', o.order_purchase_timestamp, o.order_estimated_delivery_date)), 2) AS avg_estimated_days,
            ROUND(AVG(DATE_DIFF('day', o.order_estimated_delivery_date, o.order_delivered_customer_date)), 2) AS avg_delay_days,
            ROUND(SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS delayed_pct
        FROM orders o
        JOIN order_reviews r ON o.order_id = r.order_id
        WHERE o.order_status = 'delivered'
          AND o.order_delivered_customer_date IS NOT NULL
        GROUP BY 1
        ORDER BY r.review_score ASC;
        """
        return con.execute(query).df()
    finally:
        if close_con:
            con.close()


def get_rfm_customer_segments(con: duckdb.DuckDBPyConnection = None) -> pd.DataFrame:
    """Calculates RFM metrics per customer and segments them into 4 business personas."""
    close_con = False
    if con is None:
        con = get_db_connection()
        close_con = True

    try:
        query = """
        WITH rfm_raw AS (
            SELECT
                c.customer_unique_id,
                DATE_DIFF('day', MAX(o.order_purchase_timestamp), CAST('2018-09-01' AS TIMESTAMP)) AS recency_days,
                COUNT(DISTINCT o.order_id) AS frequency,
                ROUND(SUM(oi.price), 2) AS monetary_value
            FROM orders o
            JOIN customers c ON o.customer_id = c.customer_id
            JOIN order_items oi ON o.order_id = oi.order_id
            WHERE o.order_status = 'delivered'
            GROUP BY c.customer_unique_id
        )
        SELECT
            customer_unique_id,
            recency_days,
            frequency,
            monetary_value,
            CASE
                WHEN recency_days <= 90 AND frequency > 1 THEN 'High-Value Champions'
                WHEN recency_days <= 180 AND monetary_value >= 200 THEN 'Recent Active High-Spend'
                WHEN recency_days > 180 AND monetary_value >= 200 THEN 'At-Risk High Spenders'
                ELSE 'Dormant / Churned'
            END AS segment_name
        FROM rfm_raw;
        """
        return con.execute(query).df()
    finally:
        if close_con:
            con.close()
