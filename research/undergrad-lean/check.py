"""Audit the registry in entries/*.csv against Lean.

For every entry marked `mathlib` or `proved`, each named declaration must exist and
depend only on propext, Classical.choice and Quot.sound. `proved` entries must name at
least one declaration from this project. `partial` and `open` never count as done.

It builds the project first. Usage: python check.py [registry-key]
"""
import collections
import csv
import re
import subprocess
import sys
from pathlib import Path

from make_list import missing

HERE = Path(__file__).parent
STATUSES = ("mathlib", "proved", "partial", "open")
LEAN = '''import Mathlib
import Undergrad
open Lean Elab Command

def okAxioms : List Name := [``propext, ``Classical.choice, ``Quot.sound]

elab "#audit " n:ident : command => do
  let name := n.getId
  let env ← getEnv
  match env.find? name with
  | none => logInfo m!"AUDIT {name} MISSING"
  | some info =>
    if info.isAxiom then logInfo m!"AUDIT {name} AXIOM" else
    let axs ← liftCoreM (collectAxioms name)
    let bad := axs.filter (fun a => !okAxioms.contains a)
    let home := match env.getModuleIdxFor? name with
      | some i => env.header.moduleNames[i.toNat]!
      | none => `here
    if bad.isEmpty then logInfo m!"AUDIT {name} OK {home}" else logInfo m!"AUDIT {name} BAD {bad}"

-- Controls: each of these must be rejected, or the audit itself is broken.
theorem controlSorry : 1 = 2 := sorry
axiom controlAxiom : 1 = 2
theorem controlUsesAxiom : 1 = 2 := controlAxiom
theorem controlGood : 1 + 1 = 2 := rfl
#audit controlSorry
#audit controlAxiom
#audit controlUsesAxiom
#audit controlMissing
#audit controlGood

'''


def main():
    b = subprocess.run(["lake", "build"], cwd=HERE, capture_output=True, text=True)
    if b.returncode:
        sys.exit("BUILD FAILED, nothing is audited\n" + (b.stdout + b.stderr)[-3000:])
    key = sys.argv[1] if len(sys.argv) > 1 else "*"
    want = dict(missing())
    rows, errors = {}, []
    for f in sorted((HERE / "entries").glob(f"{key}.csv")):
        for r in csv.DictReader(f.open(encoding="utf-8")):
            i = int(r["id"])
            if i in rows:
                errors.append(f"{i}: listed twice")
            if i not in want:
                errors.append(f"{i}: not a missing entry")
            if r["status"] not in STATUSES:
                errors.append(f"{i}: unknown status {r['status']}")
            if r["status"] == "partial" and not r["note"]:
                errors.append(f"{i}: partial needs a note saying what is missing")
            r["names"] = r["decls"].split()
            if r["status"] in ("mathlib", "proved") and not r["names"]:
                errors.append(f"{i}: no declaration named")
            rows[i] = r
    for f in HERE.glob("Undergrad/**/*.lean"):
        if re.search(r"\b(sorry|admit|native_decide|axiom)\b", f.read_text(encoding="utf-8")):
            errors.append(f"{f.name}: contains sorry, admit, native_decide or axiom")
    names = sorted({n for r in rows.values() for n in r["names"]})
    tmp = HERE / ".tmp"
    tmp.mkdir(exist_ok=True)
    src = tmp / "Audit.lean"
    src.write_text(LEAN + "\n".join(f"#audit {n}" for n in names) + "\n", encoding="utf-8")
    p = subprocess.run(["lake", "env", "lean", str(src)], cwd=HERE, capture_output=True, text=True)
    found = dict(re.findall(r"AUDIT (\S+) ([^\n]*)", p.stdout))
    for n in ("controlSorry", "controlAxiom", "controlUsesAxiom", "controlMissing"):
        if found.get(n, "OK").startswith("OK"):
            errors.append(f"control {n} was not rejected")
    if not found.get("controlGood", "").startswith("OK"):
        errors.append("control controlGood was not accepted")
    for n in names:
        if not found.get(n, "").startswith("OK"):
            errors.append(f"{n}: {found.get(n, 'no audit output')}")
    for i, r in rows.items():
        ours = any(found.get(n, "").startswith("OK Undergrad") for n in r["names"])
        if r["status"] == "proved" and not ours:
            errors.append(f"{i}: marked proved but names nothing from this project")
    if p.returncode:
        errors.append("Lean failed:\n" + (p.stdout + p.stderr)[-2000:])
    count = collections.Counter(r["status"] for r in rows.values())
    count["not yet triaged"] = len(want) - len(rows)
    print(len(want), "missing entries:", dict(count), "| declarations audited:", len(names))
    for e in errors:
        print("ERROR", e)
    sys.exit(bool(errors))


if __name__ == "__main__":
    main()
