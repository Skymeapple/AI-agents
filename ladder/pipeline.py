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
    mathlib_timeout: float = 1800.0  # L3: seconds for one round's batch of Mathlib proofs
    n_numeric: int = 10**6  # L4 range
    replicate_full: int = 2000  # L5: consecutive n replicated
    replicate_samples: int = 300  # L5: random n replicated, up to n_numeric
    batch: int = 40  # candidates per round
    repair_share: float = 0.3  # share of the batch given to the repair proposer
    target: int = 11  # stop once this many await expert review ("more than 10")
    max_rounds: int = 200
    max_minutes: float = 60.0
    seed: int = 0


STATUS_ORDER = ["rejected_L2", "rejected_L3", "rejected_L4", "rejected_L5", "rediscovery", "proved_from_known",
                "derived_from_known", "awaiting_expert_review"]
# statuses that get a dossier
DOSSIER = ("awaiting_expert_review", "rediscovery", "proved_from_known")


class Ladder:
    def __init__(self, out: Path, cfg: Config, proposers: list | None = None,
                 lean_check: Callable | None = None, log: Callable[[str], None] = print,
                 mathlib_prove: Callable | None = None):
        self.out = Path(out)
        self.out.mkdir(parents=True, exist_ok=True)
        (self.out / "dossiers").mkdir(exist_ok=True)
        self.cfg = cfg
        self.log = log
        self.lean_check = lean_check or (lambda c: l3_lean.check(c, cfg.lean_bound, cfg.lean_timeout))
        # cands -> MathlibBatch | None (None: Mathlib not set up)
        self.mathlib_prove = mathlib_prove or (lambda cands: l3_lean.mathlib_prove(cands, cfg.mathlib_timeout))
        self.T = tables(max(cfg.n_numeric, cfg.n_refute, cfg.replicate_full))
        self.catalogue = l5_replicate.load_catalogue()
        self.facts = [Conjecture(e["lhs"], e["op"], str(e["rhs"]), int(e.get("n0", 1)), origin="catalogue")
                      for e in self.catalogue]
        self.memory = Memory()
        self.records: list[dict] = []
        self.accepted_forms: list[tuple[Conjecture, np.ndarray]] = []
        self._form_keys: set[str] = set()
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
            self._add_form(c)
        elif l2 and not l2.get("passed"):
            self.memory.refuted.append({"conj": rec["conjecture"], "reason": l2["reason"],
                                        "witnesses": l2.get("witnesses", []), "min_slack": l2.get("min_slack")})

    def _add_form(self, c: Conjecture, g: np.ndarray | None = None) -> None:
        if c.key not in self._form_keys:
            self._form_keys.add(c.key)
            self.accepted_forms.append((c, g if g is not None else l5_replicate.normal_form(c, self.T, self.cfg.n_refute)))

    def _write(self, rec: dict) -> None:
        with self.ledger.open("a") as f:
            f.write(json.dumps(rec) + "\n")
        self._remember(rec)
        if rec["status"] in DOSSIER:
            (self.out / "dossiers" / f"{rec['conjecture']['key']}.md").write_text(dossier(rec))

    def awaiting(self) -> list[dict]:
        return [r for r in self.records if r["status"] == "awaiting_expert_review"]

    # --- candidates ------------------------------------------------------
    def _l2(self, c: Conjecture, rnd: int) -> dict:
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
            else:
                self._add_form(c, g)  # so a later candidate in the same batch is compared with it
        if not r2.passed or rec["duplicate_of"]:
            rec["status"] = "rejected_L2"
            if rec["duplicate_of"]:
                L["L2"]["reason"] = f"duplicate of {rec['duplicate_of']} within this run"
        return rec

    def _rest(self, c: Conjecture, rec: dict, ml) -> dict:
        """L3 (given this candidate's Mathlib outcome) through L5, and the final status."""
        cfg = self.cfg
        L = rec["levels"]
        derived = bool(L["L2"].get("follows_from_facts"))
        proved = bool(ml is not None and ml.proved.get(c.key))
        mathlib = ("unavailable" if ml is None else "proved" if proved else "not proved")
        if proved:
            L["L3"] = {"status": "proved_general", "prover": "Lean 4 + Mathlib, from the fact library"
                       + {"split": " with a prime-power case split",
                          "hand": ", by a hand-written proof"}.get(ml.strategy.get(c.key), ""),
                       "passed": True, "general": True, "bound": 0, "mathlib": mathlib,
                       "seconds": ml.seconds / max(1, len(ml.proved)), "lean_source": ml.sources[c.key]}
        elif derived:
            # not a discovery whatever the later levels say; spend no more on it
            L["L3"] = {"status": "not_attempted", "passed": False, "mathlib": mathlib}
            rec["status"] = "derived_from_known"
            return rec
        else:
            r3 = self.lean_check(c)
            L["L3"] = {**r3.to_dict(), "mathlib": mathlib}
            if not r3.passed:
                rec["status"] = "rejected_L3"
                return rec
        r4 = l4_numerics.run(c, self.T, cfg.n_numeric)
        L["L4"] = r4.to_dict()
        if not r4.passed:
            rec["status"] = "rejected_L4"  # after a Lean proof this would mean a bug: the ledger keeps both
            return rec
        r5 = l5_replicate.replicate(c, self.T, cfg.replicate_full, cfg.n_numeric, cfg.replicate_samples, cfg.seed)
        r5.catalogue_match = l5_replicate.compare_catalogue(c, self.T, cfg.n_refute, self.catalogue)
        L["L5"] = r5.to_dict()
        if not r5.passed:
            rec["status"] = "rejected_L5"
        elif r5.catalogue_match:
            rec["status"] = "rediscovery"
        elif proved:
            rec["status"] = "proved_from_known"
        else:
            rec["status"] = "awaiting_expert_review"
        return rec

    def climb_batch(self, cands: list[Conjecture], rnd: int) -> list[dict]:
        recs = [self._l2(c, rnd) for c in cands]
        live = [c for c, r in zip(cands, recs) if not r["status"]]
        ml = self.mathlib_prove(live) if live else None
        for c, r in zip(cands, recs):
            if not r["status"]:
                self._rest(c, r, ml)
        return recs

    def climb(self, c: Conjecture, rnd: int) -> dict:
        return self.climb_batch([c], rnd)[0]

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
            seen: dict[str, Conjecture] = {}
            for c in batch:
                if c.key not in seen and self.memory.is_new(c):
                    seen[c.key] = c
            for rec in self.climb_batch(list(seen.values()), rnd):
                self._write(rec)
                if rec["status"] in DOSSIER:
                    self.log(f"  round {rnd}: {rec['status']}: {rec['conjecture']['text']}")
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
                if why.startswith("duplicate of"):
                    why = "duplicate of an earlier candidate in this run"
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
            "\"Proved from known\" means Lean 4 with Mathlib proved the statement for every n >= n0 from the fact "
            "library in ladder/lean: a theorem, and by construction not a discovery. \"Derived from known\" means "
            "the statement holds at every random point satisfying the catalogued facts but was not proved.",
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
                              ("Proved for every n in Lean 4 + Mathlib, from the fact library", "proved_from_known"),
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
                lean = {"proved_general": "proved for all n", "certified_bounded": f"n < {L['L3'].get('bound')}"}.get(
                    L["L3"]["status"], L["L3"]["status"])
                eq = L["L4"].get("boundary_class") or f"{L['L4']['n_boundary']:,} n, e.g. {L['L4']['boundary_sample'][:5]}"
                extra = f" = `{L['L5']['catalogue_match']['id']}`" if status == "rediscovery" else ""
                lines += [f"| [{c['key']}](dossiers/{c['key']}.md){extra} | `{c['text']}` | {lean} | {eq} | {c['origin']} |"]
        lines += ["", "## Settings", "", "```json", json.dumps(asdict(cfg), indent=2), "```", ""]
        return "\n".join(lines)
