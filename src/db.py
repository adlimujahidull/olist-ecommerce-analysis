"""PostgreSQL connection helper.

Reads credentials from a local .env file (see .env.example) and exposes a
SQLAlchemy engine plus a small convenience wrapper for running queries into
a pandas DataFrame.

Usage:
    from src.db import get_engine, query

    df = query("SELECT * FROM orders LIMIT 5")
"""
from __future__ import annotations

import os
from functools import lru_cache

import pandas as pd
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
from sqlalchemy.engine import Engine

load_dotenv()


def _connection_url() -> str:
    host = os.getenv("PGHOST", "localhost")
    port = os.getenv("PGPORT", "5432")
    database = os.getenv("PGDATABASE", "ecommerce")
    user = os.getenv("PGUSER", "postgres")
    password = os.getenv("PGPASSWORD", "")
    return f"postgresql+psycopg2://{user}:{password}@{host}:{port}/{database}"


@lru_cache(maxsize=1)
def get_engine() -> Engine:
    """Return a cached SQLAlchemy engine built from environment variables."""
    return create_engine(_connection_url())


def query(sql: str, params: dict | None = None) -> pd.DataFrame:
    """Run a SQL query and return the result as a pandas DataFrame."""
    with get_engine().connect() as conn:
        return pd.read_sql(text(sql), conn, params=params)


if __name__ == "__main__":
    # Quick connectivity smoke test: python -m src.db
    try:
        print(query("SELECT version() AS postgres_version"))
        print("Connection OK.")
    except Exception as exc:  # noqa: BLE001 - surface any connection error plainly
        print(f"Connection failed: {exc}")
