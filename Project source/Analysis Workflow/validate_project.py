import csv, collections, datetime as dt, json
from pathlib import Path
root=Path(__file__).resolve().parents[1]
def load(n):
    with (root/"Data"/(n+".csv")).open(encoding="utf-8-sig",newline="") as f: return list(csv.DictReader(f))
m,t,i,r,a=[load(n) for n in ["merchants","transactions","incidents","remediation","risk_assessments"]]
checks={}
for name,rows,key in [("merchants",m,"merchant_id"),("transactions",t,"transaction_id"),("incidents",i,"incident_id"),("remediation",r,"issue_id"),("risk_assessments",a,"assessment_id")]:
    checks[name+" unique keys"]=len(rows)==len({x[key] for x in rows}) and all(x[key] for x in rows)
mid={x["merchant_id"] for x in m}; iid={x["incident_id"] for x in i}
checks["Merchant foreign keys"]=all(x["merchant_id"] in mid for rows in (t,i,a) for x in rows)
checks["Incident foreign keys"]=all(x["incident_id"] in iid for x in r)
checks["One assessment per merchant"]=len(a)==len(mid) and {x["merchant_id"] for x in a}==mid
cut="2025-12-31"
closed=[x for x in r if x["remediation_status"]=="Closed" and x["resolution_date"] and x["resolution_date"]<=cut]
closed_ids={x["issue_id"] for x in closed}
opened=[x for x in r if x["issue_id"] not in closed_ids]
tc=collections.Counter(x["merchant_id"] for x in t)
bc=collections.Counter(x["merchant_id"] for x in t if x["transaction_status"]=="Chargeback")
ic=collections.Counter(x["merchant_id"] for x in i)
flags={x["merchant_id"] for x in a if float(x["risk_score"])>=66 or (tc[x["merchant_id"]] and 100*bc[x["merchant_id"]]>=5*tc[x["merchant_id"]]) or ic[x["merchant_id"]]>=5}
metrics={"Merchants":len(m),"Transactions":len(t),"Chargebacks":sum(bc.values()),"Chargeback rate":sum(bc.values())/len(t),
 "Incidents":len(i),"High and critical":sum(x["severity"] in ("High","Critical") for x in i),
 "Financial impact USD":round(sum(float(x["financial_impact_usd"]) for x in i),2),
 "High risk merchants":sum(x["risk_level"]=="High" for x in a),"Watchlist merchants":len(flags),
 "Repeat incident merchants":sum(v>=5 for v in ic.values()),"Remediation issues":len(r),
 "Closed at cutoff":len(closed),"Open at cutoff":len(opened),"Overdue at cutoff":sum(x["target_resolution_date"]<cut for x in opened),
 "Closure rate":len(closed)/len(r),
 "Average resolution days":sum((dt.date.fromisoformat(x["resolution_date"])-dt.date.fromisoformat(x["issue_open_date"])).days for x in closed)/len(closed)}
out={"checks":checks,"metrics":metrics,"incident months":dict(sorted(collections.Counter(x["incident_date"][:7] for x in i).items())),
 "root causes":dict(collections.Counter(x["root_cause"] for x in i)),
 "future closed records":sum(x["remediation_status"]=="Closed" and x["resolution_date"]>cut for x in r)}
(root/"Documentation"/"validation.json").write_text(json.dumps(out,indent=2),encoding="utf-8")
print(json.dumps(out,indent=2))
assert all(checks.values())
