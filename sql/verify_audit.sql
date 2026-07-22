/* Review recent pipeline executions. */
USE SalesDataWarehouse;
GO

SELECT TOP (20)
    run_id,
    pipeline_name,
    layer_name,
    started_at,
    completed_at,
    DATEDIFF(MILLISECOND, started_at, completed_at) AS duration_ms,
    run_status,
    rows_processed,
    error_number,
    error_message
FROM audit.etl_run_log
ORDER BY run_id DESC;
GO
