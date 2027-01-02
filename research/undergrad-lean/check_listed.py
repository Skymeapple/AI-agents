"""Audit the declarations that Mathlib's undergraduate list already names (the other 399 entries).

396 of them name a declaration. Three only link to a Mathlib file; FILE_LINKS names declarations for them.
Uses the same Lean audit as check.py. Usage: python check_listed.py
"""
import re
import subprocess
import sys

import yaml

from check import HERE, LEAN

FILE_LINKS = {
    "Mathlib/FieldTheory/Finite/Basic.html":
        "GaloisField GaloisField.card GaloisField.algEquivGaloisField FiniteField.card FiniteField.pow_card",
    "Mathlib/Order/LiminfLimsup.html":
        "Filter.limsup Filter.liminf Filter.liminf_le_limsup tendsto_of_liminf_eq_limsup",
    "Mathlib/Analysis/MeanInequalities.html":
        "ConvexOn.map_sum_le Real.inner_le_Lp_mul_Lq Real.Lp_add_le Real.geom_mean_le_arith_mean_weighted",
}


def listed():
    out = []

    def walk(x, path):
        if isinstance(x, dict):
            for k, v in x.items():
                walk(v, path + [k])
        elif x and not str(x).startswith("http"):
            name = str(x).strip()
            out.extend((" > ".join(path), n) for n in FILE_LINKS.get(name, name).split())

    walk(yaml.safe_load((HERE / "source_undergrad.yaml").read_text(encoding="utf-8")), [])
    return out


def main():
    rows = listed()
    src = HERE / ".tmp" / "Listed.lean"
    src.parent.mkdir(exist_ok=True)
    src.write_text(LEAN + "\n".join(f"#audit {n}" for n in sorted({n for _, n in rows})) + "\n", encoding="utf-8")
    p = subprocess.run(["lake", "env", "lean", str(src)], cwd=HERE, capture_output=True, text=True)
    found = dict(re.findall(r"AUDIT (\S+) ([^\n]*)", p.stdout))
    controls = all(not found.get(c, "OK").startswith("OK")
                   for c in ("controlSorry", "controlAxiom", "controlUsesAxiom", "controlMissing"))
    controls = controls and found.get("controlGood", "").startswith("OK")
    bad = [(path, n, found.get(n, "no audit output")) for path, n in rows if not found.get(n, "").startswith("OK")]
    print(len({r[0] for r in rows}), "listed entries |", len(rows), "declarations |", len(bad), "rejected")
    for b in bad:
        print("ERROR", *b, sep=" | ")
    if p.returncode or not controls:
        print("ERROR Lean failed or a control misbehaved\n" + (p.stdout + p.stderr)[-2000:])
    sys.exit(bool(bad or p.returncode or not controls))


if __name__ == "__main__":
    main()
