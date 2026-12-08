CREATE DATABASE Global_Logistics_DB;
GO

USE Global_Logistics_DB;
GO
--Create Global Logistics database
SELECT DB_NAME() AS Current_Database;

USE Global_Logistics_DB;
GO

CREATE TABLE Carrier_Master
(
    Carrier_ID NVARCHAR(50) PRIMARY KEY,
    Carrier_Name NVARCHAR(200),
    Carrier_Type NVARCHAR(100),
    Contact_Details NVARCHAR(500),
    Service_Status NVARCHAR(100)
);
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES

WHERE TABLE_NAME = 'Carrier_Master';

USE Global_Logistics_DB;
GO

-- 1. CUSTOMER MASTER
CREATE TABLE Customer_Master
(
    Customer_ID NVARCHAR(50) PRIMARY KEY,
    Customer_Name NVARCHAR(200),
    Customer_Type NVARCHAR(100),
    Customer_Location NVARCHAR(200),
    Contact_Details NVARCHAR(500),
    Customer_Status NVARCHAR(100)
);

-- 2. CONTAINER MASTER
CREATE TABLE Container_Master
(
    Container_ID NVARCHAR(50) PRIMARY KEY,
    Container_Number NVARCHAR(100),
    Container_Type NVARCHAR(100),
    Capacity INT,
    Container_Status NVARCHAR(100),
    Invalid_Capacity BIT
);

-- 3. WAREHOUSE MASTER
CREATE TABLE Warehouse_Master
(
    Warehouse_ID NVARCHAR(50) PRIMARY KEY,
    Warehouse_Name NVARCHAR(200),
    Warehouse_Location NVARCHAR(200),
    Storage_Capacity INT,
    Warehouse_Type NVARCHAR(100),
    Invalid_Storage_Capacity BIT
);

-- 4. PORT REFERENCE
CREATE TABLE Port_Reference
(
    Port_ID NVARCHAR(50) PRIMARY KEY,
    Port_Name NVARCHAR(200) NULL,
    Country NVARCHAR(100) NULL,
    Port_Type NVARCHAR(100) NULL,
    Port_Status NVARCHAR(100) NULL,
    Data_Quality_Status NVARCHAR(100)
);
GO

-- VERIFY CREATED TABLES
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
AND TABLE_NAME IN
(
    'Carrier_Master',
    'Customer_Master',
    'Container_Master',
    'Warehouse_Master',
    'Port_Reference'
)
ORDER BY TABLE_NAME;

USE Global_Logistics_DB;
GO

-- 1. SHIPMENT DETAILS
CREATE TABLE Shipment_Details
(
    Shipment_ID NVARCHAR(50) PRIMARY KEY,
    Shipment_Date DATETIME2 NULL,
    Customer_ID NVARCHAR(50),
    Container_ID NVARCHAR(50),
    Carrier_ID NVARCHAR(50),
    Origin_Port_ID NVARCHAR(50),
    Destination_Port_ID NVARCHAR(50),
    Vessel_ID NVARCHAR(50),
    Shipment_Weight DECIMAL(18,3),
    Shipment_Status NVARCHAR(100),
    Expected_Delivery_Date DATETIME2 NULL,
    Actual_Delivery_Date DATETIME2 NULL,
    Weight_Imputed BIT,
    Shipment_Date_Original NVARCHAR(100) NULL,
    Expected_Delivery_Date_Original DATETIME2 NULL,
    Actual_Delivery_Date_Original DATETIME2 NULL,
    Invalid_Shipment_Date BIT,
    Expected_Before_Shipment BIT,
    Actual_Before_Shipment BIT,
    Delivered_Missing_Date BIT
);

-- 2. VESSEL SCHEDULE
CREATE TABLE Vessel_Schedule
(
    Schedule_ID INT IDENTITY(1,1) PRIMARY KEY,
    Vessel_ID NVARCHAR(50),
    Vessel_Name NVARCHAR(200),
    Carrier_ID NVARCHAR(50),
    Origin_Port_ID NVARCHAR(50),
    Destination_Port_ID NVARCHAR(50),
    Departure_Date DATETIME2 NULL,
    Arrival_Date DATETIME2 NULL,
    Vessel_Status NVARCHAR(100),
    Departure_Date_Invalid BIT,
    Arrival_Date_Invalid BIT,
    Arrival_Before_Departure BIT
);

-- 3. CUSTOMS CLEARANCE
CREATE TABLE Customs_Clearance
(
    Clearance_ID NVARCHAR(50) PRIMARY KEY,
    Shipment_ID NVARCHAR(50),
    Clearance_Status NVARCHAR(100),
    Clearance_Date DATETIME2 NULL,
    Customs_Fee DECIMAL(18,2) NULL,
    Invalid_Clearance_Date BIT,
    Cleared_Missing_Date BIT,
    Missing_Customs_Fee BIT,
    Invalid_Customs_Fee BIT,
    Repeated_Shipment_ID BIT
);

-- 4. DELIVERY TRACKING
CREATE TABLE Delivery_Tracking
(
    Tracking_ID NVARCHAR(50) PRIMARY KEY,
    Shipment_ID NVARCHAR(50),
    Current_Location NVARCHAR(200),
    Delivery_Status NVARCHAR(100),
    Delivery_Date DATETIME2 NULL,
    Delivery_Date_Invalid BIT
);

-- 5. COST ANALYSIS
CREATE TABLE Cost_Analysis
(
    Cost_ID NVARCHAR(50) PRIMARY KEY,
    Shipment_ID NVARCHAR(50),
    Transportation_Cost DECIMAL(18,2),
    Warehouse_Cost DECIMAL(18,2),
    Customs_Cost DECIMAL(18,2),
    Total_Logistics_Cost DECIMAL(18,2),
    Transportation_Cost_Invalid BIT,
    Warehouse_Cost_Invalid BIT,
    Customs_Cost_Invalid BIT,
    Total_Logistics_Cost_Invalid BIT,
    Calculated_Total_Cost DECIMAL(18,2),
    Cost_Difference DECIMAL(18,2),
    Total_Cost_Mismatch BIT
);
GO

-- VERIFY ALL TABLES
SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME;

SELECT name
FROM sys.databases
WHERE name = 'Global_Logistics_DB';


USE Global_Logistics_DB;
GO

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME


USE Global_Logistics_DB;
GO

SELECT COUNT(*) AS Total_Records
FROM Shipment_Details;

SELECT COUNT(*) AS Total_Containers
FROM dbo.Container_Master



USE Global_Logistics_DB;
GO

SELECT 'Shipment_Details' AS TableName, COUNT(*) AS TotalRows FROM dbo.Shipment_Details
UNION ALL
SELECT 'Container_Master', COUNT(*) FROM dbo.Container_Master
UNION ALL
SELECT 'Carrier_Master', COUNT(*) FROM dbo.Carrier_Master
UNION ALL
SELECT 'Customer_Master', COUNT(*) FROM dbo.Customer_Master
UNION ALL
SELECT 'Port_Master', COUNT(*) FROM dbo.Port_Reference
UNION ALL
SELECT 'Vessel_Schedule', COUNT(*) FROM dbo.Vessel_Schedule
UNION ALL
SELECT 'Customs_Clearance', COUNT(*) FROM dbo.Customs_Clearance
UNION ALL
SELECT 'Delivery_Tracking', COUNT(*) FROM dbo.Delivery_Tracking
UNION ALL
SELECT 'Warehouse_Master', COUNT(*) FROM dbo.Warehouse_Master
UNION ALL
SELECT 'Cost_Analysis', COUNT(*) FROM dbo.Cost_Analysis


SELECT
    Shipment_ID,
    COUNT(*) AS Duplicate_Count
FROM dbo.Shipment_Details
GROUP BY Shipment_ID
HAVING COUNT(*) > 1;

--	How many shipments are loaded?
SELECT
    COUNT(*) AS Missing_Shipment_IDs
FROM dbo.Shipment_Details
WHERE Shipment_ID IS NULL
   OR LTRIM(RTRIM(Shipment_ID)) = '';

   SELECT
    Shipment_Status,
    COUNT(*) AS Total_Shipments
FROM Shipment_Details
GROUP BY Shipment_Status;

--How many records are in all 10 tables?
SELECT
    Shipment_Status,
    COUNT(*) AS Total_Shipments,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM dbo.Shipment_Details),
        2
    ) AS Percentage
FROM dbo.Shipment_Details
GROUP BY Shipment_Status
ORDER BY Total_Shipments DESC;


SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Shipment_Details'
  AND COLUMN_NAME IN (
      'Expected_Delivery_Date',
      'Actual_Delivery_Date'
  );

  
SELECT
    COUNT(*) AS Total_Delivered,

    SUM(CASE
        WHEN Actual_Delivery_Date <= Expected_Delivery_Date
        THEN 1 ELSE 0
    END) AS On_Time_Deliveries,

    SUM(CASE
        WHEN Actual_Delivery_Date > Expected_Delivery_Date
        THEN 1 ELSE 0
    END) AS Late_Deliveries,

    SUM(CASE
        WHEN Actual_Delivery_Date IS NULL
          OR Expected_Delivery_Date IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Delivery_Dates

FROM dbo.Shipment_Details
WHERE Shipment_Status = 'Delivered';






SELECT
    COUNT(*) AS Total_Late_Shipments,

    ROUND(
        AVG(
            CAST(
                DATEDIFF(
                    MINUTE,
                    Expected_Delivery_Date,
                    Actual_Delivery_Date
                ) AS FLOAT
            ) / 1440.0
        ),
        2
    ) AS Average_Delay_Days

FROM dbo.Shipment_Details
WHERE Shipment_Status = 'Delivered'
  AND Actual_Delivery_Date > Expected_Delivery_Date;


  
SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN (
      'Shipment_Details',
      'Carrier_Master'
  )
  AND (
      COLUMN_NAME LIKE '%Carrier%'
      OR COLUMN_NAME = 'Shipment_ID'
  )
ORDER BY TABLE_NAME, ORDINAL_POSITION;



SELECT
    C.Carrier_ID,
    C.Carrier_Name,
    COUNT(S.Shipment_ID) AS Total_Shipments
FROM dbo.Shipment_Details AS S
INNER JOIN dbo.Carrier_Master AS C
    ON S.Carrier_ID = C.Carrier_ID
GROUP BY
    C.Carrier_ID,
    C.Carrier_Name
ORDER BY Total_Shipments DESC;


SELECT
    C.Carrier_Name,

    COUNT(*) AS Total_Delivered,

    SUM(CASE
        WHEN S.Actual_Delivery_Date >
             S.Expected_Delivery_Date
        THEN 1 ELSE 0
    END) AS Late_Deliveries,

    ROUND(
        100.0 * SUM(CASE
            WHEN S.Actual_Delivery_Date >
                 S.Expected_Delivery_Date
            THEN 1 ELSE 0
        END)
        / NULLIF(
            SUM(CASE
                WHEN S.Actual_Delivery_Date IS NOT NULL
                 AND S.Expected_Delivery_Date IS NOT NULL
                THEN 1 ELSE 0
            END), 0
        ), 2
    ) AS Late_Delivery_Percentage

FROM dbo.Shipment_Details AS S

INNER JOIN dbo.Carrier_Master AS C
    ON S.Carrier_ID = C.Carrier_ID

WHERE S.Shipment_Status = 'Delivered'

GROUP BY C.Carrier_ID, C.Carrier_Name

ORDER BY Late_Delivery_Percentage asc;


SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN (
      'Shipment_Details',
      'Port_Master',
      'Port_Reference'
  )
  AND COLUMN_NAME LIKE '%Port%'
ORDER BY TABLE_NAME, ORDINAL_POSITION;



SELECT
    TABLE_NAME,
    COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN (
      'Shipment_Details',
      'Port_Master',
      'Port_Reference'
  )
  AND COLUMN_NAME LIKE '%Port%'
ORDER BY TABLE_NAME, COLUMN_NAME;



SELECT TOP 10
    P.Port_Name,
    P.Country,
    COUNT(S.Shipment_ID) AS Total_Shipments
FROM dbo.Shipment_Details AS S
INNER JOIN dbo.Port_Reference AS P
    ON S.Origin_Port_ID = P.Port_ID
GROUP BY
    P.Port_ID,
    P.Port_Name,
    P.Country
ORDER BY Total_Shipments DESC;


-- STEP 16: TOP 10 DESTINATION PORTS BY SHIPMENT VOLUME
-- Purpose: Identify the top 10 ports receiving
-- the highest number of shipments.

SELECT TOP 10
    P.Port_Name,
    P.Country,
    COUNT(S.Shipment_ID) AS Total_Shipments
FROM dbo.Shipment_Details AS S
INNER JOIN dbo.Port_Reference AS P
    ON S.Destination_Port_ID = P.Port_ID
GROUP BY
    P.Port_ID,
    P.Port_Name,
    P.Country
ORDER BY Total_Shipments DESC;


-- STEP 17: TOP 10 BUSIEST SHIPPING ROUTES
-- Purpose: Identify the top 10 routes with
-- the highest shipment volume.

SELECT TOP 10
    O.Port_Name AS Origin_Port,
    D.Port_Name AS Destination_Port,
    COUNT(S.Shipment_ID) AS Total_Shipments

FROM dbo.Shipment_Details AS S

INNER JOIN dbo.Port_Reference AS O
    ON S.Origin_Port_ID = O.Port_ID

INNER JOIN dbo.Port_Reference AS D
    ON S.Destination_Port_ID = D.Port_ID

GROUP BY
    O.Port_ID,
    O.Port_Name,
    D.Port_ID,
    D.Port_Name

ORDER BY Total_Shipments DESC;


-- STEP 18: TOTAL LOGISTICS COST ANALYSIS
-- Purpose: Calculate total transportation,
-- warehouse, customs and logistics expenses.

SELECT
    COUNT(*) AS Total_Cost_Records,

    SUM(Transportation_Cost)
        AS Total_Transportation_Cost,

    SUM(Warehouse_Cost)
        AS Total_Warehouse_Cost,

    SUM(Customs_Cost)
        AS Total_Customs_Cost,

    SUM(Total_Logistics_Cost)
        AS Total_Logistics_Cost

FROM dbo.Cost_Analysis;



-- STEP 19: AVERAGE LOGISTICS COST PER SHIPMENT
-- Purpose: Calculate the average transportation,
-- warehouse, customs and total logistics cost.

SELECT
    COUNT(*) AS Total_Cost_Records,

    ROUND(
        AVG(Transportation_Cost), 2
    ) AS Avg_Transportation_Cost,

    ROUND(
        AVG(Warehouse_Cost), 2
    ) AS Avg_Warehouse_Cost,

    ROUND(
        AVG(Customs_Cost), 2
    ) AS Avg_Customs_Cost,

    ROUND(
        AVG(Total_Logistics_Cost), 2
    ) AS Avg_Total_Logistics_Cost

FROM dbo.Cost_Analysis;

-- STEP 20: LOGISTICS COST DATA QUALITY CHECK
-- Purpose: Identify records where total logistics
-- cost does not match the sum of individual costs.

SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN Transportation_Cost IS NULL
          OR Warehouse_Cost IS NULL
          OR Customs_Cost IS NULL
          OR Total_Logistics_Cost IS NULL
        THEN 1 ELSE 0
    END) AS Missing_Cost_Records,

    SUM(CASE
        WHEN Transportation_Cost IS NOT NULL
         AND Warehouse_Cost IS NOT NULL
         AND Customs_Cost IS NOT NULL
         AND Total_Logistics_Cost IS NOT NULL
         AND ABS(
             Total_Logistics_Cost -
             (Transportation_Cost +
              Warehouse_Cost +
              Customs_Cost)
         ) > 0.01
        THEN 1 ELSE 0
    END) AS Cost_Mismatch_Records

FROM dbo.Cost_Analysis;



-- STEP 21: TOP 10 HIGHEST-COST SHIPMENTS
-- Purpose: Identify the 10 shipments with the
-- highest recorded total logistics costs.

SELECT TOP 10
    Shipment_ID,
    Transportation_Cost,
    Warehouse_Cost,
    Customs_Cost,
    Total_Logistics_Cost

FROM dbo.Cost_Analysis

WHERE Total_Logistics_Cost IS NOT NULL

ORDER BY Total_Logistics_Cost DESC;



-- STEP 22: LOGISTICS COST ANALYSIS BY CARRIER
-- Purpose: Calculate total and average logistics
-- costs for each carrier and rank the top 10
-- carriers by total logistics expenditure.

WITH Shipment_Cost AS
(
    SELECT
        Shipment_ID,
        SUM(Total_Logistics_Cost) AS Shipment_Total_Cost
    FROM dbo.Cost_Analysis
    WHERE Total_Logistics_Cost IS NOT NULL
    GROUP BY Shipment_ID
)

SELECT TOP 10
    C.Carrier_Name,
    COUNT(DISTINCT S.Shipment_ID) AS Total_Shipments,
    ROUND(
        SUM(SC.Shipment_Total_Cost), 2
    ) AS Total_Logistics_Cost,
    ROUND(
        AVG(SC.Shipment_Total_Cost), 2
    ) AS Avg_Cost_Per_Shipment

FROM dbo.Shipment_Details AS S

INNER JOIN dbo.Carrier_Master AS C
    ON S.Carrier_ID = C.Carrier_ID

INNER JOIN Shipment_Cost AS SC
    ON S.Shipment_ID = SC.Shipment_ID

GROUP BY
    C.Carrier_ID,
    C.Carrier_Name

ORDER BY Total_Logistics_Cost DESC;



-- STEP 23: LOGISTICS COST PERCENTAGE ANALYSIS
-- Purpose: Calculate the percentage contribution
-- of each cost category to total component costs.

SELECT
    ROUND(
        100.0 * SUM(Transportation_Cost) /
        NULLIF(
            SUM(Transportation_Cost) +
            SUM(Warehouse_Cost) +
            SUM(Customs_Cost), 0
        ), 2
    ) AS Transportation_Percentage,

    ROUND(
        100.0 * SUM(Warehouse_Cost) /
        NULLIF(
            SUM(Transportation_Cost) +
            SUM(Warehouse_Cost) +
            SUM(Customs_Cost), 0
        ), 2
    ) AS Warehouse_Percentage,

    ROUND(
        100.0 * SUM(Customs_Cost) /
        NULLIF(
            SUM(Transportation_Cost) +
            SUM(Warehouse_Cost) +
            SUM(Customs_Cost), 0
        ), 2
    ) AS Customs_Percentage

FROM dbo.Cost_Analysis
WHERE Transportation_Cost IS NOT NULL
  AND Warehouse_Cost IS NOT NULL
  AND Customs_Cost IS NOT NULL;


  
-- STEP 24: CUSTOMS CLEARANCE STATUS ANALYSIS
-- Purpose: Identify the available customs clearance
-- statuses and count records in each category.

SELECT
    Clearance_Status,
    COUNT(*) AS Total_Records,
    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (), 2
    ) AS Percentage

FROM dbo.Customs_Clearance

GROUP BY Clearance_Status

ORDER BY Total_Records DESC;



-- STEP 25: DELIVERY TRACKING ANALYSIS
-- Purpose: Identify the top 10 shipments
-- with the highest number of tracking events.

SELECT TOP 10
    Shipment_ID,
    COUNT(*) AS Total_Tracking_Events

FROM dbo.Delivery_Tracking

WHERE Shipment_ID IS NOT NULL

GROUP BY Shipment_ID

ORDER BY Total_Tracking_Events DESC,
         Shipment_ID;

    
-- STEP 26: MONTHLY SHIPMENT TREND ANALYSIS
-- Purpose: Calculate the number of shipments
-- recorded each month and year.

SELECT
    YEAR(Shipment_Date) AS Shipment_Year,
    MONTH(Shipment_Date) AS Shipment_Month,
    COUNT(*) AS Total_Shipments

FROM dbo.Shipment_Details

WHERE Shipment_Date IS NOT NULL

GROUP BY
    YEAR(Shipment_Date),
    MONTH(Shipment_Date)

ORDER BY
    Shipment_Year,
    Shipment_Month;

    
-- STEP 27: FINAL LOGISTICS KPI SUMMARY
-- Purpose: Calculate the main shipment KPIs
-- and delivery performance percentages.

SELECT
    COUNT(*) AS Total_Shipments,

    SUM(CASE
        WHEN Shipment_Status = 'Delivered'
        THEN 1 ELSE 0
    END) AS Delivered_Shipments,

    SUM(CASE
        WHEN Shipment_Status = 'Delayed'
        THEN 1 ELSE 0
    END) AS Delayed_Shipments,

    SUM(CASE
        WHEN Shipment_Status = 'In Transit'
        THEN 1 ELSE 0
    END) AS In_Transit_Shipments,

    SUM(CASE
        WHEN Shipment_Status = 'Cancelled'
        THEN 1 ELSE 0
    END) AS Cancelled_Shipments,

    SUM(CASE
        WHEN Shipment_Status = 'Booked'
        THEN 1 ELSE 0
    END) AS Booked_Shipments,

    ROUND(
        100.0 * SUM(CASE
            WHEN Shipment_Status = 'Delivered'
            THEN 1 ELSE 0
        END) / NULLIF(COUNT(*), 0), 2
    ) AS Delivery_Success_Rate

FROM dbo.Shipment_Details;

USE Global_Logistics_DB;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'Shipment_Details'
ORDER BY ORDINAL_POSITION;


USE Global_Logistics_DB;
GO

CREATE VIEW dbo.vw_Shipment_Performance
AS
SELECT
    Shipment_ID,
    Shipment_Date,
    Customer_ID,
    Carrier_ID,
    Origin_Port_ID,
    Destination_Port_ID,
    Shipment_Status,
    Expected_Delivery_Date,
    Actual_Delivery_Date,

    CASE
        WHEN Shipment_Status = 'Delivered'
        THEN 1 ELSE 0
    END AS Is_Delivered,

    CASE
        WHEN Shipment_Status = 'Delayed'
        THEN 1 ELSE 0
    END AS Is_Delayed,

    CASE
        WHEN Shipment_Status = 'Delivered'
             AND Actual_Delivery_Date IS NOT NULL
             AND Expected_Delivery_Date IS NOT NULL
             AND Actual_Delivery_Date <= Expected_Delivery_Date
        THEN 1
        WHEN Shipment_Status = 'Delivered'
             AND Actual_Delivery_Date IS NOT NULL
             AND Expected_Delivery_Date IS NOT NULL
        THEN 0
        ELSE NULL
    END AS Is_On_Time

FROM dbo.Shipment_Details;
GO

SELECT TOP 10 *
FROM dbo.vw_Shipment_Performance;

USE Global_Logistics_DB;
GO

SELECT
    COUNT(*) AS Total_Shipments,
    SUM(Is_Delivered) AS Delivered_Shipments,
    SUM(Is_Delayed) AS Delayed_Shipments,
    SUM(CASE WHEN Shipment_Status = 'In Transit'
        THEN 1 ELSE 0 END) AS In_Transit_Shipments,
    CAST(
        100.0 * SUM(Is_Delivered) / NULLIF(COUNT(*), 0)
        AS DECIMAL(6,2)
    ) AS Delivery_Success_Rate,
    CAST(
        100.0 * SUM(CAST(Is_On_Time AS FLOAT))
        / NULLIF(COUNT(Is_On_Time), 0)
        AS DECIMAL(6,2)
    ) AS On_Time_Delivery_Percentage
FROM dbo.vw_Shipment_Performance;




USE Global_Logistics_DB;
GO

CREATE VIEW dbo.vw_Shipment_KPI_Summary
AS
SELECT
    COUNT(*) AS Total_Shipments,
    SUM(Is_Delivered) AS Delivered_Shipments,
    SUM(Is_Delayed) AS Delayed_Shipments,
    SUM(CASE WHEN Shipment_Status = 'In Transit'
        THEN 1 ELSE 0 END) AS In_Transit_Shipments,
    CAST(100.0 * SUM(Is_Delivered)
        / NULLIF(COUNT(*), 0) AS DECIMAL(6,2))
        AS Delivery_Success_Rate,
    CAST(100.0 * SUM(CAST(Is_On_Time AS FLOAT))
        / NULLIF(COUNT(Is_On_Time), 0) AS DECIMAL(6,2))
        AS On_Time_Delivery_Percentage
FROM dbo.vw_Shipment_Performance;
GO

SELECT * FROM dbo.vw_Shipment_KPI_Summary;




USE Global_Logistics_DB;
GO

SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME = 'Cost_Analysis'
ORDER BY ORDINAL_POSITION;



USE Global_Logistics_DB;
GO

CREATE VIEW dbo.vw_Cost_Analysis
AS
SELECT
    Cost_ID,
    Shipment_ID,
    Transportation_Cost,
    Warehouse_Cost,
    Customs_Cost,
    Total_Logistics_Cost
FROM dbo.Cost_Analysis
WHERE ISNULL(Transportation_Cost_Invalid, 0) = 0
  AND ISNULL(Warehouse_Cost_Invalid, 0) = 0
  AND ISNULL(Customs_Cost_Invalid, 0) = 0
  AND ISNULL(Total_Logistics_Cost_Invalid, 0) = 0;
GO

SELECT
    COUNT(*) AS Valid_Cost_Records,
    SUM(Total_Logistics_Cost) AS Total_Logistics_Cost,
    AVG(Transportation_Cost) AS Average_Transportation_Cost_Per_Record
FROM dbo.vw_Cost_Analysis;


USE Global_Logistics_DB;
GO
SELECT TOP 5 * FROM dbo.vw_Shipment_Performance;

SELECT * FROM dbo.vw_Shipment_KPI_Summary;

SELECT TOP 5 * FROM dbo.vw_Cost_Analysis;