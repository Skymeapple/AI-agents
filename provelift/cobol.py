"""Parser and interpreter for a fixed-format-free COBOL subset.

Semantics follow GnuCOBOL 3.1.2 with default flags, as observed by
tests/test_provelift.py and `python -m provelift.cli calibrate`. Anything not
modelled raises Unsupported, so it can never be reported as proved.
"""
from __future__ import annotations

import re
from dataclasses import dataclass, field, replace

import z3

from . import sem
from .sem import And, Chr, Not, Or, Unsupported, Val, num

# Decimal places a quotient gains before further arithmetic (COB_MAX_DIGITS in
# libcob/common.h; checked against the compiler by the calibration tests).
DIV_DIGITS = 38
MAX_LOOP = 200
MAX_DIGITS = 18  # the COBOL-85 limit for a numeric PICTURE


@dataclass(frozen=True)
class Field:
    name: str
    text: bool
    digits: int = 0
    scale: int = 0
    signed: bool = False
    value: object = None

    @property
    def java(self):
        head, *rest = self.name.lower().split("-")
        return head + "".join(w.capitalize() for w in rest)


@dataclass
class Program:
    name: str
    source: str
    fields: dict = field(default_factory=dict)
    linkage: list = field(default_factory=list)
    conds: dict = field(default_factory=dict)
    paras: dict = field(default_factory=dict)
    main: list = field(default_factory=list)


TOKEN = re.compile(r"""\s*(?:(\d+\.\d+|\.\d+|\d+)(?![\w-])|("[^"]*"|'[^']*')
    |([A-Za-z0-9][A-Za-z0-9-]*)|(<=|>=|<>|\*\*|[-+*/()=<>.,]))""", re.X)
VERBS = {"COMPUTE", "ADD", "SUBTRACT", "MULTIPLY", "DIVIDE", "MOVE", "IF",
         "EVALUATE", "PERFORM", "CONTINUE", "GOBACK", "SET"}
STOP = {"ELSE", "WHEN", "ON", "NOT", "SIZE", "."}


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
        elif p != ",":
            out.append(("w", p))
    return out


def parse_pic(pic):
    flat = re.sub(r"(.)\((\d+)\)", lambda m: m[1] * int(m[2]), pic.upper())
    if flat == "X":
        return dict(text=True)
    m = re.fullmatch(r"(S?)(9*)(?:V(9*))?", flat)
    if not m or not (m[2] or m[3]):
        raise Unsupported(f"PICTURE {pic}")
    digits = len(m[2]) + len(m[3] or "")
    if digits > MAX_DIGITS:
        raise Unsupported(f"PICTURE {pic} has more than {MAX_DIGITS} digits")
    return dict(text=False, digits=digits, scale=len(m[3] or ""), signed=bool(m[1]))


def parse(source: str) -> Program:
    src = re.sub(r"\*>.*", "", source)
    m = re.search(r"PROGRAM-ID\s*\.\s*([\w-]+)([^.]*)\.", src, re.I)
    if not m or "INITIAL" not in m[2].upper():
        raise Unsupported("PROGRAM-ID must be present and IS INITIAL")
    prog = Program(m[1].upper(), source)
    parts = re.split(r"\bPROCEDURE\s+DIVISION\b([^.]*)\.", src, flags=re.I)
    if len(parts) != 3:
        raise Unsupported("need exactly one PROCEDURE DIVISION")
    _data(prog, parts[0])
    _Parser(prog, tokenize(parts[2])).program()
    return prog


def _data(prog, text):
    m = re.search(r"\bDATA\s+DIVISION\s*\.(.*)", text, re.I | re.S)
    if not m:
        raise Unsupported("no DATA DIVISION")
    section, last = None, None
    for entry in re.split(r"\.(?:\s+|$)", m[1]):
        entry = " ".join(entry.split())
        if not entry:
            continue
        if s := re.fullmatch(r"(WORKING-STORAGE|LINKAGE) SECTION", entry, re.I):
            section = s[1].upper()
            continue
        d = re.fullmatch(r"(\d+) ([\w-]+)(.*)", entry)
        if not d or not section:
            raise Unsupported(f"data entry {entry!r}")
        level, name, rest = int(d[1]), d[2].upper(), d[3].strip()
        if level == 88:
            v = re.fullmatch(r"VALUES?(?: IS| ARE)? (.+)", rest, re.I)
            if not v or last is None:
                raise Unsupported(f"data entry {entry!r}")
            prog.conds[name] = (last, _values(v[1]))
            continue
        if name in prog.fields:
            raise Unsupported(f"duplicate name {name}")
        if not rest:
            if level != 1:
                raise Unsupported("nested groups")
            continue
        f = re.fullmatch(
            r"PIC(?:TURE)?(?: IS)? (\S+)"
            r"(?: (?:USAGE(?: IS)? )?(COMP-3|PACKED-DECIMAL|DISPLAY))?"
            r"(?: VALUE(?: IS)? (\S+|\"[^\"]*\"))?", rest, re.I)
        if not f:
            raise Unsupported(f"data clause {rest!r}")
        pic = parse_pic(f[1])
        value = None
        if section == "WORKING-STORAGE":
            if f[3] is None:
                raise Unsupported(f"{name} has no VALUE, so its start is undefined")
            value = _values(f[3])[0][0]
            if isinstance(value, Chr) != pic["text"]:
                raise Unsupported(f"VALUE of {name} does not match its PICTURE")
        last = Field(name, value=value, **pic)
        if value is not None and not pic["text"]:
            held = store(last, value, num(0))[0]  # also gives it the field's scale
            if sem.compare("<>", held, value):
                raise Unsupported(f"VALUE of {name} does not fit")
            last = replace(last, value=held)
        prog.fields[name] = last
        if section == "LINKAGE":
            prog.linkage.append(last)
    if not prog.linkage:
        raise Unsupported("no LINKAGE fields")


def _literal(kind, text):
    if kind == "str":
        if len(text) != 1:
            raise Unsupported("text literals longer than one character")
        return Chr(ord(text))
    if text in ("ZERO", "ZEROS", "ZEROES"):
        return num(0)
    if text in ("SPACE", "SPACES"):
        return Chr(32)
    return sem.parse_num(text)


def _values(text):
    """88-level / VALUE list as [(low, high)]."""
    toks, out, i = tokenize(text), [], 0

    def one():
        nonlocal i
        sign = 1
        if toks[i][1] in "+-":
            sign, i = (-1 if toks[i][1] == "-" else 1), i + 1
        k, t = toks[i]
        if k == "w" and t[:4] not in ("ZERO", "SPAC"):
            raise Unsupported(f"value {t}")
        i += 1
        v = _literal(k, t)
        return sem.neg(v) if sign < 0 else v

    while i < len(toks):
        lo = hi = one()
        if i < len(toks) and toks[i][1] in ("THRU", "THROUGH"):
            i += 1
            hi = one()
        out.append((lo, hi))
    return out


class _Parser:
    def __init__(self, prog, toks):
        self.p, self.t, self.i = prog, toks, 0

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
        name, body, order = None, [], []
        while self.i < len(self.t):
            if self.peek() not in VERBS and self.peek(1) == "." and \
                    self.peek() and self.peek() != "EXIT":
                name, body = self.peek(), []
                if name in self.p.paras:
                    raise Unsupported("duplicate paragraph")
                self.i += 2
                self.p.paras[name] = body
                order.append(body)
                continue
            if name is None and not order:
                name = ""
                order.append(body)
            body.extend(self.block())
            self.need(".")
        for body in order:
            for s in body:
                if s[0] == "goback":
                    return
                self.p.main.append(s)
        raise Unsupported("no GOBACK reached by the main paragraph")

    def block(self):
        out = []
        while self.peek() in VERBS:
            out.append(self.stmt())
        if not out:
            self.need("a supported statement")
        return out

    def fld(self):
        k, t = self.t[self.i] if self.i < len(self.t) else ("", "")
        if k != "w" or t not in self.p.fields:
            raise Unsupported(f"unknown data name {t}")
        self.i += 1
        return self.p.fields[t]

    def targets(self, stop=()):
        out = []
        while self.peek() in self.p.fields:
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
        return ("goback",)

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
        if self.need("INTO", "BY") == "BY":
            e = ("/", a, self.operand())
            self.need("GIVING")
            tg = [(f, r, e) for f, r in self.targets()]
        else:
            return self._giving(lambda x: ("/", x, a), "END-DIVIDE")
        if self.peek() == "REMAINDER":
            raise Unsupported("DIVIDE ... REMAINDER")
        return ("arith", tg, *self.size("END-DIVIDE"))

    def s_move(self):
        src = self.operand()
        self.need("TO")
        out = [self.fld()]
        while self.peek() in self.p.fields:
            out.append(self.fld())
        return ("move", src, out)

    def s_set(self):
        name = self.peek()
        if name not in self.p.conds:
            raise Unsupported("SET is only supported as SET condition-name TO TRUE")
        self.i += 1
        self.need("TO")
        self.need("TRUE")
        f, vals = self.p.conds[name]
        return ("move", ("lit", vals[0][0]), [f])

    def s_if(self):
        c = self.cond()
        self.take("THEN")
        a = self.block()
        b = self.block() if self.take("ELSE") else []
        if not self.take("END-IF") and self.peek() != ".":
            raise Unsupported("IF without END-IF")
        return ("if", c, a, b)

    def s_evaluate(self):
        if self.take("TRUE"):
            subj = None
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
            return self.cond()
        lo = self.expr()
        if self.take("THRU", "THROUGH"):
            hi = self.expr()
            return ("and", ("cmp", ">=", subj, lo), ("cmp", "<=", subj, hi))
        return ("cmp", "=", subj, lo)

    def s_perform(self):
        para = None
        if self.peek() and self.peek() not in VERBS and self.peek() not in \
                ("VARYING", "UNTIL", "WITH", "TEST") and self.peek(1) != "TIMES":
            para, self.i = self.peek(), self.i + 1
            if self.peek() in ("THRU", "THROUGH"):
                raise Unsupported("PERFORM THRU")
        times = var = until = None
        if self.take("VARYING"):
            f = self.fld()
            self.need("FROM")
            a = self.operand()
            self.need("BY")
            b = self.operand()
            self.need("UNTIL")
            var, until = (f, a, b), self.cond()
        elif self.take("UNTIL"):
            until = self.cond()
        elif self.i + 1 < len(self.t) and self.t[self.i + 1][1] == "TIMES":
            times = self.operand()
            self.i += 1
        if para is not None:
            body = ("call", para)
        else:
            body = ("block", self.block())
            self.need("END-PERFORM")
        if times:
            return ("times", times, body)
        if until:
            return ("until", var, until, body)
        return body

    # expressions
    def operand(self):
        sign = self.take("-", "+")
        k, t = self.t[self.i] if self.i < len(self.t) else ("", "")
        if k in ("num", "str") or t[:4] == "ZERO" or t[:5] == "SPACE":
            self.i += 1
            v = _literal(k, t)
            return ("lit", sem.neg(v) if sign == "-" else v)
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
        if self.take("NOT"):
            return ("not", self.cnot())
        if self.peek() in self.p.conds:
            self.i += 1
            return ("c88", self.p.conds[self.t[self.i - 1][1]])
        save = self.i
        if self.take("("):
            try:
                c = self.cond()
                self.need(")")
                return c
            except Unsupported:
                self.i = save
        a = self.expr()
        self.take("IS")
        neg = bool(self.take("NOT"))
        op = self.need("=", "<", ">", "<=", ">=", "<>", "EQUAL", "GREATER", "LESS")
        if op == "EQUAL":
            self.take("TO")
            op = "="
        elif op in ("GREATER", "LESS"):
            self.take("THAN")
            op = ">" if op == "GREATER" else "<"
            if self.take("OR"):
                self.need("EQUAL")
                self.take("TO")
                op += "="
        b = self.expr()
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


class Interp:
    def __init__(self, prog, domain=()):
        self.p, self.depth = prog, 0
        self.path = list(domain)  # what holds on the path being executed

    def run(self, inputs: dict) -> dict:
        env = {f.name: f.value for f in self.p.fields.values()}
        env.update(inputs)
        env = self.block(self.p.main, env)
        return {f.name: env[f.name] for f in self.p.linkage}

    def block(self, stmts, env):
        for s in stmts:
            env = getattr(self, "x_" + s[0])(env, *s[1:])
        return env

    def x_goback(self, env):
        raise Unsupported("GOBACK inside a nested statement")

    def x_block(self, env, body):
        return self.block(body, env)

    def x_call(self, env, name):
        if name not in self.p.paras:
            raise Unsupported(f"unknown paragraph {name}")
        self.depth += 1
        if self.depth > 20:
            raise Unsupported("recursive PERFORM")
        env = self.block(self.p.paras[name], env)
        self.depth -= 1
        return env

    def x_if(self, env, c, a, b):
        c = self.cond(c, env)
        return self.fork(c, lambda: self.block(a, env), lambda: self.block(b, env))

    def fork(self, c, a, b):
        def under(cond, run):
            self.path.append(cond)
            out = run()
            self.path.pop()
            return out
        if isinstance(c, bool):
            return merge(c, a, b)
        return merge(c, lambda: under(c, a), lambda: under(Not(c), b))

    def x_times(self, env, n, body):
        n = self.expr(n, env)[0]
        if n.s:
            raise Unsupported("PERFORM TIMES with a fractional count")
        return self._times(env, n, body, 0)

    def _times(self, env, n, body, i):
        c = settle(sem.lt(num(i), n), self.path)
        if c is False:
            return env
        if i >= MAX_LOOP:
            raise Unsupported(f"loop not bounded by {MAX_LOOP} iterations")
        return self.fork(c, lambda: self._times(self.block([body], env), n, body, i + 1),
                         lambda: env)

    def x_until(self, env, var, until, body):
        if var:
            env = self.x_move(env, var[1], [var[0]])
        return self._until(env, var, until, body, 0)

    def _until(self, env, var, until, body, n):
        c = settle(self.cond(until, env), self.path)
        if c is True:
            return env
        if n >= MAX_LOOP:
            raise Unsupported(f"loop not bounded by {MAX_LOOP} iterations")

        def again():
            e = self.block([body], env)
            if var:
                e = self.x_arith(e, [(var[0], False, ("+", ("f", var[0]), var[2]))],
                                 None, None)
            return self._until(e, var, until, body, n + 1)
        return self.fork(c, lambda: env, again)

    def x_move(self, env, src, targets):
        v = self.expr(src, env)[0]
        env = dict(env)
        for f in targets:
            if f.text != isinstance(v, Chr):
                raise Unsupported("MOVE between a number and text")
            env[f.name] = v if f.text else store(f, v, env[f.name])[0]
        return env

    def x_arith(self, env, targets, err, ok):
        if len(targets) > 1 and len({id(e) for _, _, e in targets}) == 1:
            # one expression, several receivers: evaluated once, up front
            r = self.expr(targets[0][2], env)
            vals = [r] * len(targets)
        elif len(targets) > 1:
            names = {f.name for f, _, _ in targets}
            if len(names) < len(targets):
                raise Unsupported("repeated receiving field")
            vals = [self.expr(e, env) for _, _, e in targets]
        else:
            vals = [self.expr(targets[0][2], env)]
        bad, new = False, dict(env)
        for (f, rounded, _), (v, zero) in zip(targets, vals):
            if isinstance(v, Chr) or f.text:
                raise Unsupported("arithmetic on text")
            old = env[f.name]
            val, over = store(f, v, old, rounded, keep=err is not None)
            new[f.name] = sem.ite(zero, old, val)
            bad = Or(bad, Or(zero, over))
        if err is None and ok is None:
            return new
        if err is None:
            raise Unsupported("NOT ON SIZE ERROR without ON SIZE ERROR")
        return self.fork(bad, lambda: self.block(err, new),
                         lambda: self.block(ok or [], new))

    def expr(self, e, env):
        """(value, condition under which a zero division happened)"""
        k = e[0]
        if k == "lit":
            return e[1], False
        if k == "f":
            return env[e[1].name], False
        (a, za), (b, zb) = self.expr(e[1], env), self.expr(e[2], env)
        if isinstance(a, Chr) or isinstance(b, Chr):
            raise Unsupported("arithmetic on text")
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

    def cond(self, c, env):
        k = c[0]
        if k == "not":
            return Not(self.cond(c[1], env))
        if k in ("and", "or"):
            a, b = self.cond(c[1], env), self.cond(c[2], env)
            return (And if k == "and" else Or)(a, b)
        if k == "c88":
            f, vals = c[1]
            v, out = env[f.name], False
            for lo, hi in vals:
                one = sem.eq(v, lo) if lo is hi else \
                    And(sem.compare(">=", v, lo), sem.compare("<=", v, hi))
                out = Or(out, one)
            return out
        (a, za), (b, zb) = self.expr(c[2], env), self.expr(c[3], env)
        if Or(za, zb) is not False:
            raise Unsupported("division inside a condition")
        return sem.compare(c[1], a, b)


def _has_div(e):
    return e[0] == "/" or (e[0] in "+-*" and (_has_div(e[1]) or _has_div(e[2])))


def _sum_with_div(e):
    if e[0] in ("+", "-"):
        return _has_div(e)
    return e[0] in ("*", "/") and (_sum_with_div(e[1]) or _sum_with_div(e[2]))


def settle(c, path):
    """Decide a loop condition from the path taken so far, if that is easy."""
    if isinstance(c, bool):
        return c
    for guess in (True, False):
        solver = z3.Solver()
        solver.set("timeout", 1000)
        solver.add(*path, Not(c) if guess else c)
        if solver.check() == z3.unsat:
            return guess
    return c


def merge(c, a, b):
    if c is True:
        return a()
    if c is False:
        return b()
    a, b = a(), b()
    return {k: a[k] if a[k] is b[k] else sem.ite(c, a[k], b[k]) for k in a}
