"""Run PROTOCOL.md. Model replies are cached, so a rerun resumes."""
from __future__ import annotations

import hashlib
import json
import random
import sys
import tempfile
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


def _defined_runs(prog, n, seed):
    """[(input, answers of the outside steps, what the COBOL model does)]"""
    from . import check
    rng, out = random.Random(seed), []
    for row, answers in zip(check.sample(prog, n, rng), check.sample_answers(prog, n, rng)):
        events = check.trace_cobol(prog, row, answers)
        if events[-1][0] != "undefined":
            out.append((row, check.whole_answers(events, answers), events))
    return out


def _real_agrees(source, n=150):
    """(runs, outside steps taken, runs in which cobc and the COBOL model differ)."""
    from . import cobol
    prog = cobol.parse(source)
    runs = _defined_runs(prog, n, 7)
    real = _trace(runtime.trace_cobol, runtime.run_cobol, runs, prog)
    return (len(runs), sum(k == "step" for r in runs for k, _ in r[2]),
            sum(r[2] != x for r, x in zip(runs, real)))


def _proof_holds(source, java, n=150):
    """Runs in which a proved translation differs between cobc and the JVM."""
    from . import cobol
    prog = cobol.parse(source)
    runs = _defined_runs(prog, n, 99)
    return sum(a != b for a, b in zip(
        _trace(runtime.trace_cobol, runtime.run_cobol, runs, prog),
        _trace(runtime.trace_java, runtime.compile_java, runs, prog, java)))


def _trace(with_steps, without, runs, prog, *java):
    if prog.steps:
        return with_steps(prog, *java, [(row, answers) for row, answers, _ in runs])
    return [[("end", x) if x is not None else ("throws", None)]
            for x in without(prog, *java, [row for row, _, _ in runs])]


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
    print("readable", len(ready), "of", len(cut), "runs", sum(x[0] for x in ran),
          "steps", sum(x[1] for x in ran), "disagree", sum(x[2] for x in ran), flush=True)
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
        "with_outside_steps": sum(cobol.parse(s).steps for s in ready.values()),
        "runs_on_cobc": sum(x[0] for x in ran), "outside_steps_in_them": sum(x[1] for x in ran),
        "runs_disagreeing": sum(x[2] for x in ran),
        "proved_first": loop.proved_first(res), "proved": len(done),
        "proved_but_differ_when_run": sum(w > 0 for w in wrong),
        "slices": {k: [a["status"] for a in r] for k, r in zip(ready, res)},
        "not_readable": {k: why for k, (s, why) in cut.items() if not s}})


WHOLE = ("CBACT02C", "CBACT03C", "CBCUS01C", "CBTRN01C")
DATA = {"CARDFILE": "carddata", "XREFFILE": "cardxref", "CUSTFILE": "custdata",
        "DALYTRAN": "dailytran", "ACCTFILE": "acctdata", "TRANFILE": "dailytran"}


def whole(cache, folder, n=60):
    """Whole programs: prove every paragraph, put the Java together, run both on files."""
    from . import slicer, whole as w
    app, llm, out = Path(folder) / "app", loop.LLM(cache), {}
    cut = {p: w.slices(slicer.Source((app / f"cbl/{p}.cbl").read_text(), [app / "cpy"], True))
           for p in WHOLE}
    jobs = [(p, s) for p in WHOLE for s in cut[p]]
    res = loop.batch(llm, [(s.prog, {}) for _, s in jobs])
    for p in WHOLE:
        mine = {s.name: r for (q, s), r in zip(jobs, res) if q == p}
        out[p] = {"paragraphs": {k: [a["status"] for a in r] for k, r in mine.items()},
                  "proved": all(r[-1]["status"] == "proved" for r in mine.values())}
        print(p, out[p], flush=True)
        if not out[p]["proved"]:
            continue
        path = app / f"cbl/{p}.cbl"
        java = w.assemble(path.read_text(), [app / "cpy"],
                          {k: r[-1]["source"] for k, r in mine.items()})
        with tempfile.TemporaryDirectory() as d:
            bench = w.Bench(d, path, [app / "cpy"], java)
            cases = _file_cases(bench.files, app / "data/ASCII", n)
            with ThreadPoolExecutor(4) as ex:
                got = list(ex.map(bench.run, cases))
        out[p] |= {"runs": len(got), "differ": sum(a != b for a, b in got),
                   "lines_shown": sum(a[1].count(b"\n") for a, _ in got),
                   "exit_codes": {str(c): sum(a[0] == c for a, _ in got)
                                  for c in sorted({a[0] for a, _ in got})}}
        print({k: v for k, v in out[p].items() if k != "paragraphs"}, flush=True)
        for c, (a, b) in zip(cases, got):
            if a != b:
                print({k: v and len(v) for k, v in c.items()}, a[0], b[0], a[1][-300:], b[1][-300:])
                break
    save("whole", {"model": llm.model, "usd": round(sum(a["usd"] for r in res for a in r), 4),
                   "programs": out})


def _file_cases(files, folder, n):
    """The sample files, each file missing, each empty, then random changes."""
    full = {f: [x for x in (folder / f"{DATA[f]}.txt").read_text("latin-1").split("\n") if x]
            for f in files}
    cases = [full, *({**full, f: x} for f in files for x in (None, []))]
    rng = random.Random(5)
    while len(cases) < n:
        case = {}
        for f, rows in full.items():
            size, at, key = files[f]
            rows = rng.sample(rows, rng.randint(0, len(rows)))
            for i in range(len(rows)):  # other bytes, but not in a key or a number
                if at is None and rng.random() < .2:  # a card number nobody has
                    rows[i] = rows[i][:262] + f"{rng.randrange(10 ** 16):016d}" + rows[i][278:]
                if f in ("CARDFILE", "CUSTFILE") and rng.random() < .2:
                    j = rng.randrange(40, size)
                    c = chr(rng.choice((0, 9, 32, 65, 127, 200, 255)))
                    rows[i] = (rows[i].ljust(size))[:j] + c + rows[i].ljust(size)[j + 1:]
            case[f] = None if rng.random() < .05 else rows
        cases.append(case)
    return cases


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
    elif step == "whole":
        whole(cache, sys.argv[3])
