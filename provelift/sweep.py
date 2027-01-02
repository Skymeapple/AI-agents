"""SMT sweeping: merge subterms that are equal on every admissible input.

Borrowed from hardware equivalence checking. Simulating both programs on random
inputs suggests which inner terms may coincide; each suggestion is then proved,
smallest terms first, and the pair is merged. Later proofs see the merged term,
so a whole-program comparison shrinks to small local ones. Simulation only
proposes: nothing is merged without an `unsat` answer or syntactic identity.
"""
from __future__ import annotations

import time

import z3

PAIR_MS = 400
MAX_TRIES = 3


def evaluate(e, a):
    """Value of operator node e on the child values a; None if not modelled."""
    k = e.decl().kind()
    if k == z3.Z3_OP_ADD:
        return sum(a)
    if k == z3.Z3_OP_MUL:
        v = 1
        for x in a:
            v *= x
        return v
    if k == z3.Z3_OP_SUB:
        return a[0] - sum(a[1:])
    if k == z3.Z3_OP_UMINUS:
        return -a[0]
    if k in (z3.Z3_OP_IDIV, z3.Z3_OP_MOD):  # SMT-LIB: remainder is never negative
        n, d = a
        if d == 0:
            return 0
        r = n % abs(d)
        return r if k == z3.Z3_OP_MOD else (n - r) // d
    if k == z3.Z3_OP_ITE:
        return a[1] if a[0] else a[2]
    if k == z3.Z3_OP_LE:
        return a[0] <= a[1]
    if k == z3.Z3_OP_GE:
        return a[0] >= a[1]
    if k == z3.Z3_OP_LT:
        return a[0] < a[1]
    if k == z3.Z3_OP_GT:
        return a[0] > a[1]
    if k == z3.Z3_OP_EQ:
        return a[0] == a[1]
    if k == z3.Z3_OP_AND:
        return all(a)
    if k == z3.Z3_OP_OR:
        return any(a)
    if k == z3.Z3_OP_NOT:
        return not a[0]
    if k == z3.Z3_OP_IMPLIES:
        return (not a[0]) or a[1]
    return None


class Sweeper:
    def __init__(self, facts, samples, deadline):
        """samples: input name -> list of values, all lists equally long."""
        self.facts, self.samples, self.deadline = facts, samples, deadline
        self.n = len(next(iter(samples.values())))
        self.sig, self.rep, self.classes = {}, {}, {}
        self.size, self.keep = {}, []
        self.merged = self.tried = 0

    def _signature(self, e):
        if e.get_id() in self.sig:
            return self.sig[e.get_id()]
        self.keep.append(e)  # ids are only stable while the term is alive
        if z3.is_int_value(e):
            s = (e.as_long(),) * self.n
        elif z3.is_true(e) or z3.is_false(e):
            s = (z3.is_true(e),) * self.n
        elif z3.is_const(e):
            s = tuple(self.samples[e.decl().name()]) \
                if e.decl().name() in self.samples else None
        else:
            kids = [self._signature(c) for c in e.children()]
            s = None
            if all(k is not None for k in kids):
                s = tuple(evaluate(e, a) for a in zip(*kids))
                s = None if None in s else s
        self.sig[e.get_id()] = s
        return s

    def values(self, e):
        """Value of e on each sample, or None."""
        return self._signature(e)

    def run(self, e):
        """An equal term with equal subterms merged."""
        if e.get_id() in self.rep:
            return self.rep[e.get_id()]
        self.keep.append(e)
        out = e
        if e.num_args():
            kids = [self.run(c) for c in e.children()]
            if any(k.get_id() != c.get_id() for k, c in zip(kids, e.children())):
                out = z3.simplify(e.decl()(*kids))
                # Simplifying can build terms not met before; sweep those too.
                if out.num_args() and out.get_id() != e.get_id() and \
                        out.get_id() not in self.rep:
                    self.rep[e.get_id()] = out
                    self.rep[out.get_id()] = out
            out = self._merge(out)
        self.rep[e.get_id()] = out
        self.rep[out.get_id()] = out
        return out

    def _merge(self, e):
        s = self._signature(e)
        if s is None or not e.num_args():
            return e
        found = self.classes.setdefault((z3.is_bool(e), s), [])
        for other in found:
            if other.get_id() == e.get_id():
                return e
        tries = list(found[:MAX_TRIES])
        if len(set(s)) == 1:  # constant on every sample
            tries.insert(0, z3.BoolVal(s[0]) if z3.is_bool(e) else z3.IntVal(s[0]))
        for other in tries:
            if self._equal(e, other):
                self.merged += 1
                return other
        found.append(e)
        return e

    def _equal(self, a, b):
        left = self.deadline - time.monotonic()
        if left <= 0:
            return False
        self.tried += 1
        solver = z3.Solver()
        solver.set("timeout", int(min(PAIR_MS, left * 1000)) + 1)
        solver.add(*self.facts, a != b)
        return solver.check() == z3.unsat
