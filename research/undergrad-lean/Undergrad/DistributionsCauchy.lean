import Mathlib
import Undergrad.ODEOrder
import Undergrad.Distributions

/-!
# Constant coefficient differential equations: fundamental solution, convolution, Laplace transform

Entry 128 of the undergraduate list, for an arbitrary operator `P(d/dx)` of order `n + 1 ≥ 1`.
-/

open MeasureTheory Filter Topology Set Polynomial TopologicalSpace
open scoped ContDiff Distributions
open LineDeriv

namespace Undergrad.CauchyODE

/-- `P(d/dx) u (x) = ∑ₖ aₖ u⁽ᵏ⁾(x)` for `P = ∑ₖ aₖ Xᵏ`. -/
noncomputable def pd (P : ℂ[X]) (u : ℝ → ℂ) (x : ℝ) : ℂ :=
  ∑ k ∈ Finset.range (P.natDegree + 1), P.coeff k * iteratedDeriv k u x

/-- `y` is the solution of `P(d/dx) y = 0`, for `P` of degree `n + 1` and leading coefficient `a`,
with `y(0) = ⋯ = y⁽ⁿ⁻¹⁾(0) = 0` and `y⁽ⁿ⁾(0) = 1/a`. -/
structure IsImpulse (P : ℂ[X]) (n : ℕ) (y : ℝ → ℂ) : Prop where
  smooth : ContDiff ℝ (n + 1 : ℕ) y
  eq_zero : ∀ x, pd P y x = 0
  init : ∀ k < n, iteratedDeriv k y 0 = 0
  init_last : iteratedDeriv n y 0 = P.leadingCoeff⁻¹

variable {P : ℂ[X]} {n : ℕ}

/-- The coefficients of the equation solved for the derivative of highest order. -/
noncomputable def cf (P : ℂ[X]) (n : ℕ) (k : Fin (n + 1)) : ℂ →L[ℝ] ℂ :=
  ContinuousLinearMap.mul ℝ ℂ (-P.coeff k / P.leadingCoeff)

lemma lead_ne (hn : P.natDegree = n + 1) : P.leadingCoeff ≠ 0 := by
  intro h
  rw [leadingCoeff_eq_zero] at h
  simp [h] at hn

lemma pd_eq (hn : P.natDegree = n + 1) (u : ℝ → ℂ) (x : ℝ) :
    pd P u x = ∑ k : Fin (n + 1), P.coeff k * iteratedDeriv k u x +
      P.leadingCoeff * iteratedDeriv (n + 1) u x := by
  rw [pd, hn, Finset.sum_range_succ, leadingCoeff, hn, Finset.sum_range]

lemma solves_iff (hn : P.natDegree = n + 1) {f u : ℝ → ℂ} (x : ℝ) :
    iteratedDeriv (n + 1) u x =
      ∑ k : Fin (n + 1), cf P n k (iteratedDeriv k u x) + f x / P.leadingCoeff ↔
      pd P u x = f x := by
  have ha := lead_ne hn
  have h1 : ∑ k : Fin (n + 1), cf P n k (iteratedDeriv k u x) =
      -(∑ k : Fin (n + 1), P.coeff k * iteratedDeriv k u x) / P.leadingCoeff := by
    rw [← Finset.sum_neg_distrib, Finset.sum_div]
    refine Finset.sum_congr rfl fun k _ => ?_
    simp [cf]; ring
  rw [pd_eq hn, h1]
  constructor
  · intro h; rw [h]; field_simp; ring
  · intro h; rw [← h]; field_simp; ring

lemma differentiable_iteratedDeriv {u : ℝ → ℂ} (hu : ContDiff ℝ (n + 1 : ℕ) u) {k : ℕ}
    (hk : k ≤ n) : Differentiable ℝ (iteratedDeriv k u) :=
  hu.differentiable_iteratedDeriv k (by exact_mod_cast Nat.lt_succ_of_le hk)

lemma contDiff_iteratedDeriv {u : ℝ → ℂ} (hu : ContDiff ℝ (n + 1 : ℕ) u) {k : ℕ}
    (hk : k ≤ n) : ContDiff ℝ 1 (iteratedDeriv k u) := by
  refine contDiff_one_iff_deriv.2 ⟨differentiable_iteratedDeriv hu hk, ?_⟩
  rw [← iteratedDeriv_succ]
  exact hu.continuous_iteratedDeriv (k + 1) (by exact_mod_cast Nat.succ_le_succ hk)

/-- Entry 128: **the impulse response exists**, for every `P` of degree `n + 1`. -/
theorem exists_isImpulse (hn : P.natDegree = n + 1) : ∃ y, IsImpulse P n y := by
  obtain ⟨y, ⟨h0, h1⟩, -⟩ := ODE.order_linear (E := ℂ) (n := n) isOpen_univ ordConnected_univ
    (a := fun k _ => cf P n k) (b := fun _ => 0) (fun k => continuousOn_const) continuousOn_const
    (mem_univ (0 : ℝ)) (fun k => if (k : ℕ) = n then P.leadingCoeff⁻¹ else 0)
  have hd : ∀ k ≤ n, Differentiable ℝ (iteratedDeriv k y) := fun k hk t => (h1 t trivial).1 k hk
  have hlast : iteratedDeriv (n + 1) y =
      fun t => ∑ k : Fin (n + 1), cf P n k (iteratedDeriv k y t) := funext fun t => by
    simpa using (h1 t trivial).2
  have hlastc : Differentiable ℝ (iteratedDeriv (n + 1) y) := by
    rw [hlast]
    exact Differentiable.fun_sum fun k _ =>
      (cf P n k).differentiable.comp (hd k (Nat.lt_succ_iff.1 k.2))
  refine ⟨y, ?_, fun x => ?_, fun k hk => ?_, ?_⟩
  · refine contDiff_of_differentiable_iteratedDeriv fun m hm => ?_
    have hm' : m ≤ n + 1 := by exact_mod_cast hm
    rcases Nat.lt_or_ge n m with h | h
    · rw [show m = n + 1 by omega]; exact hlastc
    · exact hd m h
  · refine (solves_iff (f := fun _ => 0) hn x).1 ?_
    rw [hlast]; simp
  · have := h0 ⟨k, by omega⟩
    simpa [hk.ne] using this
  · have := h0 ⟨n, by omega⟩
    simpa using this

/-! ### The fundamental solution in `𝓓'(ℝ)` -/

/-- The distribution of the function equal to `g` on `(0, ∞)` and to `0` on `(-∞, 0]`. -/
noncomputable def causal (g : ℝ → ℂ) : 𝓓'((⊤ : Opens ℝ), ℂ) :=
  Distribution.ofFun ⊤ ((Ioi 0).indicator g) volume ⊤

lemma causal_apply {g : ℝ → ℂ} (hg : Continuous g) (φ : 𝓓((⊤ : Opens ℝ), ℝ)) :
    causal g φ = ∫ x in Ioi (0 : ℝ), φ x • g x := by
  have h : LocallyIntegrable ((Ioi (0 : ℝ)).indicator g) :=
    hg.locallyIntegrable.indicator measurableSet_Ioi
  rw [causal, Distribution.ofFun_apply (h.locallyIntegrableOn _),
    ← integral_indicator measurableSet_Ioi]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  by_cases hx : x ∈ Ioi (0 : ℝ) <;> simp [hx]

/-- The `k`-th distributional derivative. -/
noncomputable def dist (k : ℕ) (T : 𝓓'((⊤ : Opens ℝ), ℂ)) : 𝓓'((⊤ : Opens ℝ), ℂ) :=
  (fun S => ∂_{(1 : ℝ)} S)^[k] T

/-- The jump formula `⟨(1_{x>0} g)', φ⟩ = ⟨1_{x>0} g', φ⟩ + g(0) φ(0)`. -/
lemma deriv_causal {g : ℝ → ℂ} (hg : ContDiff ℝ 1 g) (φ : 𝓓((⊤ : Opens ℝ), ℝ)) :
    (∂_{(1 : ℝ)} (causal g)) φ = causal (deriv g) φ + φ 0 • g 0 := by
  have hg' : Continuous (deriv g) := hg.continuous_deriv (by simp)
  have hφ : ContDiff ℝ 1 φ := φ.contDiff.of_le (by simp)
  have hφ' : Continuous (deriv φ) := hφ.continuous_deriv (by simp)
  have hφc := hφ.continuous
  have hgc := hg.continuous
  have hc := φ.hasCompactSupport
  rw [Distribution.lineDerivOp_apply_apply, map_neg, causal_apply hgc, causal_apply hg']
  have h1 := HasCompactSupport.integral_Ioi_deriv_eq (f := fun x => φ x • g x) (hφ.smul hg)
    hc.smul_right 0
  have h2 : ∀ x, deriv (fun x => φ x • g x) x = φ x • deriv g x + deriv φ x • g x := fun x =>
    deriv_fun_smul (hφ.differentiable (by simp) x) (hg.differentiable (by simp) x)
  have i1 : IntegrableOn (fun x => φ x • deriv g x) (Ioi 0) :=
    ((hφc.smul hg').integrable_of_hasCompactSupport hc.smul_right).integrableOn
  have i2 : IntegrableOn (fun x => deriv φ x • g x) (Ioi 0) :=
    ((hφ'.smul hgc).integrable_of_hasCompactSupport hc.deriv.smul_right).integrableOn
  simp only [h2] at h1
  rw [integral_add i1 i2] at h1
  simp only [Distributions.deriv_testFunction_apply]
  rw [eq_neg_of_add_eq_zero_left (a := φ 0 • g 0)
    (b := ∫ x in Ioi (0 : ℝ), (φ x • deriv g x + deriv φ x • g x)) (by
      rw [integral_add i1 i2, h1, add_neg_cancel]), integral_add i1 i2]
  ring

/-- The Dirac mass at `0`, as a complex-valued distribution: `⟨δ₀, φ⟩ = φ(0)`. -/
noncomputable def delta0 : 𝓓'((⊤ : Opens ℝ), ℂ) :=
  Distribution.ofFun ⊤ (fun _ => (1 : ℂ)) (Measure.dirac 0) ⊤

lemma delta0_apply (φ : 𝓓((⊤ : Opens ℝ), ℝ)) : delta0 φ = (φ 0 : ℂ) := by
  rw [delta0, Distribution.ofFun_apply ((locallyIntegrable_const _).locallyIntegrableOn _)]
  simp

/-- The operator `P(d/dx) T = ∑ₖ aₖ T⁽ᵏ⁾` on distributions. -/
noncomputable def pdDist (P : ℂ[X]) (T : 𝓓'((⊤ : Opens ℝ), ℂ)) : 𝓓'((⊤ : Opens ℝ), ℂ) :=
  ∑ k ∈ Finset.range (P.natDegree + 1), P.coeff k • dist k T

lemma dist_causal {y : ℝ → ℂ} (hy : IsImpulse P n y) {k : ℕ} (hk : k ≤ n) :
    dist k (causal y) = causal (iteratedDeriv k y) := by
  induction k with
  | zero => simp [dist]
  | succ k ih =>
    rw [dist, Function.iterate_succ_apply', ← dist, ih (by omega)]
    ext φ
    rw [deriv_causal (contDiff_iteratedDeriv hy.smooth (by omega)), hy.init k (by omega), smul_zero,
      add_zero, iteratedDeriv_succ]

/-- Entry 128, **the causal fundamental solution**: let `P` have degree `n + 1 ≥ 1` and leading
coefficient `a`, and let `y` be the solution of `P(d/dx) y = 0` with `y⁽ᵏ⁾(0) = 0` for `k < n` and
`y⁽ⁿ⁾(0) = 1/a`. Then `E = 1_{(0, ∞)} y` satisfies `P(d/dx) E = δ₀` in `𝓓'(ℝ)`. There is no
condition on the roots of `P`. -/
theorem fundamental_solution (hn : P.natDegree = n + 1) {y : ℝ → ℂ} (hy : IsImpulse P n y) :
    pdDist P (causal y) = delta0 := by
  have hlast : Continuous (iteratedDeriv (n + 1) y) := hy.smooth.continuous_iteratedDeriv _ le_rfl
  have hc : ∀ k ≤ n + 1, Continuous (iteratedDeriv k y) := fun k hk =>
    hy.smooth.continuous_iteratedDeriv _ (by exact_mod_cast hk)
  have h1 : ∀ k ∈ Finset.range (n + 1), dist k (causal y) = causal (iteratedDeriv k y) :=
    fun k hk => dist_causal hy (by have := Finset.mem_range.1 hk; omega)
  ext φ
  have h2 : dist (n + 1) (causal y) φ =
      causal (iteratedDeriv (n + 1) y) φ + φ 0 • P.leadingCoeff⁻¹ := by
    rw [dist, Function.iterate_succ_apply', ← dist, dist_causal hy le_rfl,
      deriv_causal (contDiff_iteratedDeriv hy.smooth le_rfl), hy.init_last, iteratedDeriv_succ]
  have hi : ∀ k ≤ n + 1, IntegrableOn (fun x => P.coeff k * (φ x • iteratedDeriv k y x)) (Ioi 0) :=
    fun k hk => ((((φ.contDiff.continuous).smul (hc k hk)).integrable_of_hasCompactSupport
      φ.hasCompactSupport.smul_right).const_mul _).integrableOn
  have h3 : ∑ k ∈ Finset.range (n + 1 + 1), P.coeff k * causal (iteratedDeriv k y) φ = 0 := by
    have : ∀ k ∈ Finset.range (n + 1 + 1), P.coeff k * causal (iteratedDeriv k y) φ =
        ∫ x in Ioi (0 : ℝ), P.coeff k * (φ x • iteratedDeriv k y x) := fun k hk => by
      rw [causal_apply (hc k (by have := Finset.mem_range.1 hk; omega)), integral_const_mul]
    rw [Finset.sum_congr rfl this, ← integral_finsetSum _ fun k hk =>
      hi k (by have := Finset.mem_range.1 hk; omega)]
    refine integral_eq_zero_of_ae (ae_of_all _ fun x => ?_)
    have h4 := hy.eq_zero x
    rw [pd, hn] at h4
    calc _ = φ x • ∑ k ∈ Finset.range (n + 1 + 1), P.coeff k * iteratedDeriv k y x := by
          rw [Finset.smul_sum]
          exact Finset.sum_congr rfl fun k _ => mul_smul_comm _ _ _
      _ = 0 := by rw [h4, smul_zero]
  rw [delta0_apply, pdDist, hn, sum_apply]
  simp only [smul_apply, smul_eq_mul]
  rw [Finset.sum_range_succ, h2, Finset.sum_congr rfl fun k hk => by rw [h1 k hk], mul_add,
    ← add_assoc, ← Finset.sum_range_succ, h3, zero_add]
  have ha := lead_ne hn
  rw [show P.coeff (n + 1) = P.leadingCoeff by rw [leadingCoeff, hn], Complex.real_smul]
  field_simp

/-! ### The causal solution by convolution -/

/-- Derivative of a convolution integral:
`d/dx ∫₀ˣ k(x - t) f(t) dt = k(0) f(x) + ∫₀ˣ k'(x - t) f(t) dt`. -/
lemma hasDerivAt_volterra {k f : ℝ → ℂ} (hk : ContDiff ℝ 1 k) (hf : Continuous f) (x : ℝ) :
    HasDerivAt (fun x => ∫ t in (0 : ℝ)..x, k (x - t) * f t)
      (k 0 * f x + ∫ t in (0 : ℝ)..x, deriv k (x - t) * f t) x := by
  have hkc := hk.continuous
  have hk' : Continuous (deriv k) := hk.continuous_deriv (by simp)
  have hint : ∀ y a b : ℝ, IntervalIntegrable (fun t => k (y - t) * f t) volume a b := fun y a b =>
    (by fun_prop : Continuous fun t => k (y - t) * f t).intervalIntegrable _ _
  have h1 : HasDerivAt (fun y => ∫ t in (0 : ℝ)..x, k (y - t) * f t)
      (∫ t in (0 : ℝ)..x, deriv k (x - t) * f t) x := by
    obtain ⟨B, hB⟩ := ((isCompact_closedBall x 1).prod
      (isCompact_uIcc (a := (0 : ℝ)) (b := x))).exists_bound_of_continuousOn
      (f := fun p : ℝ × ℝ => deriv k (p.1 - p.2) * f p.2) (by fun_prop)
    refine (intervalIntegral.hasDerivAt_integral_of_dominated_loc_of_deriv_le
      (bound := fun _ => B) (F' := fun y t => deriv k (y - t) * f t)
      (Metric.ball_mem_nhds x one_pos) ?_ (hint x 0 x) ?_ ?_ ?_ ?_).2
    · exact Eventually.of_forall fun y =>
        (by fun_prop : Continuous fun t => k (y - t) * f t).aestronglyMeasurable
    · exact (by fun_prop : Continuous fun t => deriv k (x - t) * f t).aestronglyMeasurable
    · exact ae_of_all _ fun t ht y hy =>
        hB (y, t) ⟨Metric.ball_subset_closedBall hy, uIoc_subset_uIcc ht⟩
    · exact intervalIntegrable_const
    · refine ae_of_all _ fun t _ y _ => ?_
      exact (((hk.differentiable (by simp) (y - t)).hasDerivAt).comp_sub_const y t).mul_const (f t)
  have h2 : HasDerivAt (fun y => ∫ t in x..y, k (y - t) * f t) (k 0 * f x) x := by
    rw [hasDerivAt_iff_isLittleO, Asymptotics.isLittleO_iff]
    intro ε hε
    have hc : Continuous fun p : ℝ × ℝ => k (p.1 - p.2) * f p.2 := by fun_prop
    obtain ⟨δ, hδ, h3⟩ := Metric.continuousAt_iff.1 (hc.continuousAt (x := (x, x))) ε hε
    filter_upwards [Metric.ball_mem_nhds x hδ] with y hy
    rw [Metric.mem_ball, Real.dist_eq] at hy
    have e : (∫ t in x..y, k (y - t) * f t) - (∫ t in x..x, k (x - t) * f t) -
        (y - x) • (k 0 * f x) = ∫ t in x..y, (k (y - t) * f t - k 0 * f x) := by
      rw [intervalIntegral.integral_sub (hint y x y) intervalIntegrable_const,
        intervalIntegral.integral_const, intervalIntegral.integral_same, sub_zero]
    rw [e, Real.norm_eq_abs]
    refine intervalIntegral.norm_integral_le_of_norm_le_const fun t ht => ?_
    have ht' : |t - x| ≤ |y - x| := Set.abs_sub_left_of_mem_uIcc (uIoc_subset_uIcc ht)
    have := h3 (x := (y, t)) (by
      rw [Prod.dist_eq, max_lt_iff, Real.dist_eq, Real.dist_eq]
      exact ⟨hy, ht'.trans_lt hy⟩)
    rw [dist_eq_norm] at this
    simpa using this.le
  refine ((h2.add h1).congr_deriv (by rfl)).congr_of_eventuallyEq
    (Eventually.of_forall fun y => ?_)
  simp only [Pi.add_apply]
  rw [add_comm, intervalIntegral.integral_add_adjacent_intervals (hint y 0 x) (hint y x y)]

/-- Entry 128: the **causal convolution** `u(x) = ∫₀ˣ y(x - s) f(s) ds`. -/
noncomputable def causalConv (y f : ℝ → ℂ) (x : ℝ) : ℂ := ∫ s in (0 : ℝ)..x, y (x - s) * f s

/-- Entry 128, **solving the differential equation by convolution**: for `P` of degree `n + 1` with
impulse response `y`, and every continuous `f`, the function `u(x) = ∫₀ˣ y(x - s) f(s) ds` is of
class `C^{n+1}`, solves `P(d/dx) u = f` on `ℝ` with `u(0) = ⋯ = u⁽ⁿ⁾(0) = 0`, and it is the only
`C^{n+1}` function with these properties. -/
theorem causalConv_solves (hn : P.natDegree = n + 1) {y : ℝ → ℂ} (hy : IsImpulse P n y)
    {f : ℝ → ℂ} (hf : Continuous f) :
    (ContDiff ℝ (n + 1 : ℕ) (causalConv y f) ∧ (∀ x, pd P (causalConv y f) x = f x) ∧
      ∀ k ≤ n, iteratedDeriv k (causalConv y f) 0 = 0) ∧
    ∀ z : ℝ → ℂ, ContDiff ℝ (n + 1 : ℕ) z → (∀ x, pd P z x = f x) →
      (∀ k ≤ n, iteratedDeriv k z 0 = 0) → z = causalConv y f := by
  have ha := lead_ne hn
  have hc : ∀ k ≤ n + 1, Continuous (iteratedDeriv k y) := fun k hk =>
    hy.smooth.continuous_iteratedDeriv _ (by exact_mod_cast hk)
  have hV : ∀ k ≤ n, ∀ x, HasDerivAt (causalConv (iteratedDeriv k y) f)
      (iteratedDeriv k y 0 * f x + causalConv (iteratedDeriv (k + 1) y) f x) x := fun k hk x => by
    have := hasDerivAt_volterra (contDiff_iteratedDeriv hy.smooth hk) hf x
    rw [← iteratedDeriv_succ] at this
    exact this
  have h1 : ∀ k ≤ n, iteratedDeriv k (causalConv y f) = causalConv (iteratedDeriv k y) f := by
    intro k
    induction k with
    | zero => intro _; simp
    | succ k ih =>
      intro hk
      rw [iteratedDeriv_succ, ih (by omega)]
      funext x
      rw [(hV k (by omega) x).deriv, hy.init k (by omega), zero_mul, zero_add]
  have h2 : iteratedDeriv (n + 1) (causalConv y f) =
      fun x => P.leadingCoeff⁻¹ * f x + causalConv (iteratedDeriv (n + 1) y) f x := by
    rw [iteratedDeriv_succ, h1 n le_rfl]
    funext x
    rw [(hV n le_rfl x).deriv, hy.init_last]
  have hcont : Continuous (causalConv (iteratedDeriv (n + 1) y) f) := by
    have := hc (n + 1) le_rfl
    exact intervalIntegral.continuous_parametric_intervalIntegral_of_continuous
      (f := fun x s => iteratedDeriv (n + 1) y (x - s) * f s) (by fun_prop) continuous_id
  have hsm : ContDiff ℝ (n + 1 : ℕ) (causalConv y f) := by
    refine contDiff_iff_iteratedDeriv.2 ⟨fun m hm => ?_, fun m hm => ?_⟩
    · have hm' : m ≤ n + 1 := by exact_mod_cast hm
      rcases Nat.lt_or_ge n m with h | h
      · rw [show m = n + 1 by omega, h2]
        exact (continuous_const.mul hf).add hcont
      · rw [h1 m h]
        exact continuous_iff_continuousAt.2 fun x => (hV m h x).continuousAt
    · have hm' : m < n + 1 := by exact_mod_cast hm
      rw [h1 m (by omega)]
      exact fun x => (hV m (by omega) x).differentiableAt
  have heq : ∀ x, pd P (causalConv y f) x = f x := by
    intro x
    have h3 : ∑ k ∈ Finset.range (n + 1 + 1), P.coeff k * causalConv (iteratedDeriv k y) f x
        = 0 := by
      have hi : ∀ k ∈ Finset.range (n + 1 + 1), IntervalIntegrable
          (fun s => P.coeff k * (iteratedDeriv k y (x - s) * f s)) volume 0 x := fun k hk => by
        have := hc k (by have := Finset.mem_range.1 hk; omega)
        exact (by fun_prop : Continuous fun s =>
          P.coeff k * (iteratedDeriv k y (x - s) * f s)).intervalIntegrable _ _
      simp only [causalConv, ← intervalIntegral.integral_const_mul]
      rw [← intervalIntegral.integral_finsetSum hi]
      have h4 : ∀ s, ∑ k ∈ Finset.range (n + 1 + 1),
          P.coeff k * (iteratedDeriv k y (x - s) * f s) = 0 := fun s => by
        have := hy.eq_zero (x - s)
        rw [pd, hn] at this
        simp only [← mul_assoc]
        rw [← Finset.sum_mul, this, zero_mul]
      simp [h4]
    rw [pd, hn, Finset.sum_range_succ, h2, Finset.sum_congr rfl fun k hk => by
      rw [h1 k (by have := Finset.mem_range.1 hk; omega)]]
    rw [Finset.sum_range_succ] at h3
    have hl : P.coeff (n + 1) * (P.leadingCoeff⁻¹ * f x) = f x := by
      rw [show P.coeff (n + 1) = P.leadingCoeff by rw [leadingCoeff, hn]]; field_simp
    simp only
    linear_combination h3 + hl
  have hzero : ∀ k ≤ n, iteratedDeriv k (causalConv y f) 0 = 0 := fun k hk => by
    rw [h1 k hk]; simp [causalConv]
  refine ⟨⟨hsm, heq, hzero⟩, fun z hz hze hz0 => ?_⟩
  obtain ⟨w, -, hw⟩ := ODE.order_linear (E := ℂ) (n := n) isOpen_univ ordConnected_univ
    (a := fun k _ => cf P n k) (b := fun x => f x / P.leadingCoeff) (fun k => continuousOn_const)
    (hf.div_const _).continuousOn (mem_univ (0 : ℝ)) (fun _ => 0)
  have hS : ∀ v : ℝ → ℂ, ContDiff ℝ (n + 1 : ℕ) v → (∀ x, pd P v x = f x) →
      (∀ k ≤ n, iteratedDeriv k v 0 = 0) → EqOn v w univ := fun v hv hve hv0 =>
    hw v (fun k => hv0 k (Nat.lt_succ_iff.1 k.2)) fun t _ =>
      ⟨fun k hk => differentiable_iteratedDeriv hv hk t, (solves_iff hn t).2 (hve t)⟩
  funext x
  exact (hS z hz hze hz0 trivial).trans (hS _ hsm heq hzero trivial).symm

/-! ### The Laplace transform -/

/-- The **Laplace transform** `L(g)(p) = ∫₀^∞ e^{-pt} g(t) dt`, where `p` is complex. -/
noncomputable def laplace (g : ℝ → ℂ) (p : ℂ) : ℂ := ∫ t in Ioi (0 : ℝ), Complex.exp (-p * t) * g t

lemma norm_exp_mul (p : ℂ) (t : ℝ) : ‖Complex.exp (-p * t)‖ = Real.exp (-p.re * t) := by
  rw [Complex.norm_exp]; simp

lemma laplace_bound {g : ℝ → ℂ} {C K : ℝ} (hb : ∀ t, 0 ≤ t → ‖g t‖ ≤ C * Real.exp (K * t)) (p : ℂ)
    {t : ℝ} (ht : 0 ≤ t) :
    ‖Complex.exp (-p * t) * g t‖ ≤ C * Real.exp (-(p.re - K) * t) := by
  rw [norm_mul, norm_exp_mul]
  calc _ ≤ Real.exp (-p.re * t) * (C * Real.exp (K * t)) := by gcongr; exact hb t ht
    _ = C * (Real.exp (-p.re * t) * Real.exp (K * t)) := by ring
    _ = _ := by rw [← Real.exp_add]; congr 2; ring

/-- The Laplace integral of a continuous function of exponential type converges. -/
lemma integrableOn_laplace {g : ℝ → ℂ} {C K : ℝ} (hg : Continuous g)
    (hb : ∀ t, 0 ≤ t → ‖g t‖ ≤ C * Real.exp (K * t)) {p : ℂ} (hp : K < p.re) :
    IntegrableOn (fun t : ℝ => Complex.exp (-p * t) * g t) (Ioi 0) := by
  have h : IntegrableOn (fun t : ℝ => C * Real.exp (-(p.re - K) * t)) (Ioi 0) :=
    (exp_neg_integrableOn_Ioi 0 (by linarith)).const_mul C
  refine h.mono' (by fun_prop : Continuous fun t : ℝ =>
    Complex.exp (-p * t) * g t).aestronglyMeasurable ?_
  filter_upwards [ae_restrict_mem measurableSet_Ioi] with t ht
  exact laplace_bound hb p (le_of_lt ht)

/-- The Laplace transform of a derivative: `L(g')(p) = p L(g)(p) - g(0)`. -/
lemma laplace_deriv {g : ℝ → ℂ} {C K : ℝ} (hg : ContDiff ℝ 1 g)
    (hb : ∀ t, 0 ≤ t → ‖g t‖ ≤ C * Real.exp (K * t))
    (hb' : ∀ t, 0 ≤ t → ‖deriv g t‖ ≤ C * Real.exp (K * t)) {p : ℂ} (hp : K < p.re) :
    laplace (deriv g) p = p * laplace g p - g 0 := by
  have hi := integrableOn_laplace hg.continuous hb hp
  have hi' := integrableOn_laplace (hg.continuous_deriv (by simp)) hb' hp
  have hd : ∀ t ∈ Ici (0 : ℝ), HasDerivAt (fun t : ℝ => Complex.exp (-p * t) * g t)
      (-p * (Complex.exp (-p * t) * g t) + Complex.exp (-p * t) * deriv g t) t := by
    intro t _
    have h1 : HasDerivAt (fun t : ℝ => -p * (t : ℂ)) (-p) t := by
      simpa using (Complex.ofRealCLM.hasDerivAt (x := t)).const_mul (-p)
    refine (h1.cexp.mul (hg.differentiable (by simp) t).hasDerivAt).congr_deriv ?_
    ring
  have hlim : Tendsto (fun t : ℝ => Complex.exp (-p * t) * g t) atTop (𝓝 0) := by
    have h1 : Tendsto (fun t : ℝ => C * Real.exp (-(p.re - K) * t)) atTop (𝓝 0) := by
      have h2 : Tendsto (fun t : ℝ => -(p.re - K) * t) atTop atBot :=
        tendsto_id.const_mul_atTop_of_neg (by linarith)
      simpa using (Real.tendsto_exp_atBot.comp h2).const_mul C
    refine squeeze_zero_norm' ?_ h1
    filter_upwards [eventually_ge_atTop 0] with t ht using laplace_bound hb p ht
  have h := integral_Ioi_of_hasDerivAt_of_tendsto' hd ((hi.const_mul (-p)).add hi') hlim
  rw [integral_add (hi.const_mul (-p)) hi', integral_const_mul] at h
  simp only [Complex.ofReal_zero, mul_zero, Complex.exp_zero, one_mul, zero_sub] at h
  rw [laplace, laplace]
  linear_combination h

/-- The impulse response and its derivatives have at most exponential growth. -/
lemma exists_exp_bound (hn : P.natDegree = n + 1) {y : ℝ → ℂ} (hy : IsImpulse P n y) :
    ∃ C K : ℝ, ∀ k ≤ n + 1, ∀ t, 0 ≤ t → ‖iteratedDeriv k y t‖ ≤ C * Real.exp (K * t) := by
  set A := ODE.companionCLM (E := ℂ) (cf P n)
  set γ : ℝ → Fin (n + 1) → ℂ := fun t k => iteratedDeriv k y t with hγ
  have hS : ODE.SolvesOrder (fun _ x => ∑ k, cf P n k (x k)) univ y := fun t _ =>
    ⟨fun k hk => differentiable_iteratedDeriv hy.smooth hk t, by
      simpa using (solves_iff (f := fun _ => 0) hn t).2 (hy.eq_zero t)⟩
  have hd : ∀ t, HasDerivAt γ (A (γ t)) t := fun t => by
    have := hS.companion (mem_univ t)
    rwa [ODE.companion_homogeneous (fun k _ => cf P n k)] at this
  have hb : ∀ t, 0 ≤ t → ‖γ t‖ ≤ ‖γ 0‖ * Real.exp (‖A‖ * t) := fun t ht => by
    have := ODE.linear_bound (A := fun _ => A) (b := fun _ => 0) (γ := γ) (K := ‖A‖) (ε := 0)
      (a := 0) (c := t) (norm_nonneg _) le_rfl (fun _ _ => le_rfl) (fun _ _ => by simp)
      (d := t) ⟨ht, le_rfl⟩ (fun s _ => by simpa using hd s)
    rwa [gronwallBound_ε0, sub_zero] at this
  refine ⟨(1 + ‖A‖) * ‖γ 0‖, ‖A‖, fun k hk t ht => ?_⟩
  have h0 : 0 ≤ ‖γ 0‖ * Real.exp (‖A‖ * t) := by positivity
  rcases Nat.lt_or_ge n k with h | h
  · have hk' : k = n + 1 := by omega
    have h1 : iteratedDeriv k y t = A (γ t) ⟨n, by omega⟩ := by
      have := (hasDerivAt_pi.1 (hd t) ⟨n, by omega⟩).deriv
      rw [hk', iteratedDeriv_succ]; exact this
    rw [h1]
    calc _ ≤ ‖A (γ t)‖ := norm_le_pi_norm _ _
      _ ≤ ‖A‖ * ‖γ t‖ := A.le_opNorm _
      _ ≤ ‖A‖ * (‖γ 0‖ * Real.exp (‖A‖ * t)) := by gcongr; exact hb t ht
      _ ≤ _ := by nlinarith
  · calc _ ≤ ‖γ t‖ := norm_le_pi_norm (γ t) ⟨k, by omega⟩
      _ ≤ ‖γ 0‖ * Real.exp (‖A‖ * t) := hb t ht
      _ ≤ _ := by nlinarith [mul_nonneg (norm_nonneg A) h0]

/-- Entry 128, **the Laplace transform of the fundamental solution is `1 / P(p)`**: for `P` of
degree `n + 1` with impulse response `y` there is a real `K` such that, for every complex `p` with
`Re p > K`, the integral `L(E)(p) = ∫₀^∞ e^{-pt} y(t) dt` converges, `P(p) ≠ 0` and
`L(E)(p) = 1 / P(p)`. -/
theorem laplace_impulse (hn : P.natDegree = n + 1) {y : ℝ → ℂ} (hy : IsImpulse P n y) :
    ∃ K : ℝ, ∀ p : ℂ, K < p.re →
      IntegrableOn (fun t : ℝ => Complex.exp (-p * t) * y t) (Ioi 0) ∧ P.eval p ≠ 0 ∧
        laplace y p = (P.eval p)⁻¹ := by
  obtain ⟨C, K, hb⟩ := exists_exp_bound hn hy
  refine ⟨K, fun p hp => ?_⟩
  have hc : ∀ k ≤ n + 1, Continuous (iteratedDeriv k y) := fun k hk =>
    hy.smooth.continuous_iteratedDeriv _ (by exact_mod_cast hk)
  have step : ∀ k ≤ n, laplace (iteratedDeriv (k + 1) y) p =
      p * laplace (iteratedDeriv k y) p - iteratedDeriv k y 0 := fun k hk => by
    have h1 := hb (k + 1) (by omega)
    rw [iteratedDeriv_succ] at h1 ⊢
    exact laplace_deriv (contDiff_iteratedDeriv hy.smooth hk) (hb k (by omega)) h1 hp
  have hk : ∀ k ≤ n, laplace (iteratedDeriv k y) p = p ^ k * laplace y p := by
    intro k
    induction k with
    | zero => intro _; simp
    | succ k ih =>
      intro hk
      rw [step k (by omega), ih (by omega), hy.init k (by omega)]; ring
  have hlast := step n le_rfl
  rw [hk n le_rfl, hy.init_last] at hlast
  have hsum : ∑ k ∈ Finset.range (n + 1 + 1), P.coeff k * laplace (iteratedDeriv k y) p = 0 := by
    simp only [laplace, ← integral_const_mul]
    rw [← integral_finsetSum _ fun k hk => (integrableOn_laplace
      (hc k (by have := Finset.mem_range.1 hk; omega))
      (hb k (by have := Finset.mem_range.1 hk; omega)) hp).const_mul _]
    refine integral_eq_zero_of_ae (ae_of_all _ fun t => ?_)
    have h4 := hy.eq_zero t
    rw [pd, hn] at h4
    calc _ = Complex.exp (-p * t) * ∑ k ∈ Finset.range (n + 1 + 1),
          P.coeff k * iteratedDeriv k y t := by
          rw [Finset.mul_sum]; exact Finset.sum_congr rfl fun k _ => by ring
      _ = 0 := by rw [h4, mul_zero]
  have hP : P.eval p * laplace y p = 1 := by
    rw [Finset.sum_range_succ, hlast, Finset.sum_congr rfl fun k hk' => by
      rw [hk k (by have := Finset.mem_range.1 hk'; omega)]] at hsum
    rw [eval_eq_sum_range, hn, Finset.sum_range_succ, add_mul, Finset.sum_mul]
    have hl : P.coeff (n + 1) * P.leadingCoeff⁻¹ = 1 := by
      rw [show P.coeff (n + 1) = P.leadingCoeff by rw [leadingCoeff, hn]]
      exact mul_inv_cancel₀ (lead_ne hn)
    have h5 : ∑ k ∈ Finset.range (n + 1), P.coeff k * p ^ k * laplace y p =
        ∑ k ∈ Finset.range (n + 1), P.coeff k * (p ^ k * laplace y p) :=
      Finset.sum_congr rfl fun k _ => by ring
    rw [h5]
    linear_combination hsum + hl
  have h6 : P.eval p ≠ 0 := left_ne_zero_of_mul_eq_one hP
  refine ⟨by simpa using integrableOn_laplace (hc 0 (by omega)) (hb 0 (by omega)) hp, h6, ?_⟩
  exact eq_inv_of_mul_eq_one_right hP

/-- Entry 128, **the Laplace transform solves the equation**: let `P` have degree `n + 1` with impulse
response `y`, and let `f` be continuous with `‖f(t)‖ ≤ C e^{Kt}` for `t ≥ 0`. Then the solution
`u(x) = ∫₀ˣ y(x - s) f(s) ds` of `P(d/dx) u = f` with zero data at `0` satisfies, for `Re p` large,
`L(u)(p) = L(f)(p) / P(p)`; the integral defining `L(u)(p)` converges and `P(p) ≠ 0`. -/
theorem laplace_causalConv (hn : P.natDegree = n + 1) {y : ℝ → ℂ} (hy : IsImpulse P n y)
    {f : ℝ → ℂ} (hf : Continuous f) {C K : ℝ} (hb : ∀ t, 0 ≤ t → ‖f t‖ ≤ C * Real.exp (K * t)) :
    ∃ K' : ℝ, ∀ p : ℂ, K' < p.re →
      IntegrableOn (fun t : ℝ => Complex.exp (-p * t) * causalConv y f t) (Ioi 0) ∧
        P.eval p ≠ 0 ∧ laplace (causalConv y f) p = laplace f p / P.eval p := by
  obtain ⟨K₁, h₁⟩ := laplace_impulse hn hy
  refine ⟨max K K₁, fun p hp => ?_⟩
  obtain ⟨hiy, hP, hL⟩ := h₁ p ((le_max_right _ _).trans_lt hp)
  have hif := integrableOn_laplace hf hb ((le_max_left _ _).trans_lt hp)
  have e : ∀ x : ℝ, ∫ t in (0 : ℝ)..x, ContinuousLinearMap.mul ℝ ℂ (Complex.exp (-p * t) * f t)
      (Complex.exp (-p * ((x - t : ℝ) : ℂ)) * y (x - t)) =
      Complex.exp (-p * x) * causalConv y f x := fun x => by
    rw [causalConv, ← intervalIntegral.integral_const_mul]
    refine intervalIntegral.integral_congr fun t _ => ?_
    have h : Complex.exp (-p * x) =
        Complex.exp (-p * t) * Complex.exp (-p * ((x - t : ℝ) : ℂ)) := by
      rw [← Complex.exp_add]; congr 1; push_cast; ring
    simp only [ContinuousLinearMap.mul_apply', h]
    ring
  refine ⟨?_, hP, ?_⟩
  · have h := integrable_posConvolution hif hiy (ContinuousLinearMap.mul ℝ ℂ)
    rw [posConvolution, integrable_indicator_iff measurableSet_Ioi] at h
    exact h.congr (ae_of_all _ fun x => e x)
  · have h := integral_posConvolution hif hiy (ContinuousLinearMap.mul ℝ ℂ)
    simp only [e] at h
    rw [ContinuousLinearMap.mul_apply'] at h
    rw [laplace, h, div_eq_mul_inv, ← hL]
    rfl

end Undergrad.CauchyODE
