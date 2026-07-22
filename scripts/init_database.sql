/*
Recreate the local portfolio warehouse and its schemas.

Warning: this script deletes SalesDataWarehouse if it already exists.
Use it only for a fresh local build.
*/
USE master;
GO

IF DB_ID(N'SalesDataWarehouse') IS NOT NULL
BEGIN
    ALTER DATABASE SalesDataWarehouse
        SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SalesDataWarehouse;
END;
GO

CREATE DATABASE SalesDataWarehouse;
GO

USE SalesDataWarehouse;
GO

CREATE SCHEMA bronze;
GO
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO
CREATE SCHEMA audit;
GO
