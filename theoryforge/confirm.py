"""Level 6: the dossier a human reviews. The code never confirms anything.

"World record" and "major original theory" are judgements about the state of
a field. No check in this package can make them: the registry at level 5 is a
short list, and novelty, significance and priority need a person who knows
the literature. So level 6 writes everything a reviewer needs for each
level-5 claim, and a claim reaches level 6 only through
``theoryforge confirm ID --reviewer NAME --reference REF``.
"""

from __future__ import annotations

from .ladder import LEVELS, ClaimRecord

CHECKLIST = [
    "Search the literature (MathSciNet / zbMATH / arXiv / OEIS) for the statement and "
    "its restatements; the automatic comparison covered only known.yaml.",
    "Read the Lean statement below and confirm it says what the claim text says "
    "(level 5 checked the two evaluate alike; it cannot check intent).",
    "Decide whether the result is significant, not just true and unlisted.",
    "Record a reference: a paper, a preprint or a written review.",
]


def dossier(rec: ClaimRecord) -> str:
    out = [f"## {rec.id}: `{rec.text}`", "",
           f"- Level reached: {rec.level} ({LEVELS.get(rec.level, 'none')})",
           f"- Status: {rec.status}", f"- Proposed by: {rec.source}"]
    if rec.rationale:
        out.append(f"- Proposer's rationale (unverified): {rec.rationale}")
    out.append("")
    for ev in rec.evidence:
        mark = "pass" if ev.passed else "stop"
        out.append(f"**Level {ev.level} [{mark}]: {ev.outcome}**")
        for k, v in ev.detail.items():
            if k in ("lean_source", "attempts", "profile"):
                continue
            out.append(f"- {k}: {v}")
        if "lean_source" in ev.detail:
            out += ["", "```lean", ev.detail["lean_source"].strip(), "```"]
        out.append("")
    if rec.level == 5:
        out.append("**For the reviewer, before confirming:**")
        out += [f"{i}. {c}" for i, c in enumerate(CHECKLIST, 1)]
        out.append("")
    return "\n".join(out)
