"""Level 1: propose candidate claims.

Two proposers. The enumerative one is deterministic and offline: it walks the
claim language from the smallest statements up (simplest first). The Claude
proposer is optional and needs ``ANTHROPIC_API_KEY``.

Both read the run's memory -- what was already refuted, with witnesses, and
what was already accepted. The autonomous-conjecture-loop study measured that
removing this memory cut distinct verified results by 91%, because the
generator re-proposes refuted statements. Neither proposer judges whether its
own output is true or interesting; that is levels 2-5's job.
"""

from __future__ import annotations

import importlib.util
import itertools
import json
import os
import re
from dataclasses import dataclass, field
from typing import Iterator

from .domain import VOCAB_DOC, ClaimError, parse_claim

ATOMS = ["a", "b", "gcd(a,b)", "lcm(a,b)", "min(a,b)", "max(a,b)", "mod(a,b)", "mod(b,a)",
         "div(a,b)", "div(b,a)", "tsub(a,b)", "tsub(b,a)"]
HYPOTHESES = [None, "b >= 1", "a >= 1", "a * b >= 1"]


@dataclass
class Memory:
    refuted: list[tuple[str, dict]] = field(default_factory=list)   # text, witness
    accepted: list[str] = field(default_factory=list)
    seen: set[str] = field(default_factory=set)


@dataclass
class Proposal:
    text: str
    source: str
    rationale: str = ""


def _terms() -> list[str]:
    out = list(ATOMS) + ["1", "2"]
    for x, y in itertools.combinations_with_replacement(ATOMS, 2):
        out += [f"{x} + {y}", f"{x} * {y}"]
    return out


class EnumerativeProposer:
    """Every claim ``s OP t`` over a fixed term grammar, ordered by size."""

    name = "enumerative"

    def __init__(self, ops=("<=", "==")):
        from .domain import parse_relation, size
        terms = _terms()
        tsize = {t: size(parse_relation(f"{t} == 0").lhs) for t in terms}
        hsize = {None: 0, **{h: 3 if "*" not in h else 5 for h in HYPOTHESES if h}}
        cands = []
        for s, t in itertools.permutations(terms, 2):
            if s in ("1", "2") and t in ("1", "2"):
                continue                             # mentions no variable
            for op in ops:
                if op == "==" and s > t:
                    continue                         # equality is symmetric
                for h in HYPOTHESES:
                    text = f"{h} -> {s} {op} {t}" if h else f"{s} {op} {t}"
                    cands.append((tsize[s] + tsize[t] + hsize[h], text))
        cands.sort()
        self._cands = [t for _, t in cands]

    def propose(self, memory: Memory, budget: int) -> Iterator[Proposal]:
        n = 0
        for text in self._cands:
            if n >= budget:
                return
            if text in memory.seen:
                continue
            n += 1
            yield Proposal(text, self.name)


def build_prompt(memory: Memory, k: int) -> str:
    parts = [
        "You propose conjectures about natural numbers a and b. Each one is checked "
        "exactly: exhaustive search, adversarial search, then a Lean 4 proof attempt. "
        "False conjectures will be caught, so propose bold but plausible ones.",
        "LANGUAGE (nothing else is accepted):\n" + VOCAB_DOC +
        "\nForm: `LHS OP RHS` with OP one of <=, >=, ==, <, optionally preceded by one "
        "hypothesis `H ->` (e.g. `b >= 1 -> mod(a,b) < b`).",
        "WANTED: true for ALL a, b; tight (equality is attained) for inequalities; not "
        "provable by linear arithmetic alone (such claims are marked routine).",
    ]
    if memory.accepted:
        parts.append("ALREADY ACCEPTED (propose something different):\n" +
                     "\n".join("  " + t for t in memory.accepted[-15:]))
    if memory.refuted:
        lines = [f"  {t}   counterexample: {', '.join(f'{k}={v}' for k, v in w.items())}"
                 for t, w in memory.refuted[-20:]]
        parts.append("REFUTED - do not repeat:\n" + "\n".join(lines))
    parts.append(f'Reply with ONLY a JSON list of {k} objects: '
                 '[{"claim": "...", "rationale": "one sentence"}]')
    return "\n\n".join(parts)


def parse_reply(text: str) -> list[Proposal]:
    m = re.search(r"\[.*\]", text or "", re.S)
    if not m:
        return []
    try:
        items = json.loads(m.group(0))
    except json.JSONDecodeError:
        return []
    return [Proposal(str(d["claim"])[:240], "claude", str(d.get("rationale", ""))[:200])
            for d in items if isinstance(d, dict) and "claim" in d]


class ClaudeProposer:
    """Asks Claude for conjectures. Optional; the system runs without it."""

    name = "claude"

    def __init__(self, model: str | None = None, per_call: int = 8):
        self.model = model or os.environ.get("THEORYFORGE_MODEL") or \
            os.environ.get("AUTOSCOUT_MODEL", "claude-opus-5")
        self.per_call = per_call
        self.api_errors = 0

    @staticmethod
    def available() -> bool:
        has_key = os.environ.get("ANTHROPIC_API_KEY") or os.environ.get("ANTHROPIC_AUTH_TOKEN")
        return bool(has_key) and importlib.util.find_spec("anthropic") is not None

    def propose(self, memory: Memory, budget: int) -> Iterator[Proposal]:
        import anthropic
        client = anthropic.Anthropic()
        n = 0
        while n < budget:
            try:
                msg = client.messages.create(
                    model=self.model, max_tokens=2000,
                    messages=[{"role": "user", "content": build_prompt(memory, self.per_call)}])
            except (anthropic.APIStatusError, anthropic.APIConnectionError):
                # Counted apart from bad proposals: conflating the two corrupts ablations.
                self.api_errors += 1
                if self.api_errors >= 3:
                    return
                continue
            text = "".join(getattr(b, "text", "") for b in msg.content)
            props = parse_reply(text)
            if not props:
                return
            for p in props:
                if n >= budget:
                    return
                n += 1
                yield p
