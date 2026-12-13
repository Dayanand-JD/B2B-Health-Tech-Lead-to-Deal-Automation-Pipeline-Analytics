/*==============================================================================
  Project:  B2B Health-Tech Lead-to-Deal Automation & Pipeline Analytics
  Script:   02_etl_star_schema.sql
  Purpose:  Transforms stg.* raw extracts into a single-direction 1:* Star Schema
            (dw.Dim_Date, dw.Dim_SalesRep, dw.Dim_Campaign, dw.Dim_Account,
             dw.Fact_Leads, dw.Fact_Deals, dw.Fact_Activities).
            Handles email normalization, duplicate suppression, segment casing,
            NULL covered-lives imputation, and exact Speed-to-Lead SLA math.
==============================================================================*/

-- 1. Drop Facts before Dimensions to respect Foreign Keys
DROP TABLE IF EXISTS dw.Fact_Activities;
DROP TABLE IF EXISTS dw.Fact_Deals;
DROP TABLE IF EXISTS dw.Fact_Leads;
DROP TABLE IF EXISTS dw.Dim_Account;
DROP TABLE IF EXISTS dw.Dim_Campaign;
DROP TABLE IF EXISTS dw.Dim_SalesRep;
DROP TABLE IF EXISTS dw.Dim_Date;
GO

-- 2. Dimension: Dim_Date (2025-01-01 to 2027-06-30)
CREATE TABLE dw.Dim_Date (
    Date_Key      INT         PRIMARY KEY,
    Full_Date     DATE        NOT NULL,
    [Year]        INT         NOT NULL,
    [Quarter]     VARCHAR(4)  NOT NULL,
    Year_Quarter  VARCHAR(10) NOT NULL,
    Month_Num     INT         NOT NULL,
    Month_Name    VARCHAR(10) NOT NULL,
    Year_Month    VARCHAR(7)  NOT NULL,
    Day_Of_Week   VARCHAR(10) NOT NULL,
    Is_Weekend    BIT         NOT NULL
);

WITH DateSeries AS (
    SELECT CAST('2025-01-01' AS DATE) AS dt
    UNION ALL
    SELECT DATEADD(DAY, 1, dt) FROM DateSeries WHERE dt < '2027-06-30'
)
INSERT INTO dw.Dim_Date
SELECT
    CAST(CONVERT(VARCHAR(8), dt, 112) AS INT)                    AS Date_Key,
    dt                                                           AS Full_Date,
    YEAR(dt)                                                     AS [Year],
    'Q' + CAST(DATEPART(QUARTER, dt) AS VARCHAR(1))              AS [Quarter],
    CAST(YEAR(dt) AS VARCHAR(4)) + '-Q' + CAST(DATEPART(QUARTER, dt) AS VARCHAR(1)) AS Year_Quarter,
    MONTH(dt)                                                    AS Month_Num,
    LEFT(DATENAME(MONTH, dt), 3)                                 AS Month_Name,
    CONVERT(VARCHAR(7), dt, 120)                                 AS Year_Month,
    LEFT(DATENAME(WEEKDAY, dt), 3)                               AS Day_Of_Week,
    CASE WHEN DATEPART(WEEKDAY, dt) IN (1, 7) THEN 1 ELSE 0 END  AS Is_Weekend
FROM DateSeries
OPTION (MAXRECURSION 1500);
GO

-- 3. Dimension: Dim_SalesRep
CREATE TABLE dw.Dim_SalesRep (
    Rep_ID            VARCHAR(20)   PRIMARY KEY,
    Rep_Name          VARCHAR(100)  NOT NULL,
    Role              VARCHAR(60)   NOT NULL,
    Region            VARCHAR(30)   NOT NULL,
    Assigned_Tier     VARCHAR(30)   NOT NULL,
    Annual_Quota_USD  DECIMAL(18,2) NOT NULL
);

INSERT INTO dw.Dim_SalesRep
SELECT DISTINCT Rep_ID, LTRIM(RTRIM(Rep_Name)), Role, Region, Assigned_Tier, Annual_Quota_USD
FROM stg.Raw_SalesReps;
GO

-- 4. Dimension: Dim_Campaign
CREATE TABLE dw.Dim_Campaign (
    Campaign_ID       VARCHAR(20)   PRIMARY KEY,
    Campaign_Name     VARCHAR(150)  NOT NULL,
    UTM_Source        VARCHAR(50)   NOT NULL,
    Start_Date        DATE          NOT NULL,
    End_Date          DATE          NOT NULL,
    Spend_USD         DECIMAL(18,2) NOT NULL
);

INSERT INTO dw.Dim_Campaign
SELECT DISTINCT Campaign_ID, Campaign_Name, UTM_Source, Start_Date, End_Date, Spend_USD
FROM stg.Raw_Campaigns;
GO

-- 5. Clean & Deduplicate Leads into Temp Table (Keep Earliest Submission per Email)
DROP TABLE IF EXISTS #CleanLeads;

WITH Normalized AS (
    SELECT
        Lead_ID,
        TRY_CAST(Created_Time AS DATETIME2) AS Created_Time,
        LTRIM(RTRIM(First_Name))            AS First_Name,
        LTRIM(RTRIM(Last_Name))             AS Last_Name,
        LOWER(LTRIM(RTRIM(Email)))          AS Email_Clean,
        LTRIM(RTRIM(Company_Name))          AS Company_Name,
        Region,
        CASE LOWER(LTRIM(RTRIM(Payer_Segment)))
            WHEN 'medicare advantage' THEN 'Medicare Advantage'
            WHEN 'medicaid'           THEN 'Medicaid'
            WHEN 'commercial'         THEN 'Commercial'
            WHEN 'aco/idn'            THEN 'ACO/IDN'
            ELSE 'Other'
        END                                 AS Payer_Segment,
        TRY_CAST(NULLIF(LTRIM(RTRIM(Covered_Lives)), '') AS FLOAT) AS Covered_Lives_Num,
        Lead_Tier,
        Buying_Role,
        UTM_Source,
        Campaign_ID,
        Demo_Requested,
        Content_Engaged,
        Lead_Score,
        Lead_Status,
        Owner_Rep_ID,
        Estimated_ACV,
        TRY_CAST(NULLIF(LTRIM(RTRIM(First_Response_Time)), '') AS DATETIME2) AS First_Response_Time,
        SLA_Breach_Flag,
        TRY_CAST(NULLIF(LTRIM(RTRIM(Converted_Date)), '') AS DATETIME2)      AS Converted_Date,
        ROW_NUMBER() OVER (
            PARTITION BY LOWER(LTRIM(RTRIM(Email)))
            ORDER BY TRY_CAST(Created_Time AS DATETIME2) ASC, Lead_ID ASC
        ) AS rn
    FROM stg.Raw_Leads
),
TierMedians AS (
    SELECT DISTINCT
        Lead_Tier,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Covered_Lives_Num)
            OVER (PARTITION BY Lead_Tier) AS Median_Lives
    FROM Normalized
    WHERE rn = 1 AND Covered_Lives_Num IS NOT NULL
)
SELECT
    n.Lead_ID,
    n.Created_Time,
    CAST(CONVERT(VARCHAR(8), n.Created_Time, 112) AS INT) AS Created_Date_Key,
    n.First_Name,
    n.Last_Name,
    n.Email_Clean,
    n.Company_Name,
    n.Region,
    n.Payer_Segment,
    CAST(COALESCE(n.Covered_Lives_Num, tm.Median_Lives) AS INT) AS Covered_Lives,
    CASE WHEN n.Covered_Lives_Num IS NULL THEN 1 ELSE 0 END     AS Covered_Lives_Imputed_Flag,
    n.Lead_Tier,
    n.Buying_Role,
    n.UTM_Source,
    n.Campaign_ID,
    n.Demo_Requested,
    n.Content_Engaged,
    n.Lead_Score,
    n.Lead_Status,
    n.Owner_Rep_ID,
    n.Estimated_ACV,
    n.First_Response_Time,
    CASE
        WHEN n.First_Response_Time IS NOT NULL
        THEN ROUND(DATEDIFF(SECOND, n.Created_Time, n.First_Response_Time) / 3600.0, 2)
        ELSE NULL
    END AS Speed_To_Lead_Hours,
    n.SLA_Breach_Flag,
    n.Converted_Date,
    CASE WHEN n.Lead_Score >= 40 THEN 1 ELSE 0 END AS Is_MQL,
    CASE WHEN n.Lead_Score >= 70 THEN 1 ELSE 0 END AS Is_High_Intent_MQL,
    CASE WHEN n.Lead_Status = 'Converted (SQL)' THEN 1 ELSE 0 END AS Is_SQL
INTO #CleanLeads
FROM Normalized n
LEFT JOIN TierMedians tm ON n.Lead_Tier = tm.Lead_Tier
WHERE n.rn = 1;
GO

-- 6. Dimension: Dim_Account
CREATE TABLE dw.Dim_Account (
    Account_Key    VARCHAR(20)  PRIMARY KEY,
    Company_Name   VARCHAR(150) NOT NULL UNIQUE,
    Payer_Segment  VARCHAR(60)  NOT NULL,
    Covered_Lives  INT          NOT NULL,
    Lead_Tier      VARCHAR(20)  NOT NULL,
    Region         VARCHAR(30)  NOT NULL
);

WITH DistinctAccounts AS (
    SELECT
        Company_Name,
        Payer_Segment,
        Covered_Lives,
        Lead_Tier,
        Region,
        ROW_NUMBER() OVER (PARTITION BY Company_Name ORDER BY Created_Time ASC) AS rn
    FROM #CleanLeads
)
INSERT INTO dw.Dim_Account
SELECT
    'ACC-' + CAST(10000 + ROW_NUMBER() OVER (ORDER BY Company_Name) AS VARCHAR(10)) AS Account_Key,
    Company_Name,
    Payer_Segment,
    Covered_Lives,
    Lead_Tier,
    Region
FROM DistinctAccounts
WHERE rn = 1;
GO

-- 7. Fact Table: Fact_Leads
CREATE TABLE dw.Fact_Leads (
    Lead_ID                    VARCHAR(30)   PRIMARY KEY,
    Created_Date_Key           INT           NOT NULL REFERENCES dw.Dim_Date(Date_Key),
    Account_Key                VARCHAR(20)   NOT NULL REFERENCES dw.Dim_Account(Account_Key),
    Campaign_ID                VARCHAR(20)   NOT NULL REFERENCES dw.Dim_Campaign(Campaign_ID),
    Owner_Rep_ID               VARCHAR(20)   NOT NULL REFERENCES dw.Dim_SalesRep(Rep_ID),
    Created_Time               DATETIME2     NOT NULL,
    Email_Clean                VARCHAR(150)  NOT NULL,
    Payer_Segment              VARCHAR(60)   NOT NULL,
    Lead_Tier                  VARCHAR(20)   NOT NULL,
    Buying_Role                VARCHAR(80)   NOT NULL,
    UTM_Source                 VARCHAR(50)   NOT NULL,
    Demo_Requested             BIT           NOT NULL,
    Content_Engaged            BIT           NOT NULL,
    Lead_Score                 INT           NOT NULL,
    Lead_Status                VARCHAR(50)   NOT NULL,
    Estimated_ACV              DECIMAL(18,2) NOT NULL,
    First_Response_Time        DATETIME2     NULL,
    Speed_To_Lead_Hours        DECIMAL(10,2) NULL,
    SLA_Breach_Flag            BIT           NOT NULL,
    Converted_Date             DATETIME2     NULL,
    Covered_Lives_Imputed_Flag BIT           NOT NULL,
    Is_MQL                     BIT           NOT NULL,
    Is_High_Intent_MQL         BIT           NOT NULL,
    Is_SQL                     BIT           NOT NULL
);

INSERT INTO dw.Fact_Leads
SELECT
    cl.Lead_ID, cl.Created_Date_Key, da.Account_Key, cl.Campaign_ID, cl.Owner_Rep_ID,
    cl.Created_Time, cl.Email_Clean, cl.Payer_Segment, cl.Lead_Tier, cl.Buying_Role,
    cl.UTM_Source, cl.Demo_Requested, cl.Content_Engaged, cl.Lead_Score, cl.Lead_Status,
    cl.Estimated_ACV, cl.First_Response_Time, cl.Speed_To_Lead_Hours, cl.SLA_Breach_Flag,
    cl.Converted_Date, cl.Covered_Lives_Imputed_Flag, cl.Is_MQL, cl.Is_High_Intent_MQL, cl.Is_SQL
FROM #CleanLeads cl
INNER JOIN dw.Dim_Account da ON cl.Company_Name = da.Company_Name;
GO

-- 8. Fact Table: Fact_Deals
CREATE TABLE dw.Fact_Deals (
    Deal_ID                 VARCHAR(30)   PRIMARY KEY,
    Lead_ID                 VARCHAR(30)   NOT NULL REFERENCES dw.Fact_Leads(Lead_ID),
    Account_Key             VARCHAR(20)   NOT NULL REFERENCES dw.Dim_Account(Account_Key),
    Campaign_ID             VARCHAR(20)   NOT NULL REFERENCES dw.Dim_Campaign(Campaign_ID),
    Owner_Rep_ID            VARCHAR(20)   NOT NULL REFERENCES dw.Dim_SalesRep(Rep_ID),
    Created_Date_Key        INT           NOT NULL REFERENCES dw.Dim_Date(Date_Key),
    Closing_Date_Key        INT           NOT NULL REFERENCES dw.Dim_Date(Date_Key),
    Deal_Name               VARCHAR(200)  NOT NULL,
    Payer_Segment           VARCHAR(60)   NOT NULL,
    Lead_Tier               VARCHAR(20)   NOT NULL,
    Region                  VARCHAR(30)   NOT NULL,
    UTM_Source              VARCHAR(50)   NOT NULL,
    Primary_Pain_Point      VARCHAR(100)  NULL,
    Stage                   VARCHAR(60)   NOT NULL,
    Stage_Probability_Pct   INT           NOT NULL,
    Amount_ACV              DECIMAL(18,2) NOT NULL,
    Weighted_ACV            DECIMAL(18,2) NOT NULL,
    Sales_Cycle_Days        INT           NOT NULL,
    HIPAA_Security_Attached BIT           NOT NULL,
    Closed_Lost_Reason      VARCHAR(80)   NULL,
    Competitor              VARCHAR(80)   NULL,
    Is_Closed               BIT           NOT NULL,
    Is_Won                  BIT           NOT NULL,
    Is_Open                 BIT           NOT NULL
);

INSERT INTO dw.Fact_Deals
SELECT
    d.Deal_ID, d.Lead_ID, da.Account_Key, d.Campaign_ID, d.Owner_Rep_ID,
    CAST(CONVERT(VARCHAR(8), d.Created_Date, 112) AS INT) AS Created_Date_Key,
    CAST(CONVERT(VARCHAR(8), d.Closing_Date, 112) AS INT) AS Closing_Date_Key,
    d.Deal_Name, d.Payer_Segment, d.Lead_Tier, d.Region, d.UTM_Source,
    d.Primary_Pain_Point, d.Stage, d.Stage_Probability_Pct, d.Amount_ACV,
    ROUND(d.Amount_ACV * d.Stage_Probability_Pct / 100.0, 2) AS Weighted_ACV,
    d.Sales_Cycle_Days, d.HIPAA_Security_Attached,
    NULLIF(LTRIM(RTRIM(d.Closed_Lost_Reason)), ''),
    NULLIF(LTRIM(RTRIM(d.Competitor)), ''),
    CASE WHEN d.Stage IN ('Closed Won', 'Closed Lost') THEN 1 ELSE 0 END AS Is_Closed,
    CASE WHEN d.Stage = 'Closed Won' THEN 1 ELSE 0 END                   AS Is_Won,
    CASE WHEN d.Stage NOT IN ('Closed Won', 'Closed Lost') THEN 1 ELSE 0 END AS Is_Open
FROM stg.Raw_Deals d
INNER JOIN dw.Dim_Account da ON d.Account_Name = da.Company_Name;
GO

-- 9. Fact Table: Fact_Activities
CREATE TABLE dw.Fact_Activities (
    Activity_ID       VARCHAR(30) PRIMARY KEY,
    Activity_Date_Key INT         NOT NULL REFERENCES dw.Dim_Date(Date_Key),
    Lead_ID           VARCHAR(30) NOT NULL REFERENCES dw.Fact_Leads(Lead_ID),
    Deal_ID           VARCHAR(30) NULL     REFERENCES dw.Fact_Deals(Deal_ID),
    Rep_ID            VARCHAR(20) NOT NULL REFERENCES dw.Dim_SalesRep(Rep_ID),
    Activity_Type     VARCHAR(60) NOT NULL,
    Activity_Date     DATETIME2   NOT NULL,
    Outcome           VARCHAR(60) NULL
);

INSERT INTO dw.Fact_Activities
SELECT
    a.Activity_ID,
    CAST(CONVERT(VARCHAR(8), a.Activity_Date, 112) AS INT) AS Activity_Date_Key,
    a.Lead_ID,
    NULLIF(LTRIM(RTRIM(a.Deal_ID)), '') AS Deal_ID,
    a.Rep_ID,
    a.Activity_Type,
    a.Activity_Date,
    a.Outcome
FROM stg.Raw_Activities a
INNER JOIN dw.Fact_Leads fl ON a.Lead_ID = fl.Lead_ID;
GO
