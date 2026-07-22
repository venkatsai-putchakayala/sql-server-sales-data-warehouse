/* Show object counts and row counts by warehouse layer. */
USE SalesDataWarehouse;
GO

WITH objects AS (
    SELECT schema_id, N'TABLE' AS object_type
    FROM sys.tables
    UNION ALL
    SELECT schema_id, N'VIEW'
    FROM sys.views
)
SELECT
    s.name AS schema_name,
    o.object_type,
    COUNT(*) AS object_count
FROM sys.schemas AS s
INNER JOIN objects AS o
    ON o.schema_id = s.schema_id
WHERE s.name IN (N'bronze', N'silver', N'gold', N'audit')
GROUP BY s.name, o.object_type
ORDER BY s.name, o.object_type;
GO

SELECT N'bronze.crm_cust_info' AS object_name, COUNT_BIG(*) AS row_count
FROM bronze.crm_cust_info
UNION ALL
SELECT N'bronze.crm_prd_info', COUNT_BIG(*) FROM bronze.crm_prd_info
UNION ALL
SELECT N'bronze.crm_sales_details', COUNT_BIG(*) FROM bronze.crm_sales_details
UNION ALL
SELECT N'bronze.erp_cust_az12', COUNT_BIG(*) FROM bronze.erp_cust_az12
UNION ALL
SELECT N'bronze.erp_loc_a101', COUNT_BIG(*) FROM bronze.erp_loc_a101
UNION ALL
SELECT N'bronze.erp_px_cat_g1v2', COUNT_BIG(*) FROM bronze.erp_px_cat_g1v2
UNION ALL
SELECT N'silver.crm_cust_info', COUNT_BIG(*) FROM silver.crm_cust_info
UNION ALL
SELECT N'silver.crm_prd_info', COUNT_BIG(*) FROM silver.crm_prd_info
UNION ALL
SELECT N'silver.crm_sales_details', COUNT_BIG(*) FROM silver.crm_sales_details
UNION ALL
SELECT N'silver.erp_cust_az12', COUNT_BIG(*) FROM silver.erp_cust_az12
UNION ALL
SELECT N'silver.erp_loc_a101', COUNT_BIG(*) FROM silver.erp_loc_a101
UNION ALL
SELECT N'silver.erp_px_cat_g1v2', COUNT_BIG(*) FROM silver.erp_px_cat_g1v2;
GO
