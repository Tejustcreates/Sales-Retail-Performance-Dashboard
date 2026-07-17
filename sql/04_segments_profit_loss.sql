-- ============================================================
-- QUERY 4: Customer Segments — Profit vs Loss Contributors
-- ============================================================
-- BUSINESS QUESTION: "Which customer segments (Consumer, Corporate,
--                    Home Office) are driving profit vs losses?
--                    Within each segment, which sub-categories drag
--                    down overall profitability?"
--
-- WHY THIS MATTERS: Not all revenue is good revenue. If Consumer
-- segment brings 70% of sales but 40% of profit, that's a
-- margin problem. Identifying loss-making sub-categories within
-- segments lets you target discounts or discontinue products.
--
-- TECHNIQUE: Two-level aggregation (segment → sub-category),
-- calculated contribution percentages using window functions,
-- flagged profitable vs loss-making rows.
-- ============================================================

-- Level 1: Segment-level summary
SELECT
    "Segment",
    COUNT(DISTINCT "Order ID")                   AS total_orders,
    COUNT(DISTINCT "Customer ID")                AS unique_customers,
    ROUND(SUM("Sales"), 2)                       AS total_revenue,
    ROUND(SUM("Profit"), 2)                      AS total_profit,
    ROUND(AVG("profit_margin"), 4)               AS avg_profit_margin,
    -- What % of total revenue does this segment represent?
    ROUND(SUM("Sales") / SUM(SUM("Sales")) OVER () * 100, 1) AS revenue_share_pct,
    -- What % of total profit does this segment represent?
    ROUND(SUM("Profit") / SUM(SUM("Profit")) OVER () * 100, 1) AS profit_share_pct
FROM sales
GROUP BY "Segment"
ORDER BY total_profit DESC;


-- Level 2: Segment × Sub-Category breakdown
-- This shows WHERE within each segment the losses come from
WITH segment_subcat AS (
    SELECT
        "Segment",
        "Sub-Category",
        ROUND(SUM("Sales"), 2)    AS revenue,
        ROUND(SUM("Profit"), 2)   AS profit,
        ROUND(AVG("Discount"), 4) AS avg_discount,
        ROUND(AVG("profit_margin"), 4) AS avg_margin
    FROM sales
    GROUP BY "Segment", "Sub-Category"
)
SELECT
    *,
    -- Flag profitable vs loss-making
    CASE
        WHEN profit > 0 THEN 'Profitable'
        WHEN profit < 0 THEN 'Loss-making'
        ELSE 'Break-even'
    END AS status,
    -- Revenue contribution within segment
    ROUND(revenue / SUM(revenue) OVER (PARTITION BY "Segment") * 100, 1)
        AS revenue_within_segment_pct
FROM segment_subcat
ORDER BY "Segment", profit ASC;  -- Worst performers first within each segment
