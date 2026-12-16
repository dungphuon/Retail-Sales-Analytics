

USE RetailSalesAnalytics;
GO

-- =====================================================
-- 1. MISSING VALUES
-- Kiem tra du lieu NULL
-- =====================================================

SELECT
    COUNT(*) AS TotalRows,
    COUNT(*) - COUNT([Row_ID]) AS MissingRowID,
    COUNT(*) - COUNT([Order_ID]) AS MissingOrderID,
    COUNT(*) - COUNT([Order_Date]) AS MissingOrderDate,
    COUNT(*) - COUNT([Ship_Date]) AS MissingShipDate,
    COUNT(*) - COUNT([Customer_ID]) AS MissingCustomerID,
    COUNT(*) - COUNT([Product_ID]) AS MissingProductID,
    COUNT(*) - COUNT([Postal_Code]) AS MissingPostalCode,
    COUNT(*) - COUNT(Sales) AS MissingSales,
    COUNT(*) - COUNT(Quantity) AS MissingQuantity,
    COUNT(*) - COUNT(Discount) AS MissingDiscount,
    COUNT(*) - COUNT(Profit) AS MissingProfit
FROM staging.Superstore_Raw;


-- =====================================================
-- 2. EMPTY STRINGS
-- Kiem tra chuoi rong va khoang trang
-- =====================================================

SELECT
    SUM(CASE WHEN NULLIF(TRIM([Order_ID]), '')
        IS NULL THEN 1 ELSE 0 END) AS MissingOrderID,

    SUM(CASE WHEN NULLIF(TRIM([Customer_ID]), '')
        IS NULL THEN 1 ELSE 0 END) AS MissingCustomerID,

    SUM(CASE WHEN NULLIF(TRIM([Product_ID]), '')
        IS NULL THEN 1 ELSE 0 END) AS MissingProductID,

    SUM(CASE WHEN NULLIF(TRIM(Sales), '')
        IS NULL THEN 1 ELSE 0 END) AS MissingSales,

    SUM(CASE WHEN NULLIF(TRIM(Profit), '')
        IS NULL THEN 1 ELSE 0 END) AS MissingProfit

FROM staging.Superstore_Raw;


-- =====================================================
-- 3. DUPLICATE VALUES
-- Kiem tra Row_ID trung lap
-- =====================================================

SELECT
    [Row_ID],
    COUNT(*) AS DuplicateCount
FROM staging.Superstore_Raw
GROUP BY [Row_ID]
HAVING COUNT(*) > 1;


-- Kiem tra don hang co nhieu dong san pham
-- Order_ID trung lap khong phai loi du lieu

SELECT
    [Order_ID],
    COUNT(*) AS NumberOfOrderLines
FROM staging.Superstore_Raw
GROUP BY [Order_ID]
HAVING COUNT(*) > 1
ORDER BY NumberOfOrderLines DESC;


-- =====================================================
-- 4. DATA TYPE VALIDATION
-- Kiem tra kha nang chuyen doi kieu du lieu
-- =====================================================

SELECT
    SUM(CASE
        WHEN TRY_CONVERT(INT,
            NULLIF(TRIM([Row_ID]), '')) IS NULL
        THEN 1 ELSE 0 END) AS InvalidRowID,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(18,4),
            NULLIF(TRIM(Sales), '')) IS NULL
        THEN 1 ELSE 0 END) AS InvalidSales,

    SUM(CASE
        WHEN TRY_CONVERT(INT,
            NULLIF(TRIM(Quantity), '')) IS NULL
        THEN 1 ELSE 0 END) AS InvalidQuantity,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(10,4),
            NULLIF(TRIM(Discount), '')) IS NULL
        THEN 1 ELSE 0 END) AS InvalidDiscount,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(18,4),
            NULLIF(TRIM(Profit), '')) IS NULL
        THEN 1 ELSE 0 END) AS InvalidProfit

FROM staging.Superstore_Raw;


-- =====================================================
-- 5. BUSINESS RULES VALIDATION
-- Kiem tra quy tac nghiep vu
-- =====================================================

SELECT
    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(18,4), Sales) < 0
        THEN 1 ELSE 0 END) AS NegativeSales,

    SUM(CASE
        WHEN TRY_CONVERT(INT, Quantity) <= 0
        THEN 1 ELSE 0 END) AS InvalidQuantity,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(10,4), Discount) < 0
          OR TRY_CONVERT(DECIMAL(10,4), Discount) > 1
        THEN 1 ELSE 0 END) AS InvalidDiscount,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(18,4), Profit) < 0
        THEN 1 ELSE 0 END) AS NegativeProfit

FROM staging.Superstore_Raw;


-- =====================================================
-- 6. DATE VALIDATION
-- Kiem tra dinh dang va tinh hop le cua ngay thang
-- =====================================================

-- Preview date format

SELECT TOP 20
    [Order_Date],
    [Ship_Date]
FROM staging.Superstore_Raw
ORDER BY TRY_CONVERT(INT, [Row_ID]);


-- Style 101: MM/DD/YYYY
-- Confirm source date format before running

SELECT
    SUM(CASE
        WHEN TRY_CONVERT(DATE,
            NULLIF(TRIM([Order_Date]), ''), 101) IS NULL
        THEN 1 ELSE 0 END) AS InvalidOrderDate,

    SUM(CASE
        WHEN TRY_CONVERT(DATE,
            NULLIF(TRIM([Ship_Date]), ''), 101) IS NULL
        THEN 1 ELSE 0 END) AS InvalidShipDate,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, [Ship_Date], 101)
           < TRY_CONVERT(DATE, [Order_Date], 101)
        THEN 1 ELSE 0 END) AS InvalidShippingDate

FROM staging.Superstore_Raw;


-- =====================================================
-- 7. CATEGORICAL DATA VALIDATION
-- Kiem tra du lieu phan loai
-- =====================================================

-- Product categories

SELECT
    Category,
    COUNT(*) AS TotalRows
FROM staging.Superstore_Raw
GROUP BY Category
ORDER BY TotalRows DESC;


-- Customer segments

SELECT
    Segment,
    COUNT(*) AS TotalRows
FROM staging.Superstore_Raw
GROUP BY Segment
ORDER BY TotalRows DESC;


-- Sales regions

SELECT
    Region,
    COUNT(*) AS TotalRows
FROM staging.Superstore_Raw
GROUP BY Region
ORDER BY TotalRows DESC;


-- Shipping modes

SELECT
    [Ship_Mode],
    COUNT(*) AS TotalRows
FROM staging.Superstore_Raw
GROUP BY [Ship_Mode]
ORDER BY TotalRows DESC;


-- =====================================================
-- 8. DATA RECONCILIATION
-- Doi chieu ket qua voi WPS Spreadsheet
-- =====================================================

SELECT
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT [Order_ID]) AS TotalOrders,
    COUNT(DISTINCT [Customer_ID]) AS TotalCustomers,
    COUNT(DISTINCT [Product_ID]) AS TotalProducts,
    SUM(TRY_CONVERT(DECIMAL(18,4), Sales)) AS TotalSales,
    SUM(TRY_CONVERT(DECIMAL(18,4), Profit)) AS TotalProfit,
    SUM(TRY_CONVERT(INT, Quantity)) AS TotalQuantity
FROM staging.Superstore_Raw;


-- =====================================================
-- END OF DATA QUALITY CHECK
-- =====================================================
