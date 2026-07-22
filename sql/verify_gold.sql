/* Verify Gold counts and preview each analytical object. */
USE SalesDataWarehouse;
GO

SELECT N'gold.dim_customers' AS object_name, COUNT_BIG(*) AS row_count
FROM gold.dim_customers
UNION ALL
SELECT N'gold.dim_products', COUNT_BIG(*) FROM gold.dim_products
UNION ALL
SELECT N'gold.fact_sales', COUNT_BIG(*) FROM gold.fact_sales;
GO

SELECT TOP (10) *
FROM gold.dim_customers
ORDER BY customer_key;
GO

SELECT TOP (10) *
FROM gold.dim_products
ORDER BY product_key;
GO

SELECT TOP (10) *
FROM gold.fact_sales
ORDER BY order_number, product_key;
GO
