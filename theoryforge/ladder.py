"""The six levels, and the ledger that records where each claim stands.

A claim's level is the highest L such that levels 1..L all passed: a claim
that fails formal proof but survives the large benchmark is still a level-2
claim (an open conjecture with numerical support), never a level-4 one.

Level 6 is set only by :func:`ClaimRecord.confirm`, which requires a named
reviewer and a reference. No code path in the pipeline calls it.
"""

from __future__ import annotations

import datetime as dt
import json
from dataclasses import asdict, dataclass, field
from pathlib import Path

LEVELS = {
    1: "proposed",
    2: "survived counterexample search",
    3: "proved in Lean 4 (non-routine)",
    4: "passed large-scale numerical benchmark",
    5: "independently replicated; no match in the known-results registry",
    6: "confirmed by a named human reviewer",
}


@dataclass
class Evidence:
    level: int
    passed: bool
    outcome: str              # short machine label, e.g. "refuted", "proved", "routine"
    detail: dict = field(default_factory=dict)


@dataclass
class ClaimRecord:
    id: str
    text: str
    source: str               # which proposer
    rationale: str = ""
    evidence: list[Evidence] = field(default_factory=list)

    def add(self, ev: Evidence) -> None:
        self.evidence = [e for e in self.evidence if e.level != ev.level] + [ev]
        self.evidence.sort(key=lambda e: e.level)

    def get(self, level: int) -> Evidence | None:
        return next((e for e in self.evidence if e.level == level), None)

    @property
    def level(self) -> int:
        n = 0
        for lvl in sorted(LEVELS):
            ev = self.get(lvl)
            if ev is None or not ev.passed:
                break
            n = lvl
        return n

    @property
    def status(self) -> str:
        """The outcome at the first level that did not pass, or the top level reached."""
        for lvl in sorted(LEVELS):
            ev = self.get(lvl)
            if ev is None:
                return f"awaiting level {lvl}" if lvl < 6 else "awaiting human review"
            if not ev.passed:
                return ev.outcome
        return "confirmed"

    def confirm(self, reviewer: str, reference: str, note: str = "") -> None:
        if self.level < 5:
            raise ValueError(f"{self.id} is at level {self.level}; only level-5 claims can be confirmed")
        if not reviewer.strip() or not reference.strip():
            raise ValueError("confirmation needs a named reviewer and a reference "
                             "(a paper, a preprint, or a written review)")
        self.add(Evidence(6, True, "confirmed", {
            "reviewer": reviewer, "reference": reference, "note": note,
            "date": dt.date.today().isoformat()}))


class Ledger:
    """Every claim ever proposed, persisted as JSON so runs accumulate memory."""

    def __init__(self, path: Path):
        self.path = Path(path)
        self.records: dict[str, ClaimRecord] = {}
        if self.path.exists():
            for d in json.loads(self.path.read_text()):
                ev = [Evidence(**e) for e in d.pop("evidence")]
                self.records[d["id"]] = ClaimRecord(**d, evidence=ev)

    def by_text(self, text: str) -> ClaimRecord | None:
        return next((r for r in self.records.values() if r.text == text), None)

    def new(self, text: str, source: str, rationale: str = "") -> ClaimRecord:
        rec = ClaimRecord(f"T{len(self.records) + 1:05d}", text, source, rationale)
        self.records[rec.id] = rec
        return rec

    def save(self) -> None:
        self.path.parent.mkdir(parents=True, exist_ok=True)
        self.path.write_text(json.dumps([asdict(r) for r in self.records.values()], indent=1))
