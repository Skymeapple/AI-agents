"""The ladder loop: propose, then climb L2 -> L5, then queue for L6.

Each round: proposers write a batch; each candidate climbs until it fails a
level; the outcome is appended to ``ledger.jsonl`` (one line per candidate,
rejections included, so the record of what failed is as complete as the record
of what passed). The loop stops when ``target`` candidates are awaiting expert
review, or when ``max_rounds`` / ``max_minutes`` is reached -- whichever comes
first -- and says which in the report.

``target`` counts candidates *awaiting expert review*: L1-L5 passed and no
catalogue match. It does not count discoveries. Only L6, a person, can
confirm one.
"""

from __future__ import annotations

import json
import time
from dataclasses import asdict, dataclass
from pathlib import Path
from typing import Callable

import numpy as np

from . import l2_refute, l3_lean, l4_numerics, l5_replicate
from .conjecture import Conjecture
from .functions import tables
from .l1_propose import EnumerativeProposer, Memory, RepairProposer
from .l6_review import dossier


@dataclass
class Config:
    # Run-control settings, not scientific parameters: each sets how hard a
    # level looks, and every one is written into the run's report.
    n_refute: int = 5000  # L2 exhaustive range
    min_boundary: int = 2  # L2: bound must be attained at >= this many n
    lean_bound: int = 120  # L3: kernel-checked range n < lean_bound
    lean_timeout: float = 120.0  # L3: seconds per Lean run; a timeout fails the level
    n_numeric: int = 10**6  # L4 range
    replicate_full: int = 2000  # L5: consecutive n replicated
    replicate_samples: int = 300  # L5: random n replicated, up to n_numeric
    batch: int = 40  # candidates per round
    repair_share: float = 0.3  # share of the batch given to the repair proposer
    target: int = 11  # stop once this many await expert review ("more than 10")
    max_rounds: int = 200
    max_minutes: float = 60.0
    seed: int = 0


STATUS_ORDER = ["rejected_L2", "rejected_L3", "rejected_L4", "rejected_L5", "rediscovery", "awaiting_expert_review"]


class Ladder:
    def __init__(self, out: Path, cfg: Config, proposers: list | None = None,
                 lean_check: Callable | None = None, log: Callable[[str], None] = print):
        self.out = Path(out)
        self.out.mkdir(parents=True, exist_ok=True)
        (self.out / "dossiers").mkdir(exist_ok=True)
        self.cfg = cfg
        self.log = log
        self.lean_check = lean_check or (lambda c: l3_lean.check(c, cfg.lean_bound, cfg.lean_timeout))
        self.T = tables(max(cfg.n_numeric, cfg.n_refute, cfg.replicate_full))
        self.catalogue = l5_replicate.load_catalogue()
        self.facts = [Conjecture(e["lhs"], e["op"], str(e["rhs"]), int(e.get("n0", 1)), origin="catalogue")
                      for e in self.catalogue]
        self.memory = Memory()
        self.records: list[dict] = []
        self.accepted_forms: list[tuple[Conjecture, np.ndarray]] = []
        self.ledger = self.out / "ledger.jsonl"
        self._resume()
        self.repair = RepairProposer()
        self.proposers = proposers if proposers is not None else [EnumerativeProposer(cfg.seed + len(self.records))]

    # --- state -----------------------------------------------------------
    def _resume(self) -> None:
        if not self.ledger.exists():
            return
        for line in self.ledger.read_text().splitlines():
            if line.strip():
                self._remember(json.loads(line))

    def _remember(self, rec: dict) -> None:
        self.records.append(rec)
        c = Conjecture.from_dict(rec["conjecture"])
        self.memory.seen.add(c.key)
        l2 = rec["levels"].get("L2", {})
        if l2.get("passed") and rec.get("duplicate_of") is None:
            self.memory.accepted.append(rec["conjecture"])
            self.accepted_forms.append((c, l5_replicate.normal_form(c, self.T, self.cfg.n_refute)))
        elif l2 and not l2.get("passed"):
            self.memory.refuted.append({"conj": rec["conjecture"], "reason": l2["reason"],
                                        "witnesses": l2.get("witnesses", []), "min_slack": l2.get("min_slack")})

    def _write(self, rec: dict) -> None:
        with self.ledger.open("a") as f:
            f.write(json.dumps(rec) + "\n")
        self._remember(rec)
        if rec["status"] in ("awaiting_expert_review", "rediscovery"):
            (self.out / "dossiers" / f"{rec['conjecture']['key']}.md").write_text(dossier(rec))

    def awaiting(self) -> list[dict]:
        return [r for r in self.records if r["status"] == "awaiting_expert_review"]

    # --- one candidate ---------------------------------------------------
    def climb(self, c: Conjecture, rnd: int) -> dict:
        cfg = self.cfg
        rec = {"conjecture": c.to_dict(), "round": rnd, "levels": {}, "status": "", "duplicate_of": None}
        L = rec["levels"]
        r2 = l2_refute.refute(c, self.T, cfg.n_refute, cfg.min_boundary, self.facts)
        L["L2"] = r2.to_dict()
        if r2.passed:
            g = l5_replicate.normal_form(c, self.T, cfg.n_refute)
            for a, ga in self.accepted_forms:
                if l5_replicate.equivalent_on_overlap(c, g, a, ga):
                    rec["duplicate_of"] = a.key
                    break
        if not r2.passed or rec["duplicate_of"]:
            rec["status"] = "rejected_L2"
            if rec["duplicate_of"]:
                L["L2"]["reason"] = f"duplicate of {rec['duplicate_of']} within this run"
            return rec
        r3 = self.lean_check(c)
        L["L3"] = r3.to_dict()
        if not r3.passed:
            rec["status"] = "rejected_L3"
            return rec
        r4 = l4_numerics.run(c, self.T, cfg.n_numeric)
        L["L4"] = r4.to_dict()
        if not r4.passed:
            rec["status"] = "rejected_L4"
            return rec
        r5 = l5_replicate.replicate(c, self.T, cfg.replicate_full, cfg.n_numeric, cfg.replicate_samples, cfg.seed)
        r5.catalogue_match = l5_replicate.compare_catalogue(c, self.T, cfg.n_refute, self.catalogue)
        L["L5"] = r5.to_dict()
        if not r5.passed:
            rec["status"] = "rejected_L5"
        elif r5.catalogue_match:
            rec["status"] = "rediscovery"
        else:
            rec["status"] = "awaiting_expert_review"
        return rec

    # --- the loop --------------------------------------------------------
    def run(self) -> str:
        cfg = self.cfg
        t0 = time.monotonic()
        start_round = 1 + max((r["round"] for r in self.records), default=0)
        stop = "max_rounds reached"
        for rnd in range(start_round, start_round + cfg.max_rounds):
            if len(self.awaiting()) >= cfg.target:
                stop = "target reached"
                break
            if (time.monotonic() - t0) / 60 > cfg.max_minutes:
                stop = "time limit reached"
                break
            n_rep = int(cfg.batch * cfg.repair_share)
            batch = self.repair.propose(self.memory, n_rep)
            for p in self.proposers:
                batch += p.propose(self.memory, max(1, (cfg.batch - len(batch)) // len(self.proposers)))
            seen = set()
            for c in batch:
                if c.key in seen or not self.memory.is_new(c):
                    continue
                seen.add(c.key)
                rec = self.climb(c, rnd)
                self._write(rec)
                if rec["status"] in ("awaiting_expert_review", "rediscovery"):
                    self.log(f"  round {rnd}: {rec['status']}: {c.text}")
            self.log(f"round {rnd}: {len(seen)} candidates, {len(self.awaiting())} awaiting review")
        else:
            stop = "max_rounds reached"
        if len(self.awaiting()) >= cfg.target:
            stop = "target reached"
        report = self.report(stop, time.monotonic() - t0)
        (self.out / "REPORT.md").write_text(report)
        return stop

    def report(self, stop: str, seconds: float) -> str:
        from collections import Counter

        cfg = self.cfg
        by_status = Counter(r["status"] for r in self.records)
        reasons = Counter()
        for r in self.records:
            lv = {"rejected_L2": "L2", "rejected_L3": "L3", "rejected_L4": "L4", "rejected_L5": "L5"}.get(r["status"])
            if lv:
                why = r["levels"][lv].get("reason") or r["levels"][lv].get("status") or "failed"
                reasons[f"{lv}: {why.split(' (')[0][:70]}"] += 1
        lines = [
            "# ladder run",
            "",
            f"Stopped: **{stop}** after {seconds / 60:.1f} min. Target: {cfg.target} candidates awaiting expert review.",
            "",
            "**Nothing in this report is a confirmed discovery.** \"Awaiting expert review\" means: passed L1-L5 and "
            "matched nothing in the local catalogue, which is small. Each still needs a literature search and an "
            "expert (L6).",
            "",
            "## Outcomes",
            "",
            "| status | candidates |",
            "| --- | --- |",
        ]
        lines += [f"| {s} | {by_status.get(s, 0)} |" for s in STATUS_ORDER]
        lines += [f"| **total** | {len(self.records)} |", "", "## Why candidates were rejected", "",
                  "| level: reason | count |", "| --- | --- |"]
        lines += [f"| {k} | {v} |" for k, v in reasons.most_common(15)]
        for title, status in (("Awaiting expert review (L6)", "awaiting_expert_review"),
                              ("Rediscoveries of catalogued results", "rediscovery")):
            rows = [r for r in self.records if r["status"] == status]
            lines += ["", f"## {title}", ""]
            if not rows:
                lines += ["None."]
                continue
            lines += ["| key | statement | Lean | equality set (n <= %s) | origin |" % f"{cfg.n_numeric:,}",
                      "| --- | --- | --- | --- | --- |"]
            for r in rows:
                c, L = r["conjecture"], r["levels"]
                lean = L["L3"]["status"] + (f" (n < {L['L3']['bound']})" if L["L3"]["status"] == "certified_bounded" else "")
                eq = L["L4"].get("boundary_class") or f"{L['L4']['n_boundary']:,} n, e.g. {L['L4']['boundary_sample'][:5]}"
                extra = f" = `{L['L5']['catalogue_match']['id']}`" if status == "rediscovery" else ""
                lines += [f"| [{c['key']}](dossiers/{c['key']}.md){extra} | `{c['text']}` | {lean} | {eq} | {c['origin']} |"]
        lines += ["", "## Settings", "", "```json", json.dumps(asdict(cfg), indent=2), "```", ""]
        return "\n".join(lines)
