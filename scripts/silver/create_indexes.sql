/*
Add indexes that support deduplication, source integration, and Gold joins.
Run this after the first Silver load.
*/
USE SalesDataWarehouse;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'silver.crm_cust_info')
      AND name = N'ux_silver_crm_cust_info_cst_id'
)
BEGIN
    CREATE UNIQUE INDEX ux_silver_crm_cust_info_cst_id
        ON silver.crm_cust_info (cst_id);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'silver.crm_prd_info')
      AND name = N'ux_silver_crm_prd_info_prd_id'
)
BEGIN
    CREATE UNIQUE INDEX ux_silver_crm_prd_info_prd_id
        ON silver.crm_prd_info (prd_id);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'silver.crm_sales_details')
      AND name = N'ix_silver_sales_customer'
)
BEGIN
    CREATE INDEX ix_silver_sales_customer
        ON silver.crm_sales_details (sls_cust_id)
        INCLUDE (sls_ord_num, sls_order_dt, sls_sales, sls_quantity);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'silver.crm_sales_details')
      AND name = N'ix_silver_sales_product'
)
BEGIN
    CREATE INDEX ix_silver_sales_product
        ON silver.crm_sales_details (sls_prd_key)
        INCLUDE (sls_ord_num, sls_order_dt, sls_sales, sls_quantity);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'silver.erp_cust_az12')
      AND name = N'ix_silver_erp_cust_az12_cid'
)
BEGIN
    CREATE INDEX ix_silver_erp_cust_az12_cid
        ON silver.erp_cust_az12 (cid);
END;
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'silver.erp_loc_a101')
      AND name = N'ix_silver_erp_loc_a101_cid'
)
BEGIN
    CREATE INDEX ix_silver_erp_loc_a101_cid
        ON silver.erp_loc_a101 (cid);
END;
GO
