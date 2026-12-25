# DAX Measure Catalog

All measures are stored in the merchants table. Values respond to the report filter context. The portfolio watchlist and year-end remediation state are fixed source snapshots.

## Total Merchants

```dax
Total Merchants = DISTINCTCOUNT(merchants[merchant_id])
```

## Total Transactions

```dax
Total Transactions = COUNTROWS(transactions)
```

## Transaction Value

```dax
Transaction Value = SUM(transactions[transaction_amount_usd])
```

## Chargeback Transactions

```dax
Chargeback Transactions = CALCULATE([Total Transactions], transactions[transaction_status] = "Chargeback")
```

## Chargeback Rate

```dax
Chargeback Rate = DIVIDE([Chargeback Transactions], [Total Transactions])
```

## Total Incidents

```dax
Total Incidents = COUNTROWS(incidents)
```

## High and Critical Incidents

```dax
High and Critical Incidents = CALCULATE([Total Incidents], incidents[severity] IN {"High", "Critical"})
```

## Financial Impact

```dax
Financial Impact = SUM(incidents[financial_impact_usd])
```

## High Risk Merchants

```dax
High Risk Merchants = CALCULATE([Total Merchants], merchants[risk_level] = "High")
```

## Average Risk Score

```dax
Average Risk Score = AVERAGE(merchants[risk_score])
```

## Repeat Incident Merchants

```dax
Repeat Incident Merchants = COUNTROWS(FILTER(VALUES(merchants[merchant_id]), CALCULATE([Total Incidents]) >= 5))
```

## Watchlist Merchants

```dax
Watchlist Merchants = CALCULATE([Total Merchants], merchants[portfolio_watchlist] = "Flagged")
```

## Remediation Issues

```dax
Remediation Issues = COUNTROWS(remediation)
```

## Open Remediation

```dax
Open Remediation = CALCULATE([Remediation Issues], remediation[snapshot_state] = "Open")
```

## Closed Remediation

```dax
Closed Remediation = CALCULATE([Remediation Issues], remediation[snapshot_state] = "Closed")
```

## Closure Rate

```dax
Closure Rate = DIVIDE([Closed Remediation], [Remediation Issues])
```

## Overdue Remediation

```dax
Overdue Remediation = CALCULATE([Remediation Issues], remediation[snapshot_state] = "Open", remediation[target_resolution_date] < DATE(2025,12,31))
```

## Average Resolution Days

```dax
Average Resolution Days = AVERAGEX(FILTER(remediation, remediation[snapshot_state] = "Closed"), DATEDIFF(remediation[issue_open_date], remediation[resolution_date], DAY))
```

## Chargeback KRI

```dax
Chargeback KRI = IF(ISBLANK([Chargeback Rate]), "No data", IF([Chargeback Rate] >= 0.05, "At or above 5%", "Below 5%"))
```
