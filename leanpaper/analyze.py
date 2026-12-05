"""Turn the extractor's raw JSON into a ``LeanDoc``.

Lean's info trees record a tactic step for every syntax node that ran,
including wrappers a reader never thinks of as steps (``by``, the sequence
node, the ``·`` token, the closing bracket of ``rw [...]``).  This module
keeps the nodes a person would call a step, nests them by source range, and
attaches to each one the goals Lean reported before and after it.

Selection is by syntax kind and source text only; goal states are copied
through untouched.
"""

from __future__ import annotations

import bisect
import re
from typing import Any

from .ir import Decl, Goal, Hyp, LeanDoc, Ref, Step

# Wrapper nodes: they have goal states but are not steps of the argument.
DROP = {"tacticSeq", "tacticSeq1Indented", "tacticSeqBracketed", "byTactic", "by", "cdotTk",
        "«]»", "paren", "withAnnotateState", "«;»", "«<;>»", "«=>»", "«with»", "«at»"}
REWRITES = ("rw", "rewrite", "rwa", "erw", "nth_rewrite", "nth_rw")
_KEYWORD = re.compile(
    r"^[ \t]*(?:@\[[^\]]*\]\s*)*(?:(?:private|protected|noncomputable|nonrec)\s+)*"
    r"(theorem|lemma|example|def|instance|abbrev)\b[ \t]*([^\s:({\[]*)", re.M)


def short_kind(kind: str) -> str:
    m = re.search(r"(«[^»]*»|[^.«»]+)$", kind)
    return m.group(1) if m else kind


class Offsets:
    """Lean ``(line, column)`` positions to character offsets."""

    def __init__(self, source: str):
        self.starts = [0]
        for m in re.finditer("\n", source):
            self.starts.append(m.end())
        self.n = len(source)

    def __call__(self, pos: list[int]) -> int:
        line, col = pos
        if line - 1 >= len(self.starts):
            return self.n
        return min(self.starts[line - 1] + col, self.n)

    def line_of(self, offset: int) -> int:
        return bisect.bisect_right(self.starts, offset)


def _goal(g: dict[str, Any] | None) -> Goal | None:
    if not g:
        return None
    return Goal(
        hyps=[Hyp(h["name"], _ws(h["type"]), bool(h.get("isProp")), h.get("value"),
                  h.get("binder", "default")) for h in g["hyps"]],
        target=_ws(g["target"]), tag="" if g.get("tag") == "[anonymous]" else g.get("tag", ""))


def _ws(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def _goals(gs: list[Any]) -> list[Goal]:
    return [g for g in map(_goal, gs) if g]


def build(source: str, data: dict[str, Any]) -> LeanDoc:
    """Assemble a ``LeanDoc`` from a source text and the extractor JSON for it."""
    off = Offsets(source)
    messages = [{"severity": m["severity"], "text": m["text"],
                 "start": off(m["start"]), "stop": max(off(m["stop"]), off(m["start"]))}
                for m in data.get("messages", [])]
    messages = list({(m["severity"], m["start"], m["text"]): m for m in messages}.values())

    decls = _decls(source, data, off)
    raw = [(short_kind(s["kind"]), off(s["range"]["start"]), off(s["range"]["stop"]), s)
           for s in data.get("steps", [])]
    by_starts = sorted(s for k, s, _, _ in raw if k == "byTactic")
    decls = _add_orphans(source, decls, raw)
    decls.sort(key=lambda d: d.start)
    for i, d in enumerate(decls, 1):
        d.id = f"d{i}"
        d.body_start = _body_start(source, d, by_starts)

    counter = 0
    for d in decls:
        inside = [r for r in raw if d.start <= r[1] and r[2] <= d.stop]
        d.steps = _steps(source, inside)
        for s in d.steps:
            counter += 1
            s._old = s.id  # type: ignore[attr-defined]
            s.id = f"s{counter}"
        rename = {s._old: s.id for s in d.steps}  # type: ignore[attr-defined]
        for s in d.steps:
            s.parent = rename.get(s.parent) if s.parent else None
            s.children = [rename[c] for c in s.children]
        _finish(source, d)

    _attach_refs(decls, data.get("refs", []), off)
    for m in messages:
        for d in decls:
            if d.start <= m["start"] <= d.stop:
                d.messages.append(m)
                best = None
                for s in d.steps:
                    if s.start <= m["start"] < max(s.stop, s.start + 1):
                        if best is None or s.depth >= best.depth:
                            best = s
                if best:
                    best.messages.append(m)
                break

    title = intro = span = None
    first = decls[0].start if decls else len(source)
    m = re.search(r"/-!(.*?)-/", source[:first], re.S)
    if m:
        body = m.group(1).strip()
        span = (m.start(), m.end())
        hm = re.match(r"#\s+(.+)", body)
        if hm:
            title, body = hm.group(1).strip(), body[hm.end():].strip()
        intro = body or None
    return LeanDoc(source=source, decls=decls, messages=messages, title=title, intro=intro,
                   intro_span=span, version=data.get("version", ""))


def _decls(source: str, data: dict[str, Any], off: Offsets) -> list[Decl]:
    out: list[Decl] = []
    rows = sorted(data.get("decls", []),
                  key=lambda d: (off(d["range"]["start"]), -off(d["range"]["stop"])))
    for r in rows:
        start, stop = off(r["range"]["start"]), off(r["range"]["stop"])
        if out and out[-1].start <= start and stop <= out[-1].stop:
            continue  # constructors, projections and other names inside a declaration
        code_start = start
        m = re.match(r"\s*/--.*?-/\s*", source[start:stop], re.S)
        if m:
            code_start = start + m.end()
        out.append(Decl(
            id="", name=r["name"], kind=r["kind"], is_prop=bool(r.get("isProp")),
            signature=_ws(r.get("signature", "")), type=_ws(r.get("type", "")),
            doc=(r.get("doc") or "").strip() or None, axioms=list(r.get("axioms", [])),
            start=start, stop=stop, code_start=code_start, body_start=stop,
            binders=[Hyp(b["name"], _ws(b["type"]), bool(b.get("isProp")), None, b.get("binder", "default"))
                     for b in r.get("binders", [])],
            conclusion=_ws(r.get("conclusion", r.get("type", "")))))
    return out


def _add_orphans(source: str, decls: list[Decl], raw) -> list[Decl]:
    """Proofs Lean ran that belong to no named constant: ``example``s, and
    declarations that failed so badly they were never added."""
    out = list(decls)
    for kind, start, stop, r in raw:
        if kind != "byTactic" or any(d.start <= start and stop <= d.stop for d in out):
            continue
        heads = [m for m in _KEYWORD.finditer(source, 0, start)]
        if not heads:
            continue
        h = heads[-1]
        before = _goals(r["before"])
        g = before[0] if before else Goal([], "")
        word = h.group(1)
        out.append(Decl(
            id="", name=h.group(2) or "example", kind="theorem" if word != "example" else "example",
            is_prop=True, signature="", type=g.target, doc=None, axioms=[],
            start=h.start(), stop=stop, code_start=h.start(1), body_start=stop,
            binders=list(g.hyps), conclusion=g.target))
    return out


def _body_start(source: str, d: Decl, by_starts: list[int]) -> int:
    for b in by_starts:
        if d.code_start <= b < d.stop:
            i = source.rfind(":=", d.code_start, b)
            if i >= 0 and not source[i + 2:b].strip():
                return i
            break
    depth = 0
    i = d.code_start
    while i < d.stop:
        c = source[i]
        if c in "([{⟨":
            depth += 1
        elif c in ")]}⟩":
            depth -= 1
        elif depth == 0 and source.startswith(":=", i):
            return i
        elif depth == 0 and c == "\n" and re.match(r"\s*\|", source[i + 1:d.stop]):
            return i
        i += 1
    return d.stop


def _steps(source: str, raw) -> list[Step]:
    kept: list[Step] = []
    stack: list[Step] = []
    seen: set[tuple[int, int]] = set()
    open_case: dict[str, Step] = {}
    index: dict[str, Step] = {}
    seqs = [(s, e) for kind, s, e, _ in raw if kind.startswith("tacticSeq")]
    bys = sorted({s for kind, s, _, _ in raw if kind in ("by", "byTactic")})

    def nested_block(parent: Step, s: int, e: int) -> bool:
        """Is [s, e) inside a tactic block written within ``parent``?  If not, it
        is a fragment of the parent's own macro expansion, not a separate step."""
        if any(parent.start <= a and b <= parent.stop and (a, b) != (parent.start, parent.stop)
               and a <= s and e <= b for a, b in seqs):
            return True
        return any(parent.start < b0 <= s for b0 in bys)  # `... := by` inside the parent

    for kind, s, e, r in raw:
        if kind in DROP or e <= s:
            continue
        while stack and not (stack[-1].start <= s and e <= stack[-1].stop):
            stack.pop()
        parent = stack[-1] if stack else None
        text = source[s:e]
        if kind == "null":
            if parent is not None and parent.text.lstrip().startswith(REWRITES) and "[" in parent.text:
                rule = text.strip().rstrip(",").strip()
                if rule:
                    parent.rules.append({"text": rule, "before": _goals(r["before"]),
                                         "after": _goals(r["after"])})
                continue
            if text.lstrip().startswith("|"):
                kind = "case"
            else:
                continue
        if parent is not None and kind != "case" and not nested_block(parent, s, e):
            continue
        if (s, e) in seen:
            continue  # a macro expansion, or a tactic run again by `<;>`
        seen.add((s, e))
        key = parent.id if parent else ""
        if kind == "case":
            open_case.pop(key, None)
        actual = open_case.get(key, parent) if kind != "case" else parent
        step = Step(id=f"r{len(kept)}", kind=kind, text=text, start=s, stop=e, head=(s, e), segs=[],
                    depth=(actual.depth + 1) if actual else 0, parent=actual.id if actual else None,
                    before=_goals(r["before"]), after=_goals(r["after"]))
        if actual is not None:
            actual.children.append(step.id)
            if actual is not parent:
                actual.stop = max(actual.stop, e)  # a case header owns the tactics after it
        if kind == "case":
            open_case[key] = step
        kept.append(step)
        index[step.id] = step
        stack.append(step)
    return kept


def _finish(source: str, d: Decl) -> None:
    """Compute, for each step, the text that is its own and not a child's."""
    index = {s.id: s for s in d.steps}
    for s in d.steps:
        kids = sorted((index[c] for c in s.children), key=lambda c: c.start)
        end = min([k.start for k in kids] + [s.head[1]])
        head_text = source[s.start:end].rstrip()
        s.head = (s.start, s.start + len(head_text))
        s.text = re.sub(r"\s+", " ", head_text)
        segs, cur = [], s.start
        for k in kids:
            segs.append((cur, k.start))
            cur = max(cur, k.stop)
        segs.append((cur, max(s.stop, cur)))
        s.segs = []
        for a, b in segs:
            chunk = source[a:b]
            lead = len(chunk) - len(chunk.lstrip())
            trimmed = chunk.strip()
            if trimmed:
                s.segs.append((a + lead, a + lead + len(trimmed)))


def _attach_refs(decls: list[Decl], refs: list[dict[str, Any]], off: Offsets) -> None:
    seen: set[tuple[str, int]] = set()
    for r in refs:
        start, stop = off(r["range"]["start"]), off(r["range"]["stop"])
        if (r["name"], start) in seen:
            continue
        seen.add((r["name"], start))
        ref = Ref(r["name"], _ws(r.get("type", "")), start, stop)
        for d in decls:
            if not (d.start <= start < d.stop):
                continue
            best = None
            for s in d.steps:
                if s.start <= start < s.stop and (best is None or s.depth >= best.depth):
                    best = s
            (best.refs if best else d.refs).append(ref)
            break


def analyze(source: str, run) -> LeanDoc:
    """Run Lean on ``source`` (through ``run``) and build the ``LeanDoc``."""
    source = source.replace("\r\n", "\n")
    return build(source, run(source))
