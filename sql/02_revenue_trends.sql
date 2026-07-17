-- ============================================================
-- QUERY 2: Revenue & Order Trends by Month/Quarter (Seasonality)
-- ============================================================
-- BUSINESS QUESTION: "Are there seasonal patterns in our sales?
--                    Which quarters/months are strongest?"
--
-- WHY THIS MATTERS: Seasonality drives inventory planning, staffing,
-- and marketing budgets. If Q4 is always 2x Q1, you plan accordingly.
--
-- TECHNIQUE: Group by year + month/quarter, use LAG() window
-- function to compute month-over-month and quarter-over-quarter
-- growth rates. This lets you spot accelerating vs decelerating
-- trends, not just raw numbers.
-- ============================================================

-- Monthly trend with MoM growth
WITH monthly_revenue AS (
    SELECT
        order_year,
        order_month,
        ROUND(SUM("Sales"), 2)     AS monthly_revenue,
        COUNT(DISTINCT "Order ID") AS monthly_orders,
        ROUND(AVG("Sales"), 2)     AS avg_order_value
    FROM sales
    GROUP BY order_year, order_month
),
monthly_with_lag AS (
    SELECT
        *,
        LAG(monthly_revenue) OVER (ORDER BY order_year, order_month) AS prev_month_revenue,
        LAG(monthly_orders) OVER (ORDER BY order_year, order_month) AS prev_month_orders
    FROM monthly_revenue
)
SELECT
    order_year,
    order_month,
    monthly_revenue,
    monthly_orders,
    avg_order_value,
    prev_month_revenue,
    -- Month-over-month revenue growth (%)
    CASE
        WHEN prev_month_revenue > 0
        THEN ROUND((monthly_revenue - prev_month_revenue) / prev_month_revenue * 100, 1)
        ELSE NULL
    END AS mom_growth_pct,
    -- MoM order count growth (%)
    CASE
        WHEN prev_month_orders > 0
        THEN ROUND((monthly_orders - prev_month_orders) * 1.0 / prev_month_orders * 100, 1)
        ELSE NULL
    END AS mom_order_growth_pct
FROM monthly_with_lag
ORDER BY order_year, order_month;


-- Quarterly summary (for the dashboard's quarterly view)
SELECT
    order_year,
    order_quarter,
    ROUND(SUM("Sales"), 2)          AS quarterly_revenue,
    COUNT(DISTINCT "Order ID")      AS quarterly_orders,
    ROUND(SUM("Profit"), 2)         AS quarterly_profit,
    ROUND(SUM("Profit") / SUM("Sales") * 100, 1) AS quarterly_margin_pct
FROM sales
GROUP BY order_year, order_quarter
ORDER BY order_year, order_quarter;
