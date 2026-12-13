"""
VantaCare Health Solutions - Zoho CRM v8 REST API Automation Sample
Demonstrates:
1. Deduplicated Lead Upsert via Zoho CRM v8 /Leads/upsert endpoint (using Email duplicate check)
2. COQL Extraction via /coql endpoint for MSSQL Data Warehouse sync

Requires environment variables:
  ZOHO_ACCESS_TOKEN  - OAuth2 Bearer token (ZohoCRM.modules.ALL, ZohoCRM.coql.READ)
  ZOHO_API_DOMAIN    - e.g., https://www.zohoapis.com (or https://www.zohoapis.in)
"""
import os
import json
import urllib.request
import urllib.error
import pandas as pd

API_DOMAIN = os.getenv("ZOHO_API_DOMAIN", "https://www.zohoapis.com")
ACCESS_TOKEN = os.getenv("ZOHO_ACCESS_TOKEN", "YOUR_OAUTH_ACCESS_TOKEN")


def zoho_request(endpoint: str, method: str = "GET", payload: dict = None) -> dict:
    url = f"{API_DOMAIN}/crm/v8/{endpoint}"
    headers = {
        "Authorization": f"Zoho-oauthtoken {ACCESS_TOKEN}",
        "Content-Type": "application/json",
    }
    data = json.dumps(payload).encode("utf-8") if payload else None
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            return json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        return {"error": exc.code, "body": exc.read().decode("utf-8")}


def upsert_sample_leads(csv_path: str, limit: int = 25):
    """Normalizes emails and upserts leads into Zoho CRM triggering Assignment & Scoring Rules."""
    df = pd.read_csv(csv_path).head(limit)
    records = []
    for _, row in df.iterrows():
        records.append({
            "First_Name": str(row["First_Name"]).strip(),
            "Last_Name": str(row["Last_Name"]).strip(),
            "Email": str(row["Email"]).strip().lower(),
            "Company": str(row["Company_Name"]).strip(),
            "Payer_Segment": str(row["Payer_Segment"]).strip().title(),
            "Covered_Lives": int(row["Covered_Lives"]) if pd.notna(row["Covered_Lives"]) else None,
            "Lead_Tier": row["Lead_Tier"],
            "Buying_Role": row["Buying_Role"],
            "UTM_Source": row["UTM_Source"],
            "Estimated_ACV": float(row["Estimated_ACV"]),
            "Demo_Requested": bool(row["Demo_Requested"]),
            "Content_Engaged": bool(row["Content_Engaged"]),
        })

    payload = {
        "data": records,
        "duplicate_check_fields": ["Email"],
        "trigger": ["workflow", "approval", "blueprint"],
    }
    response = zoho_request("Leads/upsert", method="POST", payload=payload)
    print(json.dumps(response, indent=2))
    return response


def extract_mql_sla_via_coql():
    """Pulls MQL Speed-to-Lead and SLA breach records via Zoho COQL for MSSQL staging."""
    query = {
        "select_query": (
            "SELECT id, Email, Company, Payer_Segment, Lead_Tier, Lead_Status, "
            "Created_Time, First_Response_Time, SLA_Breach_Flag, Estimated_ACV "
            "FROM Leads "
            "WHERE Lead_Status in ('MQL - Working', 'Converted (SQL)') "
            "ORDER BY Created_Time DESC LIMIT 200"
        )
    }
    response = zoho_request("coql", method="POST", payload=query)
    print(f"Fetched {len(response.get('data', []))} records via COQL")
    return response


if __name__ == "__main__":
    print("Set ZOHO_ACCESS_TOKEN and ZOHO_API_DOMAIN to execute live against your Zoho CRM Sandbox.")
