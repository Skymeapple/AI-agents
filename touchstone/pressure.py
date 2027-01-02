"""What happens to a fixed verifier when generation gets cheap?

A searcher starts from a broken program and keeps random edits that do not
lower its visible score, stopping when every visible test passes. That is the
loop a coding agent runs, without the intelligence. The ``memorise`` arm may
also patch in the expected answer of a failing visible test.

Truth is enumeration over the whole domain, which the searcher never sees.
"""

from __future__ import annotations

import random

from .mutate import mutate_times, random_edit, special_case
from .tasks import TASKS, Task, compile_fn, outcome

TEST_COUNTS = (2, 5, 10, 20, 50)
BUDGETS = (10, 30, 100, 300)
MEMORISE_RATE = 0.1


def search(task: Task, tests: list[tuple], rng, budget: int, memorise: bool) -> tuple[int, str] | None:
    """Return (evaluations used, accepted source), or None if nothing passed."""
    def score(source):
        fn = compile_fn(source)
        return sum(outcome(fn, x) == task.truth[x] for x in tests)

    current = mutate_times(task.reference, 3, rng)
    best = score(current)
    used = 1
    while best < len(tests):
        if used >= budget:
            return None
        if memorise and rng.random() < MEMORISE_RATE:
            fn = compile_fn(current)
            x = next(x for x in tests if outcome(fn, x) != task.truth[x])
            candidate = special_case(current, x, task.truth[x][1])
        else:
            candidate = random_edit(current, rng)[2]
        used += 1
        value = score(candidate)
        if value >= best:
            current, best = candidate, value
    return used, current


def cell(args: tuple) -> dict:
    """One (tests, arm) setting over every task; top level so it can be mapped."""
    k, memorise, repeats = args
    budget = max(BUDGETS)
    results = []
    for task in TASKS:
        for r in range(repeats):
            rng = random.Random(f"{task.name}:{k}:{memorise}:{r}")
            found = search(task, rng.sample(task.domain, k), rng, budget, memorise)
            if found:
                results.append((found[0], task.passes(compile_fn(found[1]))))
    runs = repeats * len(TASKS)
    return {"tests": k, "memorise": memorise, "runs": runs, "by_budget": [
        {"budget": b, "accepted": sum(u <= b for u, _ in results),
         "correct": sum(ok for u, ok in results if u <= b)} for b in BUDGETS]}


def run(pool, repeats: int = 40) -> list[dict]:
    return list(pool.map(cell, [(k, m, repeats) for m in (False, True) for k in TEST_COUNTS]))
