import Mathlib

/-! # Nonlinear problems: optimisation and Newton in several variables (147-149, 151) -/

namespace Undergrad.Optimization

open Set Filter Topology InnerProductSpace
open scoped RealInnerProductSpace

section Gradient

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]
  {f : E → ℝ} {g : E → E}

/-- A convex differentiable function lies above its tangent planes. -/
theorem tangent_le (hf : ConvexOn ℝ univ f) (hg : ∀ x, HasGradientAt f (g x) x) (x y : E) :
    f x + ⟪g x, y - x⟫ ≤ f y := by
  let φ : ℝ → ℝ := fun t => f (x + t • (y - x))
  have hφ : ConvexOn ℝ univ φ := by
    have := hf.comp_affineMap (AffineMap.lineMap x y : ℝ →ᵃ[ℝ] E)
    simpa [φ, Function.comp_def, AffineMap.lineMap_apply, add_comm] using this
  have hd : HasDerivAt φ ⟪g x, y - x⟫ 0 := by
    have h1 : HasDerivAt (fun t : ℝ => x + t • (y - x)) (y - x) 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).smul_const (y - x)).const_add x
    have h2 := (hg x).hasFDerivAt
    have h3 : HasFDerivAt f (toDual ℝ E (g x)) (x + (0 : ℝ) • (y - x)) := by simpa using h2
    have h4 : HasDerivAt φ _ 0 := h3.comp_hasDerivAt (0 : ℝ) h1
    simpa using h4
  have := hφ.le_slope_of_hasDerivAt (mem_univ 0) (mem_univ 1) one_pos hd
  simp only [slope_def_field, φ] at this
  simp at this
  linarith

/-- Entry 147, a point minimises a convex differentiable function iff the gradient vanishes. -/
theorem isMin_iff (hf : ConvexOn ℝ univ f) (hg : ∀ x, HasGradientAt f (g x) x) (x : E) :
    (∀ y, f x ≤ f y) ↔ g x = 0 := by
  constructor
  · intro h
    have h1 : IsLocalMin f x := Eventually.of_forall h
    have := h1.hasFDerivAt_eq_zero (hg x).hasFDerivAt
    simpa using this
  · intro h y
    have := tangent_le hf hg x y
    rw [h, inner_zero_left, add_zero] at this; exact this

theorem strong_tangent_le {m : ℝ} (hf : StrongConvexOn univ m f)
    (hg : ∀ x, HasGradientAt f (g x) x) (x y : E) :
    f x + ⟪g x, y - x⟫ + m / 2 * ‖y - x‖ ^ 2 ≤ f y := by
  have h1 := strongConvexOn_iff_convex.1 hf
  have h2 : ∀ x, HasGradientAt (fun x => f x - m / 2 * ‖x‖ ^ 2) (g x - m • x) x := fun x => by
    rw [hasGradientAt_iff_hasFDerivAt]
    have h3 := ((hasStrictFDerivAt_norm_sq x).hasFDerivAt).const_mul (m / 2)
    refine ((hg x).hasFDerivAt.sub h3).congr_fderiv ?_
    ext v; simp [inner_sub_left, inner_smul_left]; ring
  have := tangent_le h1 h2 x y
  have e : ‖y - x‖ ^ 2 = ‖y‖ ^ 2 - 2 * ⟪x, y⟫ + ‖x‖ ^ 2 := by
    rw [norm_sub_sq_real, real_inner_comm]
  rw [e]
  simp only [inner_sub_left, inner_sub_right, inner_smul_left, real_inner_self_eq_norm_sq,
    conj_trivial] at this ⊢
  linarith

theorem strong_monotone {m : ℝ} (hf : StrongConvexOn univ m f)
    (hg : ∀ x, HasGradientAt f (g x) x) (x y : E) :
    m * ‖x - y‖ ^ 2 ≤ ⟪g x - g y, x - y⟫ := by
  have h1 := strong_tangent_le hf hg x y
  have h2 := strong_tangent_le hf hg y x
  rw [norm_sub_rev y x] at h1
  have e : ⟪g x, y - x⟫ = -⟪g x, x - y⟫ := by rw [← inner_neg_right, neg_sub]
  rw [inner_sub_left]
  rw [e] at h1
  linarith

theorem gradient_step_lipschitz {m : ℝ} {L : NNReal} (hf : StrongConvexOn univ m f)
    (hg : ∀ x, HasGradientAt f (g x) x) (hL : LipschitzWith L g) {τ : ℝ} (hτ : 0 ≤ τ) :
    LipschitzWith (Real.sqrt (1 - 2 * τ * m + τ ^ 2 * L ^ 2)).toNNReal (fun x => x - τ • g x) := by
  refine LipschitzWith.of_dist_le_mul fun x y => ?_
  rw [Real.coe_toNNReal _ (Real.sqrt_nonneg _), dist_eq_norm, dist_eq_norm]
  have e : x - τ • g x - (y - τ • g y) = (x - y) - τ • (g x - g y) := by rw [smul_sub]; abel
  have h1 : ‖x - y - τ • (g x - g y)‖ ^ 2 ≤
      (1 - 2 * τ * m + τ ^ 2 * L ^ 2) * ‖x - y‖ ^ 2 := by
    rw [norm_sub_sq_real, norm_smul, Real.norm_of_nonneg hτ, inner_smul_right, real_inner_comm]
    have h2 := strong_monotone hf hg x y
    have h3 : ‖g x - g y‖ ^ 2 ≤ (L * ‖x - y‖) ^ 2 :=
      pow_le_pow_left₀ (norm_nonneg _) (hL.norm_sub_le x y) 2
    nlinarith [mul_le_mul_of_nonneg_left h2 hτ, mul_le_mul_of_nonneg_left h3 (sq_nonneg τ)]
  rw [e, ← Real.sqrt_sq (norm_nonneg (x - y - τ • (g x - g y)))]
  calc _ ≤ Real.sqrt ((1 - 2 * τ * m + τ ^ 2 * L ^ 2) * ‖x - y‖ ^ 2) := Real.sqrt_le_sqrt h1
    _ = _ := by rw [Real.sqrt_mul' _ (sq_nonneg _), Real.sqrt_sq (norm_nonneg _)]

/-- Entry 147, **minimising a strongly convex function by gradient descent**. Let `f` be
`m`-strongly convex with an `L`-Lipschitz gradient `g`, and let the step satisfy
`0 < τ` and `τ L² < 2 m`. Then `f` has exactly one minimiser, and `xₖ₊₁ = xₖ - τ ∇f(xₖ)` converges to
it geometrically from every start, with ratio `√(1 - 2 τ m + τ² L²) < 1`. -/
theorem gradient_descent {m : ℝ} {L : NNReal} (hf : StrongConvexOn univ m f)
    (hg : ∀ x, HasGradientAt f (g x) x) (hL : LipschitzWith L g) {τ : ℝ} (hτ : 0 < τ)
    (hτL : τ * L ^ 2 < 2 * m) :
    Real.sqrt (1 - 2 * τ * m + τ ^ 2 * L ^ 2) < 1 ∧
    ∃ x, (∀ y, f x ≤ f y) ∧ (∀ y, (∀ z, f y ≤ f z) → y = x) ∧
      (∀ x₀ n, ‖(fun x => x - τ • g x)^[n] x₀ - x‖ ≤
        Real.sqrt (1 - 2 * τ * m + τ ^ 2 * L ^ 2) ^ n * ‖x₀ - x‖) ∧
      ∀ x₀, Tendsto (fun n => (fun x => x - τ • g x)^[n] x₀) atTop (𝓝 x) := by
  have hm : 0 < m := by nlinarith [mul_nonneg hτ.le (sq_nonneg (L : ℝ))]
  have hlt : Real.sqrt (1 - 2 * τ * m + τ ^ 2 * L ^ 2) < 1 := by
    rw [Real.sqrt_lt' one_pos]; nlinarith
  have hK : ContractingWith (Real.sqrt (1 - 2 * τ * m + τ ^ 2 * L ^ 2)).toNNReal
      (fun x => x - τ • g x) :=
    ⟨by rw [← NNReal.coe_lt_coe, Real.coe_toNNReal _ (Real.sqrt_nonneg _)]; exact hlt,
      gradient_step_lipschitz hf hg hL hτ.le⟩
  have hconv : ConvexOn ℝ univ f :=
    hf.convexOn fun r => by positivity
  have hfix : ∀ x, g x = 0 ↔ Function.IsFixedPt (fun x => x - τ • g x) x := fun x => by
    simp [Function.IsFixedPt, hτ.ne']
  set x := ContractingWith.fixedPoint (fun x => x - τ • g x) hK with hxdef
  have hx : Function.IsFixedPt (fun x => x - τ • g x) x := hK.fixedPoint_isFixedPt
  refine ⟨hlt, x, (isMin_iff hconv hg x).2 ((hfix x).2 hx),
    fun y hy => hK.fixedPoint_unique ((hfix y).1 ((isMin_iff hconv hg y).1 hy)), ?_,
    fun x₀ => hK.tendsto_iterate_fixedPoint x₀⟩
  intro x₀ n
  have := (hK.toLipschitzWith.iterate n).dist_le_mul x₀ x
  rw [hx.iterate n, dist_eq_norm, dist_eq_norm, NNReal.coe_pow,
    Real.coe_toNNReal _ (Real.sqrt_nonneg _)] at this
  exact this

end Gradient

section LeastSquares

variable {E F : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [CompleteSpace E]
  [NormedAddCommGroup F] [InnerProductSpace ℝ F] [CompleteSpace F]

/-- Entry 148, **least squares**: `x` minimises `‖A x - b‖` iff it solves the normal equations
`Aᵀ A x = Aᵀ b`. -/
theorem least_squares_iff (A : E →L[ℝ] F) (b : F) (x : E) :
    (∀ y, ‖A x - b‖ ≤ ‖A y - b‖) ↔ A.adjoint (A x) = A.adjoint b := by
  constructor
  · intro h
    have hd : HasFDerivAt (fun y => ‖A y - b‖ ^ 2) (2 • (innerSL ℝ (A x - b)).comp A) x := by
      exact (hasStrictFDerivAt_norm_sq (A x - b)).hasFDerivAt.comp x
        (A.hasFDerivAt.sub_const b)
    have hmin : IsLocalMin (fun y => ‖A y - b‖ ^ 2) x :=
      Eventually.of_forall fun y => pow_le_pow_left₀ (norm_nonneg _) (h y) 2
    have h0 := hmin.hasFDerivAt_eq_zero hd
    rw [← sub_eq_zero, ← map_sub, ← inner_self_eq_zero (𝕜 := ℝ), ContinuousLinearMap.adjoint_inner_left]
    have h2 := congrArg (fun T : E →L[ℝ] ℝ => T (A.adjoint (A x - b))) h0
    have h3 : 2 • ⟪A x - b, A (A.adjoint (A x - b))⟫ = 0 := h2
    simpa only [smul_eq_zero, OfNat.ofNat_ne_zero, false_or] using h3
  · intro h y
    have h1 : ⟪A x - b, A (y - x)⟫ = 0 := by
      rw [← ContinuousLinearMap.adjoint_inner_left, map_sub, h, sub_self, inner_zero_left]
    have h2 : ‖A y - b‖ ^ 2 = ‖A x - b‖ ^ 2 + ‖A (y - x)‖ ^ 2 := by
      have : A y - b = (A x - b) + A (y - x) := by rw [map_sub]; abel
      rw [this, norm_add_sq_real, h1]; ring
    exact le_of_sq_le_sq (by nlinarith [sq_nonneg ‖A (y - x)‖]) (norm_nonneg _)

/-- Entry 148, **gradient descent for least squares**. If `m ‖x‖² ≤ ‖A x‖²` with `m > 0` (in finite
dimension: `A` injective, see `exists_lower_bound`), and the step satisfies `0 < τ`, `τ ‖A‖² < 2`, the iteration
`xₖ₊₁ = xₖ - τ Aᵀ (A xₖ - b)` converges from every start to the unique least squares solution. -/
theorem least_squares_descent (A : E →L[ℝ] F) (b : F) {m τ : ℝ} (hm : 0 < m)
    (hA : ∀ x, m * ‖x‖ ^ 2 ≤ ‖A x‖ ^ 2) (hτ : 0 < τ) (hτA : τ * ‖A‖ ^ 2 < 2) :
    ∃ x, (∀ y, ‖A x - b‖ ≤ ‖A y - b‖) ∧ (∀ y, (∀ z, ‖A y - b‖ ≤ ‖A z - b‖) → y = x) ∧
      ∀ x₀, Tendsto (fun n => (fun x => x - τ • A.adjoint (A x - b))^[n] x₀) atTop (𝓝 x) := by
  let q : ℝ := 1 - τ * (2 - τ * ‖A‖ ^ 2) * m
  have hq : q < 1 := by
    have : 0 < τ * (2 - τ * ‖A‖ ^ 2) * m := by
      have := sub_pos.2 hτA; positivity
    simp only [q]; linarith
  have hlip : LipschitzWith (Real.sqrt q).toNNReal fun x => x - τ • A.adjoint (A x - b) := by
    refine LipschitzWith.of_dist_le_mul fun x y => ?_
    rw [Real.coe_toNNReal _ (Real.sqrt_nonneg _), dist_eq_norm, dist_eq_norm]
    have e : x - τ • A.adjoint (A x - b) - (y - τ • A.adjoint (A y - b)) =
        (x - y) - τ • A.adjoint (A (x - y)) := by
      simp only [map_sub, smul_sub]; abel
    set z := x - y
    have h1 : ‖z - τ • A.adjoint (A z)‖ ^ 2 ≤ q * ‖z‖ ^ 2 := by
      rw [norm_sub_sq_real, norm_smul, Real.norm_of_nonneg hτ.le, inner_smul_right,
        ContinuousLinearMap.adjoint_inner_right, real_inner_self_eq_norm_sq]
      have h2 : ‖A.adjoint (A z)‖ ^ 2 ≤ (‖A‖ * ‖A z‖) ^ 2 := by
        refine pow_le_pow_left₀ (norm_nonneg _) ?_ 2
        simpa using A.adjoint.le_opNorm (A z)
      have h3 : 0 ≤ τ * (2 - τ * ‖A‖ ^ 2) := mul_nonneg hτ.le (sub_nonneg.2 hτA.le)
      have h4 := mul_le_mul_of_nonneg_left (hA z) h3
      have h5 := mul_le_mul_of_nonneg_left h2 (sq_nonneg τ)
      simp only [q]
      nlinarith
    rw [e, ← Real.sqrt_sq (norm_nonneg (z - τ • A.adjoint (A z)))]
    calc _ ≤ Real.sqrt (q * ‖z‖ ^ 2) := Real.sqrt_le_sqrt h1
      _ = _ := by rw [Real.sqrt_mul' _ (sq_nonneg _), Real.sqrt_sq (norm_nonneg _)]
  have hK : ContractingWith (Real.sqrt q).toNNReal fun x => x - τ • A.adjoint (A x - b) :=
    ⟨by rw [← NNReal.coe_lt_coe, Real.coe_toNNReal _ (Real.sqrt_nonneg _), NNReal.coe_one,
          Real.sqrt_lt' one_pos]; simpa using hq, hlip⟩
  have hfix : ∀ x, A.adjoint (A x) = A.adjoint b ↔
      Function.IsFixedPt (fun x => x - τ • A.adjoint (A x - b)) x := fun x => by
    simp [Function.IsFixedPt, hτ.ne', sub_eq_zero]
  exact ⟨ContractingWith.fixedPoint _ hK,
    (least_squares_iff A b _).2 ((hfix _).2 hK.fixedPoint_isFixedPt),
    fun y hy => hK.fixedPoint_unique ((hfix y).1 ((least_squares_iff A b y).1 hy)),
    fun x₀ => hK.tendsto_iterate_fixedPoint x₀⟩

/-- In finite dimension an injective map satisfies the lower bound used above. -/
theorem exists_lower_bound [FiniteDimensional ℝ E] (A : E →L[ℝ] F) (hA : Function.Injective A) :
    ∃ m > 0, ∀ x, m * ‖x‖ ^ 2 ≤ ‖A x‖ ^ 2 := by
  obtain ⟨K, hK, h⟩ := (A : E →ₗ[ℝ] F).exists_antilipschitzWith (LinearMap.ker_eq_bot.2 hA)
  have hK' : (0 : ℝ) < K := hK
  refine ⟨((K : ℝ) ^ 2)⁻¹, by positivity, fun x => ?_⟩
  have h1 : ‖x‖ ≤ K * ‖A x‖ := by simpa using h.le_mul_dist x 0
  rw [inv_mul_le_iff₀ (by positivity), ← mul_pow]
  exact pow_le_pow_left₀ (norm_nonneg _) h1 2

end LeastSquares

section Newton

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [CompleteSpace E]

/-- Entry 149, **Newton's method for systems** `f x = 0` in a Banach space, in particular in `ℝⁿ`.
Let `f r = 0`, `f` differentiable on the ball `B(r, ρ)` with `M`-Lipschitz derivative `f'`, and
`f' r` invertible. Then for starts close enough to `r` every iterate of
`xₖ₊₁ = xₖ - f'(xₖ)⁻¹ f(xₖ)` uses an invertible derivative, the error satisfies
`‖xₖ₊₁ - r‖ ≤ C ‖xₖ - r‖²`, and `xₖ → r`. -/
theorem newton_system {f : E → E} {f' : E → E →L[ℝ] E} {r : E} {ρ M : ℝ} (hρ : 0 < ρ)
    (hf : ∀ x ∈ Metric.ball r ρ, HasFDerivAt f (f' x) x)
    (hM : ∀ x ∈ Metric.ball r ρ, ∀ y ∈ Metric.ball r ρ, ‖f' x - f' y‖ ≤ M * ‖x - y‖)
    (hr : f r = 0) (hinv : (f' r).IsInvertible) :
    ∃ δ > 0, ∃ C, ∀ x₀, ‖x₀ - r‖ < δ →
      (∀ n, (f' ((fun x => x - (f' x).inverse (f x))^[n] x₀)).IsInvertible) ∧
      (∀ n, ‖(fun x => x - (f' x).inverse (f x))^[n + 1] x₀ - r‖ ≤
        C * ‖(fun x => x - (f' x).inverse (f x))^[n] x₀ - r‖ ^ 2) ∧
      Tendsto (fun n => (fun x => x - (f' x).inverse (f x))^[n] x₀) atTop (𝓝 r) := by
  have hrb : r ∈ Metric.ball r ρ := Metric.mem_ball_self hρ
  have hcont : ContinuousAt f' r := by
    rw [ContinuousAt, tendsto_iff_norm_sub_tendsto_zero]
    have h0 : Tendsto (fun x => M * ‖x - r‖) (𝓝 r) (𝓝 0) := by
      have : Continuous fun x => M * ‖x - r‖ := by fun_prop
      simpa using this.tendsto r
    refine squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) ?_ h0
    filter_upwards [Metric.ball_mem_nhds r hρ] with x hx using hM x hx r hrb
  obtain ⟨e, he⟩ := hinv
  have hopen : ∀ᶠ x in 𝓝 r, (f' x).IsInvertible := by
    have := hcont.eventually (he ▸ ContinuousLinearEquiv.nhds e)
    exact this
  have hinvc : ContinuousAt (fun x => (f' x).inverse) r := by
    have h1 : ContinuousAt (ContinuousLinearMap.inverse : (E →L[ℝ] E) → (E →L[ℝ] E)) (f' r) := by
      rw [← he]; exact (contDiffAt_map_inverse (n := 1) e).continuousAt
    exact h1.comp (f := f') hcont
  set B := ‖(f' r).inverse‖ + 1 with hB
  have hbd : ∀ᶠ x in 𝓝 r, ‖(f' x).inverse‖ < B := hinvc.norm.eventually (gt_mem_nhds (by simp [hB]))
  obtain ⟨δ₁, hδ₁, hball⟩ := Metric.eventually_nhds_iff_ball.1
    (hopen.and (hbd.and (Metric.ball_mem_nhds r hρ : ∀ᶠ x in 𝓝 r, x ∈ Metric.ball r ρ)))
  have hB0 : 0 < B := by positivity
  set C := B * (2 * |M|) with hC
  have hC0 : 0 ≤ C := by positivity
  have hstep : ∀ x ∈ Metric.ball r δ₁, ‖x - (f' x).inverse (f x) - r‖ ≤ C * ‖x - r‖ ^ 2 := by
    intro x hx
    obtain ⟨hxi, hxB, hxρ⟩ := hball x hx
    have hsub : Metric.closedBall r ‖x - r‖ ⊆ Metric.ball r ρ :=
      Metric.closedBall_subset_ball (by rwa [← dist_eq_norm])
    have key : ‖f r - f x - f' x (r - x)‖ ≤ (2 * |M| * ‖x - r‖) * ‖r - x‖ := by
      refine (convex_closedBall r ‖x - r‖).norm_image_sub_le_of_norm_hasFDerivWithin_le'
        (fun z hz => (hf z (hsub hz)).hasFDerivWithinAt) (fun z hz => ?_)
        (by simp [dist_eq_norm]) (Metric.mem_closedBall_self (norm_nonneg _))
      have h1 := hM z (hsub hz) x hxρ
      have h2 : ‖z - x‖ ≤ 2 * ‖x - r‖ := by
        have h3 : ‖z - r‖ ≤ ‖x - r‖ := by simpa [dist_eq_norm] using hz
        calc ‖z - x‖ = ‖(z - r) - (x - r)‖ := by congr 1; abel
          _ ≤ _ := norm_sub_le _ _
          _ ≤ _ := by linarith
      calc _ ≤ _ := h1
        _ ≤ |M| * ‖z - x‖ := mul_le_mul_of_nonneg_right (le_abs_self M) (norm_nonneg _)
        _ ≤ |M| * (2 * ‖x - r‖) := mul_le_mul_of_nonneg_left h2 (abs_nonneg M)
        _ = _ := by ring
    have hid : x - (f' x).inverse (f x) - r = (f' x).inverse (f r - f x - f' x (r - x)) := by
      obtain ⟨e', he'⟩ := hxi
      rw [hr, ← he', ContinuousLinearMap.inverse_equiv]
      simp only [map_sub, map_zero, ContinuousLinearEquiv.coe_coe,
        ContinuousLinearEquiv.symm_apply_apply]
      abel
    rw [hid]
    calc _ ≤ ‖(f' x).inverse‖ * ‖f r - f x - f' x (r - x)‖ := ContinuousLinearMap.le_opNorm _ _
      _ ≤ B * ((2 * |M| * ‖x - r‖) * ‖r - x‖) := mul_le_mul hxB.le key (norm_nonneg _) hB0.le
      _ = _ := by rw [norm_sub_rev r x, hC]; ring
  refine ⟨min δ₁ (1 / (2 * (C + 1))), by positivity, C, fun x₀ hx₀ => ?_⟩
  set T := fun x => x - (f' x).inverse (f x) with hT
  have hsmall : ∀ n, ‖T^[n] x₀ - r‖ ≤ (1 / 2) ^ n * ‖x₀ - r‖ := by
    intro n
    induction n with
    | zero => simp
    | succ n ih =>
      have hle : ‖T^[n] x₀ - r‖ ≤ ‖x₀ - r‖ :=
        ih.trans (mul_le_of_le_one_left (norm_nonneg _) (pow_le_one₀ (by norm_num) (by norm_num)))
      have hmem : T^[n] x₀ ∈ Metric.ball r δ₁ := by
        rw [Metric.mem_ball, dist_eq_norm]; exact hle.trans_lt (hx₀.trans_le (min_le_left _ _))
      rw [Function.iterate_succ_apply']
      have h1 := hstep _ hmem
      have h2 : C * ‖T^[n] x₀ - r‖ ≤ 1 / 2 := by
        have h3 : ‖T^[n] x₀ - r‖ ≤ 1 / (2 * (C + 1)) :=
          hle.trans (hx₀.le.trans (min_le_right _ _))
        calc _ ≤ C * (1 / (2 * (C + 1))) := mul_le_mul_of_nonneg_left h3 hC0
          _ ≤ _ := by rw [mul_one_div, div_le_div_iff₀ (by positivity) two_pos]; linarith
      calc _ ≤ _ := h1
        _ = (C * ‖T^[n] x₀ - r‖) * ‖T^[n] x₀ - r‖ := by ring
        _ ≤ 1 / 2 * ((1 / 2) ^ n * ‖x₀ - r‖) :=
          mul_le_mul h2 ih (norm_nonneg _) (by norm_num)
        _ = _ := by ring
  have hmem : ∀ n, T^[n] x₀ ∈ Metric.ball r δ₁ := fun n => by
    rw [Metric.mem_ball, dist_eq_norm]
    exact ((hsmall n).trans (mul_le_of_le_one_left (norm_nonneg _)
      (pow_le_one₀ (by norm_num) (by norm_num)))).trans_lt (hx₀.trans_le (min_le_left _ _))
  refine ⟨fun n => (hball _ (hmem n)).1, fun n => ?_, ?_⟩
  · rw [Function.iterate_succ_apply']; exact hstep _ (hmem n)
  · rw [tendsto_iff_norm_sub_tendsto_zero]
    refine squeeze_zero (fun _ => norm_nonneg _) hsmall ?_
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
      (by norm_num)).mul_const ‖x₀ - r‖

end Newton

/-! ## Heron's method for square roots (148) -/

/-- Entry 148 (second reading), **Heron's iteration** `xₖ₊₁ = (xₖ + a / xₖ) / 2` converges to `√a`
for every `a > 0` and every start `x₀ > 0`. -/
theorem heron {a x₀ : ℝ} (ha : 0 < a) (hx₀ : 0 < x₀) :
    Tendsto (fun n => (fun x => (x + a / x) / 2)^[n] x₀) atTop (𝓝 (Real.sqrt a)) := by
  set s := Real.sqrt a with hs
  have hs0 : 0 < s := Real.sqrt_pos.2 ha
  have hss : a = s ^ 2 := (Real.sq_sqrt ha.le).symm
  set T : ℝ → ℝ := fun x => (x + a / x) / 2 with hT
  have herr : ∀ x > 0, T x - s = (x - s) ^ 2 / (2 * x) := fun x hx => by
    simp only [hT]; rw [hss]; field_simp; ring
  have hpos : ∀ x > 0, s ≤ T x := fun x hx => by
    have := herr x hx
    have h2 : 0 ≤ (x - s) ^ 2 / (2 * x) := by positivity
    linarith
  have hhalf : ∀ x, s ≤ x → T x - s ≤ (x - s) / 2 := fun x hx => by
    have hx0 : 0 < x := hs0.trans_le hx
    rw [herr x hx0, div_le_div_iff₀ (by positivity) two_pos]
    nlinarith [mul_nonneg (sub_nonneg.2 hx) hs0.le]
  have hge : ∀ n, s ≤ T^[n] (T x₀) := fun n => by
    induction n with
    | zero => exact hpos x₀ hx₀
    | succ n ih => rw [Function.iterate_succ_apply']; exact hpos _ (hs0.trans_le ih)
  have hgeo : ∀ n, T^[n] (T x₀) - s ≤ (1 / 2) ^ n * (T x₀ - s) := fun n => by
    induction n with
    | zero => simp
    | succ n ih =>
      rw [Function.iterate_succ_apply']
      have := hhalf _ (hge n)
      calc _ ≤ _ := this
        _ ≤ (1 / 2) ^ n * (T x₀ - s) / 2 := by linarith
        _ = _ := by ring
  have h1 : Tendsto (fun n => T^[n] (T x₀) - s) atTop (𝓝 0) := by
    refine squeeze_zero (fun n => sub_nonneg.2 (hge n)) hgeo ?_
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num : (0 : ℝ) ≤ 1 / 2)
      (by norm_num)).mul_const (T x₀ - s)
  have h2 := h1.add_const s
  simp only [sub_add_cancel, zero_add, ← Function.iterate_succ_apply] at h2
  exact (tendsto_add_atTop_iff_nat 1).1 h2

end Undergrad.Optimization
