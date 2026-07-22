/*
Dataset-specific reconciliation for the CSV files included in this repository.
Update these expectations if the source files are replaced.
*/
USE SalesDataWarehouse;
GO

IF (SELECT COUNT_BIG(*) FROM gold.dim_customers) <> 18484
    THROW 51201, N'Unexpected gold.dim_customers row count.', 1;

IF (SELECT COUNT_BIG(*) FROM gold.dim_products) <> 295
    THROW 51202, N'Unexpected gold.dim_products row count.', 1;

IF (SELECT COUNT_BIG(*) FROM gold.fact_sales) <> 60398
    THROW 51203, N'Unexpected gold.fact_sales row count.', 1;

PRINT N'Expected Gold row counts matched the supplied dataset.';
GO
