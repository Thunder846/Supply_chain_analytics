USE SupplyChainDB;
GO

-- 1. Row count verification (must match CSV counts exactly)
SELECT 'DimDate'                 AS TableName, COUNT(*) AS ActualRows, 1130 AS ExpectedRows FROM dbo.DimDate                 UNION ALL
SELECT 'DimMonth',                             COUNT(*),               36                   FROM dbo.DimMonth                UNION ALL
SELECT 'DimRegion',                            COUNT(*),               23                   FROM dbo.DimRegion               UNION ALL
SELECT 'DimShipping',                          COUNT(*),               4                    FROM dbo.DimShipping             UNION ALL
SELECT 'DimCategory',                          COUNT(*),               51                   FROM dbo.DimCategory             UNION ALL
SELECT 'DimYear',                              COUNT(*),               4                    FROM dbo.DimYear                 UNION ALL
SELECT 'FactCategory',                         COUNT(*),               51                   FROM dbo.FactCategory            UNION ALL
SELECT 'FactMonthlyTrend',                     COUNT(*),               36                   FROM dbo.FactMonthlyTrend        UNION ALL
SELECT 'FactRegionPerformance',                COUNT(*),               212                  FROM dbo.FactRegionPerformance   UNION ALL
SELECT 'FactShippingPerformance',              COUNT(*),               4                    FROM dbo.FactShippingPerformance UNION ALL
SELECT 'FactSLAHeatmap',                       COUNT(*),               92                   FROM dbo.FactSLAHeatmap          UNION ALL
SELECT 'FactSummary',                          COUNT(*),               1                    FROM dbo.FactSummary;

-- 2. Executive KPI benchmark check
SELECT * FROM dbo.FactSummary;

-- 3. Shipping mode SLA breach check
SELECT
    sh.ShippingMode,
    f.TotalOrders,
    f.OTDRatePct,
    f.SLABreachPct,
    f.AvgDaysVariance
FROM dbo.FactShippingPerformance f
JOIN dbo.DimShipping sh ON f.ShippingKey = sh.ShippingKey
ORDER BY f.SLABreachPct DESC;

-- 4. Worst-performing region x shipping mode combinations
SELECT TOP 10
    r.OrderRegion,
    sh.ShippingMode,
    f.TotalOrders,
    f.SLABreachPct,
    f.RiskCategory
FROM dbo.FactSLAHeatmap f
JOIN dbo.DimRegion   r  ON f.RegionKey   = r.RegionKey
JOIN dbo.DimShipping sh ON f.ShippingKey = sh.ShippingKey
ORDER BY f.SLABreachPct DESC, f.TotalOrders DESC;
GO
