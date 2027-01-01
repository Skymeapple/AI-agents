import Thousand.Complex3L2

/-!
# The Balian-Low theorem

If the Gabor system `e^{2πimbx} g(x - na)`, `m, n ∈ ℤ`, `ab = 1`, is an orthonormal basis of `L²(ℝ)`, then `x g(x)` and `ξ ĝ(ξ)` are
not both in `L²`.

The proof is the one of Battle. If both functions are in `L²`, let `X = x g` and let `D` be the derivative of `g`. Expanding in the
orthonormal basis one finds `⟪X, D⟫ = -⟪D, X⟫`, while the commutation relation of position and derivative gives
`⟪X, D⟫ + ⟪D, X⟫ = -‖g‖²`. The derivative is used only as the weak limit of the difference quotients.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology FourierTransform
open scoped ENNReal Real InnerProductSpace

namespace Thousand.BalianLow

open Thousand.L2Line

/-! ### Relations between translations and modulations -/

theorem ch_add (b x y : ℝ) : ch b (x + y) = ch b x * ch b y := by
  rw [ch, ch, ch, ← Complex.exp_add]; congr 1; push_cast; ring

theorem ch_add_left (b c x : ℝ) : ch (b + c) x = ch b x * ch c x := by
  rw [ch, ch, ch, ← Complex.exp_add]; congr 1; push_cast; ring

theorem ch_zero (x : ℝ) : ch 0 x = 1 := by simp [ch]

theorem ch_zero_right (b : ℝ) : ch b 0 = 1 := by simp [ch]

theorem conj_ch (b x : ℝ) : starRingEnd ℂ (ch b x) = ch (-b) x := by
  rw [ch, ch, ← Complex.exp_conj]; congr 1; simp [Complex.conj_ofNat]

theorem shift_ae {u v : ℝ → ℂ} (h : u =ᵐ[volume] v) (s : ℝ) : (fun x => u (x + s)) =ᵐ[volume] fun x => v (x + s) :=
  (measurePreserving_add_right volume s).quasiMeasurePreserving.ae_eq_comp h

theorem tr_tr (s t : ℝ) (f : H) : tr s (tr t f) = tr (s + t) f := by
  refine Lp.ext ?_
  filter_upwards [tr_ae s (tr t f), shift_ae (tr_ae t f) s, tr_ae (s + t) f] with x a b c
  rw [a, b, c, add_assoc]

theorem tr_zero (f : H) : tr 0 f = f := by
  refine Lp.ext ?_
  filter_upwards [tr_ae 0 f] with x a
  rw [a, add_zero]

theorem mo_mo (b c : ℝ) (f : H) : mo b (mo c f) = mo (b + c) f := by
  refine Lp.ext ?_
  filter_upwards [mo_ae b (mo c f), mo_ae c f, mo_ae (b + c) f] with x a b c
  rw [a, b, c, ch_add_left, mul_assoc]

theorem mo_zero (f : H) : mo 0 f = f := by
  refine Lp.ext ?_
  filter_upwards [mo_ae 0 f] with x a
  rw [a, ch_zero, one_mul]

theorem tr_mo (s b : ℝ) (f : H) : tr s (mo b f) = ch b s • mo b (tr s f) := by
  refine Lp.ext ?_
  filter_upwards [tr_ae s (mo b f), shift_ae (mo_ae b f) s, Lp.coeFn_smul (ch b s) (mo b (tr s f)), mo_ae b (tr s f), tr_ae s f]
    with x a b c d e
  rw [a, b, c, Pi.smul_apply, d, e, ch_add, smul_eq_mul]; ring

theorem inner_tr (s : ℝ) (f g : H) : ⟪tr s f, g⟫_ℂ = ⟪f, tr (-s) g⟫_ℂ := by
  rw [← (tr s).inner_map_map f, tr_tr, add_neg_cancel, tr_zero]

theorem inner_mo (b : ℝ) (f g : H) : ⟪mo b f, g⟫_ℂ = ⟪f, mo (-b) g⟫_ℂ := by
  rw [← (mo b).inner_map_map f, mo_mo, add_neg_cancel, mo_zero]

/-! ### The Gabor system -/

/-- The function `e^{2πimbx} g(x - na)`. -/
noncomputable def gabor (a b : ℝ) (g : H) (p : ℤ × ℤ) : H := mo (p.1 * b) (tr (-(p.2 * a)) g)

theorem gabor_ae (a b : ℝ) (g : H) (p : ℤ × ℤ) :
    gabor a b g p =ᵐ[volume] fun x => Complex.exp (2 * π * (p.1 * b) * x * Complex.I) * g (x - p.2 * a) := by
  filter_upwards [mo_ae (p.1 * b) (tr (-(p.2 * a)) g), tr_ae (-(p.2 * a)) g] with x h1 h2
  rw [gabor, h1, h2, ch, sub_eq_add_neg]; push_cast; rfl

theorem gabor_zero (a b : ℝ) (g : H) : gabor a b g 0 = g := by
  simp [gabor, mo_zero, tr_zero]

theorem ch_int {a b : ℝ} (hab : a * b = 1) (p : ℤ × ℤ) : ch (p.1 * b) (p.2 * a) = 1 := by
  rw [ch, Complex.exp_eq_one_iff]
  refine ⟨p.1 * p.2, ?_⟩
  have : (a : ℂ) * b = 1 := by exact_mod_cast hab
  push_cast
  linear_combination (2 * π * p.1 * p.2 * Complex.I) * this

/-- `⟪g_{mn}, g(· + h)⟫` in terms of the function with the opposite indices. -/
theorem inner_gabor_tr {a b : ℝ} (hab : a * b = 1) (g : H) (p : ℤ × ℤ) (h : ℝ) :
    ⟪gabor a b g p, tr h g⟫_ℂ = ch (p.1 * b) h * ⟪tr (-h) g, gabor a b g (-p)⟫_ℂ := by
  have h1 : gabor a b g (-p) = mo (-(p.1 * b)) (tr (p.2 * a) g) := by
    rw [gabor]; congr 2 <;> simp
  rw [h1, gabor, inner_mo, inner_tr, neg_neg, tr_mo, tr_tr, inner_tr, neg_neg, tr_mo, tr_tr, inner_smul_right, inner_smul_right,
    add_comm h, ← mul_assoc, ← conj_ch, ← conj_ch, ch_int hab, map_one, one_mul, Complex.mul_conj', norm_ch]
  simp

/-! ### Position -/

/-- The commutation of the position with translations and modulations. -/
theorem inner_position {g X : H} (hX : X =ᵐ[volume] fun x => (x : ℂ) * g x) (c s : ℝ) :
    ⟪tr (-s) g, mo c X⟫_ℂ = ch c s * (⟪X, mo c (tr s g)⟫_ℂ + s * ⟪g, mo c (tr s g)⟫_ℂ) := by
  set G := mo c (tr s g) with hG
  have hGe : G =ᵐ[volume] fun x => ch c x * g (x + s) := by
    filter_upwards [mo_ae c (tr s g), tr_ae s g] with x a b
    rw [a, b]
  have i1 : Integrable fun x => starRingEnd ℂ (X x) * G x := by
    simpa only [RCLike.inner_apply, mul_comm] using L2.integrable_inner (𝕜 := ℂ) X G
  have i2 : Integrable fun x => starRingEnd ℂ (g x) * G x := by
    simpa only [RCLike.inner_apply, mul_comm] using L2.integrable_inner (𝕜 := ℂ) g G
  have e1 : ⟪tr (-s) g, mo c X⟫_ℂ = ∫ x, starRingEnd ℂ (g (x + -s)) * (ch c x * (x * g x)) := by
    refine inner_ae (tr_ae (-s) g) ?_
    filter_upwards [mo_ae c X, hX] with x a b
    rw [a, b]
  rw [e1, ← integral_add_right_eq_self _ s, inner_eq, inner_eq, ← integral_const_mul (s : ℂ), ← integral_add i1 (i2.const_mul _),
    ← integral_const_mul]
  refine integral_congr_ae ?_
  filter_upwards [hX, hGe] with x a b
  rw [a, b, add_neg_cancel_right, ch_add, map_mul, Complex.conj_ofReal]; push_cast; ring

/-! ### The derivative as a weak limit -/

/-- The difference quotient. -/
noncomputable def dq (g : H) (h : ℝ) : H := ((h : ℂ)⁻¹) • (tr h g - g)

theorem norm_ch_sub_one_le (h x : ℝ) : ‖ch h x - 1‖ ≤ 2 * π * (|h| * |x|) := by
  have h1 := Real.norm_exp_I_mul_ofReal_sub_one_le (x := 2 * π * h * x)
  have h2 : ch h x = Complex.exp (Complex.I * ((2 * π * h * x : ℝ) : ℂ)) := by rw [ch]; congr 1; push_cast; ring
  rw [h2]
  refine h1.trans (le_of_eq ?_)
  rw [Real.norm_eq_abs, abs_mul, abs_mul, abs_of_pos Real.two_pi_pos]; ring

theorem tendsto_ch (x : ℝ) : Tendsto (fun h : ℝ => (h : ℂ)⁻¹ * (ch h x - 1)) (𝓝[≠] 0) (𝓝 (2 * π * x * Complex.I)) := by
  have h1 : HasDerivAt (fun h : ℝ => ch h x) (2 * π * x * Complex.I) 0 := by
    have h2 : HasDerivAt (fun h : ℝ => (2 * π * h * x * Complex.I : ℂ)) (2 * π * x * Complex.I) 0 := by
      have h3 := ((((hasDerivAt_id (0 : ℝ)).ofReal_comp).const_mul (2 * π : ℂ)).mul_const (x : ℂ)).mul_const Complex.I
      refine h3.congr_deriv ?_
      push_cast; ring
    refine h2.cexp.congr_deriv ?_
    simp
  have h3 := hasDerivAt_iff_tendsto_slope.1 h1
  refine h3.congr fun h => ?_
  rw [slope_def_module, ch_zero, sub_zero, Complex.real_smul]; push_cast; rfl

/-- If `ξ ĝ(ξ)` is in `L²`, then the difference quotients of `g` converge weakly. -/
theorem exists_deriv {g P : H} (hP : P =ᵐ[volume] fun x => (x : ℂ) * (𝓕 g : H) x) :
    ∃ D : H, ∀ k : H, Tendsto (fun h => ⟪k, dq g h⟫_ℂ) (𝓝[≠] 0) (𝓝 ⟪k, D⟫_ℂ) := by
  refine ⟨𝓕⁻ ((2 * π * Complex.I : ℂ) • P), fun k => ?_⟩
  have e1 (h : ℝ) : ⟪k, dq g h⟫_ℂ = ∫ x, starRingEnd ℂ ((𝓕 k : H) x) * ((h : ℂ)⁻¹ * (ch h x - 1) * (𝓕 g : H) x) := by
    have h1 : 𝓕 (dq g h) = ((h : ℂ)⁻¹) • (mo h (𝓕 g) - 𝓕 g) := by
      rw [← fourier_tr]
      change Lp.fourierTransformₗᵢ ℝ ℂ (dq g h) = _
      rw [dq, map_smul, map_sub]; rfl
    rw [← Lp.inner_fourier_eq, h1]
    refine inner_ae (EventuallyEq.refl _ _) ?_
    filter_upwards [Lp.coeFn_smul ((h : ℂ)⁻¹) (mo h (𝓕 g) - 𝓕 g), Lp.coeFn_sub (mo h (𝓕 g)) (𝓕 g), mo_ae h (𝓕 g)] with x a b c
    rw [a, Pi.smul_apply, b, Pi.sub_apply, c, smul_eq_mul]; ring
  have e2 : ⟪k, 𝓕⁻ ((2 * π * Complex.I : ℂ) • P)⟫_ℂ =
      ∫ x, starRingEnd ℂ ((𝓕 k : H) x) * (2 * π * x * Complex.I * (𝓕 g : H) x) := by
    rw [← Lp.inner_fourier_eq, FourierTransform.fourier_fourierInv_eq]
    refine inner_ae (EventuallyEq.refl _ _) ?_
    filter_upwards [Lp.coeFn_smul (2 * π * Complex.I : ℂ) P, hP] with x a b
    rw [a, Pi.smul_apply, b, smul_eq_mul]; ring
  simp only [e1, e2]
  have hi : Integrable fun x => 2 * π * (‖(𝓕 k : H) x‖ * ‖P x‖) := by
    have := (L2.integrable_inner (𝕜 := ℂ) (𝓕 k : H) P).norm.const_mul (2 * π)
    refine this.congr (.of_forall fun x => ?_)
    simp only [RCLike.inner_apply, norm_mul, RCLike.norm_conj]; ring
  have hk : AEStronglyMeasurable (fun x => starRingEnd ℂ ((𝓕 k : H) x)) volume :=
    Complex.continuous_conj.comp_aestronglyMeasurable (Lp.aestronglyMeasurable _)
  refine tendsto_integral_filter_of_dominated_convergence _ (.of_forall fun h => ?_) (.of_forall fun h => ?_) hi
    (.of_forall fun x => ((tendsto_ch x).mul_const _).const_mul _)
  · have hm : Continuous fun x => (h : ℂ)⁻¹ * (ch h x - 1) := by fun_prop
    exact hk.mul (hm.aestronglyMeasurable.mul (Lp.aestronglyMeasurable _))
  · filter_upwards [hP] with x hx
    rw [norm_mul, RCLike.norm_conj, norm_mul, norm_mul, norm_inv, hx, norm_mul, Complex.norm_real, Complex.norm_real,
      Real.norm_eq_abs, Real.norm_eq_abs]
    have h1 : |h|⁻¹ * ‖ch h x - 1‖ ≤ 2 * π * |x| := by
      by_cases hh : h = 0
      · rw [hh, abs_zero, inv_zero, zero_mul]; positivity
      · calc _ ≤ |h|⁻¹ * (2 * π * (|h| * |x|)) := by gcongr; exact norm_ch_sub_one_le h x
          _ = _ := by have := abs_pos.2 hh; field_simp
    calc _ ≤ ‖(𝓕 k : H) x‖ * (2 * π * |x| * ‖(𝓕 g : H) x‖) := by gcongr
      _ = _ := by ring

theorem tendsto_neg_ne : Tendsto (fun h : ℝ => -h) (𝓝[≠] 0) (𝓝[≠] 0) := by
  refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
  · have := (continuous_neg (G := ℝ)).tendsto 0
    rw [neg_zero] at this
    exact this.mono_left nhdsWithin_le_nhds
  · filter_upwards [self_mem_nhdsWithin] with h hh
    simpa using hh

/-- Q3527008, **Balian-Low theorem**: let `a, b > 0` with `ab = 1` and let `g ∈ L²(ℝ)` be such that the Gabor system
`e^{2πimbx} g(x - na)`, `m, n ∈ ℤ`, is an orthonormal basis of `L²(ℝ)`. Then `∫ x² |g(x)|² dx = ∞` or `∫ ξ² |ĝ(ξ)|² dξ = ∞`. -/
theorem balian_low {a b : ℝ} (hab : a * b = 1) {g : H} (ho : Orthonormal ℂ (gabor a b g))
    (hc : (Submodule.span ℂ (range (gabor a b g))).topologicalClosure = ⊤) :
    (∫⁻ x : ℝ, ENNReal.ofReal (x ^ 2 * ‖g x‖ ^ 2) = ∞) ∨ ∫⁻ x : ℝ, ENNReal.ofReal (x ^ 2 * ‖(𝓕 g : H) x‖ ^ 2) = ∞ := by
  by_contra hcon
  rw [not_or] at hcon
  have hmem (f : H) (hf : ∫⁻ x : ℝ, ENNReal.ofReal (x ^ 2 * ‖f x‖ ^ 2) ≠ ∞) : MemLp (fun x : ℝ => (x : ℂ) * f x) 2 volume := by
    have hm : AEStronglyMeasurable (fun x : ℝ => (x : ℂ) * f x) volume :=
      Complex.continuous_ofReal.aestronglyMeasurable.mul (Lp.aestronglyMeasurable f)
    refine (memLp_two_iff_integrable_sq_norm hm).2 ⟨hm.norm.pow 2, ?_⟩
    rw [hasFiniteIntegral_iff_ofReal (.of_forall fun x => by positivity)]
    refine lt_of_le_of_lt (le_of_eq ?_) (lt_top_iff_ne_top.2 hf)
    congr 1; ext x
    rw [norm_mul, mul_pow, Complex.norm_real, Real.norm_eq_abs, sq_abs]
  let X : H := (hmem g hcon.1).toLp
  let P : H := (hmem (𝓕 g) hcon.2).toLp
  have hX : X =ᵐ[volume] fun x => (x : ℂ) * g x := MemLp.coeFn_toLp (hmem g hcon.1)
  have hP : P =ᵐ[volume] fun x => (x : ℂ) * (𝓕 g : H) x := MemLp.coeFn_toLp (hmem (𝓕 g) hcon.2)
  obtain ⟨D, hD⟩ := exists_deriv hP
  have hD' (k : H) : Tendsto (fun h => ⟪dq g (-h), k⟫_ℂ) (𝓝[≠] 0) (𝓝 ⟪D, k⟫_ℂ) := by
    have h1 := (Complex.continuous_conj.tendsto _).comp ((hD k).comp tendsto_neg_ne)
    rw [inner_conj_symm] at h1
    exact h1.congr fun h => by simp [inner_conj_symm]
  have hg0 (p : ℤ × ℤ) (hp : p ≠ 0) : ⟪g, gabor a b g p⟫_ℂ = 0 := by
    have : ⟪gabor a b g 0, gabor a b g p⟫_ℂ = 0 := ho.2 hp.symm
    rwa [gabor_zero] at this
  -- the coefficients of `D`
  have c1 (p : ℤ × ℤ) : ⟪gabor a b g p, D⟫_ℂ = -⟪D, gabor a b g (-p)⟫_ℂ := by
    refine tendsto_nhds_unique (hD (gabor a b g p)) ?_
    have h1 : Tendsto (fun h : ℝ => ch (p.1 * b) h) (𝓝[≠] 0) (𝓝 1) := by
      have := (continuous_ch (p.1 * b)).tendsto 0
      rw [ch_zero_right] at this
      exact this.mono_left nhdsWithin_le_nhds
    have h2 := (h1.mul (hD' (gabor a b g (-p)))).neg
    rw [one_mul] at h2
    refine h2.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with h hh
    have hh' : (h : ℂ) ≠ 0 := by exact_mod_cast hh
    have h3 := inner_gabor_tr hab g p 0
    rw [tr_zero, neg_zero, tr_zero, ch_zero_right, one_mul] at h3
    have h4 : (ch (p.1 * b) h - 1) * ⟪g, gabor a b g (-p)⟫_ℂ = 0 := by
      by_cases hp : p = 0
      · subst hp; simp [ch_zero]
      · rw [hg0 (-p) (neg_ne_zero.2 hp), mul_zero]
    rw [dq, dq, inner_smul_left, inner_smul_right, inner_sub_left, inner_sub_right, inner_gabor_tr hab, h3, map_inv₀,
      Complex.conj_ofReal, Complex.ofReal_neg, inv_neg]
    linear_combination (h : ℂ)⁻¹ * (-h4)
  -- the coefficients of `X`
  have c2 (p : ℤ × ℤ) : ⟪X, gabor a b g p⟫_ℂ = ⟪gabor a b g (-p), X⟫_ℂ := by
    have h1 := inner_position hX (p.1 * b) (-(p.2 * a))
    have h2 : gabor a b g (-p) = mo (-(p.1 * b)) (tr (p.2 * a) g) := by
      rw [gabor]; congr 2 <;> simp
    have h3 : ch (p.1 * b) (-(p.2 * a)) = 1 := by
      have h4 : ch (p.1 * b) (p.2 * a + -(p.2 * a)) = _ := ch_add _ _ _
      rw [add_neg_cancel, ch_zero_right, ch_int hab, one_mul] at h4
      exact h4.symm
    rw [h2, inner_mo, neg_neg]
    rw [neg_neg, h3, one_mul] at h1
    rw [h1]
    change _ = ⟪X, gabor a b g p⟫_ℂ + _ * ⟪g, gabor a b g p⟫_ℂ
    by_cases hp : p = 0
    · subst hp; simp
    · rw [hg0 p hp, mul_zero, add_zero]
  let B : HilbertBasis (ℤ × ℤ) ℂ H := HilbertBasis.mk ho hc.ge
  have hB (p : ℤ × ℤ) : B p = gabor a b g p := congrFun (HilbertBasis.coe_mk ho hc.ge) p
  have s1 : ⟪X, D⟫_ℂ = -⟪D, X⟫_ℂ := by
    rw [← B.tsum_inner_mul_inner X D, ← B.tsum_inner_mul_inner D X, ← tsum_neg, ← (Equiv.neg (ℤ × ℤ)).tsum_eq]
    refine tsum_congr fun p => ?_
    rw [Equiv.neg_apply, hB, hB, c1, c2, neg_neg]; ring
  -- the commutation relation
  have s2 : -⟪D, X⟫_ℂ - ⟪X, D⟫_ℂ = ⟪g, g⟫_ℂ := by
    have l1 := (hD' X).neg.sub (hD X)
    have l2 : Tendsto (fun h : ℝ => ⟪g, g⟫_ℂ + (h : ℂ) * ⟪g, dq g h⟫_ℂ) (𝓝[≠] 0) (𝓝 (⟪g, g⟫_ℂ + ((0 : ℝ) : ℂ) * ⟪g, D⟫_ℂ)) :=
      tendsto_const_nhds.add (((Complex.continuous_ofReal.tendsto 0).mono_left nhdsWithin_le_nhds).mul (hD g))
    rw [Complex.ofReal_zero, zero_mul, add_zero] at l2
    refine tendsto_nhds_unique (l1.congr' ?_) l2
    filter_upwards [self_mem_nhdsWithin] with h hh
    have hh' : (h : ℂ) ≠ 0 := by exact_mod_cast hh
    have h1 := inner_position hX 0 h
    rw [mo_zero, mo_zero, ch_zero, one_mul] at h1
    have h2 := inner_position hX 0 0
    rw [mo_zero, mo_zero, ch_zero, one_mul, neg_zero, tr_zero, Complex.ofReal_zero, zero_mul, add_zero] at h2
    simp only [dq, inner_smul_left, inner_smul_right, inner_sub_left, inner_sub_right, map_inv₀, Complex.conj_ofReal,
      Complex.ofReal_neg, inv_neg, h1, h2, map_neg]
    field_simp
    ring
  have hgg : ⟪g, g⟫_ℂ = 1 := by
    have h1 := ho.1 0
    rw [gabor_zero] at h1
    rw [inner_self_eq_norm_sq_to_K, h1]; norm_num
  rw [s1, hgg] at s2
  simp at s2

end Thousand.BalianLow
