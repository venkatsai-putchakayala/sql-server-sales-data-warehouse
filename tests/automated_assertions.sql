/*
Fail-fast warehouse assertions.

Each rule throws an error when a condition that should never occur is found.
This file is suitable for shell scripts or a future CI workflow.
*/
USE SalesDataWarehouse;
GO

IF NOT EXISTS (SELECT 1 FROM silver.crm_cust_info)
    THROW 51001, N'Silver customer table is empty.', 1;

IF EXISTS (
    SELECT cst_id
    FROM silver.crm_cust_info
    GROUP BY cst_id
    HAVING cst_id IS NULL OR COUNT(*) > 1
)
    THROW 51002, N'Silver customer IDs are null or duplicated.', 1;

IF EXISTS (
    SELECT 1
    FROM silver.crm_cust_info
    WHERE cst_key <> TRIM(cst_key)
       OR cst_firstname <> TRIM(cst_firstname)
       OR cst_lastname <> TRIM(cst_lastname)
)
    THROW 51003, N'Silver customer text contains unwanted outer spaces.', 1;

IF EXISTS (
    SELECT 1
    FROM silver.crm_cust_info
    WHERE cst_marital_status NOT IN (N'Single', N'Married', N'n/a')
       OR cst_gndr NOT IN (N'Female', N'Male', N'n/a')
)
    THROW 51004, N'Silver customer status values are not standardized.', 1;

IF EXISTS (
    SELECT prd_id
    FROM silver.crm_prd_info
    GROUP BY prd_id
    HAVING prd_id IS NULL OR COUNT(*) > 1
)
    THROW 51005, N'Silver product IDs are null or duplicated.', 1;

IF EXISTS (
    SELECT 1
    FROM silver.crm_prd_info
    WHERE prd_nm <> TRIM(prd_nm)
       OR prd_cost IS NULL
       OR prd_cost < 0
       OR prd_end_dt < prd_start_dt
)
    THROW 51006, N'Silver product quality rules failed.', 1;

IF EXISTS (
    SELECT 1
    FROM silver.crm_sales_details
    WHERE sls_order_dt > sls_ship_dt
       OR sls_order_dt > sls_due_dt
       OR sls_sales IS NULL
       OR sls_quantity IS NULL
       OR sls_price IS NULL
       OR sls_sales <= 0
       OR sls_quantity <= 0
       OR sls_price <= 0
       OR sls_sales <> sls_quantity * sls_price
)
    THROW 51007, N'Silver sales quality rules failed.', 1;

IF EXISTS (
    SELECT 1
    FROM silver.erp_cust_az12
    WHERE bdate > CAST(GETDATE() AS DATE)
       OR gen NOT IN (N'Female', N'Male', N'n/a')
)
    THROW 51008, N'ERP customer standardization rules failed.', 1;

IF EXISTS (
    SELECT 1
    FROM silver.erp_px_cat_g1v2
    WHERE cat <> TRIM(cat)
       OR subcat <> TRIM(subcat)
       OR maintenance <> TRIM(maintenance)
)
    THROW 51009, N'ERP product category text contains unwanted spaces.', 1;

IF EXISTS (
    SELECT customer_key
    FROM gold.dim_customers
    GROUP BY customer_key
    HAVING customer_key IS NULL OR COUNT(*) > 1
)
    THROW 51010, N'Gold customer keys are null or duplicated.', 1;

IF EXISTS (
    SELECT product_key
    FROM gold.dim_products
    GROUP BY product_key
    HAVING product_key IS NULL OR COUNT(*) > 1
)
    THROW 51011, N'Gold product keys are null or duplicated.', 1;

IF EXISTS (
    SELECT 1
    FROM gold.fact_sales
    WHERE customer_key IS NULL OR product_key IS NULL
)
    THROW 51012, N'Gold fact rows have broken dimension relationships.', 1;

PRINT N'All automated warehouse assertions passed.';
GO
