"""Level 3: prove the claim for ALL natural numbers in Lean 4.

Each claim is stated as ``∀ a b : Nat, H → C`` and attacked with a fixed
portfolio of tactics, no model in the loop. A proof counts only under the
strict rule this repository adopted after its Lean audit
(research/hfm-projects/agent-harnesses/lean-prover-agent/audit.py): no Lean
error inside the theorem, an axiom report present, and every axiom in
{propext, Classical.choice, Quot.sound}. ``#print axioms`` alone is not
enough -- when the kernel rejects a proof it can add the theorem as an axiom
of itself, which shows no ``sorryAx``.

Outcomes:

``proved``    a non-routine tactic closed it: level 3 passes.
``routine``   ``omega``, ``simp`` or ``exact?`` alone closed it: it is linear
              arithmetic over opaque atoms, a simp lemma, or literally one
              lemma already in Lean's library (gcd(a,b) * lcm(a,b) == a * b,
              mod(a,b) <= a). True, but not new, so it stops here. Mechanical,
              not a judgement. The first enumerative run showed why
              ``exact?`` belongs here: every claim that reached level 5 before
              this rule was a library lemma restated.
``consequence`` ``omega`` derives it from facts already established -- the
              known-results registry and claims proved earlier in the run,
              each instantiated at (a, b) and (b, a). Checked in Lean as the
              theorem ``(∀ a b, F1) → ... → ∀ a b, C``, so no axiom is added.
              True, but implied by what is known, so it stops here.
``bounded``   only the finite statement on the box was proved (by ``decide``,
              checked by the kernel). Still an open conjecture.
``unproved``  nothing closed it. An open conjecture, not a falsehood.
``unavailable`` no Lean found. Never counted as a pass.

``native_decide`` is not used: it adds the axiom ``Lean.ofReduceBool`` and
trusts the compiler, so the strict rule would reject it anyway.
"""

from __future__ import annotations

import functools
import os
import re
import shutil
import subprocess
import tempfile
from dataclasses import dataclass, field
from pathlib import Path

from .domain import Claim, Relation, to_lean

STANDARD_AXIOMS = {"propext", "Classical.choice", "Quot.sound"}
ROUTINE = ("omega", "simp", "exact?")
# Tried in order after ROUTINE; the first to pass is recorded.
PORTFOLIO = (
    "simp_all <;> omega",
    "grind",
    "simp [Nat.gcd_mul_lcm, Nat.min_def, Nat.max_def] <;> omega",
    "first | exact Nat.gcd_mul_lcm a b | exact (Nat.gcd_mul_lcm a b).symm",
    "rcases Nat.eq_zero_or_pos b with h | h <;> simp_all [Nat.mod_lt, Nat.div_add_mod] <;> omega",
    "induction a <;> simp_all <;> omega",
)


@dataclass(frozen=True)
class LeanPolicy:
    bounded_box: int = 20          # decide over [0, 20)^2 when no general proof is found
    heartbeats: int = 200_000
    seconds: int = 60
    max_background: int = 40       # facts offered to the consequence check


@functools.lru_cache(maxsize=None)
def _works(path: str) -> bool:
    """An executable called lean is not enough: an elan shim with no toolchain
    installed exists, but tries to download one and fails."""
    try:
        p = subprocess.run([path, "--version"], capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired):
        return False
    return p.returncode == 0 and p.stdout.startswith("Lean (version 4")


def find_lean() -> str | None:
    """THEORYFORGE_LEAN, then `lean` on PATH, then elan's default location."""
    for cand in (os.environ.get("THEORYFORGE_LEAN"), shutil.which("lean"),
                 str(Path.home() / ".elan" / "bin" / "lean")):
        if cand and Path(cand).is_file() and os.access(cand, os.X_OK) and _works(cand):
            return cand
    return None


def run_lean(source: str, seconds: int, lean: str) -> tuple[str, str]:
    """Check one file. Returns (combined output, 'ok' | 'error' | 'timeout')."""
    with tempfile.TemporaryDirectory() as d:
        path = Path(d) / "Claim.lean"
        path.write_text(source)
        try:
            p = subprocess.run([lean, str(path)], capture_output=True, text=True, timeout=seconds)
        except subprocess.TimeoutExpired:
            return "", "timeout"
    return p.stdout + p.stderr, "ok" if p.returncode == 0 else "error"


def strict_accept(output: str, name: str, start: int, end: int) -> tuple[bool, str]:
    """The audit rule: no error in lines start..end, axioms reported and standard."""
    errs = [int(m.group(1)) for m in re.finditer(r"^[^\n:]*\.lean:(\d+):\d+: error", output, re.M)]
    if any(start <= e <= end for e in errs):
        return False, "Lean error inside the theorem"
    m = re.search(rf"'{re.escape(name)}' depends on axioms: \[(.*?)\]", output, re.S)
    if m:
        ax = {a.strip() for a in m.group(1).replace("\n", " ").split(",") if a.strip()}
        bad = ax - STANDARD_AXIOMS
        return (not bad), ("ok" if not bad else f"non-standard axioms {sorted(bad)}")
    if re.search(rf"'{re.escape(name)}' does not depend on any axioms", output):
        return True, "ok"
    return False, "no axiom report"


def _swap(t):
    if t[0] == "var":
        return ("var", "b" if t[1] == "a" else "a")
    if t[0] == "const":
        return t
    if t[0] == "pow":
        return ("pow", _swap(t[1]), t[2])
    if t[0] == "call":
        return ("call", t[1], _swap(t[2]), _swap(t[3]))
    return (t[0], _swap(t[1]), _swap(t[2]))


def swapped(claim: Claim) -> Claim:
    def sw(r: Relation | None):
        return r and Relation(_swap(r.lhs), r.op, _swap(r.rhs), r.lhs_text, r.rhs_text)
    return Claim(sw(claim.conclusion), sw(claim.hypothesis))


def _div_mod_atoms(t, out: set) -> set:
    """Lean renderings of div/mod by a non-literal: omega reads these as Int
    division and forgets they are non-negative unless told."""
    if t[0] == "call":
        if t[1] in ("div", "mod") and t[3][0] != "const":
            out.add(to_lean(t))
        _div_mod_atoms(t[2], out)
        _div_mod_atoms(t[3], out)
    elif t[0] in ("add", "mul"):
        _div_mod_atoms(t[1], out)
        _div_mod_atoms(t[2], out)
    elif t[0] == "pow":
        _div_mod_atoms(t[1], out)
    return out


def _atoms_of(claims: list[Claim]) -> list[str]:
    out: set = set()
    for c in claims:
        for r in (c.conclusion, c.hypothesis):
            if r:
                _div_mod_atoms(r.lhs, out)
                _div_mod_atoms(r.rhs, out)
    return sorted(out)


NORMALISE = ("try simp only [Nat.mul_comm b a, Nat.gcd_comm b a, Nat.lcm_comm b a, "
             "Nat.max_comm b a, Nat.min_comm b a] at *")


def linear_tactic(claim: Claim, facts: list[Claim] = ()) -> str:
    """omega over opaque atoms, optionally with background facts as hypotheses
    named k0, k1, ... (bound by the statement from :func:`consequence_statement`)."""
    steps = []
    insts = []
    for i, fct in enumerate(facts):
        for tag, inst, args in (("", fct, "a b"), ("s", swapped(fct), "b a")):
            steps.append(f"have f{i}{tag} : {inst.lean_prop()} := k{i} {args}")
            insts.append(inst)
    steps += [f"have := Nat.zero_le ({x})" for x in _atoms_of([claim, *insts])]
    if facts:
        steps.append(NORMALISE)
    steps.append("omega")
    return "; ".join(steps)


def consequence_statement(claim: Claim, facts: list[Claim]) -> str:
    prem = " → ".join(f"(∀ a b : Nat, {f.lean_prop()})" for f in facts)
    return f"{prem} → ∀ a b : Nat, {claim.lean_prop()}"


def general_statement(claim: Claim) -> str:
    return f"∀ a b : Nat, {claim.lean_prop()}"


def bounded_statement(claim: Claim, box: int) -> str:
    c = claim.conclusion.lean()
    body = f"(!decide ({claim.hypothesis.lean()}) || decide ({c}))" if claim.hypothesis \
        else f"decide ({c})"
    return (f"(List.range {box}).all (fun a => (List.range {box}).all "
            f"(fun b => {body})) = true")


def _file(theorems: list[tuple[str, str, str]], heartbeats: int) -> tuple[str, list]:
    lines = [f"set_option maxHeartbeats {heartbeats}", ""]
    spans = []
    for name, stmt, proof in theorems:
        start = len(lines) + 1
        lines += [f"theorem {name} : {stmt} := by", f"  {proof}"]
        spans.append((name, start, len(lines)))
        lines += [f"#print axioms {name}", ""]
    return "\n".join(lines), spans


@dataclass
class FormalResult:
    outcome: str                  # proved | routine | bounded | unproved | unavailable
    passed: bool
    tactic: str | None = None
    lean_source: str | None = None
    detail: dict = field(default_factory=dict)


def _attempt(stmt: str, proof: str, policy: LeanPolicy, lean: str, tag: str) -> dict:
    src, spans = _file([("claim", stmt, proof)], policy.heartbeats)
    out, status = run_lean(src, policy.seconds, lean)
    ok, why = strict_accept(out, *spans[0]) if status != "timeout" else (False, "timeout")
    return {"tactic": tag, "ok": ok, "why": why, "source": src}


def prove(claim: Claim, policy: LeanPolicy = LeanPolicy(),
          background: list[Claim] = ()) -> FormalResult:
    lean = find_lean()
    if lean is None:
        return FormalResult("unavailable", False, detail={
            "reason": "no Lean 4 found (set THEORYFORGE_LEAN or install elan)"})
    stmt = general_statement(claim)
    intro = "intro a b" + (" h" if claim.hypothesis else "")
    attempts = []

    def done(outcome, att, **extra):
        for a in attempts:
            a.pop("source", None)
        return FormalResult(outcome, outcome == "proved", att["tactic"], att.get("source"),
                            {"attempts": attempts, **extra})

    # 1. Routine: closed with no knowledge beyond Lean's library and linear arithmetic.
    #    One file per attempt, so a timeout costs one attempt only.
    for tac in (*ROUTINE, "atoms+omega"):
        proof = f"{intro}; {linear_tactic(claim) if tac == 'atoms+omega' else tac}"
        att = _attempt(stmt, proof, policy, lean, tac)
        attempts.append(att)
        if att["ok"]:
            return done("routine", att)

    # 2. Consequence: follows linearly from facts already established.
    facts = [f for f in background if f.text != claim.text][:policy.max_background]
    if facts:
        names = " ".join(f"k{i}" for i in range(len(facts)))
        proof = f"intro {names} a b{' h' if claim.hypothesis else ''}; {linear_tactic(claim, facts)}"
        att = _attempt(consequence_statement(claim, facts), proof, policy, lean, "consequence")
        attempts.append(att)
        if att["ok"]:
            return done("consequence", att, background=[f.text for f in facts])

    # 3. The portfolio: a proof that needed more than the above.
    for tac in PORTFOLIO:
        att = _attempt(stmt, f"{intro}; {tac}", policy, lean, tac)
        attempts.append(att)
        if att["ok"]:
            return done("proved", att)

    # 4. No general proof: settle for the kernel-checked finite statement.
    bstmt = bounded_statement(claim, policy.bounded_box)
    src, spans = _file([("claim_bounded", bstmt, "decide")], policy.heartbeats * 10)
    out, status = run_lean(src, policy.seconds * 3, lean)
    ok, why = strict_accept(out, *spans[0]) if status != "timeout" else (False, "timeout")
    for a in attempts:
        a.pop("source", None)
    detail = {"attempts": attempts, "bounded_box": policy.bounded_box, "bounded": why}
    if ok:
        return FormalResult("bounded", False, "decide", src, detail)
    return FormalResult("unproved", False, None, None, detail)
