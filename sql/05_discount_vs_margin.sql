-- ============================================================
-- QUERY 5: Average Discount vs Profit Margin Relationship
-- ============================================================
-- BUSINESS QUESTION: "Is there a threshold where discounts start
--                    destroying profitability? At what discount
--                    level do we stop making money?"
--
-- WHY THIS MATTERS: This is the money question for any retailer.
-- Giving 10% off might boost volume enough to increase total profit.
-- Giving 50% off might sell more but lose money on every unit.
-- Finding the "sweet spot" directly impacts pricing strategy.
--
-- TECHNIQUE: Bin discounts into bands, compute average margin
-- per band. Also show a continuous view (per discount level)
-- to find the exact inflection point. Uses CASE for banding
-- and GROUP BY for aggregation.
-- ============================================================

-- Approach 1: Discount bands (binned view)
SELECT
    CASE
        WHEN "Discount" = 0            THEN '0% (No Discount)'
        WHEN "Discount" <= 0.1         THEN '1-10%'
        WHEN "Discount" <= 0.2         THEN '11-20%'
        WHEN "Discount" <= 0.3         THEN '21-30%'
        WHEN "Discount" <= 0.5         THEN '31-50%'
        ELSE                               '50%+'
    END AS discount_band,
    COUNT(*)                            AS num_transactions,
    ROUND(AVG("Sales"), 2)             AS avg_sale_amount,
    ROUND(AVG("Profit"), 2)            AS avg_profit,
    ROUND(AVG("profit_margin"), 4)     AS avg_profit_margin,
    -- How many transactions are actually loss-making?
    SUM(CASE WHEN "Profit" < 0 THEN 1 ELSE 0 END) AS loss_transactions,
    ROUND(
        SUM(CASE WHEN "Profit" < 0 THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        1
    ) AS loss_rate_pct
FROM sales
GROUP BY discount_band
ORDER BY MIN("Discount");


-- Approach 2: Each distinct discount value (continuous view)
-- This shows the exact inflection point
SELECT
    "Discount",
    COUNT(*)                        AS num_transactions,
    ROUND(AVG("Sales"), 2)         AS avg_sale_amount,
    ROUND(AVG("Profit"), 2)        AS avg_profit,
    ROUND(AVG("profit_margin"), 4) AS avg_profit_margin,
    SUM(CASE WHEN "Profit" < 0 THEN 1 ELSE 0 END) AS loss_count
FROM sales
GROUP BY "Discount"
ORDER BY "Discount";


-- Approach 3: By Category + Discount band
-- Some categories tolerate higher discounts (high-margin items)
SELECT
    "Category",
    CASE
        WHEN "Discount" = 0            THEN 'No Discount'
        WHEN "Discount" <= 0.2         THEN 'Low (<=20%)'
        WHEN "Discount" <= 0.5         THEN 'Medium (21-50%)'
        ELSE                               'High (>50%)'
    END AS discount_band,
    COUNT(*)                           AS transactions,
    ROUND(AVG("profit_margin"), 4)    AS avg_margin,
    ROUND(SUM("Profit"), 2)           AS total_profit
FROM sales
GROUP BY "Category", discount_band
ORDER BY "Category", MIN("Discount");
