import Mathlib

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

/-- Nine coordinates for symmetric matrices: scaled off-diagonal entries and Helmert contrasts of
the diagonal. -/
noncomputable def coords (A : Matrix4) : EuclideanSpace ℝ (Fin 9) :=
  WithLp.toLp 2 ![Real.sqrt 2 * A (0, 1), Real.sqrt 2 * A (0, 2), Real.sqrt 2 * A (0, 3),
    Real.sqrt 2 * A (1, 2), Real.sqrt 2 * A (1, 3), Real.sqrt 2 * A (2, 3),
    (A (0, 0) - A (1, 1)) / Real.sqrt 2,
    (A (0, 0) + A (1, 1) - 2 * A (2, 2)) / Real.sqrt 6,
    (A (0, 0) + A (1, 1) + A (2, 2) - 3 * A (3, 3)) / Real.sqrt 12]

theorem dist_coords {A B : Matrix4} (hA : A ∈ traceOneSymmetric) (hB : B ∈ traceOneSymmetric) :
    dist (coords A) (coords B) = dist A B := by
  obtain ⟨sA, tA⟩ := hA
  obtain ⟨sB, tB⟩ := hB
  rw [EuclideanSpace.dist_eq, EuclideanSpace.dist_eq]
  congr 1
  simp only [coords, Fin.sum_univ_succ, Fin.sum_univ_zero, Fintype.sum_prod_type,
    Real.dist_eq, sq_abs, PiLp.toLp_apply, Matrix.cons_val_zero,
    Matrix.cons_val_succ, Fin.succ_zero_eq_one, Fin.succ_one_eq_two] at tA tB ⊢
  have h3 : (Fin.succ 2 : Fin 4) = 3 := rfl
  simp only [h3, add_zero] at tA tB ⊢
  have k2 : ∀ a b : ℝ, (Real.sqrt 2 * a - Real.sqrt 2 * b) ^ 2 = 2 * (a - b) ^ 2 := by
    intro a b; rw [← mul_sub, mul_pow, Real.sq_sqrt (by norm_num)]
  have kd : ∀ c a b : ℝ, 0 ≤ c → (a / Real.sqrt c - b / Real.sqrt c) ^ 2 = (a - b) ^ 2 / c := by
    intro c a b hc; rw [← sub_div, div_pow, Real.sq_sqrt hc]
  rw [k2, k2, k2, k2, k2, k2, kd 2 _ _ (by norm_num), kd 6 _ _ (by norm_num),
    kd 12 _ _ (by norm_num)]
  rw [sA 1 0, sA 2 0, sA 3 0, sA 2 1, sA 3 1, sA 3 2, sB 1 0, sB 2 0, sB 3 0, sB 2 1, sB 3 1,
    sB 3 2]
  have e3A : A (3, 3) = 1 - A (0, 0) - A (1, 1) - A (2, 2) := by linarith
  have e3B : B (3, 3) = 1 - B (0, 0) - B (1, 1) - B (2, 2) := by linarith
  rw [e3A, e3B]
  ring

/-- OpenAI's set refutes Borsuk's conjecture in dimension 9. The statement is the registry's
`borsuk_conjecture.not_nine`, word for word. -/
theorem fc_borsuk_not_nine_of_oai (h : OAI.MainTheorem) : ¬ FC.BorsukConjecture 9 := by
  intro h9
  obtain ⟨hcpt, hsub, hdiam, hnot⟩ := h
  set S := projectorSet
  have hed : ∀ x ∈ S, ∀ y ∈ S, edist (coords x) (coords y) = edist x y := by
    intro x hx y hy
    rw [edist_dist, edist_dist, dist_coords (hsub hx) (hsub hy)]
  set T := coords '' S
  have hT : ediam T = ediam S := by
    apply le_antisymm
    · exact ediam_image_le_iff.2 fun x hx y hy => (hed x hx y hy).le.trans
        (edist_le_ediam_of_mem hx hy)
    · exact ediam_le_iff.2 fun x hx y hy => (hed x hx y hy) ▸
        edist_le_ediam_of_mem (Set.mem_image_of_mem _ hx) (Set.mem_image_of_mem _ hy)
  have hSb : IsBounded S := hcpt.isBounded
  have hSdiam : ediam S = ENNReal.ofReal (Real.sqrt 2) := by
    rw [← hdiam, diam, ENNReal.ofReal_toReal (isBounded_iff_ediam_ne_top.1 hSb)]
  have hTb : IsBounded T := isBounded_iff_ediam_ne_top.2 (hT ▸ isBounded_iff_ediam_ne_top.1 hSb)
  have hSnt : S.Nontrivial := by
    by_contra hns
    rw [Set.not_nontrivial_iff] at hns
    have := diam_subsingleton hns
    rw [hdiam] at this
    exact absurd this (by positivity)
  have hTnt : T.Nontrivial := by
    obtain ⟨x, hx, y, hy, hxy⟩ := hSnt
    refine ⟨coords x, Set.mem_image_of_mem _ hx, coords y, Set.mem_image_of_mem _ hy, ?_⟩
    intro he
    apply hxy
    have := dist_coords (hsub hx) (hsub hy)
    rw [he, dist_self] at this
    exact dist_eq_zero.1 this.symm
  obtain ⟨c, hcover, hsmall⟩ := h9 T hTb hTnt
  apply hnot
  refine ⟨fun i => S ∩ coords ⁻¹' c i, fun i => Set.inter_subset_left, ?_, fun i => ?_⟩
  · intro x hx
    obtain ⟨i, hi⟩ := Set.mem_iUnion.1 (hcover (Set.mem_image_of_mem _ hx))
    exact Set.mem_iUnion.2 ⟨i, hx, hi⟩
  · have hle : ediam (S ∩ coords ⁻¹' c i) ≤ ediam (c i) :=
      ediam_le_iff.2 fun x hx y hy => (hed x hx.1 y hy.1) ▸ edist_le_ediam_of_mem hx.2 hy.2
    have hlt : ediam (S ∩ coords ⁻¹' c i) < ENNReal.ofReal (Real.sqrt 2) := by
      rw [← hSdiam, ← hT]
      exact lt_of_le_of_lt hle (hsmall i)
    exact ENNReal.toReal_lt_of_lt_ofReal hlt

/-- The registry's `borsuk_conjecture`, word for word. -/
theorem fc_borsuk_of_oai (h : OAI.MainTheorem) :
    ¬ ∀ n, 4 ≤ n → n ≤ 62 → FC.BorsukConjecture n := fun hall =>
  fc_borsuk_not_nine_of_oai h (hall 9 (by norm_num) (by norm_num))

end GAOStudy.BorsukBridge
