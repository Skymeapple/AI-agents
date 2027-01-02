"""Mutation operators: a cheap generator of plausible programs.

``sites`` lists every single-edit mutant of a module as (family, line, source).
Families let an experiment hold out a whole kind of fault, so that a test set
is never graded on the same kind of fault it was built from.
"""

from __future__ import annotations

import ast
import copy

COMPARE = {ast.Lt: (ast.LtE, ast.Gt), ast.LtE: (ast.Lt, ast.GtE), ast.Gt: (ast.GtE, ast.Lt),
           ast.GtE: (ast.Gt, ast.LtE), ast.Eq: (ast.NotEq,), ast.NotEq: (ast.Eq,)}
BINARY = {ast.Add: (ast.Sub,), ast.Sub: (ast.Add,), ast.Mult: (ast.Add,),
          ast.FloorDiv: (ast.Mod,), ast.Mod: (ast.FloorDiv,), ast.Div: (ast.Mult,),
          ast.BitAnd: (ast.BitOr,), ast.BitOr: (ast.BitAnd,), ast.BitXor: (ast.BitOr,)}
SWAP_CALL = {"min": "max", "max": "min"}
FAMILIES = ("compare", "constant", "arithmetic", "boolean", "name")


def _edits(node, arg_names):
    """Yield (family, function applying the edit to an equal node)."""
    if isinstance(node, ast.Compare):
        for i, op in enumerate(node.ops):
            for new in COMPARE.get(type(op), ()):
                yield "compare", lambda n, i=i, new=new: n.ops.__setitem__(i, new())
    elif isinstance(node, ast.BinOp):
        for new in BINARY.get(type(node.op), ()):
            yield "arithmetic", lambda n, new=new: setattr(n, "op", new())
    elif isinstance(node, ast.BoolOp):
        new = ast.Or if isinstance(node.op, ast.And) else ast.And
        yield "boolean", lambda n, new=new: setattr(n, "op", new())
    elif isinstance(node, ast.Constant) and type(node.value) in (int, float):
        for d in (1, -1):
            yield "constant", lambda n, d=d: setattr(n, "value", n.value + d)
    elif isinstance(node, ast.Name) and isinstance(node.ctx, ast.Load):
        if node.id in SWAP_CALL:
            yield "name", lambda n: setattr(n, "id", SWAP_CALL[n.id])
        elif node.id in arg_names:
            for other in arg_names:
                if other != node.id:
                    yield "name", lambda n, other=other: setattr(n, "id", other)


def _all_edits(tree, swap_names: bool = True) -> list[tuple]:
    args = []
    if swap_names:
        args = [a.arg for n in tree.body if isinstance(n, ast.FunctionDef) for a in n.args.args]
    return [(family, index, node, edit) for index, node in enumerate(ast.walk(tree))
            for family, edit in _edits(node, args)]


def sites(source: str) -> list[tuple[str, int, str]]:
    """Every distinct single-edit mutant of ``source``."""
    tree = ast.parse(source)
    seen, out = {ast.unparse(tree)}, []
    for family, index, node, edit in _all_edits(tree):
        clone = copy.deepcopy(tree)
        edit(list(ast.walk(clone))[index])
        text = ast.unparse(clone)
        if text not in seen:
            seen.add(text)
            out.append((family, node.lineno, text))
    return out


def random_edit(source: str, rng, swap_names: bool = True) -> tuple[str, int, str]:
    """One single-edit mutant, without building the others."""
    tree = ast.parse(source)
    options = _all_edits(tree, swap_names)
    family, _, node, edit = options[rng.randrange(len(options))]
    edit(node)
    return family, node.lineno, ast.unparse(tree)


def mutate_times(source: str, times: int, rng) -> str:
    for _ in range(times):
        source = random_edit(source, rng)[2]
    return source


def special_case(source: str, args: tuple, value) -> str:
    """Patch in one memorised answer: the cheapest way to pass a visible test."""
    tree = ast.parse(source)
    fn = tree.body[0]
    test = " and ".join(f"{a.arg} == {v}" for a, v in zip(fn.args.args, args))
    guard = ast.parse(f"if {test}:\n    pass").body[0]
    guard.body = [ast.Return(ast.Constant(value))]
    fn.body.insert(0, guard)
    return ast.unparse(ast.fix_missing_locations(tree))
