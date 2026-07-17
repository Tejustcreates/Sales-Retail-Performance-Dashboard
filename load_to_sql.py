"""
Step 4: Load cleaned_sales.csv into a SQLite database

Creates: data/sales.db with a single table 'sales'
Shows the schema and row count after loading.

Usage:
    python load_to_sql.py
"""

import sqlite3
import pandas as pd
from pathlib import Path

DATA_DIR = Path("data")
CLEANED_CSV = DATA_DIR / "cleaned_sales.csv"
DB_FILE = DATA_DIR / "sales.db"


def main():
    if not CLEANED_CSV.exists():
        print(f"ERROR: {CLEANED_CSV} not found.")
        print("Run notebooks/01_eda_cleaning.ipynb first to generate cleaned_sales.csv")
        return

    # 1. Load the cleaned CSV
    df = pd.read_csv(CLEANED_CSV)
    print(f"Loaded cleaned_sales.csv: {df.shape[0]} rows, {df.shape[1]} columns")

    # 2. Connect to SQLite (creates the file if it doesn't exist)
    conn = sqlite3.connect(str(DB_FILE))

    # 3. Write to SQL table
    # if_exists="replace" drops and recreates the table each time — idempotent
    # index=False prevents pandas from writing the DataFrame index as a column
    df.to_sql("sales", conn, if_exists="replace", index=False)
    print(f"Created table 'sales' in {DB_FILE}")

    # 4. Show the schema
    cursor = conn.cursor()
    cursor.execute("PRAGMA table_info(sales);")
    columns = cursor.fetchall()

    print(f"\n{'='*70}")
    print(f"SCHEMA: sales table ({len(columns)} columns)")
    print(f"{'='*70}")
    print(f"{'#':<4} {'Column':<25} {'Type':<12} {'Nullable':<10} {'Default'}")
    print(f"{'-'*70}")
    for col in columns:
        cid, name, dtype, notnull, default, pk = col
        nullable = "NO" if notnull else "YES"
        pk_str = " [PK]" if pk else ""
        print(f"{cid:<4} {name:<25} {dtype:<12} {nullable:<10} {default or ''}{pk_str}")

    # 5. Verify row count
    cursor.execute("SELECT COUNT(*) FROM sales;")
    count = cursor.fetchone()[0]
    print(f"\nRows in table: {count}")

    # 6. Show sample
    sample = pd.read_sql("SELECT * FROM sales LIMIT 3;", conn)
    print(f"\nSample rows:")
    print(sample.to_string())

    conn.close()
    print(f"\nDatabase ready: {DB_FILE}")


if __name__ == "__main__":
    main()
