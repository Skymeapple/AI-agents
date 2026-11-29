"""The two conversions, end to end.

``lean_to_paper`` and ``paper_to_lean`` return the same ``Result``: the Lean
text, what Lean said about it, and the paper with every block linked to its
code and carrying a verification status.  The viewer, the exporters and the
command line all work from a ``Result``.
"""

from __future__ import annotations

import re
import time
from dataclasses import dataclass, field

from . import render_md, render_tex
from .analyze import analyze
from .formalize import Draft, assemble, write_lean
from .ir import Block, LeanDoc, Paper, to_json
from .verbalize import build_paper
from .verify import verify


@dataclass
class Result:
    lean: str
    doc: LeanDoc
    paper: Paper
    summary: dict
    timings: dict = field(default_factory=dict)

    def markdown(self, **kw) -> str:
        return render_md.render(self.paper, **kw)

    def latex(self, **kw) -> str:
        return render_tex.render(self.paper, **kw)


def lean_to_paper(source: str, run, llm=None, polish: bool = False) -> Result:
    """Lean source -> paper, verified against the same Lean run."""
    t0 = time.perf_counter()
    doc = analyze(source, run)
    t1 = time.perf_counter()
    paper = build_paper(doc)
    if polish and llm is not None:
        llm.polish(paper)
    t2 = time.perf_counter()
    summary = verify(paper, doc, run)
    t3 = time.perf_counter()
    return Result(doc.source, doc, paper, summary,
                  {"lean": t1 - t0, "write": t2 - t1, "verify": t3 - t2})


def detect_format(text: str) -> str:
    return "tex" if re.search(r"\\begin\{document\}|\\begin\{(theorem|proof|lemma)\}", text) else "md"


def paper_to_lean(text: str, run, fmt: str | None = None, llm=None, repair_rounds: int = 3) -> Result:
    """Paper (Markdown or LaTeX) -> Lean, checked by Lean, linked back to the paper."""
    t0 = time.perf_counter()
    fmt = fmt or detect_format(text)
    paper, pmap = (render_tex.parse if fmt == "tex" else render_md.parse)(text)
    if pmap and pmap.get("lean"):
        doc0 = analyze(pmap["lean"], run)
        draft = assemble(paper, pmap, doc0, llm)
    else:
        draft = write_lean(paper, llm)
    t1 = time.perf_counter()
    doc = analyze(draft.lean, run)
    if llm is not None and not doc.ok and not (pmap and pmap.get("lean")):
        for _ in range(repair_rounds):
            fixes = llm.repair(paper, draft, doc)
            if not fixes:
                break
            draft = write_lean(paper, llm, {**draft.overrides, **fixes})
            doc = analyze(draft.lean, run)
            if doc.ok:
                break
    t2 = time.perf_counter()
    link(paper, draft, doc)
    summary = verify(paper, doc, run)
    t3 = time.perf_counter()
    return Result(doc.source, doc, paper, summary,
                  {"write": t1 - t0, "lean": t2 - t1, "verify": t3 - t2})


def link(paper: Paper, draft: Draft, doc: LeanDoc) -> None:
    """Attach each paper block to the Lean code written for it.

    Blocks are matched by position: the draft recorded the offset of the code
    for each block, and Lean reports a step or declaration starting there.
    Block ids are then renamed to Lean's, so a paper saved from this result
    carries a footer consistent with its Lean text.
    """
    fresh = build_paper(doc).by_id()
    step_at = {s.start: s for d in doc.decls for s in d.steps}
    by_name = {d.name: d for d in doc.decls}
    by_pos = sorted(doc.decls, key=lambda d: d.start)
    decl_of: dict[str, str] = {}
    for old, name in draft.decls.items():
        d = by_name.get(name)
        if d is not None:
            decl_of[old] = d.id
    used: set[str] = set()
    counter = 0
    fresh_glue = [f for f in fresh.values() if f.label == "glue"]
    paper_glue = [b for b in paper.blocks if b.kind == "code" and not b.decl
                  and (b.label == "glue" or b.id == "pre" or b.id in draft.anchors)]
    glue_id = {id(b): f.id for b, f in zip(paper_glue, fresh_glue)} \
        if len(paper_glue) == len(fresh_glue) else {}
    for b in paper.blocks:
        b.notes = list(draft.notes.get(b.id, []))
        if b.id in draft.provenance:
            b.provenance = draft.provenance[b.id]
        old_id = b.id
        new_id = None
        offset = draft.anchors.get(old_id)
        owner = decl_of.get(b.decl or "") or (decl_of.get(old_id) if b.kind == "decl" else None)
        if owner is None and offset is not None:
            hit = next((d for d in by_pos if d.start <= offset <= d.stop), None)
            owner = hit.id if hit else None
        if b.kind == "decl":
            new_id = owner
        elif b.kind == "step" and offset is not None and offset in step_at:
            s = step_at[offset]
            new_id, b.step, b.segs = s.id, s.id, list(s.segs)
            owner = next(d.id for d in doc.decls if s in d.steps)
        elif b.kind == "step" and old_id.endswith(".term") and owner:
            new_id = f"{owner}.term"
        elif b.kind in ("statement", "code", "proof", "qed", "prose") and owner:
            suffix = {"statement": "stmt", "code": "code", "proof": "proof", "qed": "qed",
                      "prose": "doc"}[b.kind]
            new_id = f"{owner}.{suffix}"
        elif id(b) in glue_id:
            new_id = glue_id[id(b)]
            b.label = "glue"
        elif old_id in ("title", "intro"):
            new_id = old_id
        if id(b) in glue_id:
            owner = None
        b.decl = owner
        if new_id and new_id not in used:
            b.id = new_id
            if new_id in fresh and b.kind != "step":
                b.segs = list(fresh[new_id].segs)
            if b.kind == "decl" and new_id in fresh:
                b.name = b.name or fresh[new_id].name
        else:
            counter += 1
            b.id = f"x{counter}"
            b.step = None
            b.segs = []
        used.add(b.id)
    paper.lean = doc.source


def payload(result: Result) -> dict:
    """Everything the viewer needs, as plain JSON."""
    doc = result.doc
    steps = {}
    for d in doc.decls:
        for s in d.steps:
            steps[s.id] = {"id": s.id, "text": s.text, "kind": s.kind, "depth": s.depth,
                           "decl": d.id, "start": s.start, "stop": s.stop,
                           "before": to_json(s.before) if False else [to_json(g) for g in s.before],
                           "after": [to_json(g) for g in s.after],
                           "rules": [{"text": r["text"],
                                      "before": [to_json(g) for g in r["before"]],
                                      "after": [to_json(g) for g in r["after"]]} for r in s.rules],
                           "refs": [to_json(r) for r in s.refs],
                           "messages": s.messages}
    decls = {d.id: {"id": d.id, "name": d.name, "kind": d.kind, "type": d.type,
                    "signature": d.signature, "axioms": d.axioms, "start": d.start, "stop": d.stop,
                    "code_start": d.code_start, "refs": [to_json(r) for r in d.refs],
                    "sorry": d.uses_sorry, "messages": d.messages} for d in doc.decls}
    return {"lean": result.lean, "blocks": [to_json(b) for b in result.paper.blocks],
            "steps": steps, "decls": decls, "messages": doc.messages, "summary": result.summary,
            "timings": result.timings, "version": doc.version,
            "markdown": result.markdown(), "latex": result.latex()}
