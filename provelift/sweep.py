"""SMT sweeping: merge subterms that are equal on every admissible input.

Borrowed from hardware equivalence checking. Simulating both programs on random
inputs suggests which inner terms may coincide; each suggestion is then proved,
smallest terms first, and the pair is merged. Later proofs see the merged term,
so a whole-program comparison shrinks to small local ones. Simulation only
proposes: nothing is merged without an `unsat` answer or syntactic identity.
"""
from __future__ import annotations

import math
import operator
import time

import z3

PAIR_MS = 400
MAX_TRIES = 3


def _quotient(n, d):  # SMT-LIB: the remainder is never negative
    return (n - n % abs(d)) // d if d else 0


_OPS = {
    z3.Z3_OP_ADD: lambda *a: sum(a), z3.Z3_OP_MUL: lambda *a: math.prod(a),
    z3.Z3_OP_SUB: lambda a, *b: a - sum(b), z3.Z3_OP_UMINUS: lambda a: -a,
    z3.Z3_OP_IDIV: _quotient, z3.Z3_OP_MOD: lambda n, d: n % abs(d) if d else 0,
    z3.Z3_OP_ITE: lambda c, a, b: a if c else b,
    z3.Z3_OP_LE: operator.le, z3.Z3_OP_GE: operator.ge, z3.Z3_OP_LT: operator.lt,
    z3.Z3_OP_GT: operator.gt, z3.Z3_OP_EQ: operator.eq,
    z3.Z3_OP_AND: lambda *a: all(a), z3.Z3_OP_OR: lambda *a: any(a),
    z3.Z3_OP_NOT: operator.not_, z3.Z3_OP_IMPLIES: lambda a, b: not a or b}


def evaluate(e, kids):
    """Values of operator node e, one for each sample, from the lists of values
    of its children; None if e is not modelled."""
    op = _OPS.get(e.decl().kind())
    return op and tuple(map(op, *kids))


class Sweeper:
    def __init__(self, facts, samples, deadline):
        """samples: input name -> list of values, all lists equally long."""
        self.facts, self.samples, self.deadline = facts, dict(samples), deadline
        self.n = len(next(iter(samples.values())))
        self.sig, self.rep, self.classes = {}, {}, {}
        self.size, self.keep = {}, []
        self.merged = self.tried = 0
        self.news = []  # inputs that told two candidates apart

    def _signature(self, e):
        if e.get_id() in self.sig:
            return self.sig[e.get_id()]
        self.keep.append(e)  # ids are only stable while the term is alive
        s = self.sig[e.get_id()] = self._evaluated(e)
        return s

    def _evaluated(self, e):
        s = None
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
                s = evaluate(e, kids)
        return s

    def _learn(self):
        """Simulate on the inputs that the solver found as well. What looked
        equal only for want of them is then not tried again."""
        for i, name in enumerate(self.samples):
            self.samples[name] = [*self.samples[name], *(row[i] for row in self.news)]
        self.n += len(self.news)
        self.news, self.sig = [], {}
        found, self.classes = [e for c in self.classes.values() for e in c], {}
        for e in found:
            self.classes.setdefault((z3.is_bool(e), self._signature(e)), []).append(e)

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

    def vary(self, i, times=6):
        """Add samples like the i-th, but with texts that begin or end at each
        place in turn. False if that was done often enough."""
        self.varied = getattr(self, "varied", 0) + 1
        if self.varied > times:
            return False
        texts, names = {}, list(self.samples)
        for at, name in enumerate(names):
            if "#" in name:
                texts.setdefault(name.rpartition("#")[0], []).append(at)
        row = [self.samples[name][i] for name in names]
        for places in texts.values():
            for k in range(len(places) + 1) if 1 < len(places) <= 100 else ():
                for blank in (places[:k], places[k:]):
                    new = list(row)
                    for at in places:
                        new[at] = 32 if at in blank else 65
                    self.news.append(new)
        self._learn()
        return True

    def _merge(self, e):
        if len(self.news) >= max(16, self.n // 4):
            self._learn()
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
        res = solver.check()
        if res == z3.sat:
            m = solver.model()
            self.news.append([m.eval(z3.Int(x), model_completion=True).as_long()
                              for x in self.samples])
        return res == z3.unsat
