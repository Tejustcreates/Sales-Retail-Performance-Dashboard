"""Runs the cleaning notebook cells as a Python script using the venv packages."""
import sys
sys.path.insert(0, str(__import__('pathlib').Path(__file__).parent / 'venv' / 'lib'))

import pandas as pd
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import seaborn as sns
from pathlib import Path

sns.set_style("whitegrid")
pd.set_option("display.max_columns", None)
pd.set_option("display.float_format", "{:.2f}".format)

DATA_DIR = Path("data")

# --- Load ---
df = pd.read_csv(DATA_DIR / "Sample - Superstore.csv", encoding="latin1")
print(f"Loaded: {df.shape[0]} rows x {df.shape[1]} columns")

# --- Nulls ---
nulls = df.isnull().sum()
print(f"\nNulls: {nulls.sum()} total")

# --- Duplicates ---
n_dupes = df.duplicated().sum()
print(f"Exact duplicates: {n_dupes}")
if n_dupes > 0:
    df = df.drop_duplicates().reset_index(drop=True)

# --- Fix types ---
df["Order Date"] = pd.to_datetime(df["Order Date"], format="%m/%d/%Y")
df["Ship Date"] = pd.to_datetime(df["Ship Date"], format="%m/%d/%Y")
df["Postal Code"] = df["Postal Code"].astype(str).str.replace(r"\.0$", "", regex=True)
print(f"Date range: {df['Order Date'].min().date()} to {df['Order Date'].max().date()}")

# --- Categorical check ---
for col in ["Ship Mode", "Segment", "Region", "Category", "Sub-Category"]:
    print(f"  {col}: {df[col].nunique()} unique")

# --- Derived columns ---
df["profit_margin"] = np.where(df["Sales"] != 0, (df["Profit"] / df["Sales"]).round(4), 0.0)
df["order_to_ship_days"] = (df["Ship Date"] - df["Order Date"]).dt.days
df["order_year"] = df["Order Date"].dt.year
df["order_month"] = df["Order Date"].dt.month
df["order_quarter"] = df["Order Date"].dt.quarter
df["order_month_name"] = df["Order Date"].dt.strftime("%b %Y")
df["discount_band"] = pd.cut(
    df["Discount"],
    bins=[-0.01, 0, 0.2, 0.5, 1.0],
    labels=["None", "Low (1-20%)", "Medium (21-50%)", "High (50%+)"]
)
print(f"\nDerived cols created. profit_margin range: {df['profit_margin'].min():.2%} to {df['profit_margin'].max():.2%}")
print(f"Shipping days range: {df['order_to_ship_days'].min()} to {df['order_to_ship_days'].max()} days")

# --- Visualize ---
fig, axes = plt.subplots(2, 2, figsize=(14, 10))

axes[0, 0].hist(df["Sales"], bins=50, color="steelblue", edgecolor="white")
axes[0, 0].set_title("Sales Distribution")
axes[0, 0].set_xlabel("Sales ($)")

axes[0, 1].hist(df["Profit"], bins=50, color="darkorange", edgecolor="white")
axes[0, 1].set_title("Profit Distribution")
axes[0, 1].axvline(x=0, color="red", linestyle="--", alpha=0.7, label="Break-even")
axes[0, 1].legend()

monthly_rev = df.groupby("order_month")["Sales"].sum()
axes[1, 0].bar(monthly_rev.index, monthly_rev.values, color="teal")
axes[1, 0].set_xticks(range(1, 13))
axes[1, 0].set_title("Revenue by Month (All Years)")

margin_by_band = df.groupby("discount_band", observed=True)["profit_margin"].mean()
axes[1, 1].bar(margin_by_band.index.astype(str), margin_by_band.values,
               color=["green", "gold", "orange", "red"])
axes[1, 1].set_title("Avg Profit Margin by Discount Band")
axes[1, 1].tick_params(axis="x", rotation=20)

plt.tight_layout()
plt.savefig(DATA_DIR / "eda_plots.png", dpi=150, bbox_inches="tight")
print("Saved: data/eda_plots.png")

# --- Export ---
df.to_csv(DATA_DIR / "cleaned_sales.csv", index=False)
print(f"\nExported: data/cleaned_sales.csv ({df.shape[0]} rows, {df.shape[1]} columns)")
