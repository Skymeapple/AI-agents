import Mathlib.Analysis.Normed.Operator.BanachSteinhaus
import Mathlib.Topology.ContinuousMap.ZeroAtInfty
import Mathlib.Analysis.RCLike.Basic
import Mathlib.Analysis.Normed.Group.InfiniteSum
import Mathlib.Analysis.Normed.Group.FunctionSeries

/-! # The Silverman–Toeplitz theorem -/

open Filter Topology Set
open scoped ZeroAtInfty

namespace Thousand.SilvermanToeplitz

variable {𝕜 : Type*} [RCLike 𝕜]

/-- The matrix `a` sends every convergent sequence to a sequence with the same limit: for a convergent sequence `s` with
limit `l` the series `∑ j, a i j * s j` converge (as limits of their partial sums), and their sums `σ i` tend to `l`. -/
def IsRegular (a : ℕ → ℕ → 𝕜) : Prop :=
  ∀ (s : ℕ → 𝕜) (l : 𝕜), Tendsto s atTop (𝓝 l) → ∃ σ : ℕ → 𝕜,
    (∀ i, Tendsto (fun N => ∑ j ∈ Finset.range N, a i j * s j) atTop (𝓝 (σ i))) ∧ Tendsto σ atTop (𝓝 l)

/-- The partial sums as functionals on the space of null sequences. -/
noncomputable def partialSum (b : ℕ → 𝕜) (N : ℕ) : C₀(ℕ, 𝕜) →L[𝕜] 𝕜 :=
  LinearMap.mkContinuous
    { toFun := fun s => ∑ j ∈ Finset.range N, b j * s j
      map_add' := fun s t => by simp [mul_add, Finset.sum_add_distrib]
      map_smul' := fun c s => by simp [Finset.mul_sum, mul_left_comm] }
    (∑ j ∈ Finset.range N, ‖b j‖) fun s => by
      change ‖∑ j ∈ Finset.range N, b j * s j‖ ≤ _
      refine (norm_sum_le _ _).trans ?_
      rw [Finset.sum_mul]
      refine Finset.sum_le_sum fun j _ => ?_
      rw [norm_mul]
      exact mul_le_mul_of_nonneg_left ((s.toBCF.norm_coe_le_norm j).trans (ZeroAtInftyContinuousMap.norm_toBCF_eq_norm (f := s)).le) (norm_nonneg _)

lemma partialSum_apply (b : ℕ → 𝕜) (N : ℕ) (s : C₀(ℕ, 𝕜)) : partialSum b N s = ∑ j ∈ Finset.range N, b j * s j := rfl

lemma tendsto_c0 (s : C₀(ℕ, 𝕜)) : Tendsto s atTop (𝓝 0) := by
  have h := s.zero_at_infty'
  rw [Filter.cocompact_eq_cofinite, Nat.cofinite_eq_atTop] at h; exact h

/-- A finitely supported null sequence. -/
noncomputable def cut (c : ℕ → 𝕜) (N : ℕ) : C₀(ℕ, 𝕜) where
  toFun j := if j < N then c j else 0
  continuous_toFun := continuous_of_discreteTopology
  zero_at_infty' := by
    rw [Filter.cocompact_eq_cofinite, Nat.cofinite_eq_atTop]
    refine tendsto_const_nhds.congr' ?_
    filter_upwards [eventually_ge_atTop N] with j hj
    rw [if_neg (not_lt.2 hj)]

lemma norm_cut {c : ℕ → 𝕜} (hc : ∀ j, ‖c j‖ ≤ 1) (N : ℕ) : ‖cut c N‖ ≤ 1 := by
  rw [← ZeroAtInftyContinuousMap.norm_toBCF_eq_norm, BoundedContinuousFunction.norm_le zero_le_one]
  intro j
  change ‖if j < N then c j else 0‖ ≤ 1
  split_ifs
  · exact hc j
  · simp

/-- A unimodular multiplier that turns `z` into its absolute value. -/
lemma exists_phase (z : 𝕜) : ∃ c : 𝕜, ‖c‖ ≤ 1 ∧ z * c = (‖z‖ : 𝕜) := by
  rcases eq_or_ne z 0 with rfl | hz
  · exact ⟨0, by simp, by simp⟩
  · refine ⟨(‖z‖ : 𝕜) / z, ?_, by field_simp⟩
    rw [norm_div, RCLike.norm_ofReal, abs_norm, div_self (norm_ne_zero_iff.2 hz)]

/-- If a functional on null sequences is the limit of the partial sums, its norm bounds the sums of the moduli. -/
lemma sum_le_of_limit {b : ℕ → 𝕜} {T : C₀(ℕ, 𝕜) →L[𝕜] 𝕜} {C : ℝ} (hC : ‖T‖ ≤ C)
    (hT : ∀ s, Tendsto (fun N => partialSum b N s) atTop (𝓝 (T s))) (N : ℕ) :
    ∑ j ∈ Finset.range N, ‖b j‖ ≤ C := by
  choose c hc1 hc2 using fun j => exists_phase (b j)
  have h1 : T (cut c N) = ((∑ j ∈ Finset.range N, ‖b j‖ : ℝ) : 𝕜) := by
    refine tendsto_nhds_unique (hT _) (tendsto_const_nhds.congr' ?_)
    filter_upwards [eventually_ge_atTop N] with M hM
    rw [partialSum_apply, ← Finset.sum_subset (Finset.range_mono hM)]
    · push_cast
      refine Finset.sum_congr rfl fun j hj => ?_
      change _ = b j * if j < N then c j else 0
      rw [if_pos (Finset.mem_range.1 hj), hc2]
    · intro j _ hj
      change b j * (if j < N then c j else 0) = 0
      rw [if_neg (by simpa using hj), mul_zero]
  have h2 := (T.le_opNorm (cut c N)).trans (mul_le_mul hC (norm_cut hc1 N) (norm_nonneg _) ((norm_nonneg T).trans hC))
  rw [h1, RCLike.norm_ofReal, abs_of_nonneg (Finset.sum_nonneg fun _ _ => norm_nonneg _), mul_one] at h2
  exact h2

/-- Q7516736, **Silverman–Toeplitz theorem**: an infinite matrix `(a i j)` with real or complex entries defines a regular
summability method, that is, transforms every convergent sequence into a sequence with the same limit, if and only if
every column tends to zero, the row sums `∑ j, a i j` tend to `1`, and the sums `∑ j, |a i j|` are finite and bounded
independently of `i`. -/
theorem silverman_toeplitz (a : ℕ → ℕ → 𝕜) :
    IsRegular a ↔ (∀ j, Tendsto (fun i => a i j) atTop (𝓝 0)) ∧
      (∃ M : ℝ, ∀ i, Summable (fun j => ‖a i j‖) ∧ ∑' j, ‖a i j‖ ≤ M) ∧
      Tendsto (fun i => ∑' j, a i j) atTop (𝓝 1) := by
  constructor
  · intro h
    have hex : ∀ s : C₀(ℕ, 𝕜), ∃ σ : ℕ → 𝕜, (∀ i, Tendsto (fun N => partialSum (a i) N s) atTop (𝓝 (σ i))) ∧
        Tendsto σ atTop (𝓝 0) := fun s => h s 0 (tendsto_c0 s)
    choose σ hσ hσ0 using hex
    let T : ℕ → C₀(ℕ, 𝕜) →L[𝕜] 𝕜 := fun i =>
      continuousLinearMapOfTendsto (partialSum (a i)) (f := fun s => σ s i) (tendsto_pi_nhds.2 fun s => hσ s i)
    have hT : ∀ i s, Tendsto (fun N => partialSum (a i) N s) atTop (𝓝 (T i s)) := fun i s => hσ s i
    obtain ⟨C, hC⟩ := banach_steinhaus (g := T) fun s => by
      obtain ⟨C, hC⟩ := (Metric.isBounded_range_of_tendsto _ (hσ0 s)).exists_norm_le
      exact ⟨C, fun i => hC _ ⟨i, rfl⟩⟩
    have hsum : ∀ i, Summable fun j => ‖a i j‖ := fun i =>
      summable_of_sum_range_le (fun j => norm_nonneg _) (sum_le_of_limit (hC i) (hT i))
    refine ⟨fun j => ?_, ⟨C, fun i => ⟨hsum i, ?_⟩⟩, ?_⟩
    · have h1 := hσ0 (cut (fun _ => 1) (j + 1) - cut (fun _ => 1) j)
      refine h1.congr fun i => ?_
      refine tendsto_nhds_unique (hσ _ i) (tendsto_const_nhds.congr' ?_)
      filter_upwards [eventually_gt_atTop j] with N hN
      rw [partialSum_apply, Finset.sum_eq_single j]
      · change _ = a i j * ((if j < j + 1 then (1 : 𝕜) else 0) - if j < j then 1 else 0)
        simp
      · intro k _ hk
        change a i k * ((if k < j + 1 then (1 : 𝕜) else 0) - if k < j then 1 else 0) = 0
        rcases lt_or_gt_of_ne hk with h | h
        · rw [if_pos (by omega), if_pos h]; simp
        · rw [if_neg (by omega), if_neg (by omega)]; simp
      · intro h; exact absurd (Finset.mem_range.2 hN) h
    · exact Real.tsum_le_of_sum_range_le (fun j => norm_nonneg _) (sum_le_of_limit (hC i) (hT i))
    · obtain ⟨τ, h1, h2⟩ := h (fun _ => 1) 1 tendsto_const_nhds
      refine h2.congr fun i => tendsto_nhds_unique (h1 i) ?_
      simp only [mul_one]
      exact (hsum i).of_norm.hasSum.tendsto_sum_nat
  · rintro ⟨hcol, ⟨M, hM⟩, hrow⟩ s l hs
    obtain ⟨B, hB⟩ : ∃ B, ∀ j, ‖s j - l‖ ≤ B := by
      obtain ⟨C, hC⟩ := (Metric.isBounded_range_of_tendsto _ (hs.sub_const l)).exists_norm_le
      exact ⟨C, fun j => hC _ ⟨j, rfl⟩⟩
    have hsd : ∀ i, Summable fun j => ‖a i j * (s j - l)‖ := fun i =>
      ((hM i).1.mul_right B).of_nonneg_of_le (fun _ => norm_nonneg _) fun j => by
        rw [norm_mul]; exact mul_le_mul_of_nonneg_left (hB j) (norm_nonneg _)
    have hsa : ∀ i, Summable fun j => a i j * s j := fun i =>
      ((hsd i).of_norm.add ((hM i).1.of_norm.mul_right l)).congr fun j => by ring
    refine ⟨fun i => ∑' j, a i j * s j, fun i => (hsa i).hasSum.tendsto_sum_nat, ?_⟩
    have hdec : ∀ i, ∑' j, a i j * s j = ∑' j, a i j * (s j - l) + (∑' j, a i j) * l := fun i => by
      rw [← tsum_mul_right, ← (hsd i).of_norm.tsum_add ((hM i).1.of_norm.mul_right l)]
      exact tsum_congr fun j => by ring
    simp only [hdec]
    suffices h0 : Tendsto (fun i => ∑' j, a i j * (s j - l)) atTop (𝓝 0) by
      simpa using h0.add (hrow.mul_const l)
    have hM0 : 0 ≤ M := (tsum_nonneg fun _ => norm_nonneg _).trans (hM 0).2
    refine Metric.tendsto_atTop'.2 fun ε hε => ?_
    obtain ⟨J, hJ⟩ := Metric.tendsto_atTop.1 hs (ε / (2 * (M + 1))) (by positivity)
    have hhead : Tendsto (fun i => ∑ j ∈ Finset.range J, ‖a i j * (s j - l)‖) atTop (𝓝 0) := by
      have := tendsto_finsetSum (Finset.range J) fun j _ => ((hcol j).mul_const (s j - l)).norm
      simpa using this
    obtain ⟨I, hI⟩ := eventually_atTop.1 (hhead.eventually (gt_mem_nhds (half_pos hε)))
    refine ⟨I, fun i hi => ?_⟩
    rw [dist_zero_right]
    have h1 := (hsd i).sum_add_tsum_nat_add J
    have h2 : ∑' j, ‖a i (j + J) * (s (j + J) - l)‖ ≤ ε / 2 := by
      have h3 : ∀ j, ‖a i (j + J) * (s (j + J) - l)‖ ≤ ‖a i (j + J)‖ * (ε / (2 * (M + 1))) := fun j => by
        rw [norm_mul, ← dist_eq_norm (s (j + J))]
        exact mul_le_mul_of_nonneg_left (hJ _ (by omega)).le (norm_nonneg _)
      have h4 : Summable fun j => ‖a i (j + J)‖ := (summable_nat_add_iff J).2 (hM i).1
      have h5 : ∑' j, ‖a i (j + J)‖ ≤ M := by
        have := (hM i).1.sum_add_tsum_nat_add J
        have h6 : 0 ≤ ∑ j ∈ Finset.range J, ‖a i j‖ := Finset.sum_nonneg fun _ _ => norm_nonneg _
        linarith [(hM i).2]
      calc _ ≤ ∑' j, ‖a i (j + J)‖ * (ε / (2 * (M + 1))) :=
            ((summable_nat_add_iff J).2 (hsd i)).tsum_le_tsum h3 (h4.mul_right _)
        _ = (∑' j, ‖a i (j + J)‖) * (ε / (2 * (M + 1))) := tsum_mul_right
        _ ≤ (M + 1) * (ε / (2 * (M + 1))) := by gcongr; linarith
        _ = ε / 2 := by field_simp
    calc _ ≤ ∑' j, ‖a i j * (s j - l)‖ := norm_tsum_le_tsum_norm (hsd i)
      _ < ε := by rw [← h1]; linarith [hI i hi.le]

end Thousand.SilvermanToeplitz
