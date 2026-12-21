"""Level 5: independent replication and comparison with known results.

* **Replication.** The statement is re-evaluated with :func:`functions.naive`
  (trial division, plain Python ints) instead of the numpy sieve, on every n in
  [n0, full_to] and on a random sample up to the L4 range drawn with a seed of
  its own. Any disagreement with L2/L4 fails the candidate.
* **Literature comparison.** The candidate is compared with each entry of
  ``catalogue.yaml``. A match means the two statements, rewritten as g >= 0,
  have proportional g on their common range: the same inequality up to
  rearrangement and positive scaling *on that range*. A match makes the candidate a
  rediscovery. No match does not make it novel (see the catalogue header).
* **Physical experiments** do not apply to statements of pure mathematics; the
  field is recorded so that no reader mistakes its absence for a pass.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path

import numpy as np
import yaml

from .conjecture import Conjecture, evaluate
from .functions import naive

CATALOGUE = Path(__file__).with_name("catalogue.yaml")


def load_catalogue(path: Path = CATALOGUE) -> list[dict]:
    entries = yaml.safe_load(path.read_text())
    for e in entries:
        if e.get("provenance") not in ("sourced", "assumed"):
            raise ValueError(f"catalogue entry {e.get('id')} needs provenance sourced or assumed")
        if not e.get("rationale"):
            raise ValueError(f"catalogue entry {e.get('id')} needs a rationale")
    return entries


def normal_form(c: Conjecture, T: dict, hi: int) -> np.ndarray:
    """g on 1..hi, where the claim is rewritten over the integers as g >= 0.

    ``a <= b`` gives g = b - a; ``a < b`` gives g = b - a - 1 (and symmetrically
    for >= and >), so strict and non-strict forms of one inequality coincide.
    ``==`` keeps g = a - b.
    """
    env = {k: v[1 : hi + 1] for k, v in T.items()}
    d = np.asarray(evaluate(c.lhs, env)) - np.asarray(evaluate(c.rhs, env))
    return np.asarray({"<=": -d, "<": -d - 1, ">=": d, ">": d - 1, "==": d}[c.op])


def equivalent_on_overlap(a: Conjecture, ga: np.ndarray, b: Conjecture, gb: np.ndarray) -> bool:
    """True if g_a = k * g_b for one constant k > 0 on the common range.

    That is the same statement up to rearrangement and positive scaling. It
    does not detect non-linear equivalences (squaring both sides) and only
    speaks for the range compared.
    """
    if (a.op == "==") != (b.op == "=="):
        return False
    lo = max(a.n0, b.n0) - 1
    x, y = ga[lo:].astype(object), gb[lo:].astype(object)
    nz = np.flatnonzero(y != 0)
    if nz.size == 0:
        return bool(np.all(x == 0))
    num, den = x[nz[0]], y[nz[0]]
    if a.op != "==" and num * den <= 0:
        return False
    return bool(np.all(x * den == y * num))


@dataclass
class ReplicationResult:
    passed: bool
    n_full: int
    n_sampled: int
    disagreements: list[int] = field(default_factory=list)
    catalogue_match: dict | None = None
    experiments: str = "not applicable: a statement about integers, checked by computation and proof"

    def to_dict(self) -> dict:
        return self.__dict__.copy()


def replicate(c: Conjecture, T: dict, full_to: int, sample_to: int, samples: int, seed: int) -> ReplicationResult:
    rng = np.random.default_rng(seed + 7919)
    full = range(c.n0, max(c.n0, full_to) + 1)
    hi = max(c.n0 + 1, sample_to)
    sample = sorted(set(int(x) for x in rng.integers(c.n0, hi + 1, size=samples)))
    bad = []
    for n in list(full) + sample:
        if not bool(c.holds(naive(n))):
            bad.append(n)
    return ReplicationResult(passed=not bad, n_full=len(full), n_sampled=len(sample), disagreements=bad[:10])


def compare_catalogue(c: Conjecture, T: dict, hi: int, catalogue: list[dict]) -> dict | None:
    gc = normal_form(c, T, hi)
    for e in catalogue:
        k = Conjecture(e["lhs"], e["op"], e["rhs"], int(e.get("n0", 1)), origin="catalogue")
        if equivalent_on_overlap(c, gc, k, normal_form(k, T, hi)):
            return {"id": e["id"], "statement": k.text, "provenance": e["provenance"], "rationale": e["rationale"]}
    return None
