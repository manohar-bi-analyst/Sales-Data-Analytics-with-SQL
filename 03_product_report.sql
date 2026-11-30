/*
===========================================
Script:   03_product_report.sql
Purpose:  Reusable view consolidating product-level metrics: sales,
          quantity, orders, customers, lifespan, performance segment
          and recency
Tables:   fact_sales, dim_products
Database: MySQL 8.0
Notes:    Recency is measured from the last order date in the data
          (not CURDATE()), so results are reproducible.
===========================================
*/

USE datawarehouseanalytics;

DROP VIEW IF EXISTS product_report;

CREATE VIEW product_report AS
WITH base_query AS (
    SELECT
        p.product_name,
        p.category,
        p.subcategory,
        f.customer_key,
        f.order_date,
        f.quantity,
        f.sales_amount,
        f.order_number
    FROM fact_sales f
    LEFT JOIN dim_products p
        ON f.product_key = p.product_key
),
product_aggregates AS (
    SELECT
        product_name,
        category,
        subcategory,
        SUM(sales_amount)                AS total_sales,
        SUM(quantity)                    AS total_quantity,
        COUNT(DISTINCT order_number)     AS total_orders,
        COUNT(DISTINCT customer_key)     AS total_customers,
        TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan,
        MAX(order_date)                  AS last_order
    FROM base_query
    GROUP BY product_name, category, subcategory
)
SELECT
    product_name,
    category,
    subcategory,
    total_sales,
    total_quantity,
    total_orders,
    total_customers,
    lifespan,
    CASE
        WHEN total_sales < 5000   THEN 'Low-performers'
        WHEN total_sales <= 20000 THEN 'Mid-Range'
        ELSE 'High-performers'
    END AS product_segment,
    TIMESTAMPDIFF(MONTH, last_order, (SELECT MAX(order_date) FROM fact_sales)) AS recency_in_months
FROM product_aggregates;

-- Example usage ---------------------------------------------------------

-- Top 10 products by sales
SELECT * FROM product_report ORDER BY total_sales DESC LIMIT 10;

-- Products per performance segment
SELECT
    product_segment,
    COUNT(*)         AS total_products,
    SUM(total_sales) AS total_sales
FROM product_report
GROUP BY product_segment
ORDER BY total_sales DESC;

-- Products with no sale in the last 6 months of the data
SELECT product_name, category, recency_in_months
FROM product_report
WHERE recency_in_months >= 6
ORDER BY recency_in_months DESC;
