-- ============================================================
-- QUERY 3: Regions with Declining Sales Over Time
-- ============================================================
-- BUSINESS QUESTION: "Which regions are seeing falling revenue
--                    year over year? These are churn signals."
--
-- WHY THIS MATTERS: A region that was growing but is now shrinking
-- needs intervention — maybe a competitor entered, or your sales
-- team underperformed there. Early detection = early action.
--
-- TECHNIQUE: Year-over-year revenue by region, then compute
-- YoY growth rate. Regions with negative growth in the most
-- recent year are flagged as "declining." Window function LAG()
-- gives us the previous year's number for comparison.
-- ============================================================

WITH yearly_region AS (
    SELECT
        "Region",
        order_year,
        ROUND(SUM("Sales"), 2)         AS annual_revenue,
        COUNT(DISTINCT "Order ID")     AS annual_orders,
        ROUND(SUM("Profit"), 2)        AS annual_profit
    FROM sales
    GROUP BY "Region", order_year
),
with_yoy AS (
    SELECT
        *,
        LAG(annual_revenue) OVER (
            PARTITION BY "Region"
            ORDER BY order_year
        ) AS prev_year_revenue,
        LAG(annual_orders) OVER (
            PARTITION BY "Region"
            ORDER BY order_year
        ) AS prev_year_orders
    FROM yearly_region
)
SELECT
    "Region",
    order_year,
    annual_revenue,
    annual_orders,
    annual_profit,
    prev_year_revenue,
    -- Year-over-year revenue growth rate (%)
    CASE
        WHEN prev_year_revenue > 0
        THEN ROUND((annual_revenue - prev_year_revenue) / prev_year_revenue * 100, 1)
        ELSE NULL
    END AS yoy_growth_pct,
    -- Flag: is this region declining?
    CASE
        WHEN prev_year_revenue > 0 AND annual_revenue < prev_year_revenue
        THEN 'DECLINING'
        WHEN prev_year_revenue > 0 AND annual_revenue >= prev_year_revenue
        THEN 'GROWING'
        ELSE 'N/A (first year)'
    END AS trend_flag
FROM with_yoy
ORDER BY "Region", order_year;


-- Quick summary: which regions are declining in the most recent year?
WITH yearly_region AS (
    SELECT
        "Region",
        order_year,
        ROUND(SUM("Sales"), 2) AS annual_revenue
    FROM sales
    GROUP BY "Region", order_year
),
with_yoy AS (
    SELECT
        *,
        LAG(annual_revenue) OVER (
            PARTITION BY "Region" ORDER BY order_year
        ) AS prev_year_revenue
    FROM yearly_region
)
SELECT
    "Region",
    order_year,
    annual_revenue,
    ROUND((annual_revenue - prev_year_revenue) / prev_year_revenue * 100, 1) AS yoy_growth_pct
FROM with_yoy
WHERE order_year = (SELECT MAX(order_year) FROM sales)
  AND annual_revenue < prev_year_revenue
ORDER BY yoy_growth_pct;
