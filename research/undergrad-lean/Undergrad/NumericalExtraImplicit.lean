import Mathlib
import Undergrad.EulerOneStep

/-! # The implicit Euler method (entries 162-165) -/

namespace Undergrad.Euler

open Set Filter Topology Finset

section Implicit

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- `u` performs the first `N` steps of the **implicit Euler method** with step `h`:
`uₖ₊₁ = uₖ + h v(tₖ₊₁, uₖ₊₁)`, `tₖ = t₀ + k h`. -/
def IsImplicitEuler (v : ℝ → E → E) (t₀ h : ℝ) (N : ℕ) (u : ℕ → E) : Prop :=
  ∀ k < N, u (k + 1) = u k + h • v (t₀ + (k + 1) * h) (u (k + 1))

/-- The local error of the implicit Euler method along `y`. -/
def implicitError (v : ℝ → E → E) (y : ℝ → E) (t₀ h : ℝ) (k : ℕ) : E :=
  y (t₀ + (k + 1) * h) - (y (t₀ + k * h) + h • v (t₀ + (k + 1) * h) (y (t₀ + (k + 1) * h)))

/-- **Solvability of one implicit step**: if `f` is `K`-Lipschitz and `h K < 1`, the equation
`z = x + h f(z)` has exactly one solution. -/
theorem implicit_step [CompleteSpace E] {f : E → E} {K : NNReal} (hf : LipschitzWith K f) {h : ℝ}
    (hh : 0 ≤ h) (hK : h * K < 1) (x : E) : ∃! z, z = x + h • f z := by
  have hc : ContractingWith (h.toNNReal * K) fun z => x + h • f z := by
    refine ⟨?_, LipschitzWith.of_dist_le_mul fun a b => ?_⟩
    · rw [← NNReal.coe_lt_coe]; simpa [Real.coe_toNNReal _ hh] using hK
    · rw [dist_add_left, dist_smul₀, Real.norm_of_nonneg hh, NNReal.coe_mul,
        Real.coe_toNNReal _ hh, mul_assoc]
      exact mul_le_mul_of_nonneg_left (hf.dist_le_mul a b) hh
  exact ⟨hc.fixedPoint, hc.fixedPoint_isFixedPt.symm, fun z hz => hc.fixedPoint_unique hz.symm⟩

/-- **Existence and uniqueness of the implicit Euler sequence** for `h K < 1`. -/
theorem implicitEuler_existsUnique [CompleteSpace E] {v : ℝ → E → E} {K : NNReal} {t₀ h : ℝ}
    (hv : ∀ k : ℕ, LipschitzWith K (v (t₀ + (k + 1) * h))) (hh : 0 ≤ h) (hK : h * K < 1) (y₀ : E) :
    ∃! u : ℕ → E, u 0 = y₀ ∧ ∀ N, IsImplicitEuler v t₀ h N u := by
  choose s hs hu using fun (k : ℕ) (x : E) => implicit_step (hv k) hh hK x
  let u : ℕ → E := fun n => Nat.rec y₀ s n
  refine ⟨u, ⟨rfl, fun N k _ => hs k (u k)⟩, fun w hw => ?_⟩
  funext n
  induction n with
  | zero => exact hw.1
  | succ n ih =>
    refine hu n (u n) _ ?_
    have := hw.2 (n + 1) n (by omega)
    rwa [ih] at this

/-- Entry 163, **stability of the implicit Euler method**: for `h K < 1`, perturbations of the steps
and of the initial value are amplified by at most `(1 - h K)⁻ⁿ`. -/
theorem implicit_stability {v : ℝ → E → E} {K : NNReal} {t₀ h : ℝ} {N : ℕ}
    (hv : ∀ k < N, LipschitzWith K (v (t₀ + (k + 1) * h))) (hh : 0 ≤ h) (hK : h * K < 1)
    {u z ε : ℕ → E} (hu : IsImplicitEuler v t₀ h N u)
    (hz : ∀ k < N, z (k + 1) = z k + h • v (t₀ + (k + 1) * h) (z (k + 1)) + ε k) {n : ℕ}
    (hn : n ≤ N) :
    ‖z n - u n‖ ≤ ((1 - h * K)⁻¹) ^ n * (‖z 0 - u 0‖ + ∑ k ∈ range n, ‖ε k‖) := by
  have hq : 0 < 1 - h * K := by linarith
  have hq1 : 1 ≤ (1 - h * K)⁻¹ := (one_le_inv₀ hq).2 (by have := K.coe_nonneg; nlinarith)
  induction n with
  | zero => simp
  | succ n ih =>
    have ih := ih (by omega)
    have h1 : ‖z (n + 1) - u (n + 1)‖ ≤ ‖z n - u n‖ + h * K * ‖z (n + 1) - u (n + 1)‖ + ‖ε n‖ := by
      have e : z (n + 1) - u (n + 1) = (z n - u n) + h • (v (t₀ + (n + 1) * h) (z (n + 1)) -
          v (t₀ + (n + 1) * h) (u (n + 1))) + ε n := by
        conv_lhs => rw [hz n (by omega), hu n (by omega)]
        module
      conv_lhs => rw [e]
      refine (norm_add_le _ _).trans (add_le_add_left ((norm_add_le _ _).trans ?_) _)
      rw [norm_smul, Real.norm_of_nonneg hh, mul_assoc]
      have := mul_le_mul_of_nonneg_left ((hv n (by omega)).norm_sub_le (z (n + 1)) (u (n + 1))) hh
      linarith
    have h2 : ‖z (n + 1) - u (n + 1)‖ ≤ (1 - h * K)⁻¹ * (‖z n - u n‖ + ‖ε n‖) := by
      rw [inv_mul_eq_div, le_div_iff₀ hq]; linarith
    refine h2.trans ?_
    rw [pow_succ', mul_assoc]
    refine mul_le_mul_of_nonneg_left ?_ (by positivity)
    have h3 : ‖ε n‖ ≤ ((1 - h * K)⁻¹) ^ n * ‖ε n‖ :=
      le_mul_of_one_le_left (norm_nonneg _) (one_le_pow₀ hq1)
    rw [sum_range_succ, ← add_assoc, mul_add]
    linarith

lemma inv_one_sub_pow_le {x : ℝ} (h0 : 0 ≤ x) (hx : x ≤ 1 / 2) (n : ℕ) :
    ((1 - x)⁻¹) ^ n ≤ Real.exp (2 * (n * x)) := by
  have h1 : (1 - x)⁻¹ ≤ Real.exp (2 * x) := by
    refine le_trans ?_ (Real.add_one_le_exp (2 * x))
    rw [inv_le_iff_one_le_mul₀ (by linarith)]; nlinarith
  calc _ ≤ Real.exp (2 * x) ^ n := pow_le_pow_left₀ (inv_nonneg.2 (by linarith)) h1 n
    _ = _ := by rw [← Real.exp_natCast_mul]; congr 1; ring

/-- Stability and consistency give convergence: if each local error is at most `h δ` and
`h K ≤ 1/2`, the error at every node of `[t₀, T]` is at most `(T - t₀) exp (2 K (T - t₀)) δ`. -/
theorem implicit_error {v : ℝ → E → E} {y : ℝ → E} {K : NNReal} {t₀ T h δ : ℝ} {n : ℕ}
    {u : ℕ → E} (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t)) (hh : 0 ≤ h) (hK : h * K ≤ 1 / 2)
    (hδ : 0 ≤ δ) (hn : t₀ + n * h ≤ T) (hu : IsImplicitEuler v t₀ h n u) (hu0 : u 0 = y t₀)
    (hloc : ∀ k : ℕ, t₀ + (k + 1) * h ≤ T → ‖implicitError v y t₀ h k‖ ≤ h * δ) :
    ‖y (t₀ + n * h) - u n‖ ≤ (T - t₀) * Real.exp (2 * (K * (T - t₀))) * δ := by
  have hle : ∀ k < n, t₀ + ((k : ℝ) + 1) * h ≤ T := fun k hk => by
    have : ((k : ℝ) + 1) * h ≤ n * h := mul_le_mul_of_nonneg_right (by exact_mod_cast hk) hh
    linarith
  have hnh : 0 ≤ (n : ℝ) * h := by positivity
  have hs := implicit_stability (N := n) (z := fun k => y (t₀ + k * h))
    (ε := implicitError v y t₀ h) (fun k hk => hv _ ⟨by
      have : 0 ≤ ((k : ℝ) + 1) * h := by positivity
      linarith, hle k hk⟩) hh (by linarith) hu
    (fun k _ => by simp only [implicitError]; push_cast; abel) le_rfl
  simp only [Nat.cast_zero, zero_mul, add_zero, hu0, sub_self, norm_zero, zero_add] at hs
  have hsum : ∑ k ∈ range n, ‖implicitError v y t₀ h k‖ ≤ n * (h * δ) :=
    (Finset.sum_le_sum fun k hk => hloc k (hle k (Finset.mem_range.1 hk))).trans_eq (by simp)
  have hexp : ((1 - h * K)⁻¹) ^ n ≤ Real.exp (2 * (K * (T - t₀))) := by
    refine (inv_one_sub_pow_le (by positivity) hK n).trans (Real.exp_le_exp.2 ?_)
    have := mul_le_mul_of_nonneg_left (show n * h ≤ T - t₀ by linarith) K.coe_nonneg
    linarith
  calc _ ≤ _ := hs
    _ ≤ Real.exp (2 * (K * (T - t₀))) * (n * (h * δ)) :=
      mul_le_mul hexp hsum (Finset.sum_nonneg fun _ _ => norm_nonneg _) (Real.exp_pos _).le
    _ = (n * h) * (Real.exp (2 * (K * (T - t₀))) * δ) := by ring
    _ ≤ (T - t₀) * (Real.exp (2 * (K * (T - t₀))) * δ) :=
      mul_le_mul_of_nonneg_right (by linarith) (by positivity)
    _ = _ := by ring

/-- The local error in terms of the oscillation of `y'` on the step. -/
lemma implicitError_le {v : ℝ → E → E} {y : ℝ → E} {t₀ T h δ : ℝ} (hh : 0 ≤ h)
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t) {k : ℕ}
    (hk : t₀ + (k + 1) * h ≤ T)
    (hδ : ∀ s ∈ Icc t₀ T, ∀ t ∈ Icc t₀ T, |s - t| ≤ h → ‖v s (y s) - v t (y t)‖ ≤ δ) :
    ‖implicitError v y t₀ h k‖ ≤ h * δ := by
  set c := t₀ + k * h with hc
  have hkh : 0 ≤ (k : ℝ) * h := by positivity
  have hch : t₀ + (k + 1) * h = c + h := by rw [hc]; ring
  rw [hch] at hk
  have hsub : Icc c (c + h) ⊆ Icc t₀ T := Icc_subset_Icc (by linarith) hk
  have hem : c + h ∈ Icc c (c + h) := ⟨by linarith, le_rfl⟩
  set a := v (c + h) (y (c + h))
  have := integrate_bound (F := fun t => y t - y c - (t - c) • a) (F' := fun t => v t (y t) - a)
    (A := δ) (c := c) (d := c + h) 0 (by simp) (fun s hs => by
      have h4 : HasDerivWithinAt (fun t : ℝ => (t - c) • a) a (Icc c (c + h)) s := by
        simpa using (((hasDerivAt_id s).sub_const c).smul_const a).hasDerivWithinAt
      exact (((hy s (hsub hs)).mono hsub).sub_const (y c)).sub h4)
    (fun s hs => by
      simpa using hδ s (hsub hs) (c + h) (hsub hem)
        (abs_le.2 ⟨by linarith [hs.1], by linarith [hs.2]⟩)) (c + h) hem
  simp only [add_sub_cancel_left] at this
  rw [implicitError, hch, ← hc, ← sub_sub]
  refine this.trans_eq ?_
  simp [mul_comm]

/-- Entry 162, **consistency of the implicit Euler method**: along a solution with continuous
derivative the local error is `o(h)`, uniformly in the step number. -/
theorem implicit_consistent {v : ℝ → E → E} {y : ℝ → E} {t₀ T : ℝ}
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hc : ContinuousOn (fun t => v t (y t)) (Icc t₀ T)) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ h, 0 ≤ h → h < δ → ∀ k : ℕ, t₀ + (k + 1) * h ≤ T →
      ‖implicitError v y t₀ h k‖ ≤ h * ε := by
  obtain ⟨δ, hδ, hu⟩ := Metric.uniformContinuousOn_iff.1
    (isCompact_Icc.uniformContinuousOn_of_continuous hc) ε hε
  refine ⟨δ, hδ, fun h hh hlt k hk => implicitError_le hh hy hk fun s hs t ht hst => ?_⟩
  have := (hu s hs t ht (by rw [Real.dist_eq]; exact hst.trans_lt hlt)).le
  rwa [dist_eq_norm] at this

/-- Entry 164, **convergence of the implicit Euler method**: for `v` Lipschitz in space and a
solution `y` with continuous derivative on `[t₀, T]`, the errors at all nodes tend to `0` with the
step, uniformly. -/
theorem implicit_convergence {v : ℝ → E → E} {y : ℝ → E} {K : NNReal} {t₀ T : ℝ}
    (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t))
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hc : ContinuousOn (fun t => v t (y t)) (Icc t₀ T)) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ h, 0 ≤ h → h < δ → ∀ (n : ℕ) (u : ℕ → E), t₀ + n * h ≤ T →
      IsImplicitEuler v t₀ h n u → u 0 = y t₀ → ‖y (t₀ + n * h) - u n‖ ≤ ε := by
  set B := |T - t₀| * Real.exp (2 * (K * (T - t₀)))
  have hB : 0 ≤ B := by positivity
  obtain ⟨δ, hδ, h1⟩ := implicit_consistent hy hc (ε := ε / (B + 1)) (by positivity)
  refine ⟨min δ (1 / (2 * (K + 1))), by positivity, fun h hh hlt n u hn hu hu0 => ?_⟩
  have h2 : h * K ≤ 1 / 2 := by
    have h3 := (hlt.trans_le (min_le_right _ _)).le
    rw [le_div_iff₀ (by positivity)] at h3
    nlinarith [K.coe_nonneg]
  have h4 := implicit_error hv hh h2 (by positivity) hn hu hu0
    (h1 h hh (hlt.trans_le (min_le_left _ _)))
  refine h4.trans ?_
  have h5 : (T - t₀) * Real.exp (2 * (K * (T - t₀))) ≤ B :=
    mul_le_mul_of_nonneg_right (le_abs_self _) (Real.exp_pos _).le
  refine (mul_le_mul_of_nonneg_right h5 (by positivity)).trans ?_
  rw [← mul_div_assoc, div_le_iff₀ (by positivity)]; nlinarith

/-- Entry 165: the **implicit Euler method has order one**: if `t ↦ v(t, y(t)) = y'(t)` is
`M`-Lipschitz and `h K ≤ 1/2`, the error at every node of `[t₀, T]` is at most
`(T - t₀) exp (2 K (T - t₀)) M h`. -/
theorem implicit_order {v : ℝ → E → E} {y : ℝ → E} {K : NNReal} {t₀ T h M : ℝ} {n : ℕ} {u : ℕ → E}
    (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t)) (hh : 0 ≤ h) (hK : h * K ≤ 1 / 2) (hM0 : 0 ≤ M)
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hM : ∀ s ∈ Icc t₀ T, ∀ t ∈ Icc t₀ T, ‖v s (y s) - v t (y t)‖ ≤ M * |s - t|)
    (hn : t₀ + n * h ≤ T) (hu : IsImplicitEuler v t₀ h n u) (hu0 : u 0 = y t₀) :
    ‖y (t₀ + n * h) - u n‖ ≤ (T - t₀) * Real.exp (2 * (K * (T - t₀))) * M * h := by
  refine (implicit_error hv hh hK (by positivity) hn hu hu0 fun k hk =>
    implicitError_le (δ := M * h) hh hy hk fun s hs t ht hst =>
      (hM s hs t ht).trans (mul_le_mul_of_nonneg_left hst hM0)).trans_eq (by ring)

/-- Entry 165, the order is not better than one: for `y' = 2t`, `y(0) = 0`, the implicit Euler
method with step `1/n` has error exactly `-1/n` at `t = 1`. -/
theorem implicit_order_sharp {n : ℕ} (hn : 0 < n) {u : ℕ → ℝ}
    (hu : IsImplicitEuler (fun t _ => 2 * t) 0 (1 / (n : ℝ)) n u) (hu0 : u 0 = 0) :
    (1 : ℝ) ^ 2 - u n = -(1 / n) := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  have key : ∀ k ≤ n, u k = (1 / (n : ℝ)) ^ 2 * (k * (k + 1)) := fun k => by
    induction k with
    | zero => simp [hu0]
    | succ k ih =>
      intro hk
      rw [hu k (by omega), ih (by omega)]; push_cast; simp only [smul_eq_mul]; ring
  rw [key n le_rfl]; field_simp; ring

/-! ### A-stability -/

/-- For `y' = λ y` the implicit Euler sequence is `uₙ = (1 - hλ)⁻ⁿ u₀`, if `hλ ≠ 1`. -/
theorem implicit_linear {l : ℂ} {h : ℝ} (hl : 1 - h * l ≠ 0) {N : ℕ} {u : ℕ → ℂ} :
    IsImplicitEuler (fun _ x => l * x) 0 h N u ↔ ∀ k ≤ N, u k = ((1 - h * l)⁻¹) ^ k * u 0 := by
  have hs : ∀ a b : ℂ, a = b + h • (l * a) ↔ a = (1 - h * l)⁻¹ * b := fun a b => by
    rw [eq_inv_mul_iff_mul_eq₀ hl, Complex.real_smul]
    constructor <;> intro H <;> linear_combination H
  constructor
  · intro hu k
    induction k with
    | zero => simp
    | succ k ih => intro hk; rw [(hs _ _).1 (hu k (by omega)), ih (by omega), pow_succ']; ring
  · intro hu k hk
    refine (hs _ _).2 ?_
    rw [hu (k + 1) (by omega), hu k (by omega), pow_succ']; ring

lemma one_lt_norm_one_sub {l : ℂ} (hl : l.re < 0) {h : ℝ} (hh : 0 < h) : 1 < ‖1 - h * l‖ := by
  refine lt_of_lt_of_le ?_ (Complex.re_le_norm _)
  simp only [Complex.sub_re, Complex.one_re, Complex.re_ofReal_mul]
  nlinarith

/-- Entry 163, **A-stability of the implicit Euler method**: for `y' = λ y` with `Re λ < 0`, and for
every step `h > 0`, every implicit Euler sequence tends to `0`, and its modulus is nonincreasing. -/
theorem implicit_A_stable {l : ℂ} (hl : l.re < 0) {h : ℝ} (hh : 0 < h) {u : ℕ → ℂ}
    (hu : ∀ N, IsImplicitEuler (fun _ x => l * x) 0 h N u) :
    Tendsto u atTop (𝓝 0) ∧ Antitone fun n => ‖u n‖ := by
  have h1 := one_lt_norm_one_sub hl hh
  have h0 : 1 - (h : ℂ) * l ≠ 0 := norm_pos_iff.1 (by linarith)
  have h2 : ‖(1 - (h : ℂ) * l)⁻¹‖ < 1 := by rw [norm_inv]; exact inv_lt_one_of_one_lt₀ h1
  have e : ∀ n, u n = ((1 - h * l)⁻¹) ^ n * u 0 := fun n => (implicit_linear h0).1 (hu n) n le_rfl
  constructor
  · rw [funext e]
    simpa using (tendsto_pow_atTop_nhds_zero_of_norm_lt_one h2).mul_const (u 0)
  · refine antitone_nat_of_succ_le fun n => ?_
    rw [e (n + 1), e n, pow_succ', mul_assoc, norm_mul _ (_ * _)]
    exact mul_le_of_le_one_left (norm_nonneg _) h2.le

/-- The explicit Euler method is not A-stable: for `y' = -y`, `y(0) = 1` and `h = 3` its values are
`(-2)ⁿ`, which are unbounded. -/
theorem euler_not_A_stable (n : ℕ) :
    euler (fun _ x : ℝ => -x) 0 3 (1 : ℝ) n = (-2) ^ n := by
  induction n with
  | zero => simp [euler]
  | succ n ih => rw [euler, ih, pow_succ]; simp only [smul_eq_mul]; ring

/-- **Existence of the first `N` steps of the implicit Euler method** for `h K < 1`, with conditions on the field
at the nodes `t₁, …, t_N` only. -/
theorem implicitEuler_exists [CompleteSpace E]
    {v : ℝ → E → E} {K : NNReal} {t₀ h : ℝ} (hh : 0 ≤ h) (hK : h * K < 1) (y₀ : E) (N : ℕ)
    (hv : ∀ k < N, LipschitzWith K (v (t₀ + (k + 1) * h))) :
    ∃ u : ℕ → E, u 0 = y₀ ∧ IsImplicitEuler v t₀ h N u := by
  induction N with
  | zero => exact ⟨fun _ => y₀, rfl, fun k hk => absurd hk (by omega)⟩
  | succ N ih =>
    obtain ⟨u, h0, hu⟩ := ih fun k hk => hv k (by omega)
    obtain ⟨z, hz, -⟩ := implicit_step (hv N (by omega)) hh hK (u N)
    refine ⟨Function.update u (N+1) z, by simp [h0], fun k hk => ?_⟩
    rcases Nat.lt_succ_iff_lt_or_eq.1 hk with h1 | rfl
    · rw [Function.update_of_ne (by omega), Function.update_of_ne (by omega)]; exact hu k h1
    · rw [Function.update_self, Function.update_of_ne (by omega)]; exact hz

end Implicit

end Undergrad.Euler
