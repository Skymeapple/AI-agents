"""Check a paper against Lean: the code, and each inference the prose claims.

Two questions are answered for every checkable line of the paper.

**Code verification.**  Did Lean accept the code this line is linked to?  A
step with a Lean error is ``failed``; a ``sorry`` is ``unchecked``; a
declaration is ``verified`` only if it compiled and does not depend on
``sorryAx``.  The axioms a theorem depends on are listed on its statement.

**Inference verification.**  Does the sentence say what Lean did?  Every
formula in the sentence is read back into Lean syntax and must be one that
Lean reports at the linked step: a goal before or after it, a hypothesis in
scope, or a term in the tactic itself.  Every lemma or tactic the sentence
names must appear in the step.  A formula that is not literally in Lean's
state gets a second chance: Lean is asked to prove it equivalent to the goal
it stands for, in the step's own context.  Reworded but correct formulas
pass; wrong ones fail, with Lean's actual state quoted.

Both come from the same Lean run: the goal states used to check the prose are
produced by the run that checks the code.  The equivalence checks are batched
into one further run, made only when some formula did not match literally.
"""

from __future__ import annotations

import re
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass

from .exprfmt import canonical, from_latex
from .ir import FAILED, UNCHECKED, VERIFIED, Block, Decl, Goal, LeanDoc, Paper, Step
from .verbalize import initial_goal

_FORMULA = re.compile(r"\$([^$]+)\$")
_CODE = re.compile(r"``\s?(.+?)\s?``|`([^`]+)`")
_SAFE_NAME = re.compile(r"[^\W\d][\w'₀-₉]*")
EQUIV_TACTIC = "first | exact Iff.rfl | omega | simp | decide"
CHECKABLE = ("statement", "step", "code", "qed")


@dataclass
class Pending:
    block: Block
    formula: str
    lean: str
    candidates: list[tuple[Goal, str]]


def _norm(s: str) -> str:
    return " ".join(s.split())


def _known(goals: list[Goal]) -> tuple[set[str], dict[str, set[str]]]:
    exprs: set[str] = set()
    types: dict[str, set[str]] = {}
    for g in goals:
        exprs.add(canonical(g.target))
        for h in g.hyps:
            exprs.add(canonical(h.name))
            exprs.add(canonical(h.type))
            exprs.add(canonical(f"{h.name} : {h.type}"))
            if h.value:
                exprs.add(canonical(h.value))
            types.setdefault(h.name, set()).add(canonical(h.type))
    return exprs, types


def _formula_ok(lean: str, exprs: set[str], types: dict[str, set[str]], texts: list[str]) -> bool:
    m = re.fullmatch(r"\{([^{}]+)\}|⦃([^⦃⦄]+)⦄|\[([^\[\]]+)\]", lean.strip())
    if m:  # an implicit or instance argument: check what is inside the brackets
        lean = next(g for g in m.groups() if g is not None)
    c = canonical(lean)
    if c in exprs:
        return True
    if " : " in lean:
        names, ty = lean.rsplit(" : ", 1)
        want = canonical(ty)
        if names.split() and all(want in types.get(n, ()) for n in names.split()):
            return True
    return any(c and c in canonical(t) for t in texts)


def _decl_status(d: Decl) -> tuple[str, list[str]]:
    errors = [m["text"] for m in d.messages if m["severity"] == "error"]
    if errors:
        return FAILED, ["Lean: " + errors[0]]
    if d.uses_sorry:
        return UNCHECKED, ["The proof depends on `sorry`."]
    axioms = [a for a in d.axioms]
    note = "Lean accepted this. " + ("Axioms used: " + ", ".join(axioms) + "." if axioms
                                      else "No axioms used.")
    return VERIFIED, [note]


def _statement_status(d: Decl) -> tuple[str, list[str]]:
    """Failed if Lean rejects the statement itself; verified only if it is also proved."""
    errors = [m["text"] for m in d.messages
              if m["severity"] == "error" and d.code_start <= m["start"] < d.body_start
              and not m["text"].startswith("unsolved goals")]
    if errors:
        return FAILED, ["Lean: " + errors[0]]
    status, notes = _decl_status(d)
    if status == VERIFIED:
        return status, notes
    # Well-formed but not established.  Showing it as verified would let a
    # skimming reader take an unproved theorem for a proved one.
    why = "its proof depends on `sorry`" if status == UNCHECKED else "its proof has errors"
    return UNCHECKED, [f"Lean accepted this as a well-formed statement, but it is not proved: {why}."]


def verify(paper: Paper, doc: LeanDoc, run=None) -> dict:
    """Set ``status`` and ``notes`` on every block; return a summary.

    ``run`` is the Lean runner; without it, formulas that do not literally
    match Lean's state are reported as failed instead of being tested for
    equivalence.
    """
    decls = {d.id: d for d in doc.decls}
    steps = {s.id: s for d in doc.decls for s in d.steps}
    pending: list[Pending] = []

    for b in paper.blocks:
        extra = list(b.notes)
        b.notes = []
        d = decls.get(b.decl or "")
        if b.kind not in CHECKABLE:
            b.status = ""
            b.notes = extra
            continue
        if d is None and b.kind == "code" and (b.id == "pre" or b.label == "glue"):
            bad = [m["text"] for m in doc.messages if m["severity"] == "error"
                   and any(a <= m["start"] <= z for a, z in b.segs)]
            b.status = FAILED if bad else VERIFIED
            b.notes = extra + (["Lean: " + bad[0]] if bad else ["Lean accepted these lines."])
            continue
        if d is None:
            b.status = UNCHECKED
            b.notes = extra or ["No Lean code is linked to this line."]
            continue
        if b.kind in ("code", "qed"):
            b.status, b.notes = _decl_status(d)
            b.notes = extra + b.notes
            continue
        if b.kind == "statement":
            b.status, b.notes = _statement_status(d)
            hyps, concl = initial_goal(d)
            goal = Goal(list(hyps), concl)
            wide = Goal(list(d.binders), d.conclusion)
            exprs, types = _known([goal, wide])
            exprs.add(canonical(d.type))
            _claims(b, exprs, types, [], [(goal, concl)], pending, cite=None)
            b.notes = extra + b.notes
            continue
        s = steps.get(b.step or "")
        if s is None:
            if b.id.endswith(".term"):
                b.status, b.notes = _decl_status(d)
                b.notes = extra + b.notes
            else:
                b.status = UNCHECKED
                stopped = d.has_error
                b.notes = extra or ["Lean did not reach this step: an earlier step failed." if stopped
                                    else "No Lean step is linked to this sentence."]
            continue
        errors = [m["text"] for m in s.messages if m["severity"] == "error"]
        if errors:
            b.status, b.notes = FAILED, extra + ["Lean: " + errors[0]]
            continue
        if re.match(r"sorry\b", s.text):
            b.status, b.notes = UNCHECKED, extra + ["This step is `sorry`: it is assumed, not proved."]
            continue
        parent = steps.get(s.parent or "")
        goals = s.before + s.after + [g for r in s.rules for g in r["before"] + r["after"]]
        if parent is not None:
            goals = goals + parent.before
        exprs, types = _known(goals)
        rest = len(s.before) - 1
        new = s.after[:max(len(s.after) - rest, 0)] if s.before else []
        candidates = [(g, g.target) for g in new]
        if s.before:
            candidates.append((s.before[0], s.before[0].target))
            for g in new:
                seen = {(h.name, h.type) for h in s.before[0].hyps}
                candidates += [(g, h.type) for h in g.hyps if h.is_prop and (h.name, h.type) not in seen]
        b.status, b.notes = VERIFIED, []
        # The step's whole source, including nested `by` blocks inside its
        # arguments, which `s.text` (the step's own head) leaves out.
        whole = _norm(doc.source[s.start:s.stop])
        _claims(b, exprs, types, [s.text, whole], candidates, pending, cite=s, whole=whole)
        b.notes = extra + b.notes

    if pending:
        _equivalences(pending, doc, run)

    for b in paper.blocks:
        if b.kind in CHECKABLE and b.status == VERIFIED and not b.notes:
            b.notes = ["Lean accepted this step and the sentence matches Lean's goal state."]
    return summary(paper, doc)


def _claims(b: Block, exprs, types, texts, candidates, pending, cite: Step | None,
            whole: str = "") -> None:
    for formula in _FORMULA.findall(b.text):
        lean = from_latex(formula)
        if _formula_ok(lean, exprs, types, texts):
            continue
        pending.append(Pending(b, formula, lean, candidates))
    if cite is None:
        return
    names = {h.name for g in cite.before + cite.after for h in g.hyps}
    names |= {r.name for r in cite.refs} | {r.name.split(".")[-1] for r in cite.refs}
    text = _norm(cite.text)
    for a, c in _CODE.findall(b.text):
        quoted = _norm(a or c)
        if quoted in text or quoted in whole or quoted in names or quoted == "sorry":
            continue
        b.status = FAILED
        b.notes.append(f"The sentence cites `{quoted}`, but the Lean step is `{text}`.")


def _binders(goal: Goal) -> str | None:
    parts = []
    for h in goal.hyps:
        if not _SAFE_NAME.fullmatch(h.name) or "✝" in h.type:
            return None
        parts.append(f"({h.name} : {h.type})")
    return " ".join(parts)


def _equivalences(pending: list[Pending], doc: LeanDoc, run) -> None:
    """Ask Lean whether each unmatched formula is equivalent to a goal it could stand for."""
    lines: list[str] = []
    owner: dict[int, int] = {}
    prefix = doc.source.rstrip("\n") + "\n\n"
    base = prefix.count("\n") + 1
    if run is not None:
        for i, p in enumerate(pending):
            for goal, actual in p.candidates:
                binders = _binders(goal)
                if binders is None or "✝" in actual or "\n" in p.lean:
                    continue
                owner[base + len(lines)] = i
                lines.append(f"example {binders} : ({p.lean}) ↔ ({actual}) := by {EQUIV_TACTIC}")
    proved: set[int] = set()
    if lines:
        try:
            data = run(prefix + "\n".join(lines) + "\n")
            bad = {m["start"][0] for m in data.get("messages", []) if m["severity"] == "error"}
            proved = {i for line, i in owner.items() if line not in bad}
        except Exception as e:  # Lean unavailable: leave these unproved
            for p in pending:
                p.block.notes.append(f"Equivalence check could not run: {e}")
    for i, p in enumerate(pending):
        if i in proved:
            p.block.notes.append(
                f"${p.formula}$ is not literally Lean's goal, but Lean proved it equivalent.")
            continue
        p.block.status = FAILED
        actual = "; ".join(dict.fromkeys(a for _, a in p.candidates[:3])) or "nothing comparable"
        p.block.notes.append(
            f"${p.formula}$ (read as `{p.lean}`) does not match Lean's state at this step. "
            f"Lean has: `{actual}`.")


def summary(paper: Paper, doc: LeanDoc) -> dict:
    counts = {VERIFIED: 0, FAILED: 0, UNCHECKED: 0}
    for b in paper.blocks:
        if b.kind in CHECKABLE and b.status in counts:
            counts[b.status] += 1
    errors = [m for m in doc.messages if m["severity"] == "error"]
    return {
        **counts,
        "lean_ok": not errors,
        "lean_errors": len(errors),
        "sorry": sum(1 for d in doc.decls if d.uses_sorry),
        "all_verified": counts[FAILED] == 0 and counts[UNCHECKED] == 0 and not errors,
    }


def verify_many(jobs: list, worker, max_workers: int = 4) -> list:
    """Run independent verifications side by side; Lean is the slow part."""
    with ThreadPoolExecutor(max_workers=max_workers) as pool:
        return list(pool.map(worker, jobs))
