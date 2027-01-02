"""The claim language, and its exact meaning in Python and in Lean 4.

A claim is a relation between two expressions in natural numbers ``a`` and
``b``, optionally under a hypothesis::

    gcd(a,b) * lcm(a,b) == a * b
    b >= 1 -> mod(a,b) <= tsub(b,1)

Every operation is defined to mean exactly what the Lean 4 core operation
means on ``Nat``, so a statement checked in Python and proved in Lean is the
same statement. That is why there is no ``-`` and no ``/``: in Lean ``a - b``
truncates at zero and ``a / b`` is floor division with ``a / 0 = 0``, which
Python's operators do not match. They are spelled ``tsub`` and ``div``.

Expressions are parsed with a whitelisted AST walker and never executed, so a
model-written candidate cannot run code (rule taken from the
autonomous-conjecture-loop skill).
"""

from __future__ import annotations

import ast
import math
from dataclasses import dataclass

VARS = ("a", "b")


def _mod(x: int, y: int) -> int:
    return x if y == 0 else x % y          # Lean: x % 0 = x


def _div(x: int, y: int) -> int:
    return 0 if y == 0 else x // y         # Lean: x / 0 = 0


# name -> (python implementation, Lean rendering, plain-language meaning)
FUNCS = {
    "gcd": (math.gcd, "Nat.gcd ({0}) ({1})", "greatest common divisor (gcd(0,0) = 0)"),
    "lcm": (math.lcm, "Nat.lcm ({0}) ({1})", "least common multiple (lcm(x,0) = 0)"),
    "mod": (_mod, "(({0}) % ({1}))", "remainder; mod(x,0) = x"),
    "div": (_div, "(({0}) / ({1}))", "floor quotient; div(x,0) = 0"),
    "min": (min, "(min ({0}) ({1}))", "minimum"),
    "max": (max, "(max ({0}) ({1}))", "maximum"),
    "tsub": (lambda x, y: max(x - y, 0), "(({0}) - ({1}))", "truncated subtraction max(x-y, 0)"),
}
OPS = {"<=": ast.LtE, ">=": ast.GtE, "==": ast.Eq, "<": ast.Lt}
LEAN_OPS = {"<=": "≤", ">=": "≥", "==": "=", "<": "<"}
MAX_CONST = 10**6
MAX_POW = 4
MAX_TEXT = 240


class ClaimError(ValueError):
    """The text is not a well-formed claim in this language."""


# Expression trees are plain tuples so they hash and memoise:
#   ("var", "a") | ("const", 3) | ("add", x, y) | ("mul", x, y)
#   | ("pow", x, k) | ("call", name, x, y)

def _tree(node: ast.AST):
    if isinstance(node, ast.Name):
        if node.id not in VARS:
            raise ClaimError(f"unknown name {node.id!r}; variables are a and b")
        return ("var", node.id)
    if isinstance(node, ast.Constant):
        v = node.value
        if isinstance(v, bool) or not isinstance(v, int) or not 0 <= v <= MAX_CONST:
            raise ClaimError(f"constant {v!r} must be a natural number <= {MAX_CONST}")
        return ("const", v)
    if isinstance(node, ast.BinOp):
        if isinstance(node.op, ast.Add):
            return ("add", _tree(node.left), _tree(node.right))
        if isinstance(node.op, ast.Mult):
            return ("mul", _tree(node.left), _tree(node.right))
        if isinstance(node.op, ast.Pow):
            k = node.right
            if not (isinstance(k, ast.Constant) and type(k.value) is int and 0 <= k.value <= MAX_POW):
                raise ClaimError(f"exponent must be a literal 0..{MAX_POW}")
            return ("pow", _tree(node.left), k.value)
        raise ClaimError(f"operator {type(node.op).__name__} not allowed "
                         "(use tsub(x,y) and div(x,y), which mean what Lean means)")
    if isinstance(node, ast.Call):
        name = getattr(node.func, "id", None)
        if name not in FUNCS or node.keywords or len(node.args) != 2:
            raise ClaimError(f"call {name!r} not allowed; functions: {', '.join(FUNCS)} (two arguments)")
        return ("call", name, _tree(node.args[0]), _tree(node.args[1]))
    raise ClaimError(f"syntax {type(node).__name__} not allowed")


def evaluate(t, a: int, b: int) -> int:
    kind = t[0]
    if kind == "var":
        return a if t[1] == "a" else b
    if kind == "const":
        return t[1]
    if kind == "add":
        return evaluate(t[1], a, b) + evaluate(t[2], a, b)
    if kind == "mul":
        return evaluate(t[1], a, b) * evaluate(t[2], a, b)
    if kind == "pow":
        return evaluate(t[1], a, b) ** t[2]
    return FUNCS[t[1]][0](evaluate(t[2], a, b), evaluate(t[3], a, b))


def to_lean(t) -> str:
    kind = t[0]
    if kind == "var":
        return t[1]
    if kind == "const":
        return f"({t[1]} : Nat)"
    if kind == "add":
        return f"({to_lean(t[1])} + {to_lean(t[2])})"
    if kind == "mul":
        return f"({to_lean(t[1])} * {to_lean(t[2])})"
    if kind == "pow":
        return f"({to_lean(t[1])} ^ {t[2]})"
    return FUNCS[t[1]][1].format(to_lean(t[2]), to_lean(t[3]))


def variables(t) -> set[str]:
    if t[0] == "var":
        return {t[1]}
    if t[0] == "const":
        return set()
    if t[0] == "pow":
        return variables(t[1])
    return set().union(*(variables(x) for x in t[2 if t[0] == "call" else 1:]))


def size(t) -> int:
    if t[0] in ("var", "const"):
        return 1
    if t[0] == "pow":
        return 1 + size(t[1])
    return 1 + sum(size(x) for x in t[2 if t[0] == "call" else 1:])


@dataclass(frozen=True)
class Relation:
    lhs: tuple
    op: str
    rhs: tuple
    lhs_text: str
    rhs_text: str

    def holds(self, a: int, b: int) -> bool:
        x, y = evaluate(self.lhs, a, b), evaluate(self.rhs, a, b)
        return {"<=": x <= y, ">=": x >= y, "==": x == y, "<": x < y}[self.op]

    def slack(self, a: int, b: int) -> int:
        """Non-negative iff the relation holds; zero means tight."""
        x, y = evaluate(self.lhs, a, b), evaluate(self.rhs, a, b)
        if self.op == "<=":
            return y - x
        if self.op == "<":
            return y - x - 1
        if self.op == ">=":
            return x - y
        return -abs(x - y)

    def lean(self) -> str:
        return f"{to_lean(self.lhs)} {LEAN_OPS[self.op]} {to_lean(self.rhs)}"

    def text(self) -> str:
        return f"{self.lhs_text} {self.op} {self.rhs_text}"


def parse_relation(text: str) -> Relation:
    try:
        node = ast.parse(text.strip(), mode="eval").body
    except SyntaxError as exc:
        raise ClaimError(f"not parseable: {text!r}") from exc
    if not (isinstance(node, ast.Compare) and len(node.ops) == 1):
        raise ClaimError(f"need exactly one comparison (<=, >=, ==, <): {text!r}")
    op = next(k for k, v in OPS.items() if isinstance(node.ops[0], v)) \
        if any(isinstance(node.ops[0], v) for v in OPS.values()) else None
    if op is None:
        raise ClaimError(f"comparison must be one of {', '.join(OPS)}")
    lhs, rhs = _tree(node.left), _tree(node.comparators[0])
    return Relation(lhs, op, rhs, ast.unparse(node.left), ast.unparse(node.comparators[0]))


@dataclass(frozen=True)
class Claim:
    """``hypothesis -> conclusion`` for all natural numbers a and b."""

    conclusion: Relation
    hypothesis: Relation | None = None

    @property
    def text(self) -> str:
        c = self.conclusion.text()
        return f"{self.hypothesis.text()} -> {c}" if self.hypothesis else c

    def applies(self, a: int, b: int) -> bool:
        return self.hypothesis is None or self.hypothesis.holds(a, b)

    def holds(self, a: int, b: int) -> bool:
        return not self.applies(a, b) or self.conclusion.holds(a, b)

    def lean_prop(self) -> str:
        c = self.conclusion.lean()
        return f"{self.hypothesis.lean()} → {c}" if self.hypothesis else c

    def conclusion_variables(self) -> set[str]:
        return variables(self.conclusion.lhs) | variables(self.conclusion.rhs)

    def variables(self) -> set[str]:
        c, h = self.conclusion, self.hypothesis
        return variables(c.lhs) | variables(c.rhs) | (variables(h.lhs) | variables(h.rhs) if h else set())

    def size(self) -> int:
        c = self.conclusion
        h = self.hypothesis
        return size(c.lhs) + size(c.rhs) + (size(h.lhs) + size(h.rhs) if h else 0)


def parse_claim(text: str) -> Claim:
    if len(text) > MAX_TEXT:
        raise ClaimError(f"claim longer than {MAX_TEXT} characters")
    parts = text.split("->")
    if len(parts) > 2:
        raise ClaimError("at most one hypothesis: 'H -> C'")
    hyp = parse_relation(parts[0]) if len(parts) == 2 else None
    concl = parse_relation(parts[-1])
    if concl.lhs == concl.rhs:
        raise ClaimError("both sides are the same expression")
    return Claim(concl, hyp)


VOCAB_DOC = "\n".join(
    ["  a, b         natural numbers (0, 1, 2, ...), universally quantified",
     "  + * **k      addition, multiplication, power with literal k <= 4",
     *(f"  {k}(x,y){' ' * (7 - len(k))}{v[2]}" for k, v in FUNCS.items())])
