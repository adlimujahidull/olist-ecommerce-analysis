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

> _Filled in after running the analysis — see [`reports/findings.md`](reports/findings.md)._
> _Embed 2–3 of your best charts here once `reports/figures/` is populated._

- _Finding 1 …_
- _Finding 2 …_
- _Finding 3 …_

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
├── sql/             # 01_schema, 02_load, 03_cleaning, 04_analysis
├── notebooks/       # 01_cleaning_eda, 02_visualization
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
4. **Build the database:**
   ```bash
   psql -d ecommerce -f sql/01_schema.sql
   psql -d ecommerce -f sql/02_load.sql      # or: python -m src.load_data
   psql -d ecommerce -f sql/03_cleaning.sql
   ```
5. **Run the analysis:** `psql -d ecommerce -f sql/04_analysis.sql`, then open
   the notebooks in `notebooks/` to generate the charts.

> _No PostgreSQL? The DuckDB path (added in a later step) runs the same SQL
> directly against the CSVs with no database setup._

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
