


USE RetailSalesAnalytics;
GO

SET NOCOUNT ON;

-- =====================================================
-- 1. TOP 10 CUSTOMERS BY SALES
-- Top 10 khach hang co doanh thu cao nhat
-- =====================================================

SELECT TOP 10
    CustomerID,
    MAX(CustomerName) AS CustomerName,
    MAX(Segment) AS Segment,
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
    ) AS ProfitMargin

FROM analytics.Sales
GROUP BY CustomerID
ORDER BY SUM(Sales) DESC, CustomerID;


-- =====================================================
-- 2. TOP 10 CUSTOMERS BY PROFIT
-- Top 10 khach hang mang lai loi nhuan cao nhat
-- =====================================================

SELECT TOP 10
    CustomerID,
    MAX(CustomerName) AS CustomerName,
    MAX(Segment) AS Segment,
    COUNT(DISTINCT OrderID) AS TotalOrders,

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
GROUP BY CustomerID
ORDER BY SUM(Profit) DESC, CustomerID;


-- =====================================================
-- 3. TOP 10 LOSS-MAKING CUSTOMERS
-- Khach hang co tong loi nhuan am
-- =====================================================

SELECT TOP 10
    CustomerID,
    MAX(CustomerName) AS CustomerName,
    MAX(Segment) AS Segment,
    COUNT(DISTINCT OrderID) AS TotalOrders,

    CAST(SUM(Sales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        AVG(Discount) * 100
        AS DECIMAL(10,2)
    ) AS AvgDiscount,

    CAST(
        SUM(Profit) * 100.0 /
        NULLIF(SUM(Sales), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin

FROM analytics.Sales
GROUP BY CustomerID
HAVING SUM(Profit) < 0
ORDER BY SUM(Profit) ASC, CustomerID;


-- =====================================================
-- 4. REPEAT CUSTOMER RATE
-- Ty le khach hang mua lai
-- =====================================================

;WITH CustomerOrders AS
(
    SELECT
        CustomerID,
        COUNT(DISTINCT OrderID) AS TotalOrders
    FROM analytics.Sales
    GROUP BY CustomerID
)

SELECT
    COUNT(*) AS TotalCustomers,

    SUM(
        CASE WHEN TotalOrders = 1
        THEN 1 ELSE 0 END
    ) AS OneTimeCustomers,

    SUM(
        CASE WHEN TotalOrders >= 2
        THEN 1 ELSE 0 END
    ) AS RepeatCustomers,

    CAST(
        SUM(
            CASE WHEN TotalOrders >= 2
            THEN 1 ELSE 0 END
        ) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(10,2)
    ) AS RepeatCustomerRate,

    CAST(
        AVG(CAST(TotalOrders AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS AvgPurchaseFrequency

FROM CustomerOrders;


-- =====================================================
-- 5. PURCHASE FREQUENCY DISTRIBUTION
-- Phan bo tan suat mua hang
-- =====================================================

;WITH CustomerOrders AS
(
    SELECT
        CustomerID,
        COUNT(DISTINCT OrderID) AS TotalOrders,
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit
    FROM analytics.Sales
    GROUP BY CustomerID
),
FrequencyGroups AS
(
    SELECT *,
        CASE
            WHEN TotalOrders = 1 THEN '1 Order'
            WHEN TotalOrders <= 3 THEN '2-3 Orders'
            WHEN TotalOrders <= 5 THEN '4-5 Orders'
            WHEN TotalOrders <= 10 THEN '6-10 Orders'
            ELSE 'Above 10 Orders'
        END AS FrequencyGroup,

        CASE
            WHEN TotalOrders = 1 THEN 1
            WHEN TotalOrders <= 3 THEN 2
            WHEN TotalOrders <= 5 THEN 3
            WHEN TotalOrders <= 10 THEN 4
            ELSE 5
        END AS SortOrder

    FROM CustomerOrders
)

SELECT
    FrequencyGroup,
    COUNT(*) AS TotalCustomers,
    SUM(TotalOrders) AS TotalOrders,

    CAST(SUM(TotalSales) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(TotalProfit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS CustomerPercentage

FROM FrequencyGroups
GROUP BY FrequencyGroup, SortOrder
ORDER BY SortOrder;


-- =====================================================
-- 6. NEW VS EXISTING CUSTOMERS BY YEAR
-- Khach hang moi va khach hang cu theo nam
-- =====================================================

;WITH FirstPurchase AS
(
    SELECT
        CustomerID,
        MIN(OrderDate) AS FirstOrderDate
    FROM analytics.Sales
    GROUP BY CustomerID
),
CustomerYear AS
(
    SELECT
        CustomerID,
        YEAR(OrderDate) AS OrderYear,
        SUM(Sales) AS TotalSales,
        SUM(Profit) AS TotalProfit
    FROM analytics.Sales
    GROUP BY CustomerID, YEAR(OrderDate)
)

SELECT
    cy.OrderYear,

    COUNT(*) AS ActiveCustomers,

    SUM(
        CASE
            WHEN YEAR(fp.FirstOrderDate) = cy.OrderYear
            THEN 1 ELSE 0
        END
    ) AS NewCustomers,

    SUM(
        CASE
            WHEN YEAR(fp.FirstOrderDate) < cy.OrderYear
            THEN 1 ELSE 0
        END
    ) AS ExistingCustomers,

    CAST(
        SUM(
            CASE
                WHEN YEAR(fp.FirstOrderDate) = cy.OrderYear
                THEN cy.TotalSales ELSE 0
            END
        ) AS DECIMAL(18,2)
    ) AS NewCustomerSales,

    CAST(
        SUM(
            CASE
                WHEN YEAR(fp.FirstOrderDate) < cy.OrderYear
                THEN cy.TotalSales ELSE 0
            END
        ) AS DECIMAL(18,2)
    ) AS ExistingCustomerSales

FROM CustomerYear cy

INNER JOIN FirstPurchase fp
    ON cy.CustomerID = fp.CustomerID

GROUP BY cy.OrderYear
ORDER BY cy.OrderYear;


-- =====================================================
-- 7. RFM ANALYSIS - BASE METRICS
-- Tinh Recency, Frequency, Monetary
-- =====================================================

DECLARE @AnalysisDate DATE;

SELECT
    @AnalysisDate = DATEADD(DAY, 1, MAX(OrderDate))
FROM analytics.Sales;

DROP TABLE IF EXISTS #CustomerRFM;

SELECT
    CustomerID,
    MAX(CustomerName) AS CustomerName,
    MAX(Segment) AS Segment,

    MIN(OrderDate) AS FirstOrderDate,
    MAX(OrderDate) AS LastOrderDate,

    DATEDIFF(
        DAY,
        MAX(OrderDate),
        @AnalysisDate
    ) AS Recency,

    COUNT(DISTINCT OrderID) AS Frequency,

    SUM(Sales) AS Monetary,
    SUM(Profit) AS TotalProfit

INTO #CustomerRFM

FROM analytics.Sales
GROUP BY CustomerID;


SELECT TOP 20
    @AnalysisDate AS AnalysisDate,
    CustomerID,
    CustomerName,
    Segment,
    FirstOrderDate,
    LastOrderDate,
    Recency,
    Frequency,

    CAST(Monetary AS DECIMAL(18,2))
        AS Monetary,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit

FROM #CustomerRFM
ORDER BY Monetary DESC, CustomerID;


-- =====================================================
-- 8. RFM SCORING AND CUSTOMER SEGMENTATION
-- Cham diem va phan nhom khach hang
-- =====================================================

DROP TABLE IF EXISTS #CustomerRFMSegments;

;WITH RFMScores AS
(
    SELECT *,

        NTILE(5) OVER
        (
            ORDER BY Recency DESC, CustomerID
        ) AS R_Score,

        NTILE(5) OVER
        (
            ORDER BY Frequency ASC, CustomerID
        ) AS F_Score,

        NTILE(5) OVER
        (
            ORDER BY Monetary ASC, CustomerID
        ) AS M_Score

    FROM #CustomerRFM
)

SELECT
    *,

    CONCAT(
        R_Score,
        F_Score,
        M_Score
    ) AS RFM_Score,

    R_Score + F_Score + M_Score
        AS RFM_TotalScore,

    CASE

        WHEN R_Score >= 4
         AND F_Score >= 4
         AND M_Score >= 4
            THEN 'Champions'

        WHEN R_Score <= 2
         AND (F_Score >= 4 OR M_Score >= 4)
            THEN 'At Risk'

        WHEN R_Score >= 3
         AND F_Score >= 4
            THEN 'Loyal Customers'

        WHEN R_Score >= 4
         AND Frequency = 1
            THEN 'New Customers'

        WHEN R_Score >= 4
         AND F_Score <= 3
            THEN 'Potential Loyalists'

        WHEN R_Score <= 2
         AND F_Score <= 2
         AND M_Score <= 2
            THEN 'Hibernating'

        ELSE 'Regular Customers'

    END AS CustomerGroup

INTO #CustomerRFMSegments

FROM RFMScores;


SELECT TOP 30
    CustomerID,
    CustomerName,
    Recency,
    Frequency,

    CAST(Monetary AS DECIMAL(18,2))
        AS Monetary,

    R_Score,
    F_Score,
    M_Score,
    RFM_Score,
    RFM_TotalScore,
    CustomerGroup

FROM #CustomerRFMSegments

ORDER BY
    RFM_TotalScore DESC,
    Monetary DESC,
    CustomerID;


-- =====================================================
-- 9. RFM SEGMENT PERFORMANCE
-- Hieu qua kinh doanh theo nhom RFM
-- =====================================================

SELECT
    CustomerGroup,
    COUNT(*) AS TotalCustomers,

    CAST(
        COUNT(*) * 100.0 /
        NULLIF(SUM(COUNT(*)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS CustomerPercentage,

    CAST(
        AVG(CAST(Recency AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS AvgRecency,

    CAST(
        AVG(CAST(Frequency AS DECIMAL(10,2)))
        AS DECIMAL(10,2)
    ) AS AvgFrequency,

    CAST(SUM(Monetary) AS DECIMAL(18,2))
        AS TotalSales,

    CAST(SUM(TotalProfit) AS DECIMAL(18,2))
        AS TotalProfit,

    CAST(AVG(Monetary) AS DECIMAL(18,2))
        AS AvgCustomerValue,

    CAST(
        SUM(TotalProfit) * 100.0 /
        NULLIF(SUM(Monetary), 0)
        AS DECIMAL(10,2)
    ) AS ProfitMargin,

    CAST(
        SUM(Monetary) * 100.0 /
        NULLIF(SUM(SUM(Monetary)) OVER(), 0)
        AS DECIMAL(10,2)
    ) AS SalesContribution

FROM #CustomerRFMSegments

GROUP BY CustomerGroup
ORDER BY TotalSales DESC;


-- =====================================================
-- 10. HIGH-VALUE CUSTOMERS AT RISK
-- Khach hang gia tri cao co nguy co giam tuong tac
-- =====================================================

SELECT TOP 20
    CustomerID,
    CustomerName,
    Segment,
    LastOrderDate,
    Recency,
    Frequency,

    CAST(Monetary AS DECIMAL(18,2))
        AS Monetary,

    CAST(TotalProfit AS DECIMAL(18,2))
        AS TotalProfit,

    RFM_Score,
    CustomerGroup

FROM #CustomerRFMSegments

WHERE CustomerGroup = 'At Risk'

ORDER BY Monetary DESC, CustomerID;


-- =====================================================
-- 11. RFM DATA VALIDATION
-- Doi chieu du lieu sau phan nhom RFM
-- =====================================================

SELECT
    'Original Sales' AS DataSource,
    COUNT(DISTINCT CustomerID) AS TotalCustomers,
    COUNT(DISTINCT OrderID) AS TotalOrders,

    CAST(SUM(Sales) AS DECIMAL(18,4))
        AS TotalSales,

    CAST(SUM(Profit) AS DECIMAL(18,4))
        AS TotalProfit

FROM analytics.Sales

UNION ALL

SELECT
    'RFM Segmentation',
    COUNT(*),
    SUM(Frequency),

    CAST(SUM(Monetary) AS DECIMAL(18,4)),

    CAST(SUM(TotalProfit) AS DECIMAL(18,4))

FROM #CustomerRFMSegments;


-- =====================================================
-- 12. RFM SCORE DISTRIBUTION
-- Kiem tra phan bo diem RFM
-- =====================================================

SELECT
    R_Score,
    F_Score,
    M_Score,
    COUNT(*) AS TotalCustomers

FROM #CustomerRFMSegments

GROUP BY
    R_Score,
    F_Score,
    M_Score

ORDER BY
    R_Score DESC,
    F_Score DESC,
    M_Score DESC;


-- =====================================================
-- END OF CUSTOMER ANALYSIS
-- =====================================================
