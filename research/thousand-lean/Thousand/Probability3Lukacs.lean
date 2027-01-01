import Mathlib.Probability.Distributions.Gamma
import Mathlib.Probability.Moments.ComplexMGF
import Mathlib.Probability.Moments.MGFAnalytic
import Mathlib.Probability.Independence.Integration
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.Tactic

/-!
# Lukacs's proportion-sum independence theorem

Let `X` and `Y` be positive independent random variables, not both constant. Then `X + Y` and `X / (X + Y)` are independent if and only if
`X` and `Y` have gamma distributions with the same rate.

Independence of `S = X + Y` and `R = X / S` gives `E[X^j S^(2-j) e^{tS}] = E[R^j] E[S² e^{tS}]`, from which one gets a differential equation
for the Laplace transform of `X`. The converse is a change of variables.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Set Filter Topology
open scoped ENNReal

namespace Thousand.Lukacs

variable {Ω : Type*} {mΩ : MeasurableSpace Ω} {P : Measure Ω} [IsProbabilityMeasure P]

/-! ### Laplace transforms of positive variables -/

theorem mem_int {Z : Ω → ℝ} (hZm : AEMeasurable Z P) (hZ : ∀ᵐ ω ∂P, 0 < Z ω) {t : ℝ} (ht : t < 0) :
    t ∈ interior (integrableExpSet Z P) := by
  refine mem_interior.2 ⟨Iio 0, fun s hs => ?_, isOpen_Iio, ht⟩
  refine Integrable.of_bound (hZm.const_mul s).exp.aestronglyMeasurable 1 ?_
  filter_upwards [hZ] with ω hω
  rw [Real.norm_eq_abs, Real.abs_exp]
  exact Real.exp_le_one_iff.2 (mul_nonpos_of_nonpos_of_nonneg (le_of_lt hs) hω.le)

theorem tendsto_complexMGF {Z : Ω → ℝ} (hZm : AEMeasurable Z P) (hZ : ∀ᵐ ω ∂P, 0 < Z ω) (t : ℝ) :
    Tendsto (fun n : ℕ => complexMGF Z P ((-(1 / ((n : ℝ) + 1)) : ℝ) + t * Complex.I)) atTop (𝓝 (complexMGF Z P (t * Complex.I))) := by
  refine tendsto_integral_of_dominated_convergence (fun _ => 1) (fun n => ?_) (integrable_const _) (fun n => ?_) (.of_forall fun ω => ?_)
  · exact (Complex.measurable_exp.comp_aemeasurable ((Complex.measurable_ofReal.comp_aemeasurable hZm).const_mul _)).aestronglyMeasurable
  · filter_upwards [hZ] with ω hω
    have h1 : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
    rw [Complex.norm_exp, Complex.re_mul_ofReal]
    refine Real.exp_le_one_iff.2 (mul_nonpos_of_nonpos_of_nonneg ?_ hω.le)
    have h2 : ((-(1 / ((n : ℝ) + 1)) : ℝ) + t * Complex.I : ℂ).re = -(1 / ((n : ℝ) + 1)) := by
      rw [Complex.add_re, Complex.ofReal_re, Complex.re_ofReal_mul, Complex.I_re, mul_zero, add_zero]
    rw [h2]; linarith
  · have h1 : Continuous fun ε : ℝ => Complex.exp (((-ε : ℝ) + t * Complex.I) * Z ω) := by fun_prop
    have h2 := (h1.tendsto 0).comp (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ))
    rwa [neg_zero, Complex.ofReal_zero, zero_add] at h2

/-- The Laplace transform determines the law of a positive variable. -/
theorem map_eq_of_mgf {Ω' : Type*} {mΩ' : MeasurableSpace Ω'} {P' : Measure Ω'} [IsProbabilityMeasure P'] {Z : Ω → ℝ} {W : Ω' → ℝ}
    (hZm : AEMeasurable Z P) (hWm : AEMeasurable W P') (hZ : ∀ᵐ ω ∂P, 0 < Z ω) (hW : ∀ᵐ ω ∂P', 0 < W ω)
    (h : ∀ t < 0, mgf Z P t = mgf W P' t) : P.map Z = P'.map W := by
  let D : Set ℂ := {z | z.re < 0}
  have hD : IsPreconnected D := (convex_halfSpace_re_lt 0).isPreconnected
  have hE : EqOn (complexMGF Z P) (complexMGF W P') D := by
    have a1 : AnalyticOnNhd ℂ (complexMGF Z P) D := analyticOnNhd_complexMGF.mono fun z hz => mem_int hZm hZ hz
    have a2 : AnalyticOnNhd ℂ (complexMGF W P') D := analyticOnNhd_complexMGF.mono fun z hz => mem_int hWm hW hz
    refine a1.eqOn_of_preconnected_of_frequently_eq a2 hD (z₀ := ((-1 : ℝ) : ℂ)) (by simp [D]) ?_
    have h6 : Tendsto (fun n : ℕ => ((-1 - 1 / ((n : ℝ) + 1) : ℝ) : ℂ)) atTop (𝓝[≠] ((-1 : ℝ) : ℂ)) := by
      refine tendsto_nhdsWithin_iff.2 ⟨?_, .of_forall fun n => ?_⟩
      · refine (Complex.continuous_ofReal.tendsto _).comp ?_
        simpa using (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).const_sub (-1)
      · have : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
        intro h7
        have := Complex.ofReal_injective h7
        linarith
    refine h6.frequently (Eventually.frequently (.of_forall fun n => ?_))
    have : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
    rw [complexMGF_ofReal, complexMGF_ofReal, h _ (by linarith)]
  refine Measure.ext_of_charFun (funext fun t => ?_)
  rw [← complexMGF_mul_I hZm, ← complexMGF_mul_I hWm]
  refine tendsto_nhds_unique (tendsto_complexMGF hZm hZ t) ((tendsto_complexMGF hWm hW t).congr fun n => (hE ?_).symm)
  have h1 : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
  have h2 : ((-(1 / ((n : ℝ) + 1)) : ℝ) + t * Complex.I : ℂ).re = -(1 / ((n : ℝ) + 1)) := by
    rw [Complex.add_re, Complex.ofReal_re, Complex.re_ofReal_mul, Complex.I_re, mul_zero, add_zero]
  change Complex.re ((-(1 / ((n : ℝ) + 1)) : ℝ) + t * Complex.I : ℂ) < 0
  rw [h2]; linarith

theorem gamma_pos (a r : ℝ) : ∀ᵐ x ∂gammaMeasure a r, 0 < id x := by
  have hm : Measurable (gammaPDF a r) := (measurable_gammaPDFReal a r).ennreal_ofReal
  rw [gammaMeasure, ae_withDensity_iff hm]
  have : ∀ᵐ x : ℝ, x ≠ 0 := by simp [ae_iff]
  filter_upwards [this] with x hx h
  by_contra h1
  exact h (gammaPDF_of_neg (lt_of_le_of_ne (not_lt.1 h1) hx))

theorem mgf_gamma {a r : ℝ} (ha : 0 < a) (hr : 0 < r) {t : ℝ} (ht : t < 0) : mgf id (gammaMeasure a r) t = (r / (r - t)) ^ a := by
  have hm : Measurable (gammaPDF a r) := (measurable_gammaPDFReal a r).ennreal_ofReal
  have hrt : 0 < r - t := by linarith
  have hG := Real.Gamma_pos_of_pos ha
  rw [mgf, gammaMeasure, integral_withDensity_eq_integral_toReal_smul hm (ae_of_all _ fun x => ENNReal.ofReal_lt_top)]
  have h1 : (fun x : ℝ => (gammaPDF a r x).toReal • Real.exp (t * id x)) =ᵐ[volume]
      (Ioi (0 : ℝ)).indicator fun x => r ^ a / Real.Gamma a * (x ^ (a - 1) * Real.exp (-((r - t) * x))) := by
    have : ∀ᵐ x : ℝ, x ≠ 0 := by simp [ae_iff]
    filter_upwards [this] with x hx
    rcases lt_or_gt_of_ne hx with h | h
    · rw [gammaPDF_of_neg h, indicator_of_notMem (by simpa using h.le)]; simp
    · rw [indicator_of_mem (show x ∈ Ioi 0 from h), gammaPDF_of_nonneg h.le, ENNReal.toReal_ofReal (by positivity), smul_eq_mul, id,
        mul_assoc, mul_assoc, ← Real.exp_add]
      congr 3; ring_nf
  rw [integral_congr_ae h1, integral_indicator measurableSet_Ioi, integral_const_mul, Real.integral_rpow_mul_exp_neg_mul_Ioi ha hrt,
    Real.div_rpow hr.le hrt.le, Real.div_rpow zero_le_one hrt.le, Real.one_rpow]
  field_simp

/-- A positive variable whose Laplace transform `F` satisfies `(c - κt) F'(t) = β F(t)` has a gamma distribution. -/
theorem gamma_of_ode {Z : Ω → ℝ} (hZm : AEMeasurable Z P) (hZ : ∀ᵐ ω ∂P, 0 < Z ω) {c κ β : ℝ} (hc : 0 ≤ c) (hκ : 0 < κ) (hβ : 0 < β)
    (h : ∀ t < 0, (c - κ * t) * ∫ ω, Z ω * Real.exp (t * Z ω) ∂P = β * mgf Z P t) :
    0 < c ∧ P.map Z = gammaMeasure (β / κ) (c / κ) := by
  have hpos (t : ℝ) (ht : t < 0) : 0 < c - κ * t := by have := mul_neg_of_pos_of_neg hκ ht; linarith
  have hd (t : ℝ) (ht : t < 0) : HasDerivAt (mgf Z P) (∫ ω, Z ω * Real.exp (t * Z ω) ∂P) t :=
    hasDerivAt_mgf (mem_int hZm hZ ht)
  set F : ℝ → ℝ := fun t => mgf Z P t * (c - κ * t) ^ (β / κ) with hF
  have hFd (t : ℝ) (ht : t < 0) : HasDerivAt F 0 t := by
    have h1 : HasDerivAt (fun t : ℝ => c - κ * t) (-κ) t := by simpa using ((hasDerivAt_id t).const_mul κ).const_sub c
    have h2 := (hd t ht).mul (h1.rpow_const (p := β / κ) (.inl (hpos t ht).ne'))
    refine h2.congr_deriv ?_
    have h3 : (c - κ * t) ^ (β / κ) = (c - κ * t) ^ (β / κ - 1) * (c - κ * t) := by
      rw [← Real.rpow_add_one (hpos t ht).ne', sub_add_cancel]
    rw [h3]
    have h4 : κ * (β / κ) = β := by field_simp
    linear_combination (c - κ * t) ^ (β / κ - 1) * h t ht - mgf Z P t * (c - κ * t) ^ (β / κ - 1) * h4
  have hconst (t : ℝ) (ht : t < 0) : F t = F (-1) := by
    refine isOpen_Iio.is_const_of_deriv_eq_zero (convex_Iio (0 : ℝ)).isPreconnected
      (fun s hs => (hFd s hs).differentiableAt.differentiableWithinAt) (fun s hs => (hFd s hs).deriv) ht (by simp)
  -- the limit at `0`
  have hl : Tendsto (fun n : ℕ => -(1 / ((n : ℝ) + 1))) atTop (𝓝 0) := by
    simpa using (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).neg
  have hn (n : ℕ) : -(1 / ((n : ℝ) + 1)) < 0 := by have : (0 : ℝ) < 1 / ((n : ℝ) + 1) := by positivity
                                                   linarith
  have h1 : Tendsto (fun n : ℕ => mgf Z P (-(1 / ((n : ℝ) + 1)))) atTop (𝓝 1) := by
    have h0 : ∫ ω, Real.exp (0 * Z ω) ∂P = 1 := by simp
    have h00 : Tendsto (fun n : ℕ => ∫ ω, Real.exp (-(1 / ((n : ℝ) + 1)) * Z ω) ∂P) atTop (𝓝 (∫ ω, Real.exp (0 * Z ω) ∂P)) := ?_
    · rw [h0] at h00; exact h00
    refine tendsto_integral_of_dominated_convergence (fun _ => 1) (fun n => (hZm.const_mul _).exp.aestronglyMeasurable)
      (integrable_const _) (fun n => ?_) (.of_forall fun ω => ?_)
    · filter_upwards [hZ] with ω hω
      rw [Real.norm_eq_abs, Real.abs_exp]
      exact Real.exp_le_one_iff.2 (mul_nonpos_of_nonpos_of_nonneg (hn n).le hω.le)
    · exact ((by fun_prop : Continuous fun s : ℝ => Real.exp (s * Z ω)).tendsto 0).comp hl
  have h2 : Tendsto (fun n : ℕ => F (-(1 / ((n : ℝ) + 1)))) atTop (𝓝 (1 * c ^ (β / κ))) := by
    refine h1.mul ?_
    have h3 : Continuous fun t : ℝ => (c - κ * t) ^ (β / κ) := by
      exact (by fun_prop : Continuous fun t : ℝ => c - κ * t).rpow_const fun _ => .inr (by positivity)
    have h4 := (h3.tendsto 0).comp hl
    rwa [mul_zero, sub_zero] at h4
  have h3 : F (-1) = c ^ (β / κ) := by
    rw [one_mul] at h2
    refine tendsto_nhds_unique (tendsto_const_nhds.congr fun n => (hconst _ (hn n)).symm) h2
  have hmpos (t : ℝ) (ht : t < 0) : 0 < mgf Z P t := mgf_pos (interior_subset (mem_int hZm hZ ht))
  have hc0 : 0 < c := by
    refine lt_of_le_of_ne hc fun h0 => ?_
    have h4 : 0 < F (-1) := mul_pos (hmpos _ (by norm_num)) (Real.rpow_pos_of_pos (hpos _ (by norm_num)) _)
    rw [h3, ← h0, Real.zero_rpow (by positivity)] at h4
    exact lt_irrefl _ h4
  refine ⟨hc0, ?_⟩
  haveI := isProbabilityMeasure_gammaMeasure (div_pos hβ hκ) (div_pos hc0 hκ)
  rw [← Measure.map_id (μ := gammaMeasure (β / κ) (c / κ))]
  refine map_eq_of_mgf hZm aemeasurable_id hZ (gamma_pos _ _) fun t ht => ?_
  rw [mgf_gamma (div_pos hβ hκ) (div_pos hc0 hκ) ht]
  have h5 : c / κ / (c / κ - t) = c / (c - κ * t) := by
    have := hpos t ht
    rw [div_sub' hκ.ne', div_div_div_cancel_right₀ hκ.ne']
  rw [h5, Real.div_rpow hc (hpos t ht).le, eq_div_iff (Real.rpow_pos_of_pos (hpos t ht) _).ne', ← h3]
  exact hconst t ht

theorem integral_pos' {f : Ω → ℝ} (hf : ∀ᵐ ω ∂P, 0 < f ω) (hfi : Integrable f P) : 0 < ∫ ω, f ω ∂P := by
  refine (integral_pos_iff_support_of_nonneg_ae (hf.mono fun _ h => h.le) hfi).2 ?_
  have h1 : P (Function.support f) = 1 := (prob_compl_eq_zero_iff₀ ((aestronglyMeasurable_iff_aemeasurable.1 hfi.1).nullMeasurableSet_preimage
    (measurableSet_singleton 0).compl)).1 (by
      refine measure_mono_null (fun ω hω => ?_) (ae_iff.1 hf)
      have : f ω = 0 := by simpa [Function.support] using hω
      simp [this])
  rw [h1]; exact one_pos

/-- If `X` and `Y = cX` are independent then `X` is constant. -/
theorem const_of_indep {X Y : Ω → ℝ} (hXm : AEMeasurable X P) (hX : ∀ᵐ ω ∂P, 0 < X ω) (hXY : IndepFun X Y P) {c : ℝ}
    (h : ∀ᵐ ω ∂P, X ω = c * Y ω) : ∃ d, X =ᵐ[P] fun _ => d := by
  let E : Ω → ℝ := fun ω => Real.exp (-X ω)
  have hE1 : ∀ᵐ ω ∂P, ‖E ω‖ ≤ 1 := by
    filter_upwards [hX] with ω hω
    rw [Real.norm_eq_abs, Real.abs_exp]; exact Real.exp_le_one_iff.2 (by linarith)
  have hEm : MemLp E 2 P := MemLp.of_bound (hXm.neg.exp).aestronglyMeasurable 1 hE1
  have hind : IndepFun E (fun ω => Real.exp (-(c * Y ω))) P :=
    hXY.comp (φ := fun x => Real.exp (-x)) (ψ := fun y => Real.exp (-(c * y))) (by fun_prop) (by fun_prop)
  have hind' : IndepFun E E P := hind.congr (.refl _ _) (by filter_upwards [h] with ω hω; change _ = Real.exp (-X ω); rw [hω])
  have h0 : Var[E; P] = 0 := by
    rw [← covariance_self hEm.aestronglyMeasurable.aemeasurable]
    exact hind'.covariance_eq_zero hEm hEm
  have h1 := ae_eq_integral_of_variance_eq_zero hEm h0
  refine ⟨-Real.log (∫ ω, E ω ∂P), ?_⟩
  filter_upwards [h1] with ω hω
  rw [← hω, Real.log_exp, neg_neg]

/-- The direct part of the theorem. -/
theorem gamma_of_indep {X Y : Ω → ℝ} (hXm : AEMeasurable X P) (hYm : AEMeasurable Y P) (hX : ∀ᵐ ω ∂P, 0 < X ω)
    (hY : ∀ᵐ ω ∂P, 0 < Y ω) (hXY : IndepFun X Y P) (hne : ¬ ((∃ c, X =ᵐ[P] fun _ => c) ∧ ∃ c, Y =ᵐ[P] fun _ => c))
    (hSR : IndepFun (fun ω => X ω + Y ω) (fun ω => X ω / (X ω + Y ω)) P) :
    ∃ a b r : ℝ, 0 < a ∧ 0 < b ∧ 0 < r ∧ P.map X = gammaMeasure a r ∧ P.map Y = gammaMeasure b r := by
  set R : Ω → ℝ := fun ω => X ω / (X ω + Y ω) with hR
  have hRm : AEMeasurable R P := hXm.div (hXm.add hYm)
  have hR0 : ∀ᵐ ω ∂P, 0 < R ω ∧ R ω < 1 := by
    filter_upwards [hX, hY] with ω h1 h2
    exact ⟨div_pos h1 (by linarith), (div_lt_one (by linarith)).2 (by linarith)⟩
  have hRb : MemLp R 2 P := MemLp.of_bound hRm.aestronglyMeasurable 1 (by
    filter_upwards [hR0] with ω h; rw [Real.norm_eq_abs, abs_of_pos h.1]; exact h.2.le)
  have hRi : Integrable R P := hRb.integrable one_le_two
  have hR2i : Integrable (fun ω => R ω ^ 2) P := hRb.integrable_sq
  set p := ∫ ω, R ω ∂P with hp
  set q := ∫ ω, R ω ^ 2 ∂P with hq
  have hp0 : 0 < p := integral_pos' (hR0.mono fun _ h => h.1) hRi
  have hp1 : p < 1 := by
    have := integral_pos' (f := fun ω => 1 - R ω) (hR0.mono fun _ h => by linarith [h.2]) ((integrable_const _).sub hRi)
    rw [integral_sub (integrable_const _) hRi] at this
    simp only [integral_const, probReal_univ, one_smul] at this
    linarith
  have hqp : q < p := by
    have := integral_pos' (f := fun ω => R ω - R ω ^ 2) (hR0.mono fun _ h => by nlinarith [h.1, h.2]) (hRi.sub hR2i)
    rw [integral_sub hRi hR2i] at this
    linarith
  have hpq : p ^ 2 < q := by
    have hv : Var[R; P] = q - p ^ 2 := variance_eq_sub hRb
    have h0 := variance_nonneg R P
    rcases h0.eq_or_lt with h | h
    · exfalso
      have h1 := ae_eq_integral_of_variance_eq_zero hRb h.symm
      have h2 : ∀ᵐ ω ∂P, X ω = p / (1 - p) * Y ω := by
        filter_upwards [h1, hX, hY] with ω h3 h4 h5
        have h6 : X ω = p * (X ω + Y ω) := (div_eq_iff (by linarith)).1 h3
        have : 1 - p ≠ 0 := by linarith
        field_simp
        linear_combination h6
      have h3 : ∀ᵐ ω ∂P, Y ω = (1 - p) / p * X ω := by
        filter_upwards [h2] with ω h
        have : 1 - p ≠ 0 := by linarith
        rw [h]; field_simp
      exact hne ⟨const_of_indep hXm hX hXY h2, const_of_indep hYm hY hXY.symm h3⟩
    · linarith
  -- the relations between the Laplace transforms
  have rel (t : ℝ) (ht : t < 0) : ∃ F2 : ℝ, (∫ ω, X ω * Real.exp (t * X ω) ∂P) * mgf Y P t * (1 - p) =
        p * (mgf X P t * ∫ ω, Y ω * Real.exp (t * Y ω) ∂P) ∧
      q * (F2 * mgf Y P t + (∫ ω, X ω * Real.exp (t * X ω) ∂P) * ∫ ω, Y ω * Real.exp (t * Y ω) ∂P) = p * (F2 * mgf Y P t) ∧
      HasDerivAt (fun t => ∫ ω, X ω * Real.exp (t * X ω) ∂P) F2 t := by
    have iX (n : ℕ) : Integrable (fun ω => X ω ^ n * Real.exp (t * X ω)) P :=
      integrable_pow_mul_exp_of_mem_interior_integrableExpSet (mem_int hXm hX ht) n
    have iY (n : ℕ) : Integrable (fun ω => Y ω ^ n * Real.exp (t * Y ω)) P :=
      integrable_pow_mul_exp_of_mem_interior_integrableExpSet (mem_int hYm hY ht) n
    have hc (m n : ℕ) : IndepFun (fun ω => X ω ^ m * Real.exp (t * X ω)) (fun ω => Y ω ^ n * Real.exp (t * Y ω)) P :=
      hXY.comp (φ := fun x => x ^ m * Real.exp (t * x)) (ψ := fun x => x ^ n * Real.exp (t * x)) (by fun_prop) (by fun_prop)
    have iXY (m n : ℕ) : Integrable (fun ω => (X ω ^ m * Real.exp (t * X ω)) * (Y ω ^ n * Real.exp (t * Y ω))) P :=
      (hc m n).integrable_mul (iX m) (iY n)
    have eXY (m n : ℕ) : ∫ ω, (X ω ^ m * Real.exp (t * X ω)) * (Y ω ^ n * Real.exp (t * Y ω)) ∂P =
        (∫ ω, X ω ^ m * Real.exp (t * X ω) ∂P) * ∫ ω, Y ω ^ n * Real.exp (t * Y ω) ∂P :=
      (hc m n).integral_mul_eq_mul_integral (iX m).1 (iY n).1
    have eRS (m n : ℕ) : ∫ ω, R ω ^ m * ((X ω + Y ω) ^ n * Real.exp (t * (X ω + Y ω))) ∂P =
        (∫ ω, R ω ^ m ∂P) * ∫ ω, (X ω + Y ω) ^ n * Real.exp (t * (X ω + Y ω)) ∂P := by
      have h1 := hSR.symm.comp (φ := fun x => x ^ m) (ψ := fun x => x ^ n * Real.exp (t * x)) (by fun_prop) (by fun_prop)
      exact h1.integral_mul_eq_mul_integral (hRm.pow_const m).aestronglyMeasurable
        (((hXm.add hYm).pow_const n).mul ((hXm.add hYm).const_mul t).exp).aestronglyMeasurable
    have hne0 : ∀ᵐ ω ∂P, X ω + Y ω ≠ 0 := by filter_upwards [hX, hY] with ω h1 h2; linarith
    have k1 : ∫ ω, (X ω + Y ω) ^ 1 * Real.exp (t * (X ω + Y ω)) ∂P = (∫ ω, X ω ^ 1 * Real.exp (t * X ω) ∂P) * (∫ ω, Y ω ^ 0 * Real.exp (t * Y ω) ∂P)
        + (∫ ω, X ω ^ 0 * Real.exp (t * X ω) ∂P) * (∫ ω, Y ω ^ 1 * Real.exp (t * Y ω) ∂P) := by
      rw [← eXY, ← eXY, ← integral_add (iXY _ _) (iXY _ _)]
      refine integral_congr_ae (.of_forall fun ω => ?_)
      simp only [mul_add, Real.exp_add]; ring
    have k2 : ∫ ω, R ω ^ 1 * ((X ω + Y ω) ^ 1 * Real.exp (t * (X ω + Y ω))) ∂P =
        (∫ ω, X ω ^ 1 * Real.exp (t * X ω) ∂P) * (∫ ω, Y ω ^ 0 * Real.exp (t * Y ω) ∂P) := by
      rw [← eXY]
      refine integral_congr_ae ?_
      filter_upwards [hne0] with ω h
      simp only [hR, mul_add, Real.exp_add]; field_simp
    have k3 : ∫ ω, R ω ^ 1 * ((X ω + Y ω) ^ 2 * Real.exp (t * (X ω + Y ω))) ∂P =
        (∫ ω, X ω ^ 2 * Real.exp (t * X ω) ∂P) * (∫ ω, Y ω ^ 0 * Real.exp (t * Y ω) ∂P) +
          (∫ ω, X ω ^ 1 * Real.exp (t * X ω) ∂P) * (∫ ω, Y ω ^ 1 * Real.exp (t * Y ω) ∂P) := by
      rw [← eXY, ← eXY, ← integral_add (iXY _ _) (iXY _ _)]
      refine integral_congr_ae ?_
      filter_upwards [hne0] with ω h
      simp only [hR, mul_add, Real.exp_add]; field_simp
    have k4 : ∫ ω, R ω ^ 2 * ((X ω + Y ω) ^ 2 * Real.exp (t * (X ω + Y ω))) ∂P =
        (∫ ω, X ω ^ 2 * Real.exp (t * X ω) ∂P) * (∫ ω, Y ω ^ 0 * Real.exp (t * Y ω) ∂P) := by
      rw [← eXY]
      refine integral_congr_ae ?_
      filter_upwards [hne0] with ω h
      simp only [hR, mul_add, Real.exp_add]; field_simp
    rw [eRS] at k2 k3 k4
    rw [k1] at k2
    have hd := hasDerivAt_integral_pow_mul_exp_real (mem_int hXm hX ht) 1
    simp only [pow_one, pow_zero, one_mul, ← hp, ← hq] at k2 k3 k4 hd
    refine ⟨_, ?_, ?_, hd⟩
    · rw [mgf, mgf]; linear_combination -k2
    · rw [mgf]; linear_combination q * (-k3) + p * k4
  have hFpos (t : ℝ) (ht : t < 0) : 0 < mgf X P t := mgf_pos (interior_subset (mem_int hXm hX ht))
  have hGpos (t : ℝ) (ht : t < 0) : 0 < mgf Y P t := mgf_pos (interior_subset (mem_int hYm hY ht))
  have hF1pos (t : ℝ) (ht : t < 0) : 0 < ∫ ω, X ω * Real.exp (t * X ω) ∂P := by
    refine integral_pos' (hX.mono fun ω h => by positivity) ?_
    simpa using integrable_pow_mul_exp_of_mem_interior_integrableExpSet (mem_int hXm hX ht) 1
  -- the quotient `F / F'` is linear
  set κ := (q - p ^ 2) / (p * (p - q)) with hκ
  have hpq' : 0 < p - q := by linarith
  have hκ0 : 0 < κ := div_pos (by linarith) (mul_pos hp0 hpq')
  let w : ℝ → ℝ := fun t => mgf X P t / (∫ ω, X ω * Real.exp (t * X ω) ∂P) + κ * t
  have hw (t : ℝ) (ht : t < 0) : HasDerivAt w 0 t := by
    obtain ⟨F2, h1, h2, h3⟩ := rel t ht
    have h4 := ((hasDerivAt_mgf (mem_int hXm hX ht)).div h3 (hF1pos t ht).ne').add ((hasDerivAt_id t).const_mul κ)
    refine h4.congr_deriv ?_
    have f0 := hFpos t ht
    have g0 := hGpos t ht
    have f1 := hF1pos t ht
    generalize mgf X P t = F0 at *
    generalize mgf Y P t = G0 at *
    generalize (∫ ω, X ω * Real.exp (t * X ω) ∂P) = F1 at *
    generalize (∫ ω, Y ω * Real.exp (t * Y ω) ∂P) = G1 at *
    have h5 : (p - q) * p * F0 * F2 = q * (1 - p) * F1 ^ 2 := by
      refine mul_right_cancel₀ g0.ne' ?_
      linear_combination (-p * F0) * h2 - q * F1 * h1
    have h6 : F0 * F2 = q * (1 - p) * F1 ^ 2 / ((p - q) * p) := by
      rw [eq_div_iff (mul_pos hpq' hp0).ne']; linear_combination h5
    rw [h6, hκ]
    field_simp
    ring
  have hwc (t : ℝ) (ht : t < 0) : w t = w (-1) :=
    isOpen_Iio.is_const_of_deriv_eq_zero (convex_Iio (0 : ℝ)).isPreconnected
      (fun s hs => (hw s hs).differentiableAt.differentiableWithinAt) (fun s hs => (hw s hs).deriv) ht (by simp)
  set c := w (-1) with hcdef
  have hlin (t : ℝ) (ht : t < 0) : (c - κ * t) * ∫ ω, X ω * Real.exp (t * X ω) ∂P = mgf X P t := by
    have h1 := hwc t ht
    have h2 : c - κ * t = mgf X P t / (∫ ω, X ω * Real.exp (t * X ω) ∂P) := by rw [← h1]; simp only [w]; ring
    rw [h2, div_mul_cancel₀ _ (hF1pos t ht).ne']
  have hc : 0 ≤ c := by
    by_contra h
    push Not at h
    have ht : c / κ < 0 := div_neg_of_neg_of_pos h hκ0
    have h1 := hlin _ ht
    rw [mul_div_cancel₀ _ hκ0.ne', sub_self, zero_mul] at h1
    exact (hFpos _ ht).ne h1
  obtain ⟨hc0, hXg⟩ := gamma_of_ode hXm hX hc hκ0 one_pos fun t ht => by rw [one_mul]; exact hlin t ht
  obtain ⟨-, hYg⟩ := gamma_of_ode hYm hY (β := (1 - p) / p) hc hκ0 (div_pos (by linarith) hp0) fun t ht => by
    obtain ⟨F2, h1, -, -⟩ := rel t ht
    have h2 := hlin t ht
    have f1 := hF1pos t ht
    refine mul_left_cancel₀ (mul_pos hp0 f1).ne' ?_
    have h3 : p * ((1 - p) / p) = 1 - p := mul_div_cancel₀ _ hp0.ne'
    linear_combination (p * ∫ ω, Y ω * Real.exp (t * Y ω) ∂P) * h2 - h1 - (∫ ω, X ω * Real.exp (t * X ω) ∂P) * mgf Y P t * h3
  exact ⟨_, _, _, div_pos one_pos hκ0, div_pos (div_pos (by linarith) hp0) hκ0, div_pos hc0 hκ0, hXg, hYg⟩

/-! ### The converse -/

theorem measurable_pdf (a r : ℝ) : Measurable (gammaPDF a r) := (measurable_gammaPDFReal a r).ennreal_ofReal

/-- The change of variables `x = su`. -/
theorem lintegral_scale {s : ℝ} (hs : 0 < s) {g : ℝ → ℝ≥0∞} (hg : Measurable g) :
    ∫⁻ x, g x = ENNReal.ofReal s * ∫⁻ u, g (s * u) := by
  conv_lhs => rw [← Real.smul_map_volume_mul_left hs.ne']
  rw [lintegral_smul_measure, lintegral_map hg (measurable_const_mul s), abs_of_pos hs, smul_eq_mul]

/-- The density of the sum, up to a constant. -/
noncomputable def dS (a b r s : ℝ) : ℝ≥0∞ :=
  if 0 < s then ENNReal.ofReal (r ^ a / Real.Gamma a * (r ^ b / Real.Gamma b) * (s ^ (a - 1) * s ^ (b - 1) * s * Real.exp (-(r * s)))) else 0

/-- The density of the proportion, up to a constant. -/
noncomputable def dR (a b u : ℝ) : ℝ≥0∞ :=
  if 0 < u ∧ u < 1 then ENNReal.ofReal (u ^ (a - 1) * (1 - u) ^ (b - 1)) else 0

theorem measurable_dS (a b r : ℝ) : Measurable (dS a b r) :=
  Measurable.ite measurableSet_Ioi (by fun_prop) measurable_const

theorem measurable_dR (a b : ℝ) : Measurable (dR a b) :=
  Measurable.ite (measurableSet_Ioo : MeasurableSet (Ioo (0 : ℝ) 1)) (by fun_prop) measurable_const

theorem pdf_scale {a b r s : ℝ} (ha : 0 < a) (hb : 0 < b) (hr : 0 < r) (hs : 0 < s) {u : ℝ} (h0 : u ≠ 0) (h1 : u ≠ 1) :
    ENNReal.ofReal s * (gammaPDF a r (s * u) * gammaPDF b r (s - s * u)) = dS a b r s * dR a b u := by
  by_cases h : 0 < u ∧ u < 1
  · have hu : 0 < 1 - u := by linarith [h.2]
    have e1 : s - s * u = s * (1 - u) := by ring
    have hA := Real.Gamma_pos_of_pos ha
    have hB := Real.Gamma_pos_of_pos hb
    have p1 : 0 < s * u := mul_pos hs h.1
    have p2 : 0 < s * (1 - u) := mul_pos hs hu
    have q1 := h.1
    rw [dS, dR, if_pos hs, if_pos h, e1, gammaPDF_of_nonneg p1.le, gammaPDF_of_nonneg p2.le,
      ← ENNReal.ofReal_mul (by positivity), ← ENNReal.ofReal_mul hs.le, ← ENNReal.ofReal_mul (by positivity),
      Real.mul_rpow hs.le h.1.le, Real.mul_rpow hs.le hu.le]
    congr 1
    have e2 : Real.exp (-(r * s)) = Real.exp (-(r * (s * u))) * Real.exp (-(r * (s * (1 - u)))) := by
      rw [← Real.exp_add]; congr 1; ring
    rw [e2]; ring
  · rw [dR, if_neg h, mul_zero]
    rw [not_and_or, not_lt, not_lt] at h
    rcases h with h | h
    · rw [gammaPDF_of_neg (mul_neg_of_pos_of_neg hs (lt_of_le_of_ne h h0)), zero_mul, mul_zero]
    · have : s - s * u < 0 := by nlinarith [lt_of_le_of_ne h h1.symm]
      rw [gammaPDF_of_neg this, mul_zero, mul_zero]

/-- The joint law of the sum and the proportion. -/
theorem gamma_prod {a b r : ℝ} (ha : 0 < a) (hb : 0 < b) (hr : 0 < r) {A B : Set ℝ} (hA : MeasurableSet A) (hB : MeasurableSet B) :
    ((gammaMeasure a r).prod (gammaMeasure b r)) {p | p.1 + p.2 ∈ A ∧ p.1 / (p.1 + p.2) ∈ B} =
      (∫⁻ s in A, dS a b r s) * ∫⁻ u in B, dR a b u := by
  haveI := isProbabilityMeasure_gammaMeasure ha hr
  haveI := isProbabilityMeasure_gammaMeasure hb hr
  let J : ℝ → ℝ → ℝ≥0∞ := fun s u => A.indicator 1 s * B.indicator 1 u
  have hJ : Measurable (Function.uncurry J) :=
    ((measurable_one.indicator hA).comp measurable_fst).mul ((measurable_one.indicator hB).comp measurable_snd)
  have hJ' {φ ψ : ℝ × ℝ → ℝ} (h1 : Measurable φ) (h2 : Measurable ψ) : Measurable fun p => J (φ p) (ψ p) := hJ.comp (h1.prodMk h2)
  have hset : MeasurableSet {p : ℝ × ℝ | p.1 + p.2 ∈ A ∧ p.1 / (p.1 + p.2) ∈ B} :=
    (hA.preimage (by fun_prop : Measurable fun p : ℝ × ℝ => p.1 + p.2)).inter
      (hB.preimage (by fun_prop : Measurable fun p : ℝ × ℝ => p.1 / (p.1 + p.2)))
  have hpa := measurable_pdf a r
  have hpb := measurable_pdf b r
  have h1 : ((gammaMeasure a r).prod (gammaMeasure b r)) {p | p.1 + p.2 ∈ A ∧ p.1 / (p.1 + p.2) ∈ B} =
      ∫⁻ p, J (p.1 + p.2) (p.1 / (p.1 + p.2)) ∂((gammaMeasure a r).prod (gammaMeasure b r)) := by
    rw [← lintegral_indicator_one hset]
    refine lintegral_congr fun p => ?_
    by_cases hx : p.1 + p.2 ∈ A <;> by_cases hy : p.1 / (p.1 + p.2) ∈ B <;> simp [J, indicator, hx, hy]
  have h2 : ∫⁻ p, J (p.1 + p.2) (p.1 / (p.1 + p.2)) ∂((gammaMeasure a r).prod (gammaMeasure b r)) =
      ∫⁻ x, ∫⁻ y, gammaPDF a r x * (gammaPDF b r y * J (x + y) (x / (x + y))) := by
    have m1 : Measurable fun p : ℝ × ℝ => J (p.1 + p.2) (p.1 / (p.1 + p.2)) := hJ' (by fun_prop) (by fun_prop)
    rw [lintegral_prod _ m1.aemeasurable, gammaMeasure, lintegral_withDensity_eq_lintegral_mul _ hpa m1.lintegral_prod_right']
    refine lintegral_congr fun x => ?_
    have m2 : Measurable fun y => J (x + y) (x / (x + y)) := m1.comp (measurable_const.prodMk measurable_id)
    rw [Pi.mul_apply, gammaMeasure, lintegral_withDensity_eq_lintegral_mul _ hpb m2, ← lintegral_const_mul _ (hpb.mul m2)]
    rfl
  have h3 (x : ℝ) : ∫⁻ y, gammaPDF a r x * (gammaPDF b r y * J (x + y) (x / (x + y))) =
      ∫⁻ s, gammaPDF a r x * (gammaPDF b r (s - x) * J s (x / s)) := by
    rw [← lintegral_sub_right_eq_self _ x]
    simp only [add_sub_cancel]
  have h4 (s : ℝ) (hs : s ≠ 0) : ∫⁻ x, gammaPDF a r x * (gammaPDF b r (s - x) * J s (x / s)) =
      A.indicator (dS a b r) s * ∫⁻ u in B, dR a b u := by
    rcases lt_or_gt_of_ne hs with h | h
    · have e1 : A.indicator (dS a b r) s = 0 := by
        by_cases hsA : s ∈ A
        · rw [indicator_of_mem hsA, dS, if_neg h.not_gt]
        · rw [indicator_of_notMem hsA]
      rw [e1, zero_mul]
      refine lintegral_eq_zero_of_ae_eq_zero (.of_forall fun x => ?_)
      rcases lt_or_ge x 0 with hx | hx
      · change gammaPDF a r x * _ = 0
        rw [gammaPDF_of_neg hx, zero_mul]
      · change _ * (gammaPDF b r (s - x) * _) = 0
        have hsx : s - x < 0 := by linarith
        rw [gammaPDF_of_neg hsx, zero_mul, mul_zero]
    · have m1 : Measurable fun x => gammaPDF a r x * (gammaPDF b r (s - x) * J s (x / s)) :=
        hpa.mul ((hpb.comp (by fun_prop)).mul (hJ.comp (measurable_const.prodMk (by fun_prop))))
      have m2 : Measurable fun x => gammaPDF a r (s * x) * (gammaPDF b r (s - s * x) * J s (s * x / s)) := m1.comp (measurable_const_mul s)
      rw [lintegral_scale h m1, ← lintegral_const_mul _ m2, ← lintegral_indicator hB, ← lintegral_const_mul _ ((measurable_dR a b).indicator hB)]
      refine lintegral_congr_ae ?_
      have n0 : ∀ᵐ x : ℝ, x ≠ 0 := by simp [ae_iff]
      have n1 : ∀ᵐ x : ℝ, x ≠ 1 := by simp [ae_iff]
      filter_upwards [n0, n1] with u hu0 hu1
      rw [mul_div_cancel_left₀ _ hs]
      have e := pdf_scale ha hb hr h hu0 hu1
      have e2 : ENNReal.ofReal s * (gammaPDF a r (s * u) * (gammaPDF b r (s - s * u) * J s u)) = dS a b r s * dR a b u * J s u := by
        rw [← e]; ring
      rw [e2]
      by_cases hsA : s ∈ A <;> by_cases huB : u ∈ B <;> simp [J, indicator, hsA, huB]
  rw [h1, h2]
  simp only [h3]
  rw [lintegral_lintegral_swap]
  · rw [← lintegral_indicator hA, ← lintegral_mul_const _ ((measurable_dS a b r).indicator hA)]
    refine lintegral_congr_ae ?_
    have n0 : ∀ᵐ x : ℝ, x ≠ 0 := by simp [ae_iff]
    filter_upwards [n0] with s hs
    exact h4 s hs
  · have m1 : Measurable fun p : ℝ × ℝ => J p.2 (p.1 / p.2) := hJ' measurable_snd (by fun_prop)
    exact ((hpa.comp measurable_fst).mul ((hpb.comp (measurable_snd.sub measurable_fst)).mul m1)).aemeasurable

/-- The converse part of the theorem. -/
theorem indep_of_gamma {X Y : Ω → ℝ} (hXm : AEMeasurable X P) (hYm : AEMeasurable Y P) (hXY : IndepFun X Y P) {a b r : ℝ}
    (ha : 0 < a) (hb : 0 < b) (hr : 0 < r) (hX : P.map X = gammaMeasure a r) (hY : P.map Y = gammaMeasure b r) :
    IndepFun (fun ω => X ω + Y ω) (fun ω => X ω / (X ω + Y ω)) P := by
  have hlaw := (indepFun_iff_map_prod_eq_prod_map_map hXm hYm).1 hXY
  rw [hX, hY] at hlaw
  have key (A B : Set ℝ) (hA : MeasurableSet A) (hB : MeasurableSet B) :
      P ((fun ω => X ω + Y ω) ⁻¹' A ∩ (fun ω => X ω / (X ω + Y ω)) ⁻¹' B) = (∫⁻ s in A, dS a b r s) * ∫⁻ u in B, dR a b u := by
    have hset : MeasurableSet {p : ℝ × ℝ | p.1 + p.2 ∈ A ∧ p.1 / (p.1 + p.2) ∈ B} :=
      (hA.preimage (by fun_prop : Measurable fun p : ℝ × ℝ => p.1 + p.2)).inter
        (hB.preimage (by fun_prop : Measurable fun p : ℝ × ℝ => p.1 / (p.1 + p.2)))
    rw [← gamma_prod ha hb hr hA hB, ← hlaw, Measure.map_apply_of_aemeasurable (hXm.prodMk hYm) hset]
    rfl
  rw [indepFun_iff_measure_inter_preimage_eq_mul]
  intro A B hA hB
  have k0 := key univ univ .univ .univ
  have k1 := key A univ hA .univ
  have k2 := key univ B .univ hB
  simp only [preimage_univ, inter_univ, univ_inter, measure_univ] at k0 k1 k2
  rw [key A B hA hB, k1, k2]
  calc _ = (∫⁻ s in A, dS a b r s) * (∫⁻ u in B, dR a b u) * 1 := (mul_one _).symm
    _ = _ := by rw [k0]; ring

/-- Q6701653, **Lukacs's proportion-sum independence theorem**: let `X` and `Y` be positive independent random variables, not both almost
surely constant. Then `X + Y` and `X / (X + Y)` are independent if and only if `X` and `Y` have gamma distributions with the same rate
parameter. -/
theorem lukacs {X Y : Ω → ℝ} (hXm : AEMeasurable X P) (hYm : AEMeasurable Y P) (hX : ∀ᵐ ω ∂P, 0 < X ω)
    (hY : ∀ᵐ ω ∂P, 0 < Y ω) (hXY : IndepFun X Y P) (hne : ¬ ((∃ c, X =ᵐ[P] fun _ => c) ∧ ∃ c, Y =ᵐ[P] fun _ => c)) :
    IndepFun (fun ω => X ω + Y ω) (fun ω => X ω / (X ω + Y ω)) P ↔
      ∃ a b r : ℝ, 0 < a ∧ 0 < b ∧ 0 < r ∧ P.map X = gammaMeasure a r ∧ P.map Y = gammaMeasure b r :=
  ⟨gamma_of_indep hXm hYm hX hY hXY hne, fun ⟨_, _, _, ha, hb, hr, h1, h2⟩ => indep_of_gamma hXm hYm hXY ha hb hr h1 h2⟩

end Thousand.Lukacs
