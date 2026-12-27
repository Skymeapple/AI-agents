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
from dataclasses import dataclass, field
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


# --- general proofs with Mathlib ---------------------------------------------
#
# A Lake project in ladder/lean pins Mathlib and proves a library of known
# facts (LadderProofs/Facts.lean) about tau, sigma, phi, omega and rad, stated
# with Mathlib's own definitions. A candidate is then attempted for *every*
# n >= n0: the case n = 1 by evaluation, the rest by nlinarith over the facts.
# One Lean file per batch, because importing Mathlib costs seconds per file.
#
# Anything proved this way is derivable from the fact library by construction:
# a theorem, not a discovery. The pipeline files it as ``proved_from_known``.

MATHLIB_PROJECT = Path(__file__).with_name("lean")

# (lemma, needs n >= 2). Each is proved in LadderProofs/Facts.lean.
FACT_LEMMAS = (
    ("tau_pos", False), ("tau_le", None), ("tau_two", True), ("sigma_ge", False), ("sigma_le", None),
    ("phi_pos", False), ("phi_lt", True), ("phi_le", None), ("omega_pos", True), ("omega_lt_pow", None),
    ("pow_omega_le_rad", None), ("rad_le", False), ("pow_omega_le_tau", False), ("phi_pow_omega", False),
    ("omega_two_mul", None), ("phi_rad", True), ("rad_pow_omega", None), ("sigma_le_half", False),
    # added to settle the survivors of the example run (the omega >= 2 case)
    ("phi_omega_succ", None), ("rad_mul_omega_pow", None), ("tau_rad", False), ("sigma_rad", False),
    ("phi_rad_omega", True), ("rad_phi_omega", True),
)
ONE_VALUES = "simp [mtau, msigma, mphi, momega, mrad]"  # n = 1: every value is computed
LINTER_OFF = "set_option linter.unusedSimpArgs false\n"


def find_mathlib(lean: str | None = None) -> tuple[str, Path] | None:
    """(toolchain bin dir, project dir) if a built Mathlib project is usable, else None."""
    lean = lean or find_lean()
    proj = Path(os.environ.get("LADDER_MATHLIB", MATHLIB_PROJECT))
    if lean is None or not (proj / ".lake" / "packages" / "mathlib").is_dir():
        return None
    try:  # resolve elan shims to the real toolchain, from outside the project
        prefix = subprocess.run([lean, "--print-prefix"], capture_output=True, text=True, timeout=60,
                                cwd=tempfile.gettempdir()).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return None
    want = (proj / "lean-toolchain").read_text().strip().split(":")[-1].lstrip("v")
    bin_dir = Path(prefix) / "bin"
    try:
        ver = subprocess.run([str(bin_dir / "lean"), "--version"], capture_output=True, text=True, timeout=60).stdout
    except OSError:
        return None
    if f"version {want}," not in ver or not (proj / ".lake" / "build" / "lib" / "lean" / "LadderProofs" / "Facts.olean").exists():
        return None
    return str(bin_dir), proj


def _fact_steps() -> list[str]:
    steps = []
    for lem, needs2 in FACT_LEMMAS:
        arg = "" if needs2 is None else (" h2" if needs2 else " (by omega)")
        steps.append(f"have f_{lem} := {lem} n{arg}")
    return steps


# Hints for the prime-power case: products nlinarith would not form itself
# (n (p - 2)^2 >= 0 and the like), needed after clearing the denominators of
# phi = n (p - 1) / p and sigma = (p n - 1) / (p - 1).
_PP_HINTS = ("[mul_nonneg hN (sq_nonneg (P - 2)), mul_nonneg hN (sub_nonneg.2 hP2), "
             "mul_nonneg (sub_nonneg.2 hP2) (sub_nonneg.2 hP2), mul_nonneg hN hN]")

# The prime-power case (omega(n) = 1, so n = p^k): `prime_power_facts` gives
# rad = p and phi, sigma exactly in terms of n and p, and splits k = 1 (n = p,
# tau = 2) from k >= 2 (p^2 <= n, tau >= 3). The goal then has no arithmetic
# functions left, only n, p and tau.
_PRIME_POWER = [
    "obtain ⟨p, hp2, hpn, hrad, hphi, hsig, htau, htau2, hsplit⟩ := prime_power_facts n h2 hw",
    "try rw [hw]", "try rw [hrad]", "try simp only [pow_one]",
    "have hD : (p : ℤ) * ((mtau n : ℕ) : ℤ) ≤ (n : ℤ) + p := by exact_mod_cast htau",
    "have hD2 : (2 : ℤ) ≤ ((mtau n : ℕ) : ℤ) := by exact_mod_cast htau2",
    "have hP2 : (2 : ℤ) ≤ (p : ℤ) := by exact_mod_cast hp2",
    "have hPN : (p : ℤ) ≤ (n : ℤ) := by exact_mod_cast hpn",
    "have hsplit' : (((mtau n : ℕ) : ℤ) = 2 ∧ (n : ℤ) = p) ∨ ((3 : ℤ) ≤ ((mtau n : ℕ) : ℤ) ∧ (p : ℤ) * p ≤ n) := by",
    "  rcases hsplit with ⟨a, b⟩ | ⟨a, b⟩",
    "  · left; exact ⟨by exact_mod_cast a, by exact_mod_cast b⟩",
    "  · right; exact ⟨by exact_mod_cast a, by exact_mod_cast b⟩",
    "clear hsplit htau htau2 hpn hp2 hrad hw",
    "generalize ((mphi n : ℕ) : ℤ) = F at *",
    "generalize ((msigma n : ℕ) : ℤ) = S at *",
    "generalize ((mtau n : ℕ) : ℤ) = D at *",
    "generalize (p : ℤ) = P at *",
    "have hN : (0 : ℤ) ≤ (n : ℤ) := by omega",
    "generalize (n : ℤ) = N at *",
    "have hF1 : F ≤ N - 1 := by nlinarith",
    "have hF2 : N ≤ 2 * F := by nlinarith",
    "have hS1 : N + 1 ≤ S := by nlinarith",
    "have hS2 : S ≤ 2 * N - 1 := by nlinarith",
    "rcases hsplit' with ⟨hD', hNP⟩ | ⟨hD3, hPP⟩",
    "· subst hD' hNP",  # P is replaced by N
    "  have hF : F = N - 1 := by nlinarith",
    "  have hS : S = N + 1 := by nlinarith",
    "  subst hF hS",
    "  first | nlinarith " + _PP_HINTS.replace("P", "N").replace("hN2", "hP2"),
    "· first | nlinarith " + _PP_HINTS
    + " | nlinarith [mul_le_mul_of_nonneg_left hPN (by positivity : (0:ℤ) ≤ D)]",
]


def mathlib_theorem(c: Conjecture, name: str, strategy: str = "facts") -> str:
    """Lean source of one attempt to prove c for every n >= n0.

    "facts": nlinarith over the fact library. "split": separately for prime
    powers (exact values, see _PRIME_POWER) and for omega(n) >= 2 (the fact
    library plus omega >= 2).
    """
    prop = c.lean_prop(prefix="m")
    if strategy == "facts":
        steps = _fact_steps() + ["zify at *", "first | nlinarith | linarith | positivity"]
    elif strategy == "split":
        steps = (["rcases omega_cases n h2 with hw | hw"]
                 + ["· " + _PRIME_POWER[0]] + ["  " + x for x in _PRIME_POWER[1:]]
                 + ["· " + "; ".join(_fact_steps()),
                    "  have hw' : (2 : ℤ) ≤ ((momega n : ℕ) : ℤ) := by exact_mod_cast hw",
                    "  zify at *", "  first | nlinarith | linarith"])
    else:
        raise ValueError(strategy)
    body = f"theorem {name} (n : ℕ) (hn : {c.n0} ≤ n) : {prop} := by\n"
    if c.n0 <= 1:
        body += ("  rcases Nat.lt_or_ge n 2 with h2 | h2\n"
                 f"  · interval_cases n <;> {ONE_VALUES} <;> norm_num\n"
                 "  · " + "\n    ".join(steps) + "\n")
    else:
        body += "  have h2 : 2 ≤ n := by omega\n  " + "\n  ".join(steps) + "\n"
    return body


@dataclass
class MathlibBatch:
    proved: dict[str, bool]
    sources: dict[str, str]
    seconds: float
    detail: str = ""
    strategy: dict[str, str] = field(default_factory=dict)  # key -> strategy that proved it


def mathlib_batch(cands: list[Conjecture], timeout: float = 900.0, heartbeats: int = 400000,
                  strategy: str = "facts") -> MathlibBatch | None:
    """Try every candidate for all n in one Lean file. None if Mathlib is not set up."""
    found = find_mathlib()
    if found is None or not cands:
        return None if found is None else MathlibBatch({}, {}, 0.0)
    bin_dir, proj = found
    head = "import LadderProofs.Facts\nopen Ladder\n" + LINTER_OFF + "\n"
    lines = head.count("\n")
    spans, sources, chunks = {}, {}, []
    for i, c in enumerate(cands):
        name = f"conj_{c.key}"
        thm = f"set_option maxHeartbeats {heartbeats} in\n" + mathlib_theorem(c, name, strategy) + f"#print axioms {name}\n\n"
        start = lines + 1
        lines += thm.count("\n")
        spans[c.key] = (start, lines, name)
        sources[c.key] = head + thm
        chunks.append(thm)
    t0 = time.monotonic()
    env = {**os.environ, "PATH": bin_dir + os.pathsep + os.environ.get("PATH", "")}
    with tempfile.TemporaryDirectory() as d:
        f = Path(d) / "Batch.lean"
        f.write_text(head + "".join(chunks))
        try:
            p = subprocess.run([str(Path(bin_dir) / "lake"), "env", "lean", str(f)], capture_output=True, text=True,
                               timeout=timeout, cwd=proj, env=env)
            out = p.stdout + p.stderr
        except subprocess.TimeoutExpired:
            return MathlibBatch({c.key: False for c in cands}, sources, time.monotonic() - t0, "timeout")
    err_lines = [int(m) for m in __import__("re").findall(r"Batch\.lean:(\d+):\d+: error", out)]
    proved = {}
    for key, (a, b, name) in spans.items():
        ax = __import__("re").search(rf"'{name}' depends on axioms: \[([^\]]*)\]", out)
        clean = ax is not None and not any(x in ax.group(1) for x in BAD_AXIOMS)
        no_axioms = f"'{name}' does not depend on any axioms" in out
        proved[key] = (clean or no_axioms) and not any(a <= e <= b for e in err_lines)
    return MathlibBatch(proved, sources, time.monotonic() - t0, out[-3000:],
                        {k: strategy for k, v in proved.items() if v})


def mathlib_prove(cands: list[Conjecture], timeout: float = 1800.0) -> MathlibBatch | None:
    """The fact library first; what it leaves unproved is tried again by "split"."""
    first = mathlib_batch(cands, timeout)
    if first is None:
        return None
    rest = [c for c in cands if not first.proved.get(c.key)]
    if not rest:
        return first
    second = mathlib_batch(rest, timeout, strategy="split")
    for c in rest:
        first.proved[c.key] = second.proved[c.key]
        if second.proved[c.key]:
            first.sources[c.key] = second.sources[c.key]
            first.strategy[c.key] = "split"
    first.seconds += second.seconds
    first.detail += second.detail
    return first
