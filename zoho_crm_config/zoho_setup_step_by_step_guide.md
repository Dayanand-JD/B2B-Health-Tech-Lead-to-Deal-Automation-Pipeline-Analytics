# Zoho CRM Enterprise Setup Guide (Click-by-Click Blueprint)

Follow this step-by-step configuration runbook inside a **free 15-day Zoho CRM Enterprise Trial** (or Zoho Developer Edition) to replicate the live CRM environment and capture screenshots for your portfolio.

## Step 1: Create Custom Fields & Lead Conversion Mapping (20 mins)
1. Navigate to **Setup → Customization → Modules and Fields → Leads → Layouts → Standard**.
2. Drag and drop the custom fields specified in `field_mapping_spec.csv`:
   - `Payer Segment` (Picklist), `Covered Lives` (Integer), `Lead Tier` (Picklist), `Buying Role` (Picklist), `Estimated ACV` (Currency), `UTM Campaign Source` (Picklist), `Demo Requested` (Checkbox), `Content Engaged` (Checkbox), `First Response Time` (Date/Time), `SLA Breach Flag` (Checkbox).
3. Repeat for `Deals` adding `Primary Pain Point`, `HIPAA Security Attached`, `Closed Lost Reason`, and `Competitor`.
4. Go back to **Modules and Fields → Leads → "..." (More) → Lead Conversion Mapping** and map each custom Lead field to its corresponding `Accounts`, `Contacts`, or `Deals` field.
5. **Screenshot to capture:** `01_zoho_lead_conversion_mapping.png`

## Step 2: Configure Weighted Lead Scoring Rules (15 mins)
1. Navigate to **Setup → Automation → Scoring Rules → Leads**.
2. Add the 7 positive and negative scoring criteria defined in `zoho_scoring_and_automation_rules.json` (Firmographic + Persona + Behavioral - Personal Email Penalty).
3. Save and click **Run Scoring Rules for Existing Records**.
4. **Screenshot to capture:** `02_zoho_lead_scoring_rules.png`

## Step 3: Build Territory & Tier Assignment Rules (15 mins)
1. Navigate to **Setup → Automation → Assignment Rules → Create Rule → Leads**.
2. Name the rule `B2B Payer Tier & Region Routing`.
3. Add Rule Entries in exact priority order:
   - Entry 1: `Lead Tier is Tier 1` AND `Region is East, Central` → Assign to Enterprise East Round-Robin users.
   - Entry 2: `Lead Tier is Tier 1` AND `Region is West` → Assign to Enterprise West Round-Robin users.
   - Entry 3: `Lead Tier is Tier 2, Tier 3` → Assign via Round-Robin to Commercial SDR pool.
4. **Screenshot to capture:** `03_zoho_assignment_rules.png`

## Step 4: Configure Workflow Rules & 24-Hour SLA Escalation (20 mins)
1. Navigate to **Setup → Automation → Workflow Rules → Create Rule → Leads**.
2. Build **WF-01 (Instant MQL Promotion & Task)**:
   - Trigger: Record Action (Create or Edit) when `Score >= 40` and `Lead Status is Raw - Nurture`.
   - Instant Actions: Update `Lead Status` to `MQL - Working` + Create High-Priority Task due in 1 day.
3. Build **WF-02 (24-Hour Speed-to-Lead SLA Escalation)**:
   - Trigger: When `Lead Status` is `MQL - Working`.
   - Scheduled Action (24 hours after trigger): Condition `First Response Time is Empty` → Update `SLA Breach Flag = True` + Email Alert to Sales Ops Manager.
4. **Screenshot to capture:** `04_zoho_sla_workflow_rule.png`

## Step 5: Build the 6-Stage Deal Governance Blueprint (25 mins)
1. Navigate to **Setup → Process Management → Blueprint → Create Blueprint**.
2. Select Module: **Deals**, Field: **Stage**, Name: `Enterprise B2B Health-Tech Deal Governance`.
3. Drag states onto the canvas: `Qualification` → `Discovery` → `Solution Demo` → `RFP / Security Review` → `Proposal & Negotiation` → `Closed Won`, plus a **Common Transition** to `Closed Lost`.
4. Click each transition node → **During** tab → add the mandatory fields listed in `zoho_scoring_and_automation_rules.json` (e.g., `HIPAA Security Attached` before RFP; `Closed Lost Reason` and `Competitor` before Closed Lost).
5. Publish the Blueprint and test trying to close-lose a deal without a reason to verify enforcement.
6. **Screenshot to capture:** `05_zoho_deal_blueprint_canvas.png`
