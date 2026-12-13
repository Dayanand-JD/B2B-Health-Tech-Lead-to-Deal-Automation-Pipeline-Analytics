/*==============================================================================
  Project:  B2B Health-Tech Lead-to-Deal Automation & Pipeline Analytics
  Script:   03_kpi_reconciliation.sql
  Purpose:  Source-of-truth T-SQL KPI verification queries used to certify
            <= 0.01% SQL-to-Power BI reconciliation parity during UAT.
==============================================================================*/

-- 1. ETL Data Hygiene & Deduplication Check
SELECT
    (SELECT COUNT(*) FROM stg.Raw_Leads)        AS Raw_Leads_Loaded,
    (SELECT COUNT(*) FROM dw.Fact_Leads)        AS Clean_Unique_Leads,
    (SELECT COUNT(*) FROM stg.Raw_Leads) - (SELECT COUNT(*) FROM dw.Fact_Leads) AS Duplicates_Removed,
    SUM(CAST(Covered_Lives_Imputed_Flag AS INT)) AS Imputed_Covered_Lives_Count
FROM dw.Fact_Leads;

-- 2. Executive Lead Funnel & Speed-to-Lead SLA Summary
WITH MQL_Median AS (
    SELECT DISTINCT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Speed_To_Lead_Hours) OVER () AS Median_STL_Hours
    FROM dw.Fact_Leads
    WHERE Is_MQL = 1 AND Speed_To_Lead_Hours IS NOT NULL
)
SELECT
    COUNT(*)                                                                AS Total_Leads,
    SUM(CAST(Is_MQL AS INT))                                                AS Total_MQLs,
    SUM(CAST(Is_High_Intent_MQL AS INT))                                    AS High_Intent_MQLs,
    SUM(CAST(Is_SQL AS INT))                                                AS Total_SQLs,
    ROUND(100.0 * SUM(CAST(Is_MQL AS INT)) / COUNT(*), 2)                   AS Lead_To_MQL_Pct,
    ROUND(100.0 * SUM(CAST(Is_SQL AS INT)) / NULLIF(SUM(CAST(Is_MQL AS INT)),0), 2) AS MQL_To_SQL_Pct,
    SUM(CASE WHEN Is_MQL = 1 AND SLA_Breach_Flag = 1 THEN 1 ELSE 0 END)     AS MQL_SLA_Breaches,
    ROUND(100.0 * (1.0 - 1.0 * SUM(CASE WHEN Is_MQL = 1 AND SLA_Breach_Flag = 1 THEN 1 ELSE 0 END)
          / NULLIF(SUM(CAST(Is_MQL AS INT)),0)), 2)                         AS SLA_Compliance_Pct,
    (SELECT ROUND(Median_STL_Hours, 2) FROM MQL_Median)                     AS Median_Speed_To_Lead_Hrs
FROM dw.Fact_Leads;

-- 3. Speed-to-Lead Impact on MQL-to-SQL Conversion
SELECT
    CASE
        WHEN Speed_To_Lead_Hours <= 4  THEN '1. <= 4 Hours'
        WHEN Speed_To_Lead_Hours <= 24 THEN '2. 4 - 24 Hours'
        ELSE '3. > 24 Hours (Breach)'
    END AS Response_SLA_Bucket,
    COUNT(*)                                                                AS MQL_Count,
    SUM(CAST(Is_SQL AS INT))                                                AS SQL_Converted,
    ROUND(100.0 * SUM(CAST(Is_SQL AS INT)) / COUNT(*), 2)                   AS MQL_To_SQL_Conv_Pct
FROM dw.Fact_Leads
WHERE Is_MQL = 1 AND Speed_To_Lead_Hours IS NOT NULL
GROUP BY
    CASE
        WHEN Speed_To_Lead_Hours <= 4  THEN '1. <= 4 Hours'
        WHEN Speed_To_Lead_Hours <= 24 THEN '2. 4 - 24 Hours'
        ELSE '3. > 24 Hours (Breach)'
    END
ORDER BY Response_SLA_Bucket;

-- 4. Pipeline Velocity & Revenue KPIs
WITH DealStats AS (
    SELECT
        COUNT(*)                                                          AS Total_Deals,
        SUM(CAST(Is_Open AS INT))                                         AS Open_Deals,
        SUM(CAST(Is_Closed AS INT))                                       AS Closed_Deals,
        SUM(CAST(Is_Won AS INT))                                          AS Won_Deals,
        SUM(CASE WHEN Is_Open = 1 THEN Amount_ACV ELSE 0 END)             AS Open_Pipeline_ACV,
        SUM(CASE WHEN Is_Open = 1 THEN Weighted_ACV ELSE 0 END)           AS Weighted_Open_ACV,
        SUM(CASE WHEN Is_Won = 1 THEN Amount_ACV ELSE 0 END)              AS Closed_Won_ARR,
        AVG(CASE WHEN Is_Won = 1 THEN CAST(Amount_ACV AS FLOAT) END)      AS Avg_Won_Deal_ACV,
        AVG(CASE WHEN Is_Won = 1 THEN CAST(Sales_Cycle_Days AS FLOAT) END) AS Avg_Won_Cycle_Days
    FROM dw.Fact_Deals
)
SELECT
    Total_Deals,
    Open_Deals,
    Closed_Deals,
    Won_Deals,
    Open_Pipeline_ACV,
    Weighted_Open_ACV,
    Closed_Won_ARR,
    ROUND(100.0 * Won_Deals / NULLIF(Closed_Deals, 0), 2)                 AS Win_Rate_Pct,
    ROUND(Avg_Won_Deal_ACV, 2)                                            AS Avg_Won_Deal_ACV,
    ROUND(Avg_Won_Cycle_Days, 2)                                          AS Avg_Won_Cycle_Days,
    ROUND((Open_Deals * Avg_Won_Deal_ACV * (1.0 * Won_Deals / Closed_Deals))
          / NULLIF(Avg_Won_Cycle_Days, 0), 2)                             AS Pipeline_Velocity_Daily_USD,
    ROUND(((Open_Deals * Avg_Won_Deal_ACV * (1.0 * Won_Deals / Closed_Deals))
          / NULLIF(Avg_Won_Cycle_Days, 0)) * 30.0, 2)                     AS Pipeline_Velocity_Monthly_USD
FROM DealStats;

-- 5. Marketing Channel Attribution & ROI
WITH SpendBySource AS (
    SELECT UTM_Source, SUM(Spend_USD) AS Channel_Spend
    FROM dw.Dim_Campaign
    GROUP BY UTM_Source
),
LeadsBySource AS (
    SELECT
        UTM_Source,
        COUNT(*) AS Leads,
        SUM(CAST(Is_MQL AS INT)) AS MQLs,
        SUM(CAST(Is_SQL AS INT)) AS SQLs
    FROM dw.Fact_Leads
    GROUP BY UTM_Source
),
DealsBySource AS (
    SELECT
        UTM_Source,
        SUM(Amount_ACV) AS Total_Pipeline_ACV,
        SUM(CASE WHEN Is_Won = 1 THEN Amount_ACV ELSE 0 END) AS Closed_Won_ARR
    FROM dw.Fact_Deals
    GROUP BY UTM_Source
)
SELECT
    s.UTM_Source,
    s.Channel_Spend,
    l.Leads,
    l.MQLs,
    l.SQLs,
    ROUND(s.Channel_Spend / NULLIF(l.SQLs, 0), 2)                AS Cost_Per_SQL,
    d.Total_Pipeline_ACV,
    d.Closed_Won_ARR,
    ROUND(d.Total_Pipeline_ACV / NULLIF(s.Channel_Spend, 0), 2)  AS Pipeline_ROI_Multiple,
    ROUND(d.Closed_Won_ARR / NULLIF(s.Channel_Spend, 0), 2)      AS Closed_Won_ROI_Multiple
FROM SpendBySource s
JOIN LeadsBySource l ON s.UTM_Source = l.UTM_Source
JOIN DealsBySource d ON s.UTM_Source = d.UTM_Source
ORDER BY Closed_Won_ARR DESC;
