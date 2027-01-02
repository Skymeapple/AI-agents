import Mathlib

/-! Comparator challenge for `GAOStudy.BorsukBridge`: statements verbatim, main theorems with `sorry`. -/

/-!
# Borsuk's conjecture fails in dimension 9: OpenAI's set refutes the registry's statement

OpenAI, `openai/math/lean/ComparatorChallenges/BorsukNine.lean`, `main_theorem`. The set `S` of
rank-one projectors `uuᵀ` (`‖u‖ = 1`, `u ∈ ℝ⁴`) in `ℝ^{4×4}`:
* is compact and has diameter `√2`;
* lies in the trace-one symmetric matrices;
* cannot be covered by `10` subsets of diameter `< √2`.

formal-conjectures, `Wikipedia/BorsukConjecture.lean` (commit `017f9f7`, marked solved citing
OpenAI): `borsuk_conjecture : ¬ ∀ n, 4 ≤ n → n ≤ 62 → BorsukConjecture n`. Here
`BorsukConjecture n` says every bounded nontrivial `s ⊆ ℝⁿ` has a cover by `n + 1` sets of strictly
smaller extended diameter.

The bridge maps `S` into `ℝ⁹` with nine explicit coordinates:
* `√2·Aᵢⱼ` for each `i < j`;
* three Helmert contrasts of the diagonal.

On differences of symmetric trace-one matrices this map preserves distances (`dist_coords`), so
the image is a bounded nontrivial subset of `ℝ⁹` with no 10-set Borsuk cover. Hence
`BorsukConjecture 9` fails.
-/

open Metric Bornology

namespace GAOStudy.BorsukBridge

/- OpenAI, verbatim. -/
namespace OAI

abbrev Vector4 := EuclideanSpace ℝ (Fin 4)
abbrev Matrix4 := EuclideanSpace ℝ (Fin 4 × Fin 4)

def projector (u : Vector4) : Matrix4 :=
  WithLp.toLp 2 (fun ij => u ij.1 * u ij.2)

def projectorSet : Set Matrix4 :=
  projector '' {u : Vector4 | ‖u‖ = 1}

def traceOneSymmetric : Set Matrix4 :=
  {A | (∀ i j : Fin 4, A (i, j) = A (j, i)) ∧ ∑ i : Fin 4, A (i, i) = 1}

def HasTenSmallCover : Prop :=
  ∃ C : Fin 10 → Set Matrix4,
    (∀ i, C i ⊆ projectorSet) ∧
    projectorSet ⊆ ⋃ i, C i ∧
    ∀ i, Metric.diam (C i) < Real.sqrt 2

def MainTheorem : Prop :=
    IsCompact projectorSet ∧
    projectorSet ⊆ traceOneSymmetric ∧
    Metric.diam projectorSet = Real.sqrt 2 ∧
    ¬ HasTenSmallCover

end OAI

/- formal-conjectures, verbatim (with the registry's `ℝ^n` notation). -/
namespace FC

local notation "ℝ^" n:65 => EuclideanSpace ℝ (Fin n)

variable {E : Type*} [PseudoEMetricSpace E]

def HasBorsukCover (k : ℕ) (s : Set E) : Prop :=
  ∃ c : Fin k → Set E, s ⊆ ⋃ i, c i ∧ ∀ i, ediam (c i) < ediam s

def BorsukConjecture (n : ℕ) : Prop :=
  ∀ s : Set (ℝ^n), IsBounded s → s.Nontrivial → HasBorsukCover (n + 1) s

end FC

open OAI

/-- OpenAI's set refutes Borsuk's conjecture in dimension 9. The statement is the registry's
`borsuk_conjecture.not_nine`, word for word. -/
theorem fc_borsuk_not_nine_of_oai (h : OAI.MainTheorem) : ¬ FC.BorsukConjecture 9 := sorry

/-- The registry's `borsuk_conjecture`, word for word. -/
theorem fc_borsuk_of_oai (h : OAI.MainTheorem) :
    ¬ ∀ n, 4 ≤ n → n ≤ 62 → FC.BorsukConjecture n := sorry

end GAOStudy.BorsukBridge

