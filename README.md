# E-Commerce Data Analysis (Olist) — Personal Project, 2026

> End-to-end analysis of the **Olist Brazilian E-Commerce** dataset: ingest →
> clean → model in SQL → analyze → visualize → report. Built to demonstrate
> SQL (joins, aggregations, window functions, CTEs), PostgreSQL, and Python
> (pandas, matplotlib/seaborn) on a real, messy public dataset.

![Python](https://img.shields.io/badge/Python-3.10+-blue)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-14+-336791)
![License](https://img.shields.io/badge/data-CC%20BY--NC--SA%204.0-lightgrey)

---

## Key findings

Based on the real data (Sep 2016 – Oct 2018, ~99k orders, **R$15.4M** delivered
revenue). Full write-up in [`reports/findings.md`](reports/findings.md).

- **Delivery speed drives reviews:** 5-star orders arrive in **10.6 days** on
  average vs **21.3 days** for 1-star orders — about 2× slower.
- **Retention is the big gap:** **96.9%** of customers are one-time buyers; only
  **3.1%** ever order again.
- **Revenue is concentrated:** São Paulo alone is **37.4%** of revenue; the top 3
  states (SP, RJ, MG) make up **62.5%**.
- **Growth then plateau:** monthly revenue grew ~8× through 2017 (peaking at
  **R$1.15M** in Nov 2017 / Black Friday), then flattened in 2018.
- **It's effectively a single-purchase marketplace:** cohort analysis shows only
  ~**0.5%** of each cohort buys again the next month (RFM + retention in
  `notebooks/03_rfm_retention.ipynb`).

![Monthly revenue trend](reports/figures/01_revenue_trend.png)
![Delivery time vs review score](reports/figures/04_delivery_vs_review.png)
![Cohort retention](reports/figures/10_cohort_retention.png)

---

## Tech stack

- **Database:** PostgreSQL (primary). DuckDB available as a zero-setup
  alternative that queries the CSVs directly.
- **Language:** Python 3.10+ — pandas, numpy, matplotlib, seaborn
- **Notebooks:** Jupyter
- **SQL:** schema, load, cleaning, and analysis scripts in [`sql/`](sql/)

## Project structure

```
.
├── data/            # raw/ and processed/ CSVs (gitignored — see data/README.md)
├── sql/             # 01_schema, 02_load, 03_cleaning, 04_analysis, 05_rfm_retention
├── notebooks/       # 01_cleaning_eda, 02_visualization, 03_rfm_retention
├── src/             # db.py (Postgres helper), load_data.py
├── reports/         # figures/ (committed PNGs) + findings.md (written insights)
└── requirements.txt
```

## How to reproduce

1. **Get the data** — follow [`data/README.md`](data/README.md) to download the
   Olist CSVs into `data/raw/`.
2. **Set up Python:**
   ```bash
   python -m venv .venv
   .venv\Scripts\activate        # Windows (PowerShell: .venv\Scripts\Activate.ps1)
   pip install -r requirements.txt
   ```
3. **Configure the database:** copy `.env.example` to `.env` and set your local
   PostgreSQL credentials.
4. **Build the database** — pick one path:

   **A) DuckDB (zero setup, recommended to just run it):**
   ```bash
   python -m src.build_db            # builds data/processed/olist.duckdb from the CSVs
   ```

   **B) PostgreSQL (the resume/skills showcase):**
   ```bash
   psql -d ecommerce -f sql/01_schema.sql
   psql -d ecommerce -f sql/02_load.sql
   psql -d ecommerce -f sql/03_cleaning.sql
   ```
5. **Run the analysis:** execute `sql/04_analysis.sql` against your database,
   then open the notebooks in `notebooks/` to generate the charts.

> The same schema (`sql/01_schema.sql`) and analysis SQL run on **both** engines.
> DuckDB lets you reproduce the whole project without installing a database
> server; PostgreSQL demonstrates the production-style workflow.

## Questions explored

1. How does total revenue trend month over month? Is there seasonality?
2. Which product categories drive the most revenue and order volume?
3. What is the geographic distribution of customers and revenue (by state)?
4. How long does delivery take, and does it correlate with review scores?
5. What's the breakdown of payment types, and average order value by type?
6. What share of customers are repeat vs one-time buyers?
7. Which sellers/categories have the best and worst review scores?
8. _An open-ended question of my own (see `reports/findings.md`)._

## Data source & license

Brazilian E-Commerce Public Dataset by Olist, available on
[Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
Licensed **CC BY-NC-SA 4.0**. This is a non-commercial personal portfolio
project; raw data is not redistributed in this repo.
