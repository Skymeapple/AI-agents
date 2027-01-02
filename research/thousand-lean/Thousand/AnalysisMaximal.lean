import Mathlib.MeasureTheory.Covering.Vitali
import Mathlib.MeasureTheory.Measure.Haar.NormedSpace
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.MeasureTheory.Integral.Average
import Mathlib.MeasureTheory.Measure.Regular
import Mathlib.MeasureTheory.Function.LpSpace.Basic
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic

/-! # The Hardy–Littlewood maximal theorem

The maximal function on a finite-dimensional real normed space `E` with a Haar (Lebesgue) measure `μ`; for
`ℝ^n` take `E = EuclideanSpace ℝ (Fin n)`. Values are in `[0, ∞]`. -/

open MeasureTheory Measure Metric Set Module Topology
open scoped ENNReal

namespace Thousand.Maximal

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure]
  {F : Type*} [NormedAddCommGroup F]

/-- The (centred) maximal function of a function with values in `[0, ∞]`: the supremum of its averages
over the balls with centre `x`. -/
noncomputable def maxAux (g : E → ℝ≥0∞) (x : E) : ℝ≥0∞ :=
  ⨆ (r : ℝ) (_ : 0 < r), (μ (ball x r))⁻¹ * ∫⁻ y in ball x r, g y ∂μ

/-- The **Hardy–Littlewood maximal function** `M f (x) = sup_{r>0} (1/|B(x,r)|) ∫_{B(x,r)} |f|`. -/
noncomputable def maximalFunction (f : E → F) (x : E) : ℝ≥0∞ := maxAux μ (fun y => ‖f y‖ₑ) x

variable {μ}

lemma lt_maxAux_iff {g : E → ℝ≥0∞} {x : E} {c : ℝ≥0∞} :
    c < maxAux μ g x ↔ ∃ r > 0, c * μ (ball x r) < ∫⁻ y in ball x r, g y ∂μ := by
  simp only [maxAux, lt_iSup_iff, exists_prop]
  refine exists_congr fun r => and_congr_right fun hr => ?_
  rw [mul_comm, ← div_eq_mul_inv, ENNReal.lt_div_iff_mul_lt (.inl (measure_ball_pos μ x hr).ne')
    (.inl measure_ball_lt_top.ne)]

/-- The set where the maximal function exceeds `c` is open. -/
lemma isOpen_lt_maxAux (g : E → ℝ≥0∞) (c : ℝ≥0∞) : IsOpen {x | c < maxAux μ g x} := by
  rw [Metric.isOpen_iff]
  intro x hx
  obtain ⟨r, hr, h⟩ := lt_maxAux_iff.1 hx
  -- a slightly larger ball still satisfies the strict inequality
  obtain ⟨s, hrs, hs⟩ : ∃ s > r, c * μ (ball x s) < ∫⁻ y in ball x r, g y ∂μ := by
    have hcont : ∀ᶠ s in 𝓝[>] r, c * μ (ball x s) < ∫⁻ y in ball x r, g y ∂μ := by
      have hc : c ≠ ∞ := by
        rintro rfl
        rw [ENNReal.top_mul (measure_ball_pos μ x hr).ne'] at h
        exact absurd h (not_lt.2 le_top)
      have h1 : Continuous fun s : ℝ => c * (ENNReal.ofReal (s ^ finrank ℝ E) * μ (ball 0 1)) :=
        (ENNReal.continuous_const_mul hc).comp ((ENNReal.continuous_mul_const
          measure_ball_lt_top.ne).comp (ENNReal.continuous_ofReal.comp (continuous_id.pow _)))
      rw [addHaar_ball_of_pos μ x hr] at h
      filter_upwards [nhdsWithin_le_nhds (h1.tendsto r (Iio_mem_nhds h)), self_mem_nhdsWithin]
        with s hs hrs
      rw [addHaar_ball_of_pos μ x (hr.trans hrs)]
      exact hs
    obtain ⟨s, hs, hrs⟩ := (hcont.and self_mem_nhdsWithin).exists
    exact ⟨s, hrs, hs⟩
  refine ⟨s - r, sub_pos.2 hrs, fun y hy => lt_maxAux_iff.2 ⟨s, hr.trans hrs, ?_⟩⟩
  rw [addHaar_ball_center, ← addHaar_ball_center μ x]
  refine hs.trans_le (lintegral_mono_set (ball_subset_ball' ?_))
  rw [dist_comm]; linarith [mem_ball.1 hy]

lemma measurable_maxAux (g : E → ℝ≥0∞) : Measurable (maxAux μ g) :=
  measurable_of_Ioi fun c => (isOpen_lt_maxAux g c).measurableSet

lemma maxAux_congr {g g' : E → ℝ≥0∞} (h : g =ᵐ[μ] g') : maxAux μ g = maxAux μ g' := by
  funext x
  unfold maxAux
  exact iSup_congr fun r => iSup_congr fun _ => by rw [lintegral_congr_ae (ae_restrict_of_ae h)]

/-- The weak type (1,1) bound, with the constant `4 ^ d`. -/
lemma weak_aux (g : E → ℝ≥0∞) (c : ℝ≥0∞) :
    c * μ {x | c < maxAux μ g x} ≤ 4 ^ finrank ℝ E * ∫⁻ x, g x ∂μ := by
  rw [(isOpen_lt_maxAux g c).measure_eq_iSup_isCompact, ENNReal.mul_iSup]
  refine iSup_le fun K => ?_
  rw [ENNReal.mul_iSup]; refine iSup_le fun hK => ?_
  rw [ENNReal.mul_iSup]; refine iSup_le fun hKc => ?_
  choose! r hr0 hr using fun x (hx : x ∈ K) => lt_maxAux_iff.1 (hK hx)
  obtain ⟨t, htK, ht⟩ := hKc.elim_nhds_subcover (fun x => ball x (r x)) fun x hx =>
    ball_mem_nhds x (hr0 x hx)
  obtain ⟨R, hR⟩ := (t.finite_toSet.image r).bddAbove
  obtain ⟨u, hut, hdisj, hcov⟩ := Vitali.exists_disjoint_subfamily_covering_enlargement_ball
    (t : Set E) (fun x => x) r R (fun a ha => hR (mem_image_of_mem r ha)) 4 (by norm_num)
  have hufin : u.Finite := t.finite_toSet.subset hut
  have hKsub : K ⊆ ⋃ x ∈ u, ball x (4 * r x) := by
    intro y hy
    obtain ⟨x, hx, hyx⟩ := mem_iUnion₂.1 (ht hy)
    obtain ⟨b, hb, hsub⟩ := hcov x hx
    exact mem_iUnion₂.2 ⟨b, hb, hsub hyx⟩
  lift u to Finset E using hufin
  calc c * μ K ≤ c * ∑ x ∈ u, μ (ball x (4 * r x)) := by
        gcongr; exact (measure_mono hKsub).trans (measure_biUnion_finset_le u _)
    _ = 4 ^ finrank ℝ E * ∑ x ∈ u, c * μ (ball x (r x)) := by
        rw [Finset.mul_sum, Finset.mul_sum]
        refine Finset.sum_congr rfl fun x hx => ?_
        rw [addHaar_ball_mul_of_pos μ x (by norm_num : (0 : ℝ) < 4), addHaar_ball_center μ x,
          ENNReal.ofReal_pow (by norm_num)]
        simp only [ENNReal.ofReal_ofNat]; ring
    _ ≤ 4 ^ finrank ℝ E * ∑ x ∈ u, ∫⁻ y in ball x (r x), g y ∂μ := by
        gcongr with x hx; exact (hr x (htK x (hut hx))).le
    _ = 4 ^ finrank ℝ E * ∫⁻ y in ⋃ x ∈ u, ball x (r x), g y ∂μ := by
        rw [lintegral_biUnion_finset hdisj fun x _ => measurableSet_ball]
    _ ≤ _ := by exact mul_le_mul_right (setLIntegral_le_lintegral _ _) _

/-- Layer cake for one value in `[0, ∞]`. -/
lemma layer_cake {q : ℝ} (hq : 0 < q) (a : ℝ≥0∞) :
    ∫⁻ t in Ioi (0 : ℝ), {t : ℝ | ENNReal.ofReal t < a}.indicator
      (fun t => ENNReal.ofReal (q * t ^ (q - 1))) t = a ^ q := by
  have hfin : ∀ A : ℝ, 0 ≤ A → ∫⁻ t in Ioi (0 : ℝ), {t : ℝ | ENNReal.ofReal t < ENNReal.ofReal A}.indicator
      (fun t => ENNReal.ofReal (q * t ^ (q - 1))) t = ENNReal.ofReal A ^ q := by
    intro A hA
    have hset : Ioi (0 : ℝ) ∩ {t : ℝ | ENNReal.ofReal t < ENNReal.ofReal A} = Ioo 0 A := by
      ext t
      simp only [mem_inter_iff, mem_Ioi, mem_setOf_eq, mem_Ioo]
      refine and_congr_right fun ht => ?_
      rw [ENNReal.ofReal_lt_ofReal_iff_of_nonneg ht.le]
    have hint : IntervalIntegrable (fun t : ℝ => q * t ^ (q - 1)) volume 0 A :=
      (intervalIntegral.intervalIntegrable_rpow' (by linarith)).const_mul q
    rw [setLIntegral_indicator (measurableSet_lt ENNReal.measurable_ofReal measurable_const),
      inter_comm, hset, ← ofReal_integral_eq_lintegral_ofReal]
    · rw [← integral_Ioc_eq_integral_Ioo, ← intervalIntegral.integral_of_le hA,
        intervalIntegral.integral_const_mul, integral_rpow (.inl (by linarith)), sub_add_cancel,
        Real.zero_rpow hq.ne', sub_zero, mul_div_cancel₀ _ hq.ne', ENNReal.ofReal_rpow_of_nonneg hA hq.le]
    · exact (hint.1).mono_set Ioo_subset_Ioc_self
    · refine (ae_restrict_mem measurableSet_Ioo).mono fun t ht => ?_
      have := ht.1
      positivity
  induction a with
  | top =>
    rw [ENNReal.top_rpow_of_pos hq]
    refine ENNReal.eq_top_of_forall_nnreal_le fun r => ?_
    have h1 := hfin ((r : ℝ) ^ (1 / q)) (by positivity)
    rw [ENNReal.ofReal_rpow_of_nonneg (by positivity) hq.le, ← Real.rpow_mul (NNReal.coe_nonneg r), one_div,
      inv_mul_cancel₀ hq.ne', Real.rpow_one, ENNReal.ofReal_coe_nnreal] at h1
    rw [← h1]
    refine lintegral_mono fun t => ?_
    refine indicator_le_indicator_of_subset (fun t _ => ?_) (fun _ => zero_le) t
    exact ENNReal.ofReal_lt_top
  | coe A => simpa using hfin A A.2

/-- The strong type bound for functions with values in `[0, ∞]`. -/
lemma strong_aux {p : ℝ} (hp : 1 < p) {g : E → ℝ≥0∞} (hg : Measurable g) :
    ∫⁻ x, maxAux μ g x ^ p ∂μ ≤
      4 ^ finrank ℝ E * ENNReal.ofReal (2 ^ p * (p / (p - 1))) * ∫⁻ x, g x ^ p ∂μ := by
  have hp0 : 0 < p := by linarith
  have hp1 : 0 < p - 1 := by linarith
  -- the bound of the distribution function by the part of `g` above `t / 2`
  have hdist : ∀ t : ℝ, 0 < t → ENNReal.ofReal t * μ {x | ENNReal.ofReal t < maxAux μ g x} ≤
      2 * 4 ^ finrank ℝ E * ∫⁻ x, {x | ENNReal.ofReal t < 2 * g x}.indicator g x ∂μ := by
    intro t ht
    set c := ENNReal.ofReal t / 2 with hc
    have h2c : ENNReal.ofReal t = 2 * c := (ENNReal.mul_div_cancel (by simp) (by simp)).symm
    set g₁ := {x | ENNReal.ofReal t < 2 * g x}.indicator g with hg₁
    have hle : ∀ y, g y ≤ g₁ y + c := by
      intro y
      by_cases hy : ENNReal.ofReal t < 2 * g y
      · rw [hg₁, indicator_of_mem (show y ∈ {x | ENNReal.ofReal t < 2 * g x} from hy)]
        exact le_self_add
      · refine le_add_left ?_
        rw [h2c, not_lt] at hy
        exact (ENNReal.mul_le_mul_iff_right (by simp) (by simp)).1 hy
    have hsub : {x | ENNReal.ofReal t < maxAux μ g x} ⊆ {x | c < maxAux μ g₁ x} := by
      intro x hx
      obtain ⟨r, hr, h⟩ := lt_maxAux_iff.1 hx
      refine lt_maxAux_iff.2 ⟨r, hr, ?_⟩
      by_contra hno
      push Not at hno
      refine absurd h (not_lt.2 ?_)
      calc ∫⁻ y in ball x r, g y ∂μ ≤ ∫⁻ y in ball x r, (g₁ y + c) ∂μ := lintegral_mono hle
        _ = (∫⁻ y in ball x r, g₁ y ∂μ) + c * μ (ball x r) := by
            rw [lintegral_add_right _ measurable_const, setLIntegral_const]
        _ ≤ c * μ (ball x r) + c * μ (ball x r) := by gcongr
        _ = ENNReal.ofReal t * μ (ball x r) := by rw [h2c, mul_assoc, two_mul]
    calc ENNReal.ofReal t * μ {x | ENNReal.ofReal t < maxAux μ g x}
        ≤ 2 * (c * μ {x | c < maxAux μ g₁ x}) := by
          rw [← mul_assoc, ← h2c]; gcongr
      _ ≤ 2 * (4 ^ finrank ℝ E * ∫⁻ x, g₁ x ∂μ) := by exact mul_le_mul_right (weak_aux g₁ c) _
      _ = _ := by rw [mul_assoc]
  have hm1 : Measurable fun z : E × ℝ => {t : ℝ | ENNReal.ofReal t < maxAux μ g z.1}.indicator
      (fun t => ENNReal.ofReal (p * t ^ (p - 1))) z.2 := by
    have h1 : MeasurableSet {z : E × ℝ | ENNReal.ofReal z.2 < maxAux μ g z.1} :=
      measurableSet_lt (by fun_prop) ((measurable_maxAux g).comp measurable_fst)
    exact Measurable.indicator (f := fun z : E × ℝ => ENNReal.ofReal (p * z.2 ^ (p - 1)))
      (by fun_prop) h1
  have hm2 : Measurable fun z : E × ℝ => g z.1 * {t : ℝ | ENNReal.ofReal t < 2 * g z.1}.indicator
      (fun t => ENNReal.ofReal ((p - 1) * t ^ (p - 1 - 1))) z.2 := by
    have h1 : MeasurableSet {z : E × ℝ | ENNReal.ofReal z.2 < 2 * g z.1} :=
      measurableSet_lt (by fun_prop) ((hg.comp measurable_fst).const_mul 2)
    exact (hg.comp measurable_fst).mul (Measurable.indicator
      (f := fun z : E × ℝ => ENNReal.ofReal ((p - 1) * z.2 ^ (p - 1 - 1))) (by fun_prop) h1)
  set C : ℝ≥0∞ := 2 * 4 ^ finrank ℝ E
  calc ∫⁻ x, maxAux μ g x ^ p ∂μ
      = ∫⁻ x, (∫⁻ t in Ioi (0 : ℝ), {t : ℝ | ENNReal.ofReal t < maxAux μ g x}.indicator
          (fun t => ENNReal.ofReal (p * t ^ (p - 1))) t) ∂μ := by simp_rw [layer_cake hp0]
    _ = ∫⁻ t in Ioi (0 : ℝ), ∫⁻ x, {t : ℝ | ENNReal.ofReal t < maxAux μ g x}.indicator
          (fun t => ENNReal.ofReal (p * t ^ (p - 1))) t ∂μ :=
        lintegral_lintegral_swap hm1.aemeasurable
    _ ≤ ∫⁻ t in Ioi (0 : ℝ), C * ENNReal.ofReal (p / (p - 1)) * ∫⁻ x, g x *
          {t : ℝ | ENNReal.ofReal t < 2 * g x}.indicator
            (fun t => ENNReal.ofReal ((p - 1) * t ^ (p - 1 - 1))) t ∂μ := by
        refine setLIntegral_mono' measurableSet_Ioi fun t ht => ?_
        have ht : 0 < t := ht
        have e1 : ∫⁻ x, {t : ℝ | ENNReal.ofReal t < maxAux μ g x}.indicator
            (fun t => ENNReal.ofReal (p * t ^ (p - 1))) t ∂μ =
            ENNReal.ofReal (p * t ^ (p - 1)) * μ {x | ENNReal.ofReal t < maxAux μ g x} := by
          rw [← lintegral_indicator_const (isOpen_lt_maxAux g _).measurableSet]; rfl
        have e2 : ∫⁻ x, g x * {t : ℝ | ENNReal.ofReal t < 2 * g x}.indicator
            (fun t => ENNReal.ofReal ((p - 1) * t ^ (p - 1 - 1))) t ∂μ =
            ENNReal.ofReal ((p - 1) * t ^ (p - 1 - 1)) *
              ∫⁻ x, {x | ENNReal.ofReal t < 2 * g x}.indicator g x ∂μ := by
          rw [← lintegral_const_mul _ (hg.indicator (measurableSet_lt measurable_const (hg.const_mul 2)))]
          refine lintegral_congr fun x => ?_
          by_cases hx : ENNReal.ofReal t < 2 * g x
          · simp [indicator, hx, mul_comm]
          · simp [indicator, hx]
        have e3 : p * t ^ (p - 1) = (p / (p - 1)) * ((p - 1) * t ^ (p - 1 - 1)) * t := by
          rw [Real.rpow_sub_one ht.ne' (p - 1)]; field_simp
        rw [e1, e2, e3, ENNReal.ofReal_mul (by positivity), ENNReal.ofReal_mul (by positivity)]
        calc _ = ENNReal.ofReal (p / (p - 1)) * ENNReal.ofReal ((p - 1) * t ^ (p - 1 - 1)) *
              (ENNReal.ofReal t * μ {x | ENNReal.ofReal t < maxAux μ g x}) := by ring
          _ ≤ ENNReal.ofReal (p / (p - 1)) * ENNReal.ofReal ((p - 1) * t ^ (p - 1 - 1)) *
              (C * ∫⁻ x, {x | ENNReal.ofReal t < 2 * g x}.indicator g x ∂μ) := by
                exact mul_le_mul_right (hdist t ht) _
          _ = _ := by ring
    _ = C * ENNReal.ofReal (p / (p - 1)) * ∫⁻ x, (∫⁻ t in Ioi (0 : ℝ), g x *
          {t : ℝ | ENNReal.ofReal t < 2 * g x}.indicator
            (fun t => ENNReal.ofReal ((p - 1) * t ^ (p - 1 - 1))) t) ∂μ := by
        rw [lintegral_const_mul' _ _ (by finiteness)]
        congr 1
        exact (lintegral_lintegral_swap (f := fun x t => g x * {t : ℝ | ENNReal.ofReal t < 2 * g x}.indicator
          (fun t => ENNReal.ofReal ((p - 1) * t ^ (p - 1 - 1))) t) hm2.aemeasurable).symm
    _ = C * ENNReal.ofReal (p / (p - 1)) * ∫⁻ x, 2 ^ (p - 1) * g x ^ p ∂μ := by
        congr 1
        refine lintegral_congr fun x => ?_
        rw [lintegral_const_mul'' _ (Measurable.indicator (by fun_prop)
          (measurableSet_lt ENNReal.measurable_ofReal measurable_const)).aemeasurable, layer_cake hp1,
          ENNReal.mul_rpow_of_nonneg _ _ hp1.le, mul_left_comm]
        congr 1
        conv_rhs => rw [show p = 1 + (p - 1) by ring, ENNReal.rpow_add_of_nonneg _ _ zero_le_one hp1.le,
          ENNReal.rpow_one]
    _ = _ := by
        have h2 : (2 : ℝ≥0∞) * 2 ^ (p - 1) = ENNReal.ofReal (2 ^ p) := by
          rw [← ENNReal.ofReal_rpow_of_pos (by norm_num), ENNReal.ofReal_ofNat]
          conv_rhs => rw [show p = 1 + (p - 1) by ring,
            ENNReal.rpow_add_of_nonneg _ _ zero_le_one hp1.le, ENNReal.rpow_one]
        rw [lintegral_const_mul _ (hg.pow_const p), ENNReal.ofReal_mul (by positivity), ← h2]
        simp only [C]; ring

/-- Q3075250, **Hardy–Littlewood maximal theorem**, weak type (1,1) estimate: there is a constant `C`
that depends only on the dimension `d` (here `4 ^ d`) such that `c |{M f > c}| ≤ C ‖f‖₁` for every `c`. -/
theorem weak_type (f : E → F) (c : ℝ≥0∞) :
    c * μ {x | c < maximalFunction μ f x} ≤ 4 ^ finrank ℝ E * ∫⁻ x, ‖f x‖ₑ ∂μ :=
  weak_aux _ c

/-- Q3075250, **Hardy–Littlewood maximal theorem**, strong type (p,p) estimate for `1 < p < ∞`:
`∫ (M f)^p ≤ C ∫ |f|^p` with a constant `C` that depends only on `p` and the dimension. -/
theorem strong_type {p : ℝ} (hp : 1 < p) {f : E → F} (hf : AEStronglyMeasurable f μ) :
    ∫⁻ x, maximalFunction μ f x ^ p ∂μ ≤
      4 ^ finrank ℝ E * ENNReal.ofReal (2 ^ p * (p / (p - 1))) * ∫⁻ x, ‖f x‖ₑ ^ p ∂μ := by
  have h := hf.enorm.ae_eq_mk
  have h1 : maximalFunction μ f = maxAux μ (hf.enorm.mk _) := maxAux_congr h
  have h2 : ∫⁻ x, ‖f x‖ₑ ^ p ∂μ = ∫⁻ x, hf.enorm.mk _ x ^ p ∂μ :=
    lintegral_congr_ae (h.fun_comp (· ^ p))
  rw [h1, h2]
  exact strong_aux hp hf.enorm.measurable_mk

/-- The case `p = ∞` of the maximal theorem: `M f ≤ ‖f‖_∞` everywhere. -/
theorem maximalFunction_le_eLpNorm_top {f : E → F} (hf : AEStronglyMeasurable f μ) (x : E) :
    maximalFunction μ f x ≤ eLpNorm f ∞ μ := by
  refine iSup₂_le fun r hr => ?_
  calc _ ≤ (μ (ball x r))⁻¹ * ∫⁻ _ in ball x r, eLpNorm f ∞ μ ∂μ := by
        gcongr 1
        refine lintegral_mono_ae (ae_restrict_of_ae ?_)
        rw [eLpNorm_exponent_top hf]
        exact enorm_ae_le_eLpNormEssSup f μ
    _ ≤ _ := by
        rw [setLIntegral_const, mul_left_comm, ENNReal.inv_mul_cancel (measure_ball_pos μ x hr).ne'
          measure_ball_lt_top.ne, mul_one]

/-- If `f` is integrable or in `L^p` for some `1 < p < ∞`, then `M f` is finite almost everywhere. -/
theorem maximalFunction_lt_top {f : E → F} (hf : AEStronglyMeasurable f μ)
    (h : ∃ p : ℝ, 1 ≤ p ∧ ∫⁻ x, ‖f x‖ₑ ^ p ∂μ < ∞) : ∀ᵐ x ∂μ, maximalFunction μ f x < ∞ := by
  obtain ⟨p, hp, hfin⟩ := h
  rcases hp.eq_or_lt with rfl | hp
  · simp only [ENNReal.rpow_one] at hfin
    have h0 : μ {x | ∞ ≤ maximalFunction μ f x} = 0 := by
      set K := 4 ^ finrank ℝ E * ∫⁻ x, ‖f x‖ₑ ∂μ
      have hK : K ≠ ∞ := ENNReal.mul_ne_top (by finiteness) hfin.ne
      have h1 : ∀ n : ℕ, (n : ℝ≥0∞) * μ {x | ∞ ≤ maximalFunction μ f x} ≤ K := fun n =>
        le_trans (mul_le_mul_right (measure_mono
          (show {x | ∞ ≤ maximalFunction μ f x} ⊆ {x | (n : ℝ≥0∞) < maximalFunction μ f x} from
            fun x hx => (ENNReal.natCast_lt_top n).trans_le hx)) _) (weak_type f n)
      by_contra hne
      obtain ⟨n, hn⟩ := ENNReal.exists_nat_mul_gt hne hK
      exact absurd (h1 n) (not_le.2 hn)
    filter_upwards [measure_eq_zero_iff_ae_notMem.1 h0] with x hx
    exact not_le.1 hx
  · have h1 := (strong_type hp hf).trans_lt (ENNReal.mul_lt_top (by finiteness) hfin)
    filter_upwards [ae_lt_top ((measurable_maxAux _).pow_const p) h1.ne] with x hx
    by_contra htop
    rw [not_lt, top_le_iff] at htop
    change maximalFunction μ f x ^ p < ∞ at hx
    rw [htop, ENNReal.top_rpow_of_pos (by linarith)] at hx
    exact lt_irrefl _ hx

end Thousand.Maximal
