# B2B Health-Tech Lead-to-Deal Automation & Pipeline Analytics

![Zoho CRM](https://img.shields.io/badge/Zoho_CRM-Blueprints_%7C_Scoring_%7C_Workflows-1B365D?style=flat-square)
![SQL Server](https://img.shields.io/badge/Database-Microsoft%20SQL%20Server-CC2927?style=flat-square&logo=microsoftsqlserver)
![Power BI](https://img.shields.io/badge/BI-Power%20BI%20Desktop-F2C811?style=flat-square&logo=powerbi&logoColor=black)
![Domain](https://img.shields.io/badge/Domain-US%20Healthcare%20%7C%20Medicare%20Advantage-004F53?style=flat-square)


An end-to-end **Business Analysis, Zoho CRM Sales Automation, and Revenue Operations (RevOps) Analytics** solution designed for **VantaCare Health Solutions**—a simulated US B2B healthcare SaaS vendor selling an enterprise Population Health & Care Management platform to Medicare Advantage, Medicaid, Commercial health plans, and ACOs/IDNs.

---

## Executive Summary & Business Problem

Enterprise healthcare IT sales cycles span 90–180+ days and involve multi-stakeholder buying committees (CMOs, Clinical Directors, IT/HIPAA Compliance). Prior to automation, VantaCare faced four commercial bottlenecks:

1. **Inconsistent Lead Qualification:** Marketing leads from HIMSS/AHIP events, webinars, and website demos lacked objective MQL/SQL scoring inside the CRM.
2. **Unmonitored Speed-to-Lead SLAs:** High-intent payer leads sat untouched for >24–48 hours with no automated routing or manager escalation.
3. **Unenforced Deal Stages:** Account Executives skipped discovery, HIPAA security reviews, and closed-lost reason tracking.
4. **Disconnected Pipeline Reporting:** Leadership lacked unified visibility into stage leakage, rep SLA accountability, channel ROI, and SDR hiring capacity.

### Solution Delivered

* **Zoho CRM End-to-End Sales Automation:** Architected and configured a complete B2B healthcare CRM workspace—custom payer fields, Lead Conversion Mapping, weighted Lead Scoring Rules, territory/round-robin Assignment Rules, 24-hour SLA escalation Workflow Rules, a 6-stage Deal Governance Blueprint, and a Python **Zoho CRM v8 REST API / COQL** sync script.
* **Formal BA Governance:** Authored a Sales Operations BRD (`FR-01` to `FR-15`), CRM Star Schema ERD, Lead-to-Deal Swimlane Process Flow, and a 20-case UAT Test Matrix with RTM.
* **MSSQL Data Warehouse & ETL:** Built a staging-to-warehouse T-SQL pipeline deduplicating `2,540` raw leads into `2,500` clean unique leads (`40` duplicates suppressed), imputing missing `Covered_Lives` via Tier medians, and modeling a single-direction `1:*` Star Schema.
* **Power BI Executive Suite:** Developed a 3-page dashboard with 22 production DAX measures, custom JSON executive theme, conditional SLA breach watchlist, and a live 3-parameter What-If Revenue & SDR Capacity Simulator certified at **0.0000% SQL-to-BI variance**.

---

## Verified Key Metrics & Business Insights

| Metric Category | Executive KPI | Verified Value | Business Impact / Insight |
| :--- | :--- | :---: | :--- |
| **Data Hygiene** | Clean Unique Leads | **2,500** | `40` duplicate submissions suppressed from `2,540` raw leads |
| **Funnel Health** | MQLs (`>=40 pts`) → SQLs | **1,343 → 610** | **45.42%** MQL-to-SQL conversion rate |
| **SLA Governance** | 24-Hr SLA Compliance | **86.15%** | `186` breaches (`>24h`); Median Speed-to-Lead: **8.47 hrs** |
| **SLA ROI Proof** | Speed-to-Lead Lift (`<=4h` vs `>24h`) | **59.26% vs 27.42%** | **2.16x** higher MQL-to-SQL conversion when contacted within 4 hours |
| **Active Pipeline** | Open Pipeline ACV (Weighted) | **$44.09M** (`$19.82M`) | `123` active opportunities governed by 6-stage Zoho Blueprint |
| **Revenue & Velocity** | Closed Won ARR / Win Rate | **$69.77M** / **44.76%** | `$320.0K` Avg Won ACV; **105.9d** cycle; **$4.99M/mo** velocity |
| **Channel Efficiency** | Cost Per SQL / Won ROI | **$1,213.11** / **94.3x** | Organic Demo (`393.4x`) & Webinars (`167.4x`) lead ROI efficiency |
| **What-If Forecast** | `+5%` Lift, `+2` SDRs, `-10%` Cycle | **+$19.25M/yr ARR** | Boosts monthly Pipeline Velocity to **$5.82M/mo** (`+16.7%`) |

---

## System Architecture & Process Diagrams

### Lead-to-Deal Automation Process Flow
![Lead-to-Deal Automation Process Flow](./docs/04_Lead_to_Deal_Process_Flow.png)

### MSSQL Single-Direction `1:*` Star Schema ERD
![MSSQL Star Schema ERD](./docs/02_CRM_Star_Schema_ERD.png)

---

## Zoho CRM Architecture & Automation Deep Dive

All commercial workflows were designed and configured inside **Zoho CRM Enterprise** following [`zoho_crm_config/zoho_setup_step_by_step_guide.md`](./zoho_crm_config/zoho_setup_step_by_step_guide.md) and codified in [`zoho_crm_config/zoho_scoring_and_automation_rules.json`](./zoho_crm_config/zoho_scoring_and_automation_rules.json).

### 1. Custom Healthcare Payer Schema & Lead Conversion Mapping
To support enterprise healthcare selling without data loss during SDR-to-AE handoffs, custom fields were added to the `Leads` module and mapped cleanly to `Accounts`, `Contacts`, and `Deals` upon conversion (full dictionary in [`zoho_crm_config/field_mapping_spec.csv`](./zoho_crm_config/field_mapping_spec.csv)):

| Lead Field | Data Type | Purpose / Allowed Values | Maps To on Conversion |
| :--- | :--- | :--- | :--- |
| `Payer_Segment` | Picklist | Medicare Advantage, Medicaid, Commercial, ACO/IDN | `Accounts.Payer_Segment` |
| `Covered_Lives` | Integer | Enrolled member count (`15K` – `2.5M+`) | `Accounts.Covered_Lives` |
| `Lead_Tier` | Picklist | Tier 1 (`>=500K`), Tier 2 (`100K–500K`), Tier 3 (`<100K`) | `Accounts.Account_Tier` |
| `Buying_Role` | Picklist | Executive Sponsor (VP/C-Suite), Clinical Director, IT/Compliance, End User | `Contacts.Buying_Role` |
| `Estimated_ACV` | Currency | Projected Annual Contract Value | `Deals.Amount` |
| `UTM_Source` | Picklist | HIMSS/AHIP Event, Webinar, Organic Demo, LinkedIn Ads, Outbound | `Deals.Lead_Source` |
| `First_Response_Time` | Date/Time | Timestamp of first logged SDR call/email | `Deals.Lead_First_Response` |
| `SLA_Breach_Flag` | Checkbox | Auto-flagged by `WF-02` if untouched `>24h` | Audit & SLA Reporting |

![Zoho CRM Lead Conversion Mapping](./zoho_crm_config/screenshots/01_zoho_lead_conversion_mapping.png)

### 2. Weighted Lead Scoring Rules (Auto-Promotion Engine)
Configured native **Zoho Scoring Rules** on the `Leads` module to replace subjective qualification with deterministic thresholds (**`0–39 pts`** = Raw/Nurture | **`40–69 pts`** = MQL SDR Queue | **`70+ pts`** = High-Intent Priority MQL):

* **Firmographic Fit:** `Covered_Lives >= 500,000` (`+25 pts`) | `Payer_Segment` in `[Medicare Advantage, Medicaid]` (`+15 pts`)
* **Persona Authority:** `Buying_Role` = Executive Sponsor (`+20 pts`) | Clinical Director or IT/Compliance (`+10 pts`)
* **Behavioral Intent:** Live Platform Demo Requested (`+30 pts`) | CMS/HEDIS Whitepaper or Webinar Engagement (`+10 pts`)
* **Data Hygiene Disqualifier:** Personal email domains (`@gmail.com`, `@yahoo.com`, `@hotmail.com`) or Unsubscribed (`-25 pts`)

![Zoho CRM Lead Scoring Rules](./zoho_crm_config/screenshots/02_zoho_lead_scoring_rules.png)

### 3. Territory & Round-Robin Assignment Rules
Built **Zoho Lead Assignment Rules** to eliminate manual lead triage and guarantee instant ownership:
* **Rule 1 (Enterprise East/Central):** `Lead_Tier = Tier 1` AND `Region` in `[East, Central]` → Route to Senior Enterprise SDR (`East`).
* **Rule 2 (Enterprise West):** `Lead_Tier = Tier 1` AND `Region = West` → Route to Senior Enterprise SDR (`West`).
* **Rule 3 (Commercial Fallback):** `Lead_Tier` in `[Tier 2, Tier 3]` → Distribute evenly via **Round-Robin** across Commercial SDRs.

![Zoho CRM Assignment Rules](./zoho_crm_config/screenshots/03_zoho_assignment_rules.png)

### 4. Automated MQL Outreach & 24-Hour SLA Escalation Workflows
Implemented two event-driven **Zoho Workflow Rules** to enforce Speed-to-Lead discipline:
* **`WF-01` (Instant MQL Task & Alert):** Triggers when `Lead_Score >= 40` and `Lead_Status` updates to `MQL` → automatically creates a High-Priority Task (*"Initial Discovery Outreach"*, due in 24 hours) and dispatches an instant email/notification to the assigned SDR.
* **`WF-02` (24-Hour Speed-to-Lead SLA Escalation):** Scheduled action 24 hours after `Created_Time` if `Lead_Status` remains `New / MQL` and `First_Response_Time` is blank → updates `SLA_Breach_Flag = True` and sends an escalation alert to the Sales Operations Manager.

![Zoho CRM Workflow & SLA Escalation Rules](./zoho_crm_config/screenshots/04_zoho_sla_workflow_rule.png)

### 5. 6-Stage Enterprise Deal Governance Blueprint
Designed a published **Zoho CRM Deal Blueprint** (`Qualification → Discovery → Solution Demo → RFP / Security Review → Proposal & Negotiation → Closed Won / Closed Lost`) to prevent reps from skipping compliance or qualification gates:
* **Qualification → Discovery:** Requires *BANT Budget Confirmed*, *Payer Segment*, and *Primary Pain Point* (e.g., HEDIS Star Rating Drop, Prior Auth Delays).
* **Discovery → Solution Demo:** Requires linked *Technical Stakeholder* (`Contacts`) and *Demo Scheduled Date*.
* **Solution Demo → RFP / Security Review:** Enforces mandatory *Amount (ACV)*, *Closing Date*, and **HIPAA/HITRUST Security Questionnaire Attached**.
* **Proposal → Closed Won:** Requires *Contract Signed Date*, *Final ACV*, and *Implementation Handoff Note* (auto-creates a Customer Success onboarding task).
* **Common Transition (Any Open Stage → Closed Lost):** Enforces mandatory *Closed Lost Reason* and *Competitor* fields to power loss-attribution analytics.

![Zoho CRM 6-Stage Deal Blueprint Canvas](./zoho_crm_config/screenshots/05_zoho_deal_blueprint_canvas.png.png)

### 6. Programmatic Zoho CRM v8 REST API & COQL Integration
To demonstrate scalable sales automation beyond UI configuration, [`zoho_crm_config/zoho_api_lead_sync_sample.py`](./zoho_crm_config/zoho_api_lead_sync_sample.py) implements:
* **OAuth 2.0 Token Refresh** for unattended server-to-server execution.
* **Automated Lead Upsert (`/crm/v8/Leads/upsert`):** Deduplicates incoming multi-channel leads by `Email` (`duplicate_check_fields: ["Email"]`) while firing native Zoho Scoring, Assignment, and Workflow triggers (`trigger: ["workflow", "blueprint"]`).
* **COQL Extraction (`/crm/v8/coql`):** Queries clean `Leads` and `Deals` records via Zoho's SQL-like **CRM Object Query Language** for incremental ingestion into the MSSQL warehouse.

---

## Power BI Executive Dashboard Previews

Built in **Power BI Desktop** using the custom executive theme [`VantaCare_RevOps_PowerBI_Theme.json`](./powerbi/VantaCare_RevOps_PowerBI_Theme.json) and 22 DAX measures documented in [`DAX_Measures_Reference.dax`](./powerbi/DAX_Measures_Reference.dax).

### Page 1: Executive Pipeline & Velocity Overview
Tracks Open Pipeline ACV, Weighted Pipeline, Closed Won ARR, Win Rate %, Monthly Pipeline Velocity, End-to-End Funnel drop-off, Payer Segment revenue, Blueprint stage distribution, and Closed Lost attribution.

![Power BI Page 1 - Executive Pipeline Overview](./powerbi/dashboard_previews/Page1_Executive_Pipeline_Overview.png)

### Page 2: Speed-to-Lead SLA & Channel ROI
Proves the **2.16x MQL-to-SQL conversion lift** for leads contacted under 4 hours, ranks Marketing Channel ROI & Cost Per SQL, and surfaces a conditional Red/Amber/Green Rep SLA Breach Watchlist with a `15%` escalation threshold.

![Power BI Page 2 - Lead SLA and Channel ROI](./powerbi/dashboard_previews/Page2_Lead_SLA_Channel_ROI.png)

### Page 3: What-If Revenue & SDR Capacity Simulator
Interactive executive planning tool powered by 3 Numeric Range Parameters (`MQL-to-SQL Lift %`, `Additional SDRs`, `Cycle Reduction %`) to forecast incremental annual ARR and monthly velocity acceleration.

![Power BI Page 3 - What-If SDR Capacity Simulator](./powerbi/dashboard_previews/Page3_WhatIf_SDR_Capacity_Simulator.png)

---

## Repository Structure

```text
b2b-healthtech-zoho-crm-pipeline-analytics/
├── README.md
├── docs/
│   ├── 01_Sales_Ops_BRD.pdf                         # Formal Business Requirements Document
│   ├── 02_CRM_Star_Schema_ERD.dbml                  # dbdiagram.io source code
│   ├── 02_CRM_Star_Schema_ERD.png                   # Star Schema ERD visual
│   ├── 03_UAT_Test_Matrix_RTM.xlsx                  # 20-case UAT, RTM & KPI Parity workbook
│   └── 04_Lead_to_Deal_Process_Flow.png             # End-to-end Swimlane diagram
├── zoho_crm_config/
│   ├── field_mapping_spec.csv                       # Custom fields & conversion mapping dictionary
│   ├── zoho_scoring_and_automation_rules.json       # Scoring, Assignment, Workflow & Blueprint specs
│   ├── zoho_setup_step_by_step_guide.md             # Zoho CRM Enterprise configuration guide
│   ├── zoho_api_lead_sync_sample.py                 # Python v8 REST API (/Leads/upsert & /coql)
│   └── screenshots/
│       ├── 01_zoho_lead_conversion_mapping.png
│       ├── 02_zoho_lead_scoring_rules.png
│       ├── 03_zoho_assignment_rules.png
│       ├── 04_zoho_workflow_sla_rules.png
│       └── 05_zoho_deal_blueprint_canvas.png
├── data_pipeline/
│   ├── generate_crm_data.py                         # Reproducible synthetic B2B CRM generator
│   ├── 01_staging_ddl.sql                           # MSSQL stg.* & dw.* schema DDL
│   ├── 02_etl_star_schema.sql                       # Deduplication, cleaning & Star Schema ETL
│   ├── 03_kpi_reconciliation.sql                    # Source-of-truth SQL parity queries
│   ├── raw_data/                                    # 5 raw CRM CSV extracts (2,540 raw leads)
│   └── warehouse_csv/                               # 7 post-ETL Star Schema CSVs
└── powerbi/
    ├── HealthTech_RevOps_Analytics.pbix             # Power BI Desktop dashboard file
    ├── VantaCare_RevOps_PowerBI_Theme.json          # Executive navy/teal Power BI theme
    ├── DAX_Measures_Reference.dax                   # All 22 production DAX measures
    └── dashboard_previews/
        ├── Page1_Executive_Pipeline_Overview.png
        ├── Page2_Lead_SLA_Channel_ROI.png
        └── Page3_WhatIf_SDR_Capacity_Simulator.png
```

---

## Quick Start: Reproducing the Pipeline Locally

1. **Configure Zoho CRM Sandbox:**
   * Follow `zoho_crm_config/zoho_setup_step_by_step_guide.md` in a Zoho CRM Enterprise workspace to set up custom fields, Lead Scoring, Assignment Rules, Workflows, and the 6-stage Deal Blueprint.
   * *(Optional)* Configure OAuth credentials in `zoho_crm_config/zoho_api_lead_sync_sample.py` to test `/Leads/upsert` and `/coql` extraction.
2. **Deploy MSSQL Warehouse:**
   * Create database `VantaCare_RevOps_DW` in SQL Server Management Studio (SSMS).
   * Execute `data_pipeline/01_staging_ddl.sql`, bulk-load the 5 CSVs from `data_pipeline/raw_data/`, and execute `data_pipeline/02_etl_star_schema.sql`.
   * Run `data_pipeline/03_kpi_reconciliation.sql` to verify exact baseline metrics.
3. **Open Power BI Dashboard:**
   * Open `powerbi/HealthTech_RevOps_Analytics.pbix` in Power BI Desktop (or import `data_pipeline/warehouse_csv/*.csv` directly for a 5-minute local setup).
   * Apply `powerbi/VantaCare_RevOps_PowerBI_Theme.json` via **View → Themes → Browse for themes**.
4. **Explore BA & Governance Documentation:**
   * Review `docs/01_Sales_Ops_BRD.pdf` and `docs/03_UAT_Test_Matrix_RTM.xlsx` for full requirements traceability (`FR-01` to `FR-15`) and UAT sign-off.

---

## Author

**Dayanand Jola Dinakar**  
Business Analyst | Zoho CRM & Sales Automation | SQL & Power BI  
* **Email:** imdayanandjd@gmail.com  
* **LinkedIn:** [linkedin.com/in/dayanand_jd](https://www.linkedin.com/in/dayanandjd/)  
* **GitHub:** [github.com/Dayanand-JD](https://github.com/Dayanand-JD)

> **Data Privacy Notice:** All data records used in this repository are 100% synthetic data and contain zero Protected Health Information (PHI)
