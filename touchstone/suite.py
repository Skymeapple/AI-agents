"""Distil an equivalence regression suite: few inputs that separate many faults.

Given wrong programs, pick the input that exposes the most of them, repeat.
The suite's worth is then measured on faults it was *not* built from.
"""

from __future__ import annotations

import json
import random
from math import comb
from pathlib import Path

from .mutate import FAMILIES, mutate_times, sites
from .tasks import TASKS, Task, compile_fn

SUITE_PATH = Path(__file__).parent / "suite.json"


def failure_set(task: Task, source: str) -> frozenset:
    return frozenset(task.failures(compile_fn(source)))


def distil(failure_sets) -> list[tuple]:
    """Greedy cover; ties go to the smallest input so the result is stable."""
    left = [f for f in failure_sets if f]
    chosen = []
    while left:
        hits: dict = {}
        for f in left:
            for x in f:
                hits[x] = hits.get(x, 0) + 1
        best = min(hits, key=lambda x: (-hits[x], sum(map(abs, x)), x))
        chosen.append(best)
        left = [f for f in left if best not in f]
    return chosen


def edge_inputs(task: Task) -> list[tuple]:
    """Inputs whose every coordinate is an axis end or next to zero."""
    edges = [{a[0], a[1], a[-2], a[-1], *(v for v in (-1, 0, 1) if v in a)} for a in task.axes]
    return [x for x in task.domain if all(v in e for v, e in zip(x, edges))]


def miss_probability(failures: frozenset, pool: list[tuple], k: int) -> float:
    """Exact chance that k inputs drawn without replacement from pool miss."""
    bad = sum(x in failures for x in pool)
    k = min(k, len(pool))
    return comb(len(pool) - bad, k) / comb(len(pool), k)


def held_out_comparison() -> dict:
    """Build on all fault families but one, grade on the one left out.

    Random and edge suites get the same number of inputs, and their miss rates
    are exact expectations, not samples.
    """
    rows = []
    for task in TASKS:
        singles = [(fam, failure_set(task, src)) for fam, _, src in sites(task.reference)]
        groups = [(fam, [f for g, f in singles if g != fam], [f for g, f in singles if g == fam])
                  for fam in FAMILIES]
        groups.append(("handwritten", [f for _, f in singles],
                       [failure_set(task, s) for s in task.bugs]))
        edges = edge_inputs(task)
        for family, train, test in groups:
            test = [f for f in test if f]
            if not test or not any(train):
                continue
            chosen = distil(train)
            k = len(chosen)
            rows.append({
                "task": task.name, "held_out": family, "inputs": k, "faults": len(test),
                "missed_public": sum(not any(x in f for x in task.public) for f in test),
                "missed_random": sum(miss_probability(f, task.domain, k) for f in test),
                "missed_edge": sum(miss_probability(f, edges, k) for f in test),
                "missed_distilled": sum(not any(x in f for x in chosen) for f in test)})
    total = {key: sum(r[key] for r in rows) for key in rows[0] if key.startswith("missed")}
    return {"faults": sum(r["faults"] for r in rows), **total,
            "mean_inputs": sum(r["inputs"] * r["faults"] for r in rows) / sum(r["faults"] for r in rows),
            "rows": rows}


def build_pool(task: Task) -> list[frozenset]:
    """Failure sets of single edits, handwritten bugs and sampled double edits."""
    rng = random.Random(f"build:{task.name}")
    pool = [s for _, _, s in sites(task.reference)] + list(task.bugs)
    pool += [mutate_times(task.reference, 2, rng) for _ in range(200)]
    return [failure_set(task, s) for s in dict.fromkeys(pool)]


def build() -> dict:
    out = {}
    for task in TASKS:
        inputs = distil(build_pool(task))
        out[task.name] = [[list(x), task.truth[x][1]] for x in inputs]
    return out


def load() -> dict[str, list[tuple]]:
    raw = json.loads(SUITE_PATH.read_text())
    return {name: [tuple(x) for x, _ in rows] for name, rows in raw.items()}


def fresh_fault_check(per_task: int = 200) -> dict:
    """Grade the shipped suite on triple edits, same fault kinds as it was built from.

    Programs that fail on exactly the inputs some build-pool program failed on
    are dropped: the suite catches those by construction.
    """
    shipped = load()
    wrong = missed = missed_public = 0
    missed_random = 0.0
    for task in TASKS:
        rng = random.Random(f"fresh:{task.name}")
        seen = set(build_pool(task))
        for source in {mutate_times(task.reference, 3, rng) for _ in range(per_task)}:
            f = failure_set(task, source)
            if f and f not in seen:
                seen.add(f)
                wrong += 1
                missed += not any(x in f for x in shipped[task.name])
                missed_public += not any(x in f for x in task.public)
                missed_random += miss_probability(f, task.domain, len(shipped[task.name]))
    return {"wrong": wrong, "missed_shipped": missed, "missed_public": missed_public,
            "missed_random_same_size": missed_random,
            "suite_inputs": sum(map(len, shipped.values()))}
