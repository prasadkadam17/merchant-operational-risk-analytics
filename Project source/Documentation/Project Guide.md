# Merchant & Operational Risk Analytics

## Purpose
This independent portfolio project combines synthetic payment transactions, merchant assessments, operational incidents and corrective actions. It helps a fictional payments team identify concentrations, review merchants and prioritize overdue work.

## Open the report
1. Open **Merchant Risk Analytics.pbip** in Power BI Desktop. Keep the accompanying report and semantic model folders together.
2. For the editable project format, keep the .pbip file and its .Report and .SemanticModel folders together, then open **Merchant Risk Analytics.pbip**.
3. If the project visuals show no data on first open, select **Home > Refresh**. The model contains embedded compressed source data and does not require a sign-in or external file connection.
4. Select a region, industry or month in a dropdown. Select a chart bar or point to cross-filter the other visuals. Clear a selection using the slicer eraser or by selecting the chart again.
5. After the model has loaded, use File > Save As and select Power BI file (.pbix) for a single-file copy.

## Visual design
The report uses a light blue-grey canvas, navy page headers, teal accents, white visual cards and Segoe UI typography. Header artwork is included in Artwork.

## Report pages
| Page | Use |
|---|---|
| Executive Overview | Review merchant count, incident volume, high and critical incidents, open issues and closure rate. Compare monthly activity, severity and region. |
| Merchant Risk Profile | Review the merchant score and risk level, chargeback rate and watchlist. Filter by assessment method, region, industry, risk level or watchlist status. Scroll the detail table horizontally if needed to see all assessment fields. The watchlist reason is also available in the detail table. |
| Incident Analysis | Compare incident counts and financial impact by root cause. Filter by severity, region or incident month. |
| Remediation | Review open and overdue issues, closure rate, resolution time, age bands and assigned teams. Select Open in the snapshot state slicer to focus the detail table. |
| KRI Monitoring | Monitor the chargeback rate against an illustrative 5% threshold, high-risk merchants, repeat incidents and overdue actions. |

## Model and filters
The merchant table contains one row per merchant. The single assessment per merchant has been incorporated into that table as a year-end snapshot, including assessment ID, method, score, level and date. The source contains one assessment method, Rule-based portfolio assessment, so the method filter currently has one choice. Transactions and incidents each have their own grain. Remediation links to incidents by incident ID. Calendar filters transaction date and incident date. Incident date filters also flow to remediation through incidents. Merchant filters flow to both fact tables and onward to remediation.

Risk score, risk level and the portfolio watchlist are fixed at the full-year assessment and activity snapshot. Month filters do not recalculate these attributes. The repeat-merchant measure counts merchants with at least five incidents in the selected incident period. Merchant counts describe the selected merchant population and do not automatically shrink to merchants with activity in a selected month.

## Definitions
- **Chargeback rate** is chargeback transactions divided by all transactions in the selected context.
- **High / critical incidents** counts incident records with either severity.
- **Financial impact** sums the incident impact in USD.
- **Watchlist** flags a merchant if its score is at least 66, its full-year chargeback rate is at least 5%, or it has at least five incidents. Reasons are recorded in the merchant table.
- **Open at cutoff** includes issues without a closed status and resolution date on or before 31 December 2025.
- **Overdue** means open at cutoff with a target date before 31 December 2025.
- **Closure rate** divides issues closed at cutoff by all issues in the selected context.
- **Age** is elapsed calendar days from issue opening to resolution for closed issues or to the cutoff for open issues. Age bands are 0–7, 8–30, 31–60 and 61+ days.
- **Average resolution days** uses issues closed by the cutoff.

## Reconciliation and findings
The unfiltered source contains 1,000 merchants, 30,000 transactions, 1,800 incidents and 1,476 remediation issues. There are 510 chargebacks, a 1.70% rate. High and critical incidents total 644 and incident impact is $1,487,685.92. The fixed watchlist contains 204 merchants. Thirty merchants have at least five incidents.

At the reporting cutoff, 744 issues are closed and 732 are open, including 611 overdue issues. The closure rate is 50.4% and average resolution time is 36.0 days. The source has 85 records marked closed with resolution dates after the cutoff. These are open for this snapshot.

August and December each have 168 incidents, the highest monthly counts. Process Gap is the most frequent root cause with 324 incidents. These counts alone do not establish causation or adjust for transaction volume.

See validation.json for independent source checks and monthly counts. The Data folder preserves all five source CSVs. The model uses embedded copies, so editing those CSVs alone will not change the report.

## Supporting files
- **DAX Measure Catalog.md** lists the measures used in the report.
- **Artwork** contains the original vector illustrations and report theme.
- **Analysis Workflow** contains the supplied SQL and Python analysis. Run `python -m pip install -r requirements.txt` and `python python/risk_analysis.py` from that folder to regenerate the original analysis outputs. This workflow uses the adjacent Data folder.
- **Analysis Workflow/validate_project.py** checks the source keys and computes the independent reconciliation file using only the Python standard library.

## Limitations
All data is synthetic. Thresholds are illustrative and have not been validated for production use. The report has no live connection, scheduled refresh, regulatory determination or production access controls. The remediation snapshot uses recorded resolution dates and statuses. No historical status changes are available. For an operational deployment, agree metric definitions, refresh ownership and access requirements with the relevant teams.
