
-- PURPOSE: Regional and Shipping Performance Analysis
USE RetailSalesAnalytics;
GO

SET NOCOUNT ON;


-- =====================================================
-- 1. REGIONAL PERFORMANCE
-- Hieu qua kinh doanh theo khu vuc
-- =====================================================

SELECT
    Region,

    COUNT(*) AS TotalRows,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

    COUNT(DISTINCT State) AS TotalStates,

    SUM(Quantity) AS TotalQuantity,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        AVG(Discount) * 100.0
        AS DECIMAL(10,2)
    ) AS AvgDiscount,

    CAST(
        SUM(CASE WHEN Profit < 0
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS LossRate

FROM analytics.Sales

GROUP BY Region

ORDER BY SUM(Profit) DESC;


-- =====================================================
-- 2. TOP 10 STATES BY SALES
-- Top 10 bang co doanh thu cao nhat
-- =====================================================

SELECT TOP 10
    Region,
    State,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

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

GROUP BY Region, State

ORDER BY SUM(Sales) DESC, State;


-- =====================================================
-- 3. TOP 10 STATES BY PROFIT
-- Top 10 bang co loi nhuan cao nhat
-- =====================================================

SELECT TOP 10
    Region,
    State,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        AVG(Discount) * 100.0
        AS DECIMAL(10,2)
    ) AS AvgDiscount

FROM analytics.Sales

GROUP BY Region, State

ORDER BY SUM(Profit) DESC, State;


-- =====================================================
-- 4. LOSS-MAKING STATES
-- Cac bang co tong loi nhuan am
-- =====================================================

SELECT
    Region,
    State,

    COUNT(*) AS TotalRows,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        AVG(Discount) * 100.0
        AS DECIMAL(10,2)
    ) AS AvgDiscount,

    SUM(CASE WHEN Profit < 0
        THEN 1 ELSE 0 END) AS LossMakingRows,

    CAST(
        SUM(CASE WHEN Profit < 0
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS LossRate

FROM analytics.Sales

GROUP BY Region, State

HAVING SUM(Profit) < 0

ORDER BY SUM(Profit) ASC;


-- =====================================================
-- 5. TOP 10 LOSS-MAKING CITIES
-- Top 10 thanh pho thua lo nhieu nhat
-- =====================================================

SELECT TOP 10
    Region,
    State,
    City,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        AVG(Discount) * 100.0
        AS DECIMAL(10,2)
    ) AS AvgDiscount

FROM analytics.Sales

GROUP BY Region, State, City

HAVING SUM(Profit) < 0

ORDER BY SUM(Profit) ASC, State, City;


-- =====================================================
-- 6. CENTRAL REGION - STATE ANALYSIS
-- Phan tich chuyen sau khu vuc Central
-- =====================================================

SELECT
    State,

    COUNT(*) AS TotalRows,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        AVG(Discount) * 100.0
        AS DECIMAL(10,2)
    ) AS AvgDiscount,

    CAST(
        SUM(CASE WHEN Profit < 0
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS LossRate

FROM analytics.Sales

WHERE Region = 'Central'

GROUP BY State

ORDER BY SUM(Profit) ASC;


-- =====================================================
-- 7. CENTRAL REGION - PRODUCT ANALYSIS
-- Phan tich danh muc san pham tai Central
-- =====================================================

SELECT
    Category,
    SubCategory,

    COUNT(*) AS TotalRows,

    SUM(Quantity) AS TotalQuantity,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        AVG(Discount) * 100.0
        AS DECIMAL(10,2)
    ) AS AvgDiscount,

    CAST(
        SUM(CASE WHEN Profit < 0
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS LossRate

FROM analytics.Sales

WHERE Region = 'Central'

GROUP BY Category, SubCategory

ORDER BY SUM(Profit) ASC;


-- =====================================================
-- 8. REGIONAL DISCOUNT ANALYSIS
-- Phan tich chiet khau theo khu vuc
-- =====================================================

;WITH DiscountGroups AS
(
    SELECT
        Region,
        Sales,
        Profit,
        Discount,

        CASE
            WHEN Discount = 0
                THEN 'No Discount'
            WHEN Discount <= 0.10
                THEN '0-10%'
            WHEN Discount <= 0.20
                THEN '10-20%'
            WHEN Discount <= 0.30
                THEN '20-30%'
            WHEN Discount <= 0.50
                THEN '30-50%'
            ELSE 'Above 50%'
        END AS DiscountGroup,

        CASE
            WHEN Discount = 0 THEN 1
            WHEN Discount <= 0.10 THEN 2
            WHEN Discount <= 0.20 THEN 3
            WHEN Discount <= 0.30 THEN 4
            WHEN Discount <= 0.50 THEN 5
            ELSE 6
        END AS SortOrder

    FROM analytics.Sales
)

SELECT
    Region,
    DiscountGroup,

    COUNT(*) AS TotalRows,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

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

GROUP BY
    Region,
    DiscountGroup,
    SortOrder

ORDER BY Region, SortOrder;


-- =====================================================
-- 9. SHIPPING MODE PERFORMANCE
-- Hieu qua theo phuong thuc van chuyen
-- =====================================================

SELECT
    ShipMode,

    COUNT(*) AS TotalRows,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

    SUM(Quantity) AS TotalQuantity,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        SUM(Sales) /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(18,2)
    ) AS AverageOrderValue

FROM analytics.Sales

GROUP BY ShipMode

ORDER BY TotalOrders DESC;


-- =====================================================
-- 10. SHIPPING DAYS BY SHIP MODE
-- Thoi gian tu dat hang den gui hang
-- =====================================================

DROP TABLE IF EXISTS #OrderShipping;

SELECT
    OrderID,
    Region,
    ShipMode,

    MIN(OrderDate) AS OrderDate,

    MAX(ShipDate) AS ShipDate,

    DATEDIFF(
        DAY,
        MIN(OrderDate),
        MAX(ShipDate)
    ) AS ShippingDays,

    SUM(Sales) AS TotalSales,

    SUM(Profit) AS TotalProfit

INTO #OrderShipping

FROM analytics.Sales

GROUP BY
    OrderID,
    Region,
    ShipMode;


SELECT
    ShipMode,

    COUNT(*) AS TotalOrders,

    MIN(ShippingDays) AS MinShippingDays,

    MAX(ShippingDays) AS MaxShippingDays,

    CAST(
        AVG(CAST(ShippingDays AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS AvgShippingDays,

    SUM(
        CASE WHEN ShippingDays = 0
        THEN 1 ELSE 0 END
    ) AS SameDayShippedOrders,

    SUM(
        CASE WHEN ShippingDays > 5
        THEN 1 ELSE 0 END
    ) AS OrdersOver5Days,

    CAST(
        SUM(CASE WHEN ShippingDays > 5
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Over5DaysRate

FROM #OrderShipping

GROUP BY ShipMode

ORDER BY AvgShippingDays ASC;


-- =====================================================
-- 11. SHIPPING PERFORMANCE BY REGION
-- Thoi gian gui hang theo khu vuc
-- =====================================================

SELECT
    Region,
    ShipMode,

    COUNT(*) AS TotalOrders,

    MIN(ShippingDays) AS MinShippingDays,

    MAX(ShippingDays) AS MaxShippingDays,

    CAST(
        AVG(CAST(ShippingDays AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS AvgShippingDays,

    SUM(
        CASE WHEN ShippingDays > 5
        THEN 1 ELSE 0 END
    ) AS OrdersOver5Days,

    CAST(
        SUM(CASE WHEN ShippingDays > 5
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS Over5DaysRate

FROM #OrderShipping

GROUP BY Region, ShipMode

ORDER BY Region, AvgShippingDays ASC;


-- =====================================================
-- 12. TOP 3 STATES BY PROFIT IN EACH REGION
-- Xep hang 3 bang sinh loi cao nhat moi khu vuc
-- =====================================================

;WITH StatePerformance AS
(
    SELECT
        Region,
        State,

        COUNT(DISTINCT OrderID) AS TotalOrders,

        SUM(Sales) AS TotalSales,

        SUM(Profit) AS TotalProfit

    FROM analytics.Sales

    GROUP BY Region, State
),
StateRanking AS
(
    SELECT
        *,

        DENSE_RANK() OVER
        (
            PARTITION BY Region
            ORDER BY TotalProfit DESC
        ) AS ProfitRank

    FROM StatePerformance
)

SELECT
    Region,
    State,
    TotalOrders,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        TotalProfit * 100.0 /
        NULLIF(TotalSales, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    ProfitRank

FROM StateRanking

WHERE ProfitRank <= 3

ORDER BY Region, ProfitRank, State;


-- =====================================================
-- 13. REGIONAL AND SHIPPING DATA VALIDATION
-- Doi chieu du lieu sau tong hop
-- =====================================================

;WITH RegionalSummary AS
(
    SELECT
        Region,

        COUNT(*) AS TotalRows,

        SUM(Quantity) AS TotalQuantity,

        SUM(Sales) AS TotalSales,

        SUM(Profit) AS TotalProfit

    FROM analytics.Sales

    GROUP BY Region
)

SELECT
    'Original Sales' AS DataSource,

    COUNT(*) AS TotalRows,

    SUM(Quantity) AS TotalQuantity,

    CAST(SUM(Sales) AS DECIMAL(18,4))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,4))
        AS TotalProfit

FROM analytics.Sales

UNION ALL

SELECT
    'Regional Summary',

    SUM(TotalRows),

    SUM(TotalQuantity),

    CAST(SUM(TotalSales) AS DECIMAL(18,4)),

    CAST(SUM(TotalProfit) AS DECIMAL(18,4))

FROM RegionalSummary;


-- Shipping order-level validation

SELECT
    'Original Sales' AS DataSource,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    CAST(SUM(Sales) AS DECIMAL(18,4))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,4))
        AS TotalProfit

FROM analytics.Sales

UNION ALL

SELECT
    'Order Shipping',

    COUNT(*),

    CAST(SUM(TotalSales) AS DECIMAL(18,4)),

    CAST(SUM(TotalProfit) AS DECIMAL(18,4))

FROM #OrderShipping;


-- Check inconsistent shipping information

SELECT
    OrderID,

    COUNT(DISTINCT Region) AS RegionCount,

    COUNT(DISTINCT ShipMode) AS ShipModeCount,

    COUNT(DISTINCT OrderDate) AS OrderDateCount,

    COUNT(DISTINCT ShipDate) AS ShipDateCount

FROM analytics.Sales

GROUP BY OrderID

HAVING
       COUNT(DISTINCT Region) > 1
    OR COUNT(DISTINCT ShipMode) > 1
    OR COUNT(DISTINCT OrderDate) > 1
    OR COUNT(DISTINCT ShipDate) > 1;


-- =====================================================
-- END OF REGIONAL AND SHIPPING ANALYSIS
-- =====================================================
