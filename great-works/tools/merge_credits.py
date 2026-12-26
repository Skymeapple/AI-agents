"""Merge data/image_credits.part*.json into data/image_credits.json."""
import json
from pathlib import Path
D = Path(__file__).resolve().parent.parent / "data"
db = json.load(open(D / "image_credits.json", encoding="utf8")) if (D / "image_credits.json").exists() else {}
for f in sorted(D.glob("image_credits.part*.json")):
    db.update(json.load(open(f, encoding="utf8"))); f.unlink()
json.dump(db, open(D / "image_credits.json", "w", encoding="utf8"), ensure_ascii=False, indent=1, sort_keys=True)
from collections import Counter
print(len(db), Counter(v["status"] for v in db.values()))
