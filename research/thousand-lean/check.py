"""Audit entries/*.csv against Lean, for the theorem list in list.csv.

Same rules and the same Lean audit as ../undergrad-lean/check.py: every declaration named by an entry
with status `mathlib` or `proved` must exist, must not be an axiom, and may depend only on propext,
Classical.choice and Quot.sound. It builds the project first. Usage: python check.py [registry-key]
"""
import collections
import csv
import importlib.util
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).parent
STATUSES = ("mathlib", "proved", "partial", "open")
OURS = ("OK Thousand", "OK Discipline", "OK Undergrad")


def lean_header():
    path = HERE.parent / "undergrad-lean"
    sys.path.insert(0, str(path))
    spec = importlib.util.spec_from_file_location("undergrad_check", path / "check.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod.LEAN.replace("import Undergrad", "import Thousand")


def main():
    b = subprocess.run(["lake", "build"], cwd=HERE, capture_output=True, text=True)
    if b.returncode:
        sys.exit("BUILD FAILED, nothing is audited\n" + (b.stdout + b.stderr)[-3000:])
    key = sys.argv[1] if len(sys.argv) > 1 else "*"
    want = {r["id"] for r in csv.DictReader((HERE / "list.csv").open(encoding="utf-8"))}
    rows, errors = {}, []
    for f in sorted((HERE / "entries").glob(f"{key}.csv")):
        for r in csv.DictReader(f.open(encoding="utf-8")):
            i = r["id"]
            if i in rows:
                errors.append(f"{i}: listed twice")
            if i not in want:
                errors.append(f"{i}: not in list.csv")
            if r["status"] not in STATUSES:
                errors.append(f"{i}: unknown status {r['status']}")
            if r["status"] in ("partial", "open") and not r["note"]:
                errors.append(f"{i}: needs a note saying what is missing")
            r["names"] = r["decls"].split()
            if r["status"] in ("mathlib", "proved") and not r["names"]:
                errors.append(f"{i}: no declaration named")
            rows[i] = r
    for f in HERE.glob("Thousand/**/*.lean"):
        if re.search(r"\b(sorry|admit|native_decide|axiom)\b", f.read_text(encoding="utf-8")):
            errors.append(f"{f.name}: contains sorry, admit, native_decide or axiom")
    names = sorted({n for r in rows.values() for n in r["names"]})
    src = HERE / ".tmp" / "Audit.lean"
    src.parent.mkdir(exist_ok=True)
    src.write_text(lean_header() + "\n".join(f"#audit {n}" for n in names) + "\n", encoding="utf-8")
    p = subprocess.run(["lake", "env", "lean", str(src)], cwd=HERE, capture_output=True, text=True)
    found = dict(re.findall(r"AUDIT (\S+) ([^\n]*)", p.stdout))
    for n in ("controlSorry", "controlAxiom", "controlUsesAxiom", "controlMissing"):
        if found.get(n, "OK").startswith("OK"):
            errors.append(f"control {n} was not rejected")
    if not found.get("controlGood", "").startswith("OK"):
        errors.append("control controlGood was not accepted")
    errors += [f"{n}: {found.get(n, 'no audit output')}" for n in names if not found.get(n, "").startswith("OK")]
    for i, r in rows.items():
        if r["status"] == "proved" and not any(found.get(n, "").startswith(OURS) for n in r["names"]):
            errors.append(f"{i}: marked proved but names nothing from our projects")
    if p.returncode:
        errors.append("Lean failed:\n" + (p.stdout + p.stderr)[-2000:])
    count = collections.Counter(r["status"] for r in rows.values())
    count["not started"] = len(want) - len(rows)
    print(len(want), "theorems:", dict(count), "| declarations audited:", len(names))
    for e in errors:
        print("ERROR", e)
    sys.exit(bool(errors))


if __name__ == "__main__":
    main()
