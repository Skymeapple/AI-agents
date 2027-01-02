"""The closed loop: translate, check, feed back, and distil lessons.

The model never sees or edits the checker. Lessons enter the library only when
they raise the proved count on programs the lessons were not written from.
"""
from __future__ import annotations

import ctypes
import hashlib
import json
import multiprocessing
import os
import re
import subprocess
import tempfile
import threading
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from . import check, cobol, runtime

ROOT = Path(__file__).parent
CORPUS = ROOT / "corpus"
MODEL = os.environ.get("PROVELIFT_MODEL", "claude-haiku-5-5")
REPAIRS = 2

SUBSET = """- static helper methods, static final constants, BigDecimal / int / String / boolean locals, if/else, for and while loops with a fixed small number of iterations, ternaries, return, break
- new BigDecimal("literal") or of an int, BigDecimal.valueOf(int), ZERO, ONE, TEN; int + - * / %
- add, subtract, multiply, divide(x, scale, RoundingMode), setScale(n, RoundingMode), remainder, abs, negate, min, max, pow(constant), intValue, signum, compareTo (the last two only compared with 0)
- String literals, +, equals, compareTo (only between equal lengths, compared with 0), length, isBlank, startsWith, concat, repeat, substring with constant bounds, charAt(constant) as the int value of a byte (no cast), matches("[0-9]+"), String.format("%05d", x.toBigInteger()) for a whole number that is never negative and always fits
- new BigDecimal(string) where matches("[0-9]+") has just been tested or the string is a literal
- array fields of the record as r.tab[i], r.tab.length; no array locals or parameters
- imports of java.math only; no switch, lambdas, collections, exceptions, records or other classes
"""

TEXT = """- also for this program: Strings of any length in locals, parameters and results; char locals, literals such as ' ', comparisons and arithmetic on chars, (char) of an int that is 0 to 255; charAt, substring and repeat with any int; indexOf(String or char), isEmpty, strip, stripTrailing, stripLeading, trim, String.valueOf(char), String.format("%-20s", text); loops over the characters of a String. Not toUpperCase, toLowerCase, replace, replaceAll, split, StringBuilder
"""

TEXT_TASK = """
What GnuCOBOL does with text here: FUNCTION TRIM drops only the character ' ' (strip and trim of Java drop others, too) and leaves an empty text if there is nothing else. UPPER-CASE and LOWER-CASE change only a-z and A-Z. STRING leaves the rest of its target unchanged and stops when the target is full; DELIMITED BY takes an item up to the first occurrence of the delimiter, or all of it.
"""

OUTSIDE = """- r.outside() as a statement of its own, in run or in a helper that takes the record. A helper that calls it may only be called as a whole statement, as the value assigned to a local or field, as the value returned, or as the whole condition of an `if`, never in a loop condition
- after r.outside(), no local computed from the record before it: read the fields again. Loops around it may run any number of times
"""

OUTSIDE_TASK = """
CALL "OUTSIDE" is a step the surrounding system takes (a file, screen, database or program call; the comments at the top say which): write `r.outside();`. OUTSIDE-STEP tells it what to do. It may change any field of the record, so nothing is known about the fields afterwards except their PICTUREs. At every such call, and at the end, every field must hold what it holds in the COBOL. Keep the steps in the same order and make no others.
"""

TASK = """Translate this COBOL subprogram to Java. The Java must leave every field of the record with exactly the value the COBOL (GnuCOBOL 3.1, default flags) leaves in it, for every input the PICTUREs admit. A prover checks this.

Record class, already defined:
```java
{rec}```

Write one class `T` with `static void run(Rec r)` that updates `r` in place. Numeric fields are BigDecimal and always arrive within their PICTURE. PIC X(n) fields are Strings of exactly n characters, before and after; each character stands for one byte, \\u0000 (LOW-VALUE) to \\u00ff (HIGH-VALUE), and any of the 256 may occur. Groups, REDEFINES and FILLER: the record holds only the elementary items with storage of their own, so build any other view from those. Inputs for which the COBOL has no defined result (a subscript outside its table, a non-digit in a numeric item) do not matter. DISPLAY output is not compared. GOBACK ends the whole run, also from inside a performed paragraph. The prover reads this subset of Java only:
{subset}{outside}{lessons}
COBOL:
```cobol
{cobol}```

Reply with the Java class in one ```java block and nothing else."""

LESSONS = """
Notes from earlier migrations in this code base:
{text}
"""

DISTIL = """You maintain the notes that a COBOL-to-Java translator reads before each job. The notes should make its first attempt pass an equivalence prover on programs it has not seen.

Current notes:
{old}

Below are first attempts from the latest batch that the prover rejected, each with the evidence. Work out the general cause behind each rejection and rewrite the notes. Keep what is still useful, merge duplicates, state rules that apply to any program rather than facts about these ones, and include short Java snippets where they help. At most 450 words.

The prover can read only the following Java, so the notes must not recommend anything else:
{subset}
{cases}

Reply with the new notes only."""

PRIOR = """Write notes that a COBOL-to-Java translator will read before each job. The notes should make its first attempt pass a prover that checks that the Java leaves every numeric field with exactly the value GnuCOBOL 3.1 (default flags) would, for every input the PICTUREs admit. The Java uses BigDecimal. State general rules and include short Java snippets where they help. At most 450 words.

The prover can read only the following Java, so the notes must not recommend anything else:
{subset}
Reply with the notes only."""


def load(name) -> cobol.Program:
    return cobol.parse((CORPUS / f"{name}.cbl").read_text())


def split() -> dict:
    return json.loads((CORPUS / "split.json").read_text())


class LLM:
    """`claude -p` with no tools or project context; replies cached on disk."""

    def __init__(self, cache: Path, model=MODEL):
        self.cache, self.model = cache, model
        cache.mkdir(parents=True, exist_ok=True)

    def __call__(self, prompt, draw=0):
        key = hashlib.sha256(f"{self.model}\0{draw}\0{prompt}".encode()).hexdigest()[:24]
        path = self.cache / f"{key}.json"
        if path.exists():
            return json.loads(path.read_text())
        for _ in range(3):
            with tempfile.TemporaryDirectory() as d:
                r = subprocess.run(
                    ["claude", "-p", "--model", self.model, "--tools", "",
                     "--strict-mcp-config", "--setting-sources", "",
                     "--system-prompt", "You migrate COBOL systems to Java.",
                     "--output-format", "json"],
                    input=prompt, text=True, capture_output=True, cwd=d, timeout=600)
            try:
                raw = json.loads(r.stdout)
            except json.JSONDecodeError:
                continue
            if not raw.get("is_error"):
                out = {"text": raw["result"], "usd": raw["total_cost_usd"],
                       "out_tokens": raw["usage"]["output_tokens"]}
                path.write_text(json.dumps(out))
                return out
        raise RuntimeError(f"model call failed: {r.stdout[-300:]} {r.stderr[-300:]}")


def java_in(text):
    m = re.search(r"```java\s*\n(.*?)```", text, re.S)
    return m[1] if m else text


def show(prog, row):
    """A case in the notation the record uses."""
    if row is None:
        return "ArithmeticException"
    out = []
    for f in prog.linkage:
        v = row[f.name]
        if f.text:
            out.append(f"{f.java}={_java_string(v)}")
        else:
            x = f"{float(v) / 10 ** f.scale:.{f.scale + 4}f}".rstrip("0").rstrip(".")
            out.append(f"{f.java}={x}")
    return ", ".join(out)


def _java_string(v):
    return '"' + "".join(c if " " <= c <= "~" and c not in '"\\' else
                         f"\\u{ord(c):04x}" if c not in '"\\' else "\\" + c
                         for c in v) + '"'


_slots = threading.Semaphore(os.cpu_count() or 1)
HARD_LIMIT_S = check.BUDGET_S + 30


def verify(prog, source):
    """Check in its own process: Z3 is not thread-safe and can overrun timeouts."""
    ctx = multiprocessing.get_context("spawn")
    with _slots:
        here, there = ctx.Pipe(duplex=False)
        p = ctx.Process(target=_child, args=(there, prog, source))
        p.start()
        there.close()
        try:
            v = here.recv() if here.poll(HARD_LIMIT_S) else \
                check.Verdict("unknown", "time limit")
        except EOFError:
            v = check.Verdict("unknown", "the solver process died")
        finally:
            p.kill()
            p.join()
    if isinstance(v, Exception):
        raise v
    return v


def _child(pipe, prog, source):
    try:
        pipe.send(_verify(prog, source))
    except (RecursionError, ctypes.ArgumentError):  # how z3 reports the former
        pipe.send(check.Verdict("unknown", "term too deep for the solver"))
    except Exception as e:
        pipe.send(e)


def _verify(prog, source):
    try:
        runtime.compile_java(prog, source)
    except runtime.CompileError as e:
        return check.Verdict("compile", str(e)[:800])
    return check.check(prog, source)


def explain(prog, v, counterexample=True):
    if v.status == "compile":
        return f"javac rejected it:\n{v.detail}"
    if v.status == "unsupported":
        return f"The prover cannot read this Java: {v.detail}."
    if v.status == "unknown":
        return ("The prover found no difference but could not finish a proof "
                f"({v.detail}). Follow the COBOL's own steps and intermediate "
                "precision more closely.")
    if not counterexample:
        return "The prover found an input on which the Java and the COBOL differ."
    if v.events:
        what = {"step": "calls outside() with", "end": "ends with", "throws": "throws",
                "endless": "loops forever, where the record no longer changes"}
        said = "".join(f"Record after outside() call {i}:  {show(prog, a)}\n"
                       for i, a in enumerate(v.answers, 1))
        return ("The Java and the COBOL differ on this run.\n"
                f"Input:  {show(prog, v.case)}\n{said}"
                f"COBOL then {what[v.events[0]]}:  {show(prog, v.expected)}\n"
                f"Java then {what[v.events[1]]}"
                + (f":  {show(prog, v.actual)}" if v.actual else ""))
    return ("The Java and the COBOL differ on this input.\n"
            f"Input:  {show(prog, v.case)}\n"
            f"COBOL:  {show(prog, v.expected)}\n"
            f"Java:   {show(prog, v.actual)}")


def prompt_for(prog, lessons=""):
    text = re.search(r"(?<![\w-])(FUNCTION|STRING)(?![\w-])", prog.source, re.I)
    return TASK.format(subset=SUBSET + (TEXT if text else "") + (OUTSIDE if prog.steps else ""),
                       outside=(TEXT_TASK if text else "") + (OUTSIDE_TASK if prog.steps else ""), rec=runtime.rec_class(prog), cobol=prog.source,
                       lessons=LESSONS.format(text=lessons) if lessons else "")


def translate(llm, name, lessons="", repairs=REPAIRS, counterexample=True, draw=0):
    """Attempts up to the first proof. Each is {source, status, detail, ...}.

    `name` is a corpus program or a parsed Program.
    """
    prog, attempts = load(name) if isinstance(name, str) else name, []
    base = prompt = prompt_for(prog, lessons)
    for _ in range(repairs + 1):
        reply = llm(prompt, draw)
        src = java_in(reply["text"])
        v = verify(prog, src)
        why = "" if v.status == "proved" else explain(prog, v, counterexample)
        attempts.append({"source": src, "status": v.status, "why": why, "by": v.by,
                         "usd": reply["usd"], "out_tokens": reply["out_tokens"]})
        if v.status == "proved":
            break
        prompt = (f"{base}\n\nYour previous attempt was rejected.\n"
                  f"```java\n{src}```\n{why}\n"
                  "Fix the cause, not just this case, and reply with the whole class.")
    return attempts


def batch(llm, jobs, workers=20):
    """jobs: [(name, kwargs)] -> [attempts]"""
    with ThreadPoolExecutor(workers) as ex:
        return list(ex.map(lambda j: translate(llm, j[0], **j[1]), jobs))


def proved_first(results):
    return sum(r[0]["status"] == "proved" for r in results)


def evolve(llm, teacher, propose, gate, generations=3, draws=2, log=print):
    """Grow the lesson library. Returns (lessons, history)."""
    jobs = [(n, dict(repairs=0, draw=d)) for n in gate for d in range(draws)]

    def score(text):
        return proved_first(batch(llm, [(n, {**k, "lessons": text}) for n, k in jobs]))

    lessons, best = "", score("")
    history = [{"generation": 0, "gate": best, "of": len(jobs), "accepted": True,
                "lessons": ""}]
    log(f"gen 0: gate {best}/{len(jobs)}")
    for g in range(1, generations + 1):
        res = batch(llm, [(n, dict(lessons=lessons, repairs=0, draw=g)) for n in propose])
        fails = [(n, r[0]) for n, r in zip(propose, res) if r[0]["status"] != "proved"]
        entry = {"generation": g, "propose": len(propose) - len(fails),
                 "propose_of": len(propose)}
        if not fails:
            history.append({**entry, "accepted": False, "gate": None})
            break
        cases = "\n\n".join(
            f"### Case {i}\n```cobol\n{load(n).source}```\n```java\n{a['source']}```\n{a['why']}"
            for i, (n, a) in enumerate(fails, 1))
        cand = teacher(DISTIL.format(subset=SUBSET, old=lessons or "(none yet)", cases=cases), g)["text"]
        s = score(cand)
        ok = s > best
        history.append({**entry, "gate": s, "of": len(jobs), "accepted": ok,
                        "lessons": cand})
        log(f"gen {g}: propose {entry['propose']}/{len(propose)}, gate {s}/{len(jobs)}"
            f" {'accepted' if ok else 'rejected'}")
        if ok:
            lessons, best = cand, s
    return lessons, history
