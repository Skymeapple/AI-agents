import Mathlib.Analysis.Calculus.ContDiff.Deriv
import Mathlib.Analysis.Calculus.IteratedDeriv.Lemmas
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.MeanInequalities
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.Complex.RealDeriv
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-!
# The Denjoy–Carleman theorem

For a logarithmically convex sequence `M` the class of the smooth functions on `ℝ` with `‖f⁽ⁿ⁾‖ ≤ A Bⁿ Mₙ` is quasi-analytic if and only if
`∑ Mₙ / Mₙ₊₁ = ∞`, and if and only if `∑ Mₙ ^ (-1/n) = ∞`.

* Divergence implies quasi-analyticity: the argument of Bang. If all quotients `‖f⁽ⁿ⁾(x)‖ / (eⁿ Mₙ)` are at most `e ^ (-(K + 1))`, then they stay below
  `e ^ (-K)` on an interval of the length `M_K / (e M_{K+1})` to the right of `x`.
* Convergence gives a nonzero flat function: a ramp is averaged over intervals of the lengths `Mₙ / Mₙ₊₁`.
* The two series are compared by Carleman's inequality.
-/

set_option autoImplicit false

open Filter Topology Set MeasureTheory
open scoped ContDiff

namespace Thousand.DenjoyCarleman

/-- `f` belongs to the class `C{M}`: it is smooth on `ℝ` and `‖f⁽ⁿ⁾(x)‖ ≤ A Bⁿ Mₙ` for all `n` and `x`, with constants `A` and `B` that may depend
on `f`. -/
def InClass (M : ℕ → ℝ) (f : ℝ → ℂ) : Prop := ContDiff ℝ ∞ f ∧ ∃ A B : ℝ, ∀ n x, ‖iteratedDeriv n f x‖ ≤ A * B ^ n * M n

/-- The class `C{M}` is quasi-analytic: a function of the class whose derivatives all vanish at some point is zero. -/
def QuasiAnalytic (M : ℕ → ℝ) : Prop := ∀ f, InClass M f → ∀ x₀, (∀ n, iteratedDeriv n f x₀ = 0) → f = 0

/-! ### Divergence implies quasi-analyticity -/

theorem hasDerivAt_iteratedDeriv {f : ℝ → ℂ} (hf : ContDiff ℝ ∞ f) (n : ℕ) (x : ℝ) :
    HasDerivAt (iteratedDeriv n f) (iteratedDeriv (n + 1) f x) x := by
  rw [iteratedDeriv_succ]
  exact ((hf.differentiable_iteratedDeriv n (by exact_mod_cast ENat.coe_lt_top n)) x).hasDerivAt

/-- A bound for a function from bounds for its derivatives at one point and a global bound for the last derivative. -/
theorem exp_bound {f : ℝ → ℂ} (hf : ContDiff ℝ ∞ f) {b : ℝ} (hb : 0 ≤ b) (x : ℝ) (k : ℕ) : ∀ (n : ℕ) (c : ℝ), 0 ≤ c →
    (∀ i < k, ‖iteratedDeriv (n + i) f x‖ ≤ c * b ^ i) → (∀ y, ‖iteratedDeriv (n + k) f y‖ ≤ c * b ^ k) →
    ∀ h, 0 ≤ h → ‖iteratedDeriv n f (x + h)‖ ≤ c * Real.exp (b * h) := by
  induction k with
  | zero =>
    intro n c hc _ h2 h hh
    have h3 := h2 (x + h)
    rw [add_zero, pow_zero, mul_one] at h3
    exact h3.trans (le_mul_of_one_le_right hc (Real.one_le_exp (by positivity)))
  | succ k ih =>
    intro n c hc h1 h2 h hh
    have h3 : ∀ t, 0 ≤ t → ‖iteratedDeriv (n + 1) f (x + t)‖ ≤ c * b * Real.exp (b * t) := by
      refine ih (n + 1) (c * b) (by positivity) (fun i hi => ?_) fun y => ?_
      · have := h1 (i + 1) (by omega)
        rw [show n + (i + 1) = n + 1 + i by ring, pow_succ'] at this
        rwa [mul_assoc]
      · have := h2 y
        rw [show n + (k + 1) = n + 1 + k by ring, pow_succ'] at this
        rwa [mul_assoc]
    have h4 (t : ℝ) : HasDerivAt (fun t => iteratedDeriv n f (x + t)) (iteratedDeriv (n + 1) f (x + t)) t :=
      (hasDerivAt_iteratedDeriv hf n (x + t)).comp_const_add x t
    have h5 (t : ℝ) : HasDerivAt (fun t => c * Real.exp (b * t)) (c * b * Real.exp (b * t)) t := by
      have := (HasDerivAt.exp ((hasDerivAt_id t).const_mul b)).const_mul c
      exact this.congr_deriv (by change c * (Real.exp (b * t) * (b * 1)) = _; ring)
    refine image_norm_le_of_norm_deriv_right_le_deriv_boundary' (f := fun t => iteratedDeriv n f (x + t)) (a := 0) (b := h)
      (fun t _ => (h4 t).continuousAt.continuousWithinAt) (fun t _ => (h4 t).hasDerivWithinAt) ?_
      (fun t _ => (h5 t).continuousAt.continuousWithinAt) (fun t _ => (h5 t).hasDerivWithinAt) (fun t ht => h3 t ht.1) ⟨hh, le_rfl⟩
    have := h1 0 (Nat.succ_pos _)
    simpa using this

section
variable {M : ℕ → ℝ} (hM : ∀ n, 0 < M n) (hlc : ∀ n, M (n + 1) ^ 2 ≤ M n * M (n + 2))
include hM hlc

/-- The quotients `M (n + 1) / M n` increase. -/
theorem ratio_mono : Monotone fun n => M (n + 1) / M n := monotone_nat_of_le_succ fun n => by
  rw [div_le_div_iff₀ (hM _) (hM _)]
  have := hlc n
  nlinarith

theorem le_ratio_pow (n i : ℕ) : ∀ K, n + i ≤ K + 1 → M (n + i) ≤ M n * (M (K + 1) / M K) ^ i := by
  induction i with
  | zero => intro K _; simp
  | succ i ih =>
    intro K hK
    have h1 := ih K (by omega)
    have h2 := ratio_mono hM hlc (show n + i ≤ K by omega)
    have h3 : M (n + (i + 1)) = M (n + i) * (M (n + i + 1) / M (n + i)) := by rw [mul_div_cancel₀ _ (hM _).ne']; rfl
    rw [h3, pow_succ, ← mul_assoc]
    exact mul_le_mul h1 h2 (div_pos (hM _) (hM _)).le (mul_pos (hM _) (pow_pos (div_pos (hM _) (hM _)) _)).le

/-- One step of Bang's argument. -/
theorem bang_step {f : ℝ → ℂ} (hf : ContDiff ℝ ∞ f) (hfM : ∀ n x, ‖iteratedDeriv n f x‖ ≤ M n) {K : ℕ} {x h : ℝ}
    (hx : ∀ n, ‖iteratedDeriv n f x‖ ≤ Real.exp (-(K + 1 : ℕ)) * (Real.exp 1 ^ n * M n)) (hh : 0 ≤ h)
    (hh' : h ≤ M K / M (K + 1) / Real.exp 1) (n : ℕ) :
    ‖iteratedDeriv n f (x + h)‖ ≤ Real.exp (-(K : ℕ)) * (Real.exp 1 ^ n * M n) := by
  have he := Real.exp_pos 1
  have hr : 0 < M (K + 1) / M K := div_pos (hM _) (hM _)
  have hcancel : Real.exp (-(K + 1 : ℕ)) * Real.exp 1 ^ (K + 1) = 1 := by
    rw [← Real.exp_nat_mul, ← Real.exp_add]; simp
  rcases le_or_gt (K + 1) n with hn | hn
  · refine (hfM n _).trans ?_
    rw [← mul_assoc]
    refine le_mul_of_one_le_left (hM n).le ?_
    rw [← Real.exp_nat_mul, ← Real.exp_add]
    refine Real.one_le_exp ?_
    have : (K : ℝ) + 1 ≤ n := by exact_mod_cast hn
    linarith
  · obtain ⟨k, hk⟩ := Nat.exists_eq_add_of_le hn.le
    have h1 := exp_bound hf (b := Real.exp 1 * (M (K + 1) / M K)) (by positivity) x k n (Real.exp (-(K + 1 : ℕ)) * (Real.exp 1 ^ n * M n))
      (by have := hM n; positivity) (fun i hi => ?_) (fun y => ?_) h hh
    · refine h1.trans ?_
      have h2 : Real.exp 1 * (M (K + 1) / M K) * h ≤ 1 := by
        calc Real.exp 1 * (M (K + 1) / M K) * h ≤ Real.exp 1 * (M (K + 1) / M K) * (M K / M (K + 1) / Real.exp 1) := by gcongr
          _ = 1 := by have := (hM K).ne'; have := (hM (K + 1)).ne'; field_simp
      have h3 : Real.exp (-(K : ℕ)) = Real.exp (-(K + 1 : ℕ)) * Real.exp 1 := by rw [← Real.exp_add]; congr 1; push_cast; ring
      have h4 : 0 ≤ Real.exp (-(K + 1 : ℕ)) * (Real.exp 1 ^ n * M n) := by have := hM n; positivity
      calc _ ≤ Real.exp (-(K + 1 : ℕ)) * (Real.exp 1 ^ n * M n) * Real.exp 1 := mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 h2) h4
        _ = _ := by rw [h3]; ring
    · refine (hx (n + i)).trans ?_
      have h2 := le_ratio_pow hM hlc n i K (by omega)
      calc Real.exp (-(K + 1 : ℕ)) * (Real.exp 1 ^ (n + i) * M (n + i))
          ≤ Real.exp (-(K + 1 : ℕ)) * (Real.exp 1 ^ (n + i) * (M n * (M (K + 1) / M K) ^ i)) := by gcongr
        _ = _ := by rw [pow_add, mul_pow]; ring
    · refine (hfM (n + k) y).trans ?_
      have h2 := le_ratio_pow hM hlc n k K (by omega)
      refine h2.trans (le_of_eq ?_)
      calc M n * (M (K + 1) / M K) ^ k = (Real.exp (-(K + 1 : ℕ)) * Real.exp 1 ^ (K + 1)) * (M n * (M (K + 1) / M K) ^ k) := by
            rw [hcancel, one_mul]
        _ = _ := by rw [hk, pow_add, mul_pow]; ring

/-- The divergence of the series forces a flat function to vanish on the right. -/
theorem bang {f : ℝ → ℂ} (hf : ContDiff ℝ ∞ f) (hfM : ∀ n x, ‖iteratedDeriv n f x‖ ≤ M n) (hdiv : ¬Summable fun n => M n / M (n + 1)) {x₀ : ℝ}
    (h0 : ∀ n, iteratedDeriv n f x₀ = 0) {t : ℝ} (ht : 0 ≤ t) : f (x₀ + t) = 0 := by
  have he := Real.exp_pos 1
  let l : ℕ → ℝ := fun n => M n / M (n + 1) / Real.exp 1
  have hl (n : ℕ) : 0 ≤ l n := by have := hM n; have := hM (n + 1); positivity
  have hldiv : ¬Summable l := fun h => hdiv ((h.mul_right (Real.exp 1)).congr fun n => div_mul_cancel₀ _ he.ne')
  have key (N : ℕ) : ∀ K ≤ N, ∀ s, 0 ≤ s → s ≤ ∑ i ∈ Finset.Ico K N, l i → ∀ n,
      ‖iteratedDeriv n f (x₀ + s)‖ ≤ Real.exp (-(K : ℕ)) * (Real.exp 1 ^ n * M n) := by
    intro K hK
    induction hK using Nat.decreasingInduction with
    | self =>
      intro s hs hs' n
      have : s = 0 := le_antisymm (by simpa using hs') hs
      rw [this, add_zero, h0, norm_zero]; have := hM n; positivity
    | of_succ K hK ih =>
      intro s hs hs' n
      rw [Finset.sum_eq_sum_Ico_succ_bot hK] at hs'
      have hS : 0 ≤ ∑ i ∈ Finset.Ico (K + 1) N, l i := Finset.sum_nonneg fun i _ => hl i
      set s' := min s (∑ i ∈ Finset.Ico (K + 1) N, l i) with hs'def
      have e : x₀ + s = x₀ + s' + (s - s') := by ring
      rw [e]
      refine bang_step hM hlc hf hfM (ih s' (le_min hs hS) (min_le_right _ _)) (sub_nonneg.2 (min_le_left _ _)) ?_ n
      change s - s' ≤ l K
      rcases min_choice s (∑ i ∈ Finset.Ico (K + 1) N, l i) with h | h
      · rw [hs'def, h, sub_self]; exact hl K
      · rw [hs'def, h]; linarith
  have h1 (K : ℕ) : ‖f (x₀ + t)‖ ≤ Real.exp (-(K : ℕ)) * M 0 := by
    have h2 : ¬Summable fun i => l (i + K) := fun h => hldiv ((summable_nat_add_iff K).1 h)
    have h3 := (not_summable_iff_tendsto_nat_atTop_of_nonneg fun i => hl (i + K)).1 h2
    obtain ⟨N, hN⟩ := (h3.eventually_ge_atTop t).exists
    have h4 := key (K + N) K (by omega) t ht (by
      rw [Finset.sum_Ico_eq_sum_range, Nat.add_sub_cancel_left]
      simpa only [add_comm K] using hN) 0
    simpa using h4
  have h2 : Tendsto (fun K : ℕ => Real.exp (-(K : ℕ)) * M 0) atTop (𝓝 (0 * M 0)) :=
    (Real.tendsto_exp_neg_atTop_nhds_zero.comp tendsto_natCast_atTop_atTop).mul_const _
  rw [zero_mul] at h2
  exact norm_le_zero_iff.1 (ge_of_tendsto' h2 h1)

theorem quasiAnalytic_of_not_summable (hdiv : ¬Summable fun n => M n / M (n + 1)) : QuasiAnalytic M := by
  rintro f ⟨hf, A, B, hAB⟩ x₀ h0
  let M' : ℕ → ℝ := fun n => (|A| + 1) * (|B| + 1) ^ n * M n
  have hB : 0 < |B| + 1 := by positivity
  have hM' (n : ℕ) : 0 < M' n := by have := hM n; positivity
  have hlc' (n : ℕ) : M' (n + 1) ^ 2 ≤ M' n * M' (n + 2) := by
    have e1 : M' (n + 1) ^ 2 = ((|A| + 1) * (|B| + 1) ^ (n + 1)) ^ 2 * M (n + 1) ^ 2 := by simp only [M']; ring
    have e2 : M' n * M' (n + 2) = ((|A| + 1) * (|B| + 1) ^ (n + 1)) ^ 2 * (M n * M (n + 2)) := by simp only [M']; ring
    rw [e1, e2]; exact mul_le_mul_of_nonneg_left (hlc n) (sq_nonneg _)
  have hdiv' : ¬Summable fun n => M' n / M' (n + 1) := fun h => hdiv ((h.mul_right (|B| + 1)).congr fun n => by
    have := (hM (n + 1)).ne'
    have : |A| + 1 ≠ 0 := by positivity
    simp only [M', pow_succ]; field_simp)
  have hle (n : ℕ) (x : ℝ) : ‖iteratedDeriv n f x‖ ≤ M' n := by
    refine (hAB n x).trans (mul_le_mul_of_nonneg_right ?_ (hM n).le)
    refine (le_abs_self _).trans ?_
    rw [abs_mul, abs_pow]
    exact mul_le_mul (by linarith) (pow_le_pow_left₀ (abs_nonneg _) (by linarith) n) (by positivity) (by positivity)
  -- to the left: reflection
  let g : ℝ → ℂ := fun x => f (-x)
  have hg : ContDiff ℝ ∞ g := hf.comp contDiff_neg
  have hgn (n : ℕ) (x : ℝ) : iteratedDeriv n g x = (-1 : ℝ) ^ n • iteratedDeriv n f (-x) := iteratedDeriv_comp_neg n f x
  have hgM (n : ℕ) (x : ℝ) : ‖iteratedDeriv n g x‖ ≤ M' n := by
    rw [hgn, norm_smul, norm_pow, norm_neg, norm_one, one_pow, one_mul]; exact hle n _
  funext x
  rcases le_total x₀ x with h | h
  · have := bang hM' hlc' hf hle hdiv' h0 (sub_nonneg.2 h)
    rwa [add_sub_cancel] at this
  · have := bang hM' hlc' hg hgM hdiv' (x₀ := -x₀) (fun n => by rw [hgn, neg_neg, h0, smul_zero]) (sub_nonneg.2 h)
    simp only [g] at this
    rwa [show -(-x₀ + (x₀ - x)) = x by ring] at this

end

/-! ### Averages -/

/-- The average of `f` over `[x - a, x]`. -/
noncomputable def avg (a : ℝ) (f : ℝ → ℝ) (x : ℝ) : ℝ := a⁻¹ * ∫ t in (x - a)..x, f t

theorem avg_const_bounds {a : ℝ} (ha : 0 < a) {f : ℝ → ℝ} (hf : Continuous f) {x c d : ℝ} (h : ∀ t ∈ Icc (x - a) x, c ≤ f t ∧ f t ≤ d) :
    c ≤ avg a f x ∧ avg a f x ≤ d := by
  have hxa : x - a ≤ x := by linarith
  have e (c : ℝ) : ∫ _ in (x - a)..x, c = a * c := by simp
  have h1 := intervalIntegral.integral_mono_on hxa (continuous_const.intervalIntegrable (μ := volume) _ _) (hf.intervalIntegrable _ _) fun t ht => (h t ht).1
  have h2 := intervalIntegral.integral_mono_on hxa (hf.intervalIntegrable _ _) (continuous_const.intervalIntegrable (μ := volume) _ _) fun t ht => (h t ht).2
  rw [e] at h1 h2
  constructor
  · rw [avg, inv_mul_eq_div, le_div_iff₀ ha]; linarith
  · rw [avg, inv_mul_eq_div, div_le_iff₀ ha]; linarith

theorem avg_sub (a : ℝ) {f g : ℝ → ℝ} (hf : Continuous f) (hg : Continuous g) (x : ℝ) : avg a f x - avg a g x = avg a (fun t => f t - g t) x := by
  simp only [avg]; rw [intervalIntegral.integral_sub (hf.intervalIntegrable _ _) (hg.intervalIntegrable _ _), mul_sub]

theorem abs_avg_sub_le {a : ℝ} (ha : 0 < a) {f g : ℝ → ℝ} (hf : Continuous f) (hg : Continuous g) {c : ℝ} (h : ∀ t, |f t - g t| ≤ c) (x : ℝ) :
    |avg a f x - avg a g x| ≤ c := by
  rw [avg_sub a hf hg]
  exact abs_le.2 (avg_const_bounds ha (hf.sub hg) fun t _ => abs_le.1 (h t))

theorem hasDerivAt_avg (a : ℝ) {f : ℝ → ℝ} (hf : Continuous f) (x : ℝ) : HasDerivAt (avg a f) (a⁻¹ * (f x - f (x - a))) x := by
  have h1 (y : ℝ) : HasDerivAt (fun y => ∫ t in (0 : ℝ)..y, f t) (f y) y := intervalIntegral.integral_hasDerivAt_right (hf.intervalIntegrable _ _)
    (hf.stronglyMeasurableAtFilter _ _) hf.continuousAt
  have h2 := ((h1 x).sub ((h1 (x - a)).comp_sub_const x a)).const_mul a⁻¹
  refine h2.congr_of_eventuallyEq (.of_forall fun y => ?_)
  simp only [avg, Pi.sub_apply]
  rw [intervalIntegral.integral_interval_sub_left (hf.intervalIntegrable _ _) (hf.intervalIntegrable _ _)]

theorem continuous_avg (a : ℝ) {f : ℝ → ℝ} (hf : Continuous f) : Continuous (avg a f) :=
  continuous_iff_continuousAt.2 fun x => (hasDerivAt_avg a hf x).continuousAt

/-- The ramp. -/
noncomputable def ramp (x : ℝ) : ℝ := min (max x 0) 1

theorem continuous_ramp : Continuous ramp := (continuous_id.max continuous_const).min continuous_const

theorem ramp_sub {x y : ℝ} (h : x ≤ y) : ramp x ≤ ramp y ∧ ramp y ≤ ramp x + (y - x) := by
  unfold ramp; grind

section
variable {a : ℕ → ℝ} (ha : ∀ n, 0 < a n) (hs : Summable a)

/-- The average with respect to `a m, …, a (m + k - 1)` of the ramp. -/
noncomputable def iter (a : ℕ → ℝ) (m : ℕ) : ℕ → ℝ → ℝ
  | 0 => ramp
  | k + 1 => avg (a m) (iter a (m + 1) k)

theorem continuous_iter (k : ℕ) : ∀ m, Continuous (iter a m k) := by
  induction k with
  | zero => exact fun _ => continuous_ramp
  | succ k ih => exact fun m => continuous_avg _ (ih (m + 1))

include ha in
theorem iter_succ_sub (k : ℕ) : ∀ m x, |iter a m (k + 1) x - iter a m k x| ≤ a (m + k) := by
  induction k with
  | zero =>
    intro m x
    change |avg (a m) ramp x - ramp x| ≤ a m
    have h := avg_const_bounds (ha m) continuous_ramp (x := x) (c := ramp x - a m) (d := ramp x) fun t ht => by
      have := ramp_sub ht.2
      exact ⟨by linarith [ht.1], this.1⟩
    rw [abs_le]; constructor <;> linarith [h.1, h.2, ha m]
  | succ k ih =>
    intro m x
    have h := abs_avg_sub_le (ha m) (continuous_iter (k + 1) (m + 1)) (continuous_iter (a := a) k (m + 1)) (ih (m + 1)) x
    rwa [show m + 1 + k = m + (k + 1) by ring] at h

include ha in
theorem iter_bounds (k : ℕ) : ∀ m x, 0 ≤ iter a m k x ∧ iter a m k x ≤ 1 ∧ (x ≤ 0 → iter a m k x = 0) ∧
    (1 + ∑ i ∈ Finset.range k, a (m + i) ≤ x → iter a m k x = 1) := by
  induction k with
  | zero => intro m x; simp only [iter, ramp, Finset.range_zero, Finset.sum_empty]; grind
  | succ k ih =>
    intro m x
    have hc := continuous_iter (a := a) k (m + 1)
    have h1 := avg_const_bounds (ha m) hc (x := x) (c := 0) (d := 1) fun t _ => ⟨(ih (m + 1) t).1, (ih (m + 1) t).2.1⟩
    refine ⟨h1.1, h1.2, fun hx => ?_, fun hx => ?_⟩
    · have h2 := avg_const_bounds (ha m) hc (x := x) (c := 0) (d := 0) fun t ht => by
        have := (ih (m + 1) t).2.2.1 (ht.2.trans hx); exact ⟨this.ge, this.le⟩
      exact le_antisymm h2.2 h2.1
    · have h2 := avg_const_bounds (ha m) hc (x := x) (c := 1) (d := 1) fun t ht => by
        have := (ih (m + 1) t).2.2.2 (by
          rw [Finset.sum_range_succ', add_zero] at hx
          have e : ∑ i ∈ Finset.range k, a (m + 1 + i) = ∑ i ∈ Finset.range k, a (m + (i + 1)) :=
            Finset.sum_congr rfl fun i _ => by congr 1; ring
          rw [e]; linarith [ht.1])
        exact ⟨this.ge, this.le⟩
      exact le_antisymm h2.2 h2.1

include ha hs in
/-- The limits of the iterated averages. -/
theorem exists_limit : ∃ G : ℕ → ℝ → ℝ, (∀ m, Continuous (G m)) ∧ (∀ m, G m = avg (a m) (G (m + 1))) ∧ (∀ m x, |G m x| ≤ 1) ∧
    (∀ m x, x ≤ 0 → G m x = 0) ∧ G 0 ≠ 0 := by
  have hsm (m : ℕ) : Summable fun k => a (m + k) := ((summable_nat_add_iff m).2 hs).congr fun k => by rw [add_comm]
  have hd (m : ℕ) (x : ℝ) (k : ℕ) : dist (iter a m k x) (iter a m (k + 1) x) ≤ a (m + k) := by
    rw [dist_comm, Real.dist_eq]; exact iter_succ_sub ha k m x
  choose G hG using fun (m : ℕ) (x : ℝ) => cauchySeq_tendsto_of_complete (cauchySeq_of_dist_le_of_summable _ (hd m x) (hsm m))
  have htail (m : ℕ) (x : ℝ) (k : ℕ) : |iter a m k x - G m x| ≤ ∑' i, a (m + (k + i)) :=
    dist_le_tsum_of_dist_le_of_tendsto _ (hd m x) (hsm m) (hG m x) k
  have htail0 (m : ℕ) : Tendsto (fun k => ∑' i, a (m + (k + i))) atTop (𝓝 0) :=
    (tendsto_sum_nat_add fun i => a (m + i)).congr fun k => tsum_congr fun i => by rw [add_comm k i]
  have hunif (m : ℕ) : TendstoUniformly (iter a m) (G m) atTop := by
    rw [Metric.tendstoUniformly_iff]
    intro ε hε
    filter_upwards [(htail0 m).eventually (gt_mem_nhds hε)] with k hk x
    rw [dist_comm, Real.dist_eq]; exact (htail m x k).trans_lt hk
  have hGc (m : ℕ) : Continuous (G m) := (hunif m).continuous (Eventually.frequently (.of_forall fun k => continuous_iter k m))
  refine ⟨G, hGc, fun m => ?_, fun m x => ?_, fun m x hx => ?_, fun h => ?_⟩
  · funext x
    have h1 : Tendsto (fun k => iter a m (k + 1) x) atTop (𝓝 (avg (a m) (G (m + 1)) x)) := by
      rw [tendsto_iff_norm_sub_tendsto_zero]
      refine squeeze_zero (fun _ => norm_nonneg _) (fun k => ?_) (htail0 (m + 1))
      exact abs_avg_sub_le (ha m) (continuous_iter k (m + 1)) (hGc (m + 1)) (fun t => htail (m + 1) t k) x
    exact tendsto_nhds_unique ((tendsto_add_atTop_iff_nat 1).2 (hG m x)) h1
  · refine le_of_tendsto' (hG m x).abs fun k => ?_
    have := iter_bounds ha k m x
    rw [abs_of_nonneg this.1]; exact this.2.1
  · refine tendsto_nhds_unique (hG m x) (tendsto_const_nhds.congr fun k => ?_)
    exact ((iter_bounds ha k m x).2.2.1 hx).symm
  · have h1 : G 0 (1 + ∑' i, a i) = 1 := by
      refine tendsto_nhds_unique (hG 0 _) (tendsto_const_nhds.congr fun k => ?_)
      refine ((iter_bounds ha k 0 _).2.2.2 ?_).symm
      simp only [zero_add]
      have := hs.sum_le_tsum (Finset.range k) fun i _ => (ha i).le
      linarith
    rw [h] at h1; exact zero_ne_one h1

include ha hs in
/-- A nonzero smooth function which vanishes on the left half-line and has small derivatives. -/
theorem exists_flat : ∃ f : ℝ → ℂ, ContDiff ℝ ∞ f ∧ (∀ n x, ‖iteratedDeriv n f x‖ ≤ ∏ i ∈ Finset.range n, (2 / a i)) ∧ (∀ x ≤ 0, f x = 0) ∧ f ≠ 0 := by
  obtain ⟨G, h1, h2, h3, h4, h5⟩ := exists_limit ha hs
  let H : ℕ → ℝ → ℂ := fun m x => (G m x : ℂ)
  have hder (m : ℕ) (x : ℝ) : HasDerivAt (H m) (((a m)⁻¹ : ℝ) • (H (m + 1) x - H (m + 1) (x - a m))) x := by
    have h6 := hasDerivAt_avg (a m) (h1 (m + 1)) x
    rw [← h2 m] at h6
    convert HasDerivAt.ofReal_comp h6 using 1
    simp [H, Complex.real_smul]
  have hderiv (m : ℕ) : deriv (H m) = fun x => ((a m)⁻¹ : ℝ) • (H (m + 1) x - H (m + 1) (x - a m)) := funext fun x => (hder m x).deriv
  have hcd (n : ℕ) : ∀ m, ContDiff ℝ n (H m) := by
    induction n with
    | zero => exact fun m => contDiff_zero.2 (Complex.continuous_ofReal.comp (h1 m))
    | succ n ih =>
      intro m
      push_cast
      rw [contDiff_succ_iff_deriv]
      refine ⟨fun x => (hder m x).differentiableAt, fun h => by simp at h, ?_⟩
      rw [hderiv]
      exact ((ih (m + 1)).sub ((ih (m + 1)).comp (contDiff_id.sub contDiff_const))).const_smul _
  have hbd (n : ℕ) : ∀ m x, ‖iteratedDeriv n (H m) x‖ ≤ ∏ i ∈ Finset.range n, (2 / a (m + i)) := by
    induction n with
    | zero =>
      intro m x
      simp only [iteratedDeriv_zero, Finset.range_zero, Finset.prod_empty, H, Complex.norm_real]
      exact h3 m x
    | succ n ih =>
      intro m x
      have c1 := hcd n (m + 1)
      have c2 : ContDiff ℝ n fun x => H (m + 1) (x - a m) := c1.comp (contDiff_id.sub contDiff_const)
      have e1 : iteratedDeriv (n + 1) (H m) x = ((a m)⁻¹ : ℝ) • (iteratedDeriv n (H (m + 1)) x - iteratedDeriv n (H (m + 1)) (x - a m)) := by
        rw [iteratedDeriv_succ', hderiv]
        rw [iteratedDeriv_fun_const_smul (c1.sub c2).contDiffAt, iteratedDeriv_fun_sub c1.contDiffAt c2.contDiffAt, iteratedDeriv_comp_sub_const]
      rw [e1, norm_smul, Real.norm_of_nonneg (inv_pos.2 (ha m)).le, Finset.prod_range_succ', add_zero, mul_comm]
      have b1 := ih (m + 1) x
      have b2 := ih (m + 1) (x - a m)
      have e2 : ∏ i ∈ Finset.range n, (2 / a (m + 1 + i)) = ∏ i ∈ Finset.range n, (2 / a (m + (i + 1))) :=
        Finset.prod_congr rfl fun i _ => by congr 2; ring
      rw [e2] at b1 b2
      have h6 := (norm_sub_le (iteratedDeriv n (H (m + 1)) x) (iteratedDeriv n (H (m + 1)) (x - a m))).trans (add_le_add b1 b2)
      calc _ ≤ (_ + _) * (a m)⁻¹ := mul_le_mul_of_nonneg_right h6 (inv_pos.2 (ha m)).le
        _ = _ := by rw [div_eq_mul_inv 2 (a m)]; ring
  refine ⟨H 0, contDiff_infty.2 fun n => hcd n 0, fun n x => by simpa using hbd n 0 x, fun x hx => by simp [H, h4 0 x hx], fun h => h5 ?_⟩
  funext x
  have := congrFun h x
  simpa [H] using this

end

theorem not_quasiAnalytic_of_summable {M : ℕ → ℝ} (hM : ∀ n, 0 < M n) (hs : Summable fun n => M n / M (n + 1)) : ¬QuasiAnalytic M := by
  intro hq
  obtain ⟨f, h1, h2, h3, h4⟩ := exists_flat (fun n => div_pos (hM n) (hM (n + 1))) hs
  refine h4 (hq f ⟨h1, (M 0)⁻¹, 2, fun n x => (h2 n x).trans (le_of_eq ?_)⟩ 0 fun n => ?_)
  · induction n with
    | zero => simp [(hM 0).ne']
    | succ n ih =>
      rw [Finset.prod_range_succ, ih, pow_succ]
      have := (hM n).ne'; have := (hM 0).ne'; have := (hM (n + 1)).ne'
      field_simp
  · -- the derivatives vanish on the left, hence at `0`
    have h5 : ∀ n, ∀ x < 0, iteratedDeriv n f x = 0 := by
      intro n
      induction n with
      | zero => exact fun x hx => h3 x hx.le
      | succ n ih =>
        intro x hx
        rw [iteratedDeriv_succ]
        have : iteratedDeriv n f =ᶠ[𝓝 x] fun _ => 0 := by filter_upwards [Iio_mem_nhds hx] with y hy using ih y hy
        rw [this.deriv_eq]; simp
    have h6 : Tendsto (iteratedDeriv n f) (𝓝[<] 0) (𝓝 (iteratedDeriv n f 0)) :=
      (hasDerivAt_iteratedDeriv h1 n 0).continuousAt.continuousWithinAt
    refine tendsto_nhds_unique h6 (tendsto_const_nhds.congr' ?_)
    filter_upwards [self_mem_nhdsWithin] with y hy using (h5 n y hy).symm

/-! ### The two series -/

/-- Carleman's inequality in the form that is needed: if `∑ a n` converges then so does the series of the geometric means. -/
theorem summable_geom_mean {a : ℕ → ℝ} (ha : ∀ n, 0 < a n) (hs : Summable a) :
    Summable fun n : ℕ => (∏ k ∈ Finset.range (n + 1), a k) ^ ((1 : ℝ) / (n + 1)) := by
  let T : ℕ → ℝ := fun N => ∑ k ∈ Finset.range N, (k + 1) * a k
  have hT0 (N : ℕ) : 0 ≤ T N := Finset.sum_nonneg fun k _ => by have := ha k; positivity
  have hterm (n : ℕ) : (∏ k ∈ Finset.range (n + 1), a k) ^ ((1 : ℝ) / (n + 1)) ≤ Real.exp 1 * (T (n + 1) / (n + 1) ^ 2) := by
    have hn : (0 : ℝ) < n + 1 := by positivity
    have h1 := Real.geom_mean_le_arith_mean_weighted (Finset.range (n + 1)) (fun _ => (1 : ℝ) / (n + 1)) (fun k => (k + 1) * a k)
      (fun _ _ => by positivity) (by simp; field_simp) (fun k _ => by have := ha k; positivity)
    rw [Real.finsetProd_rpow _ _ fun k _ => by have := ha k; positivity, Finset.prod_mul_distrib, ← Finset.mul_sum] at h1
    have h2 : ∏ k ∈ Finset.range (n + 1), ((k : ℝ) + 1) = (n + 1).factorial := by
      rw [← Finset.prod_range_add_one_eq_factorial]; push_cast; rfl
    have hP : 0 ≤ ∏ k ∈ Finset.range (n + 1), a k := Finset.prod_nonneg fun k _ => (ha k).le
    rw [h2, Real.mul_rpow (by positivity) hP] at h1
    have h3 : (n + 1) / Real.exp 1 ≤ ((n + 1).factorial : ℝ) ^ ((1 : ℝ) / (n + 1)) := by
      have h4 := Real.pow_div_factorial_le_exp ((n : ℝ) + 1) hn.le (n + 1)
      have h5 : ((n + 1) / Real.exp 1) ^ (n + 1) ≤ ((n + 1).factorial : ℝ) := by
        rw [div_pow, ← Real.exp_nat_mul, mul_one, div_le_iff₀ (Real.exp_pos _)]
        rw [div_le_iff₀ (by positivity)] at h4
        push_cast; linarith
      have h6 := Real.rpow_le_rpow (by positivity) h5 (by positivity : (0 : ℝ) ≤ 1 / (n + 1))
      rwa [← Real.rpow_natCast, ← Real.rpow_mul (by positivity), show ((n + 1 : ℕ) : ℝ) * (1 / (n + 1)) = 1 by push_cast; field_simp,
        Real.rpow_one] at h6
    have h7 := (mul_le_mul_of_nonneg_right h3 (Real.rpow_nonneg hP _)).trans h1
    have he := Real.exp_pos 1
    change _ ≤ 1 / ((n : ℝ) + 1) * T (n + 1) at h7
    rw [div_mul_eq_mul_div, div_le_iff₀ he] at h7
    have h8 : Real.exp 1 * (T (n + 1) / (n + 1) ^ 2) = 1 / ((n : ℝ) + 1) * T (n + 1) * Real.exp 1 / (n + 1) := by field_simp
    rw [h8, le_div_iff₀ hn]; linarith
  have hsum (N : ℕ) : ∑ n ∈ Finset.range N, T (n + 1) / ((n : ℝ) + 1) ^ 2 + 2 * T N / (N + 1) ≤ 2 * ∑ k ∈ Finset.range N, a k := by
    induction N with
    | zero => simp [T]
    | succ N ih =>
      have h1 : T (N + 1) = T N + (N + 1) * a N := Finset.sum_range_succ _ _
      have hN : (0 : ℝ) < N + 1 := by positivity
      have h2 : T (N + 1) / ((N : ℝ) + 1) ^ 2 + 2 * T (N + 1) / ((N + 1 : ℕ) + 1) ≤ 2 * T (N + 1) / (N + 1) := by
        have h3 : 2 * T (N + 1) / (N + 1) - (T (N + 1) / ((N : ℝ) + 1) ^ 2 + 2 * T (N + 1) / ((N + 1 : ℕ) + 1)) =
            T (N + 1) * (N / ((N + 1) ^ 2 * (N + 2))) := by push_cast; field_simp; ring
        have h4 : 0 ≤ T (N + 1) * (N / (((N : ℝ) + 1) ^ 2 * (N + 2))) := mul_nonneg (hT0 _) (by positivity)
        linarith
      have h5 : 2 * T (N + 1) / (N + 1) = 2 * T N / (N + 1) + 2 * a N := by rw [h1]; field_simp
      rw [Finset.sum_range_succ, Finset.sum_range_succ]; linarith
  refine Summable.of_nonneg_of_le (fun n => Real.rpow_nonneg (Finset.prod_nonneg fun k _ => (ha k).le) _) hterm (Summable.mul_left _ ?_)
  refine summable_of_sum_range_le (c := 2 * ∑' k, a k) (fun n => div_nonneg (hT0 _) (by positivity)) fun N => ?_
  have h1 := hsum N
  have h2 := hs.sum_le_tsum (Finset.range N) fun i _ => (ha i).le
  have h3 : 0 ≤ 2 * T N / (N + 1) := div_nonneg (mul_nonneg two_pos.le (hT0 N)) (by positivity)
  linarith

theorem summable_iff {M : ℕ → ℝ} (hM : ∀ n, 0 < M n) (hlc : ∀ n, M (n + 1) ^ 2 ≤ M n * M (n + 2)) :
    (Summable fun n => M n / M (n + 1)) ↔ Summable fun n : ℕ => M (n + 1) ^ (-((1 : ℝ) / (n + 1))) := by
  have ha (n : ℕ) : 0 < M n / M (n + 1) := div_pos (hM _) (hM _)
  have hprod (n : ℕ) : ∏ k ∈ Finset.range n, M k / M (k + 1) = M 0 / M n := by
    induction n with
    | zero => simp [(hM 0).ne']
    | succ n ih => rw [Finset.prod_range_succ, ih, div_mul_div_cancel₀ (hM n).ne']
  have hgm (n : ℕ) : (∏ k ∈ Finset.range (n + 1), M k / M (k + 1)) ^ ((1 : ℝ) / (n + 1)) =
      M 0 ^ ((1 : ℝ) / (n + 1)) * M (n + 1) ^ (-((1 : ℝ) / (n + 1))) := by
    rw [hprod, Real.div_rpow (hM _).le (hM _).le, Real.rpow_neg (hM _).le, div_eq_mul_inv]
  have he (n : ℕ) : (0 : ℝ) ≤ 1 / (n + 1) ∧ (1 : ℝ) / (n + 1) ≤ 1 :=
    ⟨by positivity, (div_le_one (by positivity)).2 (by have : (0 : ℝ) ≤ n := Nat.cast_nonneg n; linarith)⟩
  have hpos (n : ℕ) : 0 < M (n + 1) ^ (-((1 : ℝ) / (n + 1))) := Real.rpow_pos_of_pos (hM _) _
  have hM0 (n : ℕ) : min 1 (M 0) ≤ M 0 ^ ((1 : ℝ) / (n + 1)) ∧ M 0 ^ ((1 : ℝ) / (n + 1)) ≤ max 1 (M 0) := by
    rcases le_total 1 (M 0) with h | h
    · rw [min_eq_left h, max_eq_right h]
      exact ⟨Real.one_le_rpow h (he n).1, (Real.rpow_le_rpow_of_exponent_le h (he n).2).trans_eq (Real.rpow_one _)⟩
    · rw [min_eq_right h, max_eq_left h]
      exact ⟨(Real.rpow_one _).symm.le.trans (Real.rpow_le_rpow_of_exponent_ge (hM 0) h (he n).2), Real.rpow_le_one (hM 0).le h (he n).1⟩
  have hc : 0 < min 1 (M 0) := lt_min one_pos (hM 0)
  constructor
  · intro h
    have h1 := (summable_geom_mean ha h).mul_left (min 1 (M 0))⁻¹
    refine Summable.of_nonneg_of_le (fun n => (hpos n).le) (fun n => ?_) h1
    rw [hgm, ← mul_assoc]
    refine le_mul_of_one_le_left (hpos n).le ?_
    rw [inv_mul_eq_div, one_le_div hc]; exact (hM0 n).1
  · intro h
    refine Summable.of_nonneg_of_le (fun n => (ha n).le) (fun n => ?_) (h.mul_left (max 1 (M 0)))
    have hanti : Antitone fun n => M n / M (n + 1) := fun m n hmn => by
      have h1 := ratio_mono hM hlc hmn
      have h2 := one_div_le_one_div_of_le (div_pos (hM (m + 1)) (hM m)) h1
      simpa only [one_div_div] using h2
    have h1 : (M n / M (n + 1)) ^ (n + 1) ≤ ∏ k ∈ Finset.range (n + 1), M k / M (k + 1) := by
      rw [← Finset.card_range (n + 1), ← Finset.prod_const, Finset.card_range]
      exact Finset.prod_le_prod₀ (fun _ _ => (ha n).le) fun k hk => hanti (Nat.lt_succ_iff.1 (Finset.mem_range.1 hk))
    have h2 := Real.rpow_le_rpow (pow_nonneg (ha n).le _) h1 (he n).1
    rw [hgm, ← Real.rpow_natCast, ← Real.rpow_mul (ha n).le, show ((n + 1 : ℕ) : ℝ) * (1 / (n + 1)) = 1 by push_cast; field_simp,
      Real.rpow_one] at h2
    exact h2.trans (mul_le_mul_of_nonneg_right (hM0 n).2 (hpos n).le)

/-- Q7269437, **Denjoy–Carleman theorem**: let `M₀, M₁, …` be positive numbers with `Mₙ₊₁² ≤ Mₙ Mₙ₊₂` (the sequence is logarithmically convex). Let `C{M}` be
the class of the smooth functions `f : ℝ → ℂ` with `‖f⁽ⁿ⁾(x)‖ ≤ A Bⁿ Mₙ` for all `n` and `x`, where `A` and `B` depend on `f`. The following are equivalent:
the class is quasi-analytic, that is, a function of the class whose derivatives all vanish at one point is zero; the series `∑ Mₙ / Mₙ₊₁` diverges;
the series `∑ₙ₌₁ Mₙ ^ (-1/n)` diverges. -/
theorem denjoy_carleman {M : ℕ → ℝ} (hM : ∀ n, 0 < M n) (hlc : ∀ n, M (n + 1) ^ 2 ≤ M n * M (n + 2)) :
    (QuasiAnalytic M ↔ ¬Summable fun n => M n / M (n + 1)) ∧
    (QuasiAnalytic M ↔ ¬Summable fun n : ℕ => M (n + 1) ^ (-((1 : ℝ) / (n + 1)))) := by
  have h : QuasiAnalytic M ↔ ¬Summable fun n => M n / M (n + 1) :=
    ⟨fun h hs => not_quasiAnalytic_of_summable hM hs h, quasiAnalytic_of_not_summable hM hlc⟩
  exact ⟨h, by rw [h, summable_iff hM hlc]⟩

end Thousand.DenjoyCarleman
