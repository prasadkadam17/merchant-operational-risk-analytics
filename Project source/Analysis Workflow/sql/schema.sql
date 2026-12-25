-- SQLite-compatible schema for Merchant & Operational Risk Analytics
PRAGMA foreign_keys = ON;

CREATE TABLE IF NOT EXISTS merchants (
  merchant_id TEXT PRIMARY KEY,
  merchant_name TEXT NOT NULL,
  region TEXT,
  industry TEXT,
  onboarding_date TEXT,
  risk_category TEXT,
  annual_volume_usd REAL,
  merchant_status TEXT
);

CREATE TABLE IF NOT EXISTS transactions (
  transaction_id TEXT PRIMARY KEY,
  merchant_id TEXT NOT NULL,
  transaction_date TEXT,
  transaction_amount_usd REAL,
  transaction_status TEXT,
  channel TEXT,
  country TEXT,
  is_cross_border INTEGER,
  FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);

CREATE TABLE IF NOT EXISTS incidents (
  incident_id TEXT PRIMARY KEY,
  merchant_id TEXT NOT NULL,
  incident_date TEXT,
  incident_type TEXT,
  severity TEXT,
  root_cause TEXT,
  status TEXT,
  financial_impact_usd REAL,
  FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);

CREATE TABLE IF NOT EXISTS remediation (
  issue_id TEXT PRIMARY KEY,
  incident_id TEXT NOT NULL,
  assigned_team TEXT,
  issue_open_date TEXT,
  target_resolution_date TEXT,
  resolution_date TEXT,
  remediation_status TEXT,
  priority TEXT,
  FOREIGN KEY (incident_id) REFERENCES incidents(incident_id)
);

CREATE TABLE IF NOT EXISTS risk_assessments (
  assessment_id TEXT PRIMARY KEY,
  merchant_id TEXT NOT NULL,
  assessment_date TEXT,
  risk_score REAL,
  risk_level TEXT,
  assessment_method TEXT,
  FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);

CREATE INDEX IF NOT EXISTS idx_tx_merchant_date ON transactions(merchant_id, transaction_date);
CREATE INDEX IF NOT EXISTS idx_inc_merchant_date ON incidents(merchant_id, incident_date);
CREATE INDEX IF NOT EXISTS idx_rem_status ON remediation(remediation_status);
