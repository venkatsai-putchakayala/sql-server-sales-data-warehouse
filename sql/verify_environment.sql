/* Verify SQL Server and database availability. */
SELECT
    @@VERSION AS sql_server_version,
    SERVERPROPERTY(N'Edition') AS edition,
    SERVERPROPERTY(N'ProductVersion') AS product_version;
GO

SELECT name, state_desc, recovery_model_desc
FROM sys.databases
ORDER BY name;
GO
