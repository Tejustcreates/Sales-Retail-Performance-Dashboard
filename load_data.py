"""
Step 2: Load the raw Superstore CSV into /data

This script:
  1. Reads the raw CSV (latin1-encoded, as exported by Tableau)
  2. Saves a quick summary of what we loaded (shape, columns, dtypes)
  3. Exports a preview for quick inspection

Usage:
    python load_data.py
"""

import pandas as pd
from pathlib import Path

DATA_DIR = Path("data")
RAW_FILE = DATA_DIR / "Sample - Superstore.csv"


def main():
    if not RAW_FILE.exists():
        print(f"ERROR: {RAW_FILE} not found.")
        print("Download the dataset from:")
        print("  https://www.kaggle.com/datasets/vivek468/superstore-dataset-final")
        print(f"Place 'Sample - Superstore.csv' in the {DATA_DIR}/ folder.")
        return

    # latin1 encoding handles the special characters in this Tableau-exported file
    df = pd.read_csv(RAW_FILE, encoding="latin1")

    print(f"Loaded: {RAW_FILE.name}")
    print(f"Shape:  {df.shape[0]} rows x {df.shape[1]} columns\n")

    print("Columns:")
    for col in df.columns:
        print(f"  {col:25s} -> {df[col].dtype:10s} | {df[col].isnull().sum()} nulls")

    print(f"\nFirst 3 rows:")
    print(df.head(3).to_string())

    print(f"\nDate range: {df['Order Date'].min()} to {df['Order Date'].max()}")
    print(f"Regions:    {df['Region'].unique()}")
    print(f"Segments:   {df['Segment'].unique()}")
    print(f"Categories: {df['Category'].unique()}")


if __name__ == "__main__":
    main()
