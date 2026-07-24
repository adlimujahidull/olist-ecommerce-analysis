"""
Streamlit BI Dashboard for Olist E-Commerce Analysis.
Interactive visualization of Revenue Trends, Geographic Performance, Retention Cohorts, Delivery Impact, and Custom SQL Explorer.
"""

from pathlib import Path
import duckdb
import pandas as pd
import plotly.express as px
import plotly.graph_objects as gg
import streamlit as st

from src.analytics import (
    get_category_performance,
    get_db_connection,
    get_delivery_vs_review_correlation,
    get_executive_kpis,
    get_monthly_revenue_trend,
    get_rfm_customer_segments,
    get_state_revenue_distribution,
)

DB_PATH = Path(__file__).resolve().parent / "data" / "processed" / "olist.duckdb"

st.set_page_config(
    page_title="Olist E-Commerce Analytics Dashboard",
    page_icon="📊",
    layout="wide",
    initial_sidebar_state="expanded",
)

# Custom Styling
st.markdown(
    """
    <style>
    .main-header {
        font-size: 2.2rem;
        font-weight: 700;
        color: #0F172A;
        margin-bottom: 0.2rem;
    }
    .sub-header {
        font-size: 1.05rem;
        color: #64748B;
        margin-bottom: 1.5rem;
    }
    .metric-card {
        background-color: #F8FAFC;
        border-radius: 8px;
        padding: 1rem;
        border: 1px solid #E2E8F0;
    }
    </style>
""",
    unsafe_allow_html=True,
)

st.markdown('<div class="main-header">📊 Olist E-Commerce Business Intelligence</div>', unsafe_allow_html=True)
st.markdown(
    '<div class="sub-header">Executive Dashboard & Analytics Engine (~99k Orders | Brazilian Marketplace Dataset)</div>',
    unsafe_allow_html=True,
)

# Load Database Connection & KPIs
try:
    con = get_db_connection(DB_PATH)
    kpis = get_executive_kpis(con)
except Exception as e:
    st.error(f"Database error: {e}. Ensure you ran `python -m src.build_db` first.")
    st.stop()

# Top KPI Summary Cards
col1, col2, col3, col4, col5 = st.columns(5)
col1.metric("Total Revenue", f"R$ {kpis['total_item_revenue']:,.2f}")
col2.metric("Total Delivered Orders", f"{kpis['total_orders']:,}")
col3.metric("Unique Customers", f"{kpis['total_customers']:,}")
col4.metric("Avg Order Value (AOV)", f"R$ {kpis['avg_item_price']:.2f}")
col5.metric("Avg Review Score", f"⭐ {kpis['avg_review_score']:.2f} / 5.0")

st.divider()

# Navigation Tabs
tab1, tab2, tab3, tab4, tab5 = st.tabs(
    [
        "📈 Revenue & Trends",
        "🗺️ Geographic Distribution",
        "🎯 Customer Retention & RFM",
        "🚚 Logistics & CS Review",
        "💻 Interactive SQL Console",
    ]
)

with tab1:
    st.subheader("Month-over-Month Revenue & Order Volume Trends")
    df_trend = get_monthly_revenue_trend(con)

    fig_rev = px.line(
        df_trend,
        x="year_month",
        y="total_revenue",
        markers=True,
        title="Monthly Gross Item Revenue (R$)",
        labels={"year_month": "Year-Month", "total_revenue": "Revenue (R$)"},
        color_discrete_sequence=["#2563EB"],
    )
    fig_rev.update_layout(hovermode="x unified")
    st.plotly_chart(fig_rev, use_container_width=True)

    c1, c2 = st.columns(2)
    with c1:
        fig_ord = px.bar(
            df_trend,
            x="year_month",
            y="total_orders",
            title="Monthly Order Volume",
            color_discrete_sequence=["#0D9488"],
        )
        st.plotly_chart(fig_ord, use_container_width=True)

    with c2:
        df_cat = get_category_performance(10, con)
        fig_cat = px.bar(
            df_cat,
            x="total_revenue",
            y="category_name",
            orientation="h",
            title="Top 10 Revenue-Generating Product Categories",
            color="total_revenue",
            color_continuous_scale="Viridis",
        )
        fig_cat.update_layout(yaxis={"categoryorder": "total ascending"})
        st.plotly_chart(fig_cat, use_container_width=True)

with tab2:
    st.subheader("Geographic Revenue & Customer Breakdown by State")
    df_state = get_state_revenue_distribution(con)

    col_map1, col_map2 = st.columns([3, 2])

    with col_map1:
        fig_state = px.bar(
            df_state.head(12),
            x="customer_state",
            y="total_revenue",
            color="total_revenue",
            title="Top States by Total Revenue (R$)",
            labels={"customer_state": "State", "total_revenue": "Revenue (R$)"},
            color_continuous_scale="Blues",
        )
        st.plotly_chart(fig_state, use_container_width=True)

    with col_map2:
        st.markdown("#### Top 5 States Share")
        top_5_rev = df_state.head(5)["total_revenue"].sum()
        total_rev = df_state["total_revenue"].sum()
        pct_top5 = (top_5_rev / total_rev) * 100

        st.metric("Top 5 States Concentration", f"{pct_top5:.1f}% of Total Revenue")
        st.dataframe(
            df_state[["customer_state", "total_customers", "total_orders", "total_revenue", "avg_freight"]].head(10),
            use_container_width=True,
        )

with tab3:
    st.subheader("RFM Customer Segmentation & Repeat Behavior")
    df_rfm = get_rfm_customer_segments(con)
    df_seg_counts = df_rfm["segment_name"].value_counts().reset_index()
    df_seg_counts.columns = ["Segment Name", "Customer Count"]

    sc1, sc2 = st.columns(2)

    with sc1:
        fig_pie = px.pie(
            df_seg_counts,
            values="Customer Count",
            names="Segment Name",
            title="Customer Persona Composition",
            hole=0.4,
            color_discrete_sequence=px.colors.qualitative.Set2,
        )
        st.plotly_chart(fig_pie, use_container_width=True)

    with sc2:
        fig_scat = px.scatter(
            df_rfm.sample(min(2000, len(df_rfm)), random_state=42),
            x="recency_days",
            y="monetary_value",
            color="segment_name",
            size="frequency",
            hover_data=["customer_unique_id"],
            title="RFM Metric Distribution (Recency vs Monetary Value)",
            labels={"recency_days": "Recency (Days)", "monetary_value": "Monetary Value (R$)"},
            log_y=True,
        )
        st.plotly_chart(fig_scat, use_container_width=True)

with tab4:
    st.subheader("Logistics Speed & Customer Review Correlation")
    df_deliv = get_delivery_vs_review_correlation(con)

    lc1, lc2 = st.columns(2)
    with lc1:
        fig_del = px.bar(
            df_deliv,
            x="review_score",
            y="avg_actual_days",
            color="review_score",
            title="Average Shipping Duration by Review Stars",
            labels={"review_score": "Review Stars (1 to 5)", "avg_actual_days": "Actual Delivery Days"},
            color_continuous_scale="Reds_r",
        )
        st.plotly_chart(fig_del, use_container_width=True)

    with lc2:
        fig_delay = px.line(
            df_deliv,
            x="review_score",
            y="delayed_pct",
            markers=True,
            title="% of Delayed Orders by Review Rating",
            labels={"review_score": "Review Stars", "delayed_pct": "% Delayed Orders"},
            color_discrete_sequence=["#DC2626"],
        )
        st.plotly_chart(fig_delay, use_container_width=True)

with tab5:
    st.subheader("💻 Interactive DuckDB SQL Query Console")
    st.write("Execute SQL queries against the loaded `olist.duckdb` database tables.")

    default_query = """SELECT 
    p.product_category_name,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY 1
ORDER BY total_sales DESC
LIMIT 10;"""

    query_input = st.text_area("Write SQL Query:", value=default_query, height=150)

    if st.button("▶️ Execute Query", type="primary"):
        try:
            query_res = con.execute(query_input).df()
            st.success(f"Returned {len(query_res):,} rows")
            st.dataframe(query_res, use_container_width=True)
        except Exception as query_err:
            st.error(f"SQL Execution Error: {query_err}")
