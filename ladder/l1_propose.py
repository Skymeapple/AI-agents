"""Level 1: proposers write candidate conjectures. They never judge them.

Every proposer reads the shared :class:`Memory` -- what was accepted, what
was refuted and why -- and never re-proposes a statement already tried. The
skill this design follows measured memory as the single largest lever on a
conjecture loop (removing it cut distinct verified results by 91%).

* :class:`EnumerativeProposer` samples statements from a small grammar.
* :class:`RepairProposer` turns failures into new candidates: a statement
  refuted only at small n is re-proposed from past its last counterexample
  ("true for n >= n0"); a true but loose bound is tightened by its measured
  slack.
* :class:`LLMProposer` asks a language model, if one is configured. Its text
  is parsed by the same whitelisted grammar as everything else and is never
  executed.
"""

from __future__ import annotations

import json
import re
from dataclasses import dataclass, field

import numpy as np

from .conjecture import Conjecture, ParseError
from .functions import VOCAB

ATOMS = ("n", "tau", "sigma", "phi", "omega", "rad", "2**omega")


@dataclass
class Memory:
    seen: set[str] = field(default_factory=set)
    accepted: list[dict] = field(default_factory=list)  # conjecture dicts that passed L2
    refuted: list[dict] = field(default_factory=list)  # {"conj":..., "reason":..., "witnesses":..., "min_slack":...}
    repaired: set[str] = field(default_factory=set)

    def is_new(self, c: Conjecture) -> bool:
        return c.key not in self.seen


class EnumerativeProposer:
    name = "enumerative"

    def __init__(self, seed: int = 0):
        self.rng = np.random.default_rng(seed)

    def _term(self) -> str:
        r = self.rng
        k = int(r.integers(1, 3))
        atoms = [ATOMS[int(i)] for i in r.integers(0, len(ATOMS), size=k)]
        coef = int(r.choice([1, 1, 1, 2, 3, 4]))
        body = " * ".join(atoms)
        return body if coef == 1 else f"{coef} * {body}"

    def _side(self) -> str:
        r = self.rng
        s = self._term()
        u = r.random()
        if u < 0.25:
            s = f"{s} + {self._term()}"
        elif u < 0.4:
            s = f"{s} - {self._term()}"
        c = int(r.choice([0, 0, 1, 1, 2]))
        if c:
            s = f"{s} {'+' if r.random() < 0.5 else '-'} {c}"
        return s

    def propose(self, memory: Memory, k: int) -> list[Conjecture]:
        out: list[Conjecture] = []
        tries = 0
        while len(out) < k and tries < 50 * k:
            tries += 1
            c = Conjecture(self._side(), str(self.rng.choice(["<=", ">=", "<=", ">=", "<", ">"])),
                           self._side(), int(self.rng.choice([1, 1, 2, 2, 3])), origin=self.name)
            try:
                c.validate()
            except ParseError:
                continue
            if memory.is_new(c) and c.key not in {o.key for o in out}:
                out.append(c)
        return out


def shift_constant(expr: str, delta: int) -> str:
    """``expr + delta``, folding into a trailing integer constant if there is one."""
    m = re.fullmatch(r"(.*?)\s*([+-])\s*(\d+)", expr.strip())
    base, k = (m.group(1), int(m.group(3)) * (1 if m.group(2) == "+" else -1)) if m else (expr.strip(), 0)
    k += delta
    return base if k == 0 else f"{base} {'+' if k > 0 else '-'} {abs(k)}"


class RepairProposer:
    name = "repair"

    def __init__(self, max_shift: int = 200):
        self.max_shift = max_shift

    def propose(self, memory: Memory, k: int) -> list[Conjecture]:
        out: list[Conjecture] = []
        for r in reversed(memory.refuted):
            if len(out) >= k:
                break
            src = Conjecture.from_dict(r["conj"])
            if src.key in memory.repaired:
                continue
            new = None
            if r["reason"] == "counterexample" and r.get("witnesses"):
                last = max(r["witnesses"])
                # only when the failures look confined to small n; L2 then checks it
                if last < self.max_shift and len(r["witnesses"]) <= 6:
                    new = Conjecture(src.lhs, src.op, src.rhs, last + 1, origin=self.name, parent=src.key,
                                     rationale=f"refuted only at small n (last witness {last}); restated from n >= {last + 1}")
            elif r["reason"].startswith("not tight") and r.get("min_slack"):
                s = int(r["min_slack"])
                rhs = shift_constant(src.rhs, -s if src.op in ("<=", "<") else s)
                new = Conjecture(src.lhs, src.op, rhs, src.n0, origin=self.name, parent=src.key,
                                 rationale=f"true but loose by {s}; tightened by that slack")
            memory.repaired.add(src.key)
            if new is None:
                continue
            try:
                new.validate()
            except ParseError:
                continue
            if memory.is_new(new):
                out.append(new)
        return out


def build_prompt(memory: Memory, k: int) -> str:
    vocab = "\n".join(f"- {n}: {d}" for n, d in VOCAB.items())
    acc = "\n".join(f"- {a['text']}" for a in memory.accepted[-25:]) or "- (none yet)"
    ref = "\n".join(
        f"- {r['conj']['text']}  [{r['reason']}" + (f", e.g. n = {r['witnesses'][0]}" if r.get("witnesses") else "") + "]"
        for r in memory.refuted[-40:]
    ) or "- (none yet)"
    return f"""You propose conjectures about arithmetic functions of a positive integer n.

Functions available:
{vocab}

Grammar: integers, the names above, + - *, ** with a constant exponent 0..4,
and a constant base 2..10 raised to omega (e.g. 2**omega). No division.
Operators: <=, <, >=, >, ==. Each conjecture holds for all n >= n0.

Every conjecture will be checked exactly, then by the Lean 4 kernel, then to
n = 10^6. Aim for statements that are true, tight (the bound is attained at
infinitely many n) and not already listed below. Statements that hold for
arbitrary positive values of the symbols are rejected as trivial.

Already verified (do not repeat or merely rescale):
{acc}

Already refuted or rejected (learn from these):
{ref}

Reply with exactly {k} lines, each a JSON object:
{{"lhs": "...", "op": "<=", "rhs": "...", "n0": 1, "rationale": "one sentence"}}"""


def parse_reply(text: str, origin: str = "llm") -> list[Conjecture]:
    out = []
    for m in re.finditer(r"\{[^{}]*\}", text or ""):
        try:
            d = json.loads(m.group(0))
            c = Conjecture(str(d["lhs"]), str(d["op"]), str(d["rhs"]), int(d.get("n0", 1)), origin=origin,
                           rationale=str(d.get("rationale", ""))[:300])
            out.append(c.validate())
        except (ValueError, KeyError, TypeError, ParseError):
            continue
    return out


class LLMProposer:
    """``llm`` is any callable prompt -> text. See :func:`anthropic_llm`."""

    name = "llm"

    def __init__(self, llm):
        self.llm = llm
        self.api_errors = 0
        self.parse_failures = 0

    def propose(self, memory: Memory, k: int) -> list[Conjecture]:
        try:
            text = self.llm(build_prompt(memory, k))
        except Exception:  # counted apart from parse failures, as the skill requires
            self.api_errors += 1
            return []
        got = [c for c in parse_reply(text, self.name) if memory.is_new(c)]
        if not got:
            self.parse_failures += 1
        return got[:k]


def anthropic_llm(model: str = "claude-opus-5-5", max_tokens: int = 2000):
    """A prompt -> text callable backed by the Anthropic API (needs the ``llm`` extra)."""
    import anthropic

    client = anthropic.Anthropic()

    def call(prompt: str) -> str:
        msg = client.messages.create(model=model, max_tokens=max_tokens,
                                     messages=[{"role": "user", "content": prompt}])
        return "".join(b.text for b in msg.content if getattr(b, "type", "") == "text")

    return call
