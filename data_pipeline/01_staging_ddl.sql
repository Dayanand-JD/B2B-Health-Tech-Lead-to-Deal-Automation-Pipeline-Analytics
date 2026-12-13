/*==============================================================================
  Project:  B2B Health-Tech Lead-to-Deal Automation & Pipeline Analytics
  Client:   VantaCare Health Solutions (Simulated Enterprise Healthcare SaaS)
  Script:   01_staging_ddl.sql
  Purpose:  Creates MSSQL database schemas (stg, dw) and raw staging tables
            mirroring Zoho CRM REST API / CSV extracts.
  Author:   Dayanand Jola Dinakar
==============================================================================*/

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'stg') EXEC('CREATE SCHEMA stg;');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dw')  EXEC('CREATE SCHEMA dw;');
GO

-- 1. Staging: Sales Reps
DROP TABLE IF EXISTS stg.Raw_SalesReps;
CREATE TABLE stg.Raw_SalesReps (
    Rep_ID            VARCHAR(20)   NOT NULL,
    Rep_Name          VARCHAR(100)  NOT NULL,
    Role              VARCHAR(60)   NOT NULL,
    Region            VARCHAR(30)   NOT NULL,
    Assigned_Tier     VARCHAR(30)   NOT NULL,
    Annual_Quota_USD  DECIMAL(18,2) NOT NULL
);

-- 2. Staging: Marketing Campaigns
DROP TABLE IF EXISTS stg.Raw_Campaigns;
CREATE TABLE stg.Raw_Campaigns (
    Campaign_ID       VARCHAR(20)   NOT NULL,
    Campaign_Name     VARCHAR(150)  NOT NULL,
    UTM_Source        VARCHAR(50)   NOT NULL,
    Start_Date        DATE          NOT NULL,
    End_Date          DATE          NOT NULL,
    Spend_USD         DECIMAL(18,2) NOT NULL
);

-- 3. Staging: Zoho CRM Leads (Raw Extract - allows dirty strings, nulls, duplicates)
DROP TABLE IF EXISTS stg.Raw_Leads;
CREATE TABLE stg.Raw_Leads (
    Lead_ID             VARCHAR(30)   NOT NULL,
    Created_Time        VARCHAR(30)   NOT NULL,
    First_Name          VARCHAR(60)   NULL,
    Last_Name           VARCHAR(60)   NULL,
    Email               VARCHAR(150)  NULL,
    Company_Name        VARCHAR(150)  NULL,
    Region              VARCHAR(30)   NULL,
    Payer_Segment       VARCHAR(60)   NULL,
    Covered_Lives       VARCHAR(30)   NULL,
    Lead_Tier           VARCHAR(20)   NULL,
    Buying_Role         VARCHAR(80)   NULL,
    UTM_Source          VARCHAR(50)   NULL,
    Campaign_ID         VARCHAR(20)   NULL,
    Demo_Requested      BIT           NULL,
    Content_Engaged     BIT           NULL,
    Lead_Score          INT           NULL,
    Lead_Status         VARCHAR(50)   NULL,
    Owner_Rep_ID        VARCHAR(20)   NULL,
    Estimated_ACV       DECIMAL(18,2) NULL,
    First_Response_Time VARCHAR(30)   NULL,
    SLA_Breach_Flag     BIT           NULL,
    Converted_Date      VARCHAR(30)   NULL
);

-- 4. Staging: Zoho CRM Deals
DROP TABLE IF EXISTS stg.Raw_Deals;
CREATE TABLE stg.Raw_Deals (
    Deal_ID                 VARCHAR(30)   NOT NULL,
    Lead_ID                 VARCHAR(30)   NOT NULL,
    Deal_Name               VARCHAR(200)  NOT NULL,
    Account_Name            VARCHAR(150)  NOT NULL,
    Payer_Segment           VARCHAR(60)   NOT NULL,
    Lead_Tier               VARCHAR(20)   NOT NULL,
    Region                  VARCHAR(30)   NOT NULL,
    UTM_Source              VARCHAR(50)   NOT NULL,
    Campaign_ID             VARCHAR(20)   NOT NULL,
    Owner_Rep_ID            VARCHAR(20)   NOT NULL,
    Primary_Pain_Point      VARCHAR(100)  NULL,
    Stage                   VARCHAR(60)   NOT NULL,
    Stage_Probability_Pct   INT           NOT NULL,
    Amount_ACV              DECIMAL(18,2) NOT NULL,
    Created_Date            DATE          NOT NULL,
    Closing_Date            DATE          NOT NULL,
    Sales_Cycle_Days        INT           NOT NULL,
    HIPAA_Security_Attached BIT           NOT NULL,
    Closed_Lost_Reason      VARCHAR(80)   NULL,
    Competitor              VARCHAR(80)   NULL
);

-- 5. Staging: Zoho CRM Sales Activities
DROP TABLE IF EXISTS stg.Raw_Activities;
CREATE TABLE stg.Raw_Activities (
    Activity_ID   VARCHAR(30)  NOT NULL,
    Lead_ID       VARCHAR(30)  NOT NULL,
    Deal_ID       VARCHAR(30)  NULL,
    Rep_ID        VARCHAR(20)  NOT NULL,
    Activity_Type VARCHAR(60)  NOT NULL,
    Activity_Date DATETIME2    NOT NULL,
    Outcome       VARCHAR(60)  NULL
);
GO

/*------------------------------------------------------------------------------
  Sample BULK INSERT Commands (Update file paths to your local raw_data folder)
--------------------------------------------------------------------------------
BULK INSERT stg.Raw_SalesReps  FROM 'C:\data_pipeline\raw_data\raw_sales_reps.csv'  WITH (FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT stg.Raw_Campaigns  FROM 'C:\data_pipeline\raw_data\raw_campaigns.csv'   WITH (FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT stg.Raw_Leads      FROM 'C:\data_pipeline\raw_data\raw_leads.csv'       WITH (FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT stg.Raw_Deals      FROM 'C:\data_pipeline\raw_data\raw_deals.csv'       WITH (FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
BULK INSERT stg.Raw_Activities FROM 'C:\data_pipeline\raw_data\raw_activities.csv'  WITH (FIRSTROW=2, FIELDTERMINATOR=',', ROWTERMINATOR='0x0a', TABLOCK);
*/
