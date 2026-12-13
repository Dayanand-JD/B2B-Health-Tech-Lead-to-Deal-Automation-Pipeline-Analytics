"""
VantaCare Health Solutions - B2B Health-Tech CRM Synthetic Data Generator
Generates realistic Zoho CRM extract files (raw_campaigns, raw_sales_reps, raw_leads,
raw_deals, raw_activities) including intentional data-quality edge cases (duplicates,
mixed casing, personal email domains, and SLA breaches) for MSSQL ETL demonstration.
"""
import os
import random
from datetime import datetime, timedelta
import numpy as np
import pandas as pd

SEED = 42
random.seed(SEED)
np.random.seed(SEED)

OUTPUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "raw_data")
os.makedirs(OUTPUT_DIR, exist_ok=True)

AS_OF_DATE = datetime(2026, 9, 30, 18, 0, 0)
START_DATE = datetime(2025, 1, 1, 8, 0, 0)


def generate_sales_reps():
    reps = [
        ("REP-001", "Elena Rostova", "Senior Enterprise SDR", "East", "Tier 1", 1200000),
        ("REP-002", "Marcus Vance", "Senior Enterprise SDR", "West", "Tier 1", 1200000),
        ("REP-003", "Priya Nair", "Enterprise AE", "East", "Tier 1", 1800000),
        ("REP-004", "David Chen", "Enterprise AE", "West", "Tier 1", 1800000),
        ("REP-005", "Hannah Brooks", "Commercial SDR", "East", "Tier 2/3", 650000),
        ("REP-006", "Carlos Mendez", "Commercial SDR", "Central", "Tier 2/3", 650000),
        ("REP-007", "Rachel Green", "Commercial SDR", "West", "Tier 2/3", 650000),
        ("REP-008", "Samuel Okafor", "Commercial AE", "Central", "Tier 2/3", 950000),
        ("REP-009", "Laura Jenkins", "Sales Ops Manager", "National", "Escalation", 0),
        ("REP-010", "Vikram Malhotra", "VP Sales", "National", "Executive", 0),
    ]
    return pd.DataFrame(reps, columns=[
        "Rep_ID", "Rep_Name", "Role", "Region", "Assigned_Tier", "Annual_Quota_USD"
    ])


def generate_campaigns():
    campaigns = [
        ("CMP-101", "HIMSS 2025 Global Health Booth", "HIMSS/AHIP Event", "2025-03-01", "2025-03-15", 115000),
        ("CMP-102", "AHIP Medicare & Medicaid Summit 2025", "HIMSS/AHIP Event", "2025-06-05", "2025-06-20", 95000),
        ("CMP-103", "HIMSS 2026 Population Health Pavilion", "HIMSS/AHIP Event", "2026-03-05", "2026-03-20", 125000),
        ("CMP-104", "CMS Star Ratings 2026 Playbook Webinar", "Webinar", "2025-04-10", "2025-05-30", 28000),
        ("CMP-105", "Prior Auth Automation & CMS-0057-F Live", "Webinar", "2025-09-01", "2025-11-15", 32000),
        ("CMP-106", "HEDIS Care-Gap Closure Executive Roundtable", "Webinar", "2026-02-01", "2026-04-30", 35000),
        ("CMP-107", "Inbound Website Live Demo Request", "Organic Demo", "2025-01-01", "2026-09-30", 42000),
        ("CMP-108", "CMS HRRP Penalty Calculator Tool", "Organic Demo", "2025-07-01", "2026-09-30", 26000),
        ("CMP-109", "LinkedIn ABM - Payer C-Suite Q1-Q4 2025", "LinkedIn Ads", "2025-01-15", "2025-12-31", 78000),
        ("CMP-110", "LinkedIn ABM - MA & Medicaid Directors 2026", "LinkedIn Ads", "2026-01-10", "2026-09-30", 64000),
        ("CMP-111", "Outbound Enterprise SDR Account Blitz 2025", "Outbound", "2025-01-01", "2025-12-31", 52000),
        ("CMP-112", "Outbound ACO/IDN Care Transitions 2026", "Outbound", "2026-01-01", "2026-09-30", 48000),
    ]
    return pd.DataFrame(campaigns, columns=[
        "Campaign_ID", "Campaign_Name", "UTM_Source", "Start_Date", "End_Date", "Spend_USD"
    ])


def generate_crm_dataset(n_unique_leads=2500, n_duplicates=40):
    reps_df = generate_sales_reps()
    campaigns_df = generate_campaigns()

    payer_prefixes = [
        "Apex", "Beacon", "Summit", "Meridian", "Heartland", "Pacific", "Atlantic",
        "Vanguard", "Horizon", "Pinnacle", "Keystone", "Liberty", "Covenant", "Solstice",
        "Centennial", "Harbor", "Evergreen", "Cascade", "Trillium", "BlueRidge",
        "Aegis", "Clearview", "Cornerstone", "Unity", "Integrity", "Reliance", "Silverline",
        "Midwest", "Sunbelt", "MetroCare", "HealthFirst", "WellPath", "CareBridge", "OptimaPlan"
    ]
    payer_suffixes = [
        "Health Plan", "Medicare Partners", "Care Network", "Health Alliance",
        "Medicaid Solutions", "Integrated Health", "ACO Collaborative", "Benefit Group"
    ]
    first_names = [
        "James", "Mary", "Robert", "Patricia", "Michael", "Jennifer", "William", "Linda",
        "Elizabeth", "Richard", "Susan", "Joseph", "Jessica", "Thomas", "Sarah", "Karen",
        "Daniel", "Nancy", "Matthew", "Lisa", "Anthony", "Betty", "Mark", "Sandra",
        "Ananya", "Rajesh", "Kavita", "Arjun", "Deepa", "Carlos", "Sofia", "Liam", "Maya", "Noah"
    ]
    last_names = [
        "Smith", "Johnson", "Williams", "Brown", "Jones", "Garcia", "Miller", "Davis",
        "Rodriguez", "Martinez", "Hernandez", "Lopez", "Gonzalez", "Wilson", "Anderson",
        "Thomas", "Taylor", "Moore", "Jackson", "Martin", "Lee", "Perez", "Thompson",
        "White", "Harris", "Patel", "Sharma", "Reddy", "Kim", "Nguyen", "O'Connor", "Brooks"
    ]
    regions = ["East", "West", "Central"]
    segments = ["Medicare Advantage", "Medicaid", "Commercial", "ACO/IDN"]
    seg_weights = [0.35, 0.24, 0.27, 0.14]
    roles = ["Executive Sponsor (VP/C-Suite)", "Clinical Director", "IT/Compliance", "End User"]
    role_weights = [0.24, 0.34, 0.26, 0.16]
    pain_points = [
        "HEDIS Star Rating Drop", "Prior Auth Delays", "30-Day Readmission Penalties",
        "Care Manager Caseload Bottleneck", "SDOH Stratification Gaps", "Legacy UM System Migration"
    ]
    lost_reasons = ["Price", "Competitor", "No Budget", "Regulatory Delay", "Feature Gap"]
    competitors = ["HealthEdge", "Epic Healthy Planet", "Arcadia", "Innovaccer", "In-House Build"]

    # Map campaigns by channel
    camp_by_source = campaigns_df.groupby("UTM_Source")["Campaign_ID"].apply(list).to_dict()
    sources = ["HIMSS/AHIP Event", "Webinar", "Organic Demo", "LinkedIn Ads", "Outbound"]
    source_weights = [0.18, 0.24, 0.20, 0.22, 0.16]

    # Rep lookup for routing
    t1_east = ["REP-001", "REP-003"]
    t1_west = ["REP-002", "REP-004"]
    comm_reps = ["REP-005", "REP-006", "REP-007", "REP-008"]

    leads_rows = []
    deals_rows = []
    activities_rows = []

    deal_counter = 1
    act_counter = 1
    total_days = (AS_OF_DATE - START_DATE).days

    for i in range(1, n_unique_leads + 1):
        lead_id = f"LD-{10000 + i}"
        # Q4/Q1 healthcare budgeting seasonality
        day_offset = int(np.random.beta(1.15, 1.05) * total_days)
        created_dt = START_DATE + timedelta(
            days=day_offset,
            hours=random.randint(8, 17),
            minutes=random.randint(0, 59)
        )

        fname = random.choice(first_names)
        lname = random.choice(last_names)
        company = f"{random.choice(payer_prefixes)} {random.choice(payer_suffixes)}"
        domain = company.lower().replace(" ", "") + ".com"
        region = random.choices(regions, weights=[0.42, 0.33, 0.25])[0]
        segment = random.choices(segments, weights=seg_weights)[0]
        role = random.choices(roles, weights=role_weights)[0]
        utm_source = random.choices(sources, weights=source_weights)[0]
        campaign_id = random.choice(camp_by_source[utm_source])

        # Personal email domain ~7% (negative scoring rule)
        is_personal_email = random.random() < 0.07
        if is_personal_email:
            email = f"{fname.lower()}.{lname.lower()}{i}@gmail.com"
        else:
            email = f"{fname.lower()}.{lname.lower()}{i}@{domain}"

        # Covered lives distribution by segment
        if segment == "Medicare Advantage":
            covered_lives = int(np.random.choice(
                [random.randint(550000, 2200000), random.randint(120000, 480000), random.randint(25000, 95000)],
                p=[0.38, 0.42, 0.20]
            ))
        elif segment == "Medicaid":
            covered_lives = int(np.random.choice(
                [random.randint(520000, 2500000), random.randint(150000, 490000), random.randint(40000, 95000)],
                p=[0.42, 0.40, 0.18]
            ))
        elif segment == "Commercial":
            covered_lives = int(np.random.choice(
                [random.randint(510000, 1900000), random.randint(110000, 470000), random.randint(20000, 90000)],
                p=[0.30, 0.42, 0.28]
            ))
        else:
            covered_lives = int(np.random.choice(
                [random.randint(500000, 950000), random.randint(100000, 420000), random.randint(15000, 90000)],
                p=[0.18, 0.45, 0.37]
            ))

        if covered_lives >= 500000:
            lead_tier = "Tier 1"
            est_acv = random.randrange(260000, 620000, 10000)
        elif covered_lives >= 100000:
            lead_tier = "Tier 2"
            est_acv = random.randrange(120000, 260000, 5000)
        else:
            lead_tier = "Tier 3"
            est_acv = random.randrange(65000, 125000, 5000)

        # Behavioral signals
        demo_requested = 1 if (utm_source == "Organic Demo" and random.random() < 0.72) or (random.random() < 0.20) else 0
        content_engaged = 1 if (utm_source in ["Webinar", "HIMSS/AHIP Event"] and random.random() < 0.80) or (random.random() < 0.35) else 0

        # Exact Zoho Scoring Rules calculation
        score = 0
        if covered_lives >= 500000:
            score += 25
        if segment in ["Medicare Advantage", "Medicaid"]:
            score += 15
        if role == "Executive Sponsor (VP/C-Suite)":
            score += 20
        elif role in ["Clinical Director", "IT/Compliance"]:
            score += 10
        if demo_requested:
            score += 30
        if content_engaged:
            score += 10
        if is_personal_email:
            score -= 25

        # Routing via Assignment Rules
        if lead_tier == "Tier 1":
            owner_id = random.choice(t1_east) if region in ["East", "Central"] else random.choice(t1_west)
        else:
            owner_id = comm_reps[i % len(comm_reps)]

        # Lifecycle & Speed-to-Lead SLA simulation
        is_mql = score >= 40
        is_high_intent = score >= 70

        if is_mql:
            # Tier 1 / High intent generally faster, but realistic rep variation & ~24% SLA breaches
            if owner_id in ["REP-001", "REP-003", "REP-005"]:
                resp_hrs = round(float(np.random.gamma(shape=1.6, scale=4.2)), 2)
            elif owner_id in ["REP-002", "REP-004", "REP-007"]:
                resp_hrs = round(float(np.random.gamma(shape=2.1, scale=6.8)), 2)
            else:
                resp_hrs = round(float(np.random.gamma(shape=2.6, scale=9.5)), 2)
            resp_hrs = max(0.3, min(resp_hrs, 120.0))
            first_resp_dt = created_dt + timedelta(hours=resp_hrs)
            if first_resp_dt > AS_OF_DATE:
                first_resp_dt = None
                resp_hrs = None
                sla_breach = 1 if (AS_OF_DATE - created_dt).total_seconds() / 3600.0 > 24 else 0
            else:
                sla_breach = 1 if resp_hrs > 24.0 else 0
        else:
            # Raw / Nurture leads may or may not have outreach
            if random.random() < 0.35:
                resp_hrs = round(random.uniform(12.0, 96.0), 2)
                first_resp_dt = created_dt + timedelta(hours=resp_hrs)
                if first_resp_dt > AS_OF_DATE:
                    first_resp_dt = None
                    resp_hrs = None
            else:
                first_resp_dt = None
                resp_hrs = None
            sla_breach = 0

        # Conversion to SQL probability strongly impacted by Speed-to-Lead & Score
        if is_mql and first_resp_dt is not None:
            base_sql_prob = 0.50 if resp_hrs <= 4 else (0.37 if resp_hrs <= 24 else 0.17)
            if is_high_intent:
                base_sql_prob += 0.14
            if utm_source == "Organic Demo":
                base_sql_prob += 0.10
            elif utm_source == "HIMSS/AHIP Event":
                base_sql_prob += 0.06
            elif utm_source == "LinkedIn Ads":
                base_sql_prob -= 0.05
            is_sql = random.random() < min(max(base_sql_prob, 0.05), 0.85)
        else:
            is_sql = False

        if is_sql:
            lead_status = "Converted (SQL)"
            converted_dt = first_resp_dt + timedelta(days=random.randint(2, 18))
            if converted_dt > AS_OF_DATE:
                converted_dt = AS_OF_DATE - timedelta(hours=2)
        elif is_mql:
            lead_status = "Disqualified" if random.random() < 0.28 else "MQL - Working"
            converted_dt = None
        else:
            lead_status = "Disqualified" if is_personal_email else "Raw - Nurture"
            converted_dt = None

        # Intentional raw data messiness (~3% missing covered_lives, whitespace on ~2% emails, mixed case ~2%)
        raw_covered_lives = covered_lives if random.random() > 0.025 else np.nan
        raw_email = f"  {email} " if random.random() < 0.02 else email
        raw_segment = segment.lower() if random.random() < 0.02 else segment

        leads_rows.append({
            "Lead_ID": lead_id,
            "Created_Time": created_dt.strftime("%Y-%m-%d %H:%M:%S"),
            "First_Name": fname,
            "Last_Name": lname,
            "Email": raw_email,
            "Company_Name": company,
            "Region": region,
            "Payer_Segment": raw_segment,
            "Covered_Lives": raw_covered_lives,
            "Lead_Tier": lead_tier,
            "Buying_Role": role,
            "UTM_Source": utm_source,
            "Campaign_ID": campaign_id,
            "Demo_Requested": demo_requested,
            "Content_Engaged": content_engaged,
            "Lead_Score": score,
            "Lead_Status": lead_status,
            "Owner_Rep_ID": owner_id,
            "Estimated_ACV": est_acv,
            "First_Response_Time": first_resp_dt.strftime("%Y-%m-%d %H:%M:%S") if first_resp_dt else "",
            "SLA_Breach_Flag": sla_breach,
            "Converted_Date": converted_dt.strftime("%Y-%m-%d %H:%M:%S") if converted_dt else "",
        })

        # Log lead outreach activities
        if first_resp_dt is not None:
            activities_rows.append({
                "Activity_ID": f"ACT-{100000 + act_counter}",
                "Lead_ID": lead_id,
                "Deal_ID": "",
                "Rep_ID": owner_id,
                "Activity_Type": random.choice(["Call", "Email"]),
                "Activity_Date": first_resp_dt.strftime("%Y-%m-%d %H:%M:%S"),
                "Outcome": "Connected" if is_sql else random.choice(["Left Voicemail", "No Response", "Connected"]),
            })
            act_counter += 1
            for extra in range(random.randint(1, 3)):
                act_dt = first_resp_dt + timedelta(days=random.randint(1, 14))
                if act_dt <= AS_OF_DATE:
                    activities_rows.append({
                        "Activity_ID": f"ACT-{100000 + act_counter}",
                        "Lead_ID": lead_id,
                        "Deal_ID": "",
                        "Rep_ID": owner_id,
                        "Activity_Type": random.choice(["Call", "Email", "Discovery Call"]),
                        "Activity_Date": act_dt.strftime("%Y-%m-%d %H:%M:%S"),
                        "Outcome": random.choice(["Connected", "Follow-up Scheduled", "No Response"]),
                    })
                    act_counter += 1

        # Create Deal for Converted SQL leads
        if is_sql:
            deal_id = f"DL-{20000 + deal_counter}"
            deal_counter += 1
            # Hand off SDR -> AE for closing where applicable
            if lead_tier == "Tier 1":
                ae_id = "REP-003" if region in ["East", "Central"] else "REP-004"
            else:
                ae_id = random.choice(["REP-008", "REP-003", "REP-004"])

            # Cycle length by tier
            if lead_tier == "Tier 1":
                target_cycle = random.randint(85, 185)
            elif lead_tier == "Tier 2":
                target_cycle = random.randint(50, 120)
            else:
                target_cycle = random.randint(28, 75)

            age_days = (AS_OF_DATE - converted_dt).days
            deal_acv = int(est_acv * random.uniform(0.90, 1.15) // 1000 * 1000)
            pain_point = random.choice(pain_points)

            if age_days >= target_cycle:
                # Deal has closed
                win_prob = 0.34
                if utm_source == "Organic Demo":
                    win_prob += 0.11
                elif utm_source == "HIMSS/AHIP Event":
                    win_prob += 0.07
                if role == "Executive Sponsor (VP/C-Suite)":
                    win_prob += 0.08
                if sla_breach == 1:
                    win_prob -= 0.09

                is_won = random.random() < min(max(win_prob, 0.12), 0.68)
                stage = "Closed Won" if is_won else "Closed Lost"
                close_dt = converted_dt + timedelta(days=target_cycle)
                prob_pct = 100 if is_won else 0
                lost_reason = "" if is_won else random.choices(
                    lost_reasons, weights=[0.28, 0.25, 0.22, 0.15, 0.10]
                )[0]
                competitor = "" if is_won else (random.choice(competitors) if lost_reason == "Competitor" else random.choice(["", "HealthEdge", "In-House Build"]))
                hipaa_attached = 1
            else:
                # Open pipeline deal
                progress = age_days / float(target_cycle)
                if progress < 0.20:
                    stage, prob_pct, hipaa_attached = "Qualification", 15, 0
                elif progress < 0.42:
                    stage, prob_pct, hipaa_attached = "Discovery", 30, 0
                elif progress < 0.65:
                    stage, prob_pct, hipaa_attached = "Solution Demo", 50, 0
                elif progress < 0.85:
                    stage, prob_pct, hipaa_attached = "RFP / Security Review", 70, 1
                else:
                    stage, prob_pct, hipaa_attached = "Proposal & Negotiation", 85, 1
                close_dt = converted_dt + timedelta(days=target_cycle)
                lost_reason = ""
                competitor = ""

            deals_rows.append({
                "Deal_ID": deal_id,
                "Lead_ID": lead_id,
                "Deal_Name": f"{company} - Population Health Suite",
                "Account_Name": company,
                "Payer_Segment": segment,
                "Lead_Tier": lead_tier,
                "Region": region,
                "UTM_Source": utm_source,
                "Campaign_ID": campaign_id,
                "Owner_Rep_ID": ae_id,
                "Primary_Pain_Point": pain_point,
                "Stage": stage,
                "Stage_Probability_Pct": prob_pct,
                "Amount_ACV": deal_acv,
                "Created_Date": converted_dt.strftime("%Y-%m-%d"),
                "Closing_Date": close_dt.strftime("%Y-%m-%d"),
                "Sales_Cycle_Days": target_cycle if stage in ["Closed Won", "Closed Lost"] else age_days,
                "HIPAA_Security_Attached": hipaa_attached,
                "Closed_Lost_Reason": lost_reason,
                "Competitor": competitor,
            })

            # Deal activities
            for d_act in range(random.randint(2, 5)):
                d_dt = converted_dt + timedelta(days=random.randint(2, max(3, min(age_days, target_cycle))))
                if d_dt <= AS_OF_DATE:
                    activities_rows.append({
                        "Activity_ID": f"ACT-{100000 + act_counter}",
                        "Lead_ID": lead_id,
                        "Deal_ID": deal_id,
                        "Rep_ID": ae_id,
                        "Activity_Type": random.choice(["Platform Demo", "Security Review", "Proposal Review", "Executive Briefing"]),
                        "Activity_Date": d_dt.strftime("%Y-%m-%d %H:%M:%S"),
                        "Outcome": "Completed",
                    })
                    act_counter += 1

    leads_df = pd.DataFrame(leads_rows)

    # Inject 40 intentional duplicate lead submissions (for ETL deduplication testing)
    dup_sample = leads_df.sample(n=n_duplicates, random_state=SEED).copy()
    dup_sample["Lead_ID"] = [f"LD-DUP-{9000 + j}" for j in range(1, n_duplicates + 1)]
    dup_sample["Email"] = dup_sample["Email"].str.strip().str.upper()
    dup_sample["Created_Time"] = pd.to_datetime(dup_sample["Created_Time"]).apply(
        lambda x: (x + timedelta(hours=random.randint(2, 48))).strftime("%Y-%m-%d %H:%M:%S")
    )
    leads_raw_df = pd.concat([leads_df, dup_sample], ignore_index=True)

    deals_df = pd.DataFrame(deals_rows)
    activities_df = pd.DataFrame(activities_rows)

    reps_df.to_csv(os.path.join(OUTPUT_DIR, "raw_sales_reps.csv"), index=False)
    campaigns_df.to_csv(os.path.join(OUTPUT_DIR, "raw_campaigns.csv"), index=False)
    leads_raw_df.to_csv(os.path.join(OUTPUT_DIR, "raw_leads.csv"), index=False)
    deals_df.to_csv(os.path.join(OUTPUT_DIR, "raw_deals.csv"), index=False)
    activities_df.to_csv(os.path.join(OUTPUT_DIR, "raw_activities.csv"), index=False)

    print(f"Generated raw_sales_reps.csv: {len(reps_df)} rows")
    print(f"Generated raw_campaigns.csv:  {len(campaigns_df)} rows")
    print(f"Generated raw_leads.csv:      {len(leads_raw_df)} rows (includes {n_duplicates} duplicates)")
    print(f"Generated raw_deals.csv:      {len(deals_df)} rows")
    print(f"Generated raw_activities.csv: {len(activities_df)} rows")


if __name__ == "__main__":
    generate_crm_dataset()
