import Mathlib
import Undergrad.ComplexBasic
import Undergrad.AnalysisOrthogonalPolynomials

/-!
# Laguerre polynomials (entry 70)

The completeness theorem of `AnalysisOrthogonalPolynomials` is proved here under the weaker hypothesis that
`exp (c |x|)` is integrable for some `c > 0`, and it is applied to the measure `exp (-x) dx` on `(0, ∞)`.
-/

open MeasureTheory Polynomial Filter Topology Set
open scoped ENNReal Nat Real InnerProductSpace

namespace Undergrad.OrthogonalPolynomials

variable {μ : Measure ℝ} {g : ℝ → ℝ} {c : ℝ}

theorem memLp_exp_half (h : Integrable (fun x ↦ Real.exp (c * |x|)) μ) :
    MemLp (fun x ↦ Real.exp (c / 2 * |x|)) 2 μ := by
  rw [memLp_two_iff_integrable_sq (by fun_prop)]
  refine h.congr (.of_forall fun x ↦ ?_)
  simp only
  rw [← Real.exp_natCast_mul]
  congr 1; push_cast; ring

theorem memLp_eval' (hc : 0 < c) (h : Integrable (fun x ↦ Real.exp (c * |x|)) μ) (Q : ℝ[X]) :
    MemLp (fun x ↦ Q.eval x) 2 μ := by
  induction Q using Polynomial.induction_on' with
  | add p q hp hq =>
    simp only [eval_add]; exact MemLp.add hp hq
  | monomial n a =>
    refine (memLp_exp_half h).of_le_mul (c := |a| * (n ! / (c / 2) ^ n)) (by fun_prop)
      (.of_forall fun x ↦ ?_)
    rw [eval_monomial, norm_mul, norm_pow, Real.norm_eq_abs, Real.norm_eq_abs, Real.norm_of_nonneg
      (Real.exp_pos _).le, mul_assoc]
    gcongr
    have := Real.pow_div_factorial_le_exp (c / 2 * |x|) (by positivity) n
    rw [div_le_iff₀ (by positivity), mul_pow] at this
    rw [div_mul_eq_mul_div, le_div_iff₀ (by positivity)]
    linarith

/-- Completeness of the polynomials: if `exp (c |x|)` is integrable for the measure `μ` for some `c > 0`, a
function `g ∈ L²(μ)` orthogonal to all the monomials is zero. The function `z ↦ ∫ g(x) exp (z x) dμ` is
holomorphic on the strip `|Re z| < c / 2` and vanishes near `0`, hence on the imaginary axis. -/
theorem ae_eq_zero_of_forall_integral_pow' [IsFiniteMeasure μ] (hc : 0 < c)
    (h : Integrable (fun x ↦ Real.exp (c * |x|)) μ) (hg : MemLp g 2 μ)
    (h0 : ∀ n : ℕ, ∫ x, g x * x ^ n ∂μ = 0) : g =ᵐ[μ] 0 := by
  have hgi : Integrable g μ := hg.integrable one_le_two
  have hgm : AEStronglyMeasurable (fun x ↦ (g x : ℂ)) μ :=
    Complex.continuous_ofReal.comp_aestronglyMeasurable hg.aestronglyMeasurable
  have hdom : Integrable (fun x ↦ |g x| * Real.exp (c / 2 * |x|)) μ :=
    MemLp.integrable_mul (MemLp.abs hg) (memLp_exp_half h)
  have hnear : ∀ z : ℂ, ‖z‖ < c / 2 → ∫ x, (g x : ℂ) * Complex.exp (z * x) ∂μ = 0 := by
    intro z hz
    have hs := hasSum_integral_of_dominated_convergence (μ := μ)
      (F := fun (n : ℕ) x ↦ (g x : ℂ) * ((z * x) ^ n / n !))
      (f := fun x ↦ (g x : ℂ) * Complex.exp (z * x))
      (fun n x ↦ |g x| * ((c / 2 * |x|) ^ n / n !)) (fun n ↦ hgm.mul (by fun_prop))
      (fun n ↦ .of_forall fun x ↦ ?_)
      (.of_forall fun x ↦ (Real.summable_pow_div_factorial _).mul_left _) ?_
      (.of_forall fun x ↦ ?_)
    · have hz : ∀ n : ℕ, ∫ x, (g x : ℂ) * ((z * x) ^ n / n !) ∂μ = 0 := by
        intro n
        have e : ∀ x : ℝ, (g x : ℂ) * ((z * x) ^ n / n !) =
            (z ^ n / n !) * ((g x * x ^ n : ℝ) : ℂ) := fun x ↦ by
          push_cast; ring
        simp only [e]
        rw [integral_const_mul, integral_complex_ofReal, h0 n]
        simp
      simp only [hz] at hs
      exact hs.unique hasSum_zero
    · rw [norm_mul, norm_div, norm_pow, norm_mul, Complex.norm_real, Complex.norm_real,
        Complex.norm_natCast, Real.norm_eq_abs, Real.norm_eq_abs]
      gcongr
    · have e : (fun x ↦ ∑' n : ℕ, |g x| * ((c / 2 * |x|) ^ n / n !)) =
          fun x ↦ |g x| * Real.exp (c / 2 * |x|) := by
        ext x
        rw [tsum_mul_left, Real.exp_eq_exp_ℝ, NormedSpace.exp_eq_tsum_div]
      rw [e]
      exact hdom
    · refine HasSum.mul_left _ ?_
      rw [Complex.exp_eq_exp_ℂ]
      exact NormedSpace.expSeries_div_hasSum_exp _
  set U : Set ℂ := Complex.re ⁻¹' Ioo (-(c / 2)) (c / 2) with hUdef
  have hU : IsOpen U := isOpen_Ioo.preimage Complex.continuous_re
  have hUc : IsPreconnected U :=
    ((convex_Ioo (-(c / 2)) (c / 2)).linear_preimage Complex.reLm).isPreconnected
  have hd : DifferentiableOn ℂ (fun z ↦ ∫ x, (g x : ℂ) * Complex.exp (z * x) ∂μ) U := by
    refine ComplexBasic.differentiableOn_integral_of_dominated hU
      (fun z _ ↦ hgm.mul (by fun_prop)) (.of_forall fun x ↦ by fun_prop)
      fun z hz ↦ ⟨U, hU.mem_nhds hz, _, hdom, .of_forall fun x w hw ↦ ?_⟩
    rw [norm_mul, Complex.norm_real, Real.norm_eq_abs, Complex.norm_exp]
    gcongr
    rw [Complex.re_mul_ofReal]
    refine (le_abs_self _).trans ?_
    rw [abs_mul]
    gcongr
    exact (abs_lt.2 hw).le
  have h0U : (0 : ℂ) ∈ U := by
    simp only [hUdef, mem_preimage, Complex.zero_re]; exact ⟨by linarith, by linarith⟩
  have hzero := (hd.analyticOnNhd hU).eqOn_zero_of_preconnected_of_eventuallyEq_zero hUc h0U (by
    filter_upwards [Metric.ball_mem_nhds (0 : ℂ) (half_pos hc)] with z hz
    exact hnear z (by simpa using hz))
  have hF : ∀ t : ℝ, ∫ x, (g x : ℂ) * Complex.exp (t * x * Complex.I) ∂μ = 0 := by
    intro t
    have h1 : (t * Complex.I : ℂ) ∈ U := by
      simp only [hUdef, mem_preimage, Complex.re_ofReal_mul, Complex.I_re, mul_zero]
      exact ⟨by linarith, by linarith⟩
    have h2 := hzero h1
    simp only [Pi.zero_apply] at h2
    rw [← h2]
    refine integral_congr_ae (.of_forall fun x ↦ ?_)
    simp only
    congr 2; ring
  have hmeas : ∀ s : ℝ → ℝ, Integrable s μ →
      IsFiniteMeasure (μ.withDensity fun x ↦ ENNReal.ofReal (s x)) := fun s hs ↦
    isFiniteMeasure_withDensity_ofReal hs.2
  have hgn : Integrable (fun x ↦ -g x) μ := hgi.neg
  have := hmeas g hgi
  have := hmeas (fun x ↦ -g x) hgn
  have hchar : ∀ (s : ℝ → ℝ), Integrable s μ → ∀ t : ℝ,
      charFun (μ.withDensity fun x ↦ ENNReal.ofReal (s x)) t =
        ∫ x, ((max (s x) 0 : ℝ) : ℂ) * Complex.exp (t * x * Complex.I) ∂μ := by
    intro s hs t
    rw [charFun_apply_real, integral_withDensity_eq_integral_toReal_smul₀
      hs.1.aemeasurable.ennreal_ofReal (.of_forall fun x ↦ ENNReal.ofReal_lt_top)]
    refine integral_congr_ae (.of_forall fun x ↦ ?_)
    simp only [ENNReal.toReal_ofReal', Complex.real_smul]
  have hint : ∀ s : ℝ → ℝ, Integrable s μ → ∀ t : ℝ,
      Integrable (fun x ↦ ((max (s x) 0 : ℝ) : ℂ) * Complex.exp (t * x * Complex.I)) μ := by
    intro s hs t
    refine Integrable.mul_bdd (c := 1) hs.pos_part.ofReal (by fun_prop) (.of_forall fun x ↦ ?_)
    rw [← Complex.ofReal_mul, Complex.norm_exp_ofReal_mul_I]
  have heq : (μ.withDensity fun x ↦ ENNReal.ofReal (g x)) =
      μ.withDensity fun x ↦ ENNReal.ofReal (-g x) := by
    refine Measure.ext_of_charFun (funext fun t ↦ ?_)
    rw [hchar g hgi, hchar _ hgn, ← sub_eq_zero, ← integral_sub (hint g hgi t)
      (hint _ hgn t), ← hF t]
    refine integral_congr_ae (.of_forall fun x ↦ ?_)
    simp only
    rw [← sub_mul, ← Complex.ofReal_sub]
    congr 2
    rcases le_total (g x) 0 with hx | hx
    · rw [max_eq_right hx, max_eq_left (by linarith)]; ring
    · rw [max_eq_left hx, max_eq_right (by linarith)]; ring
  rw [withDensity_eq_iff_of_sigmaFinite hgi.1.aemeasurable.ennreal_ofReal
    hgn.1.aemeasurable.ennreal_ofReal] at heq
  filter_upwards [heq] with x hx
  rcases le_total (g x) 0 with h1 | h1
  · rw [ENNReal.ofReal_of_nonpos h1] at hx
    have := ENNReal.ofReal_eq_zero.1 hx.symm
    change g x = 0; linarith
  · rw [ENNReal.ofReal_of_nonpos (p := -g x) (by linarith)] at hx
    have := ENNReal.ofReal_eq_zero.1 hx
    change g x = 0; linarith

/-- Entry 70, general theorem. Let `μ` be a finite measure on `ℝ` such that `x ↦ exp (c |x|)` is
`μ`-integrable for some `c > 0`. Let `P n` be polynomials with `deg (P n) = n`, pairwise orthogonal in `L²(μ)`
and nonzero in `L²(μ)`. Then the normalized polynomials `P n / ‖P n‖` form a Hilbert basis of `L²(μ)`. -/
theorem exists_hilbertBasis_of_integrable_exp [IsFiniteMeasure μ] (hc : 0 < c)
    (h : Integrable (fun x ↦ Real.exp (c * |x|)) μ) (P : ℕ → ℝ[X])
    (hdeg : ∀ n, (P n).degree = n) (horth : ∀ m n, m ≠ n → ∫ x, (P m).eval x * (P n).eval x ∂μ = 0)
    (hpos : ∀ n, 0 < ∫ x, (P n).eval x ^ 2 ∂μ) :
    ∃ b : HilbertBasis ℕ ℝ (Lp ℝ 2 μ),
      ∀ n, b n =ᵐ[μ] fun x ↦ (P n).eval x / polyNorm μ (P n) := by
  have hm : ∀ n, MemLp (fun x ↦ (P n).eval x / polyNorm μ (P n)) 2 μ := fun n ↦ by
    simpa only [div_eq_inv_mul] using (memLp_eval' hc h (P n)).const_mul (polyNorm μ (P n))⁻¹
  have hN : ∀ n, polyNorm μ (P n) ≠ 0 := fun n ↦ (Real.sqrt_pos.2 (hpos n)).ne'
  have hin : ∀ (f : Lp ℝ 2 μ) n, ⟪(hm n).toLp _, f⟫_ℝ =
      (polyNorm μ (P n))⁻¹ * ∫ x, f x * (P n).eval x ∂μ := by
    intro f n
    rw [L2.inner_def, ← integral_const_mul]
    refine integral_congr_ae ?_
    filter_upwards [(hm n).coeFn_toLp] with x hx
    rw [hx, real_inner_eq_re_inner, RCLike.inner_apply]
    simp; ring
  have hon : Orthonormal ℝ fun n ↦ (hm n).toLp _ := by
    have key : ∀ m n, ⟪(hm m).toLp _, (hm n).toLp _⟫_ℝ =
        (polyNorm μ (P m))⁻¹ * (polyNorm μ (P n))⁻¹ * ∫ x, (P m).eval x * (P n).eval x ∂μ := by
      intro m n
      rw [hin, mul_assoc, ← integral_const_mul (polyNorm μ (P n))⁻¹]
      congr 1
      refine integral_congr_ae ?_
      filter_upwards [(hm n).coeFn_toLp] with x hx
      rw [hx]; ring
    rw [orthonormal_iff_ite]
    intro m n
    rw [key]
    split_ifs with hmn
    · subst hmn
      have h1 : ∫ x, (P m).eval x * (P m).eval x ∂μ = polyNorm μ (P m) * polyNorm μ (P m) := by
        rw [polyNorm, Real.mul_self_sqrt (hpos m).le]
        simp only [pow_two]
      have := hN m
      rw [h1]; field_simp
    · rw [horth m n hmn, mul_zero]
  have hbot : (Submodule.span ℝ (Set.range fun n ↦ (hm n).toLp _))ᗮ = ⊥ := by
    refine (Submodule.eq_bot_iff _).2 fun f hf ↦ ?_
    have hf0 : ∀ n, ∫ x, f x * (P n).eval x ∂μ = 0 := fun n ↦ by
      have h1 := (Submodule.mem_orthogonal _ _).1 hf _ (Submodule.subset_span ⟨n, rfl⟩)
      rw [hin] at h1
      exact (mul_eq_zero.1 h1).resolve_left (inv_ne_zero (hN n))
    have hfm : MemLp f 2 μ := Lp.memLp f
    let S : Polynomial.Sequence ℝ := ⟨P, hdeg⟩
    have hspan : Submodule.span ℝ (Set.range P) = ⊤ :=
      S.span fun i ↦ (leadingCoeff_ne_zero.2 (S.ne_zero i)).isUnit
    have hall : ∀ Q : ℝ[X], ∫ x, f x * Q.eval x ∂μ = 0 := by
      intro Q
      have hQ : Q ∈ Submodule.span ℝ (Set.range P) := hspan ▸ Submodule.mem_top
      induction hQ using Submodule.span_induction with
      | mem Q hQ => obtain ⟨n, rfl⟩ := hQ; exact hf0 n
      | zero => simp
      | add p q _ _ hp hq =>
        simp only [eval_add, mul_add]
        have h1 : Integrable (fun x ↦ f x * p.eval x) μ := hfm.integrable_mul (memLp_eval' hc h p)
        have h2 : Integrable (fun x ↦ f x * q.eval x) μ := hfm.integrable_mul (memLp_eval' hc h q)
        rw [integral_add h1 h2, hp, hq, add_zero]
      | smul c p _ hp =>
        simp only [eval_smul, smul_eq_mul, mul_left_comm _ c]
        rw [integral_const_mul, hp, mul_zero]
    have h1 := ae_eq_zero_of_forall_integral_pow' hc h hfm fun n ↦ by simpa using hall (X ^ n)
    exact Lp.ext (h1.trans (Lp.coeFn_zero ℝ 2 μ).symm)
  refine ⟨HilbertBasis.mkOfOrthogonalEqBot hon hbot, fun n ↦ ?_⟩
  rw [HilbertBasis.coe_mkOfOrthogonalEqBot]
  exact (hm n).coeFn_toLp

/-! ### Laguerre polynomials -/

/-- The operator `Q ↦ Q' - Q`, for which `(Q e^{-x})' = (Q' - Q) e^{-x}`. -/
noncomputable def lagOp (Q : ℝ[X]) : ℝ[X] := derivative Q - Q

/-- The `n`-th Laguerre polynomial `L_n`. It is defined through the operator `Q ↦ Q' - Q`, and it satisfies
Rodrigues' formula `L_n(x) = (e^x / n!) (d/dx)^n (x^n e^{-x})`, see `laguerre_rodrigues`. -/
noncomputable def laguerre (n : ℕ) : ℝ[X] := C ((n ! : ℝ)⁻¹) * lagOp^[n] (X ^ n)

theorem hasDerivAt_mul_exp_neg (Q : ℝ[X]) (x : ℝ) :
    HasDerivAt (fun x ↦ Q.eval x * Real.exp (-x)) ((lagOp Q).eval x * Real.exp (-x)) x := by
  have h1 : HasDerivAt (fun x ↦ Real.exp (-x)) (-Real.exp (-x)) x := by
    simpa using (hasDerivAt_neg x).exp
  refine ((Q.hasDerivAt x).fun_mul h1).congr_deriv ?_
  rw [lagOp, eval_sub]; ring

theorem iteratedDeriv_mul_exp_neg (k : ℕ) (Q : ℝ[X]) :
    iteratedDeriv k (fun x ↦ Q.eval x * Real.exp (-x)) =
      fun x ↦ (lagOp^[k] Q).eval x * Real.exp (-x) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [iteratedDeriv_succ, ih, Function.iterate_succ_apply']
    exact funext fun x ↦ (hasDerivAt_mul_exp_neg _ x).deriv

/-- Entry 70. **Rodrigues' formula** `L_n(x) = (e^x / n!) (d/dx)^n (x^n e^{-x})`. -/
theorem laguerre_rodrigues (n : ℕ) (x : ℝ) :
    (laguerre n).eval x = Real.exp x / n ! * iteratedDeriv n (fun x ↦ x ^ n * Real.exp (-x)) x := by
  have h := congrFun (iteratedDeriv_mul_exp_neg n (X ^ n)) x
  simp only [eval_pow, eval_X] at h
  rw [h, laguerre, eval_mul, eval_C, Real.exp_neg]
  have := (Real.exp_pos x).ne'
  field_simp

theorem lagOp_iterate_coeff (n k : ℕ) : (lagOp^[k] (X ^ n)).natDegree ≤ n ∧
    (lagOp^[k] (X ^ n)).coeff n = (-1) ^ k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', lagOp]
    refine ⟨(natDegree_sub_le _ _).trans (max_le ((natDegree_derivative_le _).trans ?_) ih.1), ?_⟩
    · omega
    · rw [coeff_sub, coeff_derivative, coeff_eq_zero_of_natDegree_lt (by omega), ih.2, pow_succ]
      ring

theorem degree_laguerre (n : ℕ) : (laguerre n).degree = n := by
  obtain ⟨h1, h2⟩ := lagOp_iterate_coeff n n
  rw [laguerre, degree_C_mul (by positivity)]
  exact le_antisymm (degree_le_of_natDegree_le h1) (le_degree_of_ne_zero (by rw [h2]; simp))

theorem dvd_lagOp_iterate (n k : ℕ) : X ^ (n - k) ∣ lagOp^[k] (X ^ n : ℝ[X]) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Function.iterate_succ_apply', lagOp]
    refine dvd_sub ?_ ((pow_dvd_pow _ (by omega)).trans ih)
    obtain ⟨w, hw⟩ := ih
    rw [hw, derivative_mul, derivative_X_pow]
    refine dvd_add ?_ ((pow_dvd_pow _ (by omega)).mul_right _)
    rw [show n - k - 1 = n - (k + 1) by omega]
    exact ((dvd_mul_left _ _).mul_right _)

/-- The measure `exp (-x) dx` on `(0, ∞)`. -/
noncomputable def laguerreMeasure : Measure ℝ :=
  (volume.restrict (Ioi 0)).withDensity fun x ↦ ENNReal.ofReal (Real.exp (-x))

theorem integral_laguerreMeasure (f : ℝ → ℝ) :
    ∫ x, f x ∂laguerreMeasure = ∫ x in Ioi 0, f x * Real.exp (-x) := by
  rw [laguerreMeasure, integral_withDensity_eq_integral_toReal_smul (by fun_prop)
    (.of_forall fun x ↦ ENNReal.ofReal_lt_top)]
  refine integral_congr_ae (.of_forall fun x ↦ ?_)
  simp only [ENNReal.toReal_ofReal (Real.exp_pos _).le, smul_eq_mul, mul_comm]

theorem integrable_laguerreMeasure {f : ℝ → ℝ} :
    Integrable f laguerreMeasure ↔ IntegrableOn (fun x ↦ f x * Real.exp (-x)) (Ioi 0) := by
  rw [laguerreMeasure, integrable_withDensity_iff_integrable_smul' (by fun_prop)
    (.of_forall fun x ↦ ENNReal.ofReal_lt_top), IntegrableOn]
  refine integrable_congr (.of_forall fun x ↦ ?_)
  simp only [ENNReal.toReal_ofReal (Real.exp_pos _).le, smul_eq_mul, mul_comm]

instance : IsFiniteMeasure laguerreMeasure := by
  have h : Integrable (fun _ : ℝ ↦ (1 : ℝ)) laguerreMeasure := by
    rw [integrable_laguerreMeasure]
    simpa using integrableOn_exp_neg_Ioi 0
  exact (integrable_const_iff_isFiniteMeasure one_ne_zero).1 h

theorem integrable_exp_laguerreMeasure :
    Integrable (fun x ↦ Real.exp (1 / 2 * |x|)) laguerreMeasure := by
  rw [integrable_laguerreMeasure]
  refine (integrableOn_exp_mul_Ioi (a := -(1 / 2)) (by norm_num) 0).congr_fun (fun x hx ↦ ?_)
    measurableSet_Ioi
  simp only
  rw [abs_of_pos hx, ← Real.exp_add]
  congr 1; ring

theorem integrableOn_eval_exp_neg (Q : ℝ[X]) :
    IntegrableOn (fun x ↦ Q.eval x * Real.exp (-x)) (Ioi 0) :=
  integrable_laguerreMeasure.1
    ((memLp_eval' one_half_pos integrable_exp_laguerreMeasure Q).integrable one_le_two)

theorem integral_lagOp (Q : ℝ[X]) :
    ∫ x in Ioi 0, (lagOp Q).eval x * Real.exp (-x) = -Q.eval 0 := by
  have h := integral_Ioi_of_hasDerivAt_of_tendsto' (a := 0) (m := 0)
    (fun x _ ↦ hasDerivAt_mul_exp_neg Q x) (integrableOn_eval_exp_neg _) ?_
  · simpa using h
  · exact Q.tendsto_div_exp_atTop.congr fun x ↦ by rw [Real.exp_neg, div_eq_mul_inv]

theorem integral_lagOp_iterate_mul (n : ℕ) (Q : ℝ[X]) {k : ℕ} (hk : k ≤ n) :
    ∫ x in Ioi 0, (lagOp^[n] (X ^ n) * Q).eval x * Real.exp (-x) =
      (-1) ^ k * ∫ x in Ioi 0, (lagOp^[n - k] (X ^ n) * derivative^[k] Q).eval x * Real.exp (-x) := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [ih (by omega)]
    set u : ℝ[X] := lagOp^[n - (k + 1)] (X ^ n) with hu
    set v : ℝ[X] := derivative^[k] Q
    have h1 : lagOp^[n - k] (X ^ n) = lagOp u := by
      rw [show n - k = n - (k + 1) + 1 by omega, Function.iterate_succ_apply', hu]
    have h2 : lagOp (u * v) = lagOp u * v + u * derivative v := by
      simp only [lagOp, derivative_mul]; ring
    have h3 : u.eval 0 = 0 := by
      obtain ⟨w, hw⟩ := dvd_lagOp_iterate n (n - (k + 1))
      have : n - (n - (k + 1)) ≠ 0 := by omega
      rw [hu, hw]; simp [this]
    have h4 := integral_lagOp (u * v)
    rw [h2, eval_mul, h3, zero_mul, neg_zero] at h4
    simp only [eval_add, add_mul] at h4
    rw [integral_add (integrableOn_eval_exp_neg _) (integrableOn_eval_exp_neg _)] at h4
    rw [h1, Function.iterate_succ_apply', pow_succ]
    linear_combination (-1) ^ k * h4

theorem integral_laguerre_mul (n : ℕ) (Q : ℝ[X]) :
    ∫ x, (laguerre n).eval x * Q.eval x ∂laguerreMeasure =
      (-1) ^ n * (n ! : ℝ)⁻¹ * ∫ x in Ioi 0, (X ^ n * derivative^[n] Q).eval x * Real.exp (-x) := by
  have h := integral_lagOp_iterate_mul n Q le_rfl
  rw [Nat.sub_self, Function.iterate_zero_apply] at h
  rw [integral_laguerreMeasure, mul_right_comm, ← h, mul_comm, ← integral_const_mul]
  refine integral_congr_ae (.of_forall fun x ↦ ?_)
  simp only [laguerre, eval_mul, eval_C]
  ring

/-- `∫_0^∞ L_n(x)² e^{-x} dx = 1`. -/
theorem integral_laguerre_sq (n : ℕ) :
    ∫ x, (laguerre n).eval x ^ 2 ∂laguerreMeasure = 1 := by
  have hnd : (laguerre n).natDegree = n := natDegree_eq_of_degree_eq_some (degree_laguerre n)
  have hc : derivative^[n] (laguerre n) = C ((-1) ^ n) := by
    have h0 : (derivative^[n] (laguerre n)).natDegree = 0 := by
      have := natDegree_iterate_derivative (laguerre n) n
      rw [hnd] at this
      omega
    rw [eq_C_of_natDegree_eq_zero h0, coeff_iterate_derivative, zero_add, Nat.descFactorial_self,
      laguerre, coeff_C_mul, (lagOp_iterate_coeff n n).2, nsmul_eq_mul, mul_inv_cancel_left₀ (by positivity)]
  have hG : ∫ x in Ioi 0, x ^ n * Real.exp (-x) = n ! := by
    rw [← Real.Gamma_nat_eq_factorial, Real.Gamma_eq_integral (by positivity)]
    refine setIntegral_congr_fun measurableSet_Ioi fun x _ ↦ ?_
    simp only [add_sub_cancel_right, Real.rpow_natCast, mul_comm]
  simp only [pow_two]
  rw [integral_laguerre_mul, hc]
  have e : ∀ x : ℝ, (X ^ n * C ((-1) ^ n) : ℝ[X]).eval x * Real.exp (-x) =
      (-1) ^ n * (x ^ n * Real.exp (-x)) := fun x ↦ by simp; ring
  simp only [e]
  rw [integral_const_mul, hG]
  have h1 : ((-1 : ℝ) ^ n) * (-1) ^ n = 1 := by rw [← mul_pow]; simp
  have h2 : (n ! : ℝ) ≠ 0 := by positivity
  field_simp
  linear_combination h1

/-- Entry 70. **The Laguerre polynomials** `L_n` form a Hilbert basis of `L²((0, ∞), e^{-x} dx)`. -/
theorem laguerre_hilbertBasis : ∃ b : HilbertBasis ℕ ℝ (Lp ℝ 2 laguerreMeasure),
    ∀ n, b n =ᵐ[laguerreMeasure] fun x ↦ (laguerre n).eval x := by
  have horth : ∀ m n, m < n →
      ∫ x, (laguerre n).eval x * (laguerre m).eval x ∂laguerreMeasure = 0 := fun m n hmn ↦ by
    have hnd : (laguerre m).natDegree = m := natDegree_eq_of_degree_eq_some (degree_laguerre m)
    rw [integral_laguerre_mul, iterate_derivative_eq_zero (by rwa [hnd])]
    simp
  have h := exists_hilbertBasis_of_integrable_exp one_half_pos integrable_exp_laguerreMeasure laguerre
    degree_laguerre (fun m n hmn ↦ ?_) fun n ↦ by rw [integral_laguerre_sq]; exact one_pos
  · simpa only [polyNorm, integral_laguerre_sq, Real.sqrt_one, div_one] using h
  · rcases lt_or_gt_of_ne hmn with h | h
    · simp only [mul_comm ((laguerre m).eval _)]
      exact horth m n h
    · exact horth n m h

end Undergrad.OrthogonalPolynomials
