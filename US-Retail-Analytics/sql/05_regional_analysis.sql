-- 05_regional_analysis.sql
-- Region, state and shipping performance.
USE superstore;

-- Q1. Region sales, profit, margin.
SELECT o.region,
       ROUND(SUM(i.sales), 0)  AS sales,
       ROUND(SUM(i.profit), 0) AS profit,
       ROUND(SUM(i.profit) / SUM(i.sales) * 100, 1) AS margin_pct,
       COUNT(DISTINCT o.order_id) AS orders
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
GROUP BY o.region
ORDER BY sales DESC;

-- Q2. Top 10 states by sales, with their profit.
SELECT o.state,
       ROUND(SUM(i.sales), 0)  AS sales,
       ROUND(SUM(i.profit), 0) AS profit,
       ROUND(SUM(i.profit) / SUM(i.sales) * 100, 1) AS margin_pct
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
GROUP BY o.state
ORDER BY sales DESC
LIMIT 10;

-- Q3. States that lose money overall.
SELECT o.state,
       ROUND(SUM(i.sales), 0)  AS sales,
       ROUND(SUM(i.profit), 0) AS profit,
       ROUND(AVG(i.discount) * 100, 1) AS avg_discount_pct
FROM order_items i
JOIN orders o ON o.order_id = i.order_id
GROUP BY o.state
HAVING SUM(i.profit) < 0
ORDER BY profit ASC;

-- Q4. Customer segment x region: sales and margin.
SELECT o.region, c.segment,
       ROUND(SUM(i.sales), 0)  AS sales,
       ROUND(SUM(i.profit) / SUM(i.sales) * 100, 1) AS margin_pct
FROM order_items i
JOIN orders o    ON o.order_id = i.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY o.region, c.segment
ORDER BY o.region, sales DESC;

-- Q5. Shipping mode: how many orders and how long does it take?
-- Duration = ship_date - order_date. The data has no promised delivery date,
-- so this is shipping time, NOT "delay".
SELECT ship_mode,
       COUNT(*) AS orders,
       ROUND(AVG(DATEDIFF(ship_date, order_date)), 2) AS avg_ship_days,
       MIN(DATEDIFF(ship_date, order_date)) AS min_days,
       MAX(DATEDIFF(ship_date, order_date)) AS max_days
FROM orders
GROUP BY ship_mode
ORDER BY avg_ship_days;

-- Q6. Does shipping time differ by region?
SELECT region,
       ROUND(AVG(DATEDIFF(ship_date, order_date)), 2) AS avg_ship_days
FROM orders
GROUP BY region
ORDER BY avg_ship_days;

-- Q7. Ship mode by region (share of orders) - is the mix different anywhere?
SELECT region, ship_mode,
       COUNT(*) AS orders,
       ROUND(COUNT(*) * 100 / SUM(COUNT(*)) OVER (PARTITION BY region), 1) AS pct_in_region
FROM orders
GROUP BY region, ship_mode
ORDER BY region, orders DESC;
