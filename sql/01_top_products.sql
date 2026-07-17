-- ============================================================
-- QUERY 1: Top 10 Products by Revenue and by Profit
-- ============================================================
-- BUSINESS QUESTION: "Which products generate the most revenue?
--                    Which ones are actually the most profitable?"
--
-- WHY THIS MATTERS: Top revenue ≠ top profit. A product can sell
-- a lot but have low margins (or even lose money after discounts).
-- Stakeholders need to know where to focus inventory spend.
--
-- TECHNIQUE: Aggregate by Product Name, rank with RANK() window
-- function, filter to top 10. Two separate CTEs for revenue
-- vs profit ranking so we can compare side by side.
-- ============================================================

WITH revenue_ranked AS (
    SELECT
        "Product Name",
        "Category",
        "Sub-Category",
        ROUND(SUM("Sales"), 2)       AS total_revenue,
        SUM("Quantity")              AS total_units_sold,
        ROUND(AVG("profit_margin"), 4) AS avg_profit_margin,
        RANK() OVER (ORDER BY SUM("Sales") DESC) AS revenue_rank
    FROM sales
    GROUP BY "Product Name", "Category", "Sub-Category"
),
profit_ranked AS (
    SELECT
        "Product Name",
        ROUND(SUM("Profit"), 2)      AS total_profit,
        RANK() OVER (ORDER BY SUM("Profit") DESC) AS profit_rank
    FROM sales
    GROUP BY "Product Name"
)
SELECT
    r.revenue_rank,
    r."Product Name",
    r."Category",
    r."Sub-Category",
    r.total_revenue,
    r.total_units_sold,
    r.avg_profit_margin,
    p.total_profit,
    p.profit_rank,
    -- Show the gap between revenue rank and profit rank
    -- A large gap means "sells a lot but isn't very profitable"
    r.revenue_rank - p.profit_rank AS rank_gap
FROM revenue_ranked r
JOIN profit_ranked p ON r."Product Name" = p."Product Name"
WHERE r.revenue_rank <= 10 OR p.profit_rank <= 10
ORDER BY r.revenue_rank;
