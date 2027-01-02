import Mathlib.Analysis.Fourier.AddCircle
import Mathlib.MeasureTheory.Function.ContinuousMapDense
import Mathlib.MeasureTheory.Measure.Complex
import Mathlib.MeasureTheory.VectorMeasure.SetIntegral
import Mathlib.MeasureTheory.VectorMeasure.Variation.SignedMeasure
import Mathlib.Topology.UrysohnsLemma
import Mathlib.Topology.ContinuousMap.Polynomial
import Mathlib.Tactic

/-!
# The theorem of F. and M. Riesz

A complex measure on the circle whose Fourier coefficients vanish on one side is absolutely continuous.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology Polynomial
open AddCircle (haarAddCircle)

namespace Thousand.FMRiesz

variable {T : ℝ} [hT : Fact (0 < T)]

local notation "𝕋" => AddCircle T

/-! ### Polynomials in `e^{iθ}` and two functionals -/

/-- The function `p (e^{iθ})`. -/
noncomputable def ev : ℂ[X] →ₐ[ℂ] C(𝕋, ℂ) := aeval (AddCircle.fourier 1)

theorem ev_apply (p : ℂ[X]) (x : 𝕋) : ev p x = p.eval (AddCircle.fourier 1 x) := by
  rw [ev, aeval_continuousMap_apply]

theorem pow_fourier (i : ℕ) : (AddCircle.fourier 1 : C(𝕋, ℂ)) ^ i = AddCircle.fourier (i : ℤ) := by
  induction i with
  | zero => ext x; simp
  | succ i ih => ext x; rw [pow_succ, ih, ContinuousMap.mul_apply, ← AddCircle.fourier_add]; push_cast; rfl

theorem ev_monomial (i : ℕ) (c : ℂ) : (ev (monomial i c) : C(𝕋, ℂ)) = c • AddCircle.fourier (i : ℤ) := by
  rw [ev, aeval_monomial, pow_fourier, Algebra.smul_def]

/-- The closed space of the limits of polynomials in `e^{iθ}`. -/
noncomputable def V (T : ℝ) [Fact (0 < T)] : Submodule ℂ C(AddCircle T, ℂ) :=
  (LinearMap.range (ev (T := T)).toLinearMap).topologicalClosure

/-- The mean value over the circle. -/
noncomputable def mean : C(𝕋, ℂ) →L[ℂ] ℂ :=
  LinearMap.mkContinuous
    { toFun := fun φ => ∫ x, φ x ∂haarAddCircle
      map_add' := fun φ ψ => integral_add (φ.continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
        (ψ.continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      map_smul' := fun c φ => integral_const_mul c _ } 1 fun φ => by
    have := norm_integral_le_of_norm_le_const (μ := (haarAddCircle : Measure 𝕋)) (.of_forall φ.norm_coe_le_norm)
    simpa using this

theorem mean_apply (φ : C(𝕋, ℂ)) : mean φ = ∫ x, φ x ∂haarAddCircle := rfl

theorem mean_fourier (n : ℤ) : mean (AddCircle.fourier n : C(𝕋, ℂ)) = if n = 0 then 1 else 0 := by
  rw [mean_apply]
  split_ifs with h
  · subst h; simp
  · exact integral_eq_zero_of_add_right_eq_neg (μ := haarAddCircle) (AddCircle.fourier_add_half_inv_index h hT.elim)

theorem mean_ev (p : ℂ[X]) : mean (ev p : C(𝕋, ℂ)) = p.eval 0 := by
  induction p using Polynomial.induction_on' with
  | add p q hp hq => rw [map_add, map_add, hp, hq, eval_add]
  | monomial i c =>
    rw [ev_monomial, map_smul, mean_fourier, eval_monomial]
    rcases Nat.eq_zero_or_pos i with rfl | hi
    · simp
    · simp [hi.ne']

/-- A property that is given by a continuous functional extends to the closure. -/
theorem eq_zero_of_mem_V {D : C(𝕋, ℂ) →L[ℂ] ℂ} (h : ∀ i : ℕ, D (AddCircle.fourier (i : ℤ)) = 0) {G : C(𝕋, ℂ)} (hG : G ∈ V T) :
    D G = 0 := by
  have h1 : V T ≤ LinearMap.ker D.toLinearMap := by
    refine Submodule.topologicalClosure_minimal _ ?_ (ContinuousLinearMap.isClosed_ker D)
    rintro _ ⟨p, rfl⟩
    change D (ev p) = 0
    induction p using Polynomial.induction_on' with
    | add p q hp hq => rw [map_add, map_add, hp, hq, add_zero]
    | monomial i c => rw [ev_monomial, map_smul, h, smul_zero]
  exact h1 hG

/-- Multiplication by `e^{imθ}`. -/
noncomputable def mulF (m : ℤ) : C(𝕋, ℂ) →L[ℂ] C(𝕋, ℂ) := (ContinuousLinearMap.mul ℂ C(𝕋, ℂ)).flip (AddCircle.fourier m)

theorem mulF_apply (m : ℤ) (G : C(𝕋, ℂ)) : mulF m G = G * AddCircle.fourier m := rfl

theorem fourier_mul (m n : ℤ) : (AddCircle.fourier m * AddCircle.fourier n : C(𝕋, ℂ)) = AddCircle.fourier (m + n) := by
  ext x; rw [ContinuousMap.mul_apply, AddCircle.fourier_add]

theorem L_pos {L : C(𝕋, ℂ) →L[ℂ] ℂ} (hL : ∀ n : ℕ, 0 < n → L (AddCircle.fourier (n : ℤ)) = 0) {G : C(𝕋, ℂ)} (hG : G ∈ V T) {k : ℕ} (hk : 0 < k) :
    L (G * AddCircle.fourier (k : ℤ)) = 0 := by
  refine eq_zero_of_mem_V (D := L.comp (mulF (k : ℤ))) (fun i => ?_) hG
  rw [ContinuousLinearMap.comp_apply, mulF_apply, fourier_mul]
  exact_mod_cast hL (i + k) (by omega)

theorem L_neg {L : C(𝕋, ℂ) →L[ℂ] ℂ} (hL : ∀ n : ℕ, 0 < n → L (AddCircle.fourier (n : ℤ)) = 0) {G : C(𝕋, ℂ)} (hG : G ∈ V T) (k : ℕ) :
    L (G * AddCircle.fourier (-(k : ℤ))) =
      ∑ j ∈ Finset.range (k + 1), mean (G * AddCircle.fourier (-(j : ℤ))) * L (AddCircle.fourier ((j : ℤ) - k)) := by
  have h := eq_zero_of_mem_V (D := L.comp (mulF (-(k : ℤ))) -
    ∑ j ∈ Finset.range (k + 1), L (AddCircle.fourier ((j : ℤ) - k)) • mean.comp (mulF (-(j : ℤ)))) (fun i => ?_) hG
  · simp only [FunLike.coe_sub, Pi.sub_apply, ContinuousLinearMap.comp_apply, mulF_apply, FunLike.coe_sum, Finset.sum_apply,
      FunLike.coe_smul, Pi.smul_apply, smul_eq_mul] at h
    rw [sub_eq_zero.1 h]
    exact Finset.sum_congr rfl fun j _ => mul_comm _ _
  · simp only [FunLike.coe_sub, Pi.sub_apply, ContinuousLinearMap.comp_apply, mulF_apply, FunLike.coe_sum, Finset.sum_apply,
      FunLike.coe_smul, Pi.smul_apply, smul_eq_mul, fourier_mul, mean_fourier]
    by_cases hi : i ≤ k
    · rw [Finset.sum_eq_single_of_mem i (Finset.mem_range.2 (by omega)) fun j _ hj => ?_]
      · simp [sub_eq_add_neg]
      · rw [if_neg (by omega), mul_zero]
    · rw [Finset.sum_eq_zero fun j hj => ?_]
      · obtain ⟨m, hm⟩ : ∃ m : ℕ, (i : ℤ) + -(k : ℤ) = m := ⟨i - k, by omega⟩
        rw [hm, hL m (by omega), sub_zero]
      · rw [if_neg (by have := Finset.mem_range.1 hj; omega), mul_zero]

/-! ### The functions `exp (-P)` -/

/-- The function `exp (-P (e^{iθ}))`. -/
noncomputable def ex (P : ℂ[X]) : C(𝕋, ℂ) := ⟨fun x => Complex.exp (-(ev P x)), by fun_prop⟩

theorem hasSum_ex (P : ℂ[X]) : HasSum (fun m : ℕ => ((m.factorial : ℂ)⁻¹) • (ev ((-P) ^ m) : C(𝕋, ℂ))) (ex P) := by
  have h := NormedSpace.exp_series_hasSum_exp' (𝕂 := ℂ) (-(ev P) : C(𝕋, ℂ))
  have h1 : ∀ m : ℕ, ((m.factorial : ℂ)⁻¹) • (-(ev P) : C(𝕋, ℂ)) ^ m = ((m.factorial : ℂ)⁻¹) • (ev ((-P) ^ m) : C(𝕋, ℂ)) :=
    fun m => by rw [map_pow, map_neg]
  have h2 : NormedSpace.exp (-(ev P) : C(𝕋, ℂ)) = ex P := by
    ext x
    have h3 := h.mapL (ContinuousMap.evalCLM ℂ x)
    have h4 := NormedSpace.exp_series_hasSum_exp' (𝕂 := ℂ) (-(ev P x))
    refine h3.unique ?_
    change HasSum _ (Complex.exp (-(ev P x)))
    rw [Complex.exp_eq_exp_ℂ]
    exact h4
  rw [← h2]; simpa only [h1] using h

theorem ex_mem (P : ℂ[X]) : ex P ∈ V T := by
  refine (Submodule.isClosed_topologicalClosure _).mem_of_tendsto (hasSum_ex P) (.of_forall fun s => ?_)
  exact Submodule.le_topologicalClosure _ (Submodule.sum_mem _ fun m _ => Submodule.smul_mem _ _ ⟨_, rfl⟩)

theorem mean_ex (P : ℂ[X]) : mean (ex P : C(𝕋, ℂ)) = Complex.exp (-(P.eval 0)) := by
  refine ((hasSum_ex P).mapL mean).unique ?_
  have h := NormedSpace.expSeries_div_hasSum_exp (-(P.eval 0))
  rw [Complex.exp_eq_exp_ℂ]
  convert h using 2 with m
  rw [map_smul, mean_ev, eval_pow, eval_neg, smul_eq_mul, div_eq_inv_mul]

theorem norm_ex (P : ℂ[X]) (x : 𝕋) : ‖ex P x‖ = Real.exp (-(ev P x).re) := by
  change ‖Complex.exp _‖ = _
  rw [Complex.norm_exp, Complex.neg_re]

/-- If `Re P ≥ 0`, then `exp (-P)` is close to `1` in the mean when `P 0` is close to `0`. -/
theorem mean_norm_sub_one {P : ℂ[X]} (h : ∀ x : 𝕋, 0 ≤ (ev P x).re) :
    ∫ x : 𝕋, ‖ex P x - 1‖ ∂haarAddCircle ≤ √(2 - 2 * (Complex.exp (-(P.eval 0))).re) := by
  have hint {f : 𝕋 → ℝ} (hf : Continuous f) : Integrable f haarAddCircle :=
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hc : Continuous fun x : 𝕋 => ‖ex P x - 1‖ := by fun_prop
  refine Real.le_sqrt_of_sq_le ?_
  have h1 : (∫ x : 𝕋, ‖ex P x - 1‖ ∂haarAddCircle) ^ 2 ≤ ∫ x : 𝕋, ‖ex P x - 1‖ ^ 2 ∂haarAddCircle := by
    set a := ∫ x : 𝕋, ‖ex P x - 1‖ ∂haarAddCircle with ha
    have h2 : 0 ≤ ∫ x : 𝕋, (‖ex P x - 1‖ - a) ^ 2 ∂haarAddCircle := integral_nonneg fun x => sq_nonneg _
    have h3 : ∫ x : 𝕋, (‖ex P x - 1‖ - a) ^ 2 ∂haarAddCircle = ∫ x : 𝕋, ‖ex P x - 1‖ ^ 2 ∂haarAddCircle - a ^ 2 := by
      have e (x : 𝕋) : (‖ex P x - 1‖ - a) ^ 2 = ‖ex P x - 1‖ ^ 2 - 2 * a * ‖ex P x - 1‖ + a ^ 2 := by ring
      simp only [e]
      rw [integral_add (hint (by fun_prop)) (hint (by fun_prop)), integral_sub (hint (by fun_prop)) (hint (by fun_prop)),
        integral_const_mul, ← ha]
      simp; ring
    linarith
  have h4 : ∫ x : 𝕋, ‖ex P x - 1‖ ^ 2 ∂haarAddCircle ≤ ∫ x : 𝕋, (2 - 2 * (ex P x).re) ∂haarAddCircle := by
    refine integral_mono (hint (by fun_prop)) (hint (by fun_prop)) fun x => ?_
    have h5 : ‖ex P x‖ ≤ 1 := by rw [norm_ex, Real.exp_le_one_iff]; linarith [h x]
    have h6 : ‖ex P x - 1‖ ^ 2 = ‖ex P x‖ ^ 2 + 1 - 2 * (ex P x).re := by
      rw [← Complex.normSq_eq_norm_sq, Complex.normSq_sub, Complex.normSq_eq_norm_sq]; simp
    change ‖ex P x - 1‖ ^ 2 ≤ 2 - 2 * (ex P x).re
    rw [h6]; nlinarith [norm_nonneg (ex P x)]
  have h7 : ∫ x : 𝕋, (2 - 2 * (ex P x).re) ∂haarAddCircle = 2 - 2 * (Complex.exp (-(P.eval 0))).re := by
    rw [integral_sub (hint (by fun_prop)) (hint (by fun_prop)), integral_const_mul, ← mean_ex (T := T), mean_apply]
    have := integral_re (𝕜 := ℂ) (μ := (haarAddCircle : Measure 𝕋)) (f := fun x => ex P x)
      ((ex P).continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    simp only [RCLike.re_to_complex] at this
    rw [this]; simp
  linarith

/-! ### Real parts of polynomials are dense in the real continuous functions -/

theorem exists_re_approx (u : C(𝕋, ℝ)) {δ : ℝ} (hδ : 0 < δ) :
    ∃ P : ℂ[X], (P.eval 0).im = 0 ∧ ∀ x : 𝕋, |(ev P x).re - u x| < δ := by
  have key : ∀ g ∈ Submodule.span ℂ (range (@AddCircle.fourier T)), ∀ c : ℂ, ∃ P : ℂ[X], ∀ x : 𝕋, (ev P x).re = (c * g x).re := by
    intro g hg
    induction hg using Submodule.span_induction with
    | mem g hg =>
      obtain ⟨n, rfl⟩ := hg
      intro c
      rcases Int.eq_nat_or_neg n with ⟨m, rfl | rfl⟩
      · exact ⟨monomial m c, fun x => by rw [ev_monomial]; simp⟩
      · refine ⟨monomial m (starRingEnd ℂ c), fun x => ?_⟩
        rw [ev_monomial, AddCircle.fourier_neg, ContinuousMap.smul_apply, smul_eq_mul, ← Complex.conj_re, map_mul, Complex.conj_conj]
    | zero => exact fun c => ⟨0, by simp⟩
    | add g h _ _ ihg ihh =>
      intro c
      obtain ⟨P, hP⟩ := ihg c
      obtain ⟨Q, hQ⟩ := ihh c
      exact ⟨P + Q, fun x => by
        rw [map_add, ContinuousMap.add_apply, Complex.add_re, hP, hQ, ContinuousMap.add_apply, mul_add, Complex.add_re]⟩
    | smul a g _ ih =>
      intro c
      obtain ⟨P, hP⟩ := ih (c * a)
      exact ⟨P, fun x => by rw [hP, ContinuousMap.smul_apply, smul_eq_mul, mul_assoc]⟩
  let U : C(𝕋, ℂ) := ⟨fun x => (u x : ℂ), by fun_prop⟩
  have h1 : U ∈ (Submodule.span ℂ (range (@AddCircle.fourier T))).topologicalClosure := by
    rw [AddCircle.span_fourier_closure_eq_top]; trivial
  obtain ⟨g, hg, hUg⟩ := Metric.mem_closure_iff.1 h1 δ hδ
  obtain ⟨P, hP⟩ := key g hg 1
  refine ⟨P - Polynomial.C ((P.eval 0).im * Complex.I), by simp, fun x => ?_⟩
  have h2 : (ev (P - Polynomial.C ((P.eval 0).im * Complex.I)) x).re = (g x).re := by
    rw [map_sub, ContinuousMap.sub_apply, Complex.sub_re, hP, ev_apply (Polynomial.C _)]; simp
  rw [h2]
  have h3 := (ContinuousMap.dist_apply_le_dist (f := U) (g := g) x).trans_lt hUg
  rw [dist_eq_norm] at h3
  have h4 := (Complex.abs_re_le_norm _).trans_lt h3
  rw [Complex.sub_re, abs_sub_comm] at h4
  exact h4

/-- The approximating functions for a compact null set. -/
theorem exists_seq {E : Set 𝕋} (hE : IsCompact E) (hE0 : haarAddCircle E = 0) (n : ℕ) :
    ∃ P : ℂ[X], (∀ x : 𝕋, 0 ≤ (ev P x).re) ∧ (∀ x ∈ E, (n : ℝ) ≤ (ev P x).re) ∧
      (Complex.exp (-(P.eval 0))).re ≥ Real.exp (-(3 / ((n : ℝ) + 1))) := by
  have hn : (0 : ℝ) < (n : ℝ) + 1 := by positivity
  obtain ⟨W, hEW, hW, hWm⟩ := E.exists_isOpen_lt_of_lt (μ := haarAddCircle) (ENNReal.ofReal (1 / ((n : ℝ) + 1) ^ 2))
    (by rw [hE0, ENNReal.ofReal_pos]; positivity)
  obtain ⟨w, hw0, hw1, hw⟩ := exists_continuous_zero_one_of_isClosed hW.isClosed_compl hE.isClosed
    (disjoint_left.2 fun x hx hx' => hx (hEW hx'))
  set δ := 1 / ((n : ℝ) + 1) with hδ
  have hδ0 : 0 < δ := by positivity
  let u : C(𝕋, ℝ) := ⟨fun x => ((n : ℝ) + 1) * w x + δ, by fun_prop⟩
  obtain ⟨P, hP0, hP⟩ := exists_re_approx u hδ0
  have hint {f : 𝕋 → ℝ} (hf : Continuous f) : Integrable f haarAddCircle :=
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  refine ⟨P, fun x => ?_, fun x hx => ?_, ?_⟩
  · have h1 := (abs_lt.1 (hP x)).1
    change -δ < _ - (((n : ℝ) + 1) * w x + δ) at h1
    nlinarith [(hw x).1]
  · have h1 := (abs_lt.1 (hP x)).1
    change -δ < _ - (((n : ℝ) + 1) * w x + δ) at h1
    rw [hw1 hx] at h1
    simp only [Pi.one_apply] at h1; linarith
  · have h1 : (P.eval 0).re = ∫ x : 𝕋, (ev P x).re ∂haarAddCircle := by
      rw [← mean_ev (T := T), mean_apply]
      have := integral_re (𝕜 := ℂ) (μ := (haarAddCircle : Measure 𝕋)) (f := fun x => ev P x)
        ((ev P).continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      simpa only [RCLike.re_to_complex] using this.symm
    have h2 : ∫ x : 𝕋, w x ∂haarAddCircle ≤ δ ^ 2 := by
      have h3 : ∫ x : 𝕋, w x ∂haarAddCircle ≤ ∫ x : 𝕋, W.indicator (fun _ => (1 : ℝ)) x ∂haarAddCircle := by
        refine integral_mono (hint w.continuous) ((integrable_const 1).indicator hW.measurableSet) fun x => ?_
        by_cases hx : x ∈ W
        · rw [indicator_of_mem hx]; exact (hw x).2
        · rw [indicator_of_notMem hx]; exact (hw0 hx).le
      refine h3.trans ?_
      rw [integral_indicator hW.measurableSet, setIntegral_const, smul_eq_mul, mul_one]
      refine ENNReal.toReal_le_of_le_ofReal (by positivity) (hWm.le.trans_eq ?_)
      rw [hδ, div_pow, one_pow]
    have h4 : (P.eval 0).re ≤ 3 * δ := by
      have h5 : ∫ x : 𝕋, (ev P x).re ∂haarAddCircle ≤ ∫ x : 𝕋, (((n : ℝ) + 1) * w x + 2 * δ) ∂haarAddCircle := by
        refine integral_mono (hint (by fun_prop)) (hint (by fun_prop)) fun x => ?_
        have h1 := (abs_lt.1 (hP x)).2
        change _ - (((n : ℝ) + 1) * w x + δ) < δ at h1
        change (ev P x).re ≤ ((n : ℝ) + 1) * w x + 2 * δ
        linarith
      rw [integral_add (hint (by fun_prop)) (hint (by fun_prop)), integral_const_mul] at h5
      have h6 : ((n : ℝ) + 1) * ∫ x : 𝕋, w x ∂haarAddCircle ≤ δ := by
        calc _ ≤ ((n : ℝ) + 1) * δ ^ 2 := by gcongr
          _ = δ := by rw [hδ]; field_simp
      rw [h1]; simp at h5; linarith
    have h7 : P.eval 0 = ((P.eval 0).re : ℂ) := by
      conv_lhs => rw [← Complex.re_add_im (P.eval 0), hP0]
      simp
    rw [h7, ← Complex.ofReal_neg, ← Complex.ofReal_exp, Complex.ofReal_re, ge_iff_le, Real.exp_le_exp]
    rw [show 3 / ((n : ℝ) + 1) = 3 * δ by rw [hδ]; ring]; linarith

/-- For a functional that vanishes on `e^{inθ}`, `n ≥ 1`, multiplication by the approximating functions has no effect in
the limit. -/
theorem tendsto_fourier {L : C(𝕋, ℂ) →L[ℂ] ℂ} (hL : ∀ n : ℕ, 0 < n → L (AddCircle.fourier (n : ℤ)) = 0) {P : ℕ → ℂ[X]}
    (h0 : ∀ n, ∀ x : 𝕋, 0 ≤ (ev (P n) x).re)
    (h1 : ∀ n : ℕ, (Complex.exp (-((P n).eval 0))).re ≥ Real.exp (-(3 / ((n : ℝ) + 1)))) (m : ℤ) :
    Tendsto (fun n => L (ex (P n) * AddCircle.fourier m)) atTop (𝓝 (L (AddCircle.fourier m))) := by
  have hcoef (j : ℤ) : Tendsto (fun n => mean (ex (P n) * AddCircle.fourier j : C(𝕋, ℂ))) atTop (𝓝 (mean (AddCircle.fourier j : C(𝕋, ℂ)))) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    have hlim : Tendsto (fun n : ℕ => √(2 - 2 * Real.exp (-(3 / ((n : ℝ) + 1))))) atTop (𝓝 0) := by
      have h2 : Tendsto (fun n : ℕ => 3 / ((n : ℝ) + 1)) atTop (𝓝 0) := by
        have := (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).const_mul 3
        simp only [mul_zero, mul_one_div] at this
        exact this
      have h3 : Tendsto (fun n : ℕ => √(2 - 2 * Real.exp (-(3 / ((n : ℝ) + 1))))) atTop (𝓝 √(2 - 2 * Real.exp (-0))) :=
        (((Real.continuous_exp.tendsto _).comp h2.neg).const_mul 2 |>.const_sub 2).sqrt
      simpa using h3
    refine squeeze_zero (fun _ => norm_nonneg _) (fun n => ?_) hlim
    have e : mean (ex (P n) * AddCircle.fourier j : C(𝕋, ℂ)) - mean (AddCircle.fourier j : C(𝕋, ℂ)) =
        mean ((ex (P n) - 1) * AddCircle.fourier j : C(𝕋, ℂ)) := by rw [← map_sub]; congr 1; ring
    rw [e, mean_apply]
    refine (norm_integral_le_integral_norm _).trans ?_
    have e2 (x : 𝕋) : ‖((ex (P n) - 1) * AddCircle.fourier j : C(𝕋, ℂ)) x‖ = ‖ex (P n) x - 1‖ := by
      simp [AddCircle.fourier_apply, Circle.norm_coe]
    simp only [e2]
    refine (mean_norm_sub_one (h0 n)).trans (Real.sqrt_le_sqrt ?_)
    linarith [h1 n]
  rcases Int.eq_nat_or_neg m with ⟨k, rfl | rfl⟩
  · rcases Nat.eq_zero_or_pos k with rfl | hk
    · have h2 (n : ℕ) := L_neg hL (ex_mem (P n)) 0
      simp only [Nat.cast_zero, neg_zero, zero_add, Finset.range_one, Finset.sum_singleton, sub_zero] at h2
      simp only [Nat.cast_zero, h2]
      have h3 := (hcoef 0).mul_const (L (AddCircle.fourier 0))
      rwa [mean_fourier, if_pos rfl, one_mul] at h3
    · simp only [L_pos hL (ex_mem _) hk, hL k hk]; exact tendsto_const_nhds
  · simp only [fun n => L_neg hL (ex_mem (P n)) k]
    have h3 := tendsto_finsetSum (Finset.range (k + 1)) fun j _ => (hcoef (-(j : ℤ))).mul_const (L (AddCircle.fourier ((j : ℤ) - k)))
    convert h3 using 2
    rw [Finset.sum_eq_single_of_mem 0 (Finset.mem_range.2 (by omega)) fun j _ hj => ?_]
    · simp [mean_fourier]
    · rw [mean_fourier, if_neg (by omega), zero_mul]

theorem norm_ex_le {P : ℂ[X]} (h0 : ∀ x : 𝕋, 0 ≤ (ev P x).re) : ‖(ex P : C(𝕋, ℂ))‖ ≤ 1 :=
  (ContinuousMap.norm_le _ zero_le_one).2 fun x => by rw [norm_ex, Real.exp_le_one_iff]; linarith [h0 x]

theorem tendsto_continuous {L : C(𝕋, ℂ) →L[ℂ] ℂ} (hL : ∀ n : ℕ, 0 < n → L (AddCircle.fourier (n : ℤ)) = 0) {P : ℕ → ℂ[X]}
    (h0 : ∀ n, ∀ x : 𝕋, 0 ≤ (ev (P n) x).re)
    (h1 : ∀ n : ℕ, (Complex.exp (-((P n).eval 0))).re ≥ Real.exp (-(3 / ((n : ℝ) + 1)))) (φ : C(𝕋, ℂ)) :
    Tendsto (fun n => L (ex (P n) * φ)) atTop (𝓝 (L φ)) := by
  have hspan : ∀ g ∈ Submodule.span ℂ (range (@AddCircle.fourier T)), Tendsto (fun n => L (ex (P n) * g)) atTop (𝓝 (L g)) := by
    intro g hg
    induction hg using Submodule.span_induction with
    | mem g hg => obtain ⟨m, rfl⟩ := hg; exact tendsto_fourier hL h0 h1 m
    | zero => simp
    | add g h _ _ ihg ihh => simp only [mul_add, map_add]; exact ihg.add ihh
    | smul a g _ ih => simp only [mul_smul_comm, map_smul]; exact ih.const_smul a
  have h2 : φ ∈ (Submodule.span ℂ (range (@AddCircle.fourier T))).topologicalClosure := by
    rw [AddCircle.span_fourier_closure_eq_top]; trivial
  rw [Metric.tendsto_atTop]
  intro ε hε
  set C := ‖L‖ + 1 with hC
  have hC0 : 0 < C := by positivity
  obtain ⟨g, hg, hφg⟩ := Metric.mem_closure_iff.1 h2 (ε / (3 * C)) (by positivity)
  obtain ⟨N, hN⟩ := Metric.tendsto_atTop.1 (hspan g hg) (ε / 3) (by positivity)
  refine ⟨N, fun n hn => ?_⟩
  rw [dist_eq_norm] at hφg
  have a1 : ‖L (ex (P n) * φ) - L (ex (P n) * g)‖ ≤ C * ‖φ - g‖ := by
    rw [← map_sub, ← mul_sub]
    refine (L.le_opNorm _).trans ?_
    have := (norm_mul_le (ex (P n)) (φ - g)).trans (mul_le_mul_of_nonneg_right (norm_ex_le (h0 n)) (norm_nonneg _))
    rw [one_mul] at this
    gcongr; linarith
  have a2 : ‖L g - L φ‖ ≤ C * ‖φ - g‖ := by
    rw [← map_sub, norm_sub_rev φ]
    refine (L.le_opNorm _).trans ?_
    gcongr; linarith
  have a3 : C * ‖φ - g‖ < ε / 3 := by
    calc C * ‖φ - g‖ < C * (ε / (3 * C)) := by gcongr
      _ = ε / 3 := by field_simp
  have a4 := hN n hn
  rw [dist_eq_norm] at a4 ⊢
  calc ‖L (ex (P n) * φ) - L φ‖ = ‖(L (ex (P n) * φ) - L (ex (P n) * g)) + (L (ex (P n) * g) - L g) + (L g - L φ)‖ := by
        congr 1; ring
    _ ≤ _ := norm_add₃_le
    _ < ε := by linarith

/-- The core of the argument, for a functional `J` on functions that is dominated by a finite measure `ν`: if
`J e^{inθ} = 0` for `n ≥ 1`, then `J` vanishes on the indicator function of a compact null set. -/
theorem core {ν : Measure 𝕋} [IsFiniteMeasure ν] {J : (𝕋 → ℂ) → ℂ}
    (hJ : ∀ f g : 𝕋 → ℂ, MeasureTheory.Integrable f ν → MeasureTheory.Integrable g ν → ‖J f - J g‖ ≤ ∫ x, ‖f x - g x‖ ∂ν)
    (hJ0 : J 0 = 0) {Λ : C(𝕋, ℂ) →L[ℂ] ℂ} (hΛ : ∀ φ : C(𝕋, ℂ), Λ φ = J φ)
    (h : ∀ n : ℕ, 0 < n → J (AddCircle.fourier (n : ℤ)) = 0) {E : Set 𝕋}
    (hE : IsCompact E) (hE0 : haarAddCircle E = 0) : J (E.indicator fun _ => 1) = 0 := by
  choose P h0 h1 h2 using exists_seq hE hE0
  have hEm := hE.measurableSet
  have hint {f : 𝕋 → ℂ} (hf : Continuous f) : MeasureTheory.Integrable f ν :=
    hf.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hJ' {f : 𝕋 → ℂ} (hf : MeasureTheory.Integrable f ν) : ‖J f‖ ≤ ∫ x, ‖f x‖ ∂ν := by
    have := hJ f 0 hf (integrable_zero _ _ _)
    simpa [hJ0] using this
  have hI : MeasureTheory.Integrable (E.indicator fun _ => (1 : ℂ)) ν := (integrable_const 1).indicator hEm
  by_contra hne
  set ε := ‖J (E.indicator fun _ => 1)‖ with hε
  have hε0 : 0 < ε := norm_pos_iff.2 hne
  obtain ⟨φ, -, hφ, hφc, hφi⟩ := hI.exists_hasCompactSupport_integral_sub_le (ε := ε / 5) (by positivity)
  let Φ : C(𝕋, ℂ) := ⟨φ, hφc⟩
  have hlim := tendsto_continuous (L := Λ) (fun n hn => (hΛ _).trans (h n hn)) h0 h2 Φ
  have hsmall : Tendsto (fun n : ℕ => Real.exp (-(n : ℝ)) * ν.real univ) atTop (𝓝 0) := by
    have := ((Real.tendsto_exp_neg_atTop_nhds_zero).comp tendsto_natCast_atTop_atTop).mul_const (ν.real univ)
    simpa using this
  obtain ⟨n, hn1, hn2⟩ := ((Metric.tendsto_nhds.1 hlim (ε / 5) (by positivity)).and
    (hsmall.eventually (gt_mem_nhds (show 0 < ε / 5 by positivity)))).exists
  -- the integral of the indicator function and of the approximation
  have b1 : ‖J (E.indicator fun _ => 1) - Λ Φ‖ ≤ ε / 5 := by
    rw [hΛ]; exact (hJ _ _ hI hφi).trans hφ
  have b2 : ‖Λ (ex (P n) * Φ)‖ ≤ 2 * (ε / 5) := by
    have hi1 : MeasureTheory.Integrable (fun x => ex (P n) x * E.indicator (fun _ => (1 : ℂ)) x) ν := by
      refine hI.mono ((ex (P n)).continuous.aestronglyMeasurable.mul hI.aestronglyMeasurable) (.of_forall fun x => ?_)
      rw [norm_mul]
      exact mul_le_of_le_one_left (norm_nonneg _) ((ContinuousMap.norm_coe_le_norm _ x).trans (norm_ex_le (h0 n)))
    have hi2 : MeasureTheory.Integrable (fun x => ex (P n) x * φ x) ν := hint (by fun_prop)
    have c1 : ‖J (fun x => ex (P n) x * φ x) - J (fun x => ex (P n) x * E.indicator (fun _ => (1 : ℂ)) x)‖ ≤ ε / 5 := by
      refine (hJ _ _ hi2 hi1).trans (le_trans ?_ hφ)
      refine integral_mono (hi2.sub hi1).norm (hI.sub hφi).norm fun x => ?_
      change ‖ex (P n) x * φ x - ex (P n) x * E.indicator (fun _ => (1 : ℂ)) x‖ ≤ ‖E.indicator (fun _ => (1 : ℂ)) x - φ x‖
      rw [← mul_sub, norm_mul, norm_sub_rev]
      exact mul_le_of_le_one_left (norm_nonneg _) ((ContinuousMap.norm_coe_le_norm _ x).trans (norm_ex_le (h0 n)))
    have c2 : ‖J (fun x => ex (P n) x * E.indicator (fun _ => (1 : ℂ)) x)‖ ≤ ε / 5 := by
      refine (hJ' hi1).trans (le_trans ?_ hn2.le)
      have := MeasureTheory.norm_integral_le_of_norm_le_const (μ := ν) (C := Real.exp (-(n : ℝ)))
        (f := fun x => ‖ex (P n) x * E.indicator (fun _ => (1 : ℂ)) x‖) (.of_forall fun x => by
          by_cases hx : x ∈ E
          · rw [indicator_of_mem hx, mul_one, norm_norm, norm_ex, Real.exp_le_exp]; linarith [h1 n x hx]
          · rw [indicator_of_notMem hx, mul_zero, norm_zero, norm_zero]; positivity)
      rwa [Real.norm_of_nonneg (integral_nonneg fun x => norm_nonneg _)] at this
    have e : Λ (ex (P n) * Φ) = J (fun x => ex (P n) x * φ x) := hΛ _
    rw [e]
    have := norm_add_le (J (fun x => ex (P n) x * φ x) - J (fun x => ex (P n) x * E.indicator (fun _ => (1 : ℂ)) x))
      (J (fun x => ex (P n) x * E.indicator (fun _ => (1 : ℂ)) x))
    rw [sub_add_cancel] at this
    linarith
  rw [dist_eq_norm] at hn1
  set a := J (E.indicator fun _ => 1)
  have e : a = (a - Λ Φ) - (Λ (ex (P n) * Φ) - Λ Φ) + Λ (ex (P n) * Φ) := by ring
  have b3 : ε ≤ ‖a - Λ Φ‖ + ‖Λ (ex (P n) * Φ) - Λ Φ‖ + ‖Λ (ex (P n) * Φ)‖ := by
    calc ε = ‖(a - Λ Φ) - (Λ (ex (P n) * Φ) - Λ Φ) + Λ (ex (P n) * Φ)‖ := by rw [← e]
      _ ≤ _ := (norm_add_le _ _).trans (add_le_add_left (norm_sub_le _ _) _)
  linarith

/-! ### Complex measures -/

open VectorMeasure

theorem isFiniteMeasure_variation {X : Type*} [MeasurableSpace X] (μ : ComplexMeasure X) : IsFiniteMeasure μ.variation := by
  have h : μ.variation ≤ (ComplexMeasure.re μ).totalVariation + (ComplexMeasure.im μ).totalVariation := by
    refine variation_le_of_forall_eNorm_le fun E hE => ?_
    have h1 : μ E = ((ComplexMeasure.re μ E : ℝ) : ℂ) + ((ComplexMeasure.im μ E : ℝ) : ℂ) * Complex.I :=
      (Complex.re_add_im (μ E)).symm
    rw [h1]
    refine (eNorm_add_le _ _).trans ?_
    rw [Measure.add_apply]
    refine add_le_add ?_ ?_
    · refine le_trans (le_of_eq ?_) ((ComplexMeasure.re μ).eNorm_le_totalVariation E)
      rw [← ofReal_norm, ← ofReal_norm, Complex.norm_real]
    · refine le_trans (le_of_eq ?_) ((ComplexMeasure.im μ).eNorm_le_totalVariation E)
      rw [← ofReal_norm, ← ofReal_norm, norm_mul, Complex.norm_I, mul_one, Complex.norm_real]
  exact isFiniteMeasure_of_le _ h

/-- The bilinear form of the integral of complex functions. -/
noncomputable abbrev B : ℂ →L[ℝ] ℂ →L[ℝ] ℂ := ContinuousLinearMap.mul ℝ ℂ

theorem norm_B : ‖B‖ ≤ 1 := ContinuousLinearMap.opNorm_mul_le ℝ ℂ

theorem norm_int_le {X : Type*} [MeasurableSpace X] (μ : ComplexMeasure X) (f : X → ℂ) :
    ‖∫ᵛ x, f x ∂[B; μ]‖ ≤ ∫ x, ‖f x‖ ∂μ.variation := by
  refine (norm_integral_le_integral_norm (B := B)).trans ?_
  have := integral_nonneg (μ := μ.variation) (f := fun x => ‖f x‖) fun x => norm_nonneg _
  exact mul_le_of_le_one_left this norm_B

theorem int_const_mul {X : Type*} [MeasurableSpace X] (μ : ComplexMeasure X) (c : ℂ) (f : X → ℂ) :
    ∫ᵛ x, c * f x ∂[B; μ] = c * ∫ᵛ x, f x ∂[B; μ] := by
  rw [VectorMeasure.integral_eq_setToFun, VectorMeasure.integral_eq_setToFun]
  refine setToFun_smul (𝕜 := ℂ) _ (fun c s x => ?_) c f
  change c * x * μ s = c * (x * μ s)
  ring

/-- The functional of a complex measure. -/
noncomputable def functional (μ : ComplexMeasure 𝕋) : C(𝕋, ℂ) →L[ℂ] ℂ :=
  haveI := isFiniteMeasure_variation μ
  LinearMap.mkContinuous
    { toFun := fun φ => ∫ᵛ x, φ x ∂[B; μ]
      map_add' := fun φ ψ => integral_fun_add (φ.continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
        (ψ.continuous.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      map_smul' := fun c φ => int_const_mul μ c _ } (μ.variation.real univ) fun φ => by
    refine (norm_int_le μ _).trans ?_
    have := MeasureTheory.norm_integral_le_of_norm_le_const (μ := μ.variation) (f := fun x => ‖φ x‖) (C := ‖φ‖)
      (.of_forall fun x => by rw [norm_norm]; exact φ.norm_coe_le_norm x)
    rw [Real.norm_of_nonneg (integral_nonneg fun x => norm_nonneg _)] at this
    linarith

theorem measure_compact (μ : ComplexMeasure 𝕋) (h : ∀ n : ℕ, 0 < n → ∫ᵛ x, AddCircle.fourier (n : ℤ) x ∂[B; μ] = 0) {E : Set 𝕋}
    (hE : IsCompact E) (hE0 : haarAddCircle E = 0) : μ E = 0 := by
  haveI := isFiniteMeasure_variation μ
  have h1 := core (ν := μ.variation) (J := fun f => ∫ᵛ x, f x ∂[B; μ]) (Λ := functional μ)
    (fun f g hf hg => by rw [← integral_fun_sub hf hg]; exact norm_int_le μ _) integral_zero
    (fun _ => rfl) h hE hE0
  rw [← h1, VectorMeasure.integral_eq_setToFun]
  refine ((setToFun_indicator_const _ hE.measurableSet (measure_ne_top _ _) (1 : ℂ)).trans ?_).symm
  change (1 : ℂ) * μ E = μ E
  rw [one_mul]

/-- Q3527067, **F. and M. Riesz theorem**: let `μ` be a complex Borel measure on the circle `ℝ / Tℤ` such that the
integrals of `e^{2πinx/T}` vanish for all `n = 1, 2, …`. Then `μ` is absolutely continuous with respect to the Haar measure,
that is, `μ E = 0` for each Borel set `E` of Haar measure zero. -/
theorem fm_riesz (μ : ComplexMeasure 𝕋)
    (h : ∀ n : ℕ, 0 < n → ∫ᵛ x, AddCircle.fourier (n : ℤ) x ∂[ContinuousLinearMap.mul ℝ ℂ; μ] = 0) :
    μ ≪ᵥ (haarAddCircle : Measure 𝕋).toENNRealVectorMeasure := by
  haveI := isFiniteMeasure_variation μ
  intro A hA
  by_cases hAm : MeasurableSet A
  swap; · exact μ.not_measurable hAm
  rw [Measure.toENNRealVectorMeasure_apply_measurable hAm] at hA
  by_contra hne
  have hε : 0 < ‖μ A‖ := norm_pos_iff.2 hne
  obtain ⟨K, hKA, hK, hKm⟩ := hAm.exists_isCompact_sdiff_lt (μ := μ.variation) (measure_ne_top _ _)
    (ε := ENNReal.ofReal ‖μ A‖) (ENNReal.ofReal_pos.2 hε).ne'
  have h1 := measure_compact μ h hK (measure_mono_null hKA hA)
  have h2 := VectorMeasure.of_add_of_sdiff (v := μ) hK.measurableSet hAm hKA
  rw [h1, zero_add] at h2
  have h3 := eNorm_measure_le_variation μ (A \ K)
  rw [h2, ← ofReal_norm] at h3
  exact (h3.trans_lt hKm).false

end Thousand.FMRiesz
