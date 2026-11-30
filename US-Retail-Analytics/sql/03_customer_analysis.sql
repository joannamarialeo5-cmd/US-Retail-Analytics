-- 03_customer_analysis.sql
-- Customer questions and RFM segmentation in SQL.
USE superstore;

-- Q1. Which customer segment brings in the most sales and profit?
-- JOIN chain: order_items -> orders -> customers
SELECT c.segment,
       COUNT(DISTINCT c.customer_id) AS customers,
       COUNT(DISTINCT o.order_id)    AS orders,
       ROUND(SUM(i.sales), 0)        AS sales,
       ROUND(SUM(i.profit), 0)       AS profit,
       ROUND(SUM(i.sales) / COUNT(DISTINCT c.customer_id), 0) AS sales_per_customer
FROM order_items i
JOIN orders o    ON o.order_id = i.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.segment
ORDER BY sales DESC;

-- Q2. Top 10 customers by sales.
SELECT c.customer_id, c.customer_name, c.segment,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(i.sales), 0)     AS sales,
       ROUND(SUM(i.profit), 0)    AS profit
FROM order_items i
JOIN orders o    ON o.order_id = i.order_id
JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.segment
ORDER BY sales DESC
LIMIT 10;

-- Q3. How many orders does a typical customer place? (distribution)
-- Inner query = orders per customer; outer query = how many customers have each count.
SELECT orders_placed, COUNT(*) AS customers
FROM (
    SELECT customer_id, COUNT(*) AS orders_placed
    FROM orders
    GROUP BY customer_id
) t
GROUP BY orders_placed
ORDER BY orders_placed;

-- Q4. Customers who never bought? LEFT JOIN from customers keeps people with no orders.
-- (In this data everyone has at least one order, so the answer is 0 - still a good check.)
SELECT COUNT(*) AS customers_without_orders
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q5. Average days between a customer's orders (customers with 2+ orders).
-- LAG gives the previous order date for the same customer.
WITH ordered AS (
    SELECT customer_id, order_date,
           LAG(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_date
    FROM orders
)
SELECT ROUND(AVG(DATEDIFF(order_date, prev_date)), 1) AS avg_days_between_orders,
       COUNT(*) AS gaps_measured
FROM ordered
WHERE prev_date IS NOT NULL;

-- Q6. RFM table.
-- Analysis date = last order date in the data + 1 day (the data ends 2014-12-31,
-- so using today's date would make everyone look like they left years ago).
-- R = days since last order (smaller is better)
-- F = number of distinct orders
-- M = total sales
-- Each is cut into 5 equal groups with NTILE(5). 5 = best.
-- customer_id is added to every ORDER BY so ties are broken the same way every run
-- (and the same way the Python notebook breaks them).
WITH rfm_base AS (
    SELECT c.customer_id, c.customer_name,
           DATEDIFF((SELECT MAX(order_date) FROM orders) + INTERVAL 1 DAY, MAX(o.order_date)) AS recency_days,
           COUNT(DISTINCT o.order_id) AS frequency,
           SUM(i.sales)               AS monetary
    FROM customers c
    JOIN orders o      ON o.customer_id = c.customer_id
    JOIN order_items i ON i.order_id = o.order_id
    GROUP BY c.customer_id, c.customer_name
),
rfm_scored AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency_days DESC, customer_id) AS r_score,   -- most recent buyers get 5
           NTILE(5) OVER (ORDER BY frequency ASC, customer_id)     AS f_score,
           NTILE(5) OVER (ORDER BY monetary ASC, customer_id)      AS m_score
    FROM rfm_base
),
rfm_segments AS (
    SELECT *,
           CASE
               WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
               WHEN f_score >= 4 AND m_score >= 4                  THEN 'Loyal / High value'
               WHEN r_score >= 4 AND f_score <= 2                  THEN 'Recent, low frequency'
               WHEN r_score <= 2 AND (f_score >= 4 OR m_score >= 4) THEN 'At risk (valuable, gone quiet)'
               WHEN r_score <= 2                                   THEN 'Lapsed'
               ELSE 'Regular'
           END AS segment_name
    FROM rfm_scored
)
SELECT segment_name,
       COUNT(*) AS customers,
       ROUND(AVG(recency_days), 0) AS avg_recency_days,
       ROUND(AVG(frequency), 1)    AS avg_orders,
       ROUND(SUM(monetary), 0)     AS total_sales,
       ROUND(SUM(monetary) / (SELECT SUM(sales) FROM order_items) * 100, 1) AS pct_of_sales
FROM rfm_segments
GROUP BY segment_name
ORDER BY total_sales DESC;
