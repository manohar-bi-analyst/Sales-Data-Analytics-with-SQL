/*
===========================================
Script:   01_eda_report.sql
Purpose:  Exploratory data analysis: date range, customer ages, key
          measures, and rankings by country, category, product, customer
Tables:   fact_sales, dim_customers, dim_products
Database: MySQL 8.0
===========================================
*/

USE datawarehouseanalytics;

-- Reference date = last order in the data, so results do not change
-- depending on the day the script is run.
SET @ref_date = (SELECT MAX(order_date) FROM fact_sales);

-- 1. First and last order dates
SELECT
    MIN(order_date)                            AS first_order_date,
    MAX(order_date)                            AS last_order_date,
    DATEDIFF(MAX(order_date), MIN(order_date)) AS days_covered
FROM fact_sales;

-- 2. Oldest and youngest customers (age as of the last order date)
SELECT
    MIN(birthdate)                                 AS oldest_birthdate,
    TIMESTAMPDIFF(YEAR, MIN(birthdate), @ref_date) AS oldest_age,
    MAX(birthdate)                                 AS youngest_birthdate,
    TIMESTAMPDIFF(YEAR, MAX(birthdate), @ref_date) AS youngest_age
FROM dim_customers
WHERE birthdate IS NOT NULL;

-- 3. Key measures in one table
SELECT 'Total_Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM fact_sales
UNION ALL
SELECT 'Total_Quantity', SUM(quantity) FROM fact_sales
UNION ALL
SELECT 'Average_Price', ROUND(AVG(price), 2) FROM fact_sales
UNION ALL
SELECT 'Total_Orders', COUNT(DISTINCT order_number) FROM fact_sales
UNION ALL
SELECT 'Total_Products', COUNT(DISTINCT product_key) FROM dim_products
UNION ALL
SELECT 'Total_Customers', COUNT(DISTINCT customer_key) FROM fact_sales;

-- 4. Customers by country
SELECT
    COALESCE(NULLIF(country, ''), 'Unknown') AS country,
    COUNT(customer_key)                      AS total_customers
FROM dim_customers
GROUP BY COALESCE(NULLIF(country, ''), 'Unknown')
ORDER BY total_customers DESC;

-- 5. Customers by gender
SELECT
    COALESCE(NULLIF(gender, ''), 'Unknown') AS gender,
    COUNT(customer_key)                     AS total_customers
FROM dim_customers
GROUP BY COALESCE(NULLIF(gender, ''), 'Unknown');

-- 6. Products by category
SELECT
    COALESCE(NULLIF(category, ''), 'Unknown') AS category,
    COUNT(product_key)                        AS total_products
FROM dim_products
GROUP BY COALESCE(NULLIF(category, ''), 'Unknown')
ORDER BY total_products DESC;

-- 7. Average cost by category
SELECT
    COALESCE(NULLIF(category, ''), 'Unknown') AS category,
    ROUND(AVG(cost), 2)                       AS average_cost
FROM dim_products
GROUP BY COALESCE(NULLIF(category, ''), 'Unknown')
ORDER BY average_cost DESC;

-- 8. Revenue by category
SELECT
    COALESCE(NULLIF(p.category, ''), 'Unknown') AS category,
    SUM(f.sales_amount)                         AS total_sales
FROM fact_sales f
LEFT JOIN dim_products p
    ON f.product_key = p.product_key
GROUP BY COALESCE(NULLIF(p.category, ''), 'Unknown')
ORDER BY total_sales DESC;

-- 9. Revenue by customer
SELECT
    c.customer_key,
    c.first_name,
    c.last_name,
    SUM(f.sales_amount) AS total_sales
FROM fact_sales f
LEFT JOIN dim_customers c
    ON c.customer_key = f.customer_key
GROUP BY c.customer_key, c.first_name, c.last_name
ORDER BY total_sales DESC;

-- 10. Revenue and quantity by country
SELECT
    COALESCE(NULLIF(c.country, ''), 'Unknown') AS country,
    SUM(f.sales_amount)                        AS total_sales,
    SUM(f.quantity)                            AS total_quantity
FROM fact_sales f
LEFT JOIN dim_customers c
    ON c.customer_key = f.customer_key
GROUP BY COALESCE(NULLIF(c.country, ''), 'Unknown')
ORDER BY total_sales DESC;

-- 11. Top 5 products by revenue
SELECT
    p.product_name,
    SUM(f.sales_amount) AS total_revenue
FROM fact_sales f
LEFT JOIN dim_products p
    ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_revenue DESC
LIMIT 5;

-- 12. Bottom 5 products by revenue (among products that have sold)
SELECT
    p.product_name,
    SUM(f.sales_amount) AS total_revenue
FROM fact_sales f
LEFT JOIN dim_products p
    ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_revenue ASC
LIMIT 5;

-- 13. Products that have never been sold (hidden by the joins above)
SELECT
    COUNT(*) AS products_never_sold
FROM dim_products p
LEFT JOIN fact_sales f
    ON p.product_key = f.product_key
WHERE f.product_key IS NULL;

-- 14. Top 10 customers by revenue (RANK keeps ties together)
WITH ranked_customers AS (
    SELECT
        c.customer_key,
        c.first_name,
        c.last_name,
        SUM(f.sales_amount) AS total_sales,
        RANK() OVER (ORDER BY SUM(f.sales_amount) DESC) AS customer_rank
    FROM fact_sales f
    LEFT JOIN dim_customers c
        ON c.customer_key = f.customer_key
    GROUP BY c.customer_key, c.first_name, c.last_name
)
SELECT
    customer_key,
    first_name,
    last_name,
    total_sales,
    customer_rank
FROM ranked_customers
WHERE customer_rank <= 10
ORDER BY customer_rank;
