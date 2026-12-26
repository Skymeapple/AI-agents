"""Merge validated part files into data/works.json (master-list order)."""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import validate_part as v

ROOT = v.ROOT
paths = sorted((ROOT / "data/parts").glob("*.json"))
seen, bad = v.main(paths)
by = {}
for p in paths:
    for e in json.load(open(p, encoding="utf8")):
        by[e["id"]] = e
master = json.load(open(ROOT / "data/master_list.json", encoding="utf8"))
out = []
for m in master["works"]:
    if m["id"] in by:
        e = dict(by[m["id"]]); e["category"] = m["category"]; e["sort_date"] = m["date"]; out.append(e)
missing = [m["id"] for m in master["works"] if m["id"] not in by]
json.dump(out, open(ROOT / "data/works.json", "w", encoding="utf8"), ensure_ascii=False, indent=1)
print(f"merged {len(out)} works; missing {len(missing)}: {missing[:20]}")
