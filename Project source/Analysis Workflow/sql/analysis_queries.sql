-- 1. Incident count and financial impact by severity
SELECT severity, COUNT(*) AS incident_count,
       ROUND(SUM(financial_impact_usd),2) AS total_impact_usd
FROM incidents GROUP BY severity
ORDER BY CASE severity WHEN 'Critical' THEN 1 WHEN 'High' THEN 2 WHEN 'Medium' THEN 3 ELSE 4 END;

-- 2. Monthly incident trend
SELECT substr(incident_date,1,7) AS incident_month, COUNT(*) AS incidents
FROM incidents GROUP BY substr(incident_date,1,7) ORDER BY incident_month;

-- 3. Top 10 merchants by incident volume
SELECT m.merchant_id, m.merchant_name, m.region, COUNT(i.incident_id) AS incident_count
FROM merchants m JOIN incidents i ON m.merchant_id=i.merchant_id
GROUP BY m.merchant_id,m.merchant_name,m.region
ORDER BY incident_count DESC LIMIT 10;

-- 4. Repeated-incident merchants
SELECT merchant_id, COUNT(*) AS incident_count
FROM incidents GROUP BY merchant_id HAVING COUNT(*) >= 4
ORDER BY incident_count DESC;

-- 5. Open and in-progress remediation by team
SELECT assigned_team, remediation_status, COUNT(*) AS issue_count
FROM remediation WHERE remediation_status <> 'Closed'
GROUP BY assigned_team, remediation_status ORDER BY assigned_team;

-- 6. Average resolution days for closed issues
SELECT assigned_team,
       ROUND(AVG(julianday(resolution_date)-julianday(issue_open_date)),1) AS avg_resolution_days
FROM remediation WHERE remediation_status='Closed' AND resolution_date IS NOT NULL
GROUP BY assigned_team ORDER BY avg_resolution_days DESC;

-- 7. Overdue open remediation (relative to a fixed reporting date)
-- Replace 2025-12-31 with the required reporting date.
SELECT issue_id, incident_id, assigned_team, priority, target_resolution_date
FROM remediation
WHERE remediation_status <> 'Closed'
  AND target_resolution_date < '2025-12-31'
ORDER BY target_resolution_date;

-- 8. Transaction approval / decline / chargeback rates
SELECT transaction_status, COUNT(*) AS tx_count,
       ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM transactions),2) AS pct_of_transactions
FROM transactions GROUP BY transaction_status ORDER BY tx_count DESC;

-- 9. Transaction outcomes by merchant risk category
SELECT m.risk_category, t.transaction_status, COUNT(*) AS tx_count
FROM transactions t JOIN merchants m ON t.merchant_id=m.merchant_id
GROUP BY m.risk_category,t.transaction_status
ORDER BY m.risk_category,t.transaction_status;

-- 10. Root-cause distribution by severity
SELECT severity, root_cause, COUNT(*) AS incident_count
FROM incidents GROUP BY severity,root_cause
ORDER BY incident_count DESC;

-- 11. Incident frequency by region and industry
SELECT m.region,m.industry,COUNT(i.incident_id) AS incident_count
FROM merchants m LEFT JOIN incidents i ON m.merchant_id=i.merchant_id
GROUP BY m.region,m.industry ORDER BY incident_count DESC;

-- 12. Risk score band distribution
SELECT risk_level, COUNT(*) AS merchant_count,
       ROUND(AVG(risk_score),1) AS avg_risk_score
FROM risk_assessments GROUP BY risk_level;

-- 13. Month-over-month incident movement using LAG
WITH monthly AS (
  SELECT substr(incident_date,1,7) AS month, COUNT(*) AS incident_count
  FROM incidents GROUP BY substr(incident_date,1,7)
)
SELECT month, incident_count,
       LAG(incident_count) OVER (ORDER BY month) AS prior_month_count,
       incident_count - LAG(incident_count) OVER (ORDER BY month) AS change_vs_prior_month
FROM monthly ORDER BY month;

-- 14. Merchant risk profile with incident and transaction outcomes
-- Aggregate each fact table before joining to avoid many-to-many row multiplication.
WITH incident_summary AS (
  SELECT merchant_id, COUNT(*) AS incident_count
  FROM incidents GROUP BY merchant_id
),
transaction_summary AS (
  SELECT merchant_id,
         COUNT(*) AS transaction_count,
         SUM(CASE WHEN transaction_status='Chargeback' THEN 1 ELSE 0 END) AS chargeback_count
  FROM transactions GROUP BY merchant_id
)
SELECT m.merchant_id,m.risk_category,ra.risk_score,
       COALESCE(i.incident_count,0) AS incident_count,
       COALESCE(t.transaction_count,0) AS transaction_count,
       COALESCE(t.chargeback_count,0) AS chargeback_count
FROM merchants m
LEFT JOIN risk_assessments ra ON m.merchant_id=ra.merchant_id
LEFT JOIN incident_summary i ON m.merchant_id=i.merchant_id
LEFT JOIN transaction_summary t ON m.merchant_id=t.merchant_id;

-- 15. Incident records without a remediation record
SELECT i.incident_id,i.merchant_id,i.severity,i.status
FROM incidents i LEFT JOIN remediation r ON i.incident_id=r.incident_id
WHERE r.issue_id IS NULL;

-- 16. Critical and high incidents by root cause
SELECT root_cause,COUNT(*) AS high_priority_incidents,
       ROUND(AVG(financial_impact_usd),2) AS avg_impact_usd
FROM incidents WHERE severity IN ('Critical','High')
GROUP BY root_cause ORDER BY high_priority_incidents DESC;
