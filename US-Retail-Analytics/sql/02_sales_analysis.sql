-- 02_sales_analysis.sql
-- Sales over time. Uses JOIN, date functions, CTEs, LAG and running totals.
USE superstore;

-- Q1. Yearly sales, profit and growth.
-- The CTE builds one row per year, then LAG pulls last year's number onto the same row.
WITH yearly AS (
    SELECT YEAR(o.order_date) AS yr,
           SUM(i.sales)  AS sales,
           SUM(i.profit) AS profit
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY YEAR(o.order_date)
)
SELECT yr,
       ROUND(sales, 0)  AS sales,
       ROUND(profit, 0) AS profit,
       ROUND(profit / sales * 100, 1) AS margin_pct,
       ROUND((sales - LAG(sales) OVER (ORDER BY yr)) / LAG(sales) OVER (ORDER BY yr) * 100, 1) AS sales_growth_pct
FROM yearly
ORDER BY yr;

-- Q2. Quarterly sales (all years combined) to see which quarter is strongest.
SELECT QUARTER(o.order_date) AS quarter,
       ROUND(SUM(i.sales), 0) AS sales,
       ROUND(SUM(i.profit), 0) AS profit
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
GROUP BY QUARTER(o.order_date)
ORDER BY quarter;

-- Q3. Which calendar months sell the most, across all years?
SELECT MONTH(o.order_date) AS month_no,
       MONTHNAME(o.order_date) AS month_name,
       ROUND(SUM(i.sales), 0) AS sales
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
GROUP BY MONTH(o.order_date), MONTHNAME(o.order_date)
ORDER BY sales DESC;

-- Q4. Month-by-month sales with month-over-month change and a running total.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS ym,
           SUM(i.sales) AS sales
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT ym,
       ROUND(sales, 0) AS sales,
       ROUND((sales - LAG(sales) OVER (ORDER BY ym)) / LAG(sales) OVER (ORDER BY ym) * 100, 1) AS mom_pct,
       ROUND(SUM(sales) OVER (ORDER BY ym), 0) AS running_total
FROM monthly
ORDER BY ym;

-- Q5. Same month, previous year: year-over-year for each month.
-- LAG(.., 12) looks 12 rows back, which works because every month is present.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS ym,
           SUM(i.sales) AS sales
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT ym, ROUND(sales, 0) AS sales,
       ROUND((sales - LAG(sales, 12) OVER (ORDER BY ym)) / LAG(sales, 12) OVER (ORDER BY ym) * 100, 1) AS yoy_pct
FROM monthly
ORDER BY ym;

-- Q6. Share of total sales by category.
SELECT category,
       ROUND(SUM(sales), 0) AS sales,
       ROUND(SUM(sales) / SUM(SUM(sales)) OVER () * 100, 1) AS pct_of_sales,
       ROUND(SUM(profit), 0) AS profit
FROM order_items
GROUP BY category
ORDER BY sales DESC;
