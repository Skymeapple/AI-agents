"""Level 5: independent replication, and comparison with known results.

**Replication.** Levels 2 and 4 evaluate the claim with this package's own
Python evaluator, and level 3 trusts that the Lean statement says the same
thing. Here Lean's own evaluator (``#eval``) recomputes both sides of the
claim at sample points -- small, edge and very large -- and every value must
equal the Python value exactly. That checks the translation with an
implementation this package did not write.

**Literature comparison.** The claim is compared with ``known.yaml``. Two
claims match when they agree on the box point by point: same hypothesis
support, same truth values and same slack (or the same common value, for
equalities). This catches restatements that differ in text.

**Real experiments.** Not applicable to a claim in pure arithmetic: there is
nothing to measure in the world. Recorded as such rather than skipped silently.

Passing level 5 means *replicated, and not in the registry*. It does not mean
original: the registry is a short list, not the literature.
"""

from __future__ import annotations

import re
from pathlib import Path

import yaml

from .domain import Claim, evaluate, parse_claim, to_lean
from .formal import find_lean, run_lean
from .refute import RefutePolicy

KNOWN_PATH = Path(__file__).with_name("known.yaml")
SAMPLE = [(0, 0), (0, 5), (5, 0), (1, 1), (12, 18), (18, 12), (17, 5), (2**40, 3**25),
          (10**18 + 9, 10**12 + 39), (832040, 514229), (2**64, 2**32), (999, 1000)]


def fingerprint(claim: Claim, box: int) -> tuple:
    rel, out = claim.conclusion, []
    for a in range(box):
        for b in range(box):
            if not claim.applies(a, b):
                out.append(None)
            elif rel.op == "==":
                out.append(("eq", evaluate(rel.lhs, a, b) == evaluate(rel.rhs, a, b),
                            evaluate(rel.lhs, a, b)))
            else:
                out.append(("le", max(rel.slack(a, b), -1)))
    return tuple(out)


def known_match(claim: Claim, box: int, path: Path = KNOWN_PATH) -> dict | None:
    fp = fingerprint(claim, box)
    for entry in yaml.safe_load(path.read_text()) or []:
        other = parse_claim(entry["claim"])
        if other.text == claim.text or fingerprint(other, box) == fp:
            return entry
    return None


def lean_replicate(claim: Claim) -> tuple[bool | None, str, dict]:
    lean = find_lean()
    if lean is None:
        return None, "unavailable", {"reason": "no Lean 4 found"}
    r = claim.conclusion
    lines = []
    for a, b in SAMPLE:
        lines.append(f"#eval (let a : Nat := {a}; let b : Nat := {b}; "
                     f"toString ({to_lean(r.lhs)}) ++ \" \" ++ toString ({to_lean(r.rhs)}))")
    out, status = run_lean("\n".join(lines), 120, lean)
    # Only the evaluated values; Lean also prints warnings (e.g. unused variables).
    got = re.findall(r'^"(\d+ \d+)"$', out, re.M)
    want = [f"{evaluate(r.lhs, a, b)} {evaluate(r.rhs, a, b)}" for a, b in SAMPLE]
    if status != "ok" or len(got) != len(want):
        return False, "lean_eval_failed", {"status": status, "output": out[-500:]}
    diffs = [{"a": a, "b": b, "python": w, "lean": g} for (a, b), w, g in zip(SAMPLE, want, got) if w != g]
    if diffs:
        return False, "translation_mismatch", {"diffs": diffs}
    return True, "replicated", {"points": len(SAMPLE)}


def run(claim: Claim, box: int = RefutePolicy().box) -> tuple[bool, str, dict]:
    ok, outcome, detail = lean_replicate(claim)
    detail["real_experiments"] = "not applicable: a claim in pure arithmetic"
    if not ok:
        return False, outcome if ok is not None else "replication_unavailable", detail
    match = known_match(claim, box)
    if match:
        detail["known"] = match
        return False, "rediscovery", detail
    detail["compared_against"] = f"{KNOWN_PATH.name} only; not a literature search"
    return True, "replicated_not_in_registry", detail
