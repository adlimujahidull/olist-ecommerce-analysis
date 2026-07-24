# E-Commerce Data Analytics & Executive BI Platform (Olist)

[![Python 3.11](https://img.shields.io/badge/Python-3.11-blue.svg)](https://www.python.org/)
[![DuckDB](https://img.shields.io/badge/DuckDB-0.9+-yellow.svg)](https://duckdb.org/)
[![Streamlit](https://img.shields.io/badge/Streamlit-1.28+-red.svg)](https://streamlit.io/)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14+-336791.svg)](https://www.postgresql.org/)

An end-to-end **Data Analytics & Executive Business Intelligence Platform** built on the **Olist Brazilian E-Commerce Dataset** (~99,000 orders across 9 relational tables). Demonstrates advanced SQL analytics (window functions, CTEs, cohort retention matrices), automated DuckDB zero-setup data pipelines, interactive Streamlit BI dashboards, and data-driven operational insights.

---

## 🌟 Key Platform Capabilities

1. **Interactive Streamlit BI Dashboard**: Real-time executive dashboard featuring MoM revenue trends, state geographic heatmaps, RFM customer persona distributions, shipping SLA vs review score correlations, and an **Interactive DuckDB SQL Console**.
2. **DuckDB & PostgreSQL Dual Architecture**: Zero-setup single-file DuckDB database (`olist.duckdb`) for fast local analysis alongside production PostgreSQL scripts.
3. **Advanced Retention & Cohort Analysis**: Tracks monthly customer cohort retention matrices and identifies marketplace single-purchase bottlenecks.
4. **Seller SLA & CS Rating Correlation**: Analyzes logistics velocity, late shipping rates, and their direct impact on customer star ratings ($\le 2$ stars).

---

## 🏗️ System Architecture

```mermaid
flowchart LR
    A[Raw Olist CSVs<br/>9 Relational Tables] --> B[src/build_db.py<br/>Schema & Ingestion]
    B --> C[(DuckDB / PostgreSQL<br/>olist.duckdb)]
    C --> D[src/analytics.py<br/>Python Analytics Engine]
    C --> E[sql/ Scripts<br/>01-06 SQL Analysis]
    D --> F[Streamlit BI Dashboard<br/>app.py]
    E --> G[Executive Reports & Findings]
```

---

## 📊 Key Executive Business Insights

- **Revenue Overview**: **R$ 15.4M** total delivered revenue across **99,441** completed orders.
- **Delivery Speed Drives CS Ratings**: Orders receiving 5 stars arrived in **10.6 days** on average, compared to **21.3 days** for 1-star orders ($\approx 2\times$ slower).
- **Single-Purchase Marketplace Bottleneck**: **96.9%** of customers are one-time buyers; cohort retention drops to **~0.5%** in Month 1.
- **Geographic Concentration**: São Paulo (SP) commands **37.4%** of total revenue; top 3 states (SP, RJ, MG) generate **62.5%** of national sales.
- **Pareto Spend Concentration**: Top 5% of buyers account for over **28%** of total marketplace GMV.

---

## 🛠️ Project Structure

```
olist-ecommerce-analysis/
├── pyproject.toml              # Modern Python package configuration & dependencies
├── README.md                   # Executive project overview & reproduction guide
├── requirements.txt            # Python dependencies
├── app.py                      # Interactive Streamlit BI & SQL Console Dashboard
├── data/                       # Raw CSVs & processed DuckDB database
│   ├── raw/                    # 9 relational Olist CSV files
│   └── processed/              # olist.duckdb file
├── sql/                        # SQL analytics scripts
│   ├── 01_schema.sql           # DDL schema definitions
│   ├── 02_load.sql             # Data loading queries
│   ├── 03_cleaning.sql         # Data cleaning & type casting
│   ├── 04_analysis.sql         # Core SQL analytics queries
│   ├── 05_rfm_retention.sql    # RFM metrics & cohort matrices
│   └── 06_advanced_cohorts.sql # Advanced LTV, SLA, & Pareto queries
├── src/                        # Core Python source package
│   ├── __init__.py
│   ├── db.py                   # PostgreSQL database helper
│   ├── build_db.py             # DuckDB automated builder
│   └── analytics.py            # Reusable SQL analytics module
└── reports/                    # Generated charts & written findings
```

---

## 💻 How to Run Locally

### 1. Installation
```bash
# Clone the repository
git clone https://github.com/adlimujahidull/olist-ecommerce-analysis.git
cd olist-ecommerce-analysis

# Install dependencies
pip install -r requirements.txt
```

### 2. Build Local DuckDB Database
```bash
python -m src.build_db --rebuild
```

### 3. Launch Interactive Streamlit BI Dashboard
```bash
streamlit run app.py
```
- Open Dashboard UI: `http://localhost:8501`

### 4. Execute SQL Analysis Scripts
To run custom SQL queries using DuckDB in Python:
```python
import duckdb

con = duckdb.connect('data/processed/olist.duckdb')
df = con.execute("SELECT * FROM orders LIMIT 5").df()
print(df)
```
