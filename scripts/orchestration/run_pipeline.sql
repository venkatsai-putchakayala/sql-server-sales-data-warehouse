/* Run a complete source-to-Silver refresh. */
USE SalesDataWarehouse;
GO

EXEC bronze.load_bronze;
GO

EXEC silver.load_silver;
GO

SELECT TOP (10)
    run_id,
    layer_name,
    started_at,
    completed_at,
    run_status,
    rows_processed,
    error_number,
    error_message
FROM audit.etl_run_log
ORDER BY run_id DESC;
GO
