import Mathlib.MeasureTheory.Integral.ExpDecay
import Mathlib.MeasureTheory.Integral.IntegralEqImproper
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Tactic

/-!
# The initial value theorem and the final value theorem for the Laplace transform

`laplace f s = ∫_0^∞ e^{-st} f(t) dt` for real `s`, with values in a Banach space.
-/

set_option autoImplicit false

open MeasureTheory Filter Topology Set Real

namespace Thousand.LaplaceValue

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The Laplace transform. -/
noncomputable def laplace (f : ℝ → E) (s : ℝ) : E := ∫ t in Ioi (0 : ℝ), exp (-(s * t)) • f t

theorem integrableOn_kernel {s : ℝ} (hs : 0 < s) (a : ℝ) : IntegrableOn (fun t => exp (-(s * t))) (Ioi a) := by
  simpa [neg_mul] using exp_neg_integrableOn_Ioi a hs

theorem integral_kernel {s : ℝ} (hs : 0 < s) : ∫ t in Ioi (0 : ℝ), s * exp (-(s * t)) = 1 := by
  have h := integral_exp_mul_Ioi (neg_lt_zero.2 hs) 0
  simp only [neg_mul, mul_zero, exp_zero, neg_zero] at h
  rw [integral_const_mul, h]; field_simp

/-- The basic estimate: the mean of `f - L` with respect to the kernel `s e^{-st}`. -/
theorem norm_sub_le {f : ℝ → E} {L : E} {s : ℝ} (hs : 0 < s)
    (hf : IntegrableOn (fun t => exp (-(s * t)) • f t) (Ioi 0)) [CompleteSpace E] :
    ‖s • laplace f s - L‖ ≤ ∫ t in Ioi (0 : ℝ), s * (exp (-(s * t)) * ‖f t - L‖) := by
  have h1 : s • laplace f s - L = ∫ t in Ioi (0 : ℝ), s • exp (-(s * t)) • (f t - L) := by
    have h2 : L = ∫ t in Ioi (0 : ℝ), (s * exp (-(s * t))) • L := by
      rw [integral_smul_const, integral_kernel hs, one_smul]
    conv_lhs => rw [h2]
    rw [laplace, ← integral_smul, ← integral_sub (show Integrable (fun t => s • exp (-(s * t)) • f t) (volume.restrict (Ioi 0)) from Integrable.fun_smul (μ := volume.restrict (Ioi 0)) s hf)
      (((integrableOn_kernel hs 0).const_mul s).smul_const L)]
    congr 1; ext t
    rw [smul_sub, smul_sub, smul_smul, smul_smul s _ L]
  rw [h1]
  refine (norm_integral_le_integral_norm _).trans (le_of_eq ?_)
  congr 1; ext t
  rw [norm_smul, norm_smul, norm_of_nonneg hs.le, norm_of_nonneg (exp_pos _).le]

theorem integrable_sub {f : ℝ → E} {L : E} {s : ℝ} (hs : 0 < s)
    (hf : IntegrableOn (fun t => exp (-(s * t)) • f t) (Ioi 0)) :
    IntegrableOn (fun t => exp (-(s * t)) * ‖f t - L‖) (Ioi 0) := by
  have h := (hf.sub ((integrableOn_kernel hs 0).smul_const L)).norm
  refine h.congr (.of_forall fun t => ?_)
  simp only [Pi.sub_apply]
  rw [← smul_sub, norm_smul, norm_of_nonneg (exp_pos _).le]

theorem aestronglyMeasurable_of {f : ℝ → E} {s : ℝ} {A : Set ℝ}
    (hf : IntegrableOn (fun t => exp (-(s * t)) • f t) A) : AEStronglyMeasurable f (volume.restrict A) := by
  have h : AEStronglyMeasurable (fun t : ℝ => exp (s * t)) (volume.restrict A) :=
    (by fun_prop : Continuous fun t : ℝ => exp (s * t)).aestronglyMeasurable
  refine (h.smul hf.aestronglyMeasurable).congr (.of_forall fun t => ?_)
  simp only [Pi.smul_apply']
  rw [smul_smul, ← exp_add]; simp

/-- Q4272300, **Initial value theorem**: if the Laplace transform `F` of `f` converges absolutely at some real point and
`f(t)` tends to `L` as `t → 0+`, then `s F(s)` tends to `L` as `s → ∞`. (The first condition is satisfied if `f` is
bounded or of exponential order.) -/
theorem initial_value [CompleteSpace E] {f : ℝ → E} {L : E} {s₀ : ℝ}
    (hf : IntegrableOn (fun t => exp (-(s₀ * t)) • f t) (Ioi 0)) (hL : Tendsto f (𝓝[>] 0) (𝓝 L)) :
    Tendsto (fun s => s • laplace f s) atTop (𝓝 L) := by
  have hmeas := aestronglyMeasurable_of hf
  -- we may increase `s₀`
  set a := max s₀ 1 with ha
  have ha0 : 0 < a := lt_of_lt_of_le one_pos (le_max_right _ _)
  have hint (s : ℝ) (hs : a ≤ s) : IntegrableOn (fun t => exp (-(s * t)) • f t) (Ioi 0) := by
    refine Integrable.mono hf ((by fun_prop : Continuous fun t : ℝ => exp (-(s * t))).aestronglyMeasurable.smul hmeas) ?_
    filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
    rw [norm_smul, norm_smul, norm_of_nonneg (exp_pos _).le, norm_of_nonneg (exp_pos _).le]
    refine mul_le_mul_of_nonneg_right (exp_le_exp.2 (neg_le_neg ?_)) (norm_nonneg _)
    exact mul_le_mul_of_nonneg_right ((le_max_left _ _).trans hs) (le_of_lt ht)
  set I := ∫ t in Ioi (0 : ℝ), exp (-(a * t)) * ‖f t - L‖ with hI
  have hI0 : 0 ≤ I := integral_nonneg fun t => by positivity
  rw [Metric.tendsto_atTop]
  intro ε hε
  obtain ⟨δ, hδ, hδf⟩ := mem_nhdsGT_iff_exists_Ioo_subset.1 (hL (Metric.ball_mem_nhds L (half_pos hε)))
  have hδ' : 0 < δ := hδ
  have h1 : Tendsto (fun s : ℝ => ε / 2 + s * exp (-((s - a) * δ)) * I) atTop (𝓝 (ε / 2)) := by
    have h2 := (tendsto_pow_mul_exp_neg_atTop_nhds_zero 1).comp (tendsto_id.const_mul_atTop hδ')
    have h3 := ((h2.const_mul (exp (a * δ) / δ * I)).const_add (ε / 2))
    rw [mul_zero, add_zero] at h3
    refine h3.congr fun s => ?_
    simp only [Function.comp_apply, id, pow_one]
    rw [show -((s - a) * δ) = a * δ + -(δ * s) by ring, exp_add]; field_simp
  obtain ⟨N, hN⟩ := eventually_atTop.1 (h1.eventually_lt_const (half_lt_self hε))
  refine ⟨max N a, fun s hs => ?_⟩
  have hsN := (le_max_left _ _).trans hs
  have hsa := (le_max_right _ _).trans hs
  have hs0 : 0 < s := ha0.trans_le hsa
  rw [dist_eq_norm]
  refine (norm_sub_le hs0 (hint s hsa)).trans_lt (lt_of_le_of_lt ?_ (hN s hsN))
  have h4 : ε / 2 + s * exp (-((s - a) * δ)) * I = ∫ t in Ioi (0 : ℝ),
      (ε / 2 * (s * exp (-(s * t))) + s * exp (-((s - a) * δ)) * (exp (-(a * t)) * ‖f t - L‖)) := by
    rw [integral_add (((integrableOn_kernel hs0 0).const_mul s).const_mul _) ((integrable_sub ha0 (hint a le_rfl)).const_mul _),
      integral_const_mul, integral_kernel hs0, integral_const_mul, mul_one]
  rw [h4]
  refine setIntegral_mono_on ((integrable_sub hs0 (hint s hsa)).const_mul s)
    ((((integrableOn_kernel hs0 0).const_mul s).const_mul _).add ((integrable_sub ha0 (hint a le_rfl)).const_mul _))
    measurableSet_Ioi fun t ht => ?_
  have ht0 : 0 < t := ht
  rcases lt_or_ge t δ with h | h
  · have h5 := hδf ⟨ht, h⟩
    rw [mem_preimage, Metric.mem_ball, dist_eq_norm] at h5
    have h6 : 0 ≤ s * exp (-((s - a) * δ)) * (exp (-(a * t)) * ‖f t - L‖) := by positivity
    have h7 : s * (exp (-(s * t)) * ‖f t - L‖) ≤ ε / 2 * (s * exp (-(s * t))) := by
      rw [← mul_assoc, mul_comm (ε / 2)]; gcongr
    linarith
  · have h6 : 0 ≤ ε / 2 * (s * exp (-(s * t))) := by positivity
    have h7 : exp (-(s * t)) ≤ exp (-((s - a) * δ)) * exp (-(a * t)) := by
      rw [← exp_add, exp_le_exp]; nlinarith [mul_le_mul_of_nonneg_left h (sub_nonneg.2 hsa)]
    have h8 : s * (exp (-(s * t)) * ‖f t - L‖) ≤ s * (exp (-((s - a) * δ)) * exp (-(a * t)) * ‖f t - L‖) := by gcongr
    linarith

/-- Q4272645, **Final value theorem**: if `f` is integrable on all bounded intervals `(0, R)` and `f(t)` tends to `L` as
`t → ∞`, then the Laplace transform `F` of `f` converges absolutely for all `s > 0`, and `s F(s)` tends to `L` as
`s → 0+`. -/
theorem final_value [CompleteSpace E] {f : ℝ → E} {L : E} (hf : ∀ R, IntegrableOn f (Ioc 0 R))
    (hL : Tendsto f atTop (𝓝 L)) :
    (∀ s, 0 < s → IntegrableOn (fun t => exp (-(s * t)) • f t) (Ioi 0)) ∧
      Tendsto (fun s => s • laplace f s) (𝓝[>] 0) (𝓝 L) := by
  have hmeas : AEStronglyMeasurable f (volume.restrict (Ioi 0)) := by
    have : Ioi (0 : ℝ) = ⋃ n : ℕ, Ioc 0 (n : ℝ) := by
      ext x; simp only [mem_Ioi, mem_iUnion, mem_Ioc]
      exact ⟨fun h => ⟨_, h, Nat.le_ceil x⟩, fun ⟨n, h⟩ => h.1⟩
    rw [this]
    exact aestronglyMeasurable_iUnion_iff.2 fun n => (hf n).aestronglyMeasurable
  have hint (s : ℝ) (hs : 0 < s) : IntegrableOn (fun t => exp (-(s * t)) • f t) (Ioi 0) := by
    obtain ⟨T, hT⟩ := eventually_atTop.1 (hL (Metric.ball_mem_nhds L one_pos))
    set T' := max T 0
    have hke : AEStronglyMeasurable (fun t : ℝ => exp (-(s * t))) volume :=
      (by fun_prop : Continuous fun t : ℝ => exp (-(s * t))).aestronglyMeasurable
    rw [← Ioc_union_Ioi_eq_Ioi (le_max_right T 0)]
    refine IntegrableOn.union ?_ ?_
    · refine Integrable.mono (hf T') (hke.restrict.smul (hf T').aestronglyMeasurable) ?_
      filter_upwards [ae_restrict_mem measurableSet_Ioc] with t ht
      rw [norm_smul, norm_of_nonneg (exp_pos _).le]
      refine mul_le_of_le_one_left (norm_nonneg _) (exp_le_one_iff.2 ?_)
      have := mul_pos hs ht.1; linarith
    · refine Integrable.mono' ((integrableOn_kernel hs T').mul_const (‖L‖ + 1))
        (hke.restrict.smul (hmeas.mono_measure (Measure.restrict_mono (Ioi_subset_Ioi (le_max_right _ _)) le_rfl))) ?_
      filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
      rw [norm_smul, norm_of_nonneg (exp_pos _).le]
      refine mul_le_mul_of_nonneg_left ?_ (exp_pos _).le
      have h1 := hT t ((le_max_left _ _).trans (le_of_lt ht))
      rw [Metric.mem_ball, dist_eq_norm] at h1
      have := norm_sub_norm_le (f t) L; linarith
  refine ⟨hint, ?_⟩
  rw [Metric.tendsto_nhdsWithin_nhds]
  intro ε hε
  obtain ⟨T₀, hT₀⟩ := eventually_atTop.1 (hL (Metric.ball_mem_nhds L (half_pos hε)))
  set T := max T₀ 0
  have hfL : IntegrableOn (fun t => ‖f t - L‖) (Ioc 0 T) := ((hf T).sub (by simp)).norm
  set I := ∫ t in Ioc 0 T, ‖f t - L‖ with hI
  have hI0 : 0 ≤ I := integral_nonneg fun t => norm_nonneg _
  refine ⟨ε / 2 / (I + 1), by positivity, fun {s} hs hsd => ?_⟩
  have hs0 : 0 < s := hs
  rw [dist_eq_norm, sub_zero, norm_of_nonneg hs0.le, lt_div_iff₀ (by positivity)] at hsd
  rw [dist_eq_norm]
  refine (norm_sub_le hs0 (hint s hs0)).trans_lt ?_
  have hg : IntegrableOn (fun t => s * (exp (-(s * t)) * ‖f t - L‖)) (Ioi 0) :=
    (integrable_sub (L := L) hs0 (hint s hs0)).const_mul s
  have h1 : ∫ t in Ioc 0 T, s * (exp (-(s * t)) * ‖f t - L‖) ≤ s * I := by
    rw [hI, ← integral_const_mul]
    refine setIntegral_mono_on (hg.mono_set Ioc_subset_Ioi_self) (hfL.const_mul s) measurableSet_Ioc fun t ht => ?_
    have : exp (-(s * t)) ≤ 1 := exp_le_one_iff.2 (by have := mul_pos hs0 ht.1; linarith)
    refine mul_le_mul_of_nonneg_left ?_ hs0.le
    exact mul_le_of_le_one_left (norm_nonneg _) this
  have h2 : ∫ t in Ioi T, s * (exp (-(s * t)) * ‖f t - L‖) ≤ ε / 2 := by
    have hk : IntegrableOn (fun t => ε / 2 * (s * exp (-(s * t)))) (Ioi 0) :=
      ((integrableOn_kernel hs0 0).const_mul s).const_mul (ε / 2)
    calc _ ≤ ∫ t in Ioi T, ε / 2 * (s * exp (-(s * t))) := by
          refine setIntegral_mono_on (hg.mono_set (Ioi_subset_Ioi (le_max_right _ _)))
            (hk.mono_set (Ioi_subset_Ioi (le_max_right _ _))) measurableSet_Ioi fun t ht => ?_
          have h3 := hT₀ t ((le_max_left _ _).trans (le_of_lt ht))
          rw [Metric.mem_ball, dist_eq_norm] at h3
          rw [← mul_assoc, mul_comm (ε / 2)]; gcongr
      _ ≤ ∫ t in Ioi (0 : ℝ), ε / 2 * (s * exp (-(s * t))) :=
          setIntegral_mono_set hk (.of_forall fun t => by positivity)
            (.of_forall fun _ h => Ioi_subset_Ioi (le_max_right T₀ 0) h)
      _ = ε / 2 := by rw [integral_const_mul, integral_kernel hs0, mul_one]
  rw [← Ioc_union_Ioi_eq_Ioi (le_max_right T₀ 0), setIntegral_union (Ioc_disjoint_Ioi le_rfl) measurableSet_Ioi
    (hg.mono_set Ioc_subset_Ioi_self) (hg.mono_set (Ioi_subset_Ioi (le_max_right _ _)))]
  have h5 : s * I ≤ s * (I + 1) := by gcongr; linarith
  linarith

end Thousand.LaplaceValue
