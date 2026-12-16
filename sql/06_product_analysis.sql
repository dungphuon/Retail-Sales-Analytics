
USE RetailSalesAnalytics;
GO

-- =====================================================
-- 1. SUB-CATEGORY PERFORMANCE
-- Phan tich hieu qua danh muc con
-- =====================================================

SELECT
    Category,
    SubCategory,
    COUNT(DISTINCT ProductID) AS TotalProducts,
    COUNT(DISTINCT OrderID) AS TotalOrders,
    SUM(Quantity) AS TotalQuantity,
    CAST(SUM(Sales) AS DECIMAL(18,2)) AS TotalSales,
    CAST(SUM(Profit) AS DECIMAL(18,2)) AS TotalProfit,
    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,
    CAST(AVG(Discount) * 100
        AS DECIMAL(10,2)) AS AvgDiscount
FROM analytics.Sales
GROUP BY Category, SubCategory
ORDER BY TotalProfit DESC;


-- =====================================================
-- 2. TOP 10 PRODUCTS BY SALES
-- Top 10 san pham co doanh thu cao nhat
-- =====================================================

SELECT TOP 10
    ProductID,
    MAX(ProductName) AS ProductName,
    SUM(Quantity) AS TotalQuantity,
    CAST(SUM(Sales) AS DECIMAL(18,2)) AS TotalSales,
    CAST(SUM(Profit) AS DECIMAL(18,2)) AS TotalProfit
FROM analytics.Sales
GROUP BY ProductID
ORDER BY SUM(Sales) DESC, ProductID;


-- =====================================================
-- 3. TOP 10 PRODUCTS BY PROFIT
-- Top 10 san pham co loi nhuan cao nhat
-- =====================================================

SELECT TOP 10
    ProductID,
    MAX(ProductName) AS ProductName,
    CAST(SUM(Sales) AS DECIMAL(18,2)) AS TotalSales,
    CAST(SUM(Profit) AS DECIMAL(18,2)) AS TotalProfit,
    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin
FROM analytics.Sales
GROUP BY ProductID
ORDER BY SUM(Profit) DESC, ProductID;


-- =====================================================
-- 4. TOP 10 LOSS-MAKING PRODUCTS
-- Top 10 san pham thua lo nhieu nhat
-- =====================================================

SELECT TOP 10
    ProductID,
    MAX(ProductName) AS ProductName,
    CAST(SUM(Sales) AS DECIMAL(18,2)) AS TotalSales,
    CAST(SUM(Profit) AS DECIMAL(18,2)) AS TotalProfit,
    CAST(AVG(Discount) * 100
        AS DECIMAL(10,2)) AS AvgDiscount
FROM analytics.Sales
GROUP BY ProductID
HAVING SUM(Profit) < 0
ORDER BY SUM(Profit) ASC, ProductID;


-- =====================================================
-- 5. FURNITURE DEEP-DIVE ANALYSIS
-- Phan tich chuyen sau danh muc Furniture
-- =====================================================

SELECT
    SubCategory,
    COUNT(*) AS TotalRows,
    SUM(Quantity) AS TotalQuantity,
    CAST(SUM(Sales) AS DECIMAL(18,2)) AS TotalSales,
    CAST(SUM(Profit) AS DECIMAL(18,2)) AS TotalProfit,
    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,
    CAST(AVG(Discount) * 100
        AS DECIMAL(10,2)) AS AvgDiscount,
    SUM(CASE WHEN Profit < 0
        THEN 1 ELSE 0 END) AS LossMakingRows,
    CAST(
        SUM(CASE WHEN Profit < 0
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS LossRate
FROM analytics.Sales
WHERE Category = 'Furniture'
GROUP BY SubCategory
ORDER BY TotalProfit ASC;


-- =====================================================
-- 6. DISCOUNT AND PROFITABILITY
-- Phan tich moi lien he chiet khau va loi nhuan
-- =====================================================

;WITH DiscountGroups AS
(
    SELECT
        Sales,
        Profit,
        Quantity,
        CASE
            WHEN Discount = 0 THEN 'No Discount'
            WHEN Discount <= 0.1 THEN '0-10%'
            WHEN Discount <= 0.2 THEN '10-20%'
            WHEN Discount <= 0.3 THEN '20-30%'
            WHEN Discount <= 0.5 THEN '30-50%'
            ELSE 'Above 50%'
        END AS DiscountGroup,
        CASE
            WHEN Discount = 0 THEN 1
            WHEN Discount <= 0.1 THEN 2
            WHEN Discount <= 0.2 THEN 3
            WHEN Discount <= 0.3 THEN 4
            WHEN Discount <= 0.5 THEN 5
            ELSE 6
        END AS SortOrder
    FROM analytics.Sales
)
SELECT
    DiscountGroup,
    COUNT(*) AS TotalRows,
    SUM(Quantity) AS TotalQuantity,
    CAST(SUM(Sales) AS DECIMAL(18,2)) AS TotalSales,
    CAST(SUM(Profit) AS DECIMAL(18,2)) AS TotalProfit,
    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,
    CAST(
        SUM(CASE WHEN Profit < 0
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS LossRate
FROM DiscountGroups
GROUP BY DiscountGroup, SortOrder
ORDER BY SortOrder;


-- =====================================================
-- 7. DISCOUNT ANALYSIS FOR FURNITURE
-- Phan tich chiet khau rieng Furniture
-- =====================================================

;WITH FurnitureDiscount AS
(
    SELECT
        SubCategory,
        Sales,
        Profit,
        CASE
            WHEN Discount = 0 THEN 'No Discount'
            WHEN Discount <= 0.2 THEN '0-20%'
            WHEN Discount <= 0.4 THEN '20-40%'
            ELSE 'Above 40%'
        END AS DiscountGroup
    FROM analytics.Sales
    WHERE Category = 'Furniture'
)
SELECT
    SubCategory,
    DiscountGroup,
    COUNT(*) AS TotalRows,
    CAST(SUM(Sales) AS DECIMAL(18,2)) AS TotalSales,
    CAST(SUM(Profit) AS DECIMAL(18,2)) AS TotalProfit,
    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin
FROM FurnitureDiscount
GROUP BY SubCategory, DiscountGroup
ORDER BY SubCategory, TotalProfit ASC;


-- =====================================================
-- 8. PRODUCT RANKING BY CATEGORY
-- Xep hang san pham theo loi nhuan trong danh muc
-- =====================================================

;WITH ProductPerformance AS
(
    SELECT
        Category,
        ProductID,
        MAX(ProductName) AS ProductName,
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit
    FROM analytics.Sales
    GROUP BY Category, ProductID
),
RankedProducts AS
(
    SELECT *,
        DENSE_RANK() OVER
        (
            PARTITION BY Category
            ORDER BY TotalProfit DESC
        ) AS ProfitRank
    FROM ProductPerformance
)
SELECT
    Category,
    ProductID,
    ProductName,
    CAST(TotalSales AS DECIMAL(18,2)) AS TotalSales,
    CAST(TotalProfit AS DECIMAL(18,2)) AS TotalProfit,
    ProfitRank
FROM RankedProducts
WHERE ProfitRank <= 5
ORDER BY Category, ProfitRank, ProductID;


-- =====================================================
-- 9. PARETO ANALYSIS
-- Xac dinh nhom san pham dong gop 80% doanh thu
-- =====================================================

;WITH ProductSales AS
(
    SELECT
        ProductID,
        MAX(ProductName) AS ProductName,
        SUM(Sales) AS TotalSales
    FROM analytics.Sales
    GROUP BY ProductID
),
CumulativeSales AS
(
    SELECT *,
        ROW_NUMBER() OVER
        (
            ORDER BY TotalSales DESC, ProductID
        ) AS SalesRank,

        SUM(TotalSales) OVER
        (
            ORDER BY TotalSales DESC, ProductID
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS RunningSales,

        SUM(TotalSales) OVER() AS OverallSales
    FROM ProductSales
),
Pareto AS
(
    SELECT *,
        RunningSales * 100.0 /
        NULLIF(OverallSales, 0) AS CumulativePct
    FROM CumulativeSales
)
SELECT
    COUNT(*) AS TotalProducts,

    MIN(CASE WHEN CumulativePct >= 80
        THEN SalesRank END) AS ProductsFor80PctSales,

    CAST(
        MIN(CASE WHEN CumulativePct >= 80
            THEN SalesRank END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS ProductPercentage

FROM Pareto;



