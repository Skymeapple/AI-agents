"""Cut one paragraph out of a real program as a subprogram that can be checked.

Production programs wrap their rules in file, screen and database code that the
checker does not model. A slice holds one paragraph, whatever it performs, and
the data they touch, all of it in LINKAGE: every value the surrounding program
could have left there is an input, and everything the slice leaves is compared.

What happens outside the program (a file, CICS, SQL, a CALL, the clock) is unknown, and so
is what a performed paragraph leaves behind if it does such things or uses COBOL
that the checker does not know: each becomes
a `CALL "OUTSIDE"`, with its number in OUTSIDE-STEP. It is given all data of the
slice and may change any of it. A proof then says that both versions take the
same steps in the same order with the same data, however often and whatever they
answer. The paragraphs cut off this way are slices of their own. AT END, INVALID
KEY and the like stay in the slice, as an IF on OUTSIDE-RESULT.
"""
from __future__ import annotations

import re
from pathlib import Path

from . import check, cobol
from .cobol import VERBS, Unsupported

_QUOTED = re.compile(r""""[^"]*"|'[^']*'""")
_OUTSIDE = ("ACCEPT", "CALL", "CANCEL", "CLOSE", "DELETE", "EXEC", "MERGE", "OPEN", "READ",
            "RELEASE", "RETURN", "REWRITE", "SORT", "START", "STOP", "UNLOCK", "WRITE",
            r"MOVE(?=\s+FUNCTION\s+CURRENT-DATE(?![\w-]))")

def _verbs(*verbs):
    return re.compile(r"(?<![\w-])(" + "|".join(verbs) + r")(?![\w-])", re.I)


_PHRASE = re.compile(r"(?<![\w-])(NOT\s+)?((?:AT\s+)?END(?:-OF-PAGE)?|(?:AT\s+)?EOP|INVALID(?:\s+KEY)?"
                     r"|(?:ON\s+)?(?:EXCEPTION|OVERFLOW))(?![\w-])", re.I)
_NEST = re.compile(r"(?<![\w-])(IF|EVALUATE|ELSE|WHEN|END-[A-Z]+|PERFORM(?=\s+(?:UNTIL|VARYING|WITH"
                   r"|TEST|[\w-]+\s+TIMES)\b))(?![\w-])|\.(?=\s|$)", re.I)
_PERFORM = re.compile(r"\bPERFORM\s+([\w-]+)(?:\s+(?:THRU|THROUGH)\s+([\w-]+))?", re.I)
# CICS condition codes: nothing here says what they are, so they become data.
_RESP = re.compile(r"\bDFHRESP\s*\(\s*([A-Z0-9]+)\s*\)", re.I)
START = "PROGRAM-START"  # what comes before the first paragraph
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


def _blank(text):
    """text with the inside of literals blanked out, at unchanged positions."""
    return _QUOTED.sub(lambda m: '"' + " " * (len(m[0]) - 2) + '"', text)


_STEP = _verbs(*_OUTSIDE)


class Source:
    """A program cut into paragraphs and data records."""

    def __init__(self, source: str, folders=(), display=False):
        """With display, each DISPLAY is an outside step: what it shows then has
        to be the same, too. Otherwise a slice ignores it."""
        self.outside = _verbs(*_OUTSIDE, *(["DISPLAY"] if display else []))
        text = free(source)
        text = _RESP.sub(r"DFHRESP-\1", text)
        parts = re.split(r"\bPROCEDURE\s+DIVISION\b[^.]*\.", text, maxsplit=1, flags=re.I)
        if len(parts) != 2:
            raise Unsupported("no PROCEDURE DIVISION")
        m = re.search(r"PROGRAM-ID\s*\.\s*([\w-]+)", text, re.I)
        self.name = m[1].upper() if m else "PROGRAM"
        codes = sorted({c.upper() for c in re.findall(r"\bDFHRESP-[A-Z0-9]+", parts[1], re.I)})
        self.roots = cobol.data_items(expand(parts[0], folders)) + cobol.data_items(
            "DATA DIVISION.\nWORKING-STORAGE SECTION.\n" + "".join(f"01 {c} PIC S9(8) COMP.\n" for c in codes))
        self.readable = {}  # performed range -> whether the checker can follow it
        self.paras, self.sections = {}, {}
        body, heads, section = parts[1], [], None
        for h in _HEAD.finditer(body):
            if h[1].upper() not in VERBS and not h[1].upper().startswith("END-"):
                heads.append(h)
        if top := body[:heads[0].start() if heads else len(body)].strip():
            self.paras[START] = top
        for h, after in zip(heads, [*heads[1:], None]):
            name = h[1].upper()
            if h[2]:
                section = self.sections.setdefault(name, [])
            elif section is not None:
                section.append(name)
            self.paras[name] = body[h.end():after.start() if after else len(body)].strip()
        self.order = list(self.paras)
        if re.search(r"\bHANDLE\s+(CONDITION|AID)\b|\bWHENEVER\b", _blank(body), re.I):
            raise Unsupported("handlers that a later statement jumps to")
        # How the program itself performs a paragraph: up to which other one.
        self.upto = {a.upper(): b.upper() for a, b in re.findall(
            r"\bPERFORM\s+([\w-]+)\s+(?:THRU|THROUGH)\s+([\w-]+)", _blank(body), re.I)}

    def _span(self, first, last):
        for name in (first, last):
            if name not in self.paras:
                raise Unsupported(f"unknown paragraph {name}")
        if first == last in self.sections:
            return [first, *self.sections[first]]
        if first in self.sections or last in self.sections:
            raise Unsupported("PERFORM THRU a SECTION")
        i, j = self.order.index(first), self.order.index(last)
        return self.order[i:j + 1]

    def slice(self, first, last=None) -> str:
        """COBOL source of a subprogram that does `PERFORM first THRU last`.

        Without `last`, the range the program itself uses for `first`.
        """
        first = first.upper()
        last = last.upper() if last else self.upto.get(first, first)
        span = self._span(first, last)
        if first in self.sections:
            raise Unsupported("PERFORM of a SECTION in a slice")
        self.steps, self.result = [], False
        todo, code = list(span), {}
        while todo:
            name = todo.pop(0)
            if name not in code:
                code[name] = self._split(self._performs(self.paras[name], todo))
        body = "\n".join(f"{n}.\n    {code[n]}" for n in self.order if n in code)
        keep, conds = self._data(_QUOTED.sub(" ", body))
        records = [r for r in self.roots if r in keep]
        link = _declare(records, keep, conds)
        using = [r.name for r in records if "REDEFINES" not in r.clauses]
        for name, pic, there in (("OUTSIDE-STEP", "9(3)", self.steps),
                                 ("OUTSIDE-RESULT", "9", self.result)):
            if there:
                link.append(f"01 {name} PIC {pic}.")
                using.append(name)
        if not using:
            raise Unsupported("touches no data")
        link, using = "\n".join(link), "\n    ".join(using)
        note = "".join(f"*> OUTSIDE-STEP {i}: {s[:60]}\n" for i, s in enumerate(self.steps, 1))
        name = re.sub(r"[^A-Z0-9]", "", self.name)[:6] + "SL"
        start = "    MOVE 0 TO OUTSIDE-STEP\n" if self.steps else ""
        if self.result:
            note += "*> OUTSIDE-RESULT 1: the step met AT END, INVALID KEY or the like\n"
        return (f"{note}IDENTIFICATION DIVISION.\nPROGRAM-ID. {name} IS INITIAL.\n"
                f"DATA DIVISION.\nLINKAGE SECTION.\n{link}\n"
                f"PROCEDURE DIVISION USING\n    {using}.\n"
                f"SLICE-MAIN.\n{start}    PERFORM {first}{f' THRU {last}' if last != first else ''}\n"
                f"    GOBACK.\n{body}\n"
                + "".join(f"OUTSIDE-{i}.\n    {self._call(i)}.\n"
                          for i, s in enumerate(self.steps, 1) if s.startswith("PERFORM "))
                + (f'OUTSIDE-CALL.\n    CALL "OUTSIDE" USING\n    {using}.\n'
                   if self.steps else ""))

    def _step(self, what):
        """The number of an outside step."""
        what = " ".join(what.split())
        if not (what in self.steps and what.startswith("PERFORM ")):
            self.steps.append(what)
        return self.steps.index(what) + 1 if what.startswith("PERFORM ") else len(self.steps)

    @staticmethod
    def _call(i):
        return f"MOVE {i} TO OUTSIDE-STEP PERFORM OUTSIDE-CALL"

    def _outside(self, name, seen=()):
        """Whether the paragraph, or one it performs, reaches outside."""
        text = _blank(self.paras[name])
        return bool(self.outside.search(text)) or any(
            self._outside(n, (*seen, name))
            for m in _PERFORM.finditer(text) if m[1].upper() in self.paras
            for n in self._span(m[1].upper(), (m[2] or m[1]).upper())
            if n not in (*seen, name))

    def _readable(self, first, last):
        """Whether the checker can follow a range that stays inside the program.
        If not, performing it is a step whose effect is unknown, too."""
        if (first, last) not in self.readable:
            self.readable[first, last] = False  # should it perform itself
            steps = getattr(self, "steps", None), getattr(self, "result", None)
            try:
                check.segments(cobol.parse(self.slice(first, last)))
                self.readable[first, last] = True
            except (Unsupported, check.OutOfScope) as e:
                # performing a paragraph without data, such as an EXIT, is no obstacle
                self.readable[first, last] = str(e) == "touches no data"
            self.steps, self.result = steps
        return self.readable[first, last]

    def _performs(self, text, todo):
        """text with each PERFORM of something that reaches outside, or that the
        checker cannot follow, made a step.
        The paragraphs of the others are added to todo."""
        out, at = [], 0
        for m in _PERFORM.finditer(_blank(text)):
            a, b = m[1].upper(), (m[2] or m[1]).upper()
            if a not in self.paras:
                continue
            span = self._span(a, b)
            if any(self._outside(n) for n in span) or not self._readable(a, b):
                n = self._step(f"PERFORM {a}" + (f" THRU {b}" if b != a else ""))
                out += [text[at:m.start()], f"PERFORM OUTSIDE-{n}"]
                at = m.end()
            elif a in self.sections:
                raise Unsupported("PERFORM of a SECTION in a slice")
            else:
                todo.extend(span)
        return "".join(out) + text[at:]

    def _split(self, text):
        """text with each outside statement made a step."""
        plain, out, at = _blank(text), [], 0
        while m := self.outside.search(plain, at):
            verb, rest = m[1].upper(), plain[m.end():]
            out.append(text[at:m.start()])
            if verb == "STOP":
                if not (run := re.match(r"\s+RUN\b", rest, re.I)):
                    raise Unsupported("STOP with a literal")
                at = m.end() + run.end()
                out.append(f"MOVE {self._step('STOP RUN')} TO OUTSIDE-STEP GOBACK")
                continue
            if verb == "EXEC":
                end = re.search(r"(?<![\w-])END-EXEC(?![\w-])", rest, re.I)
                if not end:
                    raise Unsupported("EXEC without END-EXEC")
                at = m.end() + end.end()
                out.append(self._call(self._step(text[m.start():at])))
                continue
            at = self._head_end(plain, m.end())
            out.append(self._call(self._step(text[m.start():at])))
            yes, no, at = self._phrases(plain, text, at, verb)
            if yes or no:
                self.result = True
                out.append(f" IF OUTSIDE-RESULT = 1 {self._split(yes) or 'CONTINUE'}"
                           + (f" ELSE {self._split(no)}" if no else "") + " END-IF")
            out.append(" ")
        return "".join(out) + text[at:]

    @staticmethod
    def _head_end(plain, at):
        found = [x.start() for x in (_NEXT.search(plain, at), _PHRASE.search(plain, at)) if x]
        return min(found, default=len(plain))

    def _phrases(self, plain, text, at, verb):
        """(what to do in the exceptional case, otherwise, end of the statement)"""
        parts, kinds = {True: "", False: ""}, set()
        end = re.compile(rf"\s*END-{verb}(?![\w-])", re.I)
        while m := re.compile(r"\s*").match(plain, at) and \
                _PHRASE.match(plain, re.compile(r"\s*").match(plain, at).end()):
            kind = re.sub(r"^(AT|ON)\s+", "", m[2].upper()).split()[0]
            kinds.add(kind)
            i, depth = m.end(), 0
            while True:  # to the end of the statements under this phrase
                n, p = _NEST.search(plain, i), _PHRASE.search(plain, i)
                stop = n.start() if n else len(plain)
                if p and p.start() < stop:
                    stop = p.start()
                    if depth:
                        raise Unsupported("nested conditional phrases")
                    break
                word = (n[1] or ".").upper() if n else "."
                if word == "." or not depth and word in (
                        "ELSE", "WHEN", "END-IF", "END-EVALUATE", "END-PERFORM", "END-" + verb):
                    break
                if word in ("IF", "EVALUATE", "PERFORM"):
                    depth += 1
                elif word in ("END-IF", "END-EVALUATE", "END-PERFORM"):
                    depth -= 1
                i = n.end()
            body = text[m.end():stop]
            if _STEP.search(plain[m.end():stop]) and p and p.start() == stop:
                raise Unsupported("nested conditional phrases")
            if parts[not m[1]] or len(kinds) > 1:
                raise Unsupported("several conditional phrases")
            parts[not m[1]] = body.strip()
            at = stop
        if m := end.match(plain, at):
            at = m.end()
        return parts[True], parts[False], at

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
                    whole(it)  # without its other parts it would lie elsewhere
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


def _wrapped(line, width=500):
    """cobc cuts off source lines after 512 bytes."""
    if len(line) <= width:
        return line
    out = [line[:len(line) - len(line.lstrip())]]
    for word in re.findall(r"""(?:"[^"]*"|'[^']*'|[^\s"'])+""", line):
        if len(out[-1]) + len(word) > 100:
            out.append("   ")
        out[-1] += " " * bool(out[-1].strip()) + word
    return "\n".join(out)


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
        out += [_wrapped(f"{'  ' * depth}  88 {n} VALUE {v}.") for n, v in it.conds if (it, n) in conds]
        out += _declare(it.children, keep, conds, depth + 1)
    return out


def _acts(prog):
    """Whether it does more than take the same outside steps every time.

    Also fails if some part of it is beyond the checker.
    """
    runs, own = check.segments(prog), {"OUTSIDE-STEP", "OUTSIDE-RESULT"}
    _, _, inputs = check.symbols(prog)
    return any(out[c] is not inputs[c] and c not in own for out, _ in runs for c in out) or \
        any(c is not True for _, run in runs for c in run.stops.values())


def survey(source: str, folders=()):
    """{paragraph: None if its slice can be read and does something, else why not}."""
    src, out = Source(source, folders), {}
    for name in src.paras:
        if name in src.sections or not re.sub(r"\b(EXIT|CONTINUE)\b|[.\s]", "", src.paras[name]):
            continue  # nothing in it to check
        try:
            prog = cobol.parse(src.slice(name))
            if not _acts(prog):
                raise Unsupported("nothing but outside steps")
            out[name] = None
        except (Unsupported, check.OutOfScope) as e:
            out[name] = str(e)
    return out
