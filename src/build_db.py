"""Build a local DuckDB database from the raw Olist CSVs.

Zero-setup alternative to the PostgreSQL path: no server, no credentials.
It runs the SAME schema (sql/01_schema.sql) and loads the CSVs from data/raw/
into a single file at data/processed/olist.duckdb.

Usage (from the repo root):
    python -m src.build_db                 # build with defaults
    python -m src.build_db --rebuild       # delete and rebuild the .duckdb file

The resulting database is queried the same way by the notebooks and by
sql/03_cleaning.sql / sql/04_analysis.sql (which are standard SQL).
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

import duckdb

REPO_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_DB = REPO_ROOT / "data" / "processed" / "olist.duckdb"
DEFAULT_RAW = REPO_ROOT / "data" / "raw"
SCHEMA_FILE = REPO_ROOT / "sql" / "01_schema.sql"

# table -> source CSV. Order matters: parents before children (foreign keys).
LOAD_PLAN: list[tuple[str, str]] = [
    ("customers", "olist_customers_dataset.csv"),
    ("sellers", "olist_sellers_dataset.csv"),
    ("product_category_name_translation", "product_category_name_translation.csv"),
    ("products", "olist_products_dataset.csv"),
    ("geolocation", "olist_geolocation_dataset.csv"),
    ("orders", "olist_orders_dataset.csv"),
    ("order_items", "olist_order_items_dataset.csv"),
    ("order_payments", "olist_order_payments_dataset.csv"),
    ("order_reviews", "olist_order_reviews_dataset.csv"),
]


def check_csvs(raw_dir: Path) -> list[str]:
    """Return a list of missing CSV filenames (empty if all present)."""
    return [csv for _, csv in LOAD_PLAN if not (raw_dir / csv).exists()]


def build(db_path: Path, raw_dir: Path, rebuild: bool) -> None:
    missing = check_csvs(raw_dir)
    if missing:
        print("ERROR: missing CSV files in", raw_dir)
        for name in missing:
            print("  -", name)
        print("\nDownload the Olist dataset and place the CSVs in data/raw/.")
        print("See data/README.md for the link and file list.")
        sys.exit(1)

    db_path.parent.mkdir(parents=True, exist_ok=True)
    if rebuild and db_path.exists():
        db_path.unlink()
        print(f"Removed existing database: {db_path}")

    con = duckdb.connect(str(db_path))
    try:
        print("Creating schema from", SCHEMA_FILE.relative_to(REPO_ROOT))
        con.execute(SCHEMA_FILE.read_text(encoding="utf-8"))

        for table, csv in LOAD_PLAN:
            path = (raw_dir / csv).as_posix()
            # HEADER skips the CSV header row; columns map by position, which
            # matches the table definition order in 01_schema.sql.
            con.execute(f"COPY {table} FROM '{path}' (FORMAT csv, HEADER true);")
            count = con.execute(f"SELECT count(*) FROM {table}").fetchone()[0]
            print(f"  loaded {table:<35} {count:>8,} rows")

        try:
            shown = db_path.relative_to(REPO_ROOT)
        except ValueError:
            shown = db_path
        print(f"\nDone. Database written to {shown}")
    finally:
        con.close()


def main() -> None:
    parser = argparse.ArgumentParser(description="Build the Olist DuckDB database.")
    parser.add_argument("--db", type=Path, default=DEFAULT_DB, help="Output .duckdb path")
    parser.add_argument("--raw", type=Path, default=DEFAULT_RAW, help="Folder with the raw CSVs")
    parser.add_argument("--rebuild", action="store_true", help="Delete and rebuild the database")
    args = parser.parse_args()
    build(args.db, args.raw, args.rebuild)


if __name__ == "__main__":
    main()
