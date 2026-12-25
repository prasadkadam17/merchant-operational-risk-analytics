# Merchant & Operational Risk Analytics

![Portfolio cover](assets/portfolio-cover.svg)

I built this Power BI portfolio project to explore how a fictional payments business can monitor merchant risk, operational incidents and corrective actions. The report brings five synthetic datasets into five interactive pages.

## Report pages

| Page | Purpose |
|---|---|
| Executive Overview | Portfolio KPIs, monthly incidents, severity and region |
| Merchant Risk Profile | Risk scores, watchlist, chargebacks and assessment details |
| Incident Analysis | Root causes, financial impact and monthly trends |
| Remediation | Open and overdue issues, ageing and resolution time |
| KRI Monitoring | Chargeback threshold and other risk indicators |

## Report previews

Screenshots from Power BI Desktop showing the report with the page filters cleared. All figures use synthetic data.

### Executive Overview

![Executive Overview showing portfolio KPIs and incident trends](assets/report-previews/executive.png)

### Merchant Risk Profile

![Merchant Risk Profile showing risk metrics and assessment detail](assets/report-previews/merchant.png)

### Incident Analysis

![Incident Analysis showing financial impact and root causes](assets/report-previews/incident.png)

### Remediation

![Remediation showing ageing, ownership and issue detail](assets/report-previews/remediation.png)

### KRI Monitoring

![KRI Monitoring showing chargeback trends and high-risk merchants](assets/report-previews/kri.png)
## Open the report

1. Download this repository and open **Merchant Risk Analytics.pbix** in Power BI Desktop.
2. Use the dropdowns and chart selections to explore the report.
3. For the editable project, open **Project source/Merchant Risk Analytics.pbip** with its accompanying Report and SemanticModel folders. Refresh if Desktop requests it.

## Data and model

The five synthetic CSVs are in `Project source/Data`. They contain 1,000 merchants, 30,000 transactions, 1,800 incidents, 1,476 remediation issues and 1,000 assessments. The single assessment per merchant is merged into the merchant table. Transactions and incidents retain separate grains, and remediation links to incidents.

## My approach

1. Reviewed the five source tables and checked primary keys, foreign keys and the one-assessment-per-merchant relationship.
2. Built a Power BI model with separate transaction and incident tables. Remediation connects through incident ID.
3. Defined DAX measures for chargeback rate, incident severity, financial impact, watchlist membership and remediation ageing.
4. Designed a consistent navy and teal report with slicers and interactive charts.
5. Reconciled the year-end metrics against the source data using the included Python validation script.

The watchlist flags scores of 66 or higher, chargeback rates of at least 5%, or five or more incidents. The reporting cutoff is 31 December 2025. Issues resolved after that date remain open in the snapshot.

## Selected findings

At the 31 December 2025 reporting cutoff, the sample has 510 chargebacks (1.70%), 644 high/critical incidents, 204 watchlisted merchants and 611 overdue remediation issues. These are illustrative portfolio results.

## Repository contents

- `Merchant Risk Analytics.pbix` — ready-to-open report
- `Project source/` — editable PBIP, semantic model, report definitions, CSVs and artwork
- `Project source/Documentation/` — project guide, DAX catalog and validation results
- `Project source/Analysis Workflow/` — SQL, Python and validation scripts

To validate the source data, run `python "Project source/Analysis Workflow/validate_project.py"` from the repository root.

## Limitations

All data is synthetic. Risk thresholds and the watchlist are illustrative and lack statistical or regulatory validation. The report uses a fixed year-end snapshot and embedded data. The project is independent and has no affiliation with any bank or payment network.

## Author

Prasad · Independent analytics portfolio project

