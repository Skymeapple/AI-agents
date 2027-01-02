import Mathlib
import Undergrad.Distributions

/-!
# The fundamental solution of the wave equation in one space dimension

Entry 133 of the undergraduate list. Points of `ℝ × ℝ` are `(x, t)`.
-/

open MeasureTheory Filter Topology Set TopologicalSpace
open scoped Distributions ContDiff
open LineDeriv

namespace Undergrad.Wave

/-- `E(x, t) = 1 / (2c)` if `|x| < ct`, and `0` otherwise. -/
noncomputable def waveFund (c : ℝ) : ℝ × ℝ → ℝ :=
  {p : ℝ × ℝ | |p.1| < c * p.2}.indicator fun _ => (2 * c)⁻¹

lemma isOpen_cone (c : ℝ) : IsOpen {p : ℝ × ℝ | |p.1| < c * p.2} :=
  isOpen_lt (by fun_prop) (by fun_prop)

lemma locallyIntegrable_waveFund (c : ℝ) : LocallyIntegrable (waveFund c) :=
  (locallyIntegrable_const _).indicator (isOpen_cone c).measurableSet

variable (ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ))

lemma hasDerivAt_line {γ : ℝ → ℝ × ℝ} {v : ℝ × ℝ} {s : ℝ} (hγ : HasDerivAt γ v s) :
    HasDerivAt (fun s => ψ (γ s)) ((∂_{v} ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)) (γ s)) s := by
  rw [Distributions.lineDeriv_testFunction_apply]
  exact ((ψ.contDiff.differentiable (by simp) _).hasFDerivAt).comp_hasDerivAt s hγ

lemma compact_line (a b k : ℝ) :
    HasCompactSupport fun t : ℝ => ψ (a + k * t, b + t) := by
  refine HasCompactSupport.comp_isClosedEmbedding (g := fun t : ℝ => ((a + k * t, b + t) : ℝ × ℝ))
    ψ.hasCompactSupport ?_
  refine (AntilipschitzWith.isClosedEmbedding (K := 1) (fun s t => ?_)
    (LipschitzWith.uniformContinuous (K := Real.toNNReal (|k| + 1)) (.of_dist_le_mul fun s t => ?_)))
  · rw [ENNReal.coe_one, one_mul, Prod.edist_eq]
    refine le_trans (le_of_eq ?_) (le_max_right _ _)
    simp
  · rw [Prod.dist_eq, Real.coe_toNNReal _ (by positivity)]
    simp only [dist_add_left, Real.dist_eq]
    refine max_le ?_ ?_
    · rw [← mul_sub, abs_mul]; nlinarith [abs_nonneg (s - t)]
    · nlinarith [abs_nonneg (s - t), abs_nonneg k, mul_nonneg (abs_nonneg k) (abs_nonneg (s - t))]

/-- Integral of a derivative along a half-line of finite slope. -/
lemma integral_line (k s : ℝ) :
    ∫ t in Ioi s, (∂_{((k, 1) : ℝ × ℝ)} ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)) (k * t, t) =
      -ψ (k * s, s) := by
  have hd : ∀ t : ℝ, HasDerivAt (fun t : ℝ => ((k * t, t) : ℝ × ℝ)) (k, 1) t := fun t => by
    simpa using ((hasDerivAt_id t).const_mul k).prodMk (hasDerivAt_id t)
  have h := HasCompactSupport.integral_Ioi_deriv_eq (f := fun t => ψ (k * t, t))
    ((ψ.contDiff.of_le (by simp)).comp (by fun_prop)) (by simpa using compact_line ψ 0 0 k) s
  rwa [funext fun t => (hasDerivAt_line ψ (hd t)).deriv] at h

lemma integral_vertical (x s : ℝ) :
    ∫ t in Ioi s, (∂_{((0, 1) : ℝ × ℝ)} ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)) (x, t) = -ψ (x, s) := by
  have hd : ∀ t : ℝ, HasDerivAt (fun t : ℝ => ((x, t) : ℝ × ℝ)) (0, 1) t := fun t =>
    (hasDerivAt_const t x).prodMk (hasDerivAt_id t)
  have h := HasCompactSupport.integral_Ioi_deriv_eq (f := fun t => ψ (x, t))
    ((ψ.contDiff.of_le (by simp)).comp (by fun_prop)) (by simpa using compact_line ψ x 0 0) s
  rwa [funext fun t => (hasDerivAt_line ψ (hd t)).deriv] at h

lemma integral_horizontal (t a b : ℝ) :
    ∫ x in a..b, (∂_{((1, 0) : ℝ × ℝ)} ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)) (x, t) =
      ψ (b, t) - ψ (a, t) := by
  have hd : ∀ x : ℝ, HasDerivAt (fun x : ℝ => ((x, t) : ℝ × ℝ)) (1, 0) x := fun x =>
    (hasDerivAt_id x).prodMk (hasDerivAt_const x t)
  refine intervalIntegral.integral_eq_sub_of_hasDerivAt (f := fun x => ψ (x, t))
    (fun x _ => hasDerivAt_line ψ (hd x)) ?_
  have := (∂_{((1, 0) : ℝ × ℝ)} ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)).contDiff.continuous
  exact (by fun_prop : Continuous fun x : ℝ =>
    (∂_{((1, 0) : ℝ × ℝ)} ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)) (x, t)).intervalIntegrable _ _

lemma integrable_cone (c : ℝ) :
    Integrable ({p : ℝ × ℝ | |p.1| < c * p.2}.indicator ψ) (volume.prod volume) :=
  (ψ.contDiff.continuous.integrable_of_hasCompactSupport ψ.hasCompactSupport).indicator
    (isOpen_cone c).measurableSet

variable {c : ℝ}

/-- `∫∫_{|x| < ct} ∂ₜψ = -∫ ψ(x, |x|/c) dx`. -/
lemma integral_cone_t (hc : 0 < c) :
    ∫ p, {p : ℝ × ℝ | |p.1| < c * p.2}.indicator
      (∂_{((0, 1) : ℝ × ℝ)} ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)) p = -∫ x : ℝ, ψ (x, |x| / c) := by
  rw [Measure.volume_eq_prod, integral_prod _ (integrable_cone _ c), ← integral_neg]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  simp only
  rw [← integral_vertical, ← integral_indicator measurableSet_Ioi]
  refine integral_congr_ae (ae_of_all _ fun t => ?_)
  have : |x| < c * t ↔ |x| / c < t := (div_lt_iff₀' hc).symm
  simp only [indicator, mem_ofPred_eq, mem_Ioi, this]

/-- `∫∫_{|x| < ct} ∂ₓψ = ∫_{t > 0} (ψ(ct, t) - ψ(-ct, t)) dt`. -/
lemma integral_cone_x (hc : 0 < c) :
    ∫ p, {p : ℝ × ℝ | |p.1| < c * p.2}.indicator
      (∂_{((1, 0) : ℝ × ℝ)} ψ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)) p =
      ∫ t in Ioi (0 : ℝ), (ψ (c * t, t) - ψ (-c * t, t)) := by
  rw [Measure.volume_eq_prod, integral_prod_symm _ (integrable_cone _ c),
    ← integral_indicator measurableSet_Ioi]
  refine integral_congr_ae (ae_of_all _ fun t => ?_)
  simp only
  by_cases ht : 0 < t
  · have hct : 0 < c * t := by positivity
    rw [indicator_of_mem (show t ∈ Ioi (0 : ℝ) from ht), ← integral_horizontal,
      intervalIntegral.integral_of_le (by linarith), integral_Ioc_eq_integral_Ioo,
      ← integral_indicator measurableSet_Ioo]
    refine integral_congr_ae (ae_of_all _ fun x => ?_)
    have : |x| < c * t ↔ -c * t < x ∧ x < c * t := by rw [abs_lt, neg_mul]
    simp only [indicator, mem_ofPred_eq, mem_Ioo, this]
  · rw [indicator_of_notMem (show t ∉ Ioi (0 : ℝ) from ht)]
    have hct : c * t ≤ 0 := mul_nonpos_of_nonneg_of_nonpos hc.le (not_lt.1 ht)
    have : ∀ x : ℝ, ¬ |x| < c * t := fun x h => by linarith [abs_nonneg x]
    simp [indicator, this]

lemma integrableOn_line (k : ℝ) : IntegrableOn (fun t : ℝ => ψ (k * t, t)) (Ioi 0) := by
  have := ψ.contDiff.continuous
  exact ((by fun_prop : Continuous fun t : ℝ => ψ (k * t, t)).integrable_of_hasCompactSupport
    (by simpa using compact_line ψ 0 0 k)).integrableOn

/-- `∫ ψ(x, |x|/c) dx = c ∫_{t > 0} (ψ(ct, t) + ψ(-ct, t)) dt`. -/
lemma integral_abs_line (hc : 0 < c) :
    ∫ x : ℝ, ψ (x, |x| / c) = c * ∫ t in Ioi (0 : ℝ), (ψ (c * t, t) + ψ (-c * t, t)) := by
  have hψ := ψ.contDiff.continuous
  have hcs : HasCompactSupport fun x : ℝ => ψ (x, |x| / c) := by
    obtain ⟨R, hR⟩ := ψ.hasCompactSupport.isCompact.isBounded.subset_closedBall (0 : ℝ × ℝ)
    refine HasCompactSupport.of_support_subset_isCompact (isCompact_closedBall (0 : ℝ) R)
      fun x hx => ?_
    have := hR (subset_tsupport _ hx)
    rw [mem_closedBall_zero_iff, Prod.norm_def] at this
    exact mem_closedBall_zero_iff.2 ((le_max_left _ _).trans this)
  have hi : Integrable fun x : ℝ => ψ (x, |x| / c) :=
    (by fun_prop : Continuous fun x : ℝ => ψ (x, |x| / c)).integrable_of_hasCompactSupport hcs
  have e1 : ∫ x in Ioi (0 : ℝ), ψ (x, |x| / c) = c * ∫ t in Ioi (0 : ℝ), ψ (c * t, t) := by
    have := integral_comp_mul_left_Ioi (fun x : ℝ => ψ (x, |x| / c)) 0 hc
    rw [mul_zero, smul_eq_mul] at this
    rw [← mul_inv_cancel_left₀ hc.ne' (∫ x in Ioi (0 : ℝ), ψ (x, |x| / c)), ← this]
    congr 1
    refine setIntegral_congr_fun measurableSet_Ioi fun t ht => ?_
    have ht' : 0 < t := ht
    simp only [abs_of_pos (mul_pos hc ht'), mul_div_cancel_left₀ _ hc.ne']
  have e2 : ∫ x in Iic (0 : ℝ), ψ (x, |x| / c) = c * ∫ t in Ioi (0 : ℝ), ψ (-c * t, t) := by
    have h1 := integral_comp_neg_Iic (0 : ℝ) fun x : ℝ => ψ (-x, |x| / c)
    simp only [neg_neg, abs_neg, neg_zero] at h1
    have := integral_comp_mul_left_Ioi (fun x : ℝ => ψ (-x, |x| / c)) 0 hc
    rw [mul_zero, smul_eq_mul] at this
    rw [h1, ← mul_inv_cancel_left₀ hc.ne' (∫ x in Ioi (0 : ℝ), ψ (-x, |x| / c)), ← this]
    congr 1
    refine setIntegral_congr_fun measurableSet_Ioi fun t ht => ?_
    have ht' : 0 < t := ht
    simp only [abs_of_pos (mul_pos hc ht'), mul_div_cancel_left₀ _ hc.ne', neg_mul]
  rw [← intervalIntegral.integral_Iic_add_Ioi (b := 0) hi.integrableOn hi.integrableOn, e1, e2,
    integral_add (integrableOn_line ψ c) (integrableOn_line ψ (-c))]
  ring

/-- Entry 133, the **fundamental solution of the wave operator** in one space dimension: for `c > 0`
the function `E(x, t) = 1/(2c)` for `|x| < ct`, and `0` otherwise, satisfies
`∂ₜ² E - c² ∂ₓ² E = δ₀` in `𝓓'(ℝ²)`. -/
theorem wave_fundamental (hc : 0 < c) :
    ∂_{((0, 1) : ℝ × ℝ)} (∂_{((0, 1) : ℝ × ℝ)}
        (Distribution.ofFun (⊤ : Opens (ℝ × ℝ)) (waveFund c) volume ⊤)) -
      c ^ 2 • ∂_{((1, 0) : ℝ × ℝ)} (∂_{((1, 0) : ℝ × ℝ)}
        (Distribution.ofFun (⊤ : Opens (ℝ × ℝ)) (waveFund c) volume ⊤)) =
      Distribution.delta 0 := by
  ext φ
  have hE : ∀ χ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ),
      Distribution.ofFun (⊤ : Opens (ℝ × ℝ)) (waveFund c) volume ⊤ χ =
        (2 * c)⁻¹ * ∫ p, {p : ℝ × ℝ | |p.1| < c * p.2}.indicator χ p := fun χ => by
    rw [Distribution.ofFun_apply ((locallyIntegrable_waveFund c).locallyIntegrableOn _),
      ← integral_const_mul]
    refine integral_congr_ae (ae_of_all _ fun p => ?_)
    by_cases hp : p ∈ {p : ℝ × ℝ | |p.1| < c * p.2}
    · simp only [waveFund, indicator_of_mem hp, smul_eq_mul, mul_comm]
    · simp only [waveFund, indicator_of_notMem hp, smul_zero, mul_zero]
  have h2 : ∀ v : ℝ × ℝ, ∂_{v} (∂_{v}
      (Distribution.ofFun (⊤ : Opens (ℝ × ℝ)) (waveFund c) volume ⊤)) φ =
      Distribution.ofFun (⊤ : Opens (ℝ × ℝ)) (waveFund c) volume ⊤ (∂_{v} (∂_{v} φ)) := fun v => by
    rw [Distribution.lineDerivOp_apply_apply, Distribution.lineDerivOp_apply_apply, map_neg,
      lineDerivOp_neg, map_neg, neg_neg]
  rw [sub_apply, smul_apply, h2, h2, hE, hE, integral_cone_t _ hc, integral_cone_x _ hc,
    integral_abs_line _ hc, Distribution.delta_apply]
  set T : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ) := ∂_{((0, 1) : ℝ × ℝ)} φ
  set X : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ) := ∂_{((1, 0) : ℝ × ℝ)} φ
  have hk : ∀ k : ℝ, (∫ t in Ioi (0 : ℝ), T (k * t, t)) + k * ∫ t in Ioi (0 : ℝ), X (k * t, t) =
      -φ 0 := fun k => by
    have h := integral_line φ k 0
    have e : ∀ t : ℝ, (∂_{((k, 1) : ℝ × ℝ)} φ : 𝓓((⊤ : Opens (ℝ × ℝ)), ℝ)) (k * t, t) =
        T (k * t, t) + k * X (k * t, t) := fun t => by
      simp only [T, X, Distributions.lineDeriv_testFunction_apply]
      rw [show ((k, 1) : ℝ × ℝ) = (0, 1) + k • (1, 0) by simp, map_add, map_smul, smul_eq_mul]
    simp only [e] at h
    rw [integral_add (integrableOn_line T k) ((integrableOn_line X k).const_mul k),
      integral_const_mul] at h
    rw [h]; simp; rfl
  rw [integral_add (integrableOn_line T c) (integrableOn_line T (-c)),
    integral_sub (integrableOn_line X c) (integrableOn_line X (-c))]
  have h3 := hk c
  have h4 := hk (-c)
  simp only [smul_eq_mul]
  have : (2 * c)⁻¹ * (2 * c) = 1 := inv_mul_cancel₀ (by positivity)
  linear_combination (-(2 * c)⁻¹ * c) * h3 + (-(2 * c)⁻¹ * c) * h4 + φ 0 * this

end Undergrad.Wave
