
# Sales Data Analytics with SQL (MySQL)

End-to-end SQL analysis of a retail sales data warehouse (star schema):
exploratory analysis, advanced analytics and a reusable product reporting view.

**Result in one line:** 29.4M in sales across 18,484 customers, with 96.5% of
revenue coming from bikes and 68% of customers acquired in a single year (2013).

## Business questions answered
- How have sales, customers and quantity changed over time?
- Which products, categories and countries drive revenue?
- Who are the VIP, Regular and New customers, and how much do they contribute?
- Which products perform well, and which have never sold?

## Dataset

| Table | Type | Rows | Description |
|---|---|---|---|
| `fact_sales` | Fact | 60,398 | Order lines: order_number, product_key, customer_key, order_date, sales_amount, quantity, price |
| `dim_customers` | Dimension | 18,484 | Name, country, gender, marital status, birthdate |
| `dim_products` | Dimension | 295 | Name, category, subcategory, cost, product line |

Orders span 2010-12-29 to 2014-01-28.

```
dim_customers (customer_key) ──┐
                               ├── fact_sales
dim_products  (product_key)  ──┘
```

## Repository structure

```
sql-sales-analytics/
├── README.md
├── datasets/
│   ├── dim_customers.csv
│   ├── dim_products.csv
│   └── fact_sales.csv
├── scripts/
│   ├── 00_create_tables.sql
│   ├── 01_eda_report.sql
│   ├── 02_advanced_analytics_report.sql
│   └── 03_product_report.sql
├── insights/
│   └── key_findings.md
└── docs/
    └── (schema diagram and result screenshots)
```

## SQL concepts used
- Aggregations, `GROUP BY`, `UNION ALL`
- `LEFT JOIN` across fact and dimension tables
- CTEs and subqueries
- Window functions: `SUM() OVER`, `AVG() OVER` with a rolling frame, `LAG()`, `RANK()`
- `CASE WHEN` segmentation
- Date functions: `TIMESTAMPDIFF`, `DATEDIFF`, `DATE_FORMAT`
- Views (`product_report`)
- NULL handling with `COALESCE` and `NULLIF`

## Analysis sections

| Script | What it does |
|---|---|
| `01_eda_report.sql` | Date range, customer ages, key measures, customers and revenue by country, category and product, top and bottom performers, never-sold products |
| `02_advanced_analytics_report.sql` | Monthly trend, running totals, rolling average, product YoY, category share, cost bands, customer segmentation |
| `03_product_report.sql` | `product_report` view with sales, orders, customers, lifespan, performance segment and recency |

## Key insights

Full detail is in [`insights/key_findings.md`](insights/key_findings.md).

- **Total sales:** 29,356,250 from 60,423 units and 27,659 orders.
- **Bikes are 96.46% of revenue.** Accessories are 2.39%, clothing 1.16%, and
  components have no sales.
- **The top 5 products are all Mountain-200 variants** and make up 22.7% of revenue.
- **The US (31.2%) and Australia (30.9%)** generate about 62% of revenue.
- **2013 was the breakout year:** sales rose 179.8% over 2012 and 68% of
  customers placed their first order that year.
- **VIP customers are 8.8% of the base but 36% of revenue.** 80% of customers
  are "New", and only 37% have ordered more than once.
- **165 of 295 products were never sold.**

## Design decisions
- **Reproducible dates.** Ages and product recency are measured from the last
  order date in the data, not `CURDATE()`.
- **Partial years excluded from YoY.** 2010 (3 days) and 2014 (January only)
  would give misleading growth rates.
- **Consistent segment boundaries.** Ranges use `>=` and `<` so no value
  falls into two segments.
- **NULL handling.** Missing categories and countries are labelled "Unknown"
  instead of being dropped or counted as blanks.

## How to run
1. Install MySQL 8.0 and MySQL Workbench.
2. Run `scripts/00_create_tables.sql` to create the database and load the CSVs.
   (`LOCAL INFILE` must be enabled; otherwise use Workbench's Table Data
   Import Wizard and map blank cells to NULL.)
3. Run `01_eda_report.sql`, `02_advanced_analytics_report.sql` and
   `03_product_report.sql` in that order.
4. Check the load: `fact_sales` should have 60,398 rows, `dim_customers`
   18,484 and `dim_products` 295.

## Tools
MySQL 8.0, MySQL Workbench, Git and GitHub.

## Author
Manohar | https://www.linkedin.com/in/manohar-chelladurai-46b00a1b7 | manoharchelladurai73@gmail.com
