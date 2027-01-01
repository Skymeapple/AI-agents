import Mathlib

/-!
# Complements to Mathlib (entries 49, 58, 93, 95)
-/

open Filter Topology Set Asymptotics MeasureTheory

namespace Undergrad.TaylorYoung

open scoped Nat

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- Entry 49. **Taylor-Young formula**, under the weakest hypothesis: `f` is `n + 1` times differentiable at
`x₀` only, that is `f, f', ..., f⁽ⁿ⁻¹⁾` are differentiable near `x₀` and `f⁽ⁿ⁾` is differentiable at `x₀`.
Then `f x = ∑_{k ≤ n + 1} f⁽ᵏ⁾(x₀) / k! (x - x₀)ᵏ + o((x - x₀)ⁿ⁺¹)` as `x → x₀`. -/
theorem taylor_isLittleO_of_differentiableAt {f : ℝ → E} {x₀ : ℝ} {n : ℕ}
    (h : ∀ k < n, ∀ᶠ y in 𝓝 x₀, DifferentiableAt ℝ (iteratedDeriv k f) y)
    (hn : DifferentiableAt ℝ (iteratedDeriv n f) x₀) :
    (fun x ↦ f x - ∑ k ∈ Finset.range (n + 2), ((k ! : ℝ)⁻¹ * (x - x₀) ^ k) • iteratedDeriv k f x₀)
      =o[𝓝 x₀] fun x ↦ (x - x₀) ^ (n + 1) := by
  induction n generalizing f with
  | zero =>
    rw [iteratedDeriv_zero] at hn
    have h1 := hasDerivAt_iff_isLittleO.1 hn.hasDerivAt
    simp only [zero_add, pow_one]
    refine h1.congr_left fun x ↦ ?_
    simp [Finset.sum_range_succ, iteratedDeriv_one, sub_sub]
  | succ n ih =>
    have hsucc : ∀ k, iteratedDeriv k (deriv f) = iteratedDeriv (k + 1) f := fun k ↦
      iteratedDeriv_succ'.symm
    have h1 := ih (f := deriv f) (fun k hk ↦ by rw [hsucc]; exact h (k + 1) (by omega))
      (by rw [hsucc]; exact hn)
    have hf := h 0 (by omega)
    rw [iteratedDeriv_zero] at hf
    set T : ℝ → E := fun x ↦ ∑ k ∈ Finset.range (n + 1 + 2),
      ((k ! : ℝ)⁻¹ * (x - x₀) ^ k) • iteratedDeriv k f x₀
    set T' : ℝ → E := fun x ↦ ∑ k ∈ Finset.range (n + 2),
      ((k ! : ℝ)⁻¹ * (x - x₀) ^ k) • iteratedDeriv k (deriv f) x₀
    have hT : ∀ x, HasDerivAt T (T' x) x := fun x ↦ by
      have h2 : ∀ k ∈ Finset.range (n + 1 + 2), HasDerivAt
          (fun x ↦ ((k ! : ℝ)⁻¹ * (x - x₀) ^ k) • iteratedDeriv k f x₀)
          (((k ! : ℝ)⁻¹ * (k * (x - x₀) ^ (k - 1))) • iteratedDeriv k f x₀) x := fun k _ ↦ by
        have h3 : HasDerivAt (fun x ↦ (x - x₀) ^ k) (k * (x - x₀) ^ (k - 1)) x := by
          simpa using ((hasDerivAt_id x).sub_const x₀).fun_pow k
        exact (h3.const_mul _).smul_const _
      refine (HasDerivAt.fun_sum h2).congr_deriv ?_
      rw [Finset.sum_range_succ']
      simp only [Nat.cast_zero, zero_mul, mul_zero, zero_smul, add_zero]
      refine Finset.sum_congr rfl fun k _ ↦ ?_
      rw [hsucc, Nat.factorial_succ]
      congr 1
      push_cast
      field_simp
    rw [isLittleO_iff] at h1 ⊢
    intro c hc
    obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff_ball.1 ((h1 hc).and hf)
    filter_upwards [Metric.ball_mem_nhds x₀ hδ] with x hx
    have hR : ∀ y ∈ uIcc x₀ x, HasDerivWithinAt (fun x ↦ f x - T x) (deriv f y - T' y)
        (uIcc x₀ x) y ∧ ‖deriv f y - T' y‖ ≤ c * |x - x₀| ^ (n + 1) := fun y hy ↦ by
      have hyx : |y - x₀| ≤ |x - x₀| := abs_sub_left_of_mem_uIcc hy
      have hyb : y ∈ Metric.ball x₀ δ := by
        rw [Metric.mem_ball, Real.dist_eq] at hx ⊢; exact hyx.trans_lt hx
      obtain ⟨h3, h4⟩ := hball y hyb
      refine ⟨(h4.hasDerivAt.sub (hT y)).hasDerivWithinAt, h3.trans ?_⟩
      rw [norm_pow, Real.norm_eq_abs]
      gcongr
    have h5 := (convex_uIcc x₀ x).norm_image_sub_le_of_norm_hasDerivWithin_le
      (fun y hy ↦ (hR y hy).1) (fun y hy ↦ (hR y hy).2) left_mem_uIcc right_mem_uIcc
    have h6 : f x₀ - T x₀ = 0 := by
      simp only [T]
      rw [Finset.sum_range_succ']
      simp
    simp only [h6, sub_zero] at h5
    rw [norm_pow, Real.norm_eq_abs] at *
    rw [pow_succ |x - x₀| (n + 1), ← mul_assoc]
    exact h5

end Undergrad.TaylorYoung

namespace Undergrad.CauchyRiemann

open Complex

/-- Entry 58. **Cauchy-Riemann conditions** in coordinates. Write `f (x + iy) = u(x, y) + i v(x, y)`. Then `f`
is complex-differentiable at `z` if and only if it is real-differentiable at `z` and
`∂u/∂x = ∂v/∂y`, `∂u/∂y = -∂v/∂x` at `z`. -/
theorem differentiableAt_iff {f : ℂ → ℂ} {z : ℂ} :
    DifferentiableAt ℂ f z ↔ DifferentiableAt ℝ f z ∧
      deriv (fun x : ℝ ↦ (f ⟨x, z.im⟩).re) z.re = deriv (fun y : ℝ ↦ (f ⟨z.re, y⟩).im) z.im ∧
      deriv (fun y : ℝ ↦ (f ⟨z.re, y⟩).re) z.im = -deriv (fun x : ℝ ↦ (f ⟨x, z.im⟩).im) z.re := by
  rw [differentiableAt_complex_iff_differentiableAt_real]
  refine and_congr_right fun hf ↦ ?_
  have hx : HasDerivAt (fun x : ℝ ↦ (⟨x, z.im⟩ : ℂ)) 1 z.re := by
    simp only [mk_eq_add_mul_I]
    exact (ofRealCLM.hasDerivAt (x := z.re)).add_const _
  have hy : HasDerivAt (fun y : ℝ ↦ (⟨z.re, y⟩ : ℂ)) I z.im := by
    simp only [mk_eq_add_mul_I]
    simpa using ((ofRealCLM.hasDerivAt (x := z.im)).mul_const I).const_add (z.re : ℂ)
  have h1 := HasFDerivAt.comp_hasDerivAt (l := f) z.re (show HasFDerivAt f _ ⟨z.re, z.im⟩ from
    hf.hasFDerivAt) hx
  have h2 := HasFDerivAt.comp_hasDerivAt (l := f) z.im (show HasFDerivAt f _ ⟨z.re, z.im⟩ from
    hf.hasFDerivAt) hy
  have e1 := (reCLM.hasFDerivAt.comp_hasDerivAt z.re h1).deriv
  have e2 := (imCLM.hasFDerivAt.comp_hasDerivAt z.re h1).deriv
  have e3 := (reCLM.hasFDerivAt.comp_hasDerivAt z.im h2).deriv
  have e4 := (imCLM.hasFDerivAt.comp_hasDerivAt z.im h2).deriv
  change deriv (fun x : ℝ ↦ (f ⟨x, z.im⟩).re) z.re = (fderiv ℝ f z 1).re at e1
  change deriv (fun x : ℝ ↦ (f ⟨x, z.im⟩).im) z.re = (fderiv ℝ f z 1).im at e2
  change deriv (fun y : ℝ ↦ (f ⟨z.re, y⟩).re) z.im = (fderiv ℝ f z I).re at e3
  change deriv (fun y : ℝ ↦ (f ⟨z.re, y⟩).im) z.im = (fderiv ℝ f z I).im at e4
  rw [e1, e2, e3, e4, Complex.ext_iff]
  simp only [smul_eq_mul, mul_re, mul_im, I_re, I_im, zero_mul, one_mul, zero_sub, zero_add]
  exact ⟨fun ⟨h1, h2⟩ ↦ ⟨h2.symm, h1⟩, fun ⟨h1, h2⟩ ↦ ⟨h2, h1.symm⟩⟩

end Undergrad.CauchyRiemann

namespace Undergrad.LineIntegral

open scoped unitInterval

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup F]
  [NormedSpace ℝ F] {a b : E}

/-- Entry 93. Let `f` be of class `C^1` on an open set `U`. The integral of the exact form `df` along a `C^1`
path in `U` from `a` to `b` is `f b - f a`. -/
theorem curveIntegral_fderiv {f : E → ℝ} {U : Set E} (hU : IsOpen U) (hf : ContDiffOn ℝ 1 f U)
    (γ : Path a b) (hγ : ContDiffOn ℝ 1 γ.extend I) (hγU : ∀ t, γ t ∈ U) :
    ∫ᶜ x in γ, fderiv ℝ f x = f b - f a := by
  rw [curveIntegral_def]
  have hmem : ∀ t, γ.extend t ∈ U := fun t ↦ by
    obtain ⟨s, hs⟩ := γ.extend_range ▸ mem_range_self (f := γ.extend) t
    exact hs ▸ hγU s
  have hi : IntervalIntegrable (curveIntegralFun (fderiv ℝ f) γ) volume 0 1 :=
    (hf.continuousOn_fderiv_of_isOpen hU le_rfl).curveIntegrable_of_contDiffOn hγ hγU
  have := intervalIntegral.integral_eq_sub_of_hasDeriv_right_of_le (f := f ∘ γ.extend) zero_le_one
    (hf.continuousOn.comp γ.continuous_extend.continuousOn fun t _ ↦ hmem t)
    (f' := curveIntegralFun (fderiv ℝ f) γ) ?_ hi
  · simpa using this
  · intro x hx
    have h1 := (hγ.differentiableOn one_ne_zero x ⟨hx.1.le, hx.2.le⟩).hasDerivWithinAt
    have h2 := ((hf.differentiableOn one_ne_zero).differentiableAt
      (hU.mem_nhds (hmem x))).hasFDerivAt.comp_hasDerivWithinAt x h1
    exact (h2.hasDerivAt (Icc_mem_nhds hx.1 hx.2)).hasDerivWithinAt

/-- Entry 93. Invariance under reparametrization. Let `γ` be a `C^1` path, `φ : [0, 1] → [0, 1]` a `C^1`
function with `φ 0 = 0` and `φ 1 = 1`, and `η = γ ∘ φ`. Then a continuous 1-form `ω` has the same integral
along `γ` and along `η`. -/
theorem curveIntegral_reparam {ω : E → E →L[ℝ] F} {γ η : Path a b} {φ : ℝ → ℝ}
    (hω : ContinuousOn ω (range γ)) (hγ : ContDiffOn ℝ 1 γ.extend I) (hφ : ContDiffOn ℝ 1 φ I)
    (h0 : φ 0 = 0) (h1 : φ 1 = 1) (hm : MapsTo φ I I) (hη : EqOn η.extend (γ.extend ∘ φ) I) :
    ∫ᶜ x in η, ω x = ∫ᶜ x in γ, ω x := by
  rw [curveIntegral_def, curveIntegral_def]
  have huI : uIcc (0 : ℝ) 1 = I := uIcc_of_le zero_le_one
  have hg : ContinuousOn (curveIntegralFun ω γ) I := by
    simp only [funext (curveIntegralFun_def ω γ)]
    refine ContinuousOn.clm_apply (hω.comp γ.continuous_extend.continuousOn fun t _ ↦ ?_)
      (hγ.continuousOn_derivWithin uniqueDiffOn_Icc_zero_one le_rfl)
    rw [← γ.extend_range]; exact mem_range_self t
  have key := intervalIntegral.integral_deriv_smul_comp'' (a := (0 : ℝ)) (b := 1) (f := φ)
    (f' := derivWithin φ I) (g := curveIntegralFun ω γ) (by rw [huI]; exact hφ.continuousOn)
    (fun x hx ↦ by
      rw [min_eq_left zero_le_one, max_eq_right zero_le_one] at hx
      exact ((hφ.differentiableOn one_ne_zero x ⟨hx.1.le, hx.2.le⟩).hasDerivWithinAt.hasDerivAt
        (Icc_mem_nhds hx.1 hx.2)).hasDerivWithinAt)
    (by rw [huI]; exact hφ.continuousOn_derivWithin uniqueDiffOn_Icc_zero_one le_rfl)
    (by rw [huI]; exact hg.mono hm.image_subset)
  rw [h0, h1] at key
  rw [← key]
  refine intervalIntegral.integral_congr fun t ht ↦ ?_
  rw [huI] at ht
  have h2 := (hγ.differentiableOn one_ne_zero (φ t) (hm ht)).hasDerivWithinAt
  have h3 := (hφ.differentiableOn one_ne_zero t ht).hasDerivWithinAt
  have h4 := (h2.scomp t h3 hm).derivWithin (uniqueDiffOn_Icc_zero_one t ht)
  simp only [curveIntegralFun_def, Function.comp]
  rw [derivWithin_congr hη (hη ht), h4, hη ht, map_smul]
  rfl

end Undergrad.LineIntegral

namespace Undergrad.Lagrange

/-- Entry 95. **Lagrange multipliers**, regular case. Let `x₀` be a local extremum of `φ` on the set
`{x | f_i x = f_i x₀ for all i}`, where `φ` and the finitely many constraints `f_i` are strictly
differentiable at `x₀` (for instance `C^1` near `x₀`). If the differentials `df_i(x₀)` are linearly
independent, then `dφ(x₀) = ∑ i, Λ_i df_i(x₀)` for some real numbers `Λ_i`. -/
theorem exists_multipliers {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]
    {φ : E → ℝ} {x₀ : E} {φ' : StrongDual ℝ E} {ι : Type*} [Fintype ι] {f : ι → E → ℝ}
    {f' : ι → StrongDual ℝ E} (h : IsLocalExtrOn φ {x | ∀ i, f i x = f i x₀} x₀)
    (hf : ∀ i, HasStrictFDerivAt (f i) (f' i) x₀) (hφ : HasStrictFDerivAt φ φ' x₀)
    (hl : LinearIndependent ℝ f') : ∃ Λ : ι → ℝ, φ' = ∑ i, Λ i • f' i := by
  obtain ⟨Λ, c, h0, h1⟩ := h.exists_multipliers_of_hasStrictFDerivAt hf hφ
  have hc : c ≠ 0 := by
    rintro rfl
    have := Fintype.linearIndependent_iff.1 hl Λ (by simpa using h1)
    exact h0 (by ext i <;> simp [this])
  refine ⟨fun i ↦ -(c⁻¹ * Λ i), ?_⟩
  have : φ' = c⁻¹ • (c • φ') := by rw [smul_smul, inv_mul_cancel₀ hc, one_smul]
  rw [this, eq_neg_of_add_eq_zero_right h1, smul_neg, Finset.smul_sum, ← Finset.sum_neg_distrib]
  exact Finset.sum_congr rfl fun i _ ↦ by rw [smul_smul]; exact (neg_smul _ _).symm

end Undergrad.Lagrange
