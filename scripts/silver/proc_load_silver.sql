/*
Rebuild the Silver layer from Bronze.

The procedure deduplicates and standardizes source values, repairs invalid
transaction fields, and records the execution in audit.etl_run_log.
*/
USE SalesDataWarehouse;
GO

CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE
        @run_id BIGINT,
        @started_at DATETIME2(3) = SYSDATETIME(),
        @completed_at DATETIME2(3),
        @rows_processed BIGINT = 0,
        @table_rows BIGINT;

    INSERT INTO audit.etl_run_log (
        pipeline_name,
        layer_name,
        started_at,
        run_status
    )
    VALUES (
        N'sales_data_warehouse',
        N'silver',
        @started_at,
        N'RUNNING'
    );

    SET @run_id = SCOPE_IDENTITY();

    BEGIN TRY
        BEGIN TRANSACTION;

        PRINT N'Silver refresh started.';

        TRUNCATE TABLE silver.crm_cust_info;

        WITH ranked_customers AS (
            SELECT
                cst_id,
                cst_key,
                cst_firstname,
                cst_lastname,
                cst_marital_status,
                cst_gndr,
                cst_create_date,
                ROW_NUMBER() OVER (
                    PARTITION BY cst_id
                    ORDER BY cst_create_date DESC, cst_key DESC
                ) AS row_rank
            FROM bronze.crm_cust_info
            WHERE cst_id IS NOT NULL
        )
        INSERT INTO silver.crm_cust_info (
            cst_id,
            cst_key,
            cst_firstname,
            cst_lastname,
            cst_marital_status,
            cst_gndr,
            cst_create_date
        )
        SELECT
            cst_id,
            TRIM(cst_key),
            TRIM(cst_firstname),
            TRIM(cst_lastname),
            CASE UPPER(TRIM(cst_marital_status))
                WHEN N'S' THEN N'Single'
                WHEN N'M' THEN N'Married'
                ELSE N'n/a'
            END,
            CASE UPPER(TRIM(cst_gndr))
                WHEN N'F' THEN N'Female'
                WHEN N'M' THEN N'Male'
                ELSE N'n/a'
            END,
            cst_create_date
        FROM ranked_customers
        WHERE row_rank = 1;

        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'silver.crm_cust_info: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE silver.crm_prd_info;

        INSERT INTO silver.crm_prd_info (
            prd_id,
            cat_id,
            prd_key,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_dt,
            prd_end_dt
        )
        SELECT
            prd_id,
            REPLACE(SUBSTRING(prd_key, 1, 5), N'-', N'_'),
            SUBSTRING(prd_key, 7, LEN(prd_key)),
            TRIM(prd_nm),
            ISNULL(prd_cost, 0),
            CASE UPPER(TRIM(prd_line))
                WHEN N'M' THEN N'Mountain'
                WHEN N'R' THEN N'Road'
                WHEN N'S' THEN N'Other Sales'
                WHEN N'T' THEN N'Touring'
                ELSE N'n/a'
            END,
            CAST(prd_start_dt AS DATE),
            CAST(
                DATEADD(
                    DAY,
                    -1,
                    LEAD(prd_start_dt) OVER (
                        PARTITION BY prd_key
                        ORDER BY prd_start_dt
                    )
                ) AS DATE
            )
        FROM bronze.crm_prd_info;

        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'silver.crm_prd_info: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE silver.crm_sales_details;

        INSERT INTO silver.crm_sales_details (
            sls_ord_num,
            sls_prd_key,
            sls_cust_id,
            sls_order_dt,
            sls_ship_dt,
            sls_due_dt,
            sls_sales,
            sls_quantity,
            sls_price
        )
        SELECT
            TRIM(sls_ord_num),
            TRIM(sls_prd_key),
            sls_cust_id,
            CASE
                WHEN sls_order_dt <= 0
                  OR LEN(CONVERT(VARCHAR(20), sls_order_dt)) <> 8
                    THEN NULL
                ELSE TRY_CONVERT(DATE, CONVERT(CHAR(8), sls_order_dt), 112)
            END,
            CASE
                WHEN sls_ship_dt <= 0
                  OR LEN(CONVERT(VARCHAR(20), sls_ship_dt)) <> 8
                    THEN NULL
                ELSE TRY_CONVERT(DATE, CONVERT(CHAR(8), sls_ship_dt), 112)
            END,
            CASE
                WHEN sls_due_dt <= 0
                  OR LEN(CONVERT(VARCHAR(20), sls_due_dt)) <> 8
                    THEN NULL
                ELSE TRY_CONVERT(DATE, CONVERT(CHAR(8), sls_due_dt), 112)
            END,
            CASE
                WHEN sls_sales IS NULL
                  OR sls_sales <= 0
                  OR sls_sales <> sls_quantity * ABS(sls_price)
                    THEN sls_quantity * ABS(sls_price)
                ELSE sls_sales
            END,
            sls_quantity,
            CASE
                WHEN sls_price IS NULL OR sls_price <= 0
                    THEN ABS(sls_sales) / NULLIF(sls_quantity, 0)
                ELSE ABS(sls_price)
            END
        FROM bronze.crm_sales_details;

        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'silver.crm_sales_details: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE silver.erp_cust_az12;

        INSERT INTO silver.erp_cust_az12 (
            cid,
            bdate,
            gen
        )
        SELECT
            CASE
                WHEN cid LIKE N'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
                ELSE TRIM(cid)
            END,
            CASE
                WHEN bdate > CAST(GETDATE() AS DATE) THEN NULL
                ELSE bdate
            END,
            CASE
                WHEN UPPER(TRIM(gen)) IN (N'F', N'FEMALE') THEN N'Female'
                WHEN UPPER(TRIM(gen)) IN (N'M', N'MALE') THEN N'Male'
                ELSE N'n/a'
            END
        FROM bronze.erp_cust_az12;

        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'silver.erp_cust_az12: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE silver.erp_loc_a101;

        INSERT INTO silver.erp_loc_a101 (
            cid,
            cntry
        )
        SELECT
            REPLACE(TRIM(cid), N'-', N''),
            CASE
                WHEN TRIM(cntry) = N'DE' THEN N'Germany'
                WHEN TRIM(cntry) IN (N'US', N'USA') THEN N'United States'
                WHEN NULLIF(TRIM(cntry), N'') IS NULL THEN N'n/a'
                ELSE TRIM(cntry)
            END
        FROM bronze.erp_loc_a101;

        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'silver.erp_loc_a101: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE silver.erp_px_cat_g1v2;

        INSERT INTO silver.erp_px_cat_g1v2 (
            id,
            cat,
            subcat,
            maintenance
        )
        SELECT
            TRIM(id),
            TRIM(cat),
            TRIM(subcat),
            TRIM(maintenance)
        FROM bronze.erp_px_cat_g1v2;

        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'silver.erp_px_cat_g1v2: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        COMMIT TRANSACTION;

        SET @completed_at = SYSDATETIME();

        UPDATE audit.etl_run_log
        SET completed_at = @completed_at,
            run_status = N'SUCCEEDED',
            rows_processed = @rows_processed
        WHERE run_id = @run_id;

        PRINT N'Silver refresh completed in '
            + CAST(DATEDIFF(MILLISECOND, @started_at, @completed_at) AS NVARCHAR(30))
            + N' ms. Total rows: '
            + CAST(@rows_processed AS NVARCHAR(30));
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        SET @completed_at = SYSDATETIME();

        UPDATE audit.etl_run_log
        SET completed_at = @completed_at,
            run_status = N'FAILED',
            rows_processed = @rows_processed,
            error_number = ERROR_NUMBER(),
            error_message = ERROR_MESSAGE()
        WHERE run_id = @run_id;

        PRINT N'Silver refresh failed: ' + ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO
