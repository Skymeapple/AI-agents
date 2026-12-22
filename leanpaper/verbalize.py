"""Lean -> paper: one sentence per proof step, written around Lean's goals.

Each sentence has two parts.  The *lead* names the move ("We argue by
induction on n", "Rewrite with ...") and is chosen from a fixed table by the
tactic's first word.  The *effect* says what changed, and is computed only
from the goals Lean reported before and after the step: which hypotheses are
new, what the goal became, or that the goal is closed.  The lead is wording;
the effect is data.  A tactic the table does not know still gets a correct
sentence: its source text is quoted and the effect is stated.

Conventions the reverse direction and the verifier rely on:

* formulas are ``$...$`` and are token-for-token translations of Lean output;
* a hypothesis is written as its statement followed by its Lean name,
  ``$p \\land q$ (`h`)``;
* a variable is written with its type, ``$n : \\mathbb{N}$``;
* tactic text and lemma names appear as inline code.
"""

from __future__ import annotations

import re

from .exprfmt import canonical, to_latex
from .ir import Block, Decl, Goal, Hyp, LeanDoc, Paper, Step

# Tactics that finish a goal by a named kind of reasoning.
CLOSERS = {
    "omega": "linear arithmetic over the integers and natural numbers",
    "linarith": "linear arithmetic",
    "nlinarith": "nonlinear arithmetic",
    "decide": "direct computation",
    "native_decide": "direct computation",
    "rfl": "reflexivity: both sides are equal by definition",
    "simp": "simplification",
    "simp_all": "simplification of the goal and all hypotheses",
    "simpa": "simplification",
    "dsimp": "definitional simplification",
    "norm_num": "numerical normalisation",
    "ring": "the ring axioms",
    "ring_nf": "the ring axioms",
    "field_simp": "clearing denominators",
    "positivity": "positivity of each term",
    "assumption": "one of the hypotheses",
    "contradiction": "contradictory hypotheses",
    "trivial": "a trivial argument",
    "tauto": "propositional logic",
    "aesop": "automated proof search",
    "grind": "automated proof search",
    "exact?": "library search",
    "infer_instance": "type-class inference",
    "norm_cast": "moving casts",
    "gcongr": "monotonicity",
    "bv_decide": "bit-blasting",
}
THEOREM_LABELS = {"theorem": "Theorem", "example": "Example", "def": "Definition",
                  "inductive": "Definition", "axiom": "Axiom", "opaque": "Definition"}


def math(expr: str) -> str:
    return "$" + to_latex(expr) + "$"


def code(text: str) -> str:
    text = re.sub(r"\s+", " ", text).strip()
    return f"`` {text} ``" if "`" in text else f"`{text}`"


def hyp_list(hyps: list[Hyp], binders: bool = False) -> str:
    """Hypotheses as prose; consecutive variables of one type are grouped.

    With ``binders`` (used for theorem statements), arguments Lean passes
    implicitly are written as Lean writes them, ``{s : ℂ}`` or ``[Field K]``,
    so that the statement can be rebuilt exactly from the paper.
    """
    parts: list[str] = []
    i = 0
    while i < len(hyps):
        h = hyps[i]
        kind = h.binder if binders else "default"
        if kind == "instImplicit":
            parts.append(math("[" + h.type + "]"))
            i += 1
            continue
        if h.is_prop and kind == "default":
            parts.append(f"{math(h.type)} ({code(h.name)})")
            i += 1
            continue
        names = [h.name]
        while (i + 1 < len(hyps) and hyps[i + 1].is_prop == h.is_prop and hyps[i + 1].type == h.type
               and (hyps[i + 1].binder if binders else "default") == kind and not h.is_prop):
            i += 1
            names.append(hyps[i].name)
        inner = " ".join(names) + " : " + h.type
        wrap = {"implicit": "{}", "strictImplicit": "⦃⦄"}.get(kind, "")
        parts.append(math(wrap[:1] + inner + wrap[1:]) if wrap else math(inner))
        i += 1
    return join_and(parts)


def join_and(parts: list[str]) -> str:
    if len(parts) <= 1:
        return "".join(parts)
    return ", ".join(parts[:-1]) + " and " + parts[-1]


def new_goals(step: Step) -> list[Goal] | None:
    """The goals that replace the step's main goal; ``None`` if Lean gave none."""
    if not step.before:
        return None
    rest = len(step.before) - 1
    if len(step.after) < rest:
        return []
    return step.after[:len(step.after) - rest]


def new_hyps(goal: Goal, old: Goal) -> list[Hyp]:
    known = {(h.name, h.type) for h in old.hyps}
    return [h for h in goal.hyps if (h.name, h.type) not in known]


def effect(step: Step, hyps: bool = True, target: bool = True) -> str:
    """What the step did, read off Lean's goal states."""
    goals = new_goals(step)
    if goals is None:
        return ""
    if not goals:
        return " This closes the goal."
    main = step.before[0]
    if len(goals) == 1:
        g = goals[0]
        out = ""
        fresh = new_hyps(g, main)
        if hyps and fresh:
            out += f" We now have {hyp_list(fresh)}."
        if target and canonical(g.target) != canonical(main.target):
            out += f" It remains to show {math(g.target)}."
        return out
    targets = [g.target for g in goals]
    if len({canonical(t) for t in targets}) == 1:
        return f" This leaves {len(goals)} cases."
    return " It remains to show " + "; ".join(
        f"({i}) {math(t)}" for i, t in enumerate(targets, 1)) + "."


def _word(text: str) -> str:
    m = re.match(r"[A-Za-z_][\w?!']*|·|\|", text.strip())
    return m.group() if m else ""


def _args(text: str) -> str:
    return text.strip()[len(_word(text)):].strip()


def sentence(step: Step, parent: Step | None = None) -> str:
    """The paper sentence for one tactic step."""
    text = step.text
    word = _word(text)
    args = _args(text)
    goals = new_goals(step)
    closes = goals == []
    quoted = f" ({code(text)})"

    if " <;> " in text or word == "":
        return f"Run {code(text)}." + effect(step)
    if word == "sorry":
        return f"**This step is not proved** ({code('sorry')})."
    if word in ("intro", "intros", "rintro"):
        fresh = new_hyps(goals[0], step.before[0]) if goals else []
        if not fresh:
            return f"Introduce the hypotheses{quoted}." + effect(step)
        parts = []
        i = 0
        while i < len(fresh):
            j = i
            while j < len(fresh) and fresh[j].is_prop == fresh[i].is_prop:
                j += 1
            group = hyp_list(fresh[i:j])
            parts.append(f"Assume {group}." if fresh[i].is_prop else f"Let {group} be arbitrary.")
            i = j
        return " ".join(parts) + effect(step, hyps=False)
    if word == "exact" and closes:
        return f"This is exactly {code(args)}."
    if word == "apply":
        return (f"This follows from {code(args)}." if closes
                else f"Apply {code(args)}." + effect(step))
    if word in ("rw", "rewrite", "rwa", "erw"):
        rules = [r["text"] for r in step.rules]
        if not rules:
            m = re.search(r"\[(.*)\]", text, re.S)
            rules = [x.strip() for x in m.group(1).split(",")] if m else [args]
        where = ""
        m = re.search(r"\]\s*at\s+(.+)$", text)
        if m:
            where = " in " + join_and([code(h) for h in m.group(1).split()])
        lead = "Rewrite with " + ", ".join(code(r) for r in rules) + where
        if closes:
            return lead + "; the two sides then agree."
        return lead + "." + effect(step)
    if word in CLOSERS:
        if closes:
            return f"This follows by {CLOSERS[word]}{quoted}."
        if "simp" in word:
            return f"Simplify{quoted}." + effect(step)
        return f"Simplify using {CLOSERS[word]}{quoted}." + effect(step)
    if word == "induction":
        var = re.split(r"\s+(?:with|using|generalizing)\b", args)[0].strip()
        lead = f"We argue by induction on {math(var)}."
        return lead if _has_cases(step) else lead + effect(step)
    if word in ("|", "case", "next"):
        name = "" if word == "next" else (args.split("=>")[0].split() or [""])[0]
        lead = f"**Case** {code(name)}." if name and name != "_" else "**Next case.**"
        if not step.before:
            return lead
        g = step.before[0]
        fresh = new_hyps(g, parent.before[0]) if parent and parent.before else list(g.hyps)
        if word != "next":
            # The names the case binds, in the order the source lists them
            # (a bound name may shadow an older variable of the same name).
            bound = [a for a in args.split("=>")[0].split()[1:] if a != "_"]
            latest = {h.name: h for h in g.hyps}
            fresh = [latest[a] for a in bound if a in latest] or fresh
        if fresh:
            lead += f" Here {hyp_list(fresh)}."
        return lead + f" We must show {math(g.target)}."
    if word == "·":
        return f"We show {math(step.before[0].target)}." if step.before else "Next goal."
    if word in ("obtain", "rcases", "cases", "match"):
        if word == "obtain" and ":=" in text:
            src = text.split(":=", 1)[1].strip()
        else:
            src = re.split(r"\s+with\b", args)[0].strip()
        if goals is not None and len(goals) == 1:
            return f"Decompose {code(src)}." + effect(step)
        lead = f"Consider the cases of {code(src)}."
        return lead if _has_cases(step) else lead + effect(step)
    if word == "constructor":
        return "Split the goal into its parts." + effect(step)
    if word in ("exists", "use", "existsi"):
        return "Take the witness " + join_and([math(a.strip()) for a in _split_commas(args)]) \
            + "." + effect(step)
    if word in ("have", "haveI", "replace", "obtain"):
        fresh = new_hyps(goals[0], step.before[0]) if goals else []
        if len(fresh) == 1:
            lead = f"We claim {hyp_list(fresh)}"
            if step.children:
                return lead + ":"
            m = re.search(r":=\s*(.+)$", text, re.S)
            return lead + (f", by {code(m.group(1))}." if m else ".")
        return f"Run {code(text)}." + effect(step)
    if word == "show":
        g = goals[0] if goals else None
        return f"We must show {math(g.target if g else args)}."
    if word in ("unfold", "delta"):
        return "Unfold the definition of " + join_and([code(a) for a in args.split(" at ")[0].split()]) \
            + "." + effect(step)
    if word in ("left", "right"):
        return f"We prove the {word} alternative." + effect(step)
    if word == "exfalso":
        return f"It suffices to derive a contradiction{quoted}."
    if word in ("by_contra", "by_contra!"):
        return f"Suppose the contrary{quoted}." + effect(step)
    if word == "by_cases":
        return f"Distinguish two cases{quoted}." + effect(step, target=False)
    if word == "refine" or word == "refine'":
        return f"Refine the goal with {code(args)}." + effect(step)
    if word == "specialize":
        return f"Specialise{quoted}." + effect(step)
    if word == "subst":
        return f"Substitute{quoted}." + effect(step)
    if word in ("funext", "ext"):
        return f"By extensionality{quoted}." + effect(step)
    if word == "calc":
        return "We compute a chain of relations" + (":" if step.children else f"{quoted}.") \
            + ("" if step.children else effect(step))
    if word == "exact":
        return f"Run {code(text)}." + effect(step)
    return f"Run {code(text)}." + effect(step)


def _has_cases(step: Step) -> bool:
    return bool(step.children)


def _split_commas(s: str) -> list[str]:
    out, depth, cur = [], 0, ""
    for c in s:
        depth += c in "([{⟨"
        depth -= c in ")]}⟩"
        if c == "," and depth == 0:
            out.append(cur)
            cur = ""
        else:
            cur += c
    return [x for x in out + [cur] if x.strip()]


def statement(hyps: list[Hyp], conclusion: str) -> str:
    """"Let ... Assume ... Then ..." from a list of hypotheses and a goal."""
    def assumed(h: Hyp) -> bool:
        return h.is_prop and h.binder == "default"

    parts = []
    i = 0
    while i < len(hyps):
        j = i
        while j < len(hyps) and assumed(hyps[j]) == assumed(hyps[i]):
            j += 1
        group = hyp_list(hyps[i:j], binders=True)
        parts.append(f"Assume {group}." if assumed(hyps[i]) else f"Let {group}.")
        i = j
    parts.append(("Then " if hyps else "We have ") + math(conclusion) + ".")
    return " ".join(parts)


def initial_goal(d: Decl) -> tuple[list[Hyp], str]:
    """Hypotheses and goal as the proof starts, or the fully opened type."""
    top = [s for s in d.steps if s.depth == 0 and s.before]
    if top and top[0].start >= d.body_start:
        g = top[0].before[0]
        return g.hyps, g.target
    return d.binders, d.conclusion


def label_for(d: Decl, source: str) -> str:
    if re.match(r"(?:@\[[^\]]*\]\s*)*(?:\w+\s+)*lemma\b", source[d.code_start:d.code_start + 80]):
        return "Lemma"
    if d.kind == "def" and re.match(r"(?:@\[[^\]]*\]\s*)*instance\b", source[d.code_start:d.code_start + 80]):
        return "Instance"
    if d.kind == "def" and d.is_prop:
        return "Theorem"
    return THEOREM_LABELS.get(d.kind, "Definition")


def _span(source: str, a: int, b: int) -> list[tuple[int, int]]:
    chunk = source[a:b]
    lead = len(chunk) - len(chunk.lstrip())
    trimmed = chunk.strip()
    return [(a + lead, a + lead + len(trimmed))] if trimmed else []


def build_paper(doc: LeanDoc) -> Paper:
    """The paper for a Lean file: a flat list of blocks, each linked to its code."""
    src = doc.source
    blocks: list[Block] = []
    if doc.title:
        blocks.append(Block("title", "title", doc.title, provenance="author",
                            segs=[doc.intro_span] if doc.intro_span else []))
    if doc.intro:
        blocks.append(Block("intro", "prose", doc.intro, provenance="author",
                            segs=[doc.intro_span] if doc.intro_span else []))
    glue = _glue(doc)
    if 0 in glue:
        blocks.append(glue.pop(0))
    for k, d in enumerate(doc.decls):
        if k in glue:
            blocks.append(glue[k])
        label = label_for(d, src)
        proves = d.kind in ("theorem", "example") or (d.kind == "def" and d.is_prop and d.steps)
        blocks.append(Block(d.id, "decl", "", decl=d.id, label=label, name=d.name, provenance="lean"))
        if d.doc:
            blocks.append(Block(f"{d.id}.doc", "prose", d.doc, decl=d.id, provenance="author",
                                segs=_span(src, d.start, d.code_start)))
        if not proves:
            blocks.append(Block(f"{d.id}.code", "code", src[d.code_start:d.stop], decl=d.id,
                                provenance="lean", segs=_span(src, d.code_start, d.stop)))
            continue
        hyps, concl = initial_goal(d)
        blocks.append(Block(f"{d.id}.stmt", "statement", statement(hyps, concl), decl=d.id,
                            segs=_span(src, d.code_start, d.body_start)))
        blocks.append(Block(f"{d.id}.proof", "proof", "", decl=d.id))
        index = {s.id: s for s in d.steps}
        top = [s for s in d.steps if s.depth == 0]
        if not top or top[0].start < d.body_start or _term_gap(src, d, top):
            body = src[d.body_start:d.stop]
            blocks.append(Block(f"{d.id}.term", "step", "The proof is the term " + code(
                re.sub(r"^\s*:=\s*", "", body)) + ".", decl=d.id,
                segs=_own(src, d.body_start, d.stop, top)))
        for s in d.steps:
            blocks.append(Block(s.id, "step", sentence(s, index.get(s.parent)), depth=s.depth,
                                segs=list(s.segs), step=s.id, decl=d.id))
        blocks.append(Block(f"{d.id}.qed", "qed", "", decl=d.id))
    if len(doc.decls) in glue and doc.decls:
        blocks.append(glue[len(doc.decls)])
    return Paper(blocks=blocks, lean=src)


def _glue(doc: LeanDoc) -> dict[int, Block]:
    """Top-level Lean that belongs to no declaration: `module`, imports, `open`,
    `namespace ... end`, `variable`.  A paper has to carry these lines or the
    file cannot be rebuilt from it.  Keyed by the index of the declaration
    they precede; comments are left out."""
    src = doc.source
    masked = re.sub(r"/-.*?-/", lambda m: re.sub(r"[^\n]", " ", m.group()), src, flags=re.S)
    masked = re.sub(r"--.*", lambda m: " " * len(m.group()), masked)
    bounds = [0] + [x for d in doc.decls for x in (d.start, d.stop)] + [len(src)]
    out: dict[int, Block] = {}
    for k in range(0, len(bounds), 2):
        a, b = bounds[k], bounds[k + 1]
        segs, pos = [], a
        for line in masked[a:b].split("\n"):
            stripped = line.strip()
            if stripped:
                start = pos + (len(line) - len(line.lstrip()))
                segs.append((start, start + len(stripped)))
            pos += len(line) + 1
        if segs:
            i = k // 2
            out[i] = Block("pre" if i == 0 else f"g{i}", "code",
                           "\n".join(src[x:y] for x, y in segs), label="glue",
                           provenance="lean", segs=segs)
    return out


def _term_gap(src: str, d: Decl, top: list[Step]) -> bool:
    """True when the proof is a term that merely contains tactic blocks."""
    between = src[d.body_start:top[0].start]
    return bool(re.sub(r"^\s*:=\s*by\s*$", "", between.strip()))


def _own(src: str, a: int, b: int, top: list[Step]) -> list[tuple[int, int]]:
    segs, cur = [], a
    for s in sorted(top, key=lambda s: s.start):
        segs += _span(src, cur, s.start)
        cur = s.stop
    return segs + _span(src, cur, b)
