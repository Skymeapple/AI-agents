"""Parser and interpreter for the Java subset that migrations may target.

The translation must already have been accepted by javac, so this only has to
give a meaning to the constructs it knows and raise Unsupported otherwise.
"""
from __future__ import annotations

import re
from dataclasses import dataclass

from . import sem
from .cobol import MAX_LOOP, merge, settle
from .sem import And, Chr, Not, Or, Unsupported, num

TOKEN = re.compile(r"""\s*(?:(//[^\n]*|/\*.*?\*/)|("(?:[^"\\]|\\.)*")|(\d+[lL]?)(?![\w.])
    |([A-Za-z_$][\w$]*)|(<=|>=|==|!=|&&|\|\||\+\+|--|\+=|-=|[-+*/%<>=!(){}\[\];,.?:&|@]))""",
                   re.X | re.S)
MODES = {"DOWN", "UP", "FLOOR", "CEILING", "HALF_UP", "HALF_DOWN", "HALF_EVEN"}
TYPES = {"BigDecimal", "int", "String", "boolean", "void", "Rec", "RoundingMode"}
INT = 2 ** 31


@dataclass
class Method:
    type: str
    params: list
    body: list


@dataclass(frozen=True)
class Cmp:
    """Result of compareTo/signum: only its sign may be used."""
    a: object
    b: object


@dataclass(frozen=True)
class Mode:
    name: str


@dataclass(frozen=True)
class RecRef:
    pass


def tokenize(src):
    out, i = [], 0
    src = src.rstrip()
    while i < len(src):
        m = TOKEN.match(src, i)
        if not m:
            raise Unsupported(f"Java near {src[i:i+25].strip()!r}")
        i = m.end()
        c, s, n, w, p = m.groups()
        if c:
            continue
        out.append(("str", s[1:-1]) if s else ("num", n) if n else ("w", w or p))
    return out


class Parser:
    def __init__(self, src):
        self.t, self.i = tokenize(src), 0
        self.consts, self.methods = [], {}
        self.unit()

    def peek(self, k=0):
        j = self.i + k
        return self.t[j][1] if j < len(self.t) and self.t[j][0] == "w" else None

    def take(self, *w):
        if self.peek() in w:
            self.i += 1
            return self.t[self.i - 1][1]

    def need(self, *w):
        r = self.take(*w)
        if not r:
            near = " ".join(t[1] for t in self.t[max(0, self.i - 4):self.i + 5])
            raise Unsupported(f"Java construct near `{near}`")
        return r

    def name(self):
        if self.i < len(self.t) and self.t[self.i][0] == "w" and \
                re.match(r"[A-Za-z_$]", self.t[self.i][1]):
            self.i += 1
            return self.t[self.i - 1][1]
        return self.need("identifier")

    def mods(self):
        while self.take("public", "private", "protected", "static", "final"):
            pass

    def unit(self):
        while self.take("import"):
            while not self.take(";"):
                self.i += 1
        self.mods()
        self.need("class")
        self.name()
        self.need("{")
        while not self.take("}"):
            self.mods()
            if self.peek(1) == "(" and self.peek(2) == ")":  # private constructor
                raise Unsupported("constructors")
            ty = self.need(*TYPES)
            name = self.name()
            if self.take("="):
                self.consts.append((name, ty, self.expr()))
                self.need(";")
                continue
            self.need("(")
            params = []
            while not self.take(")"):
                self.mods()
                params.append((self.need(*TYPES), self.name()))
                self.take(",")
            if (name, len(params)) in self.methods:
                raise Unsupported("methods overloaded on parameter types")
            self.methods[name, len(params)] = Method(ty, params, self.block())
        if self.i != len(self.t):
            raise Unsupported("more than one class")

    def block(self):
        self.need("{")
        out = []
        while not self.take("}"):
            out.append(self.stmt())
        return out

    def body(self):
        return self.block() if self.peek() == "{" else [self.stmt()]

    def stmt(self):
        if self.peek() == "{":
            return ("block", self.block())
        if self.take(";"):
            return ("block", [])
        if self.take("if"):
            self.need("(")
            c = self.expr()
            self.need(")")
            a = self.body()
            return ("if", c, a, self.body() if self.take("else") else [])
        if self.take("while"):
            self.need("(")
            c = self.expr()
            self.need(")")
            return ("for", None, c, None, self.body())
        if self.take("for"):
            self.need("(")
            init = None if self.peek() == ";" else self.simple()
            self.need(";")
            c = self.expr()
            self.need(";")
            step = None if self.peek() == ")" else self.simple()
            self.need(")")
            return ("for", init, c, step, self.body())
        if self.take("return"):
            e = None if self.peek() == ";" else self.expr()
            self.need(";")
            return ("return", e)
        if self.take("break"):
            self.need(";")
            return ("break",)
        s = self.simple()
        self.need(";")
        return s

    def simple(self):
        self.take("final")
        if self.peek() in TYPES and self.peek(1) != ".":
            ty, out = self.need(*TYPES), []
            while True:
                name = self.name()
                out.append(("local", ty, name, self.expr() if self.take("=") else None))
                if not self.take(","):
                    return out[0] if len(out) == 1 else ("locals", out)
        e = self.expr()
        if self.take("="):
            return ("set", self.lvalue(e), self.expr())
        if op := self.take("+=", "-="):
            return ("set", self.lvalue(e), ("bin", op[0], e, self.expr()))
        if op := self.take("++", "--"):
            return ("set", self.lvalue(e), ("bin", op[0], e, ("lit", num(1))))
        if e[0] != "call":
            raise Unsupported("Java expression statement")
        return ("do", e)

    def lvalue(self, e):
        if e[0] not in ("var", "get"):
            raise Unsupported("assignment target")
        return e

    def expr(self):
        c = self.binary(0)
        if self.take("?"):
            a = self.expr()
            self.need(":")
            return ("?", c, a, self.expr())
        return c

    LEVELS = [("||",), ("&&",), ("==", "!="), ("<", ">", "<=", ">="), ("+", "-"), ("*", "/", "%")]

    def binary(self, n):
        if n == len(self.LEVELS):
            return self.unary()
        e = self.binary(n + 1)
        while op := self.take(*self.LEVELS[n]):
            e = ("bin", op, e, self.binary(n + 1))
        return e

    def unary(self):
        if self.take("!"):
            return ("!", self.unary())
        if self.take("-"):
            return ("bin", "-", ("lit", num(0)), self.unary())
        return self.postfix()

    def args(self):
        self.need("(")
        out = []
        while not self.take(")"):
            out.append(self.expr())
            if self.peek() != ")":
                self.need(",")
        return out

    def postfix(self):
        k, t = self.t[self.i]
        if self.take("("):
            e = self.expr()
            self.need(")")
        elif k == "num":
            self.i += 1
            if t[-1] in "lL":
                t = t[:-1]
            if len(t) > 1 and t[0] == "0":
                raise Unsupported("octal literal")
            e = ("lit", num(int(t)))
        elif k == "str":
            self.i += 1
            e = ("str", t)
        elif self.take("true", "false"):
            e = ("lit", t == "true")
        elif self.take("new"):
            self.need("BigDecimal")
            a = self.args()
            if len(a) != 1:
                raise Unsupported("BigDecimal constructor with several arguments")
            e = ("new", a[0])
        else:
            e = ("var", self.name())
            if self.peek() == "(":
                e = ("call", None, e[1], self.args())
        while self.take("."):
            m = self.name()
            e = ("call", e, m, self.args()) if self.peek() == "(" else ("get", e, m)
        return e


class Interp:
    def __init__(self, src):
        self.domain = []
        p = Parser(src)
        self.methods, self.consts, self.src = p.methods, {}, src
        self.throws, self.depth = False, 0
        self.top = self.pending = None
        for name, _, e in p.consts:
            self.consts[name] = self.ev(e, {}, True)
        run = self.methods.get(("run", 1))
        if not run or [t for t, _ in run.params] != ["Rec"] or run.type != "void":
            raise Unsupported("expected `static void run(Rec r)`")

    def run(self, fields: dict):
        """fields: Java field name -> value. Returns (fields, throw condition)."""
        self.throws, self.rec = False, dict(fields)
        self.call("run", [RecRef()], True)
        return self.rec, self.throws

    def call(self, name, args, g):
        m = self.methods.get((name, len(args)))
        if not m:
            raise Unsupported(f"method {name}")
        self.depth += 1
        if self.depth > 20:
            raise Unsupported("recursion")
        env = {n: a for (_, n), a in zip(m.params, args)}
        env.update({"$ret": False, "$brk": False, "$val": None})
        env = self.block(m.body, self._with_rec(env), g)
        self._split(env)
        self.depth -= 1
        return env["$val"]

    # The record is threaded through env so that branches can be merged.
    def _with_rec(self, env):
        return {**env, **{"r." + k: v for k, v in self.rec.items()}}

    def _split(self, env):
        self.rec = {k[2:]: v for k, v in env.items() if k.startswith("r.")}

    def block(self, stmts, env, g):
        outer = env
        for s in stmts:
            gone = Or(env["$ret"], env["$brk"])
            if gone is True:
                break
            live, before = Not(gone), env
            new = self.stmt(s, env, And(g, live))
            if live is not True:
                keep = {k: before.get(k, new[k]) for k in new}
                new = merge(live, lambda: new, lambda: keep)
            env = new
        return {k: env[k] for k in outer}

    def stmt(self, s, env, g):
        k = s[0]
        # The statement's own outermost call, the only place a helper may write
        # to the record.
        at = {"do": 1, "set": 2, "local": 3, "return": 1}.get(k)
        self.top = s[at] if at else None
        if k == "block":
            return self.block(s[1], env, g)
        if k == "break":
            return {**env, "$brk": True}
        if k == "locals":
            for one in s[1]:
                env = self.stmt(one, env, g)
            return env
        if k == "local":
            if s[2] in env:
                raise Unsupported("redeclared local")
            v = None if s[3] is None else self.ev(s[3], env, g)
            return {**env, **self._after(env), s[2]: self.plain(v)}
        if k == "set":
            v = self.plain(self.ev(s[2], env, g))
            env = {**env, **self._after(env)}
            return {**env, self.slot(s[1], env): v}
        if k == "do":
            self.ev(s[1], env, g)
            return {**env, **self._after(env)}
        if k == "return":
            v = None if s[1] is None else self.plain(self.ev(s[1], env, g))
            return {**env, **self._after(env), "$ret": True, "$val": v}
        if k == "if":
            c = self.ev(s[1], env, g)
            env = {**env, **self._after(env)}
            return merge(c, lambda: self.block(s[2], env, And(g, c)),
                         lambda: self.block(s[3], env, And(g, Not(c))))
        inner = self.stmt(s[1], env, g) if s[1] else env
        inner = self._for(s, inner, g, 0)
        return {**{k: inner[k] for k in env}, "$brk": False}

    def _for(self, s, env, g, n):
        c = self.ev(s[2], env, g)
        c = settle(And(c, Not(Or(env["$ret"], env["$brk"]))), [*self.domain, g])
        if c is False:
            return env
        if n >= MAX_LOOP:
            raise Unsupported(f"loop not bounded by {MAX_LOOP} iterations")

        def again():
            e = self.block(s[4], env, And(g, c))
            if s[3]:
                e = self.block([s[3]], e, And(g, c))
            return self._for(s, e, And(g, c), n + 1)
        return merge(c, again, lambda: env)

    def _after(self, env):
        """Record fields as left by any helper called while evaluating."""
        out, self.pending = self.pending or {}, None
        return out

    def slot(self, e, env):
        if e[0] == "var":
            if e[1] not in env:
                raise Unsupported(f"assignment to {e[1]}")
            return e[1]
        if e[1][0] == "var" and isinstance(env.get(e[1][1]), RecRef):
            if "r." + e[2] in env:
                return "r." + e[2]
        raise Unsupported("assignment target")

    @staticmethod
    def plain(v):
        if isinstance(v, Cmp):
            raise Unsupported("storing a compareTo/signum result")
        return v

    def throw(self, g, c):
        self.throws = Or(self.throws, And(g, c))

    def ev(self, e, env, g):
        k = e[0]
        if k == "lit":
            return e[1]
        if k == "str":
            return Chr(ord(e[1])) if len(e[1]) == 1 else e[1]
        if k == "new":
            v = self.ev(e[1], env, g)
            if isinstance(v, sem.Val):
                return v
            text = chr(v.t) if isinstance(v, Chr) and isinstance(v.t, int) else v
            if not isinstance(text, str) or not re.fullmatch(r"[+-]?\d+(\.\d+)?", text):
                raise Unsupported('BigDecimal must be built from a plain "123.45" string')
            return sem.parse_num(text)
        if k == "var":
            if e[1] in env:
                return env[e[1]]
            if e[1] in self.consts:
                return self.consts[e[1]]
            raise Unsupported(f"name {e[1]}")
        if k == "get":
            if e[1] == ("var", "RoundingMode") and e[2] in MODES:
                return Mode(e[2])
            if e[1] == ("var", "BigDecimal") and e[2] in ("ZERO", "ONE", "TEN"):
                return num({"ZERO": 0, "ONE": 1, "TEN": 10}[e[2]])
            if e[1][0] == "var" and isinstance(env.get(e[1][1]), RecRef) and \
                    "r." + e[2] in env:
                return env["r." + e[2]]
            raise Unsupported(f"member {e[2]}")
        if k == "!":
            return Not(self.ev(e[1], env, g))
        if k == "?":
            c = self.ev(e[1], env, g)
            a = self.plain(self.ev(e[2], env, And(g, c)))
            b = self.plain(self.ev(e[3], env, And(g, Not(c))))
            return sem.ite(c, a, b)
        if k == "bin":
            return self.binop(e, env, g)
        return self.invoke(e, env, g)

    def binop(self, e, env, g):
        op = e[1]
        a = self.ev(e[2], env, g)
        if op in ("&&", "||"):
            b = self.ev(e[3], env, And(g, a if op == "&&" else Not(a)))
            return (And if op == "&&" else Or)(a, b)
        b = self.ev(e[3], env, g)
        if isinstance(a, Cmp) or isinstance(b, Cmp):
            if isinstance(b, Cmp) or not (b.const and b.t == 0):
                raise Unsupported("compareTo/signum must be compared with 0")
            return sem.compare({"==": "=", "!=": "<>"}.get(op, op), a.a, a.b)
        if not (isinstance(a, sem.Val) and isinstance(b, sem.Val)):
            raise Unsupported(f"operator {op} on these types")
        if op in "+-*":
            v = {"+": sem.add, "-": sem.sub, "*": sem.mul}[op](a, b)
            if v.lo < -INT or v.hi >= INT:
                raise Unsupported("int arithmetic may overflow")
            return v
        if op in "/%":
            self.throw(g, sem.eq(b, num(0)))
            return sem.divide(a, b, 0) if op == "/" else sem.remainder(a, b)
        return sem.compare({"==": "=", "!=": "<>"}.get(op, op), a, b)

    def const_int(self, v):
        if not (isinstance(v, sem.Val) and v.const and v.s == 0):
            raise Unsupported("scale must be a constant")
        return v.t

    def invoke(self, e, env, g):
        _, recv, name, argx = e
        if recv is None:
            args = [self.plain(self.ev(a, env, g)) for a in argx]
            if any(isinstance(a, RecRef) for a in args):
                # A helper that can write the record: only as a whole statement
                # or right-hand side, where the order of effects is unambiguous.
                self.rec = {k[2:]: v for k, v in env.items() if k.startswith("r.")}
                before, is_top = self.rec, self.top is e
                v = self.call(name, args, g)
                changed = {k: x for k, x in self.rec.items() if x is not before[k]}
                if changed and not is_top:
                    raise Unsupported("helper with side effects inside an expression")
                self.pending = {"r." + k: x for k, x in changed.items()}
                return v
            self.rec = {k[2:]: v for k, v in env.items() if k.startswith("r.")}
            return self.call(name, args, g)
        if recv == ("var", "BigDecimal") and name == "valueOf" and len(argx) == 1:
            v = self.ev(argx[0], env, g)
            return self.val(v)
        a = self.ev(recv, env, g)
        args = [self.ev(x, env, g) for x in argx]
        if isinstance(a, Chr):
            if name == "equals" and len(args) == 1 and isinstance(args[0], (Chr, str)):
                return sem.eq(a, args[0]) if isinstance(args[0], Chr) else False
            raise Unsupported(f"String.{name}")
        a = self.val(a)
        n = len(args)
        if n == 1 and name in ("add", "subtract", "multiply", "min", "max",
                               "compareTo", "remainder"):
            b = self.val(args[0])
            if name == "compareTo":
                return Cmp(a, b)
            if name in ("min", "max"):
                c = sem.lt(a, b) if name == "min" else sem.lt(b, a)
                return sem.ite(c, a, b)
            if name == "remainder":
                self.throw(g, sem.eq(b, num(0)))
                return sem.remainder(a, b)
            return {"add": sem.add, "subtract": sem.sub, "multiply": sem.mul}[name](a, b)
        if n == 0 and name in ("abs", "negate", "signum"):
            return {"abs": sem.absv, "negate": sem.neg,
                    "signum": lambda x: Cmp(x, num(0))}[name](a)
        if name == "intValue" and n == 0:
            v = sem.rescale(a, 0)
            if v.lo < -INT or v.hi >= INT:
                raise Unsupported("intValue may overflow")
            return v
        if name == "pow" and n == 1:
            k = self.const_int(args[0])
            if not 0 <= k <= 20:
                raise Unsupported("pow outside 0 to 20")
            v = num(1)
            for _ in range(k):
                v = sem.mul(v, a)
            return v
        if name == "setScale" and n == 2 and isinstance(args[1], Mode):
            return sem.rescale(a, self.const_int(args[0]), args[1].name)
        if name == "divide" and n == 3 and isinstance(args[2], Mode):
            b = self.val(args[0])
            s = self.const_int(args[1])
            if s < 0:
                raise Unsupported("negative scale")
            self.throw(g, sem.eq(b, num(0)))
            return sem.divide(a, b, s, args[2].name)
        raise Unsupported(f"BigDecimal.{name} with {n} argument(s)")

    @staticmethod
    def val(v):
        if not isinstance(v, sem.Val):
            raise Unsupported("expected a number")
        return v

