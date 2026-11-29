"""The data model shared by both directions.

Two layers:

* ``LeanDoc`` is what Lean told us about a source file: declarations, tactic
  steps with the goals before and after each, the constants a step refers to,
  and compiler messages.  Nothing in it is inferred by Python.
* ``Paper`` is a flat list of ``Block``s (title, prose, statement, proof step,
  ...).  A block that corresponds to Lean code carries the character ranges it
  is linked to, which is what makes the line-by-line view possible in both
  directions.

Every block carries a ``provenance`` saying how its text is known, in the same
spirit as the rest of this repository:

    lean    copied from Lean's own output (formulas, code)
    rule    wording produced by a fixed template around Lean's output
    llm     wording or code produced by a language model
    author  text a person wrote in the paper

and a ``status``: ``verified``, ``failed`` or ``unchecked``.  Only Lean can
make a block ``verified``.
"""

from __future__ import annotations

from dataclasses import asdict, dataclass, field
from typing import Any

VERIFIED = "verified"
FAILED = "failed"
UNCHECKED = "unchecked"


@dataclass
class Hyp:
    name: str
    type: str
    is_prop: bool = False
    value: str | None = None
    binder: str = "default"  # implicit | strictImplicit | instImplicit | default


@dataclass
class Goal:
    hyps: list[Hyp]
    target: str
    tag: str = ""


@dataclass
class Ref:
    """A constant mentioned in the source, with its type as Lean prints it."""

    name: str
    type: str
    start: int
    stop: int


@dataclass
class Step:
    """One tactic step.  Offsets are character offsets into the source."""

    id: str
    kind: str
    text: str
    start: int
    stop: int
    head: tuple[int, int]
    segs: list[tuple[int, int]]
    depth: int
    parent: str | None
    before: list[Goal]
    after: list[Goal]
    rules: list[dict[str, Any]] = field(default_factory=list)
    refs: list[Ref] = field(default_factory=list)
    children: list[str] = field(default_factory=list)
    messages: list[dict[str, Any]] = field(default_factory=list)


@dataclass
class Decl:
    id: str
    name: str
    kind: str  # theorem | def | axiom | inductive | opaque | example
    is_prop: bool
    signature: str
    type: str
    doc: str | None
    axioms: list[str]
    start: int
    stop: int
    code_start: int  # after the doc comment
    body_start: int  # where the proof / definition body begins
    binders: list[Hyp]
    conclusion: str
    steps: list[Step] = field(default_factory=list)
    refs: list[Ref] = field(default_factory=list)
    messages: list[dict[str, Any]] = field(default_factory=list)

    @property
    def uses_sorry(self) -> bool:
        return "sorryAx" in self.axioms

    @property
    def has_error(self) -> bool:
        return any(m["severity"] == "error" for m in self.messages)


@dataclass
class LeanDoc:
    source: str
    decls: list[Decl]
    messages: list[dict[str, Any]]
    title: str | None = None
    intro: str | None = None
    intro_span: tuple[int, int] | None = None
    version: str = ""

    @property
    def ok(self) -> bool:
        return not any(m["severity"] == "error" for m in self.messages)

    def step(self, step_id: str) -> Step | None:
        for d in self.decls:
            for s in d.steps:
                if s.id == step_id:
                    return s
        return None


@dataclass
class Block:
    id: str
    kind: str  # title | prose | decl | statement | code | proof | step | qed
    text: str
    depth: int = 0
    segs: list[tuple[int, int]] = field(default_factory=list)
    step: str | None = None
    decl: str | None = None
    label: str | None = None  # "Theorem", "Definition", ... for kind == decl
    name: str | None = None
    status: str = UNCHECKED
    notes: list[str] = field(default_factory=list)
    provenance: str = "rule"
    paper_line: int | None = None


@dataclass
class Paper:
    blocks: list[Block]
    lean: str = ""

    def by_id(self) -> dict[str, Block]:
        return {b.id: b for b in self.blocks}


def to_json(obj: Any) -> Any:
    """Dataclasses to plain JSON-ready structures."""
    return asdict(obj)
