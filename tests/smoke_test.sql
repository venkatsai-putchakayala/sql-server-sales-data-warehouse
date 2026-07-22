/* Basic deployment and row-count smoke test. */
USE SalesDataWarehouse;
GO

SELECT N'bronze.crm_cust_info' AS object_name, COUNT_BIG(*) AS row_count
FROM bronze.crm_cust_info
UNION ALL
SELECT N'silver.crm_cust_info', COUNT_BIG(*) FROM silver.crm_cust_info
UNION ALL
SELECT N'gold.dim_customers', COUNT_BIG(*) FROM gold.dim_customers
UNION ALL
SELECT N'gold.dim_products', COUNT_BIG(*) FROM gold.dim_products
UNION ALL
SELECT N'gold.fact_sales', COUNT_BIG(*) FROM gold.fact_sales;
GO

IF NOT EXISTS (SELECT 1 FROM gold.dim_customers)
    THROW 51101, N'Gold customer dimension is empty.', 1;

IF NOT EXISTS (SELECT 1 FROM gold.dim_products)
    THROW 51102, N'Gold product dimension is empty.', 1;

IF NOT EXISTS (SELECT 1 FROM gold.fact_sales)
    THROW 51103, N'Gold sales fact is empty.', 1;

PRINT N'Warehouse smoke test passed.';
GO
