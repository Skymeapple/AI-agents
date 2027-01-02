import Mathlib.Probability.CentralLimitTheorem
import Mathlib.MeasureTheory.Measure.LevyConvergence
import Mathlib.Tactic
import Thousand.ProbabilityCharFunTools

/-!
# Lyapunov's central limit theorem
-/

open MeasureTheory ProbabilityTheory Filter Topology
open Thousand.CharFunTools

namespace Thousand.Lyapunov

variable {Ω Ω' : Type*} [MeasurableSpace Ω] [MeasurableSpace Ω'] {P : Measure Ω} {P' : Measure Ω'}
  [IsProbabilityMeasure P] [IsProbabilityMeasure P'] {X : ℕ → Ω → ℝ} {Z : Ω' → ℝ}

theorem rpow_two_add {δ : ℝ} (hδ : 0 < δ) (y : ℝ) : |y| ^ (2 + δ) = y ^ 2 * |y| ^ δ := by
  rcases eq_or_ne y 0 with rfl | h
  · rw [abs_zero, Real.zero_rpow (by linarith)]; simp
  · rw [Real.rpow_add (abs_pos.2 h)]; norm_cast; rw [sq_abs]

theorem sq_le_add {δ ε : ℝ} (hδ : 0 < δ) (hε : 0 < ε) (y : ℝ) :
    y ^ 2 ≤ ε ^ 2 + |y| ^ (2 + δ) / ε ^ δ := by
  have h3 : 0 < ε ^ δ := Real.rpow_pos_of_pos hε δ
  rcases le_total |y| ε with h | h
  · have : y ^ 2 ≤ ε ^ 2 := by rw [← sq_abs]; gcongr
    have h2 : 0 ≤ |y| ^ (2 + δ) / ε ^ δ := by positivity
    linarith
  · have h2 : ε ^ δ ≤ |y| ^ δ := Real.rpow_le_rpow hε.le h hδ.le
    rw [rpow_two_add hδ]
    have : y ^ 2 ≤ y ^ 2 * |y| ^ δ / ε ^ δ := by rw [le_div_iff₀ h3]; gcongr
    nlinarith [sq_nonneg ε]

theorem min_le_add {δ ε : ℝ} (hδ : 0 < δ) (hε : 0 < ε) (y : ℝ) :
    min (y ^ 2) (|y| ^ 3) ≤ ε * y ^ 2 + |y| ^ (2 + δ) / ε ^ δ := by
  have h3 : 0 < ε ^ δ := Real.rpow_pos_of_pos hε δ
  rcases le_total |y| ε with h | h
  · have h2 : 0 ≤ |y| ^ (2 + δ) / ε ^ δ := by positivity
    have : |y| ^ 3 ≤ ε * y ^ 2 := by rw [← sq_abs, pow_succ, mul_comm]; gcongr
    linarith [min_le_right (y ^ 2) (|y| ^ 3)]
  · have h2 : ε ^ δ ≤ |y| ^ δ := Real.rpow_le_rpow hε.le h hδ.le
    rw [rpow_two_add hδ]
    have : y ^ 2 ≤ y ^ 2 * |y| ^ δ / ε ^ δ := by rw [le_div_iff₀ h3]; gcongr
    have h4 : 0 ≤ ε * y ^ 2 := by positivity
    linarith [min_le_left (y ^ 2) (|y| ^ 3)]

theorem abs_exp_neg_sub_le {u : ℝ} (hu : 0 ≤ u) : |Real.exp (-u) - (1 - u)| ≤ u ^ 2 := by
  have h1 := Real.add_one_le_exp (-u)
  rw [abs_of_nonneg (by linarith)]
  rcases le_total u 1 with h | h
  · have := Real.abs_exp_sub_one_sub_id_le (x := -u) (by rw [abs_neg, abs_of_nonneg hu]; exact h)
    have h2 := (le_abs_self _).trans this
    rw [neg_sq] at h2; linarith
  · have : Real.exp (-u) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
    nlinarith

section One

variable {Y : Ω → ℝ} {δ : ℝ}

theorem integrable_rpow (hδ : 0 < δ) (hY : MemLp Y (ENNReal.ofReal (2 + δ)) P) :
    Integrable (fun ω => |Y ω| ^ (2 + δ)) P := by
  have h := hY.integrable_norm_rpow (by simpa using by linarith) ENNReal.ofReal_ne_top
  rw [ENNReal.toReal_ofReal (by linarith)] at h
  exact h

theorem memLp_two (hδ : 0 < δ) (hY : MemLp Y (ENNReal.ofReal (2 + δ)) P) : MemLp Y 2 P :=
  hY.mono_exponent (by
    rw [show (2 : ENNReal) = ENNReal.ofReal 2 by simp]; exact ENNReal.ofReal_le_ofReal (by linarith))

/-- Distance between the characteristic function of a centred variable and the one of the normal law
with the same variance. -/
theorem norm_charFun_sub_exp_le (hδ : 0 < δ) (hY : MemLp Y (ENNReal.ofReal (2 + δ)) P)
    (h0 : ∫ ω, Y ω ∂P = 0) (t : ℝ) {ε : ℝ} (hε : 0 < ε) :
    ‖charFun (P.map Y) t - (Real.exp (-(t ^ 2 * Var[Y; P] / 2)) : ℝ)‖ ≤
      4 * (ε * (t ^ 2 * Var[Y; P]) + |t| ^ (2 + δ) * (∫ ω, |Y ω| ^ (2 + δ) ∂P) / ε ^ δ) +
        (t ^ 2 * Var[Y; P] / 2) ^ 2 := by
  have hY2 := memLp_two hδ hY
  have hv : Var[Y; P] = ∫ ω, Y ω ^ 2 ∂P := by
    rw [variance_eq_integral hY2.aestronglyMeasurable.aemeasurable, h0]; simp
  have hsq := hY2.integrable_sq
  have hr := integrable_rpow hδ hY
  have h1 := norm_charFun_sub_le hY2 h0 t
  have h2 := abs_exp_neg_sub_le (u := t ^ 2 * Var[Y; P] / 2)
    (by have := variance_nonneg Y P; positivity)
  have hI1 : Integrable (fun ω => ε * (t * Y ω) ^ 2) P := by
    simpa [mul_pow] using (hsq.const_mul (t ^ 2)).const_mul ε
  have hpow (ω : Ω) : |t * Y ω| ^ (2 + δ) = |t| ^ (2 + δ) * |Y ω| ^ (2 + δ) := by
    rw [abs_mul, Real.mul_rpow (abs_nonneg _) (abs_nonneg _)]
  have hI2 : Integrable (fun ω => |t * Y ω| ^ (2 + δ) / ε ^ δ) P := by
    simp_rw [hpow]; exact (hr.const_mul _).div_const _
  have h3 : ∫ ω, min ((t * Y ω) ^ 2) (|t * Y ω| ^ 3) ∂P ≤
      ε * (t ^ 2 * Var[Y; P]) + |t| ^ (2 + δ) * (∫ ω, |Y ω| ^ (2 + δ) ∂P) / ε ^ δ := by
    calc _ ≤ ∫ ω, (ε * (t * Y ω) ^ 2 + |t * Y ω| ^ (2 + δ) / ε ^ δ) ∂P := by
          refine integral_mono_of_nonneg (ae_of_all _ fun ω => by positivity) (hI1.add hI2)
            (ae_of_all _ fun ω => min_le_add hδ hε _)
      _ = _ := by
          rw [integral_add hI1 hI2]
          simp_rw [hpow, mul_pow]
          rw [integral_const_mul, integral_const_mul, integral_div, integral_const_mul, hv]
  have h4 : ‖((1 - t ^ 2 * Var[Y; P] / 2 : ℝ) : ℂ) - (Real.exp (-(t ^ 2 * Var[Y; P] / 2)) : ℝ)‖ ≤
      (t ^ 2 * Var[Y; P] / 2) ^ 2 := by
    rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs, abs_sub_comm]; exact h2
  calc _ ≤ _ := norm_sub_le_norm_sub_add_norm_sub _ ((1 - t ^ 2 * Var[Y; P] / 2 : ℝ) : ℂ) _
    _ ≤ _ := by gcongr; exact h1.trans (by gcongr)

theorem variance_le_add (hδ : 0 < δ) (hY : MemLp Y (ENNReal.ofReal (2 + δ)) P)
    (h0 : ∫ ω, Y ω ∂P = 0) {ε : ℝ} (hε : 0 < ε) :
    Var[Y; P] ≤ ε ^ 2 + (∫ ω, |Y ω| ^ (2 + δ) ∂P) / ε ^ δ := by
  have hY2 := memLp_two hδ hY
  rw [variance_eq_integral hY2.aestronglyMeasurable.aemeasurable, h0]
  simp only [sub_zero]
  calc _ ≤ ∫ ω, (ε ^ 2 + |Y ω| ^ (2 + δ) / ε ^ δ) ∂P :=
        integral_mono hY2.integrable_sq ((integrable_const _).add ((integrable_rpow hδ hY).div_const _))
          fun ω => sq_le_add hδ hε _
    _ = _ := by
        rw [integral_add (integrable_const _) ((integrable_rpow hδ hY).div_const _), integral_div]; simp

end One

/-- `s n`, the standard deviation of `X 0 + … + X (n - 1)` for independent summands. -/
noncomputable def sd (X : ℕ → Ω → ℝ) (P : Measure Ω) (n : ℕ) : ℝ :=
  √(∑ i ∈ Finset.range n, Var[X i; P])

/-- The Lyapunov ratio `(1 / s n ^ (2 + δ)) ∑_{i < n} E |X i - E X i| ^ (2 + δ)`. -/
noncomputable def ratio (X : ℕ → Ω → ℝ) (P : Measure Ω) (δ : ℝ) (n : ℕ) : ℝ :=
  (∑ i ∈ Finset.range n, ∫ ω, |X i ω - ∫ ω', X i ω' ∂P| ^ (2 + δ) ∂P) / sd X P n ^ (2 + δ)

/-- The quantitative estimate behind the theorem. -/
theorem norm_charFun_sub_gaussian_le {δ : ℝ} (hδ : 0 < δ)
    (hX : ∀ i, MemLp (X i) (ENNReal.ofReal (2 + δ)) P) (hi : iIndepFun X P) {n : ℕ}
    (hs : 0 < sd X P n) (t : ℝ) {ε : ℝ} (hε : 0 < ε) :
    ‖charFun (P.map fun ω => (∑ i ∈ Finset.range n, (X i ω - ∫ ω', X i ω' ∂P)) / sd X P n) t -
        Complex.exp (-t ^ 2 / 2)‖ ≤
      (4 * ε * t ^ 2 + t ^ 4 / 4 * ε ^ 2) +
        (4 * |t| ^ (2 + δ) / ε ^ δ + t ^ 4 / 4 / ε ^ δ) * ratio X P δ n := by
  set s := sd X P n with hsdef
  let Y : ℕ → Ω → ℝ := fun i ω => X i ω - ∫ ω', X i ω' ∂P
  let m : ℕ → ℝ := fun i => ∫ ω, |Y i ω| ^ (2 + δ) ∂P
  have hY (i : ℕ) : MemLp (Y i) (ENNReal.ofReal (2 + δ)) P := (hX i).sub (memLp_const _)
  have hX2 (i : ℕ) := memLp_two hδ (hX i)
  have h0 (i : ℕ) : ∫ ω, Y i ω ∂P = 0 := by
    simp only [Y]
    rw [integral_sub ((hX2 i).integrable one_le_two) (integrable_const _)]; simp
  have hv (i : ℕ) : Var[Y i; P] = Var[X i; P] := variance_sub_const (hX2 i).aestronglyMeasurable _
  have hYi : iIndepFun Y P := hi.comp (fun i x => x - ∫ ω', X i ω' ∂P) fun i => by fun_prop
  have hYm (i : ℕ) : AEMeasurable (Y i) P := (hY i).aestronglyMeasurable.aemeasurable
  have hs2 : ∑ i ∈ Finset.range n, Var[X i; P] = s ^ 2 :=
    (Real.sq_sqrt (Finset.sum_nonneg fun _ _ => variance_nonneg _ _)).symm
  have hm0 (i : ℕ) : 0 ≤ m i := integral_nonneg fun _ => by positivity
  have hspow : s ^ (2 + δ) = s ^ 2 * s ^ δ := by
    have := rpow_two_add hδ s; rwa [abs_of_pos hs] at this
  have hsδ : 0 < s ^ δ := Real.rpow_pos_of_pos hs δ
  have hεδ : 0 < ε ^ δ := Real.rpow_pos_of_pos hε δ
  set τ := t / s with hτ
  have hφ : charFun (P.map fun ω => (∑ i ∈ Finset.range n, (X i ω - ∫ ω', X i ω' ∂P)) / s) t =
      ∏ i ∈ Finset.range n, charFun (P.map (Y i)) τ := by
    have h1 := (hYi.restrict (Finset.range n)).charFun_map_fun_finsetSum_eq_prod fun i _ => hYm i
    have h2 : (fun ω => (∑ i ∈ Finset.range n, (X i ω - ∫ ω', X i ω' ∂P)) / s) =
        fun ω => s⁻¹ * ∑ i ∈ Finset.range n, Y i ω := by ext ω; rw [div_eq_inv_mul]
    have h3 := congrFun h1 τ
    rw [Finset.prod_apply] at h3
    rw [h2, ← h3, charFun_map_mul_comp (Finset.aemeasurable_fun_sum _ fun i _ => hYm i), hτ,
      inv_mul_eq_div]
  have hg : Complex.exp (-t ^ 2 / 2) =
      ∏ i ∈ Finset.range n, ((Real.exp (-(τ ^ 2 * Var[Y i; P] / 2)) : ℝ) : ℂ) := by
    rw [← Complex.ofReal_prod, ← Real.exp_sum, Finset.sum_neg_distrib, ← Finset.sum_div,
      ← Finset.mul_sum]
    simp_rw [hv]
    rw [hs2, hτ, div_pow, div_mul_cancel₀ _ (by positivity)]
    push_cast; ring_nf
  have hvar (i : ℕ) : Var[X i; P] ≤ s ^ 2 * ε ^ 2 + m i / (s ^ δ * ε ^ δ) := by
    have := variance_le_add hδ (hY i) (h0 i) (mul_pos hs hε)
    rwa [hv, mul_pow, Real.mul_rpow hs.le hε.le] at this
  have hmle (i : ℕ) (hi : i ∈ Finset.range n) : m i ≤ ∑ j ∈ Finset.range n, m j :=
    Finset.single_le_sum (fun j _ => hm0 j) hi
  have hR : ratio X P δ n = (∑ i ∈ Finset.range n, m i) / (s ^ 2 * s ^ δ) := by rw [ratio, ← hsdef, hspow]
  have ht2 : τ ^ 2 * s ^ 2 = t ^ 2 := by rw [hτ]; field_simp
  have htδ : |τ| ^ (2 + δ) = |t| ^ (2 + δ) / (s ^ 2 * s ^ δ) := by
    rw [hτ, abs_div, abs_of_pos hs, Real.div_rpow (abs_nonneg _) hs.le, hspow]
  rw [hφ, hg]
  have hV0 (i : ℕ) := variance_nonneg (X i) P
  have hu (i : ℕ) (hi : i ∈ Finset.range n) :
      τ ^ 2 * Var[X i; P] / 2 ≤ t ^ 2 / 2 * (ε ^ 2 + ratio X P δ n / ε ^ δ) := by
    have h1 := (hvar i).trans (add_le_add_right (div_le_div_of_nonneg_right (hmle i hi)
      (by positivity : 0 ≤ s ^ δ * ε ^ δ)) _)
    calc _ ≤ τ ^ 2 * (s ^ 2 * ε ^ 2 + (∑ j ∈ Finset.range n, m j) / (s ^ δ * ε ^ δ)) / 2 := by gcongr
      _ = _ := by rw [hR, hτ]; field_simp
  calc _ ≤ ∑ i ∈ Finset.range n, ‖charFun (P.map (Y i)) τ -
        ((Real.exp (-(τ ^ 2 * Var[Y i; P] / 2)) : ℝ) : ℂ)‖ := by
        refine norm_prod_sub_prod_le _ (fun i _ => ?_) fun i _ => ?_
        · have : IsProbabilityMeasure (P.map (Y i)) := inferInstance
          exact norm_charFun_le_one _
        · rw [Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_le_one_iff, hv]
          have := hV0 i
          rw [neg_nonpos]; positivity
    _ ≤ ∑ i ∈ Finset.range n, (4 * (ε * (τ ^ 2 * Var[X i; P]) + |τ| ^ (2 + δ) * m i / ε ^ δ) +
          (t ^ 2 / 2 * (ε ^ 2 + ratio X P δ n / ε ^ δ)) * (τ ^ 2 * Var[X i; P] / 2)) := by
        refine Finset.sum_le_sum fun i hi => ?_
        have h1 := norm_charFun_sub_exp_le hδ (hY i) (h0 i) τ hε
        rw [hv] at h1 ⊢
        refine h1.trans ?_
        rw [sq (τ ^ 2 * Var[X i; P] / 2)]
        have := hV0 i
        have := hu i hi
        gcongr
    _ = 4 * (ε * (τ ^ 2 * s ^ 2) + |τ| ^ (2 + δ) * (∑ i ∈ Finset.range n, m i) / ε ^ δ) +
          (t ^ 2 / 2 * (ε ^ 2 + ratio X P δ n / ε ^ δ)) * (τ ^ 2 * s ^ 2 / 2) := by
        rw [Finset.sum_add_distrib, ← Finset.mul_sum, Finset.sum_add_distrib, ← Finset.mul_sum,
          ← Finset.mul_sum, ← Finset.sum_div, ← Finset.mul_sum, ← Finset.mul_sum, ← Finset.sum_div,
          ← Finset.mul_sum, hs2]
    _ = _ := by rw [ht2, htδ, hR]; field_simp; ring

/-- Q190391X, **Lyapunov's central limit theorem**: let `X 0, X 1, …` be independent real random
variables, not necessarily identically distributed and not all almost surely constant, with finite
absolute moments of order `2 + δ` for some `δ > 0`. Let `s n ^ 2` be the sum of the variances of the
first `n` of them. If Lyapunov's condition
`(1 / s n ^ (2 + δ)) ∑_{i < n} E |X i - E X i| ^ (2 + δ) → 0` holds, then
`(1 / s n) ∑_{i < n} (X i - E X i)` converges in distribution to a standard normal variable `Z`. -/
theorem lyapunov_clt {δ : ℝ} (hδ : 0 < δ) (hX : ∀ i, MemLp (X i) (ENNReal.ofReal (2 + δ)) P)
    (hi : iIndepFun X P) (hne : ∃ i, Var[X i; P] ≠ 0) (hL : Tendsto (ratio X P δ) atTop (𝓝 0))
    (hZ : HasLaw Z (gaussianReal 0 1) P') :
    TendstoInDistribution
      (fun n ω => (∑ i ∈ Finset.range n, (X i ω - ∫ ω', X i ω' ∂P)) / sd X P n)
      atTop Z (fun _ => P) P' where
  forall_aemeasurable n := (Finset.aemeasurable_fun_sum _ fun i _ =>
    (hX i).aestronglyMeasurable.aemeasurable.sub_const _).div_const _
  aemeasurable_limit := hZ.aemeasurable
  tendsto := by
    refine ProbabilityMeasure.tendsto_iff_tendsto_charFun.2 fun t => ?_
    rw! [hZ.map_eq]
    have hg : charFun (gaussianReal 0 1) t = Complex.exp (-t ^ 2 / 2) := by
      simp [charFun_gaussianReal, neg_div]
    show Tendsto (fun n => charFun (P.map fun ω =>
      (∑ i ∈ Finset.range n, (X i ω - ∫ ω', X i ω' ∂P)) / sd X P n) t) atTop
      (𝓝 (charFun (gaussianReal 0 1) t))
    rw [hg, Metric.tendsto_nhds]
    intro η hη
    have hspos : ∀ᶠ n in atTop, 0 < sd X P n := by
      obtain ⟨i, hi⟩ := hne
      filter_upwards [eventually_gt_atTop i] with n hn
      exact Real.sqrt_pos.2 (Finset.sum_pos' (fun _ _ => variance_nonneg _ _)
        ⟨i, Finset.mem_range.2 hn, (variance_nonneg _ _).lt_of_ne' hi⟩)
    obtain ⟨ε, hε, hεη⟩ : ∃ ε > 0, 4 * ε * t ^ 2 + t ^ 4 / 4 * ε ^ 2 < η := by
      have : Tendsto (fun ε : ℝ => 4 * ε * t ^ 2 + t ^ 4 / 4 * ε ^ 2) (𝓝[>] 0) (𝓝 0) := by
        have h : Continuous fun ε : ℝ => 4 * ε * t ^ 2 + t ^ 4 / 4 * ε ^ 2 := by fun_prop
        simpa using (h.tendsto 0).mono_left nhdsWithin_le_nhds
      obtain ⟨ε, h1, h2⟩ := ((this.eventually_lt_const hη).and self_mem_nhdsWithin).exists
      exact ⟨ε, h2, h1⟩
    have hlim := (hL.const_mul (4 * |t| ^ (2 + δ) / ε ^ δ + t ^ 4 / 4 / ε ^ δ)).const_add
      (4 * ε * t ^ 2 + t ^ 4 / 4 * ε ^ 2)
    rw [mul_zero, add_zero] at hlim
    filter_upwards [hspos, hlim.eventually_lt_const hεη] with n h1 h2
    rw [dist_eq_norm]
    exact (norm_charFun_sub_gaussian_le hδ hX hi h1 t hε).trans_lt h2

end Thousand.Lyapunov
