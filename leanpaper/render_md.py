"""Paper blocks -> Markdown with LaTeX math, and back.

The layout is fixed so that the parser below can read it without guessing:

    # Title
    ## Theorem 2 (`name`)
    **Statement.** ...
    **Proof.**
    - one list item per proof step, nested for cases
    ∎

Each block ends with an invisible anchor ``<!-- lp:ID -->`` naming the block.
A paper written by hand in the same layout, without anchors, parses just as
well; its blocks simply have no ids yet.
"""

from __future__ import annotations

import re

from . import papermap
from .ir import Block, Paper

ANCHOR = re.compile(r"\s*<!-- lp:([\w.]+) -->")
_STRUCTURED = re.compile(r"^\s*(?:[#>*+-]|\d+[.)]|```|\*\*(?:Statement|Proof))", re.M)
_HEADING = re.compile(r"^(?P<label>[A-Za-z]+)(?:\s+[\d.]+)?\.?(?:\s*\((?P<name>.+)\))?\s*$")


def render(paper: Paper, anchors: bool = True, footer: bool = True) -> str:
    out: list[str] = []
    numbers: dict[str, int] = {}
    n = 0

    def tag(b: Block) -> str:
        return f" <!-- lp:{b.id} -->" if anchors else ""

    for i, b in enumerate(paper.blocks):
        if b.kind == "title":
            out += [f"# {b.text}{tag(b)}", ""]
        elif b.kind == "prose":
            text = b.text.strip()
            if _STRUCTURED.search(text):
                # Author prose with its own headings or lists: quote it so it
                # cannot be mistaken for the paper's structure when read back.
                quoted = [("> " + ln).rstrip() for ln in text.split("\n")]
                quoted[-1] += tag(b)
                out += quoted + [""]
            else:
                out += [text + tag(b), ""]
        elif b.kind == "decl":
            n += 1
            numbers[b.id] = n
            out += [f"## {b.label} {n} (`{b.name}`){tag(b)}", ""]
        elif b.kind == "statement":
            out += [f"**Statement.** {b.text}{tag(b)}", ""]
        elif b.kind == "code":
            out += ["```lean glue" if b.label == "glue" else "```lean", b.text.rstrip(), "```"]
            if anchors:
                out.append(f"<!-- lp:{b.id} -->")
            out.append("")
        elif b.kind == "proof":
            out += [f"**Proof.**{tag(b)}", ""]
        elif b.kind == "step":
            out.append("  " * b.depth + "- " + b.text.replace("\n", " ") + tag(b))
        elif b.kind == "qed":
            if out and out[-1] != "":
                out.append("")
            out += [f"∎{tag(b)}", ""]
    text = "\n".join(out).rstrip() + "\n"
    if footer and anchors:
        text += f"\n<!-- {papermap.MARK} {papermap.encode(paper)} -->\n"
    return text


def parse(text: str) -> tuple[Paper, dict | None]:
    """Markdown -> blocks, plus the footer map if the paper carries one."""
    pmap = papermap.find(text)
    text = re.sub(r"<!--\s*" + re.escape(papermap.MARK) + r".*?-->", "", text, flags=re.S)
    blocks: list[Block] = []
    lines = text.split("\n")
    i = 0
    auto = 0

    def add(kind: str, body: str, line: int, **kw) -> Block:
        nonlocal auto
        ids = ANCHOR.findall(body)
        body = ANCHOR.sub("", body).strip()
        auto += 1
        b = Block(ids[-1] if ids else f"n{auto}", kind, body, paper_line=line + 1,
                  provenance="author", **kw)
        b._anchored = bool(ids)  # type: ignore[attr-defined]
        blocks.append(b)
        return b

    in_proof = False
    while i < len(lines):
        line = lines[i]
        stripped = line.strip()
        if not stripped:
            i += 1
            continue
        if stripped.startswith("```"):
            j = i + 1
            while j < len(lines) and not lines[j].strip().startswith("```"):
                j += 1
            body = "\n".join(lines[i + 1:j])
            b = add("code", "", i)
            b.text = body
            if "glue" in stripped[3:].split():
                b.label = "glue"
            i = j + 1
            if i < len(lines) and ANCHOR.fullmatch(lines[i].strip() or " "):
                b.id = ANCHOR.fullmatch(lines[i].strip()).group(1)
                b._anchored = True  # type: ignore[attr-defined]
                i += 1
            continue
        if ANCHOR.fullmatch(stripped):
            i += 1
            continue
        if stripped.startswith(">"):
            j, quoted = i, []
            while j < len(lines) and lines[j].lstrip().startswith(">"):
                quoted.append(re.sub(r"^\s*> ?", "", lines[j]))
                j += 1
            ids = ANCHOR.findall(quoted[-1])
            quoted[-1] = ANCHOR.sub("", quoted[-1])
            b = add("prose", "", i)
            b.text = "\n".join(quoted).strip()
            if ids:
                b.id, b._anchored = ids[-1], True  # type: ignore[attr-defined]
            i = j
            continue
        if stripped.startswith("# "):
            add("title", stripped[2:], i)
            in_proof = False
        elif stripped.startswith("##"):
            head = stripped.lstrip("#").strip()
            b = add("decl", head, i)
            m = _HEADING.match(b.text.replace("`", ""))
            b.label = m.group("label") if m else "Theorem"
            b.name = (m.group("name") if m and m.group("name") else None)
            b.text = ""
            in_proof = False
        elif re.match(r"\*\*Statement\.?\*\*\.?", stripped):
            body, i = _paragraph(lines, i)
            add("statement", re.sub(r"^\*\*Statement\.?\*\*\.?\s*", "", body), i)
            continue
        elif re.match(r"\*\*Proof\.?\*\*\.?", stripped):
            rest = re.sub(r"^\*\*Proof\.?\*\*\.?\s*", "", stripped)
            b = add("proof", ANCHOR.sub("", rest) and "" or rest, i)
            b.text = ""
            in_proof = True
            if ANCHOR.sub("", rest).strip():
                add("step", ANCHOR.sub("", rest), i, depth=0)
        elif stripped.startswith(("∎", "□", "QED")):
            b = add("qed", stripped, i)
            b.text = ""
            in_proof = False
        elif re.match(r"\s*(?:[-*+]|\d+[.)])\s+", line):
            m = re.match(r"(\s*)(?:[-*+]|\d+[.)])\s+(.*)", line)
            body, j = m.group(2), i + 1
            while j < len(lines) and lines[j].strip() and not re.match(
                    r"\s*(?:[-*+]|\d+[.)])\s+|\s*(?:∎|□|#|```)", lines[j]):
                body += " " + lines[j].strip()
                j += 1
            add("step" if in_proof else "prose", body, i, depth=len(m.group(1).expandtabs(2)) // 2)
            i = j
            continue
        else:
            body, i = _paragraph(lines, i)
            add("step" if in_proof else "prose", body, i)
            continue
        i += 1
    _owners(blocks)
    return Paper(blocks=blocks, lean=(pmap or {}).get("lean", "")), pmap


def _paragraph(lines: list[str], i: int) -> tuple[str, int]:
    body = []
    while i < len(lines) and lines[i].strip() and not lines[i].lstrip().startswith(("#", "```")):
        if body and re.match(r"\s*(?:[-*+]|\d+[.)])\s+|\s*(?:∎|□)", lines[i]):
            break
        body.append(lines[i].strip())
        i += 1
    return " ".join(body), i


def _owners(blocks: list[Block]) -> None:
    """Give every block the id of the declaration heading it sits under."""
    current = None
    for b in blocks:
        if b.kind == "decl":
            current = b.id
            b.decl = b.id
        elif b.label == "glue":
            current = None  # top-level Lean between declarations belongs to none
        elif b.kind != "title" and current:
            b.decl = current
