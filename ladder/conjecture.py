"""Conjectures: ``for all n >= n0: lhs OP rhs`` over the functions in VOCAB.

Expressions are parsed with a whitelisted AST walker (integer constants, the
names in VOCAB, ``+ - *``, ``**`` with a small constant exponent, and a
constant base raised to ``omega``). Nothing
a proposer writes is ever executed, and evaluation is exact: int64 when the
magnitude provably fits, arbitrary-precision Python ints when it does not.
"""

from __future__ import annotations

import ast
import hashlib
import json
from dataclasses import asdict, dataclass, field

import numpy as np

from .functions import VOCAB

OPS = ("<=", "<", ">=", ">", "==")
MAX_EXPONENT = 4
# names allowed as an exponent (bounded by log2 n, so the value stays small)
EXPONENT_NAMES = ("omega",)
MAX_CONSTANT = 10**6
_INT64_SAFE = 2.0**62


class ParseError(ValueError):
    pass


def _check(node: ast.AST) -> None:
    if isinstance(node, ast.Expression):
        return _check(node.body)
    if isinstance(node, ast.BinOp) and isinstance(node.op, (ast.Add, ast.Sub, ast.Mult)):
        _check(node.left)
        return _check(node.right)
    if isinstance(node, ast.BinOp) and isinstance(node.op, ast.Pow):
        e = node.right
        if isinstance(e, ast.Name) and e.id in EXPONENT_NAMES:
            b = node.left
            if not (isinstance(b, ast.Constant) and type(b.value) is int and 2 <= b.value <= 10):
                raise ParseError(f"a power of {e.id} needs a constant base 2..10")
            return None
        _check(node.left)
        if not (isinstance(e, ast.Constant) and type(e.value) is int and 0 <= e.value <= MAX_EXPONENT):
            raise ParseError(f"exponent must be an integer constant 0..{MAX_EXPONENT}")
        return None
    if isinstance(node, ast.UnaryOp) and isinstance(node.op, ast.USub):
        return _check(node.operand)
    if isinstance(node, ast.Name):
        if node.id not in VOCAB:
            raise ParseError(f"unknown name {node.id!r}")
        return None
    if isinstance(node, ast.Constant) and type(node.value) is int:
        if not 0 <= node.value <= MAX_CONSTANT:
            raise ParseError("constant out of range")
        return None
    raise ParseError(f"disallowed syntax: {type(node).__name__}")


def parse(expr: str) -> ast.Expression:
    if not isinstance(expr, str) or len(expr) > 200:
        raise ParseError("expression must be a string of at most 200 characters")
    try:
        tree = ast.parse(expr.strip(), mode="eval")
    except SyntaxError as exc:
        raise ParseError(str(exc)) from None
    _check(tree)
    return tree


def _ev(node: ast.AST, env):
    if isinstance(node, ast.Expression):
        return _ev(node.body, env)
    if isinstance(node, ast.BinOp):
        a = _ev(node.left, env)
        if isinstance(node.op, ast.Pow):
            e = node.right
            return a ** (env[e.id] if isinstance(e, ast.Name) else e.value)
        b = _ev(node.right, env)
        if isinstance(node.op, ast.Add):
            return a + b
        if isinstance(node.op, ast.Sub):
            return a - b
        return a * b
    if isinstance(node, ast.UnaryOp):
        return -_ev(node.operand, env)
    if isinstance(node, ast.Name):
        return env[node.id]
    return node.value


def evaluate(expr: str, env: dict) -> object:
    """Evaluate on scalars or on arrays. Arrays are evaluated exactly (see module doc)."""
    tree = parse(expr)
    first = next(iter(env.values()))
    if not isinstance(first, np.ndarray):
        return _ev(tree, {k: int(v) for k, v in env.items()})
    magnitude = np.abs(_ev(tree, {k: v.astype(np.float64) for k, v in env.items()}))
    if magnitude.size == 0 or float(np.max(magnitude)) < _INT64_SAFE:
        return _ev(tree, env)
    return _ev(tree, {k: v.astype(object) for k, v in env.items()})


def compare(lhs, op: str, rhs):
    if op == "<=":
        return lhs <= rhs
    if op == "<":
        return lhs < rhs
    if op == ">=":
        return lhs >= rhs
    if op == ">":
        return lhs > rhs
    if op == "==":
        return lhs == rhs
    raise ParseError(f"unknown operator {op!r}")


def _lean_expr(node: ast.AST, prefix: str = "nt_") -> str:
    """Lean 4 term over Int; ``prefix`` names the functions (``nt_`` core, ``m`` Mathlib library)."""
    if isinstance(node, ast.Expression):
        return _lean_expr(node.body, prefix)
    if isinstance(node, ast.BinOp):
        if isinstance(node.op, ast.Pow):
            e = node.right
            exp = f"({prefix}{e.id} n)" if isinstance(e, ast.Name) else str(e.value)
            return f"({_lean_expr(node.left, prefix)} ^ {exp})"
        sym = {ast.Add: "+", ast.Sub: "-", ast.Mult: "*"}[type(node.op)]
        return f"({_lean_expr(node.left, prefix)} {sym} {_lean_expr(node.right, prefix)})"
    if isinstance(node, ast.UnaryOp):
        return f"(-{_lean_expr(node.operand, prefix)})"
    if isinstance(node, ast.Name):
        return "(n : Int)" if node.id == "n" else f"(({prefix}{node.id} n : Nat) : Int)"
    return f"({node.value} : Int)"


@dataclass
class Conjecture:
    lhs: str
    op: str
    rhs: str
    n0: int = 1
    origin: str = "unknown"
    parent: str | None = None
    rationale: str = ""
    meta: dict = field(default_factory=dict)

    def validate(self) -> "Conjecture":
        parse(self.lhs)
        parse(self.rhs)
        if self.op not in OPS:
            raise ParseError(f"operator must be one of {OPS}")
        if not isinstance(self.n0, int) or not 1 <= self.n0 <= 10**4:
            raise ParseError("n0 must be an integer in 1..10000")
        if self.lhs.replace(" ", "") == self.rhs.replace(" ", ""):
            raise ParseError("lhs and rhs are identical")
        return self

    @property
    def text(self) -> str:
        return f"for all n >= {self.n0}: {self.lhs} {self.op} {self.rhs}"

    @property
    def key(self) -> str:
        norm = f"{self.lhs.replace(' ', '')}|{self.op}|{self.rhs.replace(' ', '')}|{self.n0}"
        return hashlib.sha1(norm.encode()).hexdigest()[:12]

    def holds(self, env: dict):
        return compare(evaluate(self.lhs, env), self.op, evaluate(self.rhs, env))

    def lean_prop(self, prefix: str = "nt_") -> str:
        """The statement body in Lean 4, over Int so subtraction does not truncate."""
        op = {"<=": "≤", "<": "<", ">=": "≥", ">": ">", "==": "="}[self.op]
        return f"{_lean_expr(parse(self.lhs), prefix)} {op} {_lean_expr(parse(self.rhs), prefix)}"

    def to_dict(self) -> dict:
        d = asdict(self)
        d["key"] = self.key
        d["text"] = self.text
        return d

    @classmethod
    def from_dict(cls, d: dict) -> "Conjecture":
        keep = {k: d[k] for k in ("lhs", "op", "rhs", "n0", "origin", "parent", "rationale", "meta") if k in d}
        return cls(**keep)

    def __str__(self) -> str:
        return json.dumps({"lhs": self.lhs, "op": self.op, "rhs": self.rhs, "n0": self.n0})
