USE SupplyChainDB;
GO

-- =========================================
-- 1. CREATE STAGING TABLES (EXACT CSV ORDER)
-- =========================================

DROP TABLE IF EXISTS
    stg.Category, stg.[Date], stg.[Month], stg.Monthly_Trend,
    stg.Region, stg.Region_2, stg.Shipping, stg.ShippingMode,
    stg.SLA_Heatmap, stg.Summary;
GO

CREATE TABLE stg.Category (
    department_name   NVARCHAR(100),
    category_name     NVARCHAR(150),
    total_orders      NVARCHAR(50),
    total_units       NVARCHAR(50),
    total_revenue     NVARCHAR(50),
    total_profit      NVARCHAR(50),
    margin_pct        NVARCHAR(50),
    otd_rate_pct      NVARCHAR(50),
    sla_breach_pct    NVARCHAR(50),
    perfect_order_pct NVARCHAR(50)
);

CREATE TABLE stg.[Date] (
    date_key     NVARCHAR(50),
    full_date    NVARCHAR(50),
    [year]       NVARCHAR(50),
    [quarter]    NVARCHAR(50),
    [month]      NVARCHAR(50),
    month_name   NVARCHAR(30),
    [week]       NVARCHAR(50),
    day_of_month NVARCHAR(50),
    day_name     NVARCHAR(30),
    is_weekend   NVARCHAR(10),
    is_full_year NVARCHAR(10),
    year_month   NVARCHAR(10)
);

CREATE TABLE stg.[Month] (
    year_month     NVARCHAR(10),
    order_year     NVARCHAR(50),
    order_month    NVARCHAR(50),
    order_quarter  NVARCHAR(50),
    month_name     NVARCHAR(30),
    month_sort_key NVARCHAR(50)
);

CREATE TABLE stg.Monthly_Trend (
    order_year        NVARCHAR(50),
    order_month       NVARCHAR(50),
    month_name        NVARCHAR(30),
    order_quarter     NVARCHAR(50),
    year_month        NVARCHAR(10),
    total_orders      NVARCHAR(50),
    total_revenue     NVARCHAR(50),
    total_profit      NVARCHAR(50),
    otd_rate_pct      NVARCHAR(50),
    otif_rate_pct     NVARCHAR(50),
    sla_breach_pct    NVARCHAR(50),
    perfect_order_pct NVARCHAR(50),
    avg_days_variance NVARCHAR(50)
);

CREATE TABLE stg.Region (
    region_key   NVARCHAR(50),
    order_region NVARCHAR(100),
    market       NVARCHAR(100)
);

CREATE TABLE stg.Region_2 (
    order_region         NVARCHAR(100),
    market               NVARCHAR(100),
    total_orders         NVARCHAR(50),
    total_revenue        NVARCHAR(50),
    total_profit         NVARCHAR(50),
    otd_rate_pct         NVARCHAR(50),
    otif_rate_pct        NVARCHAR(50),
    sla_breach_pct       NVARCHAR(50),
    perfect_order_pct    NVARCHAR(50),
    avg_days_to_ship     NVARCHAR(50),
    avg_days_variance    NVARCHAR(50),
    otd_rank_worst_first NVARCHAR(50),
    order_year           NVARCHAR(50),
    shipping_mode        NVARCHAR(100)
);

CREATE TABLE stg.Shipping (
    shipping_key  NVARCHAR(50),
    shipping_mode NVARCHAR(100)
);

CREATE TABLE stg.ShippingMode (
    shipping_mode       NVARCHAR(100),
    total_orders        NVARCHAR(50),
    total_revenue       NVARCHAR(50),
    otd_rate_pct        NVARCHAR(50),
    otif_rate_pct       NVARCHAR(50),
    sla_breach_pct      NVARCHAR(50),
    perfect_order_pct   NVARCHAR(50),
    avg_actual_days     NVARCHAR(50),
    avg_promised_days   NVARCHAR(50),
    avg_days_variance   NVARCHAR(50),
    pct_of_total_orders NVARCHAR(50)
);

CREATE TABLE stg.SLA_Heatmap (
    order_region   NVARCHAR(100),
    shipping_mode  NVARCHAR(100),
    total_orders   NVARCHAR(50),
    sla_breach_pct NVARCHAR(50),
    otd_rate_pct   NVARCHAR(50),
    avg_days_late  NVARCHAR(50),
    risk_category  NVARCHAR(50)
);

CREATE TABLE stg.Summary (
    total_line_items   NVARCHAR(50),
    total_orders       NVARCHAR(50),
    total_units_sold   NVARCHAR(50),
    total_revenue      NVARCHAR(50),
    total_profit       NVARCHAR(50),
    profit_margin_pct  NVARCHAR(50),
    otd_rate_pct       NVARCHAR(50),
    otif_rate_pct      NVARCHAR(50),
    sla_breach_pct     NVARCHAR(50),
    perfect_order_pct  NVARCHAR(50),
    complete_order_pct NVARCHAR(50),
    avg_days_to_ship   NVARCHAR(50),
    avg_days_variance  NVARCHAR(50)
);
GO

-- =========================================
-- 2. BULK INSERT ALL 10 CSV FILES
-- =========================================

BULK INSERT stg.Category      FROM 'C:\SupplyChainData\Category.csv'      WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.[Date]        FROM 'C:\SupplyChainData\Date.csv'          WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.[Month]       FROM 'C:\SupplyChainData\Month.csv'         WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Monthly_Trend FROM 'C:\SupplyChainData\Monthly_Trend.csv' WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Region        FROM 'C:\SupplyChainData\Region.csv'        WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Region_2      FROM 'C:\SupplyChainData\Region_2.csv'      WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Shipping      FROM 'C:\SupplyChainData\Shipping.csv'      WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.ShippingMode  FROM 'C:\SupplyChainData\ShippingMode.csv'  WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.SLA_Heatmap   FROM 'C:\SupplyChainData\SLA_Heatmap.csv'   WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Summary       FROM 'C:\SupplyChainData\Summary.csv'       WITH (FORMAT = 'CSV', FIRSTROW = 2);
GO

-- =========================================
-- 3. VERIFY STAGING ROW COUNTS
-- =========================================

SELECT 'Category'      AS TableName, COUNT(*) AS LoadedRows, 51   AS ExpectedRows FROM stg.Category      UNION ALL
SELECT 'Date',                       COUNT(*),               1130                 FROM stg.[Date]        UNION ALL
SELECT 'Month',                      COUNT(*),               36                   FROM stg.[Month]       UNION ALL
SELECT 'Monthly_Trend',              COUNT(*),               36                   FROM stg.Monthly_Trend UNION ALL
SELECT 'Region',                     COUNT(*),               23                   FROM stg.Region        UNION ALL
SELECT 'Region_2',                   COUNT(*),               212                  FROM stg.Region_2      UNION ALL
SELECT 'Shipping',                   COUNT(*),               4                    FROM stg.Shipping      UNION ALL
SELECT 'ShippingMode',               COUNT(*),               4                    FROM stg.ShippingMode  UNION ALL
SELECT 'SLA_Heatmap',                COUNT(*),               92                   FROM stg.SLA_Heatmap   UNION ALL
SELECT 'Summary',                    COUNT(*),               1                    FROM stg.Summary;
GO
