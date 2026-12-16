USE master;
GO
IF DB_ID('RetailSalesAnalytics') IS NULL
    CREATE DATABASE RetailSalesAnalytics;
GO
USE RetailSalesAnalytics;
GO
IF SCHEMA_ID('staging') IS NULL EXEC('CREATE SCHEMA staging');
GO
IF SCHEMA_ID('analytics') IS NULL EXEC('CREATE SCHEMA analytics');
GO
IF SCHEMA_ID('dw') IS NULL EXEC('CREATE SCHEMA dw');
GO
SELECT DB_NAME() AS DatabaseName;
SELECT name AS SchemaName FROM sys.schemas
WHERE name IN ('staging', 'analytics', 'dw');
