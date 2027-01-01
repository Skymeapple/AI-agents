import Mathlib

/-!
# Numerical series and Taylor series (entries 43, 44, 45, 46, 50)
-/

open Filter Topology Asymptotics Finset

namespace Undergrad.Series

/-- Entry 43. A series of real numbers converges, with sum `s`, when its partial sums tend to `s`.
Mathlib expresses this as `HasSum` along the filter `SummationFilter.conditional ℕ`. -/
theorem hasSum_conditional_iff {a : ℕ → ℝ} {s : ℝ} :
    HasSum a s (SummationFilter.conditional ℕ) ↔
      Tendsto (fun n ↦ ∑ k ∈ range n, a k) atTop (𝓝 s) := by
  rw [HasSum, SummationFilter.conditional_filter_eq_map_range, tendsto_map'_iff]
  rfl

/-- Entry 46. An absolutely convergent series of real numbers converges. (For its partial sums; `Summable`
along the default filter is already equivalent to absolute convergence, see `summable_abs_iff`.) -/
theorem summable_conditional_of_abs {a : ℕ → ℝ} (h : Summable fun n ↦ |a n|) :
    Summable a (SummationFilter.conditional ℕ) :=
  ⟨_, hasSum_conditional_iff.2 (summable_abs_iff.1 h).hasSum.tendsto_sum_nat⟩

/-- Entry 43. Cauchy criterion: a series of real numbers converges if and only if its blocks
`a m + ... + a (n - 1)` are arbitrarily small for large `m ≤ n`. -/
theorem summable_conditional_iff_cauchy {a : ℕ → ℝ} :
    Summable a (SummationFilter.conditional ℕ) ↔
      ∀ ε > 0, ∃ N, ∀ m ≥ N, ∀ n ≥ m, |∑ k ∈ Ico m n, a k| < ε := by
  have h : Summable a (SummationFilter.conditional ℕ) ↔
      CauchySeq (fun n ↦ ∑ k ∈ range n, a k) := by
    constructor
    · rintro ⟨s, hs⟩
      exact (hasSum_conditional_iff.1 hs).cauchySeq
    · intro h
      obtain ⟨s, hs⟩ := cauchySeq_tendsto_of_complete h
      exact ⟨s, hasSum_conditional_iff.2 hs⟩
  rw [h, Metric.cauchySeq_iff]
  constructor
  · intro h ε hε
    obtain ⟨N, hN⟩ := h ε hε
    refine ⟨N, fun m hm n hn ↦ ?_⟩
    rw [sum_Ico_eq_sub _ hn, ← Real.dist_eq]
    exact hN n (le_trans hm hn) m hm
  · intro h ε hε
    obtain ⟨N, hN⟩ := h ε hε
    refine ⟨N, fun m hm n hn ↦ ?_⟩
    rcases le_total m n with hmn | hmn
    · rw [dist_comm, Real.dist_eq, ← sum_Ico_eq_sub _ hmn]
      exact hN m hm n hmn
    · rw [Real.dist_eq, ← sum_Ico_eq_sub _ hmn]
      exact hN n hn m hmn

/-- Entry 43. The terms of a convergent series tend to zero. -/
theorem tendsto_zero_of_summable_conditional {a : ℕ → ℝ}
    (h : Summable a (SummationFilter.conditional ℕ)) : Tendsto a atTop (𝓝 0) := by
  obtain ⟨s, hs⟩ := h
  have hs := hasSum_conditional_iff.1 hs
  have := ((tendsto_add_atTop_iff_nat 1).2 hs).sub hs
  simpa [sum_range_succ] using this

section Comparison

variable {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] {a : ℕ → E} {b : ℕ → ℝ}

/-- Entry 44, convergent case, `o`. If `a n = o(b n)` with `b ≥ 0` and `∑ b` converges, then `∑ a`
converges and the remainders satisfy `∑_{k ≥ n} a k = o(∑_{k ≥ n} b k)`. -/
theorem isLittleO_tsum_tail (hb : ∀ n, 0 ≤ b n) (h : a =o[atTop] b) (hs : Summable b) :
    Summable a ∧ (fun n ↦ ∑' k, a (k + n)) =o[atTop] fun n ↦ ∑' k, b (k + n) := by
  have ha : Summable a := summable_of_isBigO_nat hs h.isBigO
  refine ⟨ha, isLittleO_iff.2 fun c hc ↦ ?_⟩
  obtain ⟨N, hN⟩ := eventually_atTop.1 (isLittleO_iff.1 h hc)
  filter_upwards [eventually_ge_atTop N] with n hn
  have hsn : Summable fun k ↦ b (k + n) := (summable_nat_add_iff n).2 hs
  have hle : ∀ k, ‖a (k + n)‖ ≤ c * b (k + n) := fun k ↦ by
    simpa [abs_of_nonneg (hb (k + n))] using hN (k + n) (by omega)
  rw [Real.norm_of_nonneg (tsum_nonneg fun k ↦ hb _), ← tsum_mul_left]
  exact tsum_of_norm_bounded (hsn.mul_left c).hasSum hle

/-- Entry 44, convergent case, `O`. If `a n = O(b n)` with `b ≥ 0` and `∑ b` converges, then `∑ a`
converges and the remainders satisfy `∑_{k ≥ n} a k = O(∑_{k ≥ n} b k)`. -/
theorem isBigO_tsum_tail (hb : ∀ n, 0 ≤ b n) (h : a =O[atTop] b) (hs : Summable b) :
    Summable a ∧ (fun n ↦ ∑' k, a (k + n)) =O[atTop] fun n ↦ ∑' k, b (k + n) := by
  have ha : Summable a := summable_of_isBigO_nat hs h
  obtain ⟨c, hc⟩ := h.bound
  refine ⟨ha, IsBigO.of_bound c ?_⟩
  obtain ⟨N, hN⟩ := eventually_atTop.1 hc
  filter_upwards [eventually_ge_atTop N] with n hn
  have hsn : Summable fun k ↦ b (k + n) := (summable_nat_add_iff n).2 hs
  have hle : ∀ k, ‖a (k + n)‖ ≤ c * b (k + n) := fun k ↦ by
    simpa [abs_of_nonneg (hb (k + n))] using hN (k + n) (by omega)
  rw [Real.norm_of_nonneg (tsum_nonneg fun k ↦ hb _), ← tsum_mul_left]
  exact tsum_of_norm_bounded (hsn.mul_left c).hasSum hle

/-- Entry 44, convergent case, equivalents. If `a n ~ b n` with `b ≥ 0` and `∑ b` converges, then
`∑ a` converges and the remainders are equivalent. -/
theorem isEquivalent_tsum_tail {a : ℕ → ℝ} (hb : ∀ n, 0 ≤ b n) (h : a ~[atTop] b)
    (hs : Summable b) :
    Summable a ∧ (fun n ↦ ∑' k, a (k + n)) ~[atTop] fun n ↦ ∑' k, b (k + n) := by
  have ha : Summable a := summable_of_isBigO_nat hs h.isBigO
  refine ⟨ha, ?_⟩
  have := (isLittleO_tsum_tail hb h.isLittleO hs).2
  refine this.congr_left fun n ↦ ?_
  exact Summable.tsum_sub ((summable_nat_add_iff n).2 ha) ((summable_nat_add_iff n).2 hs)

omit [CompleteSpace E] in
/-- Entry 44, divergent case, `o`. If `a n = o(b n)` with `b ≥ 0` and `∑ b` diverges, then the
partial sums satisfy `∑_{k < n} a k = o(∑_{k < n} b k)`. -/
theorem isLittleO_sum_range (hb : ∀ n, 0 ≤ b n) (h : a =o[atTop] b) (hs : ¬ Summable b) :
    (fun n ↦ ∑ k ∈ range n, a k) =o[atTop] fun n ↦ ∑ k ∈ range n, b k :=
  h.sum_range hb ((not_summable_iff_tendsto_nat_atTop_of_nonneg hb).1 hs)

omit [CompleteSpace E] in
/-- Entry 44, divergent case, `O`. If `a n = O(b n)` with `b ≥ 0` and `∑ b` diverges, then the
partial sums satisfy `∑_{k < n} a k = O(∑_{k < n} b k)`. -/
theorem isBigO_sum_range (hb : ∀ n, 0 ≤ b n) (h : a =O[atTop] b) (hs : ¬ Summable b) :
    (fun n ↦ ∑ k ∈ range n, a k) =O[atTop] fun n ↦ ∑ k ∈ range n, b k := by
  have htop := (not_summable_iff_tendsto_nat_atTop_of_nonneg hb).1 hs
  obtain ⟨c, hc0, hc⟩ := h.exists_pos
  obtain ⟨N, hN⟩ := eventually_atTop.1 hc.bound
  refine IsBigO.of_bound (c + 1) ?_
  filter_upwards [eventually_ge_atTop N,
    htop.eventually_ge_atTop ‖∑ k ∈ range N, a k‖] with n hn hlarge
  have hmono : ∑ k ∈ Ico N n, b k ≤ ∑ k ∈ range n, b k := by
    rw [range_eq_Ico]
    exact sum_le_sum_of_subset_of_nonneg (Ico_subset_Ico_left (Nat.zero_le _))
      fun i _ _ ↦ hb i
  have h1 : ‖∑ k ∈ Ico N n, a k‖ ≤ c * ∑ k ∈ Ico N n, b k := by
    rw [mul_sum]
    refine norm_sum_le_of_le _ fun k hk ↦ ?_
    simpa [abs_of_nonneg (hb k)] using hN k (mem_Ico.1 hk).1
  rw [Real.norm_of_nonneg (sum_nonneg fun k _ ↦ hb k), ← sum_range_add_sum_Ico _ hn]
  calc _ ≤ ‖∑ k ∈ range N, a k‖ + ‖∑ k ∈ Ico N n, a k‖ := norm_add_le _ _
    _ ≤ ∑ k ∈ range n, b k + c * ∑ k ∈ range n, b k := by
        gcongr
        exact h1.trans (by gcongr)
    _ = _ := by ring

/-- Entry 44, divergent case, equivalents. If `a n ~ b n` with `b ≥ 0` and `∑ b` diverges, then the
partial sums are equivalent. -/
theorem isEquivalent_sum_range {a : ℕ → ℝ} (hb : ∀ n, 0 ≤ b n) (h : a ~[atTop] b)
    (hs : ¬ Summable b) :
    (fun n ↦ ∑ k ∈ range n, a k) ~[atTop] fun n ↦ ∑ k ∈ range n, b k := by
  refine (isLittleO_sum_range hb h.isLittleO hs).congr_left fun n ↦ ?_
  simp

end Comparison

/-- Entry 45, alternating series. If `f` decreases to `0`, the alternating series `∑ (-1)^k f k`
converges and the error made by stopping after `n` terms is at most the first omitted term. -/
theorem alternating_error_le {f : ℕ → ℝ} (hf : Antitone f) (h0 : Tendsto f atTop (𝓝 0)) :
    ∃ s, Tendsto (fun n ↦ ∑ k ∈ range n, (-1) ^ k * f k) atTop (𝓝 s) ∧
      ∀ n, |s - ∑ k ∈ range n, (-1) ^ k * f k| ≤ f n := by
  obtain ⟨s, hs⟩ := hf.tendsto_alternating_series_of_tendsto_zero h0
  refine ⟨s, hs, fun n ↦ ?_⟩
  rcases Nat.even_or_odd' n with ⟨k, rfl | rfl⟩
  · have h1 := hf.alternating_series_le_tendsto hs k
    have h2 := hf.tendsto_le_alternating_series hs k
    rw [sum_range_succ] at h2
    simp only [even_two, Even.mul_right, Even.neg_pow, one_pow, one_mul] at h2
    rw [abs_of_nonneg (by linarith)]
    linarith
  · have h1 := hf.alternating_series_le_tendsto hs (k + 1)
    have h2 := hf.tendsto_le_alternating_series hs k
    rw [show 2 * (k + 1) = 2 * k + 1 + 1 by ring, sum_range_succ] at h1
    have : (-1 : ℝ) ^ (2 * k + 1) = -1 := by simp [pow_succ]
    rw [this] at h1
    rw [abs_of_nonpos (by linarith)]
    linarith

/-- Entry 45, comparison with a geometric series. If `‖a (k + 1)‖ ≤ r ‖a k‖` for all `k ≥ n`, with
`r < 1`, then the series converges and the error made by stopping after `n` terms is at most
`‖a n‖ / (1 - r)`. -/
theorem ratio_error_le {E : Type*} [NormedAddCommGroup E] [CompleteSpace E] {a : ℕ → E} {r : ℝ}
    (hr0 : 0 ≤ r) (hr : r < 1) (n : ℕ) (h : ∀ k ≥ n, ‖a (k + 1)‖ ≤ r * ‖a k‖) :
    Summable a ∧ ‖∑' k, a k - ∑ k ∈ range n, a k‖ ≤ ‖a n‖ / (1 - r) := by
  have hs : Summable a :=
    summable_of_ratio_norm_eventually_le hr (eventually_atTop.2 ⟨n, h⟩)
  refine ⟨hs, ?_⟩
  rw [← hs.sum_add_tsum_nat_add n, add_sub_cancel_left]
  have hle : ∀ k, ‖a (k + n)‖ ≤ ‖a n‖ * r ^ k := by
    intro k
    induction k with
    | zero => simp
    | succ k ih =>
      calc ‖a (k + 1 + n)‖ = ‖a (k + n + 1)‖ := by congr 2; ring
        _ ≤ r * ‖a (k + n)‖ := h _ (by omega)
        _ ≤ r * (‖a n‖ * r ^ k) := by gcongr
        _ = _ := by ring
  simpa [div_eq_mul_inv] using
    tsum_of_norm_bounded ((hasSum_geometric_of_lt_one hr0 hr).mul_left ‖a n‖) hle

open MeasureTheory in
/-- Entry 45, comparison with an integral. If `f` is nonnegative, decreasing and integrable on
`[n, ∞)`, the error made by stopping the series `∑ f k` after the term `f n` lies between
`∫_{n+1}^∞ f` and `∫_n^∞ f`. -/
theorem integral_error_bounds {f : ℝ → ℝ} (n : ℕ) (hf : AntitoneOn f (Set.Ici (n : ℝ)))
    (h0 : ∀ x ∈ Set.Ici (n : ℝ), 0 ≤ f x) (hi : IntegrableOn f (Set.Ioi (n : ℝ))) :
    Summable (fun k : ℕ ↦ f k) ∧
      ∫ x in Set.Ioi ((n : ℝ) + 1), f x ≤ ∑' k : ℕ, f k - ∑ k ∈ range (n + 1), f k ∧
      ∑' k : ℕ, f k - ∑ k ∈ range (n + 1), f k ≤ ∫ x in Set.Ioi (n : ℝ), f x := by
  have hfin : ∀ m : ℕ, ∑ i ∈ range m, f (n + (i + 1 : ℕ)) ≤ ∫ x in Set.Ioi (n : ℝ), f x := by
    intro m
    have h1 := AntitoneOn.sum_le_integral (x₀ := (n : ℝ)) (a := m) (f := f)
      (hf.mono fun x hx ↦ hx.1)
    refine h1.trans ?_
    rw [intervalIntegral.integral_of_le (by simp)]
    exact setIntegral_mono_set hi
      ((ae_restrict_iff' measurableSet_Ioi).2 (ae_of_all _ fun x hx ↦ h0 x (Set.Ioi_subset_Ici_self hx)))
      (Eventually.of_forall fun x hx ↦ hx.1)
  have hsum1 : Summable fun i : ℕ ↦ f (n + (i + 1 : ℕ)) :=
    summable_of_sum_range_le (fun i ↦ h0 _ (by simp; positivity)) hfin
  have hsum : Summable fun k : ℕ ↦ f k := by
    rw [← summable_nat_add_iff (n + 1)]
    refine hsum1.congr fun i ↦ ?_
    congr 1; push_cast; ring
  have heq : ∑' k : ℕ, f k - ∑ k ∈ range (n + 1), f k = ∑' i : ℕ, f (n + (i + 1 : ℕ)) := by
    rw [← hsum.sum_add_tsum_nat_add (n + 1), add_sub_cancel_left]
    refine tsum_congr fun i ↦ ?_
    congr 1; push_cast; ring
  refine ⟨hsum, ?_, ?_⟩
  · rw [heq]
    have hi' : IntegrableOn f (Set.Ioi ((n : ℝ) + 1)) :=
      hi.mono_set (Set.Ioi_subset_Ioi (by linarith))
    have hlim := intervalIntegral_tendsto_integral_Ioi ((n : ℝ) + 1) hi'
      (tendsto_atTop_add_const_left atTop ((n : ℝ) + 1) tendsto_natCast_atTop_atTop)
    refine le_of_tendsto hlim (Eventually.of_forall fun m ↦ ?_)
    have h1 := AntitoneOn.integral_le_sum (x₀ := (n : ℝ) + 1) (a := m) (f := f)
      (hf.mono fun x hx ↦ by have := hx.1; simp only [Set.mem_Ici]; linarith)
    refine h1.trans ?_
    have : ∑ i ∈ range m, f ((n : ℝ) + 1 + i) = ∑ i ∈ range m, f (n + (i + 1 : ℕ)) :=
      sum_congr rfl fun i _ ↦ by congr 1; push_cast; ring
    rw [this]
    exact hsum1.sum_le_tsum _ fun i _ ↦ h0 _ (by simp; positivity)
  · rw [heq]
    exact Real.tsum_le_of_sum_range_le (fun i ↦ h0 _ (by simp; positivity)) hfin

open Nat ContDiff in
/-- Entry 50. Taylor series expansion: if `f` is infinitely differentiable on the segment between
`x₀` and `x`, and if its derivatives there satisfy `|f⁽ⁿ⁾| ≤ C n! / rⁿ` with `|x - x₀| < r`, then
`f x = ∑ f⁽ⁿ⁾(x₀) / n! (x - x₀)ⁿ`. For an analytic function see
`AnalyticOn.hasFPowerSeriesOnBall`. -/
theorem hasSum_taylorSeries {f : ℝ → ℝ} {x₀ x C r : ℝ} (hr : |x - x₀| < r)
    (hf : ∀ y ∈ Set.uIcc x₀ x, ContDiffAt ℝ ∞ f y)
    (hb : ∀ n : ℕ, ∀ y ∈ Set.uIcc x₀ x, |iteratedDeriv n f y| ≤ C * n ! / r ^ n) :
    HasSum (fun n : ℕ ↦ iteratedDeriv n f x₀ / n ! * (x - x₀) ^ n) (f x) := by
  rcases eq_or_ne x₀ x with rfl | hx
  · simpa using hasSum_single (f := fun n : ℕ ↦ iteratedDeriv n f x₀ / n ! * (x₀ - x₀) ^ n) 0
      (fun n hn ↦ by simp [hn])
  have hr0 : 0 < r := (abs_nonneg _).trans_lt hr
  have hq0 : 0 ≤ |x - x₀| / r := by positivity
  have hq1 : |x - x₀| / r < 1 := (div_lt_one hr0).2 hr
  have hterm : ∀ n : ℕ, ∀ y ∈ Set.uIcc x₀ x,
      |iteratedDeriv n f y * (x - x₀) ^ n / n !| ≤ C * (|x - x₀| / r) ^ n := fun n y hy ↦ by
    have h0 : (0 : ℝ) < n ! := by positivity
    rw [abs_div, abs_mul, abs_pow, Nat.abs_cast, div_le_iff₀ h0]
    calc _ ≤ C * n ! / r ^ n * |x - x₀| ^ n := by gcongr; exact hb n y hy
      _ = _ := by rw [div_pow]; ring
  -- the series converges absolutely
  have hsum : Summable (fun n : ℕ ↦ iteratedDeriv n f x₀ / n ! * (x - x₀) ^ n) := by
    refine Summable.of_norm_bounded (g := fun n : ℕ ↦ C * (|x - x₀| / r) ^ n)
      ((summable_geometric_of_lt_one hq0 hq1).mul_left C) fun n ↦ ?_
    rw [Real.norm_eq_abs, div_mul_eq_mul_div]
    exact hterm n x₀ Set.left_mem_uIcc
  rw [hsum.hasSum_iff_tendsto_nat]
  -- the remainder tends to zero
  have hpoly : ∀ n, taylorWithinEval f n (Set.uIcc x₀ x) x₀ x =
      ∑ k ∈ range (n + 1), iteratedDeriv k f x₀ / k ! * (x - x₀) ^ k := by
    intro n
    rw [taylor_within_apply]
    refine sum_congr rfl fun k _ ↦ ?_
    rw [iteratedDerivWithin_eq_iteratedDeriv (uniqueDiffOn_uIcc hx)
      ((hf x₀ Set.left_mem_uIcc).of_le (by exact_mod_cast le_top)) Set.left_mem_uIcc, smul_eq_mul]
    ring
  have hrem : Tendsto (fun n ↦ f x - taylorWithinEval f n (Set.uIcc x₀ x) x₀ x) atTop (𝓝 0) := by
    have hlim : Tendsto (fun n : ℕ ↦ C * (|x - x₀| / r) ^ (n + 1)) atTop (𝓝 0) := by
      simpa using ((tendsto_add_atTop_iff_nat 1).2
        (tendsto_pow_atTop_nhds_zero_of_lt_one hq0 hq1)).const_mul C
    refine squeeze_zero_norm (fun n ↦ ?_) hlim
    obtain ⟨y, hy, hxy⟩ := taylor_mean_remainder_lagrange_iteratedDeriv (n := n) hx
      (fun z hz ↦ ((hf z hz).of_le (by exact_mod_cast le_top)).contDiffWithinAt)
    rw [hxy, Real.norm_eq_abs]
    exact hterm (n + 1) y (Set.uIoo_subset_uIcc_self hy)
  have := (tendsto_const_nhds (x := f x)).sub hrem
  simp only [sub_sub_cancel, sub_zero] at this
  rw [← tendsto_add_atTop_iff_nat 1]
  exact this.congr hpoly

end Undergrad.Series
