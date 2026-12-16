
-- =====================================================
-- PROJECT: Retail Sales & Business Performance Analysis
-- FILE: 05_kpi_analysis.sql
-- PURPOSE: Business KPI Analysis
-- =====================================================

USE RetailSalesAnalytics;
GO

-- =====================================================
-- 1. OVERALL BUSINESS KPIs
-- Tong quan hieu qua kinh doanh
-- =====================================================

SELECT
    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    COUNT(DISTINCT OrderID)
        AS TotalOrders,

    COUNT(DISTINCT CustomerID)
        AS TotalCustomers,

    COUNT(DISTINCT ProductID)
        AS TotalProducts,

    SUM(Quantity)
        AS TotalQuantity,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        SUM(Sales) /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(18,2)
    ) AS AverageOrderValue,

    CAST(
        SUM(Sales) /
        NULLIF(COUNT(DISTINCT CustomerID), 0)
        AS DECIMAL(18,2)
    ) AS RevenuePerCustomer,

    CAST(
        SUM(Quantity) * 1.0 /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(10,2)
    ) AS UnitsPerOrder

FROM analytics.Sales;


-- =====================================================
-- 2. PROFITABILITY OVERVIEW
-- Phan tich kha nang sinh loi
-- =====================================================

SELECT
    COUNT(*) AS TotalRows,

    SUM(CASE WHEN Profit > 0
        THEN 1 ELSE 0 END) AS ProfitableRows,

    SUM(CASE WHEN Profit = 0
        THEN 1 ELSE 0 END) AS BreakEvenRows,

    SUM(CASE WHEN Profit < 0
        THEN 1 ELSE 0 END) AS LossMakingRows,

    CAST(
        SUM(CASE WHEN Profit < 0
            THEN 1 ELSE 0 END) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS LossRate,

    CAST(
        SUM(CASE WHEN Profit > 0
            THEN Profit ELSE 0 END)
        AS DECIMAL(18,2)
    ) AS TotalPositiveProfit,

    CAST(
        SUM(CASE WHEN Profit < 0
            THEN Profit ELSE 0 END)
        AS DECIMAL(18,2)
    ) AS TotalNegativeProfit

FROM analytics.Sales;


-- =====================================================
-- 3. CATEGORY PERFORMANCE
-- Phan tich hieu qua theo danh muc
-- =====================================================

SELECT
    Category,

    COUNT(DISTINCT OrderID) AS TotalOrders,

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
        SUM(Sales) * 100.0 /
        NULLIF(SUM(SUM(Sales)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS SalesContribution,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(SUM(Profit)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS ProfitContribution

FROM analytics.Sales
GROUP BY Category
ORDER BY TotalProfit DESC;


-- =====================================================
-- 4. CUSTOMER SEGMENT PERFORMANCE
-- Hieu qua theo phan khuc khach hang
-- =====================================================

SELECT
    Segment,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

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
        SUM(Sales) /
        NULLIF(COUNT(DISTINCT OrderID), 0)
        AS DECIMAL(18,2)
    ) AS AverageOrderValue

FROM analytics.Sales
GROUP BY Segment
ORDER BY TotalSales DESC;


-- =====================================================
-- 5. REGION PERFORMANCE
-- Hieu qua kinh doanh theo khu vuc
-- =====================================================

SELECT
    Region,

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
        SUM(Sales) * 100.0 /
        NULLIF(SUM(SUM(Sales)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS SalesContribution

FROM analytics.Sales
GROUP BY Region
ORDER BY TotalProfit DESC;


-- =====================================================
-- 6. DATASET TIME COVERAGE
-- Kiem tra pham vi thoi gian
-- =====================================================

SELECT
    MIN(OrderDate) AS FirstOrderDate,

    MAX(OrderDate) AS LastOrderDate,

    COUNT(DISTINCT YEAR(OrderDate))
        AS NumberOfYears,

    DATEDIFF(
        DAY,
        MIN(OrderDate),
        MAX(OrderDate)
    ) + 1 AS TotalDays

FROM analytics.Sales;


-- =====================================================
-- END OF KPI ANALYSIS
-- =====================================================
