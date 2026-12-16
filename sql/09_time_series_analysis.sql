
-- =====================================================
-- PROJECT: Retail Sales & Business Performance Analysis
-- FILE: 09_time_series_analysis.sql
-- PURPOSE: Time Series and Business Growth Analysis
-- =====================================================

USE RetailSalesAnalytics;
GO

SET NOCOUNT ON;


-- =====================================================
-- 1. ANNUAL PERFORMANCE
-- Hieu qua kinh doanh theo nam
-- =====================================================

SELECT
    YEAR(OrderDate) AS OrderYear,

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

GROUP BY YEAR(OrderDate)

ORDER BY OrderYear;


-- =====================================================
-- 2. YEAR OVER YEAR GROWTH
-- Tang truong doanh thu va loi nhuan theo nam
-- =====================================================

;WITH AnnualSales AS
(
    SELECT
        YEAR(OrderDate) AS OrderYear,

        SUM(Sales) AS TotalSales,

        SUM(Profit) AS TotalProfit,

        COUNT(DISTINCT OrderID) AS TotalOrders

    FROM analytics.Sales

    GROUP BY YEAR(OrderDate)
),
PreviousYear AS
(
    SELECT
        *,

        LAG(TotalSales) OVER
        (
            ORDER BY OrderYear
        ) AS PreviousYearSales,

        LAG(TotalProfit) OVER
        (
            ORDER BY OrderYear
        ) AS PreviousYearProfit,

        LAG(TotalOrders) OVER
        (
            ORDER BY OrderYear
        ) AS PreviousYearOrders

    FROM AnnualSales
)

SELECT
    OrderYear,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(PreviousYearSales AS DECIMAL(18,2))
        AS PreviousYearSales,

    CAST(
        (TotalSales - PreviousYearSales) * 100.0 /
        NULLIF(PreviousYearSales, 0)
        AS DECIMAL(10,2)
    ) AS SalesYoYGrowth,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(PreviousYearProfit AS DECIMAL(18,2))
        AS PreviousYearProfit,

    CAST(
        (TotalProfit - PreviousYearProfit) * 100.0 /
        NULLIF(ABS(PreviousYearProfit), 0)
        AS DECIMAL(10,2)
    ) AS ProfitYoYGrowth,

    TotalOrders,

    CAST(
        (TotalOrders - PreviousYearOrders) * 100.0 /
        NULLIF(PreviousYearOrders, 0)
        AS DECIMAL(10,2)
    ) AS OrdersYoYGrowth

FROM PreviousYear

ORDER BY OrderYear;


-- =====================================================
-- 3. QUARTERLY PERFORMANCE
-- Hieu qua kinh doanh theo quy
-- =====================================================

DROP TABLE IF EXISTS #QuarterlySales;

SELECT
    YEAR(OrderDate) AS OrderYear,

    DATEPART(QUARTER, OrderDate) AS OrderQuarter,

    COUNT(*) AS TotalRows,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

    SUM(Quantity) AS TotalQuantity,

    SUM(Sales) AS TotalSales,

    SUM(Profit) AS TotalProfit

INTO #QuarterlySales

FROM analytics.Sales

GROUP BY
    YEAR(OrderDate),
    DATEPART(QUARTER, OrderDate);


SELECT
    OrderYear,

    CONCAT('Q', OrderQuarter) AS Quarter,

    TotalOrders,
    TotalCustomers,
    TotalQuantity,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        TotalProfit * 100.0 /
        NULLIF(TotalSales, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM #QuarterlySales

ORDER BY OrderYear, OrderQuarter;


-- =====================================================
-- 4. QUARTER OVER QUARTER GROWTH
-- Tang truong so voi quy truoc
-- =====================================================

;WITH QuarterlyGrowth AS
(
    SELECT
        *,

        LAG(TotalSales) OVER
        (
            ORDER BY OrderYear, OrderQuarter
        ) AS PreviousQuarterSales,

        LAG(TotalProfit) OVER
        (
            ORDER BY OrderYear, OrderQuarter
        ) AS PreviousQuarterProfit

    FROM #QuarterlySales
)

SELECT
    OrderYear,

    CONCAT('Q', OrderQuarter) AS Quarter,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(PreviousQuarterSales AS DECIMAL(18,2))
        AS PreviousQuarterSales,

    CAST(
        (TotalSales - PreviousQuarterSales) * 100.0 /
        NULLIF(PreviousQuarterSales, 0)
        AS DECIMAL(10,2)
    ) AS SalesQoQGrowth,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        (TotalProfit - PreviousQuarterProfit) * 100.0 /
        NULLIF(ABS(PreviousQuarterProfit), 0)
        AS DECIMAL(10,2)
    ) AS ProfitQoQGrowth

FROM QuarterlyGrowth

ORDER BY OrderYear, OrderQuarter;


-- =====================================================
-- 5. MONTHLY PERFORMANCE
-- Tao bang tong hop theo thang
-- =====================================================

DROP TABLE IF EXISTS #MonthlySales;

SELECT
    DATEFROMPARTS(
        YEAR(OrderDate),
        MONTH(OrderDate),
        1
    ) AS MonthStart,

    YEAR(OrderDate) AS OrderYear,

    MONTH(OrderDate) AS OrderMonth,

    COUNT(*) AS TotalRows,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    COUNT(DISTINCT CustomerID) AS TotalCustomers,

    SUM(Quantity) AS TotalQuantity,

    SUM(Sales) AS TotalSales,

    SUM(Profit) AS TotalProfit

INTO #MonthlySales

FROM analytics.Sales

GROUP BY
    DATEFROMPARTS(
        YEAR(OrderDate),
        MONTH(OrderDate),
        1
    ),
    YEAR(OrderDate),
    MONTH(OrderDate);


SELECT
    MonthStart,

    TotalOrders,
    TotalCustomers,
    TotalQuantity,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        TotalProfit * 100.0 /
        NULLIF(TotalSales, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM #MonthlySales

ORDER BY MonthStart;


-- =====================================================
-- 6. MONTH OVER MONTH GROWTH
-- Tang truong so voi thang truoc
-- =====================================================

;WITH MonthlyGrowth AS
(
    SELECT
        *,

        LAG(MonthStart) OVER
        (
            ORDER BY MonthStart
        ) AS PreviousMonth,

        LAG(TotalSales) OVER
        (
            ORDER BY MonthStart
        ) AS PreviousMonthSales,

        LAG(TotalProfit) OVER
        (
            ORDER BY MonthStart
        ) AS PreviousMonthProfit

    FROM #MonthlySales
)

SELECT
    MonthStart,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(PreviousMonthSales AS DECIMAL(18,2))
        AS PreviousMonthSales,

    CASE
        WHEN DATEDIFF(
            MONTH, PreviousMonth, MonthStart
        ) = 1

        THEN CAST(
            (TotalSales - PreviousMonthSales) * 100.0 /
            NULLIF(PreviousMonthSales, 0)
            AS DECIMAL(10,2)
        )
    END AS SalesMoMGrowth,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CASE
        WHEN DATEDIFF(
            MONTH, PreviousMonth, MonthStart
        ) = 1

        THEN CAST(
            (TotalProfit - PreviousMonthProfit) * 100.0 /
            NULLIF(ABS(PreviousMonthProfit), 0)
            AS DECIMAL(10,2)
        )
    END AS ProfitMoMGrowth

FROM MonthlyGrowth

ORDER BY MonthStart;


-- =====================================================
-- 7. MONTHLY YEAR OVER YEAR GROWTH
-- So sanh thang voi cung ky nam truoc
-- =====================================================

;WITH MonthlyYoY AS
(
    SELECT
        *,

        LAG(MonthStart, 12) OVER
        (
            ORDER BY MonthStart
        ) AS PreviousYearMonth,

        LAG(TotalSales, 12) OVER
        (
            ORDER BY MonthStart
        ) AS PreviousYearSales,

        LAG(TotalProfit, 12) OVER
        (
            ORDER BY MonthStart
        ) AS PreviousYearProfit

    FROM #MonthlySales
)

SELECT
    MonthStart,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(PreviousYearSales AS DECIMAL(18,2))
        AS PreviousYearSales,

    CASE
        WHEN DATEDIFF(
            MONTH, PreviousYearMonth, MonthStart
        ) = 12

        THEN CAST(
            (TotalSales - PreviousYearSales) * 100.0 /
            NULLIF(PreviousYearSales, 0)
            AS DECIMAL(10,2)
        )
    END AS SalesYoYGrowth,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CASE
        WHEN DATEDIFF(
            MONTH, PreviousYearMonth, MonthStart
        ) = 12

        THEN CAST(
            (TotalProfit - PreviousYearProfit) * 100.0 /
            NULLIF(ABS(PreviousYearProfit), 0)
            AS DECIMAL(10,2)
        )
    END AS ProfitYoYGrowth

FROM MonthlyYoY

ORDER BY MonthStart;


-- =====================================================
-- 8. RUNNING TOTAL
-- Doanh thu va loi nhuan tich luy
-- =====================================================

SELECT
    MonthStart,

    CAST(TotalSales AS DECIMAL(18,2))
        AS MonthlySales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS MonthlyProfit,

    CAST(
        SUM(TotalSales) OVER
        (
            ORDER BY MonthStart
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )
        AS DECIMAL(18,2)
    ) AS RunningTotalSales,

    CAST(
        SUM(TotalProfit) OVER
        (
            ORDER BY MonthStart
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )
        AS DECIMAL(18,2)
    ) AS RunningTotalProfit

FROM #MonthlySales

ORDER BY MonthStart;


-- =====================================================
-- 9. YEAR TO DATE PERFORMANCE
-- Doanh thu luy ke trong tung nam
-- =====================================================

SELECT
    MonthStart,

    OrderYear,

    CAST(TotalSales AS DECIMAL(18,2))
        AS MonthlySales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS MonthlyProfit,

    CAST(
        SUM(TotalSales) OVER
        (
            PARTITION BY OrderYear
            ORDER BY MonthStart
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )
        AS DECIMAL(18,2)
    ) AS YTDSales,

    CAST(
        SUM(TotalProfit) OVER
        (
            PARTITION BY OrderYear
            ORDER BY MonthStart
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )
        AS DECIMAL(18,2)
    ) AS YTDProfit

FROM #MonthlySales

ORDER BY MonthStart;


-- =====================================================
-- 10. THREE-MONTH MOVING AVERAGE
-- Trung binh truot 3 thang
-- =====================================================

;WITH MovingAverage AS
(
    SELECT
        *,

        COUNT(*) OVER
        (
            ORDER BY MonthStart
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS WindowCount,

        LAG(MonthStart, 2) OVER
        (
            ORDER BY MonthStart
        ) AS WindowStart,

        AVG(TotalSales) OVER
        (
            ORDER BY MonthStart
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS AvgSales3M,

        AVG(TotalProfit) OVER
        (
            ORDER BY MonthStart
            ROWS BETWEEN 2 PRECEDING
            AND CURRENT ROW
        ) AS AvgProfit3M

    FROM #MonthlySales
)

SELECT
    MonthStart,

    CAST(TotalSales AS DECIMAL(18,2))
        AS MonthlySales,

    CASE
        WHEN WindowCount = 3
         AND DATEDIFF(
             MONTH, WindowStart, MonthStart
         ) = 2

        THEN CAST(AvgSales3M AS DECIMAL(18,2))
    END AS MovingAverageSales3M,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS MonthlyProfit,

    CASE
        WHEN WindowCount = 3
         AND DATEDIFF(
             MONTH, WindowStart, MonthStart
         ) = 2

        THEN CAST(AvgProfit3M AS DECIMAL(18,2))
    END AS MovingAverageProfit3M

FROM MovingAverage

ORDER BY MonthStart;


-- =====================================================
-- 11. SEASONALITY ANALYSIS
-- Phan tich tinh mua vu theo thang
-- =====================================================

SELECT
    OrderMonth,

    CHOOSE(
        OrderMonth,
        'January', 'February', 'March',
        'April', 'May', 'June',
        'July', 'August', 'September',
        'October', 'November', 'December'
    ) AS MonthName,

    COUNT(*) AS NumberOfYears,

    SUM(TotalOrders) AS TotalOrders,

    CAST(SUM(TotalSales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(AVG(TotalSales) AS DECIMAL(18,2))
        AS AverageMonthlySales,

    CAST(SUM(TotalProfit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        SUM(TotalProfit) * 100.0 /
        NULLIF(SUM(TotalSales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        SUM(TotalSales) * 100.0 /
        NULLIF(
            SUM(SUM(TotalSales)) OVER (), 0
        )
        AS DECIMAL(10,2)
    ) AS SalesContribution

FROM #MonthlySales

GROUP BY OrderMonth

ORDER BY OrderMonth;


-- =====================================================
-- 12. TOP 5 MONTHS BY SALES
-- Top 5 thang co doanh thu cao nhat
-- =====================================================

SELECT TOP 5
    MonthStart,

    TotalOrders,
    TotalCustomers,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        TotalProfit * 100.0 /
        NULLIF(TotalSales, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM #MonthlySales

ORDER BY TotalSales DESC, MonthStart;


-- =====================================================
-- 13. LOSS-MAKING MONTHS
-- Cac thang co tong loi nhuan am
-- =====================================================

SELECT
    MonthStart,

    TotalOrders,
    TotalCustomers,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        TotalProfit * 100.0 /
        NULLIF(TotalSales, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM #MonthlySales

WHERE TotalProfit < 0

ORDER BY TotalProfit ASC;


-- =====================================================
-- 14. CATEGORY YEAR OVER YEAR GROWTH
-- Tang truong theo danh muc san pham
-- =====================================================

;WITH CategoryAnnual AS
(
    SELECT
        YEAR(OrderDate) AS OrderYear,

        Category,

        SUM(Sales) AS TotalSales,

        SUM(Profit) AS TotalProfit

    FROM analytics.Sales

    GROUP BY
        YEAR(OrderDate),
        Category
),
CategoryGrowth AS
(
    SELECT
        *,

        LAG(TotalSales) OVER
        (
            PARTITION BY Category
            ORDER BY OrderYear
        ) AS PreviousYearSales,

        LAG(TotalProfit) OVER
        (
            PARTITION BY Category
            ORDER BY OrderYear
        ) AS PreviousYearProfit

    FROM CategoryAnnual
)

SELECT
    Category,
    OrderYear,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        TotalProfit * 100.0 /
        NULLIF(TotalSales, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        (TotalSales - PreviousYearSales) * 100.0 /
        NULLIF(PreviousYearSales, 0)
        AS DECIMAL(10,2)
    ) AS SalesYoYGrowth,

    CAST(
        (TotalProfit - PreviousYearProfit) * 100.0 /
        NULLIF(ABS(PreviousYearProfit), 0)
        AS DECIMAL(10,2)
    ) AS ProfitYoYGrowth

FROM CategoryGrowth

ORDER BY Category, OrderYear;


-- =====================================================
-- 15. REGIONAL YEAR OVER YEAR GROWTH
-- Tang truong theo khu vuc
-- =====================================================

;WITH RegionAnnual AS
(
    SELECT
        YEAR(OrderDate) AS OrderYear,

        Region,

        SUM(Sales) AS TotalSales,

        SUM(Profit) AS TotalProfit

    FROM analytics.Sales

    GROUP BY
        YEAR(OrderDate),
        Region
),
RegionGrowth AS
(
    SELECT
        *,

        LAG(TotalSales) OVER
        (
            PARTITION BY Region
            ORDER BY OrderYear
        ) AS PreviousYearSales,

        LAG(TotalProfit) OVER
        (
            PARTITION BY Region
            ORDER BY OrderYear
        ) AS PreviousYearProfit

    FROM RegionAnnual
)

SELECT
    Region,
    OrderYear,

    CAST(TotalSales AS DECIMAL(18,2))
        AS TotalSales,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        TotalProfit * 100.0 /
        NULLIF(TotalSales, 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        (TotalSales - PreviousYearSales) * 100.0 /
        NULLIF(PreviousYearSales, 0)
        AS DECIMAL(10,2)
    ) AS SalesYoYGrowth,

    CAST(
        (TotalProfit - PreviousYearProfit) * 100.0 /
        NULLIF(ABS(PreviousYearProfit), 0)
        AS DECIMAL(10,2)
    ) AS ProfitYoYGrowth

FROM RegionGrowth

ORDER BY Region, OrderYear;


-- =====================================================
-- 16. TIME SERIES DATA VALIDATION
-- Doi chieu du lieu goc va du lieu tong hop
-- =====================================================

SELECT
    'Original Sales' AS DataSource,

    COUNT(*) AS TotalRows,

    COUNT(DISTINCT OrderID) AS TotalOrders,

    SUM(Quantity) AS TotalQuantity,

    CAST(SUM(Sales) AS DECIMAL(18,4))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,4))
        AS TotalProfit

FROM analytics.Sales

UNION ALL

SELECT
    'Monthly Summary',

    SUM(TotalRows),

    SUM(TotalOrders),

    SUM(TotalQuantity),

    CAST(SUM(TotalSales) AS DECIMAL(18,4)),

    CAST(SUM(TotalProfit) AS DECIMAL(18,4))

FROM #MonthlySales

UNION ALL

SELECT
    'Quarterly Summary',

    SUM(TotalRows),

    SUM(TotalOrders),

    SUM(TotalQuantity),

    CAST(SUM(TotalSales) AS DECIMAL(18,4)),

    CAST(SUM(TotalProfit) AS DECIMAL(18,4))

FROM #QuarterlySales;


-- =====================================================
-- 17. TIME PERIOD COMPLETENESS CHECK
-- Kiem tra thang va quy bi thieu
-- =====================================================

SELECT
    MIN(MonthStart) AS FirstMonth,

    MAX(MonthStart) AS LastMonth,

    COUNT(*) AS ActualMonths,

    DATEDIFF(
        MONTH,
        MIN(MonthStart),
        MAX(MonthStart)
    ) + 1 AS ExpectedMonths,

    DATEDIFF(
        MONTH,
        MIN(MonthStart),
        MAX(MonthStart)
    ) + 1 - COUNT(*) AS MissingMonths

FROM #MonthlySales;


SELECT
    COUNT(*) AS ActualQuarters,

    DATEDIFF(
        QUARTER,
        MIN(MonthStart),
        MAX(MonthStart)
    ) + 1 AS ExpectedQuarters,

    DATEDIFF(
        QUARTER,
        MIN(MonthStart),
        MAX(MonthStart)
    ) + 1 - COUNT(*) AS MissingQuarters

FROM #QuarterlySales AS Q

CROSS APPLY
(
    SELECT DATEFROMPARTS(
        Q.OrderYear,
        (Q.OrderQuarter - 1) * 3 + 1,
        1
    ) AS MonthStart
) AS D;


-- =====================================================
-- END OF TIME SERIES ANALYSIS
-- =====================================================
