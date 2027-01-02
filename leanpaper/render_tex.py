"""Paper blocks -> a LaTeX article, and back.

Output uses the standard ``amsthm`` environments (``theorem``, ``lemma``,
``definition``, ``proof``) with one ``\\item`` per proof step, and marks every
block with a comment ``% lp:ID``.  Lean code and names are set with ``\\verb``,
so the file needs a Unicode engine (XeLaTeX or LuaLaTeX) when the Lean source
contains characters such as ``⟨`` or ``←``.

The parser accepts that layout and, more loosely, any article that states
results in theorem-like environments followed by ``proof`` environments.  A
proof without a list is split into sentences, one step each.
"""

from __future__ import annotations

import re

from . import papermap
from .ir import Block, Paper
from .render_md import _owners

ENVS = {"Theorem": "theorem", "Lemma": "lemma", "Example": "example", "Definition": "definition",
        "Axiom": "axiom", "Instance": "definition", "Proposition": "proposition",
        "Corollary": "corollary"}
LABELS = {v: k for k, v in ENVS.items() if k != "Instance"}
_SPECIAL = {"#": r"\#", "%": r"\%", "&": r"\&", "_": r"\_", "{": r"\{", "}": r"\}",
            "~": r"\textasciitilde{}", "^": r"\textasciicircum{}", "\\": r"\textbackslash{}"}
_INLINE = re.compile(r"(``\s?.+?\s?``|`[^`]+`|\$[^$]+\$)")
ANCHOR = re.compile(r"%\s*lp:([\w.]+)")

PREAMBLE = r"""\documentclass{article}
\usepackage{amsmath,amssymb,amsthm,mathtools}
\usepackage{iftex}
\ifPDFTeX\usepackage[utf8]{inputenc}\else\usepackage{fontspec}\setmonofont{DejaVu Sans Mono}\fi
\newtheorem{theorem}{Theorem}
\newtheorem{lemma}[theorem]{Lemma}
\newtheorem{proposition}[theorem]{Proposition}
\newtheorem{corollary}[theorem]{Corollary}
\theoremstyle{definition}
\newtheorem{definition}[theorem]{Definition}
\newtheorem{example}[theorem]{Example}
\newtheorem{axiom}[theorem]{Axiom}
"""


def escape(text: str) -> str:
    return "".join(_SPECIAL.get(c, c) for c in text)


def verb(code: str) -> str:
    for d in "|!+@/;=":
        if d not in code:
            return rf"\verb{d}{code}{d}"
    return r"\texttt{" + escape(code) + "}"


def inline_to_tex(text: str) -> str:
    """Markdown inline text (code, math, bold, emphasis) to LaTeX."""
    out = []
    for part in _INLINE.split(text):
        if not part:
            continue
        if part.startswith("``"):
            out.append(verb(part[2:-2].strip()))
        elif part.startswith("`"):
            out.append(verb(part[1:-1]))
        elif part.startswith("$"):
            out.append(part)
        else:
            t = escape(part)
            t = re.sub(r"\*\*(.+?)\*\*", r"\\textbf{\1}", t)
            t = re.sub(r"\*(.+?)\*", r"\\emph{\1}", t)
            out.append(t)
    return "".join(out)


def inline_to_md(text: str) -> str:
    """The reverse of ``inline_to_tex``, tolerant of hand-written LaTeX."""
    out, i = [], 0
    pattern = re.compile(
        r"\\verb(?P<d>[^A-Za-z\s])(?P<verb>.*?)(?P=d)|\$(?P<m1>[^$]+)\$|\\\((?P<m2>.+?)\\\)"
        r"|\\texttt\{(?P<tt>(?:[^{}]|\\[{}])*)\}", re.S)
    for m in pattern.finditer(text):
        out.append(_plain(text[i:m.start()]))
        if m.group("verb") is not None:
            v = m.group("verb")
            out.append(f"`` {v} ``" if "`" in v else f"`{v}`")
        elif m.group("tt") is not None:
            out.append("`" + _unescape(m.group("tt")) + "`")
        else:
            out.append("$" + (m.group("m1") or m.group("m2")).strip() + "$")
        i = m.end()
    out.append(_plain(text[i:]))
    return re.sub(r"[ \t]+", " ", "".join(out)).strip()


def _unescape(t: str) -> str:
    t = t.replace(r"\textbackslash{}", "\\").replace(r"\textasciitilde{}", "~")
    t = t.replace(r"\textasciicircum{}", "^")
    return re.sub(r"\\([#%&_{}])", r"\1", t)


def _plain(t: str) -> str:
    t = re.sub(r"\\textbf\{((?:[^{}]|\\[{}])*)\}", r"**\1**", t)
    t = re.sub(r"\\(?:emph|textit)\{((?:[^{}]|\\[{}])*)\}", r"*\1*", t)
    t = re.sub(r"\\(?:label|ref|cite|eqref)\{[^}]*\}", "", t)
    t = t.replace("~", " ").replace(r"\\", " ")
    return _unescape(t)


def render(paper: Paper, anchors: bool = True, footer: bool = True) -> str:
    out = [PREAMBLE]
    title = next((b for b in paper.blocks if b.kind == "title"), None)

    def tag(b: Block) -> str:
        return f" % lp:{b.id}" if anchors else ""

    if title:
        out.append(r"\title{" + inline_to_tex(title.text) + "}" + tag(title))
        out.append(r"\date{}")
    out.append(r"\begin{document}")
    if title:
        out.append(r"\maketitle")
    out.append("")
    env = None
    depth = -1

    def close_lists(to: int):
        nonlocal depth
        while depth > to:
            out.append("  " * depth + r"\end{itemize}")
            depth -= 1

    def close_env():
        nonlocal env
        if env:
            out.append(rf"\end{{{env}}}")
            out.append("")
            env = None

    for b in paper.blocks:
        if b.kind == "title":
            continue
        if b.kind == "decl":
            close_lists(-1)
            close_env()
            env = ENVS.get(b.label or "Theorem", "theorem")
            out.append(rf"\begin{{{env}}}[{verb(b.name or '')}]" + tag(b))
        elif b.kind == "prose":
            for k, para in enumerate(re.split(r"\n\s*\n", b.text.strip())):
                out.append(inline_to_tex(" ".join(para.split())) + (tag(b) if k == 0 else ""))
                out.append("")
        elif b.kind == "statement":
            out.append(inline_to_tex(b.text) + tag(b))
            close_env()
        elif b.kind == "code" and b.label == "glue":
            close_lists(-1)
            close_env()
            if anchors:
                out.append(f"% lp:{b.id}")
            out += [r"\begin{verbatim}", b.text.rstrip(), r"\end{verbatim}", ""]
        elif b.kind == "code":
            if anchors:
                out.append(f"% lp:{b.id}")
            out += [r"\begin{verbatim}", b.text.rstrip(), r"\end{verbatim}"]
            close_env()
        elif b.kind == "proof":
            close_env()
            out.append(r"\begin{proof}" + tag(b))
        elif b.kind == "step":
            close_lists(b.depth)
            while depth < b.depth:
                depth += 1
                out.append("  " * depth + r"\begin{itemize}")
            out.append("  " * depth + r"\item " + inline_to_tex(b.text) + tag(b))
        elif b.kind == "qed":
            close_lists(-1)
            out.append(r"\end{proof}" + tag(b))
            out.append("")
    close_lists(-1)
    close_env()
    if footer and anchors:
        out.append(f"%% {papermap.MARK} {papermap.encode(paper)}")
    out.append(r"\end{document}")
    return "\n".join(out) + "\n"


_ENV = re.compile(r"\\begin\{(theorem|lemma|proposition|corollary|definition|example|axiom|proof|"
                  r"verbatim|lstlisting)\}(?:\[(.*?)\])?", re.S)


def _strip_comments(t: str) -> str:
    return re.sub(r"(?<!\\)%.*", "", t)


def parse(text: str) -> tuple[Paper, dict | None]:
    """LaTeX -> blocks, plus the footer map if the paper carries one."""
    pmap = papermap.find(text)
    blocks: list[Block] = []
    auto = 0

    def line_of(pos: int) -> int:
        return text.count("\n", 0, pos) + 1

    def add(kind: str, raw: str, pos: int, code: bool = False, **kw) -> Block:
        nonlocal auto
        ids = ANCHOR.findall(raw)
        body = raw if code else inline_to_md(" ".join(_strip_comments(raw).split()))
        auto += 1
        b = Block(ids[0] if ids else f"n{auto}", kind, body, paper_line=line_of(pos),
                  provenance="author", **kw)
        b._anchored = bool(ids)  # type: ignore[attr-defined]
        blocks.append(b)
        return b

    m = re.search(r"\\title\{((?:[^{}]|\{[^{}]*\})*)\}([^\n]*)", text)
    if m:
        add("title", m.group(1) + " " + m.group(2), m.start())
    start = text.find(r"\begin{document}")
    pos = start + len(r"\begin{document}") if start >= 0 else 0
    end = text.find(r"\end{document}")
    end = end if end >= 0 else len(text)
    pending_code_id = None

    def prose(chunk: str, at: int):
        nonlocal pending_code_id
        offset = 0
        for para in re.split(r"\n\s*\n", chunk):
            where = at + offset
            offset += len(para) + 2
            ids = ANCHOR.findall(para)
            clean = _strip_comments(para).replace(r"\maketitle", "").strip()
            if not clean:
                if ids:
                    pending_code_id = ids[-1]
                continue
            add("prose", para.replace(r"\maketitle", ""), where)

    while pos < end:
        m = _ENV.search(text, pos, end)
        if not m:
            prose(text[pos:end], pos)
            break
        prose(text[pos:m.start()], pos)
        env = m.group(1)
        close = text.find(rf"\end{{{env}}}", m.end())
        close = close if close >= 0 else end
        body = text[m.end():close]
        head_line = text[m.end():text.find("\n", m.end()) if "\n" in text[m.end():] else end]
        if env in ("verbatim", "lstlisting"):
            b = add("code", body.strip("\n"), m.start(), code=True)
            b.label = "glue"  # verbatim outside any theorem-like environment
            if pending_code_id:
                b.id, b._anchored = pending_code_id, True  # type: ignore[attr-defined]
            pending_code_id = None
        elif env == "proof":
            b = add("proof", head_line if ANCHOR.search(head_line) else "", m.start())
            b.text = ""
            _proof(body, m.end(), add)
            tail = text[close:text.find("\n", close) if "\n" in text[close:] else end]
            q = add("qed", tail, close)
            q.text = ""
        else:
            b = add("decl", head_line if ANCHOR.search(head_line) else "", m.start())
            name = inline_to_md(m.group(2) or "").strip("`* ")
            b.text, b.label, b.name = "", LABELS.get(env, "Theorem"), name or None
            inner = re.search(r"\\begin\{(verbatim|lstlisting)\}(.*?)\\end\{\1\}", body, re.S)
            stmt = body[:inner.start()] if inner else body
            stmt = stmt[len(head_line):] if ANCHOR.search(head_line) else stmt
            paras = [q for q in re.split(r"\n\s*\n", stmt) if _strip_comments(q).strip()]
            at = m.end()
            for k, para in enumerate(paras):
                last = k == len(paras) - 1
                kind = "statement" if last and not (env in ("definition", "axiom") and inner) else "prose"
                add(kind, para, at + stmt.find(para))
            if inner:
                ids = ANCHOR.findall(body[:inner.start()])
                c = add("code", inner.group(2).strip("\n"), m.end() + inner.start(), code=True)
                code_ids = [x for x in ids if x.endswith(".code")]
                if code_ids:
                    c.id, c._anchored = code_ids[-1], True  # type: ignore[attr-defined]
        pos = close + len(rf"\end{{{env}}}")
    _owners(blocks)
    return Paper(blocks=blocks, lean=(pmap or {}).get("lean", "")), pmap


def _proof(body: str, base: int, add) -> None:
    """Proof steps: list items if the proof has lists, otherwise sentences."""
    tokens = list(re.finditer(r"\\begin\{(?:itemize|enumerate)\}|\\end\{(?:itemize|enumerate)\}|\\item\b",
                              body))
    if not tokens:
        for sent, at in _sentences(body):
            add("step", sent, base + at, depth=0)
        return
    depth = -1
    for k, t in enumerate(tokens):
        if t.group().startswith(r"\begin"):
            depth += 1
        elif t.group().startswith(r"\end"):
            depth -= 1
        else:
            stop = tokens[k + 1].start() if k + 1 < len(tokens) else len(body)
            add("step", body[t.end():stop], base + t.start(), depth=max(depth, 0))


def _sentences(body: str):
    """Split running prose into sentences without cutting inside math or code."""
    clean_start = 0
    depth_math = False
    i, start = 0, 0
    out = []
    while i < len(body):
        c = body[i]
        if c == "$":
            depth_math = not depth_math
        elif body.startswith(r"\verb", i):
            d = body[i + 5:i + 6]
            j = body.find(d, i + 6)
            i = j if j > 0 else i
        elif c == "." and not depth_math and (i + 1 == len(body) or body[i + 1].isspace()):
            out.append((body[start:i + 1], start))
            start = i + 1
        i += 1
    if _strip_comments(body[start:]).strip():
        out.append((body[start:], start))
    return [(s, at) for s, at in out if _strip_comments(s).strip()]
