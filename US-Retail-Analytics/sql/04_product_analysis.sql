-- 04_product_analysis.sql
-- Category, sub-category and product performance, plus discount effect.
-- Products are grouped by product_name because a few product_ids map to two names.
USE superstore;

-- Q1. Sales, profit and margin by category.
SELECT category,
       ROUND(SUM(sales), 0)  AS sales,
       ROUND(SUM(profit), 0) AS profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 1) AS margin_pct
FROM order_items
GROUP BY category
ORDER BY profit DESC;

-- Q2. Sub-category profit, best to worst. Negative margin = loses money overall.
SELECT category, sub_category,
       ROUND(SUM(sales), 0)  AS sales,
       ROUND(SUM(profit), 0) AS profit,
       ROUND(SUM(profit) / SUM(sales) * 100, 1) AS margin_pct
FROM order_items
GROUP BY category, sub_category
ORDER BY profit DESC;

-- Q3. Top 10 products by profit.
SELECT product_name, ROUND(SUM(sales), 0) AS sales, ROUND(SUM(profit), 0) AS profit
FROM order_items
GROUP BY product_name
ORDER BY SUM(profit) DESC
LIMIT 10;

-- Q4. Ten worst products by profit (the biggest money losers).
SELECT product_name, ROUND(SUM(sales), 0) AS sales, ROUND(SUM(profit), 0) AS profit,
       ROUND(AVG(discount) * 100, 0) AS avg_discount_pct
FROM order_items
GROUP BY product_name
ORDER BY SUM(profit) ASC
LIMIT 10;

-- Q5. How many products lose money overall, and how much do they lose?
-- Subquery in FROM: first get profit per product, then count the negative ones.
SELECT COUNT(*) AS loss_making_products,
       ROUND(SUM(total_profit), 0) AS combined_loss
FROM (
    SELECT product_name, SUM(profit) AS total_profit
    FROM order_items
    GROUP BY product_name
) p
WHERE total_profit < 0;

-- Q6. High sales but weak profit: products in the top 20% by sales whose margin is under 5%.
WITH prod AS (
    SELECT product_name,
           SUM(sales) AS sales,
           SUM(profit) AS profit,
           NTILE(5) OVER (ORDER BY SUM(sales) DESC) AS sales_bucket
    FROM order_items
    GROUP BY product_name
)
SELECT product_name, ROUND(sales, 0) AS sales, ROUND(profit, 0) AS profit,
       ROUND(profit / sales * 100, 1) AS margin_pct
FROM prod
WHERE sales_bucket = 1 AND profit / sales < 0.05
ORDER BY sales DESC
LIMIT 15;

-- Q7. Discount bands: how do sales, profit and loss-making lines change as discount rises?
SELECT
    CASE
        WHEN discount = 0    THEN '1. No discount'
        WHEN discount <= 0.10 THEN '2. Up to 10%'
        WHEN discount <= 0.20 THEN '3. 11-20%'
        WHEN discount <= 0.30 THEN '4. 21-30%'
        WHEN discount <= 0.50 THEN '5. 31-50%'
        ELSE                       '6. Over 50%'
    END AS discount_band,
    COUNT(*) AS line_count,
    ROUND(SUM(sales), 0)  AS sales,
    ROUND(SUM(profit), 0) AS profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 1) AS margin_pct,
    ROUND(SUM(profit < 0) / COUNT(*) * 100, 1) AS pct_lines_losing
FROM order_items
GROUP BY discount_band
ORDER BY discount_band;

-- Q8. Average discount by sub-category (which sub-categories are discounted hardest?).
SELECT sub_category,
       ROUND(AVG(discount) * 100, 1) AS avg_discount_pct,
       ROUND(SUM(profit) / SUM(sales) * 100, 1) AS margin_pct
FROM order_items
GROUP BY sub_category
ORDER BY avg_discount_pct DESC;
