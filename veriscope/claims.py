"""What is claimed, on what assumptions, and how strong the evidence is.

A grade is always computed by :mod:`veriscope.check`; the registry has no field
for one.
"""

from __future__ import annotations

import enum
from dataclasses import dataclass
from pathlib import Path

import yaml

from sciscout.provenance import Grade as SourceGrade
from sciscout.provenance import Provenance

HERE = Path(__file__).parent
REGISTRY = HERE / "registry.yaml"
DOMAIN_MAP = HERE / "domain_map.yaml"


class Grade(enum.Enum):
    """Evidence for a claim, weakest first."""

    REFUTED = "refuted"      # a counterexample was found
    FAILED = "failed"        # the check ran and did not accept; not a refutation
    NOT_RUN = "not_run"      # no verdict this time; never a pass
    ASSUMED = "assumed"      # a modelling choice, with a rationale
    EMPIRICAL = "empirical"  # rests on data or a named source
    TESTED = "tested"        # agrees on sampled inputs
    BOUNDED = "bounded"      # kernel-checked, for one concrete instance only
    PROVED = "proved"        # kernel-checked, for every input

    @property
    def rank(self) -> int:
        return list(Grade).index(self)

    @property
    def passed(self) -> bool:
        return self.rank >= Grade.TESTED.rank


def weakest(grades) -> Grade:
    """A chain of evidence is as strong as its weakest link; an empty one proves nothing."""
    return min(grades, key=lambda g: g.rank, default=Grade.NOT_RUN)


@dataclass(frozen=True)
class Assumption:
    text: str
    provenance: Provenance

    @property
    def grade(self) -> Grade:
        return Grade.ASSUMED if self.provenance.grade is SourceGrade.ASSUMED else Grade.EMPIRICAL


@dataclass(frozen=True)
class Claim:
    theorem: str
    says: str
    assumes: dict[str, str]  # hypothesis name in Lean -> assumption id
    example: str = ""  # the theorem applied to a case that meets every hypothesis


@dataclass(frozen=True)
class Mutant:
    """A deliberate fault in the model. ``witness`` is a Lean proposition, true of the
    faulty model, showing that the fault really breaks ``breaks``."""

    why: str
    replace: str
    by: str
    breaks: str
    witness: str


@dataclass(frozen=True)
class Scenario:
    id: str
    name: str
    domain: str
    namespace: str
    requirement: str
    claims: tuple[Claim, ...]
    assumptions: dict[str, Assumption]
    not_proved: tuple[str, ...]
    mutants: tuple[Mutant, ...]

    @property
    def path(self) -> Path:
        return HERE / "scenarios" / self.id


@dataclass(frozen=True)
class Registry:
    lean: str
    scenarios: tuple[Scenario, ...]
    projects: tuple[dict, ...]  # merged projects, checked by their own commands


def _scenario(d: dict) -> Scenario:
    assumptions = {
        k: Assumption(a["text"], Provenance(SourceGrade(a.get("grade", "assumed")), a["because"],
                                            a.get("reference")))
        for k, a in d["assumptions"].items()}
    claims = tuple(Claim(c["theorem"], c["says"], c.get("assumes", {}), c.get("example", "")) for c in d["claims"])
    unknown = {a for c in claims for a in c.assumes.values()} - assumptions.keys()
    if unknown:
        raise ValueError(f"{d['id']}: claims cite unregistered assumptions {sorted(unknown)}")
    bare = [c.theorem for c in claims if c.assumes and not c.example]
    if bare:
        raise ValueError(f"{d['id']}: no example showing the hypotheses can hold: {bare}")
    if not d["mutants"]:
        raise ValueError(f"{d['id']}: needs at least one negative control")
    return Scenario(d["id"], d["name"], d["domain"], d["namespace"], d["requirement"], claims,
                    assumptions, tuple(d["not_proved"]), tuple(Mutant(**m) for m in d["mutants"]))


def load(path: Path = REGISTRY) -> Registry:
    data = yaml.safe_load(path.read_text(encoding="utf-8"))
    return Registry(data["lean"], tuple(map(_scenario, data["scenarios"])), tuple(data["projects"]))


def load_domains(path: Path = DOMAIN_MAP) -> list[dict]:
    """The domain map. Every cited result must name its source (``Provenance`` enforces it)."""
    domains = yaml.safe_load(path.read_text(encoding="utf-8"))
    for d in domains:
        for r in d["results"]:
            Provenance(SourceGrade.SOURCED, r["claim"], r["reference"])
    return domains
