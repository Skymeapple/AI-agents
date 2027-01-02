"""Paper -> Lean.

Three situations, tried in this order of trust:

1. **Anchored paper.**  The paper carries this tool's footer, so the Lean
   source it came from is known.  Sentences the author left alone keep their
   Lean code exactly.  A sentence that was edited is re-read: if it now names
   a different move ("by simplification" where it said "linear arithmetic"),
   the tactic is replaced.  A deleted sentence deletes its tactic; a new
   sentence inserts one.
2. **Paper in the tool's sentence patterns, no footer.**  Every sentence is
   read with the inverse of the templates in ``verbalize`` and the Lean file is
   written from scratch.
3. **Free prose.**  Sentences the patterns do not cover go to a language
   model if one is configured (see ``llm``); otherwise they become ``sorry``
   and are reported as not checked.

Nothing here decides whether the result is correct.  The Lean text produced
is always handed to Lean afterwards, and every paper block is linked to the
exact position of the code written for it so that Lean's verdict lands on the
right line of the paper.
"""

from __future__ import annotations

import re
from dataclasses import dataclass, field

from .exprfmt import from_latex
from .ir import Block, LeanDoc, Paper
from .papermap import fingerprint
from .verbalize import CLOSERS

_CODE = r"(?:``\s?(.+?)\s?``|`([^`]+)`)"
_FORMULA = re.compile(r"\$([^$]+)\$(?:\s*\(" + _CODE + r"\))?")
# Phrases are read back to tactics that exist in core Lean; a paper that means
# a Mathlib tactic can name it explicitly, "(`linarith`)".
_CORE = ("omega", "decide", "rfl", "simp", "simp_all", "dsimp", "assumption", "contradiction",
         "trivial", "grind", "infer_instance")
_PHRASES = sorted(((CLOSERS[tac].split(":")[0], tac) for tac in _CORE), key=lambda p: -len(p[0]))
# Looser wording a person might use for the same closing arguments.
_LOOSE = [("linear arithmetic", "omega"), ("arithmetic", "omega"), ("simplif", "simp"),
          ("comput", "decide"), ("calculation", "decide"), ("reflexiv", "rfl"),
          ("by definition", "rfl"), ("definitional", "rfl"), ("assumption", "assumption"),
          ("hypothes", "assumption"), ("contradict", "contradiction"), ("trivial", "trivial"),
          ("obvious", "trivial"), ("clear", "trivial")]
_TYPES = [("natural number", "Nat"), ("integer", "Int"), ("real number", "Real"),
          ("rational number", "Rat"), ("proposition", "Prop"), ("complex number", "Complex")]


def _codes(text: str) -> list[str]:
    return [(a or b).strip() for a, b in re.findall(_CODE, text)]


def _lead(text: str) -> str:
    """The sentence up to its first full stop or semicolon outside math and code."""
    depth_math = depth_code = False
    for i, c in enumerate(text):
        if c == "$" and not depth_code:
            depth_math = not depth_math
        elif c == "`":
            depth_code = not depth_code
        elif c in ".;:" and not depth_math and not depth_code and (
                i + 1 == len(text) or text[i + 1] in " \n*"):
            if c == ":" and i + 1 != len(text):
                continue
            return text[:i]
    return text


def names_in(fragment: str) -> list[str]:
    """Lean names introduced by a fragment such as
    ``$k : \\mathbb{N}$ and $P$ (`ih`)``."""
    out: list[str] = []
    for m in _FORMULA.finditer(fragment):
        label = m.group(2) or m.group(3)
        if label:
            out.append(label.strip())
            continue
        lean = from_latex(m.group(1))
        if " : " in lean:
            out += lean.split(" : ")[0].split()
        elif re.fullmatch(r"[^\W\d][\w'₀-₉]*", lean):
            out.append(lean)
        else:
            out.append("_")
    return out


def sentence_to_tactic(text: str, parent_tactic: str | None = None,
                       has_children: bool = False) -> str | None:
    """The tactic a proof sentence stands for, or ``None`` if it is not recognised."""
    t = " ".join(text.split())
    plain = t.replace("**", "")
    m = re.search(r"\(Lean:\s*" + _CODE + r"\)", t)
    if m:
        return (m.group(1) or m.group(2)).strip()
    m = re.match(r"Run " + _CODE, plain)
    if m:
        return (m.group(1) or m.group(2)).strip()
    if plain.startswith("This step is not proved"):
        return "sorry"
    m = re.match(r"The proof is the term " + _CODE, plain)
    if m:
        return "exact " + (m.group(1) or m.group(2)).strip()
    lead = _lead(plain)
    codes = _codes(lead)
    low = lead.lower()

    # A tactic quoted in brackets after ordinary words is authoritative.  (A
    # bracketed name right after a formula is a hypothesis label instead.)
    m = re.search(r"(?<!\$)\s\(" + _CODE + r"\)", lead)
    if m:
        return (m.group(1) or m.group(2)).strip()
    if re.match(r"(Let|Assume|Suppose|Fix)\b", plain):
        cut = re.split(r"\b(?:It remains to show|We must show|This closes)\b", plain)[0]
        names = names_in(cut)
        return "intro " + " ".join(names) if names else "intro"
    if low.startswith("this is exactly") and codes:
        return "exact " + codes[0]
    if (low.startswith("this follows from") or low.startswith("apply ")) and codes:
        return "apply " + codes[0]
    if low.startswith("rewrit") and codes:
        where = re.search(r"\bin\s+`", lead)
        if where:
            n_rules = len(_codes(lead[:where.start()]))
            return f"rw [{', '.join(codes[:n_rules])}] at {' '.join(codes[n_rules:])}"
        return f"rw [{', '.join(codes)}]"
    if low.startswith(("this follows by", "simplify", "this holds by", "by ")) \
            and "induction" not in low:
        quoted = re.search(r"\(" + _CODE + r"\)", lead)
        if quoted:
            return (quoted.group(1) or quoted.group(2)).strip()
        for phrase, tac in _PHRASES:
            if phrase in low:
                return tac
        for phrase, tac in _LOOSE:
            if phrase in low:
                return tac
    m = re.search(r"induction on \$([^$]+)\$", lead)
    if m:
        return f"induction {from_latex(m.group(1))}" + (" with" if has_children else "")
    m = re.match(r"Case " + _CODE, plain)
    if m:
        name = (m.group(1) or m.group(2)).strip()
        here = re.search(r"\bHere (.*?)(?:\. We must show|\.$|$)", plain)
        args = " ".join(names_in(here.group(1))) if here else ""
        head = f"{name} {args}".strip()
        alt = parent_tactic is not None and parent_tactic.rstrip().endswith("with")
        return f"| {head} =>" if alt else f"case {head} =>"
    if plain.startswith("Next case"):
        return "next =>"
    if low.startswith("decompose") and codes:
        after = plain[len(lead):]
        names = names_in(re.split(r"\bIt remains to show\b", after)[0])
        return f"obtain ⟨{', '.join(names)}⟩ := {codes[0]}" if names else f"cases {codes[0]}"
    if low.startswith("consider the cases of") and codes:
        return f"cases {codes[0]}" + (" with" if has_children else "")
    if low.startswith("split the goal"):
        return "constructor"
    if re.match(r"We show \$", plain) and has_children:
        return "·"
    m = re.match(r"Take the witness(?:es)? (.*)", lead)
    if m:
        terms = [from_latex(f) for f in re.findall(r"\$([^$]+)\$", m.group(1))]
        if terms:
            return "exists " + ", ".join(terms)
    m = re.match(r"We claim \$([^$]+)\$(?:\s*\(" + _CODE + r"\))?", plain)
    if m:
        name = (m.group(2) or m.group(3) or "this").strip()
        prop = from_latex(m.group(1))
        by = re.search(r", by " + _CODE, plain)
        if by and not has_children:
            return f"have {name} : {prop} := {(by.group(1) or by.group(2)).strip()}"
        return f"have {name} : {prop} := by"
    m = re.match(r"(?:We must show|It suffices to show|We show) \$([^$]+)\$", plain)
    if m:
        return "show " + from_latex(m.group(1))
    if low.startswith("unfold") and codes:
        return "unfold " + " ".join(codes)
    m = re.match(r"We prove the (left|right) alternative", plain)
    if m:
        return m.group(1)
    return None


def _split_sentences(text: str) -> list[str]:
    out, cur, in_math, in_code = [], "", False, False
    for i, c in enumerate(text):
        cur += c
        if c == "$" and not in_code:
            in_math = not in_math
        elif c == "`":
            in_code = not in_code
        elif c == "." and not in_math and not in_code and (i + 1 == len(text) or text[i + 1].isspace()):
            out.append(cur.strip())
            cur = ""
    if cur.strip():
        out.append(cur.strip())
    return out


def parse_statement(text: str) -> tuple[str, str] | None:
    """``(binders, conclusion)`` in Lean syntax for a statement such as
    "Let $n : \\mathbb{N}$. Assume $P$ (`h`). Then $Q$."  ``None`` if the
    statement has no recognisable conclusion."""
    binders: list[str] = []
    conclusion = None
    auto = 0
    for sent in _split_sentences(" ".join(text.replace("**", "").split())):
        low = sent.lower()
        parts = re.split(r",?\s+then\s+", sent, maxsplit=1, flags=re.I) \
            if not low.startswith("then") else ["", sent]
        head, tail = parts[0], (parts[1] if len(parts) > 1 else "")
        assume = bool(re.match(r"(assume|suppose|if|given that|whenever)\b", low))
        declare = bool(re.match(r"(let|for all|for every|for any|for each|given|fix)\b", low))
        word_type = next((ty for word, ty in _TYPES if word in low), None)
        pending: list[str] = []
        for m in _FORMULA.finditer(head):
            label = m.group(2) or m.group(3)
            lean = from_latex(m.group(1))
            if re.fullmatch(r"\{[^{}]+\}|⦃[^⦃⦄]+⦄|\[[^\[\]]+\]", lean.strip()) and not label:
                binders.append(lean.strip())  # implicit or instance argument, kept as written
            elif assume or label:
                if not label:
                    auto += 1
                    label = f"h{auto}"
                binders.append(f"({label.strip()} : {lean})")
            elif declare and " : " in lean:
                binders.append(f"({lean})")
            elif declare and re.fullmatch(r"[^\W\d][\w'₀-₉]*(?:\s*,?\s*[^\W\d][\w'₀-₉]*)*", lean) \
                    and (word_type or True) and _bare_ok(lean, word_type):
                pending += re.split(r"[\s,]+", lean)
            elif declare and " ∈ " in lean and re.fullmatch(r"[\w\s,]+ ∈ \S+", lean):
                names, ty = lean.split(" ∈ ")
                names = " ".join(re.split(r"[\s,]+", names.strip()))
                binders.append(f"({names} : {ty})")
            else:
                conclusion = lean
        if pending and word_type:
            binders.append(f"({' '.join(pending)} : {word_type})")
        for m in _FORMULA.finditer(tail):
            conclusion = from_latex(m.group(1))
    if conclusion is None:
        return None
    return " ".join(binders), conclusion


def _bare_ok(lean: str, word_type: str | None) -> bool:
    return word_type is not None


def lean_name(name: str | None, fallback: str) -> str:
    name = (name or "").strip().strip("`")
    if re.fullmatch(r"[^\W\d][\w'.!?]*", name):
        return name
    slug = re.sub(r"\W+", "_", name).strip("_")
    return slug if slug and not slug[0].isdigit() else fallback


@dataclass
class Draft:
    """Lean text written for a paper, with where each paper block landed."""

    lean: str
    anchors: dict[str, int] = field(default_factory=dict)  # block id -> offset of its code
    decls: dict[str, str] = field(default_factory=dict)  # decl block id -> Lean name
    notes: dict[str, list[str]] = field(default_factory=dict)
    provenance: dict[str, str] = field(default_factory=dict)
    overrides: dict = field(default_factory=dict)

    def note(self, block_id: str, text: str) -> None:
        self.notes.setdefault(block_id, []).append(text)


def _children_follow(blocks: list[Block], i: int) -> bool:
    return i + 1 < len(blocks) and blocks[i + 1].kind == "step" and blocks[i + 1].depth > blocks[i].depth


def write_lean(paper: Paper, llm=None, overrides: dict | None = None) -> Draft:
    """Write a Lean file from scratch for a paper without a footer.

    ``overrides`` maps a block id to Lean text that replaces whatever would be
    derived for it: a tactic for a proof step, ``(binders, conclusion)`` for a
    statement.  The repair loop uses it to try a model's corrections.
    """
    overrides = overrides or {}
    out: list[str] = []
    draft = Draft("")
    pos = 0

    def emit(line: str = "", block: Block | None = None, col: int = 0) -> None:
        nonlocal pos
        if block is not None:
            draft.anchors[block.id] = pos + col
        out.append(line)
        pos += len(line) + 1

    blocks = paper.blocks
    title = next((b for b in blocks if b.kind == "title"), None)
    lead_prose = []
    for b in blocks:
        if b.kind == "decl":
            break
        if b.kind == "prose":
            lead_prose.append(b.text)
    namespaces: list[str] = []

    def emit_glue(b: Block) -> None:
        for k, ln in enumerate(b.text.split("\n")):
            emit(ln, b if k == 0 else None)
            m = re.match(r"\s*namespace\s+(\S+)", ln)
            if m:
                namespaces.append(m.group(1))
            m = re.match(r"\s*end\s+(\S+)", ln)
            if m and namespaces and namespaces[-1] == m.group(1):
                namespaces.pop()
        emit()

    # Imports must open the file, ahead of the module comment.
    preamble = next((b for b in blocks if b.kind == "code" and not b.decl
                     and re.match(r"(module|public|import|open|universe|variable|set_option|namespace|section|@\[)",
                                  b.text.lstrip())), None)
    if preamble is not None and not any(x.kind == "decl" for x in blocks[:blocks.index(preamble)]):
        preamble.id = "pre"
        emit_glue(preamble)
    else:
        preamble = None
    if title or lead_prose:
        emit("/-!")
        if title:
            emit(f"# {title.text}")
            emit()
        for p in lead_prose:
            emit(p.replace("-/", "- /"))
        emit("-/")
        emit()

    i, n_thm = 0, 0
    while i < len(blocks):
        b = blocks[i]
        if b.kind != "decl":
            if b.kind == "code" and not b.decl and b is not preamble:
                emit_glue(b)
            i += 1
            continue
        j = i + 1
        while j < len(blocks) and blocks[j].kind != "decl":
            j += 1
        group = blocks[i + 1:j]
        i = j
        n_thm += 1
        name = lean_name(b.name, f"result_{n_thm}")
        draft.decls[b.id] = name
        prefix = ".".join(namespaces) + "."
        if namespaces and name.startswith(prefix):
            name = name[len(prefix):]  # inside `namespace X`, declare `foo`, not `X.foo`
        for p in (g for g in group if g.kind == "prose"):
            emit("/-- " + p.text.replace("-/", "- /") + " -/")
            break
        code_blocks = [g for g in group if g.kind == "code"]
        stmt = next((g for g in group if g.kind == "statement"), None)
        if code_blocks and not stmt:
            for c in code_blocks:
                first = True
                for ln in c.text.split("\n"):
                    emit(ln, c if first else None)
                    first = False
            emit()
            continue
        if stmt is None:
            continue
        parsed = overrides.get(stmt.id) or parse_statement(stmt.text)
        if stmt.id in overrides:
            draft.provenance[stmt.id] = "llm"
        if parsed is None and llm is not None:
            parsed = llm.statement(stmt.text, "\n".join(out))
            if parsed:
                draft.provenance[stmt.id] = "llm"
                overrides[stmt.id] = parsed
        if parsed is None:
            emit("-- [not formalised] " + " ".join(stmt.text.split()))
            emit()
            draft.note(stmt.id, "This statement could not be read; no Lean was written for it.")
            for g in group:
                if g.kind == "step":
                    draft.note(g.id, "Not checked: the statement above was not formalised.")
            continue
        binders, concl = parsed
        keyword = "example" if (b.label == "Example" and b.name in (None, "", "example")) \
            else f"theorem {name}"
        head = f"{keyword} {binders}".rstrip() + f" : {concl} := by"
        emit(head, stmt)
        steps = [g for g in group if g.kind == "step"]
        if not steps:
            emit("  sorry")
        tactic_at: dict[int, str] = {}
        stack: list[tuple[int, str]] = []
        for k, s in enumerate(steps):
            while stack and stack[-1][0] >= s.depth:
                stack.pop()
            parent = stack[-1][1] if stack else None
            has_children = k + 1 < len(steps) and steps[k + 1].depth > s.depth
            tac = overrides.get(s.id) or sentence_to_tactic(s.text, parent, has_children)
            if s.id in overrides:
                draft.provenance[s.id] = "llm"
            if tac is None and llm is not None:
                tac = llm.tactic(s.text, "\n".join(out))
                if tac:
                    draft.provenance[s.id] = "llm"
                    overrides[s.id] = tac
            if tac is None:
                tac = "sorry"
                draft.note(s.id, "This sentence was not recognised; it stands as `sorry` in the Lean code.")
            indent = "  " * (s.depth + 1)
            lines = tac.split("\n")
            emit(indent + lines[0], s, len(indent))
            for extra in lines[1:]:
                emit(indent + extra)
            stack.append((s.depth, tac))
        emit()
    draft.lean = "\n".join(out).rstrip() + "\n"
    draft.overrides = overrides
    return draft


def assemble(paper: Paper, pmap: dict, doc0: LeanDoc, llm=None) -> Draft:
    """Rebuild Lean for an anchored paper by editing the source it came from."""
    src = doc0.source
    prints = pmap.get("blocks", {})
    by_id = paper.by_id()
    draft = Draft("")
    edits: list[tuple[int, int, str, str | None]] = []
    anchors: dict[str, int] = {}
    step_index = {s.id: s for d in doc0.decls for s in d.steps}

    def changed(b: Block) -> bool:
        return fingerprint(b.text) != prints.get(b.id)

    def line_start(o: int) -> int:
        i = src.rfind("\n", 0, o) + 1
        return i if not src[i:o].strip() else o

    for d in doc0.decls:
        draft.decls[d.id] = d.name
        for suffix in ("stmt", "code", "doc", "term"):
            if f"{d.id}.{suffix}" in by_id:
                anchors[f"{d.id}.{suffix}"] = d.code_start
        stmt = by_id.get(f"{d.id}.stmt")
        if stmt is not None and changed(stmt):
            parsed = parse_statement(stmt.text)
            if parsed is None and llm is not None:
                parsed = llm.statement(stmt.text, src[:d.code_start])
                if parsed:
                    draft.provenance[stmt.id] = "llm"
            if parsed:
                binders, concl = parsed
                keyword = re.match(r"(?:@\[[^\]]*\]\s*)*(?:\w+\s+)*?(theorem|lemma|example)\b\s*([^\s:({\[]*)",
                                   src[d.code_start:d.body_start])
                head = keyword.group(0) if keyword else f"theorem {d.name}"
                new = f"{head} {binders}".rstrip() + f" : {concl} "
                edits.append((d.code_start, d.body_start, new, None))
            else:
                draft.note(stmt.id, "The edited statement could not be read; the original Lean statement was kept.")
        code = by_id.get(f"{d.id}.code")
        if code is not None and changed(code):
            edits.append((d.code_start, d.stop, code.text.strip("\n"), None))
        removed: set[str] = set()
        for s in d.steps:
            if s.parent in removed:
                removed.add(s.id)
                continue
            b = by_id.get(s.id)
            if b is None or b.kind != "step":
                removed.add(s.id)
                stop = s.stop + (1 if src[s.stop:s.stop + 1] == "\n" else 0)
                edits.append((line_start(s.start), stop, "", None))
                continue
            anchors[s.id] = s.start
            if changed(b):
                parent = step_index.get(s.parent)
                tac = sentence_to_tactic(b.text, parent.text if parent else None, bool(s.children))
                if tac is None and llm is not None:
                    tac = llm.tactic(b.text, src[:s.start])
                    if tac:
                        draft.provenance[b.id] = "llm"
                if tac and " ".join(tac.split()) != s.text:
                    edits.append((s.head[0], s.head[1], tac, None))

    # Sentences the author added: insert a tactic after the step they follow.
    prev = None
    current_decl = None
    blocks = paper.blocks
    for k, b in enumerate(blocks):
        if b.kind in ("decl", "proof"):
            prev = None
            current_decl = next((d for d in doc0.decls if d.id == (b.decl or b.id)), current_decl)
            continue
        if b.kind != "step" or b.id.endswith(".term"):
            continue
        if b.id in step_index:
            prev = step_index[b.id]
            continue
        has_children = _children_follow(blocks, k)
        tac = sentence_to_tactic(b.text, prev.text if prev else None, has_children)
        if tac is None and llm is not None and current_decl is not None:
            tac = llm.tactic(b.text, src[:prev.stop if prev else current_decl.body_start])
            if tac:
                draft.provenance[b.id] = "llm"
        if tac is None:
            draft.note(b.id, "This added sentence was not recognised; no Lean code was written for it.")
            continue
        if prev is None:
            top = [s for s in (current_decl.steps if current_decl else []) if s.depth == 0]
            if not top:
                draft.note(b.id, "No proof to insert this step into.")
                continue
            col = top[0].start - (src.rfind("\n", 0, top[0].start) + 1)
            edits.append((line_start(top[0].start), line_start(top[0].start),
                          " " * col + tac + "\n", f"{b.id}:{col}"))
            continue
        ref = prev
        while ref.depth > b.depth and ref.parent:
            ref = step_index[ref.parent]
        col = ref.start - (src.rfind("\n", 0, ref.start) + 1)
        if b.depth > ref.depth:
            edits.append((ref.head[1], ref.head[1], "\n" + " " * (col + 2) + tac, f"{b.id}:{col + 3}"))
        else:
            edits.append((ref.stop, ref.stop, "\n" + " " * col + tac, f"{b.id}:{col + 1}"))

    edits.sort(key=lambda e: (e[0], e[1]))
    out, cur, delta = [], 0, []
    length = 0
    for start, stop, new, tag in edits:
        if start < cur:
            continue  # inside something already replaced or deleted
        out.append(src[cur:start])
        length += start - cur
        if tag:
            block_id, lead = tag.rsplit(":", 1)
            draft.anchors[block_id] = length + int(lead) - (0 if new.startswith("\n") else 0)
            if not new.startswith("\n"):
                draft.anchors[block_id] = length + int(lead)
        out.append(new)
        length += len(new)
        delta.append((stop, len(new) - (stop - start), start))
        cur = stop
    out.append(src[cur:])
    draft.lean = "".join(out)

    def moved(o: int) -> int | None:
        shift = 0
        for stop, d, start in delta:
            if start < o < stop:
                return None
            if stop <= o:
                shift += d
        return o + shift

    for block_id, o in anchors.items():
        new = moved(o)
        if new is not None:
            draft.anchors.setdefault(block_id, new)
    return draft
