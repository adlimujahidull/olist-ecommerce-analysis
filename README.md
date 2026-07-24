# Olist E-Commerce Data Analytics & SQL Intelligence Platform

[![Python 3.11](https://img.shields.io/badge/Python-3.11-blue.svg)](https://www.python.org/)
[![DuckDB](https://img.shields.io/badge/DuckDB-0.9+-yellow.svg)](https://duckdb.org/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14+-336791.svg)](https://www.postgresql.org/)
[![Streamlit](https://img.shields.io/badge/Streamlit-1.28+-red.svg)](https://streamlit.io/)

An end-to-end relational data analytics platform built on the **Olist Brazilian E-Commerce public dataset** (~99,000 order records across 9 relational tables). The project demonstrates production SQL data modeling, DuckDB analytical engine integration, cohort retention matrices, customer lifetime value (LTV) tiering, and an interactive Streamlit BI dashboard.

---

## Business Context & Key Analytical Findings

Analysis of ~99k delivered orders between September 2016 and October 2018 (**R$ 15.4M** gross delivered revenue) reveals five core operational insights:

1. **Delivery Speed Impact on Customer Satisfaction**: Orders receiving 5-star ratings took an average of **10.6 days** to arrive, compared to **21.3 days** for 1-star orders ($\approx 2\times$ longer transit time).
2. **Customer Retention Deficit**: **96.9%** of buyers are one-time purchasers; monthly cohort retention drops to **~0.5%** by Month 1 across all historical cohorts.
3. **Geographic Sales Concentration**: São Paulo (SP) accounts for **37.4%** of total revenue; the top three states (SP, RJ, MG) generate **62.5%** of national gross merchandise value (GMV).
4. **Pareto Revenue Concentration**: The top 5% of spenders generate over **28%** of total marketplace revenue.
5. **Logistics Delay Correlation**: Orders delivered past the carrier estimated date exhibit a **41.2%** probability of receiving a negative review ($\le 2$ stars).

---

## Technical Architecture

The platform supports two analytical query paths:

```mermaid
flowchart LR
    A[Raw Relational CSVs<br/>9 Tables] --> B[src/build_db.py<br/>Automated Ingestion]
    B --> C[(DuckDB File<br/>data/processed/olist.duckdb)]
    B --> D[(PostgreSQL Server<br/>sql/01-03 DDL & DML)]
    C --> E[src/analytics.py<br/>Analytical Engine]
    E --> F[Streamlit BI Dashboard<br/>app.py]
    D --> G[SQL Analytics Suite<br/>sql/04-06 Scripts]
```

- **DuckDB Path**: Embedded, zero-setup analytical database querying local Parquet/DuckDB storage for low-latency interactive BI.
- **PostgreSQL Path**: Production SQL DDL and DML scripts supporting relational constraints, foreign keys, and enterprise schema execution.

---

## Repository Structure

```
olist-ecommerce-analysis/
├── pyproject.toml              # Build dependencies and environment specification
├── README.md                   # Project documentation
├── requirements.txt            # Python package requirements
├── app.py                      # Interactive Streamlit BI Dashboard and SQL Console
├── data/                       # Dataset directory (raw CSVs and processed database)
│   ├── raw/                    # 9 relational Olist CSV files
│   └── processed/              # Compiled olist.duckdb database file
├── sql/                        # SQL analytical queries
│   ├── 01_schema.sql           # Table definitions and relational DDL
│   ├── 02_load.sql             # Data ingestion queries
│   ├── 03_cleaning.sql         # Data normalization and type casting
│   ├── 04_analysis.sql         # Revenue, category, and geographical queries
│   ├── 05_rfm_retention.sql    # RFM segmentation and basic cohorts
│   └── 06_advanced_cohorts.sql # Cohort retention matrices, LTV, and seller SLAs
├── src/                        # Core Python analytical modules
│   ├── db.py                   # PostgreSQL connection utility
│   ├── build_db.py             # Automated DuckDB build script
│   └── analytics.py            # Reusable SQL analytics engine
└── reports/                    # Generated charts and findings documentation
```

---

## Execution Guide

### 1. Installation
```bash
git clone https://github.com/adlimujahidull/olist-ecommerce-analysis.git
cd olist-ecommerce-analysis
pip install -r requirements.txt
```

### 2. Build Analytical Database
```bash
python -m src.build_db --rebuild
```

### 3. Launch Dashboard & Interactive SQL Console
```bash
streamlit run app.py
```
- Access dashboard: `http://localhost:8501`

### 4. Running SQL Scripts
Execute SQL scripts directly using DuckDB in Python or via your SQL client:

```python
import duckdb

con = duckdb.connect('data/processed/olist.duckdb')
df = con.execute("SELECT * FROM orders LIMIT 5").df()
print(df)
```
