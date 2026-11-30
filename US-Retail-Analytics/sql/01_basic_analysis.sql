-- 01_basic_analysis.sql
-- Basic SQL: SELECT, WHERE, GROUP BY, ORDER BY, DISTINCT, LIMIT, simple CASE.
USE superstore;

-- Q1. Headline numbers for the business.
-- Orders and customers are counted with DISTINCT because one order has many lines.
SELECT
    ROUND(SUM(sales), 2)                         AS total_sales,
    ROUND(SUM(profit), 2)                        AS total_profit,
    ROUND(SUM(profit) / SUM(sales) * 100, 2)     AS profit_margin_pct,
    COUNT(DISTINCT order_id)                     AS total_orders,
    (SELECT COUNT(*) FROM customers)             AS total_customers,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM order_items;

-- Q2. What does the data cover? (date range, number of states, products)
SELECT MIN(order_date) AS first_order, MAX(order_date) AS last_order,
       COUNT(DISTINCT state) AS states
FROM orders;

SELECT COUNT(DISTINCT product_name) AS distinct_products FROM order_items;

-- Q3. Which shipping modes are used, and how often?
SELECT ship_mode, COUNT(*) AS orders,
       ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM orders), 1) AS pct_of_orders
FROM orders
GROUP BY ship_mode
ORDER BY orders DESC;

-- Q4. Ten biggest single order lines by sales. LIMIT keeps the output small.
SELECT order_id, product_name, sales, profit
FROM order_items
ORDER BY sales DESC
LIMIT 10;

-- Q5. How many lines lose money? WHERE filters rows BEFORE grouping.
SELECT COUNT(*) AS loss_lines,
       ROUND(SUM(profit), 2) AS total_loss
FROM order_items
WHERE profit < 0;

-- Q6. Label every order line by size with CASE, then count each label.
SELECT
    CASE
        WHEN sales < 50   THEN '1. Small (<50)'
        WHEN sales < 250  THEN '2. Medium (50-250)'
        WHEN sales < 1000 THEN '3. Large (250-1000)'
        ELSE                   '4. Very large (1000+)'
    END AS line_size,
    COUNT(*) AS line_count,
    ROUND(SUM(sales), 0) AS sales,
    ROUND(SUM(profit), 0) AS profit
FROM order_items
GROUP BY line_size
ORDER BY line_size;

-- Q7. Which customers are in each segment? (GROUP BY on the small customers table)
SELECT segment, COUNT(*) AS customers
FROM customers
GROUP BY segment;
