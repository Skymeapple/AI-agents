"""Level 3: the Lean 4 kernel checks the claim, independently of the Python code.

Two Lean runs per candidate, both on self-contained core Lean (no Mathlib):

1. **General proof attempt.** ``∀ n, n0 ≤ n → stmt`` with a fixed tactic
   battery (``omega``, ``grind``, unfolding then ``omega``). This rarely
   succeeds for number-theoretic statements without Mathlib; when it does the
   result is a theorem for *every* n.
2. **Bounded certificate.** ``∀ n, n < N → n0 ≤ n → stmt``, proved by having
   the kernel evaluate a Boolean checker (``decide +kernel``) and lifting it
   with a soundness lemma. This does not extend the range beyond what L2
   checked; what it adds is independence: the definitions of tau, sigma, phi,
   omega and rad are re-implemented in Lean, so a bug in the Python sieve, the
   expression evaluator or numpy cannot produce a pass.

After each run ``#print axioms`` is inspected: a proof that rests on
``sorryAx`` or on compiler trust (``Lean.ofReduceBool``) is not accepted.

Outcomes, strongest first: ``proved_general``, ``certified_bounded``,
``refuted_by_lean`` (Lean evaluated the statement as false: Python and Lean
disagree, which is itself a finding), ``failed`` (error or timeout -- never
treated as a pass) and ``unavailable`` (no Lean binary).
"""

from __future__ import annotations

import os
import shutil
import subprocess
import tempfile
import time
from dataclasses import dataclass
from pathlib import Path

from .conjecture import Conjecture

PRELUDE = r"""
def nt_sigmaAux (n : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => nt_sigmaAux n k + (if n % (k+1) = 0 then k+1 else 0)
def nt_tauAux (n : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => nt_tauAux n k + (if n % (k+1) = 0 then 1 else 0)
def nt_phiAux (n : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => nt_phiAux n k + (if Nat.gcd (k+1) n = 1 then 1 else 0)
def nt_sigma (n : Nat) : Nat := nt_sigmaAux n n
def nt_tau (n : Nat) : Nat := nt_tauAux n n
def nt_phi (n : Nat) : Nat := nt_phiAux n n
def nt_omegaAux (n : Nat) : Nat → Nat
  | 0 => 0
  | k+1 => nt_omegaAux n k + (if n % (k+1) = 0 then (if nt_tau (k+1) = 2 then 1 else 0) else 0)
def nt_radAux (n : Nat) : Nat → Nat
  | 0 => 1
  | k+1 => nt_radAux n k * (if n % (k+1) = 0 then (if nt_tau (k+1) = 2 then k+1 else 1) else 1)
def nt_omega (n : Nat) : Nat := nt_omegaAux n n
def nt_rad (n : Nat) : Nat := nt_radAux n n
def nt_allBelow (P : Nat → Bool) : Nat → Bool
  | 0 => true
  | k+1 => nt_allBelow P k && P k
theorem nt_allBelow_sound (P : Nat → Bool) :
    ∀ N, nt_allBelow P N = true → ∀ n, n < N → P n = true := by
  intro N; induction N with
  | zero => intro _ n h; omega
  | succ k ih =>
    intro h n hn; simp [nt_allBelow] at h
    rcases Nat.lt_succ_iff_lt_or_eq.mp hn with h' | h'
    · exact ih h.1 n h'
    · subst h'; exact h.2
"""

GENERAL_TACTICS = (
    "omega",
    "grind",
    "(simp only [nt_sigma, nt_tau, nt_phi, nt_omega, nt_rad] at *; omega)",
    "(simp only [nt_sigma, nt_tau, nt_phi, nt_omega, nt_rad] at *; grind)",
)
BAD_AXIOMS = ("sorryAx", "Lean.ofReduceBool", "Lean.trustCompiler")


def _runs(lean: str) -> bool:
    try:
        p = subprocess.run([lean, "--version"], capture_output=True, text=True, timeout=30)
    except (OSError, subprocess.TimeoutExpired):
        return False
    return p.returncode == 0 and "Lean (version 4" in p.stdout


def find_lean() -> str | None:
    """LADDER_LEAN, then ``lean`` on PATH, then the elan default -- the first that runs."""
    for cand in (os.environ.get("LADDER_LEAN"), shutil.which("lean"), str(Path.home() / ".elan" / "bin" / "lean")):
        if cand and Path(cand).exists() and _runs(cand):
            return cand
    return None


@dataclass
class LeanResult:
    status: str
    bound: int = 0
    general: bool = False
    detail: str = ""
    seconds: float = 0.0
    lean_source: str = ""

    @property
    def passed(self) -> bool:
        return self.status in ("proved_general", "certified_bounded")

    def to_dict(self) -> dict:
        d = self.__dict__.copy()
        d["passed"] = self.passed
        return d


def general_source(c: Conjecture) -> str:
    tactics = " | ".join(GENERAL_TACTICS)
    return (
        PRELUDE
        + f"\ntheorem conj_general : ∀ n : Nat, {c.n0} ≤ n → {c.lean_prop()} := by\n"
        + f"  intro n hn\n  first | {tactics}\n"
        + "#print axioms conj_general\n"
    )


def bounded_source(c: Conjecture, bound: int) -> str:
    prop = c.lean_prop()
    return (
        PRELUDE
        + f"\ndef conj_P (n : Nat) : Bool := decide (n < {c.n0} ∨ {prop})\n"
        + "set_option maxRecDepth 200000 in\n"
        + f"theorem conj_cert : nt_allBelow conj_P {bound} = true := by decide +kernel\n"
        + f"theorem conj_bounded : ∀ n : Nat, n < {bound} → {c.n0} ≤ n → {prop} := by\n"
        + "  intro n hN h0\n"
        + f"  rcases of_decide_eq_true (nt_allBelow_sound conj_P {bound} conj_cert n hN) with h | h\n"
        + "  · omega\n  · exact h\n"
        + "#print axioms conj_bounded\n"
    )


def _run(lean: str, source: str, timeout: float) -> tuple[bool, str, float]:
    t0 = time.monotonic()
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "Conj.lean"
        f.write_text(source)
        try:
            p = subprocess.run([lean, str(f)], capture_output=True, text=True, timeout=timeout)
        except subprocess.TimeoutExpired:
            return False, "timeout", time.monotonic() - t0
    out = (p.stdout + p.stderr).strip()
    ok = p.returncode == 0 and "error" not in out and not any(a in out for a in BAD_AXIOMS)
    return ok, out, time.monotonic() - t0


def check(c: Conjecture, bound: int = 120, timeout: float = 120.0, lean: str | None = None) -> LeanResult:
    lean = lean or find_lean()
    if lean is None:
        return LeanResult("unavailable", detail="no Lean 4 binary found (set LADDER_LEAN)")
    ok, out, s1 = _run(lean, general_source(c), timeout)
    if ok:
        return LeanResult("proved_general", bound=0, general=True, detail=out[-2000:], seconds=s1,
                          lean_source=general_source(c))
    src = bounded_source(c, bound)
    ok, out2, s2 = _run(lean, src, timeout)
    if ok:
        return LeanResult("certified_bounded", bound=bound, detail=out2[-2000:], seconds=s1 + s2, lean_source=src)
    if "is false" in out2:
        return LeanResult("refuted_by_lean", bound=bound, detail=out2[-2000:], seconds=s1 + s2, lean_source=src)
    return LeanResult("failed", bound=bound, detail=out2[-2000:], seconds=s1 + s2, lean_source=src)
