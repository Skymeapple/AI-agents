import Mathlib
import Undergrad.AnalysisPiecewise

/-!
# Length of a curve (entry 94)
-/

open Filter Topology Set MeasureTheory intervalIntegral
open Undergrad.Piecewise
open scoped ENNReal

namespace Undergrad.Length

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
variable {γ : ℝ → E} {a b : ℝ}

omit [CompleteSpace E] in
theorem intervalIntegrable_deriv (h : PiecewiseContDiffOn 1 γ a b) :
    IntervalIntegrable (deriv γ) volume a b :=
  PiecewiseContinuousOn.intervalIntegrable (PiecewiseContDiffOn.deriv (k := 0) (by simpa using h))

theorem edist_le_integral (h : PiecewiseContDiffOn 1 γ a b) (hc : ContinuousOn γ (Icc a b)) {s t : ℝ}
    (has : a ≤ s) (hst : s ≤ t) (htb : t ≤ b) :
    edist (γ s) (γ t) ≤ ENNReal.ofReal (∫ u in s..t, ‖deriv γ u‖) := by
  obtain ⟨S, -, -, hS⟩ := h.exists_finset
  have hsub : uIcc s t ⊆ uIcc a b := by
    rw [uIcc_of_le hst, uIcc_of_le (has.trans (hst.trans htb))]; exact Icc_subset_Icc has htb
  have hi := (intervalIntegrable_deriv h).mono_set hsub
  have h1 : ∫ u in s..t, deriv γ u = γ t - γ s := by
    refine integral_eq_of_hasDerivAt_off_countable_of_le γ _ hst S.countable_toSet
      (hc.mono (Icc_subset_Icc has htb)) (fun u hu ↦ ?_) hi
    exact ((hS u ⟨has.trans hu.1.1.le, hu.1.2.le.trans htb⟩ hu.2).differentiableAt
      one_ne_zero).hasDerivAt
  rw [edist_comm, edist_dist, dist_eq_norm, ← h1]
  exact ENNReal.ofReal_le_ofReal (norm_integral_le_integral_norm hst)

theorem arcLength_le_integral (h : PiecewiseContDiffOn 1 γ a b) (hc : ContinuousOn γ (Icc a b))
    {s t : ℝ} (has : a ≤ s) (hst : s ≤ t) (htb : t ≤ b) :
    arcLength γ s t ≤ ENNReal.ofReal (∫ u in s..t, ‖deriv γ u‖) := by
  refine iSup_le fun ⟨n, u, hu, hmem⟩ ↦ ?_
  have hi := (intervalIntegrable_deriv h).norm
  have hii : ∀ x y, a ≤ x → x ≤ y → y ≤ b → IntervalIntegrable (fun u ↦ ‖deriv γ u‖) volume x y :=
    fun x y h1 h2 h3 ↦ hi.mono_set (by
      rw [uIcc_of_le h2, uIcc_of_le (h1.trans (h2.trans h3))]; exact Icc_subset_Icc h1 h3)
  have hum : ∀ i, a ≤ u i ∧ u i ≤ b := fun i ↦ ⟨has.trans (hmem i).1, (hmem i).2.trans htb⟩
  calc ∑ i ∈ Finset.range n, edist (γ (u (i + 1))) (γ (u i))
      ≤ ∑ i ∈ Finset.range n, ENNReal.ofReal (∫ v in u i..u (i + 1), ‖deriv γ v‖) := by
        refine Finset.sum_le_sum fun i _ ↦ ?_
        rw [edist_comm]
        exact edist_le_integral h hc (hum i).1 (hu (Nat.le_succ i)) (hum _).2
    _ = ENNReal.ofReal (∫ v in u 0..u n, ‖deriv γ v‖) := by
        rw [← ENNReal.ofReal_sum_of_nonneg fun i _ ↦
          integral_nonneg (hu (Nat.le_succ i)) fun _ _ ↦ norm_nonneg _,
          sum_integral_adjacent_intervals fun i _ ↦
            hii _ _ (hum i).1 (hu (Nat.le_succ i)) (hum _).2]
    _ ≤ _ := by
        refine ENNReal.ofReal_le_ofReal ?_
        refine integral_mono_interval (hmem 0).1 (hu (Nat.zero_le n)) (hmem n).2
          (ae_of_all _ fun _ ↦ norm_nonneg _) (hii _ _ has hst htb)

/-- Entry 94. **Length of a curve**. Let `γ : [a, b] → E` be a continuous piecewise `C^1` curve. Its length,
defined as the supremum of the lengths of the inscribed polygonal lines (this is `arcLength`), is the
integral of the norm of its velocity: `L(γ) = ∫_a^b ‖γ'(t)‖ dt`. -/
theorem arcLength_eq_integral (h : PiecewiseContDiffOn 1 γ a b) (hc : ContinuousOn γ (Icc a b)) :
    arcLength γ a b = ENNReal.ofReal (∫ t in a..b, ‖deriv γ t‖) := by
  have hab := h.le
  have hi := (intervalIntegrable_deriv h).norm
  have hii : ∀ x y, a ≤ x → x ≤ y → y ≤ b → IntervalIntegrable (fun u ↦ ‖deriv γ u‖) volume x y :=
    fun x y h1 h2 h3 ↦ hi.mono_set (by
      rw [uIcc_of_le h2, uIcc_of_le (h1.trans (h2.trans h3))]; exact Icc_subset_Icc h1 h3)
  have hfin : ∀ s t, a ≤ s → s ≤ t → t ≤ b → arcLength γ s t ≠ ∞ := fun s t h1 h2 h3 ↦
    ((arcLength_le_integral h hc h1 h2 h3).trans_lt ENNReal.ofReal_lt_top).ne
  let V : ℝ → ℝ := fun t ↦ (arcLength γ a t).toReal
  let I : ℝ → ℝ := fun t ↦ ∫ u in a..t, ‖deriv γ u‖
  -- increments of `V`
  have hV : ∀ s t, a ≤ s → s ≤ t → t ≤ b → ‖γ t - γ s‖ ≤ V t - V s ∧ V t - V s ≤ I t - I s := by
    intro s t h1 h2 h3
    have e1 : V t - V s = (arcLength γ s t).toReal := by
      simp only [V]
      rw [← arcLength_add_arcLength γ h1 h2,
        ENNReal.toReal_add (hfin _ _ le_rfl h1 (h2.trans h3)) (hfin _ _ h1 h2 h3)]
      ring
    have e2 : I t - I s = ∫ u in s..t, ‖deriv γ u‖ :=
      integral_interval_sub_left (hii _ _ le_rfl (h1.trans h2) h3) (hii _ _ le_rfl h1 (h2.trans h3))
    rw [e1, e2]
    constructor
    · rw [← dist_eq_norm, dist_comm, dist_edist]
      exact ENNReal.toReal_mono (hfin _ _ h1 h2 h3) (edist_le_arcLength γ h2)
    · exact ENNReal.toReal_le_of_le_ofReal (integral_nonneg h2 fun _ _ ↦ norm_nonneg _)
        (arcLength_le_integral h hc h1 h2 h3)
  have hVc : ContinuousOn V (Icc a b) := by
    have hIc : ContinuousOn I (Icc a b) := by
      have := continuousOn_primitive_interval' hi left_mem_uIcc
      rwa [uIcc_of_le hab] at this
    intro t ht
    have h1 := hIc t ht
    rw [ContinuousWithinAt, tendsto_iff_dist_tendsto_zero] at h1 ⊢
    refine squeeze_zero' (.of_forall fun _ ↦ dist_nonneg) ?_ h1
    filter_upwards [self_mem_nhdsWithin] with s hs
    rw [Real.dist_eq, Real.dist_eq]
    rcases le_total s t with hst | hst
    · have h2 := hV s t hs.1 hst ht.2
      have h3 := norm_nonneg (γ t - γ s)
      rw [abs_sub_comm, abs_sub_comm (I s), abs_of_nonneg (by linarith), abs_of_nonneg (by linarith)]
      exact h2.2
    · have h2 := hV t s ht.1 hst hs.2
      have h3 := norm_nonneg (γ s - γ t)
      rw [abs_of_nonneg (by linarith), abs_of_nonneg (by linarith)]
      exact h2.2
  obtain ⟨S, -, -, hS⟩ := h.exists_finset
  have hderiv : ∀ t ∈ Ioo a b \ (S : Set ℝ), HasDerivAt V ‖deriv γ t‖ t := by
    rintro t ⟨ht, htS⟩
    have hCt := hS t (Ioo_subset_Icc_self ht) htS
    have hγ : HasDerivAt γ (deriv γ t) t := (hCt.differentiableAt one_ne_zero).hasDerivAt
    have hcont : ContinuousAt (fun u ↦ ‖deriv γ u‖) t := by
      have h1 : ContinuousAt (fderiv ℝ γ) t := hCt.continuousAt_fderiv one_ne_zero
      have h2 : ContinuousAt (fun u ↦ fderiv ℝ γ u 1) t := h1.clm_apply continuousAt_const
      simpa only [fderiv_apply_one_eq_deriv] using h2.norm
    have hI : HasDerivAt I ‖deriv γ t‖ t := by
      refine integral_hasDerivAt_right (hii _ _ le_rfl ht.1.le ht.2.le) ?_ hcont
      refine ⟨Ioc a b, Ioc_mem_nhds ht.1 ht.2, ?_⟩
      exact hi.1.aestronglyMeasurable
    rw [hasDerivAt_iff_isLittleO] at hγ hI ⊢
    rw [Asymptotics.isLittleO_iff] at hγ hI ⊢
    intro c hc0
    filter_upwards [hγ hc0, hI hc0, Icc_mem_nhds ht.1 ht.2] with s h1 h2 hs
    have h3 : |‖γ s - γ t‖ - |s - t| * ‖deriv γ t‖| ≤ c * ‖s - t‖ := by
      refine le_trans ?_ h1
      rw [← Real.norm_eq_abs (s - t), ← norm_smul]
      exact abs_norm_sub_norm_le _ _
    rw [Real.norm_eq_abs, smul_eq_mul] at h2 ⊢
    rw [abs_le] at h2 h3 ⊢
    rcases le_total s t with hst | hst
    · have h4 := hV s t hs.1 hst ht.2.le
      rw [abs_of_nonpos (by linarith), norm_sub_rev (γ s)] at h3
      constructor <;> linarith [h4.1, h4.2, h2.1, h2.2, h3.1, h3.2]
    · have h4 := hV t s ht.1.le hst hs.2
      rw [abs_of_nonneg (by linarith)] at h3
      constructor <;> linarith [h4.1, h4.2, h2.1, h2.2, h3.1, h3.2]
  have hint := integral_eq_of_hasDerivAt_off_countable_of_le V _ hab S.countable_toSet hVc hderiv hi
  have hVa : V a = 0 := by simp [V, arcLength_self]
  rw [hint, hVa, sub_zero, ENNReal.ofReal_toReal (hfin a b le_rfl hab le_rfl)]

/-- Entry 94. In `ℝ^n` with the euclidean norm, the length of a continuous piecewise `C^1` curve is
`∫_a^b √(∑ i, x_i'(t)^2) dt`. -/
theorem arcLength_eq_integral_sqrt {ι : Type*} [Fintype ι] {γ : ℝ → EuclideanSpace ℝ ι}
    (h : PiecewiseContDiffOn 1 γ a b) (hc : ContinuousOn γ (Icc a b)) :
    arcLength γ a b = ENNReal.ofReal (∫ t in a..b, √(∑ i, (deriv (fun u ↦ γ u i) t) ^ 2)) := by
  rw [arcLength_eq_integral h hc]
  congr 1
  obtain ⟨S, -, -, hS⟩ := h.exists_finset
  refine integral_congr_off_finset S fun t ht htS ↦ ?_
  rw [uIcc_of_le h.le] at ht
  have hγ := ((hS t ht htS).differentiableAt one_ne_zero).hasDerivAt
  rw [EuclideanSpace.norm_eq]
  congr 1
  refine Finset.sum_congr rfl fun i _ ↦ ?_
  have h1 : HasDerivAt (fun u ↦ γ u i) (deriv γ t i) t :=
    (EuclideanSpace.proj (𝕜 := ℝ) i).hasFDerivAt.comp_hasDerivAt t hγ
  rw [h1.deriv, Real.norm_eq_abs, sq_abs]

end Undergrad.Length
