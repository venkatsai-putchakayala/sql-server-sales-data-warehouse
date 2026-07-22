/*
Load the six source CSV files into Bronze.

Processing model:
- full refresh with TRUNCATE + BULK INSERT
- one transaction for the complete Bronze layer
- one audit record per procedure execution
- failed executions are rolled back and rethrown to the caller
*/
USE SalesDataWarehouse;
GO

CREATE OR ALTER PROCEDURE bronze.load_bronze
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
        N'bronze',
        @started_at,
        N'RUNNING'
    );

    SET @run_id = SCOPE_IDENTITY();

    BEGIN TRY
        BEGIN TRANSACTION;

        PRINT N'Bronze refresh started.';

        TRUNCATE TABLE bronze.crm_cust_info;
        BULK INSERT bronze.crm_cust_info
        FROM '/var/opt/mssql/import/source_crm/cust_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'bronze.crm_cust_info: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE bronze.crm_prd_info;
        BULK INSERT bronze.crm_prd_info
        FROM '/var/opt/mssql/import/source_crm/prd_info.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'bronze.crm_prd_info: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE bronze.crm_sales_details;
        BULK INSERT bronze.crm_sales_details
        FROM '/var/opt/mssql/import/source_crm/sales_details.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'bronze.crm_sales_details: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE bronze.erp_cust_az12;
        BULK INSERT bronze.erp_cust_az12
        FROM '/var/opt/mssql/import/source_erp/CUST_AZ12.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'bronze.erp_cust_az12: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE bronze.erp_loc_a101;
        BULK INSERT bronze.erp_loc_a101
        FROM '/var/opt/mssql/import/source_erp/LOC_A101.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'bronze.erp_loc_a101: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        TRUNCATE TABLE bronze.erp_px_cat_g1v2;
        BULK INSERT bronze.erp_px_cat_g1v2
        FROM '/var/opt/mssql/import/source_erp/PX_CAT_G1V2.csv'
        WITH (
            FIRSTROW = 2,
            FIELDTERMINATOR = ',',
            TABLOCK
        );
        SET @table_rows = @@ROWCOUNT;
        SET @rows_processed += @table_rows;
        PRINT N'bronze.erp_px_cat_g1v2: ' + CAST(@table_rows AS NVARCHAR(30)) + N' rows';

        COMMIT TRANSACTION;

        SET @completed_at = SYSDATETIME();

        UPDATE audit.etl_run_log
        SET completed_at = @completed_at,
            run_status = N'SUCCEEDED',
            rows_processed = @rows_processed
        WHERE run_id = @run_id;

        PRINT N'Bronze refresh completed in '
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

        PRINT N'Bronze refresh failed: ' + ERROR_MESSAGE();
        THROW;
    END CATCH;
END;
GO
