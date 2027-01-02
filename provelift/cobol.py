"""Parser and interpreter for a free-format COBOL subset.

Semantics follow GnuCOBOL 3.1.2 with default flags, as observed by
tests/test_provelift.py and `python -m provelift.cli calibrate`. Anything not
modelled raises Unsupported, so it can never be reported as proved.

Storage is a set of cells, one per elementary item and table element. Groups,
REDEFINES and reference modification see the same cells as bytes, so a byte
written through one view is read back through the others. An input on which the
COBOL itself has no defined result (a subscript outside its table, a numeric
item that holds something other than digits) raises Undefined, or in a symbolic
run is collected in Interp.undef.

`CALL "OUTSIDE"` stands for a step the program takes outside itself. Nothing is
known about it, so everything the caller of the program can see is handed over
and may come back changed. A symbolic run stops there and another one starts
behind it (Interp.run's `at`); a concrete run takes the answers from a tape.
"""
from __future__ import annotations

import re
import sys
from dataclasses import dataclass, field
from typing import NamedTuple

import z3

from . import sem
from .sem import UNSET, And, Not, Or, Txt, Undefined, Unsupported, Val, Var, num

# Decimal places a quotient gains before further arithmetic (COB_MAX_DIGITS in
# libcob/common.h; checked against the compiler by the calibration tests).
DIV_DIGITS = 38
MAX_LOOP = 200
MAX_DIGITS = 18  # the COBOL-85 limit for a numeric PICTURE
MAX_CELLS = 2000  # elementary items of one program, table elements counted
MAX_PLACES = 200  # table elements one data-dependent subscript may choose from
USAGES = {"COMP-3": "COMP-3", "PACKED-DECIMAL": "COMP-3", "COMPUTATIONAL-3": "COMP-3",
          "COMP": "COMP", "COMP-4": "COMP", "BINARY": "COMP", "COMPUTATIONAL": "COMP",
          "COMPUTATIONAL-4": "COMP", "DISPLAY": "DISPLAY", "INDEX": "INDEX"}


@dataclass(eq=False)
class Item:
    """One data description entry, before any meaning is given to it."""
    level: int
    name: str
    clauses: dict
    section: str = ""
    parent: object = None
    children: list = field(default_factory=list)
    conds: list = field(default_factory=list)  # 88-levels: (name, VALUE tokens)
    filler: bool = False

    @property
    def path(self):
        return [self.name] + (self.parent.path if self.parent else [])


@dataclass(frozen=True)
class Field:
    """A laid-out data item: where its bytes are and how they are read."""
    name: str                # unique; qualified when the plain name is not
    kind: str                # group | text | num
    size: int                # bytes of one occurrence
    offset: int              # of the first occurrence, within the record `area`
    area: str
    dims: tuple = ()         # (occurrences, bytes apart) per subscript
    view: bool = False       # a group, or under REDEFINES: bytes held by other cells
    digits: int = 0
    scale: int = 0
    signed: bool = False
    usage: str = "DISPLAY"
    filler: bool = False
    alias: bool = False      # this or something above it REDEFINES

    @property
    def text(self):
        return self.kind != "num"


@dataclass(frozen=True)
class Cell:
    """One elementary item or table element with storage of its own."""
    field: Field
    index: tuple = ()

    @property
    def name(self):
        return cell_name(self.field, self.index)

    @property
    def offset(self):
        return self.field.offset + sum((i - 1) * d[1] for i, d in zip(self.index, self.field.dims))

    @property
    def java(self):
        """Java name: `custName`, or `rate[0]` for RATE(1)."""
        words = [w.lower().split("-") for w in reversed(self.field.name.split(" OF "))]
        words = [w for ws in words for w in ws if w]
        name = words[0] + "".join(w.capitalize() for w in words[1:])
        return (name if name[0].isalpha() else "f" + name) + \
            "".join(f"[{i - 1}]" for i in self.index)

    text = property(lambda self: self.field.text)
    size = property(lambda self: self.field.size)
    digits = property(lambda self: self.field.digits)
    scale = property(lambda self: self.field.scale)
    signed = property(lambda self: self.field.signed)


def cell_name(f, index):
    return f"{f.name}({', '.join(map(str, index))})" if index else f.name


class Fig(NamedTuple):
    """A figurative constant: as many of this character as needed."""
    code: int


class Ref(NamedTuple):
    """A reference to data: item, subscript expressions, (start, length)."""
    field: Field
    subs: tuple = ()
    mod: tuple | None = None


@dataclass
class Program:
    name: str
    source: str
    roots: list = field(default_factory=list)      # Items of level 01 and 77
    names: dict = field(default_factory=dict)      # data name -> [(path, Field)]
    conds: dict = field(default_factory=dict)      # condition-name -> [(Field, values)]
    cells: dict = field(default_factory=dict)      # cell name -> Cell
    areas: dict = field(default_factory=dict)      # record -> its Cells by offset
    initial: dict = field(default_factory=dict)    # cell name -> value
    linkage: list = field(default_factory=list)    # the Cells a caller can see
    paras: list = field(default_factory=list)      # (name, statements)
    spans: dict = field(default_factory=dict)      # paragraph or section -> (first, last)
    ignored: set = field(default_factory=set)      # effects left out of the comparison
    steps: bool = False                            # whether it has outside steps


TOKEN = re.compile(r"""\s*(?:(\d+\.\d+|\.\d+|\d+)(?![\w-])|("[^"]*"|'[^']*')
    |([A-Za-z0-9][A-Za-z0-9-]*)|(<=|>=|<>|\*\*|[-+*/()=<>.,;:]))""", re.X)
VERBS = {"COMPUTE", "ADD", "SUBTRACT", "MULTIPLY", "DIVIDE", "MOVE", "IF",
         "EVALUATE", "PERFORM", "CONTINUE", "GOBACK", "SET", "EXIT", "GO",
         "INITIALIZE", "DISPLAY", "CALL", "STRING"}
RELATIONS = ("=", "<", ">", "<=", ">=", "<>", "EQUAL", "EQUALS", "GREATER", "LESS")
STOP = {"ELSE", "WHEN", "ON", "NOT", "SIZE", "."}
FIGURES = {"ZERO": 48, "ZEROS": 48, "ZEROES": 48, "SPACE": 32, "SPACES": 32,
           "LOW-VALUE": 0, "LOW-VALUES": 0, "HIGH-VALUE": 255, "HIGH-VALUES": 255,
           "QUOTE": 34, "QUOTES": 34}


def tokenize(src):
    out, i = [], 0
    src = src.rstrip()
    while i < len(src):
        m = TOKEN.match(src, i)
        if not m:
            raise Unsupported(f"cannot tokenize near {src[i:i+20]!r}")
        i = m.end()
        n, s, w, p = m.groups()
        if n:
            out.append(("num", n))
        elif s:
            out.append(("str", s[1:-1]))
        elif w:
            out.append(("w", w.upper()))
        elif p not in ",;":
            out.append(("w", p))
    return out


def parse_pic(pic):
    flat = re.sub(r"(.)\((\d+)\)", lambda m: m[1] * int(m[2]), pic.upper())
    if re.fullmatch(r"[XA]+", flat):
        return dict(kind="text", size=len(flat))
    m = re.fullmatch(r"(S?)(9*)(?:V(9*))?", flat)
    if not m or not (m[2] or m[3]):
        raise Unsupported(f"PICTURE {pic}")
    digits = len(m[2]) + len(m[3] or "")
    if digits > MAX_DIGITS:
        raise Unsupported(f"PICTURE {pic} has more than {MAX_DIGITS} digits")
    return dict(kind="num", size=digits, digits=digits, scale=len(m[3] or ""),
                signed=bool(m[1]))


def parse(source: str) -> Program:
    src = re.sub(r"\*>.*", "", source)
    m = re.search(r"PROGRAM-ID\s*\.\s*([\w-]+)([^.]*)\.", src, re.I)
    if not m or "INITIAL" not in m[2].upper():
        raise Unsupported("PROGRAM-ID must be present and IS INITIAL")
    prog = Program(m[1].upper(), source)
    parts = re.split(r"\bPROCEDURE\s+DIVISION\b([^.]*)\.", src, flags=re.I)
    if len(parts) != 3:
        raise Unsupported("need exactly one PROCEDURE DIVISION")
    prog.roots = data_items(parts[0])
    _layout(prog)
    _Parser(prog, tokenize(parts[2])).program()
    return prog


# --- data division ----------------------------------------------------------
_ENTRY = re.compile(r"""((?:"[^"]*"|'[^']*'|[^"'.]|\.(?!\s|$))*)\.(?=\s|$)""")
_WORD = re.compile(r"""(?:"[^"]*"|'[^']*'|[^\s"'])+""")


def data_items(text) -> list:
    """The records of the DATA DIVISION as Item trees."""
    m = re.search(r"\bDATA\s+DIVISION\s*\.(.*)", text, re.I | re.S)
    if not m:
        raise Unsupported("no DATA DIVISION")
    roots, stack, last, section, at = [], [], None, None, 0
    body = m[1].rstrip()
    while body[at:].strip():
        e = _ENTRY.match(body, at)
        if not e:
            raise Unsupported(f"data entry near {body[at:at + 30].strip()!r}")
        at = e.end()
        words = _WORD.findall(e[1])
        if not words:
            continue
        if [w.upper() for w in words[1:]] == ["SECTION"]:
            section = words[0].upper()
            continue
        if words[0].upper() in ("FD", "SD"):
            continue
        if not words[0].isdigit() or not section:
            raise Unsupported(f"data entry {' '.join(words)!r}")
        level = int(words[0])
        name = words[1].upper() if len(words) > 1 else "FILLER"
        rest = words[2:]
        if level == 88:
            if last is None or not rest or rest[0].upper() not in ("VALUE", "VALUES"):
                raise Unsupported(f"data entry {' '.join(words)!r}")
            last.conds.append((name, " ".join(rest[1:])))
            continue
        filler = name == "FILLER"
        if name in _CLAUSES:  # a FILLER may leave its name out
            filler, rest, name = True, words[1:], "FILLER"
        last = Item(level, name, _clauses(rest), section, filler=filler)
        while stack and (stack[-1].level >= level or level == 77):
            stack.pop()
        if level in (1, 77):
            roots.append(last)
        elif not stack or level > 49:
            raise Unsupported(f"level {level} entry {name}")
        else:
            last.parent = stack[-1]
            stack[-1].children.append(last)
        stack.append(last)
    return roots


_CLAUSES = {"PIC", "PICTURE", "USAGE", "VALUE", "VALUES", "OCCURS", "REDEFINES", *USAGES}


def _clauses(words) -> dict:
    out, i, up = {}, 0, [w.upper() for w in words]

    def skip(*w):
        nonlocal i
        while i < len(up) and up[i] in w:
            i += 1
    while i < len(words):
        w = up[i]
        i += 1
        if w in ("PIC", "PICTURE"):
            skip("IS")
            out["PIC"], i = "".join(words[i:i + 1]), i + 1
        elif w in ("USAGE", *USAGES):
            if w == "USAGE":
                skip("IS")
                w, i = "".join(up[i:i + 1]), i + 1
            out["USAGE"] = w
        elif w in ("VALUE", "VALUES"):
            skip("IS", "ARE")
            j = i
            while i < len(up) and up[i] not in _CLAUSES:
                i += 1
            out["VALUE"] = " ".join(words[j:i])
        elif w == "REDEFINES":
            out["REDEFINES"], i = "".join(up[i:i + 1]), i + 1
        elif w == "OCCURS" and i < len(up) and up[i].isdigit():
            out["OCCURS"], i = int(up[i]), i + 1
            skip("TIMES")
            while up[i:i + 1] in (["ASCENDING"], ["DESCENDING"]):
                i += 1
                skip("KEY", "IS")
                i += 1
            if up[i:i + 1] == ["INDEXED"]:
                i += 1
                skip("BY")
                out["INDEXED"] = []
                while i < len(up) and up[i] not in _CLAUSES:
                    out["INDEXED"].append(up[i].strip(","))
                    i += 1
        else:
            out["OTHER"] = w
            break
    return out


def _layout(prog):
    """Give every Item its bytes, and every elementary one its cells."""
    items, used = [], {}

    def walk(it):
        items.append(it)
        for c in it.children:
            walk(c)
    for r in prog.roots:
        walk(r)
    fillers = 0
    for it in items:
        if it.filler:
            fillers += 1
            it.name = f"FILLER-{fillers}"
        used.setdefault(it.name, []).append(it)

    def unique(it):
        path = it.path
        if len(used[it.name]) == 1:
            return it.name
        if sum(o.path == path for o in used[it.name]) > 1:
            raise Unsupported(f"duplicate name {it.name}")
        return " OF ".join(path)

    def size(it):
        """Bytes of one occurrence."""
        if "OTHER" in it.clauses:
            raise Unsupported(f"data clause {it.clauses['OTHER']} on {it.name}")
        usage = it.clauses.get("USAGE", "DISPLAY")
        if usage not in USAGES:
            raise Unsupported(f"USAGE {usage}")
        usage = USAGES[usage]
        if it.children:
            if set(it.clauses) - {"OCCURS", "REDEFINES", "INDEXED"}:
                raise Unsupported(f"PICTURE, USAGE or VALUE on group {it.name}")
            shape = dict(kind="group", size=sum(
                size(c)["size"] * c.clauses.get("OCCURS", 1)
                for c in it.children if "REDEFINES" not in c.clauses))
        elif usage == "INDEX" and "PIC" not in it.clauses:
            shape = dict(kind="num", digits=9, signed=True, size=4, usage="COMP")
        elif "PIC" not in it.clauses:
            raise Unsupported(f"{it.name} has no PICTURE")
        else:
            shape = parse_pic(it.clauses["PIC"])
            n = shape.get("digits")
            if usage != "DISPLAY":
                if shape["kind"] == "text" or usage == "INDEX":
                    raise Unsupported(f"USAGE {usage} on {it.name}")
                shape["usage"] = usage
                shape["size"] = n // 2 + 1 if usage == "COMP-3" else \
                    1 if n <= 2 else 2 if n <= 4 else 4 if n <= 9 else 8
        return shape

    def place(it, offset, dims, view, area):
        if "REDEFINES" in it.clauses:
            view = True
        shape, n = size(it), it.clauses.get("OCCURS", 1)
        if "OCCURS" in it.clauses:
            dims = (*dims, (n, shape["size"]))
        f = Field(unique(it), offset=offset, area=area, dims=dims, filler=it.filler,
                  view=view or shape["kind"] == "group", alias=view, **shape)
        prog.names.setdefault(it.name, []).append((tuple(it.path), f))
        for name, vals in it.conds:
            prog.conds.setdefault(name, []).append((f, _values(vals)))
        for name in it.clauses.get("INDEXED", ()):
            ix = Field(name, "num", 4, 0, name, digits=9, signed=True, usage="COMP")
            if name in used or name in prog.names:
                raise Unsupported(f"duplicate name {name}")
            prog.names[name] = [((name,), ix)]
            hold(ix, None, UNSET)
        if not f.view:
            hold(f, it, UNSET if it.section == "LINKAGE" else _initial(it, f))
        at, where = offset, {}
        for c in it.children:
            if "REDEFINES" in c.clauses:
                base = where.get(c.clauses["REDEFINES"])
                if base is None:
                    raise Unsupported(f"{c.name} redefines an unknown item")
                extent = size(c)["size"] * c.clauses.get("OCCURS", 1)
                if extent > base[1]:
                    raise Unsupported(f"{c.name} is longer than what it redefines")
                where[c.name] = (base[0], extent)
                place(c, base[0], dims, view, area)
                continue
            extent = size(c)["size"] * c.clauses.get("OCCURS", 1)
            where[c.name] = (at, extent)
            place(c, at, dims, view, area)
            at += extent
        return f

    def hold(f, it, value):
        todo = [()]
        for n, _ in f.dims:
            if len(todo) * n > MAX_CELLS:
                raise Unsupported(f"table {f.name} is too large")
            todo = [(*t, i) for t in todo for i in range(1, n + 1)]
        for index in todo:
            c = Cell(f, index)
            prog.cells[c.name] = c
            prog.initial[c.name] = value
            prog.areas.setdefault(f.area, []).append(c)
            if it and it.section == "LINKAGE":
                prog.linkage.append(c)
        if len(prog.cells) > MAX_CELLS:
            raise Unsupported(f"more than {MAX_CELLS} data items")

    records = {}
    for r in prog.roots:
        if r.section not in ("WORKING-STORAGE", "LINKAGE"):
            raise Unsupported(f"{r.section} SECTION")
        if "REDEFINES" in r.clauses:
            base = records.get(r.clauses["REDEFINES"])
            if base is None or size(r)["size"] > base.size:
                raise Unsupported(f"{r.name} redefines an unknown or shorter record")
            place(r, 0, (), True, base.area)
            continue
        if "OCCURS" in r.clauses:
            raise Unsupported("OCCURS at level 01")
        records[r.name] = place(r, 0, (), False, r.name)
    for cells in prog.areas.values():
        cells.sort(key=lambda c: c.offset)
    for name in prog.conds:
        if name in prog.names:
            raise Unsupported(f"duplicate name {name}")
    if not prog.linkage:
        raise Unsupported("no LINKAGE fields")
    if len({c.java.partition("[")[0] for c in prog.linkage}) < \
            len({c.field.name for c in prog.linkage}):
        raise Unsupported("two names that are the same in Java")


def _initial(it, f):
    """The value an elementary WORKING-STORAGE item starts with."""
    if "VALUE" not in it.clauses:
        return UNSET
    (value, hi), *more = _values(it.clauses["VALUE"])
    if more or hi is not value:
        raise Unsupported(f"VALUE of {it.name}")
    if f.text:
        if isinstance(value, Val):
            raise Unsupported(f"VALUE of {it.name} does not match its PICTURE")
        if isinstance(value, Txt) and len(value) > f.size:
            raise Unsupported(f"VALUE of {it.name} does not fit")
        return fit(value, f.size)
    value = number(value)
    held = store(f, value, num(0))[0]  # also gives it the field's scale
    if sem.compare("<>", held, value):
        raise Unsupported(f"VALUE of {it.name} does not fit")
    return held


def _literal(kind, text):
    if kind == "str":
        if not text or any(not 32 <= ord(c) <= 126 for c in text):
            raise Unsupported("text literal that is empty or not ASCII")
        return sem.text(text)
    if text in FIGURES:
        return Fig(FIGURES[text])
    if kind != "num":
        raise Unsupported(f"value {text}")
    return sem.parse_num(text)


def number(v) -> Val:
    if isinstance(v, Fig) and v.code == 48:
        return num(0)
    if not isinstance(v, Val):
        raise Unsupported("text where a number is needed")
    return v


def fit(v, n) -> Txt:
    """Text or a figurative constant, cut or filled with spaces to n characters."""
    if isinstance(v, Fig):
        return Txt((v.code,) * n)
    return sem.pad(v, n)


def _values(text):
    """88-level / VALUE list as [(low, high)]."""
    toks, out, i = tokenize(text), [], 0

    def one():
        nonlocal i
        sign = 1
        if i < len(toks) and toks[i][0] == "w" and toks[i][1] in "+-":
            sign, i = (-1 if toks[i][1] == "-" else 1), i + 1
        if i >= len(toks):
            raise Unsupported(f"value {text}")
        v = _literal(*toks[i])
        i += 1
        return sem.neg(number(v)) if sign < 0 else v

    while i < len(toks):
        lo = hi = one()
        if i < len(toks) and toks[i] in (("w", "THRU"), ("w", "THROUGH")):
            i += 1
            hi = one()
        out.append((lo, hi))
    if not out:
        raise Unsupported("VALUE without a literal")
    return out


class _Parser:
    def __init__(self, prog, toks):
        self.p, self.t, self.i = prog, toks, 0
        self.last = None  # subject and operator an abbreviated condition repeats
        self.inline = 0   # depth of PERFORM ... END-PERFORM

    def peek(self, k=0):
        return self.t[self.i + k][1] if self.i + k < len(self.t) and \
            self.t[self.i + k][0] == "w" else None

    def take(self, *words):
        if self.peek() in words:
            self.i += 1
            return self.t[self.i - 1][1]
        return None

    def need(self, *words):
        w = self.take(*words)
        if not w:
            near = " ".join(t[1] for t in self.t[max(0, self.i - 3):self.i + 4])
            raise Unsupported(f"expected {'/'.join(words)} near {near!r}")
        return w

    def program(self):
        paras, sections, body = self.p.paras, [], None
        while self.i < len(self.t):
            if self.peek() and self.peek() not in VERBS and \
                    (self.peek(1) == "." or self.peek(1) == "SECTION"):
                name, body = self.peek(), []
                if name in self.p.spans:
                    raise Unsupported("duplicate paragraph")
                self.i += 1
                if self.take("SECTION"):
                    sections.append((name, len(paras)))
                self.need(".")
                self.p.spans[name] = (len(paras), len(paras))
                paras.append((name, body))
                continue
            if body is None:
                body = []
                paras.append(("", body))
            body.extend(self.block())
            self.need(".")
        for (name, first), (_, end) in zip(sections, [*sections[1:], ("", len(paras))]):
            self.p.spans[name] = (first, end - 1)
        if sections and sections[0][1] > 0:
            raise Unsupported("paragraphs before the first SECTION")

    def block(self):
        out = []
        while self.peek() in VERBS:
            out.append(self.stmt())
        if not out:
            self.need("a supported statement")
        return out

    def at_field(self):
        return self.peek() in self.p.names

    def qualified(self, table):
        """Name [OF name]...: the one entry of `table` it denotes."""
        k, t = self.t[self.i] if self.i < len(self.t) else ("", "")
        if k != "w" or t not in table:
            raise Unsupported(f"unknown data name {t}")
        self.i += 1
        of = []
        while self.take("OF", "IN"):
            of.append(self.peek())
            self.i += 1
        return t, of

    def fld(self, bare=False) -> Ref:
        """With bare, the subscripts of a table element may be left out."""
        name, of = self.qualified(self.p.names)
        found = []
        for path, f in self.p.names[name]:
            rest = iter(path[1:])
            if all(q in rest for q in of):
                found.append(f)
        if len(found) != 1:
            raise Unsupported(f"{name} is {'ambiguous' if found else 'not in ' + str(of)}")
        f = found[0]
        subs, mod = () if bare and self.peek() != "(" else self.subscripts(f), None
        if self.peek() == "(":
            self.i += 1
            start = self.expr()
            self.need(":")
            length = None if self.peek() == ")" else self.expr()
            self.need(")")
            if f.kind == "num" and (f.usage != "DISPLAY" or f.signed):
                raise Unsupported("reference modification of a signed or packed number")
            mod = (start, length)
        return Ref(f, subs, mod)

    def subscripts(self, f):
        if not f.dims:
            return ()
        self.need("(")
        subs = []
        while not self.take(")"):
            e = self.operand()
            while op := self.take("+", "-"):
                e = (op, e, self.operand())
            subs.append(e)
        if len(subs) != len(f.dims):
            raise Unsupported(f"{f.name} needs {len(f.dims)} subscript(s)")
        return tuple(subs)

    def targets(self):
        out = []
        while self.at_field():
            out.append((self.fld(), bool(self.take("ROUNDED"))))
        if not out:
            self.fld()
        return out

    def size(self, end):
        """ON SIZE ERROR / NOT ON SIZE ERROR clauses and END-verb."""
        err = ok = None
        while True:
            save = self.i
            neg = bool(self.take("NOT"))
            self.take("ON")
            if not self.take("SIZE"):
                self.i = save
                break
            self.need("ERROR")
            if (ok if neg else err) is not None:
                self.i = save  # belongs to the enclosing statement
                return err, ok
            if neg:
                ok = self.block()
            else:
                err = self.block()
        self.take(end)
        return err, ok

    def stmt(self):
        v = self.take(*VERBS)
        return getattr(self, "s_" + v.lower())()

    def s_continue(self):
        return ("block", [])

    def s_goback(self):
        return ("leave", "GOBACK")

    def s_go(self):
        self.take("TO")
        name = self.peek()
        self.i += 1
        if self.peek() not in (".", "ELSE", "END-IF", "WHEN", "END-EVALUATE"):
            raise Unsupported("GO TO ... DEPENDING ON")
        return ("leave", "TO " + str(name))

    def s_exit(self):
        if self.take("PARAGRAPH"):
            return ("leave", "PARAGRAPH")
        if self.take("PERFORM"):
            if not self.inline:
                raise Unsupported("EXIT PERFORM outside an inline PERFORM")
            return ("leave", "CYCLE" if self.take("CYCLE") else "PERFORM")
        if self.take("PROGRAM"):
            return ("leave", "GOBACK")
        if self.peek() != ".":
            raise Unsupported(f"EXIT {self.peek()}")
        return ("block", [])

    def s_display(self):
        self.p.ignored.add("DISPLAY output")
        while self.i < len(self.t) and not (
                self.peek() in VERBS or self.peek() in STOP or
                (self.peek() or "").startswith("END-")):
            if self.peek() == "UPON":
                raise Unsupported("DISPLAY ... UPON")
            if not self.take("WITH", "NO", "ADVANCING"):
                self.operand()
        return ("block", [])

    def s_call(self):
        if self.i >= len(self.t) or self.t[self.i] != ("str", "OUTSIDE"):
            raise Unsupported("CALL")
        self.i += 1
        self.need("USING")
        given = set()
        while self.at_field():
            given.add(self.fld().field.name)
        if given != {r.name for r in self.p.roots
                     if r.section == "LINKAGE" and "REDEFINES" not in r.clauses}:
            raise Unsupported('CALL "OUTSIDE" must pass every LINKAGE record')
        self.p.steps = True
        return ("step",)

    def s_initialize(self):
        out = [self.fld()]
        while self.at_field():
            out.append(self.fld())
        if self.peek() in ("REPLACING", "WITH", "ALL", "TO", "DEFAULT"):
            raise Unsupported("INITIALIZE with options")
        return ("initialize", out)

    def s_compute(self):
        tg = self.targets()
        self.need("=", "EQUAL")
        e = self.expr()
        return ("arith", [(f, r, e) for f, r in tg], *self.size("END-COMPUTE"))

    def _sum(self, stop):
        e = self.operand()
        while self.peek() not in stop:
            e = ("+", e, self.operand())
        return e

    def s_add(self):
        e = self._sum(("TO", "GIVING"))
        if self.take("TO"):
            save = self.i
            last = self.operand()
            if self.take("GIVING"):
                e = ("+", e, last)
                tg = [(f, r, e) for f, r in self.targets()]
            else:
                self.i = save
                tg = [(f, r, ("+", ("f", f), e)) for f, r in self.targets()]
        else:
            self.need("GIVING")
            tg = [(f, r, e) for f, r in self.targets()]
        return ("arith", tg, *self.size("END-ADD"))

    def s_subtract(self):
        e = self._sum(("FROM",))
        self.need("FROM")
        return self._giving(lambda x: ("-", x, e), "END-SUBTRACT")

    def s_multiply(self):
        e = self.operand()
        self.need("BY")
        return self._giving(lambda x: ("*", e, x), "END-MULTIPLY")

    def _giving(self, make, end):
        save = self.i
        x = self.operand()
        if self.take("GIVING"):
            tg = [(f, r, make(x)) for f, r in self.targets()]
        else:
            self.i = save
            tg = [(f, r, make(("f", f))) for f, r in self.targets()]
        return ("arith", tg, *self.size(end))

    def s_divide(self):
        a = self.operand()
        how, save = self.need("INTO", "BY"), self.i
        if how == "BY":
            e = ("/", a, self.operand())
            self.need("GIVING")
            tg = [(f, r, e) for f, r in self.targets()]
        else:
            b = self.operand()
            e = ("/", b, a)
            if self.take("GIVING"):
                tg = [(f, r, e) for f, r in self.targets()]
            else:
                self.i = save
                tg = [(f, r, ("/", ("f", f), a)) for f, r in self.targets()]
        if self.take("REMAINDER"):
            if len(tg) != 1:
                raise Unsupported("REMAINDER with several quotients")
            return ("divide", *tg[0], self.fld(), *self.size("END-DIVIDE"))
        return ("arith", tg, *self.size("END-DIVIDE"))

    def s_move(self):
        if self.peek() in ("CORRESPONDING", "CORR", "ALL"):
            raise Unsupported(f"MOVE {self.peek()}")
        src = self.operand()
        self.need("TO")
        out = [self.fld()]
        while self.at_field():
            out.append(self.fld())
        return ("move", src, out)

    def c88(self):
        name, of = self.qualified(self.p.conds)
        if of or len(self.p.conds[name]) != 1:
            raise Unsupported(f"qualified condition-name {name}")
        f, vals = self.p.conds[name][0]
        return Ref(f, self.subscripts(f)), vals

    def s_set(self):
        out = []
        if self.peek() in self.p.conds:
            while self.peek() in self.p.conds:
                ref, vals = self.c88()
                out.append(("move", ("lit", vals[0][0]), [ref]))
            self.need("TO")
            self.need("TRUE")
            return ("block", out)
        refs = [self.fld()]
        while self.at_field():
            refs.append(self.fld())
        if any(f.field.kind != "num" or f.field.scale for f in refs):
            raise Unsupported("SET of something other than an index")
        if self.take("UP", "DOWN"):
            op = "+" if self.t[self.i - 1][1] == "UP" else "-"
            self.need("BY")
            n = self.operand()
            return ("block", [("arith", [(f, False, (op, ("f", f), n))], None, None)
                              for f in refs])
        self.need("TO")
        return ("move", self.operand(), refs)

    def branch(self):
        if self.peek() == "NEXT":
            raise Unsupported("NEXT SENTENCE")
        return self.block()

    def condition(self):
        self.last = None
        return self.cond()

    def s_if(self):
        c = self.condition()
        self.take("THEN")
        a = self.branch()
        b = self.branch() if self.take("ELSE") else []
        if not self.take("END-IF") and self.peek() != ".":
            raise Unsupported("IF without END-IF")
        return ("if", c, a, b)

    def s_evaluate(self):
        if self.take("TRUE"):
            subj = None
        elif self.take("FALSE"):
            raise Unsupported("EVALUATE FALSE")
        else:
            subj = self.expr()
        if self.peek() == "ALSO":
            raise Unsupported("EVALUATE ... ALSO")
        arms, other = [], []
        while self.take("WHEN"):
            if self.take("OTHER"):
                other = self.block()
                break
            conds = [self.when(subj)]
            while self.take("WHEN"):
                conds.append(self.when(subj))
            c = conds[0]
            for d in conds[1:]:
                c = ("or", c, d)
            arms.append((c, self.block()))
        self.need("END-EVALUATE")
        for c, body in reversed(arms):
            other = [("if", c, body, other)]
        return ("block", other)

    def when(self, subj):
        if subj is None:
            return self.condition()
        if self.take("NOT"):
            raise Unsupported("WHEN NOT")
        lo = self.expr()
        if self.take("THRU", "THROUGH"):
            hi = self.expr()
            return ("and", ("cmp", ">=", subj, lo), ("cmp", "<=", subj, hi))
        return ("cmp", "=", subj, lo)

    def s_perform(self):
        para = None
        if self.peek() and self.peek() not in VERBS and self.peek() not in \
                ("VARYING", "UNTIL", "WITH", "TEST") and not self.at_field():
            para, self.i = self.peek(), self.i + 1
            last = para
            if self.take("THRU", "THROUGH"):
                last, self.i = self.peek(), self.i + 1
        times = var = until = None
        if self.take("VARYING"):
            f = self.fld()
            self.need("FROM")
            a = self.operand()
            self.need("BY")
            b = self.operand()
            self.need("UNTIL")
            var, until = (f, a, b), self.condition()
            if self.peek() == "AFTER":
                raise Unsupported("PERFORM VARYING ... AFTER")
        elif self.take("UNTIL"):
            until = self.condition()
        elif self.peek() not in VERBS and self.peek() != "." and \
                not (self.peek() or "").startswith("END-"):
            save = self.i
            try:
                times = self.operand()
                self.need("TIMES")
            except Unsupported:
                times, self.i = None, save  # the next clause is not ours
        if para is not None:
            body = ("call", para, last)
        else:
            self.inline += 1
            body = ("block", self.block())
            self.inline -= 1
            self.need("END-PERFORM")
        loop = ("times", times, body) if times else \
            ("until", var, until, body) if until else ("once", body)
        return loop if para is None or times or until else body

    def s_string(self):
        parts, run = [], []
        while not self.take("INTO"):
            if self.take("DELIMITED"):
                self.take("BY")
                by = None if self.take("SIZE") else self.operand()
                if not run:
                    raise Unsupported("DELIMITED BY without an item before it")
                parts += [(e, by) for e in run]
                run = []
            else:
                run.append(self.operand())
        if run or not parts:
            raise Unsupported("STRING item without DELIMITED BY")
        to, at = self.fld(), None
        if self.take("WITH") or self.peek() == "POINTER":
            self.need("POINTER")
            at = self.fld()
        bad = self.overflow()
        return ("string", parts, to, at, *bad)

    def overflow(self):
        """ON OVERFLOW / NOT ON OVERFLOW clauses and END-STRING."""
        found = {}
        while True:
            save = self.i
            neg = bool(self.take("NOT"))
            self.take("ON")
            if neg in found or not self.take("OVERFLOW"):
                self.i = save
                break
            found[neg] = self.block()
        self.take("END-STRING")
        return found.get(False), found.get(True)

    # expressions
    def function(self):
        name = self.need("TRIM", "UPPER-CASE", "LOWER-CASE", "LENGTH")
        self.need("(")
        e, how = ("f", self.fld(True)) if name == "LENGTH" and self.at_field() \
            else self.operand(), None
        if name == "LENGTH" and e[0] == "f" and e[1].mod:
            # GnuCOBOL 3.1.2 gives the length of the part, 3.2 that of the whole item.
            raise Unsupported("FUNCTION LENGTH of part of an item")
        if name == "TRIM":
            how = self.take("LEADING", "TRAILING")
        self.need(")")
        if self.peek() == "(":
            raise Unsupported("part of the result of a FUNCTION")
        return ("fn", name, e, how)

    def operand(self):
        if self.take("FUNCTION"):
            return self.function()
        if self.peek() == "LENGTH" and self.peek(1) == "OF":
            self.i += 2
            return ("fn", "LENGTH", ("f", self.fld(True)), None)
        sign = self.take("-", "+")
        k, t = self.t[self.i] if self.i < len(self.t) else ("", "")
        if k in ("num", "str") or t in FIGURES:
            self.i += 1
            v = _literal(k, t)
            return ("lit", sem.neg(number(v)) if sign == "-" else v,
                    t if k == "num" and not sign else None)
        if sign:
            raise Unsupported("signed operand")
        return ("f", self.fld())

    def expr(self):
        e = self.term()
        while op := self.take("+", "-"):
            e = (op, e, self.term())
        return e

    def term(self):
        e = self.unary()
        while op := self.take("*", "/"):
            e = (op, e, self.unary())
        return e

    def unary(self):
        if self.take("-"):
            return ("-", ("lit", num(0)), self.unary())
        if self.take("("):
            e = self.expr()
            self.need(")")
            return e
        e = self.operand()
        if self.peek() == "**":
            self.i += 1
            k, t = self.t[self.i]
            if k != "num" or not t.isdigit() or not 1 <= int(t) <= 4:
                raise Unsupported("exponent must be a literal from 1 to 4")
            self.i += 1
            base = e
            for _ in range(int(t) - 1):
                e = ("*", e, base)
        return e

    def cond(self):
        c = self.cand()
        while self.take("OR"):
            c = ("or", c, self.cand())
        return c

    def cand(self):
        c = self.cnot()
        while self.take("AND"):
            c = ("and", c, self.cnot())
        return c

    def cnot(self):
        if self.last and self.peek() in ("NOT", *RELATIONS) and \
                (self.peek() != "NOT" or self.peek(1) in RELATIONS):
            return self.relation(self.last[0])  # IF A > 1 AND < 9
        if self.take("NOT"):
            return ("not", self.cnot())
        if self.peek() in self.p.conds:
            return ("c88", *self.c88())
        save, last = self.i, self.last
        if self.take("("):
            try:
                c = self.cond()
                self.need(")")
                self.last = None
                return c
            except Unsupported:
                self.i, self.last = save, last
        a = self.expr()
        if self.peek() not in ("IS", "NOT", "NUMERIC", "ALPHABETIC", *RELATIONS) and self.last:
            return self.compare(*self.last, a)  # IF A = 1 OR 2
        return self.relation(a)

    def relation(self, a):
        self.take("IS")
        neg = bool(self.take("NOT"))
        if self.take("NUMERIC"):
            if a[0] != "f":
                raise Unsupported("class test on an expression")
            self.last = None
            return ("not", ("digits", a[1])) if neg else ("digits", a[1])
        op = self.need(*RELATIONS)
        if op in ("EQUAL", "EQUALS"):
            self.take("TO")
            op = "="
        elif op in ("GREATER", "LESS"):
            self.take("THAN")
            op = ">" if op == "GREATER" else "<"
            if self.take("OR"):
                self.need("EQUAL")
                self.take("TO")
                op += "="
        self.last = (a, op, neg)
        return self.compare(a, op, neg, self.expr())

    @staticmethod
    def compare(a, op, neg, b):
        if a[0] == b[0] == "lit":
            # cobc 3.1.2 folds these wrongly when the decimals differ
            raise Unsupported("comparison of two literals")
        c = ("cmp", op, a, b)
        return ("not", c) if neg else c


# --- interpreter ------------------------------------------------------------
def store(f: Field, v: Val, old: Val, rounded=False, keep=False):
    """Put v in field f. Returns (new content, overflow condition)."""
    v = sem.rescale(v, f.scale, "HALF_UP" if rounded else "DOWN")
    cap = num(10 ** f.digits, f.scale)
    over = Not(sem.lt(sem.absv(v), cap))
    if over is not False:
        v = sem.ite(over, old, v) if keep else sem.remainder(v, cap)
    v = v if f.signed else sem.absv(v)
    lim = cap.t - 1
    return sem.mk(v.t, f.scale, max(v.lo, -lim if f.signed else 0),
                  min(v.hi, lim), v.quot), over


# Each iteration of an unrolled loop nests several calls.
sys.setrecursionlimit(max(sys.getrecursionlimit(), 4000))


class Halt(Exception):
    """A concrete run has no further answer on its tape."""


class Interp:
    """Runs a program on cell contents. Besides cells, the environment holds
    flags named "$...": the conditions under which control is on its way out to
    the end of a paragraph, loop or program, or to a GO TO target."""

    def __init__(self, prog, domain=()):
        self.p, self.depth = prog, 0
        self.path = list(domain)  # what holds on the path being executed
        self.base = len(self.path)
        self.undef = False        # when the COBOL has no defined result
        self.minus_zero = False   # when some item may hold a zero with a minus sign
        self.where = []           # the statement being executed, outermost first
        self.target = None        # what is left of the way to a place to resume at
        self.places_left = []     # where a symbolic run stopped: (way, hidden cells)
        self.stops = {}           # index into places_left -> condition
        self.tape, self.events = None, []

    def run(self, inputs: dict, at=None) -> dict:
        """What the caller sees at the end or at the first outside step.

        `at` is an entry of places_left: start behind that step.
        """
        env = {**self.p.initial, **inputs}
        if at is not None:
            way, hidden = at
            self.target = list(way)
            env.update(hidden)
        env = self.span(env, 0, len(self.p.paras) - 1)
        self.stops = {int(k[6:]): v for k, v in env.items() if k.startswith("$STOP ")}
        return self.visible(env)

    def visible(self, env):
        return {c.name: self.content(c, env[c.name]) for c in self.p.linkage}

    def replay(self, inputs, tape, at=None):
        """Concrete run: [("step" | "end" | "undefined", what the caller sees)]."""
        self.tape, self.events = list(tape), []
        try:
            self.events.append(("end", self.run(inputs, at)))
        except Halt:
            pass
        except Undefined:
            self.events.append(("undefined", None))
        return self.events

    def within(self, frame, run):
        self.where.append(frame)
        out = run()
        self.where.pop()
        return out

    def x_step(self, env):
        if self.target is not None:  # resuming, and this is the place
            self.target = None
            return env
        if self.tape is not None:
            self.events.append(("step", self.visible(env)))
            if not self.tape:
                raise Halt
            return {**env, **self.tape.pop(0)}
        if ("times", None, None) in self.where:
            raise Unsupported("outside step in PERFORM TIMES with a count from the data")
        seen = {c.name for c in self.p.linkage}
        # What is not a constant here is forgotten: using it later is declined.
        hidden = {k: constant(v) for k, v in env.items() if k[0] != "$" and k not in seen}
        place = (tuple(self.where), hidden)
        if place not in self.places_left:
            self.places_left.append(place)
        return {**env, f"$STOP {self.places_left.index(place)}": True}

    def here(self, cond):
        """cond, on the path being executed."""
        for p in self.path[self.base:] if cond is not False else ():
            cond = And(p, cond)
        return cond

    def lost_sign(self, f, before, after):
        """Cutting digits can leave -0. Only its bytes differ from those of 0."""
        if f.signed and f.usage != "COMP":
            self.minus_zero = Or(self.minus_zero, self.here(
                And(sem.lt(before, num(0)), sem.eq(after, num(0)))))

    def undefined(self, cond, why):
        cond = self.here(cond)
        if cond is False:
            return
        if cond is True:
            raise Undefined(why)
        self.undef = Or(self.undef, cond)

    # --- control flow ---
    @staticmethod
    def gone(env):
        out = False
        for k, v in env.items():
            if k[0] == "$":
                out = Or(out, v)
        return out

    @staticmethod
    def land(env, *flags):
        flags = ["$" + f for f in flags if "$" + f in env]
        return {k: v for k, v in env.items() if k not in flags} if flags else env

    def block(self, stmts, env):
        first = self.target.pop(0)[1] if self.target is not None else 0
        for i in range(first, len(stmts)):
            s, gone = stmts[i], self.gone(env)
            if gone is True:
                break
            env = self.within(("stmt", i), lambda: self.fork(
                Not(gone), lambda: getattr(self, "x_" + s[0])(env, *s[1:]), lambda: env))
        return env

    def span(self, env, first, last):
        """Paragraphs first to last, in order."""
        self.depth += 1
        if self.depth > 20:
            raise Unsupported("recursive PERFORM")
        if self.target is not None:
            first = self.target.pop(0)[1]
        for i in range(first, last + 1):
            name, body = self.p.paras[i]
            env = self.land(env, "TO " + name)
            env = self.land(self.within(("para", i), lambda: self.block(body, env)),
                            "PARAGRAPH")
        self.depth -= 1
        if any(k.startswith("$TO ") for k in env):
            raise Unsupported("GO TO backwards or out of the performed range")
        return env

    def x_leave(self, env, where):
        return {**env, "$" + where: True}

    def x_block(self, env, body):
        return self.block(body, env)

    def x_once(self, env, body):
        return self.land(self.block([body], env), "CYCLE", "PERFORM")

    def x_call(self, env, first, last):
        if first not in self.p.spans or last not in self.p.spans:
            raise Unsupported(f"unknown paragraph {first} or {last}")
        i, j = self.p.spans[first][0], self.p.spans[last][1]
        if i > j:
            raise Unsupported("PERFORM THRU an earlier paragraph")
        return self.span(env, i, j)

    def x_if(self, env, c, a, b):
        c = None if self.target is not None else self.cond(c, env)
        return self.either(c, env, a, b)

    def either(self, c, env, a, b):
        """Statements a if c holds, else b; or the ones resumed in."""
        if self.target is not None:
            c = self.target.pop(0)[1] == 0
        return self.fork(c, lambda: self.within(("side", 0), lambda: self.block(a, env)),
                         lambda: self.within(("side", 1), lambda: self.block(b, env)))

    def under(self, cond, run):
        if isinstance(cond, bool):
            return run()
        self.path.append(cond)
        out = run()
        self.path.pop()
        return out

    def fork(self, c, a, b):
        if c is True:
            return a()
        if c is False:
            return b()
        return self.merge(c, self.under(c, a), self.under(Not(c), b))

    def merge(self, c, a, b):
        if a is b:
            return a
        out = {}
        for k in {**a, **b}:
            x, y = a.get(k, False), b.get(k, False)
            if x is not y:
                x = Or(And(c, x), And(Not(c), y)) if k[0] == "$" else \
                    self.choose(self.p.cells[k], c, x, y)
            out[k] = x
        return out

    def choose(self, cell, c, a, b):
        """c ? a : b, for two contents of a cell."""
        if isinstance(a, Txt) != isinstance(b, Txt) and UNSET not in (a, b):
            if cell.signed and cell.field.usage == "DISPLAY" and self.minus_zero is not False:
                # bytes_of would rule out inputs on which nobody reads the bytes
                raise Unsupported(f"{cell.name}: bytes or a possible negative zero")
            a, b = self.bytes_of(cell, a), self.bytes_of(cell, b)
        return sem.ite(c, a, b)

    def x_times(self, env, n, body):
        if self.target is not None:
            _, i, n = self.target.pop(0)
            n = num(n)
            return self.land(self._time(env, n, body, i), "PERFORM")
        n = self.number(n, env)
        if n.s:
            raise Unsupported("PERFORM TIMES with a fractional count")
        return self.land(self._times(env, n, body, 0), "PERFORM")

    def _time(self, env, n, body, i):
        frame = ("times", i, n.t) if n.const else ("times", None, None)
        env = self.within(frame, lambda: self.block([body], env))
        return self._times(self.land(env, "CYCLE"), n, body, i + 1)

    def loop(self, env, stop, n, again):
        """One step of a loop that ends when `stop()` holds or control left it."""
        left = self.gone(env)
        if left is True:
            return env
        stop = self.under(Not(left), stop)
        c = settle(Or(left, stop), self.path)
        if c is True:
            return env
        if n >= MAX_LOOP:
            raise Unsupported(f"loop not bounded by {MAX_LOOP} iterations")
        return self.fork(c, lambda: env, again)

    def _times(self, env, n, body, i):
        return self.loop(env, lambda: Not(sem.lt(num(i), n)), i,
                         lambda: self._time(env, n, body, i))

    def x_until(self, env, var, until, body):
        if self.target is not None:
            self.target.pop(0)
            return self.land(self._again(env, var, until, body, 0), "PERFORM")
        if var:
            env = self.x_move(env, var[1], [var[0]])
        return self.land(self._until(env, var, until, body, 0), "PERFORM")

    def _until(self, env, var, until, body, n):
        return self.loop(env, lambda: self.cond(until, env), n,
                         lambda: self._again(env, var, until, body, n))

    def _again(self, env, var, until, body, n):
        before, done = None if self.target is not None else env, len(self.events)
        env = self.within(("until",), lambda: self.block([body], env))
        env = self.land(env, "CYCLE")
        if self.p.steps and before is not None and not var and len(self.events) == done:
            left = self.gone(env)
            if stuck(left, [(env[c], before[c]) for c in self.p.cells], self.path):
                self.undefined(Not(left), "a loop that never ends")
                return env
        if var:
            env = self.block([("arith", [(var[0], False, ("+", ("f", var[0]), var[2]))],
                               None, None)], env)
        return self._until(env, var, until, body, n + 1)

    # --- storage ---
    def places(self, ref, env):
        """[(condition, index tuple)] a reference may denote, one of them true."""
        out = [(True, ())]
        for sub, (count, _) in zip(ref.subs, ref.field.dims):
            v = self.number(sub, env)
            if v.s:
                raise Unsupported("fractional subscript")
            self.undefined(Or(sem.lt(v, num(1)), sem.lt(num(count), v)),
                           f"subscript of {ref.field.name} outside its table")
            hits = [(sem.eq(v, num(k)), k)
                    for k in range(max(1, v.lo), min(count, v.hi) + 1)]
            out = [(And(c, h), (*ix, k)) for c, ix in out for h, k in hits if h is not False]
            if len(out) > MAX_PLACES:
                raise Unsupported(f"subscript of {ref.field.name} has too many values")
        if not out:
            raise Unsupported(f"subscript of {ref.field.name} always outside its table")
        return out

    def window(self, ref, index, env):
        """(first byte, number of bytes) in the record."""
        f = ref.field
        at = f.offset + sum((i - 1) * d[1] for i, d in zip(index, f.dims))
        if not ref.mod:
            return at, f.size
        start, n = self.cut(ref, env)
        if not (start.const and n.const):
            raise Unsupported("reference modification that depends on the data")
        if start.t < 1 or n.t < 1 or start.t + n.t - 1 > f.size:
            self.undefined(True, f"reference modification outside {f.name}")
            raise Unsupported(f"reference modification outside {f.name}")
        return at + start.t - 1, n.t

    def cut(self, ref, env):
        """(start, length) of a reference modification."""
        f = ref.field
        start = self.number(ref.mod[0], env)
        n = self.number(ref.mod[1], env) if ref.mod[1] else \
            sem.sub(num(f.size + 1), start)
        if start.s or n.s:
            raise Unsupported("fractional reference modification")
        return start, n

    def raw(self, ref, env):
        """The bytes of an item, as Txt or Var."""
        f = ref.field
        if f.usage != "DISPLAY":
            raise Unsupported(f"the bytes of {f.usage} item {f.name}")
        mod = ref.mod or (("lit", num(1)), ("lit", num(f.size)))
        return self.get(Ref(f, ref.subs, mod), env)

    def content(self, cell, v):
        """What a cell holds, as its PICTURE reads it."""
        if v is UNSET:
            raise Unsupported(f"{cell.name} is used before it is set")
        return self.as_number(cell.field, v) if isinstance(v, Txt) and not cell.text else v

    def as_number(self, f, raw):
        if f.usage == "COMP":
            return self.as_binary(f, raw)
        *rest, last = raw.t
        if raw.num is not None and not f.signed:
            v = raw.num
        else:
            minus = And(last >= 112, last <= 121) if f.signed else False  # 'p' to 'y'
            ok = And(sem.all_digits(rest), Or(sem.all_digits([last]), minus))
            self.undefined(Not(ok), f"{f.name} holds something other than digits")
            unit = last - 64 if minus is True else last if minus is False else \
                z3.If(minus, last - 64, last)
            v = sem.whole(Txt((*rest, unit)))
            self.minus_zero = Or(self.minus_zero, self.here(
                And(minus, sem.eq(v, num(0)))))
            v = sem.ite(minus, sem.neg(v), v)
        return sem.mk(v.t, f.scale, v.lo, v.hi)

    def as_binary(self, f, raw):
        """COMP is big-endian two's complement."""
        t, top = 0, 256 ** len(raw)
        for ch in raw.t:
            t = t * 256 + ch
        v = sem.upto(t, top - 1)
        if f.signed:
            v = sem.ite(sem.lt(v, num(top // 2)), v, sem.sub(v, num(top)))
        most = num(10 ** f.digits - 1)
        self.undefined(Or(sem.lt(most, v), sem.lt(v, sem.neg(most))),
                       f"{f.name} holds more than its PICTURE")
        if v.const:
            return num(v.t, f.scale)
        return sem.mk(v.t, f.scale, max(v.lo, -most.t), min(v.hi, most.t))

    def bytes_of(self, cell, v) -> Txt:
        f = cell.field
        if v is UNSET:
            raise Unsupported(f"{cell.name} is used before it is set")
        if f.usage == "COMP-3":
            raise Unsupported(f"the bytes of {f.usage} item {f.name}")
        if isinstance(v, Txt):
            return v
        if f.usage == "COMP":
            t = v.t
            if f.signed:
                whole = num(v.t) if v.const else Val(v.t, 0, v.lo, v.hi)
                t = sem.ite(sem.lt(v, num(0)), sem.add(whole, num(256 ** f.size)), whole).t
            return Txt(tuple(t // 256 ** i % 256 if isinstance(t, int) else
                             z3.simplify(t / 256 ** i % 256) for i in reversed(range(f.size))))
        raw = sem.digits(Val(v.t, 0, v.lo, v.hi), f.digits)
        minus = sem.lt(v, num(0)) if f.signed else False
        if f.signed:
            self.undefined(And(self.minus_zero, sem.eq(v, num(0))),
                           f"the bytes of {f.name}, which may be a negative zero")
        if minus is False:
            return raw
        last = raw.t[-1]
        last = last + 64 if minus is True else z3.If(minus, last + 64, last)
        return Txt((*raw.t[:-1], last))

    def overlap(self, area, at, n):
        for c in self.p.areas[area]:
            if c.offset < at + n and at < c.offset + c.size:
                yield c, c.offset - at

    def get(self, ref, env):
        """The value a reference denotes: Val, or text for text and groups."""
        f, out = ref.field, None
        if ref.mod:
            start, n = self.cut(ref, env)
            if not (start.const and n.const):
                end = sem.sub(sem.add(start, n), num(1))
                self.undefined(Or(Or(sem.lt(start, num(1)), sem.lt(n, num(1))),
                                  sem.lt(num(f.size), end)),
                               f"reference modification outside {f.name}")
                return sem.cut(self.raw(Ref(f, ref.subs), env),
                               sem.picks(sem.sub(start, num(1)), 0, f.size - 1),
                               sem.picks(end, 1, f.size))
        for c, index in reversed(self.places(ref, env)):
            def one():
                if not f.view and not ref.mod:
                    cell = self.p.cells[cell_name(f, index)]
                    return self.content(cell, env[cell.name])
                if f.usage == "COMP-3":
                    raise Unsupported(f"{f.usage} item {f.name} under REDEFINES")
                at, n = self.window(ref, index, env)
                whole = [None] * n
                num_ = None
                for cell, off in self.overlap(f.area, at, n):
                    raw = self.bytes_of(cell, env[cell.name])
                    if off == 0 and len(raw) == n:
                        num_ = raw.num
                    for i, ch in enumerate(raw.t):
                        if 0 <= off + i < n:
                            whole[off + i] = ch
                raw = Txt(tuple(whole), num_)
                return self.as_number(f, raw) if f.kind == "num" and not ref.mod else raw
            v = self.under(c, one)
            out = v if out is None else sem.ite(c, v, out)
        return out

    def put(self, ref, env, value):
        """env with the referenced data replaced: a Val for a number, or bytes."""
        f, new = ref.field, dict(env)
        for c, index in self.places(ref, env):
            if not f.view and not ref.mod:
                changes = [(self.p.cells[cell_name(f, index)], value)]
            else:
                at, n = self.window(ref, index, env)
                raw = value if isinstance(value, Txt) else \
                    self.bytes_of(Cell(f, index), value)
                changes = []
                for cell, off in self.overlap(f.area, at, n):
                    if cell.field.usage == "COMP-3":
                        raise Unsupported(f"the bytes of {cell.field.usage} item {cell.name}")
                    if 0 <= off and off + cell.size <= n:
                        part = Txt(raw.t[off:off + cell.size],
                                   raw.num if cell.size == n else None)
                    else:
                        old = self.under(c, lambda: self.bytes_of(cell, env[cell.name])).t
                        part = Txt(tuple(raw.t[off + i] if 0 <= off + i < n else ch
                                         for i, ch in enumerate(old)))
                    changes.append((cell, part))
            for cell, v in changes:
                new[cell.name] = v if c is True else \
                    self.choose(cell, c, v, new[cell.name])
        return new

    def inside(self, ref, env):
        """The cells under a group, when its place does not depend on the data."""
        places = self.places(ref, env)
        if len(places) > 1 or ref.mod or places[0][0] is not True:
            raise Unsupported(f"whole {ref.field.name} at a data-dependent place")
        at, n = self.window(ref, places[0][1], env)
        return [(c, off) for c, off in self.overlap(ref.field.area, at, n)]

    # --- statements ---
    def x_initialize(self, env, refs):
        for ref in refs:
            f = ref.field
            if f.kind != "group":
                if ref.mod:
                    raise Unsupported("INITIALIZE of part of an item")
                env = self.put(ref, env, fit(Fig(32), f.size) if f.text
                               else num(0, f.scale))
                continue
            if f.alias:
                raise Unsupported("INITIALIZE of a group under REDEFINES")
            env = dict(env)
            for cell, _ in self.inside(ref, env):
                if not cell.field.filler:
                    env[cell.name] = fit(Fig(32), cell.size) if cell.text \
                        else num(0, cell.scale)
        return env

    def x_move(self, env, src, targets):
        for to in targets:
            self._no_overlap(src, to)
            f = to.field
            if src[0] == "f" and src[1].field.kind == f.kind == "group" and \
                    not src[1].mod and not to.mod:
                copied = self._copy(env, src[1], to)
                if copied:
                    env = copied
                    continue
            v = self.expr(src, env)[0]
            if f.kind != "num" or to.mod:
                _, n = self.window(to, (1,) * len(f.dims), env)
                if isinstance(v, Val):
                    if f.kind == "group" and not to.mod:
                        raise Unsupported("MOVE of a number to a group")
                    v = self.as_text(src, v, strict=False)
                env = self.put(to, env, fit(v, n))
                continue
            if isinstance(v, (Txt, Var)):
                if src[0] == "fn" or isinstance(v, Var):
                    raise Unsupported("MOVE of text from a FUNCTION to a number")
                if src[0] == "f" and src[1].field.kind == "group":
                    raise Unsupported("MOVE of a group to a number")
                self.undefined(Not(sem.all_digits(v.t)),
                               f"MOVE of text that is not a number to {f.name}")
                v = sem.whole(v)
            v = number(v)
            held = store(f, v, None)[0]
            self.lost_sign(f, v, held)
            env = self.put(to, env, held)
        return env

    def _no_overlap(self, src, to):
        if src[0] != "f" or src[1].field.area != to.field.area:
            return
        a, b = src[1], to
        if a.field == b.field and not a.mod and not b.mod:
            return
        if not (a.field.view or b.field.view or a.mod or b.mod):
            return

        def extent(f):
            return f.offset, f.offset + f.size + sum((n - 1) * s for n, s in f.dims)
        (p, q), (r, t) = extent(a.field), extent(b.field)
        if p < t and r < q:
            raise Unsupported("MOVE between overlapping items")

    def _copy(self, env, src, to):
        """Group MOVE between equal layouts, which works for packed items too."""
        try:
            a, b = self.inside(src, env), self.inside(to, env)
        except Undefined:
            raise
        except Unsupported:
            return None

        def shape(cells):
            return [(off, c.size, c.field.kind, c.digits, c.scale, c.signed, c.field.usage)
                    for c, off in cells]
        if shape(a) != shape(b) or not a:
            return None
        if any(env[c.name] is UNSET for c, _ in a):
            raise Unsupported(f"{src.field.name} is used before it is set")
        return {**env, **{y.name: env[x.name] for (x, _), (y, _) in zip(a, b)}}

    def x_arith(self, env, targets, err, ok):
        if self.target is not None:
            return self._on_size(None, env, err, ok)
        fields = [ref.field for ref, _, _ in targets]
        if any(ref.mod for ref, _, _ in targets):
            raise Unsupported("arithmetic on part of an item")
        if len(targets) > 1:
            if len(set(fields)) < len(fields):
                raise Unsupported("repeated receiving field")
            if any(f.view for f in fields) or any(ref.subs for ref, _, _ in targets):
                raise Unsupported("several receivers, one under REDEFINES or OCCURS")
        if len({id(e) for _, _, e in targets}) == 1:
            # one expression, several receivers: evaluated once, up front
            vals = [self.value(targets[0][2], env)] * len(targets)
        else:
            vals = [self.value(e, env) for _, _, e in targets]
        bad, new = False, env
        for (ref, rounded, _), (v, zero) in zip(targets, vals):
            new, over = self._receive(new, ref, v, rounded, zero, err is not None)
            bad = Or(bad, Or(zero, over))
        return self._on_size(bad, new, err, ok)

    def _receive(self, env, ref, v, rounded, zero, keep):
        f = ref.field
        if f.text:
            raise Unsupported("arithmetic on text")
        old = None
        if keep or zero is not False:
            if f.view or ref.subs or not isinstance(env[f.name], Val):
                # Keeping the old content is not reading it: it may be anything.
                val, over = store(f, v, None, rounded)
                skip = Or(zero, over) if keep else zero

                def write():
                    self.lost_sign(f, v, val)
                    return self.put(ref, env, val)
                return self.fork(skip, lambda: env, write), over
            old = self.get(ref, env)
        val, over = store(f, v, old, rounded, keep)
        self.lost_sign(f, v, val)
        return self.put(ref, env, val if zero is False else sem.ite(zero, old, val)), over

    def _on_size(self, bad, new, err, ok):
        if err is None and ok is None:
            return new
        if err is None:
            raise Unsupported("NOT ON SIZE ERROR without ON SIZE ERROR")
        return self.either(bad, new, err, ok or [])

    def x_divide(self, env, ref, rounded, e, rest, err, ok):
        """DIVIDE ... REMAINDER: the remainder belongs to the truncated quotient."""
        if self.target is not None:
            return self._on_size(None, env, err, ok)
        if ref.mod or rest.mod or ref.subs or rest.subs or ref.field.view or rest.field.view:
            raise Unsupported("REMAINDER with a receiver under REDEFINES or OCCURS")
        (a, _), (b, _) = self.value(e[1], env), self.value(e[2], env)
        v, zero = self.value(e, env)
        new, over = self._receive(env, ref, v, rounded, zero, err is not None)
        left = sem.sub(a, sem.mul(sem.rescale(v, ref.field.scale), b))
        new, over2 = self._receive(new, rest, left, False, zero, err is not None)
        return self._on_size(Or(zero, Or(over, over2)), new, err, ok)

    def x_string(self, env, parts, to, at, err, ok):
        if self.target is not None:
            return self.either(None, env, err or [], ok or [])
        for e in [x for part in parts for x in part if x and x[0] == "f"]:
            self._apart(e[1], to)
        if at:
            self._apart(at, to)
        f = to.field
        if f.kind == "num" or len(self.places(to, env)) > 1:
            raise Unsupported("STRING into a number or a data-dependent place")
        old = self.raw(to, env)
        if isinstance(old, Var):
            raise Unsupported("reference modification that depends on the data")
        n, first = len(old), num(1)
        if at:
            if at.field.kind != "num" or at.field.scale or at.mod:
                raise Unsupported("POINTER that is not a whole number")
            first = self.get(at, env)
            if not first.const:
                raise Unsupported("STRING at a POINTER that depends on the data")
            if not 1 <= first.t <= n:
                return self.either(True, env, err or [], ok or [])
        skip, text = first.t - 1, Txt(())
        for e, by in parts:
            text = sem.cat(text, self._piece(e, by, env), n - skip)
        size = sem.length(text)
        there = text.over() if isinstance(text, Var) else [True] * len(text)
        new = [*old.t[:skip], *(ch if c is True else sem.ite(
            c, sem.upto(ch, 255), sem.upto(was, 255)).t
            for c, ch, was in zip(there, text.t, old.t[skip:]))]
        env = self.put(to, env, Txt((*new, *old.t[len(new):])[:n]))
        over = sem.lt(num(n - skip), size)
        if at:
            end = sem.add(first, sem.ite(over, num(n - skip), size))
            g = at.field
            self.undefined(Not(sem.lt(end, num(10 ** g.digits))), f"{g.name} is too small")
            env = self.put(at, env, end)
        return self.either(over, env, err or [], ok or []) if err or ok else env

    def _piece(self, e, by, env):
        """What one item adds to a STRING."""
        text = self.text(e, env)
        if by is None:
            return text
        found, none = sem.find(text, self.text(by, env))
        ends = dict(sem.sizes(text))
        for k, c in ends.items():
            found[k] = Or(found.get(k, False), And(none, c))
        return sem.cut(text, {0: True}, found)

    def _apart(self, a, b):
        """Declines items that share storage."""
        def extent(f):
            return f.offset, f.offset + f.size + sum((n - 1) * s for n, s in f.dims)
        (p, q), (r, t) = extent(a.field), extent(b.field)
        if a.field.area == b.field.area and p < t and r < q:
            raise Unsupported("STRING between overlapping items")

    # --- expressions ---
    def text(self, e, env):
        """The bytes an operand of a FUNCTION or STRING stands for."""
        if e[0] == "f":
            return self.raw(e[1], env)
        v = self.expr(e, env)[0]
        if isinstance(v, Fig):
            return Txt((v.code,))
        return self.as_text(e, v) if isinstance(v, Val) else v

    def function(self, name, e, how, env):
        if e[0] == "lit" and name != "LENGTH":
            raise Unsupported(f"FUNCTION {name} of a literal")
        if name == "LENGTH":
            if e[0] == "f" and not e[1].mod:
                return num(e[1].field.size)
            return sem.length(self.text(e, env))
        if e[0] == "f" and e[1].field.signed:
            raise Unsupported(f"FUNCTION {name} of a signed number")
        v = self.text(e, env)
        if name == "TRIM":
            return sem.strip(v, lambda c: sem.is_char(c, 32), how != "TRAILING", how != "LEADING")
        return sem.each(v, sem.shift_case(97, 122, -32) if name == "UPPER-CASE"
                        else sem.shift_case(65, 90, 32))

    def number(self, e, env) -> Val:
        v, zero = self.value(e, env)
        if zero is not False:
            raise Unsupported("division inside a subscript or count")
        return v

    def value(self, e, env):
        """(number, condition under which a zero division happened)"""
        v, zero = self.expr(e, env)
        return number(v), zero

    def expr(self, e, env):
        """Like value, but also text and figurative constants."""
        k = e[0]
        if k == "lit":
            return e[1], False
        if k == "f":
            return self.get(e[1], env), False
        if k == "fn":
            return self.function(*e[1:], env), False
        (a, za), (b, zb) = self.value(e[1], env), self.value(e[2], env)
        z = Or(za, zb)
        if k == "+":
            return sem.add(a, b), z
        if k == "-":
            return sem.sub(a, b), z
        if k == "*":
            return sem.mul(a, b), z
        if _sum_with_div(e[1]) or _sum_with_div(e[2]):
            # libcob drops the scale of a zero quotient, so the precision of a
            # later division would depend on the data.
            raise Unsupported("division of or by a sum that contains a division")
        s = a.s - b.s
        return (sem.divide(a, b, s + DIV_DIGITS + max(0, -s)),
                Or(z, sem.eq(b, num(0))))

    def as_text(self, e, v, strict=True) -> Txt:
        """A whole number as the characters a MOVE or comparison with text sees."""
        if e[0] == "lit" and len(e) > 2 and e[2] and e[2].isdigit():
            return sem.text(e[2])
        if e[0] != "f" or e[1].field.scale or (strict and (
                e[1].field.signed or e[1].field.usage != "DISPLAY")):
            raise Unsupported("this kind of number used as text")
        return sem.digits(v, e[1].field.digits)

    def cond(self, c, env):
        k = c[0]
        if k == "not":
            return Not(self.cond(c[1], env))
        if k in ("and", "or"):
            a = self.cond(c[1], env)
            if a is (k == "or"):
                return a
            b = self.under(a if k == "and" else Not(a), lambda: self.cond(c[2], env))
            return (And if k == "and" else Or)(a, b)
        if k == "digits":
            f = c[1].field
            if f.kind == "num":
                raise Unsupported("class test on a number")
            v = self.get(c[1], env)
            return sem.all_digits(v.t) if isinstance(v, Txt) else \
                sem.every(v, lambda ch: sem.between(ch, 48, 57))
        if k == "c88":
            e, out = ("f", c[1]), False
            v = self.get(c[1], env)
            for lo, hi in c[2]:
                one = self.compare("=", e, v, ("lit", lo), lo) if lo is hi else \
                    And(self.compare(">=", e, v, ("lit", lo), lo),
                        self.compare("<=", e, v, ("lit", hi), hi))
                out = Or(out, one)
            return out
        (a, za), (b, zb) = self.expr(c[2], env), self.expr(c[3], env)
        if Or(za, zb) is not False:
            raise Unsupported("division inside a condition")
        return self.compare(c[1], c[2], a, c[3], b)

    def compare(self, op, ea, a, eb, b):
        for v, w in ((a, b), (b, a)):
            if isinstance(v, Var) and not (isinstance(w, (Txt, Var)) or w == Fig(32)):
                # cobc 3.1.2 finds an empty text equal to any figurative constant
                raise Unsupported("comparison of text of varying length with this operand")
        zero = Fig(48)
        if isinstance(a, Val) and isinstance(b, Val) or \
                isinstance(a, Val) and b == zero or isinstance(b, Val) and a == zero:
            return sem.compare(op, number(a), number(b))
        for e, v, other, w in ((ea, a, eb, b), (eb, b, ea, a)):
            if isinstance(v, Val) and other[0] == "lit" and isinstance(w, Txt) and \
                    len(w) > len(self.as_text(e, v)):
                # cobc 3.1.2 treats 99 < "0123" unlike the same test on a variable
                raise Unsupported("comparison of a number with a longer text literal")
        if isinstance(a, Val):
            a = self.as_text(ea, a)
        if isinstance(b, Val):
            b = self.as_text(eb, b)
        if isinstance(a, Fig) and isinstance(b, Fig):
            raise Unsupported("comparison of two figurative constants")
        n = max(len(x.t) for x in (a, b) if not isinstance(x, Fig))
        return sem.compare(op, fit(a, n), fit(b, n))


def _has_div(e):
    return e[0] == "/" or (e[0] in "+-*" and (_has_div(e[1]) or _has_div(e[2])))


def _sum_with_div(e):
    if e[0] in ("+", "-"):
        return _has_div(e)
    return e[0] in ("*", "/") and (_sum_with_div(e[1]) or _sum_with_div(e[2]))


# Tells the values of a term on sample inputs, while a proof is under way.
WITNESS: list = []


def settle(c, path):
    """Decide a loop condition from the path taken so far, if that is easy."""
    if isinstance(c, bool):
        return c
    guesses = (True, False)  # a loop on a path that cannot be taken ends
    for more in (True, False) if WITNESS and not any(x is False for x in path) else ():
        # Samples on the path that disagree about c save asking the solver.
        seen = [WITNESS[0].values(x) for x in (*path, c) if not isinstance(x, bool)]
        found = {row[-1]: i for i, row in enumerate(zip(*seen)) if all(row[:-1])} \
            if None not in seen else {}
        if len(found) == 2:
            return c
        guesses = tuple(found) or guesses
        if not found or not more or not WITNESS[0].vary(next(iter(found.values()))):
            break
    for guess in guesses:
        solver = z3.Solver()
        solver.set("timeout", 1000)
        solver.add(*path, Not(c) if guess else c)
        if solver.check() == z3.unsat:
            return guess
    return c


def constant(v):
    """v if it does not depend on the input, else UNSET."""
    if isinstance(v, sem.Chr):
        return v if v.v.const else UNSET
    plain = v is None or isinstance(v, bool) or type(v).__name__ in ("Mode", "RecRef") or \
        isinstance(v, Val) and v.const or \
        isinstance(v, Txt) and all(isinstance(ch, int) for ch in v.t)
    return v if plain else UNSET


def stuck(left, pairs, path):
    """Whether a loop body surely changed nothing, unless control left it."""
    same = True
    for a, b in pairs:
        if a is b:
            continue
        if isinstance(a, Val) and isinstance(b, Val) or isinstance(a, Txt) and isinstance(b, Txt):
            one = sem.eq(a, b)
        elif isinstance(a, (bool, z3.BoolRef)) and isinstance(b, (bool, z3.BoolRef)):
            one = Or(And(a, b), And(Not(a), Not(b)))
        else:
            one = False
        same = And(same, one)
        if same is False:
            return False
    return left is not True and settle(Or(left, same), path) is True


def merge(c, a, b):
    """Two Java environments with the same names; c picks the first."""
    if c is True:
        return a()
    if c is False:
        return b()
    a, b = a(), b()
    return {k: a[k] if a[k] is b[k] else sem.ite(c, a[k], b[k]) for k in a}
