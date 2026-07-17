# Sales & Retail Performance Dashboard

> End-to-end data analysis project: cleaning raw e-commerce data,
> exploring it with SQL, and building an interactive Tableau dashboard
> to surface actionable business insights.

---

## Problem Statement

A retail company needs to understand **where it's making money, where
it's losing money, and why.** Revenue alone doesn't tell the full story —
a product can sell well but destroy profitability through excessive
discounting. This project analyzes 4 years of transaction data to answer:

1. Which products drive revenue vs. which drive profit?
2. Are there seasonal patterns the business can exploit?
3. Which regions are growing vs. declining?
4. What discount level crosses from profitable to loss-making?
5. Which customer segments are most efficient at converting revenue to profit?

## Dataset

**Source:** [Kaggle — Superstore Dataset](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final)

| Property | Value |
|----------|-------|
| Rows | 9,994 transactions |
| Columns | 21 raw → 28 after cleaning (7 derived) |
| Date Range | January 2014 – December 2017 |
| Regions | 4 (Central, East, South, West) |
| Segments | 3 (Consumer, Corporate, Home Office) |
| Categories | 3 (Furniture, Office Supplies, Technology) |

## Tools Used

| Tool | Purpose |
|------|---------|
| **Python** (pandas, numpy) | Data cleaning, EDA, derived column creation |
| **SQLite** | Business question queries (CTEs, window functions) |
| **Tableau Public** | Interactive dashboard visualization |
| **Matplotlib / Seaborn** | Exploratory plots during EDA |
| **Jupyter Notebook** | Reproducible cleaning workflow |

## Approach

### 1. Data Cleaning (`notebooks/01_eda_cleaning.ipynb`)
- Loaded raw CSV with `latin1` encoding (Tableau export artifact)
- Verified: 0 nulls, 0 exact duplicates
- Converted `Order Date` / `Ship Date` to datetime; `Postal Code` to string
- Created 7 derived columns:
  - `profit_margin` — Profit / Sales (normalizes profitability)
  - `order_to_ship_days` — operational efficiency metric
  - `order_year`, `order_month`, `order_quarter` — time dimensions
  - `discount_band` — binned discount ranges for group analysis

### 2. SQL Analysis (`sql/`)
Wrote 5 business-focused queries using CTEs and window functions:

| Query | Technique | Question Answered |
|-------|-----------|-------------------|
| `01_top_products.sql` | `RANK()` window function | Which products lead in revenue vs. profit? |
| `02_revenue_trends.sql` | `LAG()` window function | What are the monthly/quarterly seasonality patterns? |
| `03_declining_regions.sql` | `LAG()` + conditional flag | Which regions have declining YoY sales? |
| `04_segments_profit_loss.sql` | Conditional aggregation | Which segments/sub-categories drive losses? |
| `05_discount_vs_margin.sql` | CASE-based banding | Where do discounts cross the profitability threshold? |

### 3. Dashboard (`dashboard/`)
Built in Tableau Public with 5 charts + 3 KPI cards:

![Dashboard Screenshot](dashboard/dashboard_screenshot.png)

*Replace the above with an actual screenshot after building in Tableau.*

## Key Insights

1. **Discounts above 20% destroy profitability.** The data shows a clear inflection point — transactions with 21-50% discounts have a 91.6% loss rate, and 50%+ discounts lose money on every transaction.

2. **Tables lose money across all 3 customer segments.** This Sub-Category is consistently loss-making, suggesting a structural pricing or vendor cost issue rather than a segment-specific problem.

3. **Consumer segment has a margin problem.** It drives 50.6% of revenue but only 46.8% of profit. Home Office is the most efficient segment (18.7% of revenue → 21.1% of profit).

4. **Central region is stagnating.** It declined in 2 of 4 years while West grew 33%+ annually. This warrants investigation — potential competitor entry or underperforming sales team.

5. **Q4 seasonality is massive but margin-eroding.** Revenue spikes 35-40% in Q4, but profit margins actually dip because the volume surge comes through heavier discounting.

## How to Run

```bash
# 1. Clone the repository
git clone https://github.com/Tejustcreates/Sales-Retail-Performance-Dashboard.git
cd Sales-Retail-Performance-Dashboard

# 2. Create virtual environment
python3 -m venv venv
source venv/bin/activate  # macOS/Linux

# 3. Install dependencies
pip install -r requirements.txt

# 4. Download dataset from Kaggle
#    https://www.kaggle.com/datasets/vivek468/superstore-dataset-final
#    Place 'Sample - Superstore.csv' in the data/ folder

# 5. Run data cleaning
python run_cleaning.py
# Outputs: data/cleaned_sales.csv, data/eda_plots.png

# 6. Load into SQLite
python load_to_sql.py
# Outputs: data/sales.db

# 7. Run SQL queries
sqlite3 data/sales.db < sql/01_top_products.sql
sqlite3 data/sales.db < sql/02_revenue_trends.sql
# ... or open data/sales.db in DB Browser for SQLite

# 8. Build dashboard in Tableau Public
#    Import data/cleaned_sales.csv → follow chart specs in STEP7_DASHBOARD.md
```

## Project Structure

```
sales-dashboard-project/
├── data/
│   ├── Sample - Superstore.csv      # Raw dataset (from Kaggle)
│   ├── cleaned_sales.csv            # Cleaned + derived columns
│   ├── sales.db                     # SQLite database
│   └── eda_plots.png                # EDA visualizations
├── notebooks/
│   └── 01_eda_cleaning.ipynb        # Cleaning & EDA notebook
├── sql/
│   ├── 01_top_products.sql          # Revenue/profit rankings
│   ├── 02_revenue_trends.sql        # Seasonality analysis
│   ├── 03_declining_regions.sql     # Regional churn signals
│   ├── 04_segments_profit_loss.sql  # Segment profitability
│   └── 05_discount_vs_margin.sql    # Discount threshold analysis
├── dashboard/
│   ├── dashboard_screenshot.png     # Dashboard preview
│   └── superstore_dashboard.twbx    # Tableau workbook
├── INSIGHTS.md                      # Detailed findings
├── load_data.py                     # Raw data loader
├── load_to_sql.py                   # CSV → SQLite loader
├── run_cleaning.py                  # Cleaning script
├── requirements.txt                 # Python dependencies
└── README.md                        # This file
```

## Contact

**Tejas Shende** — [tejasshende101@gmail.com](mailto:tejasshende101@gmail.com)

Project Link: [https://github.com/Tejustcreates/Sales-Retail-Performance-Dashboard](https://github.com/Tejustcreates/Sales-Retail-Performance-Dashboard)
