/*
===========================================
Script:   02_advanced_analytics_report.sql
Purpose:  Advanced analytics: change over time, running totals, rolling
          averages, year-over-year, part-to-whole, and segmentation
Tables:   fact_sales, dim_customers, dim_products
Database: MySQL 8.0
Notes:    - Data runs 2010-12-29 to 2014-01-28. 2010 (3 days) and 2014
            (January only) are partial years, so product-level yearly
            comparisons use full years 2011-2013 only.
          - 19 fact rows have no order_date; they are excluded from
            time-based queries.
===========================================
*/

USE datawarehouseanalytics;

-- 1. Change over time: monthly sales, customers and quantity
SELECT
    YEAR(order_date)            AS order_year,
    MONTH(order_date)           AS order_month,
    SUM(sales_amount)           AS total_sales,
    COUNT(DISTINCT customer_key) AS total_customers,
    SUM(quantity)               AS total_quantity
FROM fact_sales
WHERE order_date IS NOT NULL
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY YEAR(order_date), MONTH(order_date);

-- 2. Running total of sales by month
SELECT
    order_month,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_month) AS running_total
FROM (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m-01') AS order_month,
        SUM(sales_amount)                   AS total_sales
    FROM fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY DATE_FORMAT(order_date, '%Y-%m-01')
) t;

-- 3. Running total of sales by year
SELECT
    order_year,
    total_sales,
    SUM(total_sales) OVER (ORDER BY order_year) AS running_total
FROM (
    SELECT
        YEAR(order_date)  AS order_year,
        SUM(sales_amount) AS total_sales
    FROM fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY YEAR(order_date)
) t;

-- 4. Rolling 3-year average of the yearly average sale per line
SELECT
    order_year,
    average_sales,
    ROUND(
        AVG(average_sales) OVER (
            ORDER BY order_year
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ), 0
    ) AS moving_average_3yr
FROM (
    SELECT
        YEAR(order_date)  AS order_year,
        AVG(sales_amount) AS average_sales
    FROM fact_sales
    WHERE order_date IS NOT NULL
    GROUP BY YEAR(order_date)
) t;

-- 5. Yearly product sales vs the product's own average (full years only)
WITH yearly_product_performance AS (
    SELECT
        YEAR(f.order_date)  AS order_year,
        p.product_name,
        SUM(f.sales_amount) AS current_sales
    FROM fact_sales f
    LEFT JOIN dim_products p
        ON f.product_key = p.product_key
    WHERE f.order_date >= '2011-01-01'
      AND f.order_date <  '2014-01-01'
    GROUP BY YEAR(f.order_date), p.product_name
),
with_average AS (
    SELECT
        order_year,
        product_name,
        current_sales,
        ROUND(AVG(current_sales) OVER (PARTITION BY product_name), 0) AS average_sales
    FROM yearly_product_performance
)
SELECT
    order_year,
    product_name,
    current_sales,
    average_sales,
    current_sales - average_sales AS difference,
    CASE
        WHEN current_sales < average_sales THEN 'Below Avg'
        WHEN current_sales > average_sales THEN 'Above Avg'
        ELSE 'Avg'
    END AS average_change
FROM with_average
ORDER BY product_name, order_year;

-- 6. Year-over-year product sales (full years only)
WITH yearly_product_performance AS (
    SELECT
        YEAR(f.order_date)  AS order_year,
        p.product_name,
        SUM(f.sales_amount) AS current_sales
    FROM fact_sales f
    LEFT JOIN dim_products p
        ON f.product_key = p.product_key
    WHERE f.order_date >= '2011-01-01'
      AND f.order_date <  '2014-01-01'
    GROUP BY YEAR(f.order_date), p.product_name
),
with_previous AS (
    SELECT
        order_year,
        product_name,
        current_sales,
        LAG(current_sales) OVER (PARTITION BY product_name ORDER BY order_year) AS py_sales
    FROM yearly_product_performance
)
SELECT
    order_year,
    product_name,
    current_sales,
    py_sales,
    current_sales - py_sales AS diff_py,
    CASE
        WHEN py_sales IS NULL            THEN 'First year'
        WHEN current_sales < py_sales    THEN 'Decrease'
        WHEN current_sales > py_sales    THEN 'Increase'
        ELSE 'No change'
    END AS py_change
FROM with_previous
ORDER BY product_name, order_year;

-- 7. Part-to-whole: which categories contribute most to sales
WITH category_sales AS (
    SELECT
        COALESCE(NULLIF(p.category, ''), 'Unknown') AS category,
        SUM(f.sales_amount)                         AS total_sales
    FROM fact_sales f
    LEFT JOIN dim_products p
        ON f.product_key = p.product_key
    GROUP BY COALESCE(NULLIF(p.category, ''), 'Unknown')
)
SELECT
    category,
    total_sales,
    SUM(total_sales) OVER () AS overall_sales,
    CONCAT(ROUND(total_sales / SUM(total_sales) OVER () * 100, 2), '%') AS percent_contribution
FROM category_sales
ORDER BY total_sales DESC;

-- 8. Segment products into cost ranges and count products per range
WITH product_segmentation AS (
    SELECT
        product_key,
        product_name,
        cost,
        CASE
            WHEN cost < 100                  THEN 'Below 100'
            WHEN cost >= 100 AND cost < 500  THEN '100-500'
            WHEN cost >= 500 AND cost <= 1000 THEN '500-1000'
            ELSE 'Above 1000'
        END AS product_segment
    FROM dim_products
)
SELECT
    product_segment,
    COUNT(product_key) AS total_products
FROM product_segmentation
GROUP BY product_segment
ORDER BY total_products DESC;

-- 9. Customer segmentation
--    VIP:     at least 12 months of history AND spend > 5000
--    Regular: at least 12 months of history AND spend <= 5000
--    New:     less than 12 months of history
--    Lifespan = months between a customer's first and last order.
WITH customer_summary AS (
    SELECT
        customer_key,
        SUM(sales_amount) AS total_spent,
        MIN(order_date)   AS first_order,
        MAX(order_date)   AS last_order,
        TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan
    FROM fact_sales
    GROUP BY customer_key
)
SELECT
    customer_key,
    total_spent,
    lifespan,
    CASE
        WHEN lifespan >= 12 AND total_spent >  5000 THEN 'VIP'
        WHEN lifespan >= 12 AND total_spent <= 5000 THEN 'Regular'
        ELSE 'New'
    END AS customer_segment
FROM customer_summary
ORDER BY total_spent DESC;

-- 10. Customers and revenue per segment
WITH customer_summary AS (
    SELECT
        customer_key,
        SUM(sales_amount) AS total_spent,
        TIMESTAMPDIFF(MONTH, MIN(order_date), MAX(order_date)) AS lifespan
    FROM fact_sales
    GROUP BY customer_key
),
segmented AS (
    SELECT
        customer_key,
        total_spent,
        CASE
            WHEN lifespan >= 12 AND total_spent >  5000 THEN 'VIP'
            WHEN lifespan >= 12 AND total_spent <= 5000 THEN 'Regular'
            ELSE 'New'
        END AS customer_segment
    FROM customer_summary
)
SELECT
    customer_segment,
    COUNT(customer_key) AS total_customers,
    SUM(total_spent)    AS total_revenue,
    ROUND(COUNT(customer_key) / SUM(COUNT(customer_key)) OVER () * 100, 1) AS pct_of_customers,
    ROUND(SUM(total_spent)    / SUM(SUM(total_spent))    OVER () * 100, 1) AS pct_of_revenue
FROM segmented
GROUP BY customer_segment
ORDER BY total_revenue DESC;
