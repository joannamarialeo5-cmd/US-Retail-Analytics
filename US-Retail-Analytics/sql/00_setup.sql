-- 00_setup.sql
-- Creates the database, loads the cleaned CSV into a staging table,
-- then splits it into three normal tables so joins mean something.
--
--   customers (1) ---< orders (1) ---< order_items
--
-- Run order: this file first, then the others in numeric order.

CREATE DATABASE IF NOT EXISTS superstore;
USE superstore;

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS stg_superstore;

-- 1) staging table: same shape as the cleaned CSV
CREATE TABLE stg_superstore (
    row_id         INT PRIMARY KEY,
    order_id       VARCHAR(20),
    order_date     DATE,
    ship_date      DATE,
    ship_mode      VARCHAR(20),
    customer_id    VARCHAR(20),
    customer_name  VARCHAR(60),
    segment        VARCHAR(20),
    city           VARCHAR(60),
    state          VARCHAR(40),
    postal_code    CHAR(5),          -- text, so leading zeros survive
    region         VARCHAR(10),
    product_id     VARCHAR(30),
    category       VARCHAR(30),
    sub_category   VARCHAR(30),
    product_name   VARCHAR(255),
    sales          DECIMAL(12,4),
    quantity       INT,
    discount       DECIMAL(4,2),
    profit         DECIMAL(12,4),
    ship_days      INT,
    order_year     INT,
    order_month    INT,
    order_quarter  INT
);

-- Load the CSV. Change the path to wherever you saved it.
-- If LOAD DATA is blocked on your machine, use Workbench instead:
-- right-click the table > Table Data Import Wizard > pick the CSV.
LOAD DATA LOCAL INFILE 'data/cleaned/superstore_us_clean.csv'
INTO TABLE stg_superstore
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

-- 2) customers: one row per customer
CREATE TABLE customers (
    customer_id    VARCHAR(20) PRIMARY KEY,
    customer_name  VARCHAR(60),
    segment        VARCHAR(20)
);
INSERT INTO customers
SELECT DISTINCT customer_id, customer_name, segment
FROM stg_superstore;

-- 3) orders: one row per order (checked in Python: each order has one customer,
--    one date pair, one ship mode and one delivery address)
CREATE TABLE orders (
    order_id     VARCHAR(20) PRIMARY KEY,
    order_date   DATE,
    ship_date    DATE,
    ship_mode    VARCHAR(20),
    customer_id  VARCHAR(20),
    city         VARCHAR(60),
    state        VARCHAR(40),
    postal_code  CHAR(5),
    region       VARCHAR(10),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
INSERT INTO orders
SELECT DISTINCT order_id, order_date, ship_date, ship_mode, customer_id,
       city, state, postal_code, region
FROM stg_superstore;

-- 4) order_items: one row per product line (this is the original row grain)
CREATE TABLE order_items (
    row_id        INT PRIMARY KEY,
    order_id      VARCHAR(20),
    product_id    VARCHAR(30),
    product_name  VARCHAR(255),
    category      VARCHAR(30),
    sub_category  VARCHAR(30),
    sales         DECIMAL(12,4),
    quantity      INT,
    discount      DECIMAL(4,2),
    profit        DECIMAL(12,4),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);
INSERT INTO order_items
SELECT row_id, order_id, product_id, product_name, category, sub_category,
       sales, quantity, discount, profit
FROM stg_superstore;

-- 5) sanity checks: these should all line up
SELECT COUNT(*) AS staging_rows      FROM stg_superstore;
SELECT COUNT(*) AS order_item_rows   FROM order_items;
SELECT COUNT(*) AS order_rows        FROM orders;
SELECT COUNT(*) AS customer_rows     FROM customers;
SELECT ROUND(SUM(sales),2) AS stg_sales FROM stg_superstore;
SELECT ROUND(SUM(sales),2) AS items_sales FROM order_items;
