import Mathlib

/-!
# Emergence measures on random maps: formal statements

Source: "人类知识的大问题图谱", sections "深度试跑", "补充：单次实现的随机映射"
and "EM-04 第 1 轮". This file holds the definitions and the statements, as `Prop`s. `Challenge.lean`
asserts each one with `sorry`; `Solution.lean` proves those that are proved;
`Tests.lean` checks the definitions.

A system is a map `f : Fin n → Fin n`. A coarse-graining is a labelling
`p : Fin n → Fin n`; two states are in the same block iff they get the same label.
-/

namespace Emergence

open Finset

section Deterministic

variable {n : ℕ}

/-- "精确可约": states in one block are sent into one block. -/
def Exact (f p : Fin n → Fin n) : Prop :=
  ∀ x y, p x = p y → p (f x) = p (f y)

/-- The labels in use, one per block. -/
def blocks (p : Fin n → Fin n) : Finset (Fin n) := univ.image p

/-- In-degree of block `b` in the macro map: how many blocks are sent to `b`.
With `p = id` this is the in-degree `d_b` of the state `b`. -/
def indeg (f p : Fin n → Fin n) (b : Fin n) : ℕ :=
  #((univ.filter fun x => p (f x) = b).image p)

/-- Effective information of the macro map, `log₂ k − (1/k) Σ_b D_b log₂ D_b`.
`EI f id` is the micro-level value `log₂ n − (1/n) Σ_y d_y log₂ d_y`. -/
noncomputable def EI (f p : Fin n → Fin n) : ℝ :=
  Real.logb 2 #(blocks p) -
    (∑ b, (indeg f p b : ℝ) * Real.logb 2 (indeg f p b)) / #(blocks p)

/-- Normalised effectiveness `EI / log₂ k` (CE 2.0 "determinism + specificity − 1"
for a deterministic map). With one block this is `0 / 0 = 0` in Lean. -/
noncomputable def eff (f p : Fin n → Fin n) : ℝ :=
  EI f p / Real.logb 2 #(blocks p)

/-- EI emergence: some exact coarse-graining scores strictly above the micro level. -/
def EIEmergent (f : Fin n → Fin n) : Prop :=
  ∃ p, Exact f p ∧ EI f id < EI f p

/-- Normalised emergence: the micro level is below full score 1 and some exact
coarse-graining reaches it. -/
def NormEmergent (f : Fin n → Fin n) : Prop :=
  eff f id < 1 ∧ ∃ p, Exact f p ∧ eff f p = 1

/-- Transition matrix of `f`. -/
def transMatrix (f : Fin n → Fin n) : Matrix (Fin n) (Fin n) ℚ :=
  fun x y => if f x = y then 1 else 0

/-- "清晰涌现" of the singular-value method: the transition matrix is rank deficient. -/
def ClearEmergent (f : Fin n → Fin n) : Prop :=
  (transMatrix f).rank < n

open Classical in
/-- Number of maps on `n` states with a given property. -/
noncomputable def count (n : ℕ) (P : (Fin n → Fin n) → Prop) : ℕ :=
  #(univ.filter P)

/-- Singular-value method: the fraction is exactly `1 − n!/nⁿ`. -/
def ClearCountStatement : Prop :=
  ∀ n : ℕ, count n ClearEmergent = n ^ n - n.factorial

/-- Normalised measure: the fraction is exactly `1 − 1/n − n!/nⁿ`, for `n ≥ 2`. -/
def NormCountStatement : Prop :=
  ∀ n : ℕ, 2 ≤ n → count n NormEmergent + n ^ (n - 1) + n.factorial = n ^ n

/-- Finite version of `NormCountStatement`. -/
def NormCountUpTo (N : ℕ) : Prop :=
  ∀ n : ℕ, 2 ≤ n → n ≤ N → count n NormEmergent + n ^ (n - 1) + n.factorial = n ^ n

/-- The exhaustive table of EI emergence, n = 3 … 7. -/
def EITableStatement : Prop :=
  count 3 EIEmergent = 12 ∧ count 4 EIEmergent = 120 ∧ count 5 EIEmergent = 1680 ∧
    count 6 EIEmergent = 33750 ∧ count 7 EIEmergent = 590226

/-- "趋于 1": the fraction of maps with EI emergence tends to 1. -/
def EILimitStatement : Prop :=
  Filter.Tendsto (fun n : ℕ => (count n EIEmergent : ℝ) / (n : ℝ) ^ n)
    Filter.atTop (nhds 1)

/-- The numerical condition in "证明要点": `3 log₂ 3 − 2 > log₂ e + 0.827`. -/
def NumericStatement : Prop :=
  3 * Real.logb 2 3 - 2 > Real.logb 2 (Real.exp 1) + 0.827

end Deterministic

section LikelihoodRatio

variable {n : ℕ}

/-- A colour as a sign. -/
def sgn (b : Bool) : ℚ := if b then 1 else -1

/-- Unconstrained likelihood ratio, averaged over all 2-colourings:
`2⁻ⁿ Σ_σ Π_x (1 − r σ_x σ_{f x})`. -/
def lam (f : Fin n → Fin n) (r : ℚ) : ℚ :=
  (∑ s : Fin n → Bool, ∏ x, (1 - r * sgn (s x) * sgn (s (f x)))) / 2 ^ n

/-- `x` lies on a cycle of `f` and is the least point of that cycle. -/
def IsCycleRep (f : Fin n → Fin n) (x : Fin n) : Prop :=
  (∃ k ∈ Icc 1 n, f^[k] x = x) ∧ ∀ k ∈ range n, x ≤ f^[k] x

instance (f : Fin n → Fin n) : DecidablePred (IsCycleRep f) := fun _ =>
  inferInstanceAs (Decidable (_ ∧ _))

/-- Number of points on the forward orbit of `x`; for `x` on a cycle, its length. -/
def orbitLen (f : Fin n → Fin n) (x : Fin n) : ℕ :=
  #((range n).image fun k => f^[k] x)

/-- `Π_cycles (1 + (−r)^L)`. -/
def cycleProd (f : Fin n → Fin n) (r : ℚ) : ℚ :=
  ∏ x ∈ univ.filter (IsCycleRep f), (1 + (-r) ^ orbitLen f x)

/-- "恒等式": the averaged likelihood ratio depends only on the cycle lengths. -/
def LamStatement : Prop :=
  ∀ (n : ℕ) (f : Fin n → Fin n) (r : ℚ), lam f r = cycleProd f r

/-- Finite version of `LamStatement`. -/
def LamUpTo (N : ℕ) : Prop :=
  ∀ n ≤ N, ∀ (f : Fin n → Fin n) (r : ℚ), lam f r = cycleProd f r

end LikelihoodRatio

section Noisy

/-- Effective information of a transition kernel under the uniform intervention:
`(1/N) Σ_x Σ_y P x y · log₂ (P x y / p̄ y)` with `p̄ y = (1/N) Σ_x P x y`. -/
noncomputable def EIs {α : Type} [Fintype α] (P : α → α → ℝ) : ℝ :=
  (∑ x, ∑ y, P x y * Real.logb 2 (P x y / ((∑ z, P z y) / Fintype.card α))) /
    Fintype.card α

/-- Normalised effectiveness of a kernel. -/
noncomputable def effS {α : Type} [Fintype α] (P : α → α → ℝ) : ℝ :=
  EIs P / Real.logb 2 (Fintype.card α)

/-- EM-04 minimal case: `2m` states in two blocks `Bool × Fin m`. With probability
`1 − ε` jump to a uniform state of the other block, with probability `ε` to a
uniform state. -/
noncomputable def microK (m : ℕ) (ε : ℝ) : Bool × Fin m → Bool × Fin m → ℝ :=
  fun x y => ε / (2 * m) + if x.1 ≠ y.1 then (1 - ε) / m else 0

/-- The two-block macro chain of `microK`. -/
noncomputable def macroK (ε : ℝ) : Bool → Bool → ℝ :=
  fun a b => ε / 2 + if a ≠ b then 1 - ε else 0

/-- Binary entropy in bits. -/
noncomputable def h2 (q : ℝ) : ℝ := Real.binEntropy q / Real.log 2

/-- E1: the macro and micro levels have the same EI. -/
def E1Statement : Prop :=
  ∀ (m : ℕ) (ε : ℝ), 1 ≤ m → 0 ≤ ε → ε ≤ 1 → EIs (macroK ε) = EIs (microK m ε)

/-- E2: the CE 2.0 gain is `(1 − h(ε/2)) (1 − 1/log₂ n)` with `n = 2m`. -/
def E2Statement : Prop :=
  ∀ (m : ℕ) (ε : ℝ), 1 ≤ m → 0 ≤ ε → ε ≤ 1 →
    effS (macroK ε) - effS (microK m ε) =
      (1 - h2 (ε / 2)) * (1 - 1 / Real.logb 2 (2 * m))

/-- E2, second half: the gain is positive for every `ε < 1` (needs `n > 2`). -/
def E2PosStatement : Prop :=
  ∀ (m : ℕ) (ε : ℝ), 2 ≤ m → 0 ≤ ε → ε < 1 →
    0 < effS (macroK ε) - effS (microK m ε)

end Noisy

end Emergence
