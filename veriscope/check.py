"""Check scenarios and compute their grades.

For each scenario:

1. Lean compiles ``Model.lean``; each registered theorem must pass the axiom
   allowlist, and nanoda (a second kernel) re-checks all of them.
2. Lean reports every hypothesis of each theorem; one that is not registered as
   an assumption fails the claim, and so does a theorem whose registered example
   does not check: its hypotheses might contradict each other. A theorem with no
   variables is ``bounded``.
3. The Python implementation is compared with the Lean model on sampled inputs.
4. Each mutant must be caught three ways: its witness is proved (so the fault is
   real), the proof breaks, and the comparison in step 3 notices.
"""

from __future__ import annotations

import importlib
import json
import random
import tempfile
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from pathlib import Path

from . import lean as lean_tools
from .claims import Grade, Registry, Scenario, weakest

SEED = 0
TIMEOUT = 300.0

INSPECT = """import Lean
import Model
open Lean Meta Elab Command
def inspect (n : Name) : CommandElabM Unit := liftTermElabM do
  let info ← getConstInfo n
  unless info matches .thmInfo _ do throwError "{n} is not a theorem"
  let statement := (← ppExpr info.type).pretty (width := 100000)
  forallTelescope info.type fun xs _ => do
    let mut hyps : Array Json := #[]
    for x in xs do
      if ← isProp (← inferType x) then hyps := hyps.push (toString (← x.fvarId!.getUserName))
    let j := Json.mkObj [("theorem", toString n), ("variables", xs.size),
      ("hypotheses", Json.arr hyps), ("statement", statement)]
    IO.println ("INSPECT " ++ j.compress)
def complete (n : Name) : CommandElabM Unit := do
  if (← getConstInfo n).type.isForall then throwError "{n} leaves a hypothesis open"
  IO.println s!"COMPLETE {n}"
"""

CONFORM = """import Model
def main (args : List String) : IO Unit := do
  for line in (← IO.FS.lines args[0]!) do
    let xs := (line.splitOn " ").filterMap String.toInt?
    IO.println ("OUT " ++ " ".intercalate ((%s.conform xs).map toString))
"""


@dataclass
class Result:
    """Outcome for one scenario; ``to_dict`` is what results.json stores."""

    scenario: str
    grade: Grade = Grade.NOT_RUN
    claims: list[dict] = field(default_factory=list)
    second_kernel: str = "not_run"
    code_matches: dict = field(default_factory=dict)
    mutants: list[dict] = field(default_factory=list)
    detail: str = ""

    def to_dict(self) -> dict:
        return {**self.__dict__, "grade": self.grade.value,
                "claims": [{**c, "grade": c["grade"].value} for c in self.claims],
                "code_matches": {**self.code_matches, "grade": self.code_matches["grade"].value}
                if self.code_matches else {}}


def find_lean(version: str) -> tuple[str | None, str]:
    """The pinned Lean, or None and why. A proof may break on another version
    without being wrong, so other versions give no verdict."""
    lean = lean_tools.find_lean("VERISCOPE_LEAN")
    if lean is None:
        return None, "no Lean 4 found (see scripts/install_lean.sh, or set VERISCOPE_LEAN)"
    out = lean_tools.run([lean, "--version"], timeout=30).stdout
    if f"version {version}," not in out:
        return None, f"needs Lean {version}, found {out.strip()}"
    return lean, out.strip()


def _lean_file(lean: str, d: Path, name: str, source: str, *args: str) -> lean_tools.Completed:
    path = d / f"{name}.lean"
    path.write_text(source, encoding="utf-8")
    return lean_tools.run([lean, *args, str(path)], TIMEOUT, cwd=d, env=lean_tools.clean_env(LEAN_PATH=str(d)))


def _compile(lean: str, d: Path, source: str) -> lean_tools.Completed:
    """Model.olean is written only if the file has no errors."""
    return _lean_file(lean, d, "Model", source, "-o", str(d / "Model.olean"))


def _samples(s: Scenario) -> tuple[list[list[int]], list[list[int]]]:
    impl = importlib.import_module(f"veriscope.scenarios.{s.id}.impl")
    inputs = [list(x) for x in impl.cases(random.Random(SEED))]
    return inputs, [[int(v) for v in impl.conform(x)] for x in inputs]


def _disagreements(lean: str, d: Path, s: Scenario, inputs, expected, model: str | None = None) -> list | None:
    """Inputs on which the Lean model and the Python code differ; None if Lean did not run.
    ``model`` is inlined when it has broken proofs and so cannot be imported."""
    (d / "inputs").write_text("\n".join(" ".join(map(str, x)) for x in inputs), encoding="utf-8")
    source = CONFORM % s.namespace
    if model is not None:
        source = model + source.replace("import Model\n", "\n")
    path = d / "Conform.lean"
    path.write_text(source, encoding="utf-8")
    p = lean_tools.run([lean, "--run", str(path), str(d / "inputs")], TIMEOUT, cwd=d,
                       env=lean_tools.clean_env(LEAN_PATH=str(d)))
    got = [[int(v) for v in line.split()[1:]] for line in p.stdout.splitlines() if line.startswith("OUT")]
    if len(got) != len(inputs):
        return None
    return [{"input": x, "python": e, "lean": g} for x, e, g in zip(inputs, expected, got) if e != g]


def _definitions(model: str, namespace: str) -> str:
    """The model without its theorems: definitions still run when proofs are broken."""
    blocks = model.split("\n\n")
    return "\n\n".join(b for b in blocks if not any(ln.startswith("theorem ") for ln in b.splitlines()))


def _check_mutant(lean: str, s: Scenario, m, model: str, inputs, expected) -> dict:
    if model.count(m.replace) != 1:
        raise ValueError(f"{s.id}: mutant text must occur exactly once: {m.replace!r}")
    faulty = model.replace(m.replace, m.by)
    full = f"{s.namespace}.{m.breaks}"
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        tail = (f"\nopen {s.namespace} in\ntheorem mutant_witness : {m.witness} := by decide +kernel\n"
                f"#print axioms mutant_witness\n#print axioms {full}\n")
        p = _lean_file(lean, d, "Mutant", faulty + tail)
        real, _ = lean_tools.axioms_accept(p.stdout, "mutant_witness")
        # sorryAx: Lean understood the statement and its proof failed. A mutant that does
        # not even parse leaves no such theorem and is not counted as caught.
        _, why = lean_tools.axioms_accept(p.stdout, full)
        diff = _disagreements(lean, d, s, inputs, expected, _definitions(faulty, s.namespace))
    return {"why": m.why, "breaks": m.breaks, "fault_is_real": real,
            "proof_breaks": "sorryAx" in why, "tests_notice": bool(diff)}


def check(s: Scenario, lean: str) -> Result:
    r = Result(s.id)
    model = (s.path / "Model.lean").read_text(encoding="utf-8")
    names = [f"{s.namespace}.{c.theorem}" for c in s.claims]
    inputs, expected = _samples(s)
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp)
        built = _compile(lean, d, model)
        if built.returncode != 0:
            r.grade, r.detail = Grade.FAILED, (built.stdout + built.stderr)[:2000]
            return r
        ask = INSPECT + "".join(f"#eval inspect `{n}\n#print axioms {n}\n" for n in names)
        ask += "".join(f"open {s.namespace} in\ndef example_{c.theorem} := {c.example}\n"
                       f"#eval complete `example_{c.theorem}\n#print axioms example_{c.theorem}\n"
                       for c in s.claims if c.assumes)
        said = _lean_file(lean, d, "Inspect", ask).stdout
        facts = {j["theorem"]: j for ln in said.splitlines() if "INSPECT " in ln
                 for j in [json.loads(ln.split("INSPECT ", 1)[1])]}
        again, why_again = lean_tools.second_kernel(lean, "Model", d, names)
        r.second_kernel = {True: "accepted", False: f"rejected: {why_again}", None: f"not_run: {why_again}"}[again]
        for c, name in zip(s.claims, names):
            ok, why = lean_tools.axioms_accept(said, name)
            fact = facts.get(name, {"variables": 0, "hypotheses": [], "statement": ""})
            stray = set(fact["hypotheses"]) ^ set(c.assumes)
            if ok and stray:
                ok, why = False, f"hypotheses and registered assumptions differ: {sorted(stray)}"
            if ok and c.assumes:
                ex = f"example_{c.theorem}"
                if f"COMPLETE {ex}\n" not in said or not lean_tools.axioms_accept(said, ex)[0]:
                    ok, why = False, "the example does not show that the hypotheses can hold"
            if ok and again is False:
                ok, why = False, "the second kernel rejected the proofs"
            grade = (Grade.PROVED if fact["variables"] else Grade.BOUNDED) if ok else Grade.FAILED
            r.claims.append({"theorem": c.theorem, "grade": grade, "why": why, "statement": fact["statement"]})
        diff = _disagreements(lean, d, s, inputs, expected)
    r.code_matches = {
        "grade": Grade.FAILED if diff is None else Grade.REFUTED if diff else Grade.TESTED,
        "samples": len(inputs), **({"first_difference": diff[0]} if diff else {})}
    r.mutants = [_check_mutant(lean, s, m, model, inputs, expected) for m in s.mutants]
    chain = [c["grade"] for c in r.claims] + [r.code_matches["grade"]]
    if not all(m["fault_is_real"] and m["proof_breaks"] and m["tests_notice"] for m in r.mutants):
        chain.append(Grade.FAILED)
        r.detail = "a deliberate fault went unnoticed"
    r.grade = weakest(chain)
    return r


def check_all(reg: Registry, ids: list[str] | None = None, workers: int = 4) -> tuple[list[Result], str]:
    chosen = [s for s in reg.scenarios if not ids or s.id in ids]
    lean, about = find_lean(reg.lean)
    if lean is None:
        return [Result(s.id, detail=about) for s in chosen], about
    with ThreadPoolExecutor(workers) as pool:
        return list(pool.map(lambda s: check(s, lean), chosen)), about
