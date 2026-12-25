"""Merchant & Operational Risk Analytics - reproducible analysis.
Run from project root: python python/risk_analysis.py
"""
from pathlib import Path
import pandas as pd
import numpy as np

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT.parent / "Data"
OUT = ROOT / "outputs"
OUT.mkdir(exist_ok=True)

def load_data():
    names = ["merchants", "transactions", "incidents", "remediation", "risk_assessments"]
    return {n: pd.read_csv(DATA / f"{n}.csv") for n in names}

def main():
    d = load_data()
    # Basic data quality checks
    quality = []
    for name, df in d.items():
        quality.append({
            "table": name,
            "row_count": len(df),
            "duplicate_rows": int(df.duplicated().sum()),
            "missing_cells": int(df.isna().sum().sum())
        })
    pd.DataFrame(quality).to_csv(OUT / "data_quality_summary.csv", index=False)

    # Parse dates
    for table, col in [
        ("transactions","transaction_date"), ("incidents","incident_date"),
        ("remediation","issue_open_date"), ("risk_assessments","assessment_date")
    ]:
        d[table][col] = pd.to_datetime(d[table][col], errors="coerce")

    # Incident trends
    incidents = d["incidents"].copy()
    incidents["incident_month"] = incidents["incident_date"].dt.to_period("M").astype(str)
    monthly = incidents.groupby("incident_month").agg(
        incident_count=("incident_id","count"),
        financial_impact_usd=("financial_impact_usd","sum")
    ).reset_index()
    monthly.to_csv(OUT / "monthly_incident_trend.csv", index=False)

    # Root cause and severity
    incidents.groupby(["severity","root_cause"]).agg(
        incident_count=("incident_id","count"),
        total_impact_usd=("financial_impact_usd","sum")
    ).reset_index().to_csv(OUT / "root_cause_severity.csv", index=False)

    # Remediation ageing / overdue as of reporting date
    rem = d["remediation"].copy()
    for c in ["issue_open_date","target_resolution_date","resolution_date"]:
        rem[c] = pd.to_datetime(rem[c], errors="coerce")
    as_of = pd.Timestamp("2025-12-31")
    rem["days_open"] = np.where(
        rem["resolution_date"].notna(),
        (rem["resolution_date"] - rem["issue_open_date"]).dt.days,
        (as_of - rem["issue_open_date"]).dt.days
    )
    rem["is_overdue"] = (
        rem["remediation_status"].ne("Closed") &
        rem["target_resolution_date"].lt(as_of)
    )
    rem.to_csv(OUT / "remediation_ageing.csv", index=False)

    # Merchant risk profile - aggregate separately to avoid many-to-many multiplication
    tx = d["transactions"].copy()
    tx_summary = tx.groupby("merchant_id").agg(
        transaction_count=("transaction_id","count"),
        chargeback_count=("transaction_status", lambda s: (s=="Chargeback").sum()),
        total_transaction_value_usd=("transaction_amount_usd","sum")
    ).reset_index()
    tx_summary["chargeback_rate_pct"] = (
        100 * tx_summary["chargeback_count"] / tx_summary["transaction_count"]
    ).round(2)

    inc_summary = incidents.groupby("merchant_id").agg(
        incident_count=("incident_id","count"),
        incident_impact_usd=("financial_impact_usd","sum")
    ).reset_index()
    profile = d["merchants"].merge(d["risk_assessments"], on="merchant_id", how="left")
    profile = profile.merge(tx_summary, on="merchant_id", how="left")
    profile = profile.merge(inc_summary, on="merchant_id", how="left")
    profile.to_csv(OUT / "merchant_risk_profile.csv", index=False)

    # Simple explainable rule-based watchlist; thresholds are illustrative project assumptions.
    profile["watchlist_reason"] = ""
    profile.loc[profile["risk_score"].ge(66), "watchlist_reason"] += "High risk score; "
    profile.loc[profile["chargeback_rate_pct"].ge(5), "watchlist_reason"] += "Elevated chargeback rate; "
    profile.loc[profile["incident_count"].ge(5), "watchlist_reason"] += "Repeated incidents; "
    watchlist = profile[profile["watchlist_reason"].ne("")].copy()
    watchlist.to_csv(OUT / "merchant_watchlist.csv", index=False)

    print("Analysis complete. Outputs saved in:", OUT)

if __name__ == "__main__":
    main()

