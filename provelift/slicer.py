"""Cut one paragraph out of a real program as a subprogram that can be checked.

Production programs wrap their rules in file, screen and database code that the
checker does not model. A slice holds one paragraph, whatever it performs, and
the data they touch, all of it in LINKAGE: every value the surrounding program
could have left there is an input, and everything the slice leaves is compared.

A slice ends where the program first reaches outside itself (a file, CICS, SQL,
a CALL), because what happens there is unknown. STOPPED-AT then holds the
number of that step, so a proof says: up to the first outside step both
versions agree on all data, and they reach the same step. 0 is a normal end.
"""
from __future__ import annotations

import random
import re
from pathlib import Path

from . import check, cobol
from .cobol import VERBS, Unsupported

_QUOTED = re.compile(r""""[^"]*"|'[^']*'""")
_OUTSIDE = ("ACCEPT", "CALL", "CANCEL", "CLOSE", "DELETE", "EXEC", "MERGE", "OPEN", "READ",
            "RELEASE", "RETURN", "REWRITE", "SORT", "START", "STOP", "UNLOCK", "WRITE")
_STEP = re.compile(r"(?<![\w-])(" + "|".join(_OUTSIDE) + r")(?![\w-])", re.I)
_NEXT = re.compile(r"(?<![\w-])(" + "|".join(sorted({*_OUTSIDE, *VERBS})) +
                   r"|ELSE|WHEN|END-[A-Z]+)(?![\w-])|\.(?=\s|$)", re.I)
_HEAD = re.compile(r"^ {0,3}([A-Z0-9][\w-]*)(\s+SECTION)?\s*\.(?=\s|$)", re.I | re.M)


def free(source: str) -> str:
    """Fixed-format source (columns 8 to 72) as free format, without comments."""
    lines = source.expandtabs().split("\n")
    if not any(re.match(r".{6} (IDENTIFICATION|ID) +DIVISION", x, re.I) for x in lines):
        return re.sub(r"(?m)^\s*\*>.*", "", source)
    out = []
    for x in lines:
        mark, text = x[6:7], x[7:72].rstrip()
        if mark in ("*", "/", "D", "d", "$"):
            continue
        if mark == "-" and out:
            text, last = text.lstrip(), _QUOTED.sub("", out[-1])
            if '"' in last or "'" in last:  # an open literal runs to column 72
                out[-1], text = out[-1].ljust(65), text[1:]
            out[-1] += text
            continue
        out.append(text)
    return "\n".join(out)


def expand(source: str, folders, depth=0) -> str:
    """Replace COPY statements by the members found in `folders`."""
    source = re.sub(r"\bEXEC\s+SQL\s+INCLUDE\s+([\w-]+)\s+END-EXEC\s*\.?", r"COPY \1.",
                    source, flags=re.I)
    source = re.sub(r"\bEXEC\s+SQL\b.*?\bEND-EXEC\s*\.?", "", source, flags=re.I | re.S)
    def member(m):
        name = m[1].strip("'\"").upper()
        for d in folders:
            for p in sorted(Path(d).rglob("*")):
                if p.stem.upper() == name and p.suffix.lower() in (".cpy", ".dcl", ".cbl", ""):
                    text = p.read_text(errors="replace")
                    return expand(_copybook(text), folders, depth + 1) if depth < 9 else ""
        return ""  # an item it would have declared is then an unknown name
    plain = re.compile(r"\bCOPY\s+([\w-]+|'[\w-]+'|\"[\w-]+\")\s*\.", re.I)
    return plain.sub(member, source)


def _copybook(text):
    """Copybooks have no IDENTIFICATION DIVISION to tell the format by."""
    rows = [x for x in text.expandtabs().split("\n") if x.strip()]
    fixed = sum(bool(re.match(r"[\d ]{6}[ */D-]", x)) for x in rows) > .9 * len(rows)
    if not fixed:
        return free(text)
    return free("       IDENTIFICATION DIVISION.\n" + text).partition("\n")[2]


def _straight(before):
    """Whether control surely gets past `before` into what follows it."""
    sentence = re.split(r"\.(?=\s|$)", before)[-1].upper()
    words = re.findall(r"[A-Z0-9][\w-]*", sentence)
    if {"ERROR", "INVALID", "EXCEPTION", "OVERFLOW", "UNTIL", "VARYING", "TIMES"} & set(words):
        return False
    return all(words.count(w) == words.count("END-" + w) for w in ("IF", "EVALUATE"))


def _blank(text):
    """text with the inside of literals blanked out, at unchanged positions."""
    return _QUOTED.sub(lambda m: '"' + " " * (len(m[0]) - 2) + '"', text)


class Source:
    """A program cut into paragraphs and data records."""

    def __init__(self, source: str, folders=()):
        text = free(source)
        parts = re.split(r"\bPROCEDURE\s+DIVISION\b[^.]*\.", text, maxsplit=1, flags=re.I)
        if len(parts) != 2:
            raise Unsupported("no PROCEDURE DIVISION")
        m = re.search(r"PROGRAM-ID\s*\.\s*([\w-]+)", text, re.I)
        self.name = m[1].upper() if m else "PROGRAM"
        self.roots = cobol.data_items(expand(parts[0], folders))
        self.paras, self.sections = {}, {}
        body, heads, section = parts[1], [], None
        for h in _HEAD.finditer(body):
            if h[1].upper() not in VERBS and not h[1].upper().startswith("END-"):
                heads.append(h)
        for h, after in zip(heads, [*heads[1:], None]):
            name = h[1].upper()
            if h[2]:
                section = self.sections.setdefault(name, [])
            elif section is not None:
                section.append(name)
            self.paras[name] = body[h.end():after.start() if after else len(body)].strip()
        self.order = list(self.paras)
        # How the program itself performs a paragraph: up to which other one.
        self.upto = {a.upper(): b.upper() for a, b in re.findall(
            r"\bPERFORM\s+([\w-]+)\s+(?:THRU|THROUGH)\s+([\w-]+)", _blank(body), re.I)}

    def _span(self, first, last):
        for name in (first, last):
            if name not in self.paras:
                raise Unsupported(f"unknown paragraph {name}")
        if first in self.sections or last in self.sections:
            raise Unsupported("PERFORM of a SECTION in a slice")
        i, j = self.order.index(first), self.order.index(last)
        return self.order[i:j + 1]

    def slice(self, first, last=None) -> str:
        """COBOL source of a subprogram that does `PERFORM first THRU last`.

        Without `last`, the range the program itself uses for `first`.
        """
        first = first.upper()
        last = last.upper() if last else self.upto.get(first, first)
        todo, need, self.steps = [self._span(first, last)], set(), []
        code = {n: self._until_outside(n) for n in todo[0]}
        while todo:
            for name in todo.pop():
                if name in need:
                    continue
                need.add(name)
                if name not in code:
                    code[name] = self._stop(name) if self._outside(name) else self.paras[name]
                text = _blank(code[name])
                for m in re.finditer(r"\bPERFORM\s+([\w-]+)(?:\s+(?:THRU|THROUGH)\s+([\w-]+))?",
                                     text, re.I):
                    if m[1].upper() in self.paras:
                        todo.append(self._span(m[1].upper(), (m[2] or m[1]).upper()))
        code = "\n".join(f"{n}.\n    {code[n]}" for n in self.order if n in need)
        keep, conds = self._data(_QUOTED.sub(" ", code))
        records = [r for r in self.roots if r in keep]
        if not records:
            raise Unsupported("touches no data")
        link = _declare(records, keep, conds)
        using = [r.name for r in records if "REDEFINES" not in r.clauses]
        if self.steps:
            link.append("01 STOPPED-AT PIC 9(3).")
            using.append("STOPPED-AT")
        link, using = "\n".join(link), "\n    ".join(using)
        note = "".join(f"*> STOPPED-AT {i}: {s}\n" for i, s in enumerate(self.steps, 1))
        name = re.sub(r"[^A-Z0-9]", "", self.name)[:6] + "SL"
        start = "    MOVE 0 TO STOPPED-AT\n" if self.steps else ""
        return (f"{note}IDENTIFICATION DIVISION.\nPROGRAM-ID. {name} IS INITIAL.\n"
                f"DATA DIVISION.\nLINKAGE SECTION.\n{link}\n"
                f"PROCEDURE DIVISION USING\n    {using}.\n"
                f"SLICE-MAIN.\n{start}    PERFORM {first}{f' THRU {last}' if last != first else ''}\n"
                f"    GOBACK.\n{code}\n")

    def _stop(self, what):
        self.steps.append(what)
        return f"MOVE {len(self.steps)} TO STOPPED-AT GOBACK."

    def _outside(self, name, seen=()):
        """Whether the paragraph, or one it performs, reaches outside."""
        text = _blank(self.paras[name])
        return bool(_STEP.search(text)) or any(
            self._outside(m.upper(), (*seen, name))
            for m in re.findall(r"\bPERFORM\s+([\w-]+)", text, re.I)
            if m.upper() in self.paras and m.upper() not in (*seen, name))

    def _until_outside(self, name):
        """The paragraph with each outside statement replaced by a stop.

        Code after a stop never runs, so only its shape matters: a cut that
        takes too little or too much leaves source that does not parse.
        """
        text, out, at = self.paras[name], [], 0
        plain = _blank(text)
        while m := _STEP.search(plain, at):
            verb = m[1].upper()
            stop = _NEXT.search(plain, m.end())
            stop = stop.start() if stop else len(plain)
            sentence = re.compile(r"\.(?=\s|$)").search(plain, m.end())
            limit = sentence.start() if sentence else len(plain)
            end = re.compile(rf"(?<![\w-])END-{verb}(?![\w-])", re.I).search(plain, m.end(), limit)
            again = re.compile(rf"(?<![\w-]){verb}(?![\w-])", re.I).search(plain, m.end(), limit)
            if end and not (again and again.start() < end.start()):
                stop = end.end()
            what = " ".join(text[m.start():stop].split())[:60]
            out += [text[at:m.start()], self._stop(what)[:-1], " "]
            at = stop
            if _straight(plain[:m.start()]):
                return "".join(out) + "."  # the rest of the paragraph never runs
        return "".join(out) + text[at:]

    def _data(self, code):
        """Items and condition-names that code mentions, with all they rest on."""
        words = re.findall(r"[A-Z0-9][\w-]*", code.upper())
        seen, keep, conds = set(words), set(), set()
        owners = {}
        for w, q in re.findall(r"([A-Z0-9][\w-]*)\s+(?:OF|IN)\s+([A-Z0-9][\w-]*)", code.upper()):
            owners.setdefault(w, set()).add(q)
        for i, w in enumerate(words):
            if w in owners and (i + 1 >= len(words) or words[i + 1] not in ("OF", "IN")):
                owners[w].add(None)

        def up(it):
            while it is not None and it not in keep:
                keep.add(it)
                base = it.clauses.get("REDEFINES")
                if base:
                    for s in (it.parent.children if it.parent else self.roots):
                        if s.name == base:
                            whole(s)
                it = it.parent

        def whole(it):
            up(it)
            for c in it.children:
                whole(c)

        def visit(it):
            of = owners.get(it.name, {None})
            if it.name in seen and not it.filler and \
                    (None in of or of & set(it.path[1:])):
                whole(it)
            if set(it.clauses.get("INDEXED", ())) & seen:
                up(it)
            for name, _ in it.conds:
                if name in seen:
                    whole(it)
                    conds.add((it, name))
            for c in it.children:
                visit(c)
        for r in self.roots:
            visit(r)
        return keep, conds


def _declare(items, keep, conds, depth=0):
    out = []
    for it in items:
        if it not in keep:
            continue
        c, line = it.clauses, f"{'  ' * depth}{2 * depth + 1:02d} {it.name}"
        if "OTHER" in c:
            raise Unsupported(f"data clause {c['OTHER']} on {it.name}")
        for key in ("REDEFINES", "PIC", "USAGE"):
            if key in c:
                line += f" {key} {c[key]}"
        if "OCCURS" in c:
            line += f" OCCURS {c['OCCURS']} TIMES"
        if "INDEXED" in c:
            line += " INDEXED BY " + " ".join(c["INDEXED"])
        out.append(line + ".")
        out += [f"{'  ' * depth}  88 {n} VALUE {v}." for n, v in it.conds if (it, n) in conds]
        out += _declare(it.children, keep, conds, depth + 1)
    return out


def _acts(prog, tries=40):
    """Whether it changes any data besides STOPPED-AT, on some sampled input."""
    some = False
    for row in check.sample(prog, tries, random.Random(0)):
        try:
            out = check.eval_cobol(prog, row)
        except cobol.Undefined:
            continue
        some = True
        if any(out[n] != v for n, v in row.items() if n != "STOPPED-AT"):
            return True
    if not some:
        raise Unsupported("no sampled input has a defined result")
    return False


def survey(source: str, folders=()):
    """{paragraph: None if its slice can be read and does something, else why not}."""
    src, out = Source(source, folders), {}
    for name in src.paras:
        if name in src.sections or not re.sub(r"\b(EXIT|CONTINUE)\b|[.\s]", "", src.paras[name]):
            continue  # nothing in it to check
        try:
            prog = cobol.parse(src.slice(name))
            if not _acts(prog):
                raise Unsupported("nothing to compare before the first outside step")
            _, domain, inputs = check.symbols(prog)
            check.cobol_term(prog, inputs, domain)  # what a proof will need
            out[name] = None
        except (Unsupported, check.OutOfScope) as e:
            out[name] = str(e)
    return out
