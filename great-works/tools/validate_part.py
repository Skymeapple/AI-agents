"""Validate content part files: python tools/validate_part.py data/parts/LIT1_*.json"""
import json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MASTER = {w["id"]: w for w in json.load(open(ROOT / "data/master_list.json", encoding="utf8"))["works"]}
STR = ["title", "creator", "date", "origin", "form", "summary", "did_you_know"]
LISTS = {"context": 3, "highlights": 4, "legacy": 3}
CJK = re.compile(r"[\u4e00-\u9fff]")


def check(entry):
    errs = []
    wid = entry.get("id")
    if wid not in MASTER:
        return [f"unknown id {wid!r}"]
    if not isinstance(entry.get("wiki"), str) or not entry["wiki"].strip():
        errs.append("wiki missing")
    for lang in ("en", "zh"):
        d = entry.get(lang)
        if not isinstance(d, dict):
            errs.append(f"{lang} missing"); continue
        for k in STR:
            if not isinstance(d.get(k), str) or not d[k].strip():
                errs.append(f"{lang}.{k} missing")
        for k, n in LISTS.items():
            v = d.get(k)
            if not (isinstance(v, list) and len(v) == n and all(isinstance(x, str) and x.strip() for x in v)):
                errs.append(f"{lang}.{k} must be a list of {n} strings")
        if errs:
            continue
        if lang == "en":
            n = len(d["summary"].split())
            if not 55 <= n <= 95: errs.append(f"en.summary {n} words (want 60-90)")
            for k in LISTS:
                for x in d[k]:
                    if len(x.split()) > 28: errs.append(f"en.{k} bullet too long ({len(x.split())} words)")
            if len(d["did_you_know"].split()) > 40: errs.append("en.did_you_know too long")
            if CJK.search(json.dumps({k: d[k] for k in ("summary", "context", "highlights", "legacy")}, ensure_ascii=False)):
                errs.append("en text contains Chinese characters")
        else:
            n = len(d["summary"])
            if not 90 <= n <= 170: errs.append(f"zh.summary {n} chars (want 100-160)")
            for k in LISTS:
                for x in d[k]:
                    if len(x) > 52: errs.append(f"zh.{k} bullet too long ({len(x)} chars)")
                    if not CJK.search(x): errs.append(f"zh.{k} bullet has no Chinese")
            if len(d["did_you_know"]) > 80: errs.append("zh.did_you_know too long")
            if not CJK.search(d["title"]) : errs.append("zh.title has no Chinese")
    return errs


def main(paths):
    bad = 0; seen = set()
    for p in paths:
        try:
            data = json.load(open(p, encoding="utf8"))
        except Exception as e:
            print(f"{p}: INVALID JSON: {e}"); bad += 1; continue
        for e in data:
            errs = check(e)
            if e.get("id") in seen: errs.append("duplicate id")
            seen.add(e.get("id"))
            if errs:
                bad += 1; print(f"{p} {e.get('id')}: " + "; ".join(errs))
    print(f"{len(seen)} entries checked, {bad} with problems")
    return seen, bad


if __name__ == "__main__":
    sys.exit(1 if main(sys.argv[1:])[1] else 0)
