import Mathlib

/-!
# Hilbert bases of orthogonal polynomials (entry 70)
-/

open MeasureTheory Polynomial Filter Topology
open scoped ENNReal Nat Real InnerProductSpace

namespace Undergrad.OrthogonalPolynomials

variable {μ : Measure ℝ} {g : ℝ → ℝ}

theorem integrable_exp_abs (h : ∀ c : ℝ, Integrable (fun x ↦ Real.exp (c * x)) μ) (c : ℝ) :
    Integrable (fun x ↦ Real.exp (c * |x|)) μ := by
  refine ((h c).add (h (-c))).mono' (by fun_prop) (.of_forall fun x ↦ ?_)
  rw [Real.norm_of_nonneg (Real.exp_pos _).le]
  change _ ≤ Real.exp (c * x) + Real.exp (-c * x)
  rcases abs_cases x with ⟨h1, -⟩ | ⟨h1, -⟩ <;> rw [h1]
  · linarith [Real.exp_pos (-c * x)]
  · rw [mul_neg, ← neg_mul]; linarith [Real.exp_pos (c * x)]

theorem memLp_exp_abs (h : ∀ c : ℝ, Integrable (fun x ↦ Real.exp (c * x)) μ) (c : ℝ) :
    MemLp (fun x ↦ Real.exp (c * |x|)) 2 μ := by
  rw [memLp_two_iff_integrable_sq (by fun_prop)]
  refine (integrable_exp_abs h (2 * c)).congr (.of_forall fun x ↦ ?_)
  simp only
  rw [← Real.exp_natCast_mul]
  congr 1; push_cast; ring

theorem memLp_eval (h : ∀ c : ℝ, Integrable (fun x ↦ Real.exp (c * x)) μ) (Q : ℝ[X]) :
    MemLp (fun x ↦ Q.eval x) 2 μ := by
  induction Q using Polynomial.induction_on' with
  | add p q hp hq => 
    simp only [eval_add]; exact MemLp.add hp hq
  | monomial n a =>
    refine (memLp_exp_abs h 1).of_le_mul (c := |a| * n !) (by fun_prop) (.of_forall fun x ↦ ?_)
    rw [eval_monomial, norm_mul, norm_pow, Real.norm_eq_abs, Real.norm_eq_abs, Real.norm_of_nonneg
      (Real.exp_pos _).le, one_mul, mul_assoc]
    gcongr
    have := Real.pow_div_factorial_le_exp |x| (abs_nonneg x) n
    rwa [div_le_iff₀ (by positivity), mul_comm] at this

/-- Completeness of the polynomials: if all exponentials are integrable for the measure `μ`, a function
`g ∈ L²(μ)` orthogonal to all the monomials is zero. -/
theorem ae_eq_zero_of_forall_integral_pow [IsFiniteMeasure μ]
    (h : ∀ c : ℝ, Integrable (fun x ↦ Real.exp (c * x)) μ) (hg : MemLp g 2 μ)
    (h0 : ∀ n : ℕ, ∫ x, g x * x ^ n ∂μ = 0) : g =ᵐ[μ] 0 := by
  have hgi : Integrable g μ := hg.integrable one_le_two
  have hgm : AEStronglyMeasurable (fun x ↦ (g x : ℂ)) μ :=
    Complex.continuous_ofReal.comp_aestronglyMeasurable hg.aestronglyMeasurable
  have hF : ∀ t : ℝ, ∫ x, (g x : ℂ) * Complex.exp (t * x * Complex.I) ∂μ = 0 := by
    intro t
    have hs := hasSum_integral_of_dominated_convergence (μ := μ)
      (F := fun (n : ℕ) x ↦ (g x : ℂ) * ((t * x * Complex.I) ^ n / n !))
      (f := fun x ↦ (g x : ℂ) * Complex.exp (t * x * Complex.I))
      (fun n x ↦ |g x| * ((|t| * |x|) ^ n / n !)) (fun n ↦ hgm.mul (by fun_prop))
      (fun n ↦ .of_forall fun x ↦ by simp [mul_pow])
      (.of_forall fun x ↦ (Real.summable_pow_div_factorial _).mul_left _) ?_
      (.of_forall fun x ↦ ?_)
    · have hz : ∀ n : ℕ, ∫ x, (g x : ℂ) * ((t * x * Complex.I) ^ n / n !) ∂μ = 0 := by
        intro n
        have e : ∀ x : ℝ, (g x : ℂ) * ((t * x * Complex.I) ^ n / n !) =
            ((t * Complex.I) ^ n / n !) * ((g x * x ^ n : ℝ) : ℂ) := fun x ↦ by
          push_cast; ring
        simp only [e]
        rw [integral_const_mul, integral_complex_ofReal, h0 n]
        simp
      simp only [hz] at hs
      exact hs.unique hasSum_zero
    · have e : (fun x ↦ ∑' n : ℕ, |g x| * ((|t| * |x|) ^ n / n !)) =
          fun x ↦ |g x| * Real.exp (|t| * |x|) := by
        ext x
        rw [tsum_mul_left, Real.exp_eq_exp_ℝ, NormedSpace.exp_eq_tsum_div]
      rw [e]
      exact MemLp.integrable_mul (MemLp.abs hg) (memLp_exp_abs h |t|)
    · refine HasSum.mul_left _ ?_
      rw [Complex.exp_eq_exp_ℂ]
      exact NormedSpace.expSeries_div_hasSum_exp _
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

/-- The `L²(μ)` norm `(∫ Q² dμ)^(1/2)` of a polynomial. -/
noncomputable def polyNorm (μ : Measure ℝ) (Q : ℝ[X]) : ℝ := √(∫ x, Q.eval x ^ 2 ∂μ)

/-- Entry 70, general theorem. Let `μ` be a finite measure on `ℝ` such that all the functions
`x ↦ exp (c x)` are `μ`-integrable (for instance a finite measure with bounded support). Let `P n` be
polynomials with `deg (P n) = n`, pairwise orthogonal in `L²(μ)` and nonzero in `L²(μ)`. Then the
normalized polynomials `P n / ‖P n‖` form a Hilbert basis of `L²(μ)`. -/
theorem exists_hilbertBasis [IsFiniteMeasure μ]
    (h : ∀ c : ℝ, Integrable (fun x ↦ Real.exp (c * x)) μ) (P : ℕ → ℝ[X])
    (hdeg : ∀ n, (P n).degree = n) (horth : ∀ m n, m ≠ n → ∫ x, (P m).eval x * (P n).eval x ∂μ = 0)
    (hpos : ∀ n, 0 < ∫ x, (P n).eval x ^ 2 ∂μ) :
    ∃ b : HilbertBasis ℕ ℝ (Lp ℝ 2 μ),
      ∀ n, b n =ᵐ[μ] fun x ↦ (P n).eval x / polyNorm μ (P n) := by
  have hm : ∀ n, MemLp (fun x ↦ (P n).eval x / polyNorm μ (P n)) 2 μ := fun n ↦ by
    simpa only [div_eq_inv_mul] using (memLp_eval h (P n)).const_mul (polyNorm μ (P n))⁻¹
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
        have h1 : Integrable (fun x ↦ f x * p.eval x) μ := hfm.integrable_mul (memLp_eval h p)
        have h2 : Integrable (fun x ↦ f x * q.eval x) μ := hfm.integrable_mul (memLp_eval h q)
        rw [integral_add h1 h2, hp, hq, add_zero]
      | smul c p _ hp =>
        simp only [eval_smul, smul_eq_mul, mul_left_comm _ c]
        rw [integral_const_mul, hp, mul_zero]
    have h1 := ae_eq_zero_of_forall_integral_pow h hfm fun n ↦ by simpa using hall (X ^ n)
    exact Lp.ext (h1.trans (Lp.coeFn_zero ℝ 2 μ).symm)
  refine ⟨HilbertBasis.mkOfOrthogonalEqBot hon hbot, fun n ↦ ?_⟩
  rw [HilbertBasis.coe_mkOfOrthogonalEqBot]
  exact (hm n).coeFn_toLp

/-! ### Legendre polynomials -/

/-- The `n`-th Legendre polynomial, defined by Rodrigues' formula
`P_n = 1 / (2^n n!) (d/dx)^n (x^2 - 1)^n`. -/
noncomputable def legendre (n : ℕ) : ℝ[X] :=
  C ((2 ^ n * n ! : ℝ)⁻¹) * derivative^[n] ((X ^ 2 - 1) ^ n)

theorem degree_legendre (n : ℕ) : (legendre n).degree = n := by
  have hmon : ((X ^ 2 - 1 : ℝ[X]) ^ n).Monic := by
    have : (X ^ 2 - 1 : ℝ[X]).Monic := by simpa using monic_X_pow_sub_C (1 : ℝ) two_ne_zero
    exact this.pow n
  have hnd : ((X ^ 2 - 1 : ℝ[X]) ^ n).natDegree = n + n := by
    have : (X ^ 2 - 1 : ℝ[X]).natDegree = 2 := by
      simpa using natDegree_X_pow_sub_C (n := 2) (a := (1 : ℝ))
    rw [natDegree_pow, this]; ring
  rw [legendre, degree_C_mul (by positivity)]
  refine le_antisymm ?_ (le_degree_of_ne_zero ?_)
  · refine degree_le_of_natDegree_le ((natDegree_iterate_derivative _ n).trans ?_)
    rw [hnd]; omega
  · rw [coeff_iterate_derivative, ← hnd, hmon.coeff_natDegree, hnd]
    simp [Nat.descFactorial_eq_zero_iff_lt]

/-- The measure `dx` on `[-1, 1]`. -/
noncomputable def legendreMeasure : Measure ℝ := volume.restrict (Set.Ioc (-1) 1)

instance : IsFiniteMeasure legendreMeasure := by unfold legendreMeasure; infer_instance

theorem integral_legendreMeasure (f : ℝ → ℝ) : ∫ x, f x ∂legendreMeasure = ∫ x in (-1)..1, f x := by
  rw [intervalIntegral.integral_of_le (by norm_num), legendreMeasure]

theorem integral_iterate_derivative_mul (n : ℕ) (Q : ℝ[X]) {k : ℕ} (hk : k ≤ n) :
    ∫ x in (-1 : ℝ)..1, (derivative^[n] ((X ^ 2 - 1) ^ n) : ℝ[X]).eval x * Q.eval x =
      (-1) ^ k * ∫ x in (-1 : ℝ)..1, (derivative^[n - k] ((X ^ 2 - 1) ^ n) : ℝ[X]).eval x *
        (derivative^[k] Q).eval x := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [ih (by omega)]
    have e : n - k = (n - (k + 1)) + 1 := by omega
    set u : ℝ[X] := derivative^[n - (k + 1)] ((X ^ 2 - 1) ^ n) with hu
    have h1 : derivative^[n - k] ((X ^ 2 - 1 : ℝ[X]) ^ n) = derivative u := by
      rw [e, Function.iterate_succ_apply', hu]
    have hv : ∀ y : ℝ, y ^ 2 = 1 → u.eval y = 0 := fun y hy ↦ by
      obtain ⟨w, hw⟩ := pow_sub_dvd_iterate_derivative_pow (X ^ 2 - 1 : ℝ[X]) n (n - (k + 1))
      rw [hu, hw, eval_mul, eval_pow]
      have : n - (n - (k + 1)) ≠ 0 := by omega
      simp [hy, this]
    have h2 := intervalIntegral.integral_deriv_mul_eq_sub (a := (-1 : ℝ)) (b := 1)
      (u := fun x ↦ u.eval x) (v := fun x ↦ (derivative^[k] Q).eval x)
      (fun x _ ↦ u.hasDerivAt x) (fun x _ ↦ (derivative^[k] Q).hasDerivAt x)
      (Continuous.intervalIntegrable (by fun_prop) _ _)
      (Continuous.intervalIntegrable (by fun_prop) _ _)
    rw [intervalIntegral.integral_add (Continuous.intervalIntegrable (by fun_prop) _ _)
      (Continuous.intervalIntegrable (by fun_prop) _ _), hv 1 (by norm_num), hv (-1) (by norm_num)] at h2
    rw [h1, Function.iterate_succ_apply', pow_succ]
    linear_combination (-1) ^ k * h2

theorem integral_legendre_mul (n : ℕ) (Q : ℝ[X]) (hQ : Q.natDegree < n) :
    ∫ x in (-1 : ℝ)..1, (legendre n).eval x * Q.eval x = 0 := by
  simp only [legendre, eval_mul, eval_C, mul_assoc]
  rw [intervalIntegral.integral_const_mul, integral_iterate_derivative_mul n Q le_rfl,
    iterate_derivative_eq_zero hQ]
  simp

/-- Entry 70. **The Legendre polynomials**, once normalized, form a Hilbert basis of `L²([-1, 1], dx)`. -/
theorem legendre_hilbertBasis : ∃ b : HilbertBasis ℕ ℝ (Lp ℝ 2 legendreMeasure),
    ∀ n, b n =ᵐ[legendreMeasure] fun x ↦
      (legendre n).eval x / polyNorm legendreMeasure (legendre n) := by
  have hnd : ∀ n, (legendre n).natDegree = n := fun n ↦
    natDegree_eq_of_degree_eq_some (degree_legendre n)
  refine exists_hilbertBasis (fun c ↦ ?_) legendre degree_legendre (fun m n hmn ↦ ?_) fun n ↦ ?_
  · exact (Continuous.integrableOn_Icc (by fun_prop)).mono_set Set.Ioc_subset_Icc_self
  · rw [integral_legendreMeasure]
    rcases lt_or_gt_of_ne hmn with h | h
    · simp only [mul_comm ((legendre m).eval _)]
      exact integral_legendre_mul n _ (by rwa [hnd])
    · exact integral_legendre_mul m _ (by rwa [hnd])
  · rw [integral_legendreMeasure]
    have h0 : legendre n ≠ 0 := fun h ↦ by
      have := degree_legendre n
      rw [h, degree_zero] at this
      exact WithBot.bot_ne_natCast n this
    obtain ⟨y, hy, hy0⟩ : ∃ y ∈ Set.Icc (-1 : ℝ) 1, (legendre n).eval y ≠ 0 := by
      by_contra! hall
      exact h0 (Polynomial.eq_zero_of_infinite_isRoot _
        ((Set.Icc_infinite (by norm_num : (-1 : ℝ) < 1)).mono hall))
    exact intervalIntegral.integral_pos (by norm_num) (by fun_prop) (fun _ _ ↦ sq_nonneg _)
      ⟨y, hy, by positivity⟩

/-! ### Chebyshev polynomials -/

open Polynomial.Chebyshev in
/-- Entry 70. **The Chebyshev polynomials** `T_n` of the first kind (`T_n (cos θ) = cos (n θ)`), once
normalized, form a Hilbert basis of `L²([-1, 1], dx / √(1 - x²))`. -/
theorem chebyshev_hilbertBasis : ∃ b : HilbertBasis ℕ ℝ (Lp ℝ 2 measureT),
    ∀ n : ℕ, b n =ᵐ[measureT] fun x ↦ (T ℝ n).eval x / polyNorm measureT (T ℝ n) := by
  have : IsFiniteMeasure measureT := by
    have h1 : Integrable (fun _ : ℝ ↦ (1 : ℝ)) measureT := integrable_measureT continuousOn_const
    exact (integrable_const_iff_isFiniteMeasure one_ne_zero).1 h1
  refine exists_hilbertBasis (fun c ↦ integrable_measureT (by fun_prop)) (fun n : ℕ ↦ T ℝ n)
    (fun n ↦ by simp) (fun m n hmn ↦ integral_eval_T_real_mul_eval_T_real_measureT_of_ne hmn) fun n ↦ ?_
  simp only [pow_two]
  rcases eq_or_ne n 0 with rfl | hn
  · have := integral_eval_T_real_mul_self_measureT_zero
    simp only [Nat.cast_zero]
    rw [this]; positivity
  · rw [integral_T_real_mul_self_measureT_of_ne_zero hn]; positivity

/-! ### Hermite polynomials -/

open ProbabilityTheory

/-- The `n`-th (probabilists') Hermite polynomial `He_n`, with real coefficients. -/
noncomputable def hermiteReal (n : ℕ) : ℝ[X] := (hermite n).map (Int.castRingHom ℝ)

theorem integrable_eval_gaussian (Q : ℝ[X]) : Integrable (fun x ↦ Q.eval x) (gaussianReal 0 1) :=
  (memLp_eval (fun c ↦ integrable_exp_mul_gaussianReal c) Q).integrable one_le_two

theorem hasDerivAt_gaussianPDFReal (x : ℝ) :
    HasDerivAt (gaussianPDFReal 0 1) (-x * gaussianPDFReal 0 1 x) x := by
  have h1 : HasDerivAt (fun x : ℝ ↦ -(x - 0) ^ 2 / (2 * ((1 : NNReal) : ℝ))) (-x) x := by
    have h2 : HasDerivAt (fun x : ℝ ↦ x ^ 2) (2 * x) x := by simpa using hasDerivAt_pow 2 x
    have h3 := h2.const_mul (-1 / 2 : ℝ)
    convert! h3 using 1
    · ext y; simp; ring
    · ring
  have h2 := (h1.exp).const_mul (√(2 * π * (1 : NNReal)))⁻¹
  rw [gaussianPDFReal_def]
  convert! h2 using 1
  ring

theorem integrable_gaussianPDFReal_mul (R : ℝ[X]) :
    Integrable fun x ↦ gaussianPDFReal 0 1 x * R.eval x := by
  have h1 := integrable_eval_gaussian R
  rw [gaussianReal_of_var_ne_zero _ one_ne_zero, integrable_withDensity_iff_integrable_smul'
    (measurable_gaussianPDF _ _) (.of_forall fun x ↦ gaussianPDF_lt_top)] at h1
  simpa only [toReal_gaussianPDF, smul_eq_mul] using h1

/-- Gaussian integration by parts: `∫ x Q(x) dγ = ∫ Q'(x) dγ`. -/
theorem integral_X_mul_gaussian (Q : ℝ[X]) : ∫ x, x * Q.eval x ∂gaussianReal 0 1 =
    ∫ x, (derivative Q).eval x ∂gaussianReal 0 1 := by
  have h1 : ∫ x, gaussianPDFReal 0 1 x * (derivative Q - X * Q).eval x = 0 := by
    refine integral_eq_zero_of_hasDerivAt_of_integrable
      (f := fun x ↦ gaussianPDFReal 0 1 x * Q.eval x) (fun x ↦ ?_)
      (integrable_gaussianPDFReal_mul _) (integrable_gaussianPDFReal_mul _)
    have h2 := (hasDerivAt_gaussianPDFReal x).fun_mul (Q.hasDerivAt x)
    refine h2.congr_deriv ?_
    rw [eval_sub, eval_mul, eval_X]; ring
  have h2 : ∫ x, (derivative Q - X * Q).eval x ∂gaussianReal 0 1 = 0 := by
    rw [integral_gaussianReal_eq_integral_smul one_ne_zero]
    exact h1
  simp only [eval_sub] at h2
  rw [integral_sub (integrable_eval_gaussian _) (integrable_eval_gaussian _), sub_eq_zero] at h2
  rw [h2]
  simp only [eval_mul, eval_X]

theorem integral_hermite_mul (n : ℕ) (Q : ℝ[X]) :
    ∫ x, (hermiteReal n).eval x * Q.eval x ∂gaussianReal 0 1 =
      ∫ x, (derivative^[n] Q).eval x ∂gaussianReal 0 1 := by
  induction n generalizing Q with
  | zero => simp [hermiteReal]
  | succ n ih =>
    have e : hermiteReal (n + 1) = X * hermiteReal n - derivative (hermiteReal n) := by
      simp [hermiteReal, hermite_succ, derivative_map]
    have h1 := integral_X_mul_gaussian (hermiteReal n * Q)
    have h2 : ∀ x, (hermiteReal (n + 1)).eval x * Q.eval x =
        x * (hermiteReal n * Q).eval x - (derivative (hermiteReal n) * Q).eval x := fun x ↦ by
      rw [e]; simp; ring
    have h3 : Integrable (fun x ↦ x * (hermiteReal n * Q).eval x) (gaussianReal 0 1) := by
      refine (integrable_eval_gaussian (X * (hermiteReal n * Q))).congr (.of_forall fun x ↦ ?_)
      change eval x (X * (hermiteReal n * Q)) = _
      rw [eval_mul, eval_X]
    simp only [h2]
    rw [integral_sub h3 (integrable_eval_gaussian _), h1,
      ← integral_sub (integrable_eval_gaussian _) (integrable_eval_gaussian _),
      Function.iterate_succ_apply, ← ih (derivative Q)]
    refine integral_congr_ae (.of_forall fun x ↦ ?_)
    simp

theorem natDegree_hermiteReal (n : ℕ) : (hermiteReal n).natDegree = n := by
  rw [hermiteReal, (hermite_monic n).natDegree_map, natDegree_hermite]

/-- `∫ He_n² dγ = n!` -/
theorem integral_hermite_sq (n : ℕ) :
    ∫ x, (hermiteReal n).eval x ^ 2 ∂gaussianReal 0 1 = n ! := by
  have hc : derivative^[n] (hermiteReal n) = C (n ! : ℝ) := by
    have h0 : (derivative^[n] (hermiteReal n)).natDegree = 0 := by
      have := natDegree_iterate_derivative (hermiteReal n) n
      rw [natDegree_hermiteReal] at this
      omega
    rw [eq_C_of_natDegree_eq_zero h0, coeff_iterate_derivative]
    congr 1
    have h1 : (hermiteReal n).coeff n = 1 := by
      rw [hermiteReal, coeff_map, coeff_hermite_self]; simp
    rw [zero_add, h1, Nat.descFactorial_self]; simp
  simp only [pow_two]
  rw [integral_hermite_mul, hc]
  simp

/-- Entry 70. **The Hermite polynomials** `He_n`, divided by `√(n!)`, form a Hilbert basis of `L²(γ)`,
where `γ = (2π)^(-1/2) exp (-x²/2) dx` is the standard gaussian measure. -/
theorem hermite_hilbertBasis : ∃ b : HilbertBasis ℕ ℝ (Lp ℝ 2 (gaussianReal 0 1)),
    ∀ n, b n =ᵐ[gaussianReal 0 1] fun x ↦ (hermiteReal n).eval x / √(n !) := by
  have hdeg : ∀ n, (hermiteReal n).degree = n := fun n ↦ by
    rw [hermiteReal, (hermite_monic n).degree_map, degree_hermite]
  have horth : ∀ m n, m < n →
      ∫ x, (hermiteReal m).eval x * (hermiteReal n).eval x ∂gaussianReal 0 1 = 0 := fun m n hmn ↦ by
    simp only [mul_comm ((hermiteReal m).eval _)]
    rw [integral_hermite_mul, iterate_derivative_eq_zero (by rwa [natDegree_hermiteReal])]
    simp
  have h := exists_hilbertBasis (μ := gaussianReal 0 1) (fun c ↦ integrable_exp_mul_gaussianReal c)
    hermiteReal hdeg (fun m n hmn ↦ ?_) fun n ↦ by rw [integral_hermite_sq]; positivity
  · simpa only [polyNorm, integral_hermite_sq] using h
  · rcases lt_or_gt_of_ne hmn with h | h
    · exact horth m n h
    · simp only [mul_comm ((hermiteReal m).eval _)]
      exact horth n m h

end Undergrad.OrthogonalPolynomials
