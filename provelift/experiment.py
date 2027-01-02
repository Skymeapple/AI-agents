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
    return [{f.name: "".join(chr(rng.randint(32, 126)) for _ in range(f.size)) if f.text else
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


def _slices(path, folder):
    """{paragraph: (slice source or None, why not)} of one program."""
    from . import cobol, slicer
    text = path.read_text(errors="replace")
    try:
        found = slicer.survey(text, [folder])
    except cobol.Unsupported as e:
        return {"(whole program)": (None, str(e))}
    src = slicer.Source(text, [folder])
    return {n: (src.slice(n) if why is None else None, why) for n, why in found.items()}


def _real_agrees(source, n=300):
    """(inputs run, inputs on which cobc and the COBOL model differ)."""
    from . import check, cobol
    prog, rows, mine = cobol.parse(source), [], []
    for row in check.sample(prog, n, random.Random(7)):
        try:
            mine.append(check.eval_cobol(prog, row))
            rows.append(row)
        except cobol.Undefined:
            pass
    return len(rows), sum(a != b for a, b in zip(mine, runtime.run_cobol(prog, rows)))


def _proof_holds(source, java, n=300):
    """Inputs on which a proved translation differs between cobc and the JVM."""
    from . import check, cobol
    prog, rows = cobol.parse(source), []
    for row in check.sample(prog, n, random.Random(99)):
        try:
            check.eval_cobol(prog, row)
            rows.append(row)
        except cobol.Undefined:
            pass
    return sum(a != b for a, b in zip(runtime.run_cobol(prog, rows),
                                      runtime.compile_java(prog, java, rows)))


def real(cache, folder):
    """Paragraphs of a real code base: what is readable, and what gets proved."""
    from . import cobol
    folder = Path(folder)
    cut = {}
    for p in sorted(x for x in folder.rglob("*") if x.suffix.lower() == ".cbl"):
        for name, found in _slices(p, folder).items():
            cut[f"{p.relative_to(folder)}:{name}"] = found
    ready = {k: s for k, (s, _) in cut.items() if s}
    with ThreadPoolExecutor(4) as ex:
        ran = list(ex.map(_real_agrees, ready.values()))
    print("readable", len(ready), "of", len(cut), "inputs", sum(a for a, _ in ran),
          "disagree", sum(b for _, b in ran), flush=True)
    llm = loop.LLM(cache)
    res = loop.batch(llm, [(cobol.parse(s), {}) for s in ready.values()])
    done = [(s, r[-1]["source"]) for s, r in zip(ready.values(), res)
            if r[-1]["status"] == "proved"]
    with ThreadPoolExecutor(4) as ex:
        wrong = list(ex.map(lambda j: _proof_holds(*j), done))
    print("proved first", loop.proved_first(res), "final", len(done),
          "differ when run", sum(w > 0 for w in wrong), flush=True)
    save("carddemo", {
        "model": llm.model, "usd": round(sum(a["usd"] for r in res for a in r), 4),
        "paragraphs": len(cut), "readable": len(ready),
        "inputs_run_on_cobc": sum(a for a, _ in ran), "inputs_disagreeing": sum(b for _, b in ran),
        "proved_first": loop.proved_first(res), "proved": len(done),
        "proved_but_differ_when_run": sum(w > 0 for w in wrong),
        "slices": {k: [a["status"] for a in r] for k, r in zip(ready, res)},
        "not_readable": {k: why for k, (s, why) in cut.items() if not s}})


if __name__ == "__main__":
    step, cache = sys.argv[1], Path(sys.argv[2] if len(sys.argv) > 2 else ".provelift-cache")
    if step == "learn":
        learn(cache)
    elif step == "arms":
        arms(cache, sys.argv[3:])
    elif step == "audit":
        audit()
    elif step == "real":
        real(cache, sys.argv[3])
