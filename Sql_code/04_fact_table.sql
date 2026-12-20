USE SupplyChainDB;
GO

DROP TABLE IF EXISTS
    dbo.FactCategory, dbo.FactMonthlyTrend, dbo.FactRegionPerformance,
    dbo.FactShippingPerformance, dbo.FactSLAHeatmap, dbo.FactSummary;
GO

-- =========================================
-- 1. CREATE FACT TABLES
-- =========================================

CREATE TABLE dbo.FactCategory (
    CategoryKey     INT PRIMARY KEY,
    TotalOrders     INT,
    TotalUnits      INT,
    TotalRevenue    DECIMAL(18,2),
    TotalProfit     DECIMAL(18,2),
    MarginPct       DECIMAL(8,2),
    OTDRatePct      DECIMAL(8,2),
    SLABreachPct    DECIMAL(8,2),
    PerfectOrderPct DECIMAL(8,2),
    CONSTRAINT FK_FactCategory_DimCategory FOREIGN KEY (CategoryKey) REFERENCES dbo.DimCategory(CategoryKey)
);

CREATE TABLE dbo.FactMonthlyTrend (
    MonthKey        INT PRIMARY KEY,
    TotalOrders     INT,
    TotalRevenue    DECIMAL(18,2),
    TotalProfit     DECIMAL(18,2),
    OTDRatePct      DECIMAL(8,2),
    OTIFRatePct     DECIMAL(8,2),
    SLABreachPct    DECIMAL(8,2),
    PerfectOrderPct DECIMAL(8,2),
    AvgDaysVariance DECIMAL(8,2),
    CONSTRAINT FK_FactMonthlyTrend_DimMonth FOREIGN KEY (MonthKey) REFERENCES dbo.DimMonth(MonthKey)
);

CREATE TABLE dbo.FactRegionPerformance (
    RegionKey         INT,
    ShippingKey       INT,
    YearKey           INT,
    TotalOrders       INT,
    TotalRevenue      DECIMAL(18,2),
    TotalProfit       DECIMAL(18,2),
    OTDRatePct        DECIMAL(8,2),
    OTIFRatePct       DECIMAL(8,2),
    SLABreachPct      DECIMAL(8,2),
    PerfectOrderPct   DECIMAL(8,2),
    AvgDaysToShip     DECIMAL(8,2),
    AvgDaysVariance   DECIMAL(8,2),
    OTDRankWorstFirst INT,
    CONSTRAINT PK_FactRegionPerformance PRIMARY KEY (RegionKey, ShippingKey, YearKey),
    CONSTRAINT FK_FactRegion_DimRegion   FOREIGN KEY (RegionKey)   REFERENCES dbo.DimRegion(RegionKey),
    CONSTRAINT FK_FactRegion_DimShipping FOREIGN KEY (ShippingKey) REFERENCES dbo.DimShipping(ShippingKey),
    CONSTRAINT FK_FactRegion_DimYear     FOREIGN KEY (YearKey)     REFERENCES dbo.DimYear(YearKey)
);

CREATE TABLE dbo.FactShippingPerformance (
    ShippingKey      INT PRIMARY KEY,
    TotalOrders      INT,
    TotalRevenue     DECIMAL(18,2),
    OTDRatePct       DECIMAL(8,2),
    OTIFRatePct      DECIMAL(8,2),
    SLABreachPct     DECIMAL(8,2),
    PerfectOrderPct  DECIMAL(8,2),
    AvgActualDays    DECIMAL(8,2),
    AvgPromisedDays  DECIMAL(8,2),
    AvgDaysVariance  DECIMAL(8,2),
    PctOfTotalOrders DECIMAL(8,2),
    CONSTRAINT FK_FactShipping_DimShipping FOREIGN KEY (ShippingKey) REFERENCES dbo.DimShipping(ShippingKey)
);

CREATE TABLE dbo.FactSLAHeatmap (
    RegionKey    INT,
    ShippingKey  INT,
    TotalOrders  INT,
    SLABreachPct DECIMAL(8,2),
    OTDRatePct   DECIMAL(8,2),
    AvgDaysLate  DECIMAL(8,2),
    RiskCategory NVARCHAR(50),
    CONSTRAINT PK_FactSLAHeatmap PRIMARY KEY (RegionKey, ShippingKey),
    CONSTRAINT FK_FactSLA_DimRegion   FOREIGN KEY (RegionKey)   REFERENCES dbo.DimRegion(RegionKey),
    CONSTRAINT FK_FactSLA_DimShipping FOREIGN KEY (ShippingKey) REFERENCES dbo.DimShipping(ShippingKey)
);

CREATE TABLE dbo.FactSummary (
    SummaryID        INT PRIMARY KEY,
    TotalLineItems   INT,
    TotalOrders      INT,
    TotalUnitsSold   INT,
    TotalRevenue     DECIMAL(18,2),
    TotalProfit      DECIMAL(18,2),
    ProfitMarginPct  DECIMAL(8,2),
    OTDRatePct       DECIMAL(8,2),
    OTIFRatePct      DECIMAL(8,2),
    SLABreachPct     DECIMAL(8,2),
    PerfectOrderPct  DECIMAL(8,2),
    CompleteOrderPct DECIMAL(8,2),
    AvgDaysToShip    DECIMAL(8,2),
    AvgDaysVariance  DECIMAL(8,2)
);
GO

-- =========================================
-- 2. POPULATE FACT TABLES
-- =========================================

INSERT INTO dbo.FactCategory
SELECT
    c.CategoryKey,
    TRY_CONVERT(INT, s.total_orders),
    TRY_CONVERT(INT, s.total_units),
    TRY_CONVERT(DECIMAL(18,2), s.total_revenue),
    TRY_CONVERT(DECIMAL(18,2), s.total_profit),
    TRY_CONVERT(DECIMAL(8,2),  s.margin_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.otd_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.sla_breach_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.perfect_order_pct)
FROM stg.Category s
JOIN dbo.DimCategory c
    ON s.department_name = c.DepartmentName
   AND s.category_name   = c.CategoryName;

INSERT INTO dbo.FactMonthlyTrend
SELECT
    m.MonthKey,
    TRY_CONVERT(INT, s.total_orders),
    TRY_CONVERT(DECIMAL(18,2), s.total_revenue),
    TRY_CONVERT(DECIMAL(18,2), s.total_profit),
    TRY_CONVERT(DECIMAL(8,2),  s.otd_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.otif_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.sla_breach_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.perfect_order_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.avg_days_variance)
FROM stg.Monthly_Trend s
JOIN dbo.DimMonth m
    ON s.year_month = m.YearMonth;

INSERT INTO dbo.FactRegionPerformance
SELECT
    r.RegionKey,
    sh.ShippingKey,
    y.YearKey,
    TRY_CONVERT(INT, s.total_orders),
    TRY_CONVERT(DECIMAL(18,2), s.total_revenue),
    TRY_CONVERT(DECIMAL(18,2), s.total_profit),
    TRY_CONVERT(DECIMAL(8,2),  s.otd_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.otif_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.sla_breach_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.perfect_order_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.avg_days_to_ship),
    TRY_CONVERT(DECIMAL(8,2),  s.avg_days_variance),
    TRY_CONVERT(INT, s.otd_rank_worst_first)
FROM stg.Region_2 s
JOIN dbo.DimRegion   r  ON s.order_region = r.OrderRegion AND s.market = r.Market
JOIN dbo.DimShipping sh ON s.shipping_mode = sh.ShippingMode
JOIN dbo.DimYear     y  ON TRY_CONVERT(INT, s.order_year) = y.YearValue;

INSERT INTO dbo.FactShippingPerformance
SELECT
    sh.ShippingKey,
    TRY_CONVERT(INT, s.total_orders),
    TRY_CONVERT(DECIMAL(18,2), s.total_revenue),
    TRY_CONVERT(DECIMAL(8,2),  s.otd_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.otif_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.sla_breach_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.perfect_order_pct),
    TRY_CONVERT(DECIMAL(8,2),  s.avg_actual_days),
    TRY_CONVERT(DECIMAL(8,2),  s.avg_promised_days),
    TRY_CONVERT(DECIMAL(8,2),  s.avg_days_variance),
    TRY_CONVERT(DECIMAL(8,2),  s.pct_of_total_orders)
FROM stg.ShippingMode s
JOIN dbo.DimShipping sh
    ON s.shipping_mode = sh.ShippingMode;

INSERT INTO dbo.FactSLAHeatmap
SELECT
    r.RegionKey,
    sh.ShippingKey,
    TRY_CONVERT(INT, s.total_orders),
    TRY_CONVERT(DECIMAL(8,2), s.sla_breach_pct),
    TRY_CONVERT(DECIMAL(8,2), s.otd_rate_pct),
    TRY_CONVERT(DECIMAL(8,2), s.avg_days_late),
    s.risk_category
FROM stg.SLA_Heatmap s
JOIN dbo.DimRegion   r  ON s.order_region  = r.OrderRegion
JOIN dbo.DimShipping sh ON s.shipping_mode = sh.ShippingMode;

INSERT INTO dbo.FactSummary
SELECT
    1,
    TRY_CONVERT(INT, total_line_items),
    TRY_CONVERT(INT, total_orders),
    TRY_CONVERT(INT, total_units_sold),
    TRY_CONVERT(DECIMAL(18,2), total_revenue),
    TRY_CONVERT(DECIMAL(18,2), total_profit),
    TRY_CONVERT(DECIMAL(8,2),  profit_margin_pct),
    TRY_CONVERT(DECIMAL(8,2),  otd_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  otif_rate_pct),
    TRY_CONVERT(DECIMAL(8,2),  sla_breach_pct),
    TRY_CONVERT(DECIMAL(8,2),  perfect_order_pct),
    TRY_CONVERT(DECIMAL(8,2),  complete_order_pct),
    TRY_CONVERT(DECIMAL(8,2),  avg_days_to_ship),
    TRY_CONVERT(DECIMAL(8,2),  avg_days_variance)
FROM stg.Summary;
GO
