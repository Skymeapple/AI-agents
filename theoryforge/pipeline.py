"""Run proposals up the ladder, cheapest level first.

Each level runs only on claims that passed the one below, so the expensive
checks (Lean, the large benchmark) see a small fraction of proposals. Two
exceptions keep evidence that is useful even when the ladder stops:

* a claim Lean could not prove (``bounded`` / ``unproved``) still gets the
  level-4 benchmark, because for an open conjecture that is the best evidence
  there is -- but its level stays 2;
* level-3 ``routine`` and ``consequence`` claims stop: they are true, but
  already in Lean's library or implied by facts already established.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path

from . import benchmark, confirm, formal, refute, replicate
from .domain import parse_claim
from .ladder import Evidence, Ledger, LEVELS
from .propose import Memory, Proposal


@dataclass
class RunOptions:
    budget: int = 2000
    refute: refute.RefutePolicy = field(default_factory=refute.RefutePolicy)
    lean: formal.LeanPolicy = field(default_factory=formal.LeanPolicy)
    bench: benchmark.BenchPolicy = field(default_factory=benchmark.BenchPolicy)
    max_formal: int = 40           # cap on Lean attempts per run (each can take minutes)


def memory_from(ledger: Ledger) -> tuple[Memory, set]:
    mem, profiles = Memory(), set()
    for r in ledger.records.values():
        mem.seen.add(r.text)
        ev2 = r.get(2)
        if ev2 and ev2.outcome == "refuted":
            mem.refuted.append((r.text, ev2.detail.get("witness", {})))
        if ev2 and ev2.passed:
            mem.accepted.append(r.text)
            if "profile" in ev2.detail:
                profiles.add(tuple(ev2.detail["profile"]))
    return mem, profiles


def background(ledger: Ledger) -> list:
    """True statements already established: the registry, then claims Lean
    proved earlier (smallest first). Used by level 3's consequence check."""
    import yaml
    facts = [parse_claim(e["claim"]) for e in yaml.safe_load(replicate.KNOWN_PATH.read_text())]
    proved = [parse_claim(r.text) for r in ledger.records.values()
              if r.get(3) and r.get(3).outcome in ("routine", "consequence", "proved")]
    return facts + sorted(proved, key=lambda c: c.size())


def climb(rec, opts: RunOptions, profiles: set, formal_budget: list[int],
          facts: list | None = None) -> None:
    """Take one ledger record as far up levels 2-5 as it goes."""
    v = refute.check(rec.text, opts.refute, profiles)
    d2 = dict(v.detail, reason=v.reason)
    if v.witness:
        d2["witness"] = v.witness
    if v.passed:
        d2["profile"] = list(v.profile)
        profiles.add(v.profile)
    rec.add(Evidence(2, v.passed, v.outcome, d2))
    if not v.passed:
        return

    claim = parse_claim(rec.text)
    if formal_budget[0] <= 0:
        rec.add(Evidence(3, False, "deferred", {"reason": "formal budget for this run spent"}))
        return
    formal_budget[0] -= 1
    f = formal.prove(claim, opts.lean, facts or [])
    if facts is not None and f.outcome in ("routine", "consequence", "proved"):
        facts.append(claim)
    d3 = dict(f.detail, tactic=f.tactic)
    if f.lean_source:
        d3["lean_source"] = f.lean_source
    rec.add(Evidence(3, f.passed, f.outcome, d3))
    if f.outcome in ("routine", "consequence", "unavailable"):
        return

    ok, outcome, d4 = benchmark.run(claim, opts.bench, proved=f.passed)
    rec.add(Evidence(4, ok, outcome, d4))
    if not (ok and f.passed):
        return

    ok, outcome, d5 = replicate.run(claim, opts.refute.box)
    rec.add(Evidence(5, ok, outcome, d5))


def run(proposer, ledger_path: Path, opts: RunOptions = RunOptions(), log=print) -> Ledger:
    ledger = Ledger(ledger_path)
    mem, profiles = memory_from(ledger)
    formal_budget = [opts.max_formal]
    facts = background(ledger)
    for prop in proposer.propose(mem, opts.budget):
        if prop.text in mem.seen:
            continue
        rec = ledger.new(prop.text, prop.source, prop.rationale)
        rec.add(Evidence(1, True, "proposed", {}))
        mem.seen.add(prop.text)
        climb(rec, opts, profiles, formal_budget, facts)
        ev2 = rec.get(2)
        if ev2.outcome == "refuted":
            mem.refuted.append((rec.text, ev2.detail.get("witness", {})))
        elif ev2.passed:
            mem.accepted.append(rec.text)
        if rec.level >= 2 or (rec.get(3) and rec.get(3).outcome in ("bounded", "unproved")):
            log(f"  {rec.id}  L{rec.level}  {rec.status:<28} {rec.text}")
    ledger.save()
    return ledger


def check_one(text: str, ledger_path: Path, opts: RunOptions = RunOptions()):
    """Put a single claim (e.g. a person's conjecture) through the ladder."""
    return run(_Single(text), ledger_path, opts, log=lambda *_: None).by_text(text)


class _Single:
    def __init__(self, text: str):
        self.text = text

    def propose(self, memory: Memory, budget: int):
        yield Proposal(self.text, "manual")


def summary(ledger: Ledger) -> str:
    recs = list(ledger.records.values())
    lines = ["# theoryforge ledger", "", f"{len(recs)} claims proposed.", "",
             "| Level | Meaning | Claims whose highest level is this |", "|---|---|---|"]
    for lvl in range(0, 7):
        meaning = LEVELS.get(lvl, "not even proposed (invalid)") if lvl else "-"
        n = sum(r.level == lvl for r in recs)
        if lvl:
            lines.append(f"| {lvl} | {meaning} | {n} |")
    outcomes: dict[str, int] = {}
    for r in recs:
        outcomes[r.status] = outcomes.get(r.status, 0) + 1
    lines += ["", "Where claims stopped:", ""]
    lines += [f"- {k}: {v}" for k, v in sorted(outcomes.items(), key=lambda kv: -kv[1])]
    open_conj = [r for r in recs if r.get(3) and r.get(3).outcome in ("bounded", "unproved")
                 and r.get(4) and r.get(4).passed]
    if open_conj:
        lines += ["", "## Open conjectures (survived search and benchmark; Lean found no proof)", ""]
        lines += [f"- {r.id} `{r.text}` ({r.get(3).outcome})" for r in open_conj]
    top = [r for r in recs if r.level >= 5]
    lines += ["", "## Level 5 and above: for human review", ""]
    lines += [confirm.dossier(r) for r in top] or ["None."]
    return "\n".join(lines)
