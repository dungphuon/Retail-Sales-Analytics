
USE RetailSalesAnalytics;
GO
IF OBJECT_ID('staging.Superstore_Raw', 'U') IS NULL
    THROW 50001, 'Import staging.Superstore_Raw using the wizard first.', 1;
GO
SELECT TOP (10) * FROM staging.Superstore_Raw;
SELECT COUNT(*) AS TotalRows FROM staging.Superstore_Raw;
SELECT COUNT(*) AS TotalColumns FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'staging' AND TABLE_NAME = 'Superstore_Raw';
SELECT ORDINAL_POSITION, COLUMN_NAME, DATA_TYPE, CHARACTER_MAXIMUM_LENGTH
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'staging' AND TABLE_NAME = 'Superstore_Raw'
ORDER BY ORDINAL_POSITION;
SELECT SUM(TRY_CONVERT(DECIMAL(18,4), Sales)) AS TotalSales,
       SUM(TRY_CONVERT(DECIMAL(18,4), Profit)) AS TotalProfit,
       SUM(TRY_CONVERT(INT, Quantity)) AS TotalQuantity
FROM staging.Superstore_Raw;
