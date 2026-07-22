/*
Exploratory Gold checks.
All three queries should return no rows.
*/
USE SalesDataWarehouse;
GO

SELECT customer_key, COUNT(*) AS duplicate_count
FROM gold.dim_customers
GROUP BY customer_key
HAVING customer_key IS NULL OR COUNT(*) > 1;

SELECT product_key, COUNT(*) AS duplicate_count
FROM gold.dim_products
GROUP BY product_key
HAVING product_key IS NULL OR COUNT(*) > 1;

SELECT fs.*
FROM gold.fact_sales AS fs
LEFT JOIN gold.dim_customers AS dc
    ON fs.customer_key = dc.customer_key
LEFT JOIN gold.dim_products AS dp
    ON fs.product_key = dp.product_key
WHERE dc.customer_key IS NULL
   OR dp.product_key IS NULL;
GO
