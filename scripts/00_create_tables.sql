/*
===========================================
Script:   00_create_tables.sql
Purpose:  Create the database and load the three CSV files
          (star schema: 1 fact table, 2 dimension tables)
Tables:   fact_sales, dim_customers, dim_products
Database: MySQL 8.0
Note:     Blank CSV cells are loaded as NULL.
          LOAD DATA LOCAL needs: SET GLOBAL local_infile = 1;
          and the client option OPT_LOCAL_INFILE=1 (Workbench: Advanced
          connection tab). Adjust file paths to your machine.
===========================================
*/

CREATE DATABASE IF NOT EXISTS datawarehouseanalytics;
USE datawarehouseanalytics;

DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_customers;
DROP TABLE IF EXISTS dim_products;

CREATE TABLE dim_customers (
    customer_key    INT PRIMARY KEY,
    customer_id     INT,
    customer_number VARCHAR(20),
    first_name      VARCHAR(50),
    last_name       VARCHAR(50),
    country         VARCHAR(50),
    marital_status  VARCHAR(20),
    gender          VARCHAR(20),
    birthdate       DATE,
    create_date     DATE
);

CREATE TABLE dim_products (
    product_key    INT PRIMARY KEY,
    product_id     INT,
    product_number VARCHAR(30),
    product_name   VARCHAR(100),
    category_id    VARCHAR(10),
    category       VARCHAR(50),
    subcategory    VARCHAR(50),
    maintenance    VARCHAR(10),
    cost           INT,
    product_line   VARCHAR(30),
    start_date     DATE
);

CREATE TABLE fact_sales (
    order_number  VARCHAR(20),
    product_key   INT,
    customer_key  INT,
    order_date    DATE,
    shipping_date DATE,
    due_date      DATE,
    sales_amount  INT,
    quantity      INT,
    price         INT
);

LOAD DATA LOCAL INFILE 'datasets/dim_customers.csv'
INTO TABLE dim_customers
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_key, customer_id, customer_number, first_name, last_name,
 @country, marital_status, @gender, @birthdate, create_date)
SET country   = NULLIF(@country, ''),
    gender    = NULLIF(@gender, ''),
    birthdate = NULLIF(@birthdate, '');

LOAD DATA LOCAL INFILE 'datasets/dim_products.csv'
INTO TABLE dim_products
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_key, product_id, product_number, product_name, category_id,
 @category, @subcategory, @maintenance, cost, @product_line, start_date)
SET category     = NULLIF(@category, ''),
    subcategory  = NULLIF(@subcategory, ''),
    maintenance  = NULLIF(@maintenance, ''),
    product_line = NULLIF(@product_line, '');

LOAD DATA LOCAL INFILE 'datasets/fact_sales.csv'
INTO TABLE fact_sales
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_number, product_key, customer_key, @order_date, shipping_date,
 due_date, sales_amount, quantity, price)
SET order_date = NULLIF(@order_date, '');

-- Sanity check: expected 60398 / 18484 / 295
SELECT
    (SELECT COUNT(*) FROM fact_sales)    AS fact_rows,
    (SELECT COUNT(*) FROM dim_customers) AS customers,
    (SELECT COUNT(*) FROM dim_products)  AS products;
