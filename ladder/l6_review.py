"""Level 6: a human expert decides. The system never confirms a result itself.

A candidate that passed L1-L5 and matched nothing in the catalogue gets the
status ``awaiting_expert_review`` and a dossier with everything a reviewer
needs: the statement and its domain, the Lean source and its outcome, the
numerics, the replication, and an explicit list of what has *not* been
checked. Only :func:`record_review`, run by a person through
``python -m ladder.cli review``, can move it to ``confirmed_by_expert`` or
``rejected_by_expert``.
"""

from __future__ import annotations

import datetime as dt
import json
from pathlib import Path

from .l4_numerics import decade_trend, NumericsResult

NOT_CHECKED = [
    "Novelty against the literature: the local catalogue is small. Search OEIS, MathSciNet/zbMATH and arXiv.",
    "Truth beyond the computed range, unless L3 reports proved_general.",
    "Whether the statement is an easy consequence of known results (e.g. a sum or product of catalogue inequalities).",
    "Significance: no automated check measures whether a result matters.",
]


def dossier(rec: dict) -> str:
    c = rec["conjecture"]
    L = rec["levels"]
    l3, l4, l5 = L.get("L3", {}), L.get("L4", {}), L.get("L5", {})
    scope = ("for every n >= %d (Lean 4 proof, checked by the kernel)" % c["n0"]) if l3.get("status") == "proved_general" else (
        "for %d <= n <= %s (checked); not proved for all n" % (c["n0"], f"{l4.get('n_max', 0):,}"))
    lines = [
        f"# Candidate {c['key']}: {c['lhs']} {c['op']} {c['rhs']}  (n >= {c['n0']})",
        "",
        f"**Status:** {rec['status']}  ",
        f"**Holds:** {scope}  ",
        f"**Proposed by:** {c['origin']}" + (f" (repair of {c['parent']})" if c.get("parent") else ""),
        "",
    ]
    if c.get("rationale"):
        lines += [f"Proposer's rationale: {c['rationale']}", ""]
    lines += ["## Evidence by level", "",
              f"- **L2 refutation search:** no counterexample on {L['L2']['n_checked']:,} values; "
              f"bound attained {L['L2']['n_equal']} times (first: {L['L2']['first_equal']}).",
              f"- **L3 Lean 4:** `{l3.get('status')}`" + (f" by {l3['prover']}" if l3.get("prover") else "")
              + (f", kernel-checked for n < {l3.get('bound')}" if l3.get("status") == "certified_bounded" else "")
              + f" ({l3.get('seconds', 0):.1f} s)."]
    if l4:
        n4 = NumericsResult(**{k: l4[k] for k in NumericsResult.__dataclass_fields__ if k in l4})
        lines += [f"- **L4 numerics:** no counterexample for n <= {l4['n_max']:,}; bound attained {l4['n_boundary']:,} times"
                  + (f", **exactly on the {l4['boundary_class']}**" if l4.get("boundary_class") else "")
                  + f". {decade_trend(n4)}."]
        if l4.get("sharpness_by_decade"):
            lines += ["", "  | decade | extreme lhs/rhs |", "  | --- | --- |"]
            lines += [f"  | {r['decade']} | {r['extreme_ratio']} |" for r in l4["sharpness_by_decade"]]
    if l5:
        lines += ["", f"- **L5 replication:** independent trial-division implementation agrees on {l5['n_full']:,} "
                  f"consecutive and {l5['n_sampled']} random values.",
                  f"- **L5 literature:** " + (f"matches catalogue entry `{l5['catalogue_match']['id']}` "
                                              f"({l5['catalogue_match']['rationale']})" if l5.get("catalogue_match")
                                              else "no match in the local catalogue (this does not establish novelty)."),
                  f"- **L5 experiments:** {l5['experiments']}."]
    lines += ["", "## Not checked", ""] + [f"- {x}" for x in NOT_CHECKED]
    if l3.get("lean_source"):
        lines += ["", "## Lean source", "", "```lean", l3["lean_source"].strip(), "```"]
    if rec.get("review"):
        r = rec["review"]
        lines += ["", "## Expert review", "", f"- {r['verdict']} by {r['reviewer']} on {r['date']}: {r['note']}"]
    return "\n".join(lines) + "\n"


def record_review(ledger: Path, key: str, verdict: str, reviewer: str, note: str) -> dict:
    if verdict not in ("confirmed", "rejected"):
        raise ValueError("verdict must be confirmed or rejected")
    if not reviewer.strip():
        raise ValueError("a review needs a named reviewer")
    recs = [json.loads(x) for x in ledger.read_text().splitlines() if x.strip()]
    hit = [r for r in recs if r["conjecture"]["key"] == key]
    if not hit:
        raise KeyError(f"no candidate {key}")
    rec = hit[-1]
    if rec["status"] not in ("awaiting_expert_review", "confirmed_by_expert", "rejected_by_expert"):
        raise ValueError(f"candidate {key} has status {rec['status']}; only L5 survivors go to review")
    rec["status"] = f"{verdict}_by_expert"
    rec["review"] = {"verdict": verdict, "reviewer": reviewer, "note": note, "date": dt.date.today().isoformat()}
    ledger.write_text("".join(json.dumps(r) + "\n" for r in recs))
    return rec
