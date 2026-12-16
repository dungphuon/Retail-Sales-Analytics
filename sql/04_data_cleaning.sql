
USE RetailSalesAnalytics;
GO

-- =====================================================
-- 1. CREATE CLEANED TABLE
-- =====================================================

IF OBJECT_ID('analytics.Sales', 'U') IS NULL
BEGIN
    CREATE TABLE analytics.Sales
    (
        RowID INT PRIMARY KEY,
        OrderID VARCHAR(50) NOT NULL,
        OrderDate DATE NOT NULL,
        ShipDate DATE NOT NULL,
        ShipMode NVARCHAR(100),

        CustomerID VARCHAR(50) NOT NULL,
        CustomerName NVARCHAR(255),
        Segment NVARCHAR(100),

        Country NVARCHAR(100),
        City NVARCHAR(100),
        State NVARCHAR(100),
        PostalCode VARCHAR(20),
        Region NVARCHAR(100),

        ProductID VARCHAR(50) NOT NULL,
        Category NVARCHAR(100),
        SubCategory NVARCHAR(100),
        ProductName NVARCHAR(500),

        Sales DECIMAL(18,4) NOT NULL,
        Quantity INT NOT NULL,
        Discount DECIMAL(10,4) NOT NULL,
        Profit DECIMAL(18,4) NOT NULL,

        CONSTRAINT CK_Sales
            CHECK (Sales >= 0),

        CONSTRAINT CK_Quantity
            CHECK (Quantity > 0),

        CONSTRAINT CK_Discount
            CHECK (Discount BETWEEN 0 AND 1),

        CONSTRAINT CK_ShipDate
            CHECK (ShipDate >= OrderDate)
    );
END;
GO


-- =====================================================
-- 2. DATA CLEANING AND TRANSFORMATION
-- Chuyen du lieu tu staging sang analytics
-- =====================================================

-- Chi nap du lieu khi bang dich dang rong
-- Tranh trung lap khi chay lai script

IF NOT EXISTS (SELECT 1 FROM analytics.Sales)
BEGIN
    INSERT INTO analytics.Sales
    (
        RowID,
        OrderID,
        OrderDate,
        ShipDate,
        ShipMode,
        CustomerID,
        CustomerName,
        Segment,
        Country,
        City,
        State,
        PostalCode,
        Region,
        ProductID,
        Category,
        SubCategory,
        ProductName,
        Sales,
        Quantity,
        Discount,
        Profit
    )
    SELECT
        TRY_CONVERT(INT, [Row_ID]),

        NULLIF(TRIM([Order_ID]), ''),

        TRY_CONVERT(DATE, [Order_Date], 101),

        TRY_CONVERT(DATE, [Ship_Date], 101),

        NULLIF(TRIM([Ship_Mode]), ''),

        NULLIF(TRIM([Customer_ID]), ''),

        NULLIF(TRIM([Customer_Name]), ''),

        NULLIF(TRIM(Segment), ''),

        NULLIF(TRIM(Country), ''),

        NULLIF(TRIM(City), ''),

        NULLIF(TRIM(State), ''),

        NULLIF(TRIM([Postal_Code]), ''),

        NULLIF(TRIM(Region), ''),

        NULLIF(TRIM([Product_ID]), ''),

        NULLIF(TRIM(Category), ''),

        NULLIF(TRIM([Sub_Category]), ''),

        NULLIF(TRIM([Product_Name]), ''),

        TRY_CONVERT(DECIMAL(18,4), Sales),

        TRY_CONVERT(INT, Quantity),

        TRY_CONVERT(DECIMAL(10,4), Discount),

        TRY_CONVERT(DECIMAL(18,4), Profit)

    FROM staging.Superstore_Raw;

    PRINT 'Data inserted successfully.';
END
ELSE
BEGIN
    PRINT 'Target table already contains data. Insert skipped.';
END;
GO


-- =====================================================
-- 3. PREVIEW CLEANED DATA
-- =====================================================

SELECT TOP 20 *
FROM analytics.Sales
ORDER BY RowID;


-- =====================================================
-- 4. ROW COUNT VALIDATION
-- =====================================================

SELECT
    'Raw Data' AS DataSource,
    COUNT(*) AS TotalRows
FROM staging.Superstore_Raw

UNION ALL

SELECT
    'Cleaned Data' AS DataSource,
    COUNT(*) AS TotalRows
FROM analytics.Sales;


-- =====================================================
-- 5. DATA TYPE VALIDATION
-- =====================================================

SELECT
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'analytics'
    AND TABLE_NAME = 'Sales'
ORDER BY ORDINAL_POSITION;


-- =====================================================
-- 6. KPI VALIDATION
-- =====================================================

SELECT
    COUNT(*) AS TotalRows,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

    COUNT(DISTINCT ProductID) AS TotalProducts,

    SUM(Sales) AS TotalSales,

    SUM(Profit) AS TotalProfit,

    SUM(Quantity) AS TotalQuantity,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM analytics.Sales;


-- =====================================================
-- 7. DATA RECONCILIATION
-- Doi chieu du lieu truoc va sau khi lam sach
-- =====================================================

SELECT
    'Raw Data' AS DataSource,

    COUNT(*) AS TotalRows,

    SUM(TRY_CONVERT(DECIMAL(18,4), Sales))
        AS TotalSales,

    SUM(TRY_CONVERT(DECIMAL(18,4), Profit))
        AS TotalProfit,

    SUM(TRY_CONVERT(INT, Quantity))
        AS TotalQuantity

FROM staging.Superstore_Raw

UNION ALL

SELECT
    'Cleaned Data' AS DataSource,

    COUNT(*) AS TotalRows,

    SUM(Sales) AS TotalSales,

    SUM(Profit) AS TotalProfit,

    SUM(Quantity) AS TotalQuantity

FROM analytics.Sales;


-- =====================================================
-- 8. CATEGORY PERFORMANCE VALIDATION
-- =====================================================

SELECT
    Category,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM analytics.Sales
GROUP BY Category
ORDER BY TotalSales DESC;


-- =====================================================
-- 9. LOSS-MAKING RECORDS VALIDATION
-- =====================================================

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE WHEN Profit < 0
        THEN 1 ELSE 0 END) AS NegativeProfitRows,

    SUM(CASE WHEN Profit >= 0
        THEN 1 ELSE 0 END) AS NonNegativeProfitRows

FROM analytics.Sales;


-- =====================================================
-- END OF DATA CLEANING
-- =====================================================
