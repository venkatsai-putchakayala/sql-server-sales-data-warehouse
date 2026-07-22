/*
Define the cleaned Silver tables.

Each table keeps source-oriented business columns and adds dwh_load_date so the
warehouse can show when the current full-refresh row was created.
*/
USE SalesDataWarehouse;
GO

DROP TABLE IF EXISTS silver.crm_cust_info;
GO
CREATE TABLE silver.crm_cust_info (
    cst_id             INT,
    cst_key            NVARCHAR(50),
    cst_firstname      NVARCHAR(50),
    cst_lastname       NVARCHAR(50),
    cst_marital_status NVARCHAR(50),
    cst_gndr           NVARCHAR(50),
    cst_create_date    DATE,
    dwh_load_date      DATETIME2(3) NOT NULL
        CONSTRAINT df_silver_crm_cust_info_load_date DEFAULT SYSDATETIME()
);
GO

DROP TABLE IF EXISTS silver.crm_prd_info;
GO
CREATE TABLE silver.crm_prd_info (
    prd_id          INT,
    cat_id          NVARCHAR(50),
    prd_key         NVARCHAR(50),
    prd_nm          NVARCHAR(50),
    prd_cost        INT,
    prd_line        NVARCHAR(50),
    prd_start_dt    DATE,
    prd_end_dt      DATE,
    dwh_load_date   DATETIME2(3) NOT NULL
        CONSTRAINT df_silver_crm_prd_info_load_date DEFAULT SYSDATETIME()
);
GO

DROP TABLE IF EXISTS silver.crm_sales_details;
GO
CREATE TABLE silver.crm_sales_details (
    sls_ord_num     NVARCHAR(50),
    sls_prd_key     NVARCHAR(50),
    sls_cust_id     INT,
    sls_order_dt    DATE,
    sls_ship_dt     DATE,
    sls_due_dt      DATE,
    sls_sales       INT,
    sls_quantity    INT,
    sls_price       INT,
    dwh_load_date   DATETIME2(3) NOT NULL
        CONSTRAINT df_silver_crm_sales_details_load_date DEFAULT SYSDATETIME()
);
GO

DROP TABLE IF EXISTS silver.erp_cust_az12;
GO
CREATE TABLE silver.erp_cust_az12 (
    cid           NVARCHAR(50),
    bdate         DATE,
    gen           NVARCHAR(50),
    dwh_load_date DATETIME2(3) NOT NULL
        CONSTRAINT df_silver_erp_cust_az12_load_date DEFAULT SYSDATETIME()
);
GO

DROP TABLE IF EXISTS silver.erp_loc_a101;
GO
CREATE TABLE silver.erp_loc_a101 (
    cid           NVARCHAR(50),
    cntry         NVARCHAR(50),
    dwh_load_date DATETIME2(3) NOT NULL
        CONSTRAINT df_silver_erp_loc_a101_load_date DEFAULT SYSDATETIME()
);
GO

DROP TABLE IF EXISTS silver.erp_px_cat_g1v2;
GO
CREATE TABLE silver.erp_px_cat_g1v2 (
    id            NVARCHAR(50),
    cat           NVARCHAR(50),
    subcat        NVARCHAR(50),
    maintenance   NVARCHAR(50),
    dwh_load_date DATETIME2(3) NOT NULL
        CONSTRAINT df_silver_erp_px_cat_g1v2_load_date DEFAULT SYSDATETIME()
);
GO
