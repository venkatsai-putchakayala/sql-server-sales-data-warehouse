/*
Create the ETL run log used by the Bronze and Silver load procedures.
The table is append-only during normal pipeline execution.
*/
USE SalesDataWarehouse;
GO

IF OBJECT_ID(N'audit.etl_run_log', N'U') IS NULL
BEGIN
    CREATE TABLE audit.etl_run_log (
        run_id            BIGINT IDENTITY(1, 1) NOT NULL,
        pipeline_name     NVARCHAR(100) NOT NULL,
        layer_name        NVARCHAR(20) NOT NULL,
        started_at        DATETIME2(3) NOT NULL,
        completed_at      DATETIME2(3) NULL,
        run_status        NVARCHAR(20) NOT NULL,
        rows_processed    BIGINT NULL,
        error_number      INT NULL,
        error_message     NVARCHAR(2048) NULL,
        CONSTRAINT pk_etl_run_log PRIMARY KEY (run_id),
        CONSTRAINT ck_etl_run_log_status
            CHECK (run_status IN (N'RUNNING', N'SUCCEEDED', N'FAILED'))
    );
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'audit.etl_run_log')
      AND name = N'ix_etl_run_log_started_at'
)
BEGIN
    CREATE INDEX ix_etl_run_log_started_at
        ON audit.etl_run_log (started_at DESC)
        INCLUDE (pipeline_name, layer_name, run_status, rows_processed);
END;
GO
