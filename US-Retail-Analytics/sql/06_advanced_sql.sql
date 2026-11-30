-- 06_advanced_sql.sql
-- Window functions: ROW_NUMBER, RANK, DENSE_RANK, LAG, LEAD, running totals, partitions.
USE superstore;

-- Q1. Top 3 products by profit inside each category.
-- RANK() restarts for every category because of PARTITION BY.
WITH product_profit AS (
    SELECT category, product_name, SUM(profit) AS profit
    FROM order_items
    GROUP BY category, product_name
),
ranked AS (
    SELECT category, product_name, ROUND(profit, 0) AS profit,
           RANK() OVER (PARTITION BY category ORDER BY profit DESC) AS rnk
    FROM product_profit
)
SELECT * FROM ranked WHERE rnk <= 3 ORDER BY category, rnk;

-- Q2. ROW_NUMBER vs RANK vs DENSE_RANK on data that HAS ties: customers ranked by number of orders.
-- Many customers share the same order count, so the three functions behave differently:
--   ROW_NUMBER  1,2,3,4,5 ...  (always unique, ties broken arbitrarily)
--   RANK        1,1,3,3,3 ...  (ties share a number, next number is skipped)
--   DENSE_RANK  1,1,2,2,2 ...  (ties share a number, nothing skipped)
SELECT customer_id, COUNT(*) AS orders,
       ROW_NUMBER() OVER (ORDER BY COUNT(*) DESC) AS row_num,
       RANK()       OVER (ORDER BY COUNT(*) DESC) AS rnk,
       DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS dense_rnk
FROM orders
GROUP BY customer_id
ORDER BY orders DESC, customer_id
LIMIT 14;

-- Q3. Best customer in each segment (ROW_NUMBER, then keep row 1).
WITH cust AS (
    SELECT c.segment, c.customer_name, SUM(i.sales) AS sales
    FROM order_items i
    JOIN orders o    ON o.order_id = i.order_id
    JOIN customers c ON c.customer_id = o.customer_id
    GROUP BY c.segment, c.customer_id, c.customer_name
)
SELECT segment, customer_name, ROUND(sales, 0) AS sales
FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY segment ORDER BY sales DESC) AS rn
    FROM cust
) t
WHERE rn = 1;

-- Q4. Running total of sales inside each year (partition by year, order by month).
WITH monthly AS (
    SELECT YEAR(o.order_date) AS yr, MONTH(o.order_date) AS mth, SUM(i.sales) AS sales
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY YEAR(o.order_date), MONTH(o.order_date)
)
SELECT yr, mth, ROUND(sales, 0) AS sales,
       ROUND(SUM(sales) OVER (PARTITION BY yr ORDER BY mth), 0) AS ytd_sales
FROM monthly
WHERE mth IN (3, 6, 9, 12)          -- quarter ends only, to keep the output short
ORDER BY yr, mth;

-- Q5. 3-month moving average of sales, to smooth the spiky monthly line.
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS ym, SUM(i.sales) AS sales
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT ym, ROUND(sales, 0) AS sales,
       ROUND(AVG(sales) OVER (ORDER BY ym ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 0) AS moving_avg_3m
FROM monthly
ORDER BY ym
LIMIT 12;

-- Q6. For each customer, the gap between consecutive orders and the NEXT order date (LAG + LEAD).
-- Shown for one customer to keep it readable.
SELECT order_id, order_date,
       LAG(order_date)  OVER (ORDER BY order_date) AS previous_order,
       LEAD(order_date) OVER (ORDER BY order_date) AS next_order,
       DATEDIFF(order_date, LAG(order_date) OVER (ORDER BY order_date)) AS days_since_previous
FROM orders
WHERE customer_id = 'AB-10105'
ORDER BY order_date;

-- Q7. Pareto check: what share of sales do the top 20% of customers bring in?
WITH cust AS (
    SELECT o.customer_id, SUM(i.sales) AS sales
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY o.customer_id
),
ranked AS (
    SELECT customer_id, sales,
           NTILE(5) OVER (ORDER BY sales DESC) AS quintile
    FROM cust
)
SELECT quintile, COUNT(*) AS customers,
       ROUND(SUM(sales), 0) AS sales,
       ROUND(SUM(sales) / SUM(SUM(sales)) OVER () * 100, 1) AS pct_of_sales
FROM ranked
GROUP BY quintile
ORDER BY quintile;

-- Q8. States ranked by profit WITHIN their region, flagging the worst state in each region.
WITH st AS (
    SELECT o.region, o.state, SUM(i.profit) AS profit
    FROM order_items i
    JOIN orders o ON o.order_id = i.order_id
    GROUP BY o.region, o.state
)
SELECT region, state, ROUND(profit, 0) AS profit
FROM (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY region ORDER BY profit ASC) AS worst_rank
    FROM st
) t
WHERE worst_rank = 1;
