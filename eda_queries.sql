-- ============================================================
-- Project: Exploratory Data Analysis (EDA)
-- Tool: Microsoft SQL Server (SSMS)
-- Schema: gold (DataWarehouseAnalytics)
-- Author: Aya Mostefaoui
-- ============================================================
-- Full write-up with screenshots and business insights:
-- https://third-jackal-553.notion.site/Project-1-SQL-EDA-3686a1bbb6e4807796eef5f9f8693ea3?source=copy_link
-- ============================================================


-- ============================================================
-- STEP 1: DATABASE EXPLORATION
-- ============================================================

-- Query 1: Explore All Objects in the Database
-- Lists all tables to confirm dim_customers, dim_products, and fact_sales exist.
SELECT * FROM INFORMATION_SCHEMA.TABLES;


-- Query 2: Explore All Columns in a Table
-- Data profiling — understand column structure before touching the data.
SELECT * FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'dim_customers';


-- ============================================================
-- STEP 2: DIMENSIONS EXPLORATION
-- ============================================================

-- Query 3: All Countries Customers Come From
SELECT DISTINCT country FROM gold.dim_customers;


-- Query 4: All Product Categories, Subcategories and Names
SELECT DISTINCT category, subcategory, product_name
FROM gold.dim_products;


-- ============================================================
-- STEP 3: DATE EXPLORATION
-- ============================================================

-- Query 5: First and Last Order Date
SELECT
    MIN(order_date) AS First_order_date,
    MAX(order_date) AS Last_order_date,
    DATEDIFF(year, MIN(order_date), MAX(order_date)) AS order_range_years
FROM gold.fact_sales;


-- Query 6: Youngest and Oldest Customer
SELECT
    MIN(birthdate) AS oldest_birthdate,
    MAX(birthdate) AS youngest_birthdate,
    DATEDIFF(year, MIN(birthdate), GETDATE()) AS oldest_age,
    DATEDIFF(year, MAX(birthdate), GETDATE()) AS youngest_age
FROM gold.dim_customers;


-- ============================================================
-- STEP 4: MEASURES EXPLORATION (BIG NUMBERS)
-- ============================================================

-- Query 7: Total Sales
SELECT SUM(sales_amount) AS total_sales
FROM gold.fact_sales;


-- Query 8: Average Price
SELECT AVG(price) AS avg_price
FROM gold.fact_sales;


-- Query 9: Total Number of Orders
-- DISTINCT gives the true count since one order can span multiple product rows.
SELECT COUNT(order_number) AS total_orders FROM gold.fact_sales;
SELECT COUNT(DISTINCT order_number) AS total_orders FROM gold.fact_sales;


-- Query 10: Total Products
SELECT COUNT(product_name) AS total_products FROM gold.dim_products;
SELECT COUNT(DISTINCT product_name) AS total_products FROM gold.dim_products;


-- Query 11: Total Customers vs Customers Who Ordered
-- The gap between these two numbers shows inactive customers.
SELECT COUNT(customer_key) AS total_customers FROM gold.dim_customers;
SELECT COUNT(DISTINCT customer_key) AS total_customers FROM gold.fact_sales;


-- Query 12: Business KPI Summary Report
-- Combines all key metrics into one executive summary using UNION ALL.
SELECT 'Total Sales' AS measure_name, SUM(sales_amount) AS measure_value FROM gold.fact_sales
UNION ALL
SELECT 'Total Quantity', SUM(quantity) FROM gold.fact_sales
UNION ALL
SELECT 'Average Price', AVG(price) FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr. Orders', COUNT(DISTINCT order_number) FROM gold.fact_sales
UNION ALL
SELECT 'Total Nr. Products', COUNT(product_name) FROM gold.dim_products
UNION ALL
SELECT 'Total Nr. Customers', COUNT(customer_key) FROM gold.dim_customers;


-- ============================================================
-- STEP 5: MAGNITUDE ANALYSIS ([Measure] BY [Dimension])
-- ============================================================

-- Query 13: Total Customers by Country
SELECT
    country,
    COUNT(customer_key) AS total_customers
FROM gold.dim_customers
GROUP BY country
ORDER BY total_customers DESC;


-- Query 14: Total Customers by Gender
SELECT
    gender,
    COUNT(customer_key) AS total_customers
FROM gold.dim_customers
GROUP BY gender
ORDER BY total_customers DESC;


-- Query 15: Total Products by Category
SELECT
    category,
    COUNT(product_key) AS total_products
FROM gold.dim_products
GROUP BY category
ORDER BY total_products DESC;


-- Query 16: Average Cost by Category
SELECT
    category,
    AVG(cost) AS avg_costs
FROM gold.dim_products
GROUP BY category
ORDER BY avg_costs DESC;


-- Query 17: Total Revenue by Category (JOIN)
SELECT
    p.category,
    SUM(f.sales_amount) AS total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p ON p.product_key = f.product_key
GROUP BY p.category
ORDER BY total_revenue DESC;


-- Query 18: Total Revenue by Customer (JOIN)
SELECT
    c.customer_key,
    c.first_name,
    c.last_name,
    SUM(f.sales_amount) AS total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c ON c.customer_key = f.customer_key
GROUP BY c.customer_key, c.first_name, c.last_name
ORDER BY total_revenue DESC;


-- ============================================================
-- STEP 6: RANKING ANALYSIS (TOP N / BOTTOM N)
-- ============================================================

-- Query 19: Top 5 Subcategories by Revenue
SELECT TOP 5
    p.subcategory,
    SUM(f.sales_amount) AS total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p ON p.product_key = f.product_key
GROUP BY p.subcategory
ORDER BY total_revenue DESC;


-- Query 20: Bottom 5 Worst-Performing Products
-- Flips ORDER BY to ASC to surface products the business should review or discontinue.
SELECT TOP 5
    p.product_name,
    SUM(f.sales_amount) AS total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p ON p.product_key = f.product_key
GROUP BY p.product_name
ORDER BY total_revenue ASC;


-- Query 21: Top 10 Customers by Revenue
SELECT TOP 10
    c.customer_key,
    c.first_name,
    c.last_name,
    SUM(f.sales_amount) AS total_revenue
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c ON c.customer_key = f.customer_key
GROUP BY c.customer_key, c.first_name, c.last_name
ORDER BY total_revenue DESC;


-- Query 22: 3 Customers with Fewest Orders
-- Identifies the least engaged customers — candidates for re-engagement campaigns.
SELECT TOP 3
    c.customer_key,
    c.first_name,
    c.last_name,
    COUNT(DISTINCT order_number) AS total_orders
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c ON c.customer_key = f.customer_key
GROUP BY c.customer_key, c.first_name, c.last_name
ORDER BY total_orders ASC;
