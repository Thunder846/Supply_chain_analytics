USE SupplyChainDB;
GO

-- Drop dependent fact tables first if re-running from scratch
DROP TABLE IF EXISTS
    dbo.FactCategory, dbo.FactMonthlyTrend, dbo.FactRegionPerformance,
    dbo.FactShippingPerformance, dbo.FactSLAHeatmap, dbo.FactSummary;

DROP TABLE IF EXISTS
    dbo.DimDate, dbo.DimMonth, dbo.DimRegion,
    dbo.DimShipping, dbo.DimCategory, dbo.DimYear;
GO

-- =========================================
-- 1. CREATE DIMENSION TABLES
-- =========================================

CREATE TABLE dbo.DimDate (
    DateKey     INT PRIMARY KEY,
    FullDate    DATE NOT NULL,
    [Year]      INT NOT NULL,
    [Quarter]   INT NOT NULL,
    MonthNumber INT NOT NULL,
    MonthName   NVARCHAR(30) NOT NULL,
    WeekNumber  INT NOT NULL,
    DayOfMonth  INT NOT NULL,
    DayName     NVARCHAR(30) NOT NULL,
    IsWeekend   BIT NOT NULL,
    IsFullYear  BIT NOT NULL,
    YearMonth   CHAR(7) NOT NULL
);

CREATE TABLE dbo.DimMonth (
    MonthKey     INT IDENTITY(1,1) PRIMARY KEY,
    YearMonth    CHAR(7) NOT NULL UNIQUE,
    OrderYear    INT NOT NULL,
    OrderMonth   INT NOT NULL,
    OrderQuarter INT NOT NULL,
    MonthName    NVARCHAR(30) NOT NULL,
    MonthSortKey INT NOT NULL
);

CREATE TABLE dbo.DimRegion (
    RegionKey   INT PRIMARY KEY,
    OrderRegion NVARCHAR(100) NOT NULL UNIQUE,
    Market      NVARCHAR(100) NOT NULL
);

CREATE TABLE dbo.DimShipping (
    ShippingKey  INT PRIMARY KEY,
    ShippingMode NVARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE dbo.DimCategory (
    CategoryKey    INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL,
    CategoryName   NVARCHAR(150) NOT NULL,
    CONSTRAINT UQ_DimCategory UNIQUE (DepartmentName, CategoryName)
);

CREATE TABLE dbo.DimYear (
    YearKey   INT IDENTITY(1,1) PRIMARY KEY,
    YearValue INT NOT NULL UNIQUE
);
GO

-- =========================================
-- 2. POPULATE DIMENSION TABLES
-- =========================================

INSERT INTO dbo.DimDate
SELECT
    TRY_CONVERT(INT,  date_key),
    TRY_CONVERT(DATE, full_date),
    TRY_CONVERT(INT,  [year]),
    TRY_CONVERT(INT,  [quarter]),
    TRY_CONVERT(INT,  [month]),
    month_name,
    TRY_CONVERT(INT,  [week]),
    TRY_CONVERT(INT,  day_of_month),
    day_name,
    TRY_CONVERT(BIT,  is_weekend),
    TRY_CONVERT(BIT,  is_full_year),
    CAST(year_month AS CHAR(7))
FROM stg.[Date];

INSERT INTO dbo.DimMonth (YearMonth, OrderYear, OrderMonth, OrderQuarter, MonthName, MonthSortKey)
SELECT DISTINCT
    CAST(year_month AS CHAR(7)),
    TRY_CONVERT(INT, order_year),
    TRY_CONVERT(INT, order_month),
    TRY_CONVERT(INT, order_quarter),
    month_name,
    TRY_CONVERT(INT, month_sort_key)
FROM stg.[Month];

INSERT INTO dbo.DimRegion (RegionKey, OrderRegion, Market)
SELECT
    TRY_CONVERT(INT, region_key),
    order_region,
    market
FROM stg.Region;

INSERT INTO dbo.DimShipping (ShippingKey, ShippingMode)
SELECT
    TRY_CONVERT(INT, shipping_key),
    shipping_mode
FROM stg.Shipping;

INSERT INTO dbo.DimCategory (DepartmentName, CategoryName)
SELECT DISTINCT
    department_name,
    category_name
FROM stg.Category;

INSERT INTO dbo.DimYear (YearValue)
SELECT DISTINCT TRY_CONVERT(INT, order_year)
FROM stg.Region_2
WHERE TRY_CONVERT(INT, order_year) IS NOT NULL
ORDER BY TRY_CONVERT(INT, order_year);
GO
