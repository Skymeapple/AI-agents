"""Run PROTOCOL.md. Model replies are cached, so a rerun resumes."""
from __future__ import annotations

import hashlib
import json
import random
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from . import loop, runtime

RESULTS = loop.ROOT / "results"
OLD, NEW, TEACHER = "claude-haiku-4-5", "claude-haiku-5-5", "claude-sonnet-5-6"


def checker_hash():
    h = hashlib.sha256()
    for f in ("sem", "cobol", "java", "sweep", "check"):
        h.update((loop.ROOT / f"{f}.py").read_bytes())
    return h.hexdigest()[:16]


def save(name, data):
    RESULTS.mkdir(exist_ok=True)
    (RESULTS / f"{name}.json").write_text(
        json.dumps({"checker": checker_hash(), **data}, indent=1) + "\n")


def read(name):
    return json.loads((RESULTS / f"{name}.json").read_text())


def learn(cache):
    sp = loop.split()
    old, teacher = loop.LLM(cache, OLD), loop.LLM(cache, TEACHER)
    notes, history = loop.evolve(old, teacher, sp["hard_propose"], sp["hard_gate"])
    save("notes", {"learned": notes, "prior": teacher(loop.PRIOR.format(subset=loop.SUBSET))["text"],
                   "history": history})


def arms(cache, only=None):
    sp, notes = loop.split(), read("notes")
    old, new = loop.LLM(cache, OLD), loop.LLM(cache, NEW)
    hard, routine = sp["hard_test"], sp["routine_test"]
    L, P = {"lessons": notes["learned"]}, {"lessons": notes["prior"]}
    one = {"repairs": 0}
    plan = {
        "hard_base": (old, hard, {}), "hard_learned": (old, hard, L),
        "hard_prior": (old, hard, P),
        "hard_blind": (old, hard, {"counterexample": False}),
        "hard_newer": (new, hard, {}),
        "hard_base_draw2": (old, hard, {**one, "draw": 1}),
        "hard_learned_draw2": (old, hard, {**one, **L, "draw": 1}),
        "hard_prior_draw2": (old, hard, {**one, **P, "draw": 1}),
        "routine_base": (old, routine, one), "routine_learned": (old, routine, {**one, **L}),
        "routine_newer": (new, routine, one),
        # Not in the protocol; added after its results were known.
        "routine_prior": (old, routine, {**one, **P}),
        "routine_newer_learned": (new, routine, {**one, **L}),
        "hard_newer_learned": (new, hard, L),
    }
    for name, (llm, progs, kw) in plan.items():
        if only and name not in only:
            continue
        res = loop.batch(llm, [(n, kw) for n in progs])
        save(name, {"model": llm.model, "runs": dict(zip(progs, res))})
        print(name, "first", loop.proved_first(res), "final",
              sum(r[-1]["status"] == "proved" for r in res), "of", len(res), flush=True)


def _uniform(prog, n, rng):
    return [{f.name: rng.randint(32, 126) if f.text else
             rng.randint(-(10 ** f.digits - 1) if f.signed else 0, 10 ** f.digits - 1)
             for f in prog.linkage} for _ in range(n)]


def _real_differs(job):
    """How many of the rows give different results under cobc and the JVM."""
    name, source, rows = job
    prog = loop.load(name)
    a, b = runtime.run_cobol(prog, rows), runtime.compile_java(prog, source, rows)
    return sum(x != y for x, y in zip(a, b))


def audit():
    """Run proved pairs on fresh inputs; run refuted ones on uniform inputs."""
    from . import check
    proved, undecided, refuted, seen = [], [], [], set()
    for f in sorted(RESULTS.glob("*_*.json")):
        for name, attempts in json.loads(f.read_text()).get("runs", {}).items():
            for i, a in enumerate(attempts):
                key = (name, a["source"])
                if key in seen:
                    continue
                seen.add(key)
                prog = loop.load(name)
                if a["status"] in ("proved", "unknown"):
                    rng = random.Random(99)
                    rows = check.sample(prog, 700, rng) + _uniform(prog, 300, rng)
                    (proved if a["status"] == "proved" else undecided).append(
                        (name, a["source"], rows))
                elif a["status"] == "refuted" and i == 0:
                    refuted.append((name, a["source"], _uniform(prog, 1000, random.Random(7))))
    with ThreadPoolExecutor(4) as ex:
        p, u, r = (list(ex.map(_real_differs, x)) for x in (proved, undecided, refuted))
    save("audit", {
        "proved_translations": len(p), "proved_but_differ_when_run": sum(x > 0 for x in p),
        "inputs_per_translation": 1000,
        "disagreeing": [j[0] for j, x in zip(proved, p) if x],
        "undecided_translations": len(u), "undecided_but_differ_when_run": sum(x > 0 for x in u),
        "refuted_first_attempts": len(r),
        "refuted_that_pass_1000_uniform_inputs": sum(x == 0 for x in r),
        "uniform_failures_of_1000": sorted(r)})


if __name__ == "__main__":
    step, cache = sys.argv[1], Path(sys.argv[2] if len(sys.argv) > 2 else ".provelift-cache")
    if step == "learn":
        learn(cache)
    elif step == "arms":
        arms(cache, sys.argv[3:])
    elif step == "audit":
        audit()
