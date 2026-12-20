USE Supply_chain_anal;
GO

-- Load CSVs into staging tables
BULK INSERT stg.Category      FROM 'C:\SupplyChainData\Category.csv'      WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Date          FROM 'C:\SupplyChainData\Date.csv'          WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Month         FROM 'C:\SupplyChainData\Month.csv'         WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Monthly_Trend FROM 'C:\SupplyChainData\Monthly_Trend.csv' WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Region        FROM 'C:\SupplyChainData\Region.csv'        WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Region_2      FROM 'C:\SupplyChainData\Region_2.csv'      WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.Shipping      FROM 'C:\SupplyChainData\Shipping.csv'      WITH (FORMAT = 'CSV', FIRSTROW = 2);
BULK INSERT stg.ShippingMode  FROM 'C:\SupplyChainData\ShippingMode.csv'  WITH (FORMAT = 'CSV', FIRSTROW = 2);
GO

-- Validate row counts
SELECT 'Category'      AS Table_Name, COUNT(*) AS Total_Rows FROM stg.Category      UNION ALL
SELECT 'Date',                        COUNT(*)               FROM stg.Date          UNION ALL
SELECT 'Month',                       COUNT(*)               FROM stg.Month         UNION ALL
SELECT 'Monthly_Trend',               COUNT(*)               FROM stg.Monthly_Trend UNION ALL
SELECT 'Region',                      COUNT(*)               FROM stg.Region        UNION ALL
SELECT 'Region_2',                    COUNT(*)               FROM stg.Region_2      UNION ALL
SELECT 'Shipping',                    COUNT(*)               FROM stg.Shipping      UNION ALL
SELECT 'ShippingMode',                COUNT(*)               FROM stg.ShippingMode;
GO
