"""Parser and interpreter for the Java subset that migrations may target.

The translation must already have been accepted by javac, so this only has to
give a meaning to the constructs it knows and raise Unsupported otherwise.
"""
from __future__ import annotations

import re
from dataclasses import dataclass

from . import sem
from .cobol import MAX_LOOP, MAX_PLACES, Halt, constant, merge, settle, stuck
from .sem import UNSET, And, Chr, Not, Or, Txt, Unsupported, Var, num

TOKEN = re.compile(r"""\s*(?:(//[^\n]*|/\*.*?\*/)|("(?:[^"\\]|\\.)*")|('(?:[^'\\]|\\[^u0-7]|\\[0-7]{1,3}|\\u+[0-9a-fA-F]{4})')|(\d+[lL]?)(?![\w.])
    |([A-Za-z_$][\w$]*)|(<=|>=|==|!=|&&|\|\||\+\+|--|\+=|-=|[-+*/%<>=!(){}\[\];,.?:&|@]))""",
                   re.X | re.S)
MODES = {"DOWN", "UP", "FLOOR", "CEILING", "HALF_UP", "HALF_DOWN", "HALF_EVEN"}
TYPES = {"BigDecimal", "int", "String", "boolean", "void", "Rec", "RoundingMode", "char"}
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
        c, s, ch, n, w, p = m.groups()
        if c:
            continue
        if ch:
            out.append(("chr", unescape(ch[1:-1], 39)))
            continue
        out.append(("str", s[1:-1]) if s else ("num", n) if n else ("w", w or p))
    return out


def unescape(s, quote=34):
    """The characters of a string or char literal."""
    def one(m):
        if m[1]:
            code = int(m[1], 16)
            # javac reads these before it looks for literals, so they would be
            # a line end, the closing quote or a backslash of the source.
            if code in (10, 13, quote, 92) or code > 255:
                raise Unsupported(f"character {m[0]}")
            return chr(code)
        if m[2]:
            return chr(int(m[2], 8))
        if m[3] not in _ESCAPES:
            raise Unsupported(f"escape {m[0]}")
        return _ESCAPES[m[3]]
    if any(126 < ord(c) < 160 or ord(c) > 255 for c in s):
        raise Unsupported("a character outside Latin-1")
    return re.sub(r"\\(?:u+([0-9a-fA-F]{4})|([0-3]?[0-7]{1,2})|(.))", one, s)


_ESCAPES = {"\\": "\\", '"': '"', "'": "'", "n": "\n", "t": "\t", "r": "\r", "b": "\b", "f": "\f"}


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
        if e[0] not in ("var", "get", "at"):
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
        if self.peek() == "(" and self.peek(1) in ("char", "int") and self.peek(2) == ")":
            self.i += 3
            return ("cast", self.peek(-2), self.unary())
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
            e = ("str", unescape(t) if "\\d" not in t else t)
        elif k == "chr":
            self.i += 1
            e = ("lit", Chr(num(ord(t))))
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
        while op := self.take(".", "["):
            if op == "[":
                e = ("at", e, self.expr())
                self.need("]")
                continue
            m = self.name()
            e = ("call", e, m, self.args()) if self.peek() == "(" else ("get", e, m)
        return e


class Interp:
    """Runs T.run. `r.outside()` is the COBOL's CALL "OUTSIDE"; see cobol.Interp."""

    def __init__(self, src):
        self.domain = []
        p = Parser(src)
        self.methods, self.consts, self.src = p.methods, {}, src
        self.throws, self.depth = False, 0
        self.top = self.pending = None
        self.steps = re.search(r"\.\s*outside\s*\(", src) is not None
        self.target, self.tape, self.events = None, None, []
        self.where, self.envs = [], []
        for name, _, e in p.consts:
            self.consts[name] = self.ev(e, {"r.$stop": False}, True)
        if self.throws is not False:
            raise Unsupported("a constant whose value may throw")
        run = self.methods.get(("run", 1))
        if not run or [t for t, _ in run.params] != ["Rec"] or run.type != "void":
            raise Unsupported("expected `static void run(Rec r)`")

    def run(self, fields: dict, at=None, tape=None):
        """fields: Java field name -> value. Returns (fields, throw condition),
        at the end or at the first outside step; self.stops says which."""
        self.throws, self.rec = False, {**fields, "$stop": False}
        self.events = [] if tape is None else self.events
        self.depth, self.pending = 0, None
        self.where, self.envs = [("in",)], []
        self.target = None if at is None else list(at)
        self.tape, self.places_left, self.stops = tape, [], {}
        self.call("run", [RecRef()], True)
        self.rec.pop("$stop")
        return self.rec, self.throws

    def replay(self, fields, tape, at=None):
        """Concrete run: [("step" | "end" | "throws" | "endless", fields)]."""
        self.events = []
        try:
            out, throws = self.run(fields, at, list(tape))
            self.events.append(("throws", None) if throws is True else ("end", out))
        except Halt:
            pass
        return self.events

    def step(self, env, g):
        if self.target is not None:  # resuming, and this is the place
            self.target = None
            return env
        if self.tape is not None:
            if self.throws is True:
                self.events.append(("throws", None))
                raise Halt
            self.events.append(("step", {k[2:]: v for k, v in env.items()
                                         if k.startswith("r.") and k != "r.$stop"}))
            if not self.tape:
                raise Halt
            return {**env, **{"r." + k: v for k, v in self.tape.pop(0).items()}}
        envs = iter([*self.envs, env])
        way = tuple(("in", self._locals(next(envs))) if f[0] == "in" else f
                    for f in self.where)
        if way not in self.places_left:
            self.places_left.append(way)
        i = self.places_left.index(way)
        self.stops[i] = Or(self.stops.get(i, False), g)
        return {**env, "r.$stop": True}

    @staticmethod
    def _locals(env):
        # What is not a constant here is forgotten: using it later is declined.
        return {k: {"$ret": False, "$brk": False, "$val": None}[k] if k[0] == "$"
                else constant(v) for k, v in env.items() if not k.startswith("r.")}

    def within(self, frame, run):
        self.where.append(frame)
        out = run()
        self.where.pop()
        return out

    @staticmethod
    def gone(env):
        return Or(Or(env["$ret"], env["$brk"]), env["r.$stop"])

    @staticmethod
    def unless_stopped(env, new):
        """new, but env where the helper just called stopped at an outside step."""
        stop = env["r.$stop"]
        if stop is False:
            return new
        return {k: sem.ite(stop, env[k], v) if k in env and env[k] is not v else v
                for k, v in new.items()}

    def call(self, name, args, g):
        m = self.methods.get((name, len(args)))
        if not m:
            raise Unsupported(f"method {name}")
        self.depth += 1
        if self.depth > 20:
            raise Unsupported("recursion")
        if self.target is not None:
            env = self.target.pop(0)[1]
        else:
            env = {n: self.typed(t, a) for (t, n), a in zip(m.params, args)}
            env.update({"$ret": False, "$brk": False, "$val": None})
        env = self.block(m.body, self._with_rec(env), g)
        self._split(env)
        self.depth -= 1
        return env["$val"] if env["$val"] is None else self.typed(m.type, env["$val"])

    # The record is threaded through env so that branches can be merged.
    def _with_rec(self, env):
        return {**env, **{"r." + k: v for k, v in self.rec.items()}}

    def _split(self, env):
        self.rec = {k[2:]: v for k, v in env.items() if k.startswith("r.")}

    def block(self, stmts, env, g):
        first, outer = 0, tuple(env)
        if self.target is not None:
            _, first, outer = self.target.pop(0)
        for i in range(first, len(stmts)):
            s, gone = stmts[i], self.gone(env)
            if gone is True:
                break
            live, before = Not(gone), env
            new = self.within(("at", i, outer), lambda: self.stmt(s, env, And(g, live)))
            if live is not True:
                keep = {k: before.get(k, new[k]) for k in new}
                new = merge(live, lambda: new, lambda: keep)
            env = new
        return {k: env[k] for k in outer}

    def stmt(self, s, env, g):
        k = s[0]
        # The statement's own outermost call, the only place a helper may write
        # to the record.
        at = {"do": 1, "set": 2, "local": 3, "return": 1, "if": 1}.get(k)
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
            env = {**env, **self._after(env)}
            return self.unless_stopped(env, {**env, s[2]: v if v is None else
                                             self.typed(s[1], self.plain(v))})
        if k == "set":
            v, wrote = self.plain(self.ev(s[2], env, g)), self._after(env)
            env = {**env, **wrote}
            if s[1][0] == "at":
                if wrote:  # Java fixes the element before the right side runs
                    raise Unsupported("array element set from a helper with side effects")
                new = dict(env)
                for c, slot in self.elements(s[1], env, g):
                    new[slot] = sem.ite(c, v, env[slot])
                return new
            slot = self.slot(s[1], env)
            if isinstance(v, Chr) or isinstance(env[slot], Chr):
                if not isinstance(env[slot], (Chr, sem.Val)):
                    raise Unsupported("first value of a char after its declaration")
                v = self.typed("char" if isinstance(env[slot], Chr) else "int", v)
            return self.unless_stopped(env, {**env, slot: v})
        if k == "do":
            _, recv, name, args = s[1]
            if name == "outside" and not args and recv and recv[0] == "var" and \
                    isinstance(env.get(recv[1]), RecRef):
                return self.step(env, g)
            self.ev(s[1], env, g)
            return {**env, **self._after(env)}
        if k == "return":
            v = None if s[1] is None else self.plain(self.ev(s[1], env, g))
            env = {**env, **self._after(env)}
            return self.unless_stopped(env, {**env, "$ret": True, "$val": v})
        if k == "if":
            if self.target is not None and self.target[0][0] == "side":
                c = self.target.pop(0)[1] == 0
            else:
                c = self.ev(s[1], env, g)
                env = {**env, **self._after(env)}
                if env["r.$stop"] is True:
                    return env
            return merge(c, lambda: self.within(("side", 0), lambda: self.block(
                             s[2], env, And(g, c))),
                         lambda: self.within(("side", 1), lambda: self.block(
                             s[3], env, And(g, Not(c)))))
        names = tuple(env)
        if self.target is not None:
            names = self.target.pop(0)[1]
            inner = self.within(("loop", names), lambda: self._pass(s, env, g, 0))
        else:
            inner = self.stmt(s[1], env, g) if s[1] else env
            inner = self.within(("loop", names), lambda: self._for(s, inner, g, 0))
        return {**{k: inner[k] for k in names}, "$brk": False}

    def _for(self, s, env, g, n):
        if self.gone(env) is True:
            return env
        c = self.ev(s[2], env, g)
        c = settle(And(c, Not(self.gone(env))), [*self.domain, g])
        if c is False:
            return env
        if n >= MAX_LOOP:
            raise Unsupported(f"loop not bounded by {MAX_LOOP} iterations")
        return merge(c, lambda: self._pass(s, env, And(g, c), n), lambda: env)

    def _pass(self, s, env, g, n):
        """One iteration, and those after it."""
        before, done = None if self.target is not None else env, len(self.events)
        env = self.block(s[4], env, g)
        if s[3]:
            env = self.block([s[3]], env, g)
        if self.steps and before is not None and len(self.events) == done:
            left = self.gone(env)
            if stuck(left, [(v, before[k]) for k, v in env.items()
                            if k not in ("$ret", "$brk", "$val", "r.$stop")],
                     [*self.domain, g]):
                if self.tape is not None:
                    self.events.append(("throws" if self.throws is True else "endless", None))
                    raise Halt
                self.throw(g, Not(left))  # as bad as an exception
                return env
        return self._for(s, env, g, n + 1)

    def _after(self, env):
        """Record fields as left by any helper called while evaluating."""
        out, self.pending = self.pending or {}, None
        return out

    def slot(self, e, env):
        if e[0] == "var":
            if e[1] not in env:
                raise Unsupported(f"assignment to {e[1]}")
            return e[1]
        if e[0] == "get" and e[1][0] == "var" and isinstance(env.get(e[1][1]), RecRef):
            if "r." + e[2] in env:
                return "r." + e[2]
        raise Unsupported("assignment target")

    def elements(self, e, env, g):
        """Elements r.tab[i]... may denote, as [(condition, slot)]."""
        subs = []
        while e[0] == "at":
            subs.insert(0, e[2])
            e = e[1]
        if not (e[0] == "get" and e[1][0] == "var" and
                isinstance(env.get(e[1][1]), RecRef)):
            raise Unsupported("array that is not a record field")
        name, out = "r." + e[2], [(True, "")]
        for sub in subs:
            v = self.val(self.plain(self.ev(sub, env, g)))
            have = self.size_of(name + out[0][1], env)
            self.throw(g, Or(sem.lt(v, num(0)), Not(sem.lt(v, num(have)))))
            hits = [(sem.eq(v, num(k)), k) for k in range(max(0, v.lo), min(have - 1, v.hi) + 1)]
            # Always out of range: it throws, so which element follows is moot.
            hits = [(h, k) for h, k in hits if h is not False] or [(True, 0)]
            out = [(And(c, h), f"{at}[{k}]") for c, at in out for h, k in hits]
            if len(out) > MAX_PLACES:
                raise Unsupported("array index with too many values")
        if name + out[0][1] not in env:
            raise Unsupported("use of a whole array")
        return [(c, name + at) for c, at in out]

    @staticmethod
    def size_of(slot, env):
        n = len({k[len(slot):].split("]")[0] for k in env if k.startswith(slot + "[")})
        if not n:
            raise Unsupported(f"{slot} is not an array")
        return n

    @staticmethod
    def plain(v):
        if isinstance(v, Cmp):
            raise Unsupported("storing a compareTo/signum result")
        return v

    @staticmethod
    def typed(ty, v):
        """v as it is held by something declared as ty."""
        if ty == "char" and isinstance(v, sem.Val):
            if v.s or v.lo < 0 or v.hi > 255:
                raise Unsupported("a char that may not be a byte")
            return Chr(v)
        return v.v if ty == "int" and isinstance(v, Chr) else v

    def throw(self, g, c):
        self.throws = Or(self.throws, And(g, c))

    def ev(self, e, env, g):
        k = e[0]
        if k == "lit":
            return e[1]
        if k == "str":
            return sem.text(e[1])
        if k == "at":
            out = None
            for c, slot in reversed(self.elements(e, env, g)):
                out = env[slot] if out is None else sem.ite(c, env[slot], out)
            return out
        if k == "new":
            v = self.typed("int", self.ev(e[1], env, g))
            if isinstance(v, sem.Val):
                return v
            return self.parsed(v, g)
        if k == "var":
            if e[1] in env:
                if env[e[1]] is UNSET:
                    raise Unsupported(f"local {e[1]} used after an outside step")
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
            if e[2] == "length":
                base = e[1]
                while base[0] == "at":
                    base = base[1]
                if base[0] == "get":
                    return num(self.size_of("r." + base[2] + "[0]" * _depth(e[1]), env))
            raise Unsupported(f"member {e[2]}")
        if k == "!":
            return Not(self.ev(e[1], env, g))
        if k == "cast":
            v = self.ev(e[2], env, g)
            if e[1] == "int" and isinstance(v, (Chr, sem.Val)):
                return self.typed("int", v)  # javac takes no BigDecimal here
            if isinstance(v, sem.Val) and g is False:
                return Chr(num(0))  # not evaluated
            if isinstance(v, sem.Val):
                # A char beyond Latin-1 is no byte of any field: declined.
                fits = And(Not(sem.lt(v, num(0))), Not(sem.lt(num(255), v)))
                # The innermost condition alone is mostly enough, and much quicker.
                near = g.children()[-1] if sem.z3.is_and(g) else g
                known = [near, sem.between(v.t, v.lo, v.hi)]
                if settle(fits, known) is not True and \
                        settle(fits, [*self.domain, g]) is not True:
                    raise Unsupported("a char that may not be a byte")
                return Chr(num(v.t) if v.const else sem.Val(v.t, 0, max(0, v.lo), min(255, v.hi)))
            if e[1] == "char" and isinstance(v, Chr):
                return v
            raise Unsupported("cast")
        if k == "?":
            c = self.ev(e[1], env, g)
            a = self.plain(self.ev(e[2], env, And(g, c)))
            b = self.plain(self.ev(e[3], env, And(g, Not(c))))
            if isinstance(a, Chr) != isinstance(b, Chr):
                # char if the other is a constant that fits, else int
                one = e[2] if isinstance(b, Chr) else e[3]
                ty = "char" if one[0] == "lit" else "int"
                if ty == "int" and not _changes(one, self.consts):
                    raise Unsupported("a choice between a char and a constant")
                a, b = self.typed(ty, a), self.typed(ty, b)
            return sem.ite(c, a, b)
        if k == "bin":
            return self.binop(e, env, g)
        return self.invoke(e, env, g)

    def parsed(self, v, g):
        """The number a string spells, as new BigDecimal(String) reads it."""
        if not isinstance(v, Txt):
            raise Unsupported("BigDecimal constructor argument")
        if all(isinstance(c, int) for c in v.t):
            text = "".join(map(chr, v.t))
            if re.fullmatch(r"[+-]?\d+(\.\d+)?", text):
                return sem.parse_num(text)
        # Signs, points and exponents would also parse: declined, not guessed.
        ok = sem.all_digits(v.t)
        if v.num is None and settle(ok, [*self.domain, g]) is not True:
            raise Unsupported("BigDecimal from a string that may hold more than digits")
        return sem.whole(v)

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
        if op == "+" and (isinstance(a, (Txt, Var)) or isinstance(b, (Txt, Var))):
            return sem.cat(self.string_of(a), self.string_of(b))
        for x, y in ((a, b), (b, a)):
            if op in ("==", "!=") and isinstance(x, Chr) and \
                    isinstance(y, Chr) and y.v.const:
                hit = sem.is_char(x.v.t, y.v.t)
                return hit if op == "==" else Not(hit)
        a, b = self.typed("int", a), self.typed("int", b)
        if op in ("==", "!=") and isinstance(a, (bool, sem.z3.BoolRef)):
            same = Or(And(a, b), And(Not(a), Not(b)))
            return same if op == "==" else Not(same)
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

    @staticmethod
    def string_of(v):
        if isinstance(v, Chr):
            return Txt((v.v.t,))
        if not isinstance(v, (Txt, Var)):
            raise Unsupported("text put together from something other than text")
        return v

    def const_int(self, v):
        if not (isinstance(v, sem.Val) and v.const and v.s == 0):
            raise Unsupported("scale must be a constant")
        return v.t

    def invoke(self, e, env, g):
        _, recv, name, argx = e
        if recv is None and self.target is not None:
            self.rec = {k[2:]: v for k, v in env.items() if k.startswith("r.")}
            return self._helper(e, name, argx, env, g)
        if recv is None:
            args = [self.plain(self.ev(a, env, g)) for a in argx]
            if any(isinstance(a, RecRef) for a in args):
                # A helper that can write the record: only as a whole statement
                # or right-hand side, where the order of effects is unambiguous.
                self.rec = {k[2:]: v for k, v in env.items() if k.startswith("r.")}
                return self._helper(e, name, args, env, g)
            self.rec = {k[2:]: v for k, v in env.items() if k.startswith("r.")}
            return self.call(name, args, g)
        if recv == ("var", "BigDecimal") and name == "valueOf" and len(argx) == 1:
            v = self.ev(argx[0], env, g)
            return self.val(v)
        if recv == ("var", "String") and name == "format" and len(argx) == 2:
            return self.formatted(argx[0], self.ev(argx[1], env, g))
        if recv in (("var", "String"), ("var", "Character")) and len(argx) == 1 and \
                name == ("valueOf" if recv[1] == "String" else "toString"):
            return self.string_of(self.ev(argx[0], env, g))
        a = self.ev(recv, env, g)
        args = [self.ev(x, env, g) for x in argx]
        if isinstance(a, (Txt, Var)):
            return self.string(a, name, [self.typed("int", x) if name in (
                "charAt", "substring", "repeat") else x for x in args], g)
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
        if name == "toBigInteger" and n == 0:
            return sem.rescale(a, 0)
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

    def _helper(self, e, name, args, env, g):
        before, is_top = self.rec, self.top is e
        self.envs.append(env)
        v = self.within(("in",), lambda: self.call(name, args, g))
        self.envs.pop()
        changed = {k: x for k, x in self.rec.items() if x is not before[k]}
        if changed and not is_top:
            raise Unsupported("helper with side effects inside an expression")
        self.pending = {"r." + k: x for k, x in changed.items()}
        return v

    def string(self, a, name, args, g):
        n = len(args)
        other = args[0] if n == 1 and isinstance(args[0], (Txt, Var)) else None
        size = sem.length(a)
        if name == "equals" and other is not None:
            return sem.eq(a, other)
        if name == "compareTo" and isinstance(a, Txt) and \
                isinstance(other, Txt) and len(a) == len(other):
            return Cmp(a, other)
        if name == "length" and n == 0:
            return size
        if name == "isEmpty" and n == 0:
            return sem.eq(size, num(0))
        if name == "isBlank" and n == 0:
            return sem.every(a, _white)
        if name in ("strip", "stripLeading", "stripTrailing", "trim") and n == 0:
            return sem.strip(a, _control if name == "trim" else _white,
                             name != "stripTrailing", name != "stripLeading")
        if name == "charAt" and n == 1:
            i = self.val(args[0])
            self.throw(g, Or(sem.lt(i, num(0)), Not(sem.lt(i, size))))
            hits = sem.picks(i, 0, len(a.t) - 1)
            out = None
            for k, c in hits.items():
                x = sem.upto(a.t[k], 255)
                out = x if out is None else sem.ite(c, x, out)
            return Chr(num(0) if out is None else out)  # else it always throws
        if name == "indexOf" and n == 1:
            found, none = sem.find(a, self.string_of(args[0]) if isinstance(args[0], Chr)
                                   else args[0] if isinstance(args[0], Txt)
                                   else Txt((self.const_int(args[0]),)))
            out = num(-1)
            for k, c in reversed(found.items()):
                out = sem.ite(c, num(k), out)
            return out
        if name == "concat" and other is not None:
            return sem.cat(a, other)
        if name == "substring" and n in (1, 2):
            i, j = self.val(args[0]), self.val(args[1]) if n == 2 else size
            if (i.const, i.t) == (True, 0) and j is size:
                return a
            self.throw(g, Or(sem.lt(i, num(0)), Or(sem.lt(j, i), sem.lt(size, j))))
            top = len(a.t)
            return sem.cut(a, sem.picks(i, 0, top),
                           dict(sem.sizes(a)) if j is size else sem.picks(j, 0, top))
        if name == "startsWith" and n == 1 and isinstance(other, Txt):
            k = len(other)
            return k <= len(a.t) and And(Not(sem.lt(size, num(k))),
                                         sem.eq(Txt(a.t[:k]), other))
        if name == "repeat" and n == 1 and isinstance(a, Txt):
            k = self.val(args[0])
            self.throw(g, sem.lt(k, num(0)))
            if k.hi * len(a) > (sem.MAX_FIXED if k.const else sem.MAX_TEXT):
                raise Unsupported("text that may get too long")
            return sem.var(a.t * max(0, k.hi), {
                i * len(a): c for i, c in sem.picks(k, 0, k.hi).items()} if len(a) else {0: True})
        if name == "matches" and n == 1 and isinstance(other, Txt):
            m = re.fullmatch(r"(?:\\\\d|\[0-9\])(\+|\*|\{(\d+)\})",
                             "".join(map(chr, other.t)))
            if m:
                long = sem.eq(size, num(int(m[2]))) if m[2] else \
                    m[1] == "*" or Not(sem.eq(size, num(0)))
                return And(long, sem.all_digits(a.t) if isinstance(a, Txt)
                           else sem.every(a, lambda c: sem.between(c, 48, 57)))
        if name in ("toUpperCase", "toLowerCase"):
            raise Unsupported(f"{name}, which also changes letters beyond ASCII and depends on "
                              "the locale: change a to z only, in a loop over charAt")
        raise Unsupported(f"String.{name}")

    def formatted(self, spec, v):
        """String.format("%05d", whole number that is not negative and fits), or
        ("%-5s", text)."""
        if isinstance(v, (Txt, Var)):
            m = spec[0] == "str" and re.fullmatch(r"%-([1-9]\d{0,2})s", spec[1])
            if not m:
                raise Unsupported("String.format of text other than %-Ns")
            n, found = int(m[1]), {}
            for k, c in sem.sizes(v):
                found[max(k, n)] = Or(found.get(max(k, n), False), c)
            return sem.var(sem.pad(v, max(n, len(v.t))).t, found)
        m = spec[0] == "str" and re.fullmatch(r"%0([1-9]\d?)d", spec[1])
        if not m or not isinstance(v, sem.Val) or v.s or v.lo < 0 or v.hi >= 10 ** int(m[1]):
            raise Unsupported("String.format other than %0Nd of a number that surely fits")
        return sem.digits(v, int(m[1]))

    @staticmethod
    def val(v):
        v = Interp.typed("int", v)
        if not isinstance(v, sem.Val):
            raise Unsupported("expected a number")
        return v


def _depth(e):
    return 1 + _depth(e[1]) if e[0] == "at" else 0


def _changes(e, consts):
    """Whether e is surely no constant expression in the sense of javac."""
    if e[0] == "var":
        return e[1] not in consts
    return e[0] in ("at", "get", "call") or \
        any(isinstance(x, tuple) and _changes(x, consts) for x in e[1:])


def _white(c):
    """Character.isWhitespace, for one byte."""
    return Or(sem.between(c, 9, 13), sem.between(c, 28, 32))


def _control(c):
    """What String.trim drops."""
    return c <= 32
