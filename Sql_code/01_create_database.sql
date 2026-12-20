USE master;
GO

IF DB_ID('SupplyChainDB') IS NOT NULL
BEGIN
    ALTER DATABASE SupplyChainDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SupplyChainDB;
END
GO

CREATE DATABASE SupplyChainDB;
GO

USE SupplyChainDB;
GO

CREATE SCHEMA stg;
GO

PRINT 'SupplyChainDB and stg schema created successfully.';
GO
