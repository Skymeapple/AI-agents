import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.Topology.ContinuousMap.Weierstrass
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Topology.Algebra.InfiniteSum.Real
import Mathlib.Tactic

/-!
# The Müntz–Szász theorem

Let `0 < λ_0 < λ_1 < …`. The span of `1` and the powers `x^{λ_k}` is dense in `C([0,1])` if and only if
`∑ 1/λ_k = ∞`.

For the divergent case we use Golitschek's elementary approximation, for the convergent case an algebraic form of the
fact that multiplication by Blaschke factors does not increase the norm.
-/

set_option autoImplicit false

open Set Filter Topology Finset

namespace Thousand.Muntz

/-- The function `x ↦ x^r` on `[0, 1]`, for `r ≥ 0` (with `x^0 = 1`). -/
noncomputable def pw (r : ℝ) (hr : 0 ≤ r) : C(Icc (0 : ℝ) 1, ℝ) :=
  ⟨fun x => (x : ℝ) ^ r, continuous_subtype_val.rpow_const fun _ => Or.inr hr⟩

/-! ### Divergent series: density -/

theorem integral_bound {m M x : ℝ} (hm : 0 < m) (hx : 0 < x) (hx1 : x ≤ 1) {g : ℝ → ℝ}
    (hM : ∀ t ∈ Icc (0 : ℝ) 1, |g t| ≤ M) : |x ^ m * ∫ t in x..1, g t * t ^ (-1 - m)| ≤ M / m := by
  have hM0 : 0 ≤ M := (abs_nonneg _).trans (hM 1 (by simp))
  have h0 : (0 : ℝ) ∉ uIcc x 1 := by rw [uIcc_of_le hx1]; exact fun h => absurd h.1 (not_le.2 hx)
  have hI : ∫ t in x..1, M * t ^ (-1 - m) = M * ((x ^ (-m) - 1) / m) := by
    rw [intervalIntegral.integral_const_mul, integral_rpow (Or.inr ⟨by linarith, h0⟩)]
    rw [show -1 - m + 1 = -m by ring, Real.one_rpow]
    congr 1; field_simp; ring
  have h1 : |∫ t in x..1, g t * t ^ (-1 - m)| ≤ M * ((x ^ (-m) - 1) / m) := by
    rw [← hI, ← Real.norm_eq_abs]
    refine intervalIntegral.norm_integral_le_of_norm_le hx1 ?_ ?_
    · refine .of_forall fun t ht => ?_
      have ht0 : 0 < t := hx.trans ht.1
      rw [norm_mul, Real.norm_eq_abs, Real.norm_of_nonneg (Real.rpow_nonneg ht0.le _)]
      have := hM t ⟨ht0.le, ht.2⟩
      gcongr
    · refine ContinuousOn.intervalIntegrable ?_
      exact continuousOn_const.mul (continuousOn_id.rpow_const fun t ht => Or.inl fun h => h0 (h ▸ ht))
  rw [abs_mul, abs_of_pos (Real.rpow_pos_of_pos hx m)]
  calc _ ≤ x ^ m * (M * ((x ^ (-m) - 1) / m)) := by gcongr
    _ = M * (1 - x ^ m) / m := by
        rw [Real.rpow_neg hx.le]
        have := (Real.rpow_pos_of_pos hx m).ne'
        field_simp
    _ ≤ M / m := by
        gcongr
        have := mul_nonneg hM0 (Real.rpow_nonneg hx.le m)
        linarith

theorem power_integral {m r x : ℝ} (hx : 0 < x) (hx1 : x ≤ 1) (hr : r ≠ m) :
    IntervalIntegrable (fun t : ℝ => t ^ r * t ^ (-1 - m)) MeasureTheory.volume x 1 ∧
      x ^ m * ∫ t in x..1, t ^ r * t ^ (-1 - m) = (x ^ m - x ^ r) / (r - m) := by
  have h0 : (0 : ℝ) ∉ uIcc x 1 := by rw [uIcc_of_le hx1]; exact fun h => absurd h.1 (not_le.2 hx)
  have hne : ∀ t ∈ uIcc x 1, t ≠ 0 := fun t ht h => h0 (h ▸ ht)
  constructor
  · refine ContinuousOn.intervalIntegrable ?_
    exact (continuousOn_id.rpow_const fun t ht => Or.inl (hne t ht)).mul
      (continuousOn_id.rpow_const fun t ht => Or.inl (hne t ht))
  · have h1 : ∫ t in x..1, t ^ r * t ^ (-1 - m) = ∫ t in x..1, t ^ (r - 1 - m) := by
      refine intervalIntegral.integral_congr fun t ht => ?_
      have ht' : 0 < t := by rw [uIcc_of_le hx1] at ht; exact hx.trans_le ht.1
      rw [← Real.rpow_add ht']; congr 1; ring
    have hrm := sub_ne_zero.2 hr
    rw [h1, integral_rpow (Or.inr ⟨by intro h; exact hrm (by linarith), h0⟩),
      show r - 1 - m + 1 = r - m by ring, Real.one_rpow, Real.rpow_sub hx]
    have := (Real.rpow_pos_of_pos hx m).ne'
    field_simp

/-- Golitschek's approximation of `x^q` by combinations of the powers `x^{μ_k}`. -/
theorem approx {μ : ℕ → ℝ} (hμ : ∀ k, 0 < μ k) (hinj : Function.Injective μ) {q : ℝ} (hq : 0 < q)
    (hqμ : ∀ k, q ≠ μ k) (n : ℕ) : ∃ a : ℕ → ℝ, ∀ x ∈ Icc (0 : ℝ) 1,
      |x ^ q - ∑ k ∈ range n, a k * x ^ μ k| ≤ ∏ k ∈ range n, |1 - q / μ k| := by
  induction n with
  | zero =>
    refine ⟨fun _ => 0, fun x hx => ?_⟩
    simp only [Finset.range_zero, Finset.sum_empty, Finset.prod_empty, sub_zero]
    rw [abs_of_nonneg (Real.rpow_nonneg hx.1 _)]
    exact Real.rpow_le_one hx.1 hx.2 hq.le
  | succ n ih =>
    obtain ⟨a, ha⟩ := ih
    set m := μ n with hm
    have hm0 : 0 < m := hμ n
    set M := ∏ k ∈ range n, |1 - q / μ k| with hM
    let c : ℕ → ℝ := fun k => a k * ((m - q) / (μ k - m))
    refine ⟨fun k => if k < n then -c k else 1 + ∑ k ∈ range n, c k, fun x hx => ?_⟩
    rw [Finset.sum_range_succ, Finset.prod_range_succ]
    simp only [lt_irrefl, if_false]
    rw [
      Finset.sum_congr rfl fun k hk => by rw [if_pos (Finset.mem_range.1 hk)]]
    rcases hx.1.eq_or_lt with h0 | h0
    · rw [← h0, Real.zero_rpow hq.ne', Real.zero_rpow (hμ n).ne',
        Finset.sum_eq_zero fun k _ => by rw [Real.zero_rpow (hμ k).ne', mul_zero]]
      simp only [mul_zero, add_zero, sub_zero, abs_zero]
      positivity
    have hne (k : ℕ) (hk : k ∈ range n) : μ k ≠ m := fun h => (Finset.mem_range.1 hk).ne (hinj h)
    have hqm : q ≠ m := hqμ n
    have h1 := integral_bound (m := m) (x := x) hm0 h0 hx.2 ha
    have h2 : x ^ m * ∫ t in x..1, (t ^ q - ∑ k ∈ range n, a k * t ^ μ k) * t ^ (-1 - m) =
        (x ^ m - x ^ q) / (q - m) - ∑ k ∈ range n, a k * ((x ^ m - x ^ μ k) / (μ k - m)) := by
      have e1 (t : ℝ) : (t ^ q - ∑ k ∈ range n, a k * t ^ μ k) * t ^ (-1 - m) =
          t ^ q * t ^ (-1 - m) - ∑ k ∈ range n, a k * (t ^ μ k * t ^ (-1 - m)) := by
        rw [sub_mul, Finset.sum_mul]; simp only [mul_assoc]
      simp_rw [e1]
      have hsum : IntervalIntegrable (fun t : ℝ => ∑ k ∈ range n, a k * (t ^ μ k * t ^ (-1 - m)))
          MeasureTheory.volume x 1 := by
        have h := IntervalIntegrable.sum (f := fun k (t : ℝ) => a k * (t ^ μ k * t ^ (-1 - m))) (range n) fun k hk =>
          (power_integral h0 hx.2 (hne k hk)).1.const_mul (a k)
        rwa [Finset.sum_fn] at h
      rw [intervalIntegral.integral_sub (power_integral h0 hx.2 hqm).1 hsum,
        intervalIntegral.integral_finsetSum fun k hk => (power_integral h0 hx.2 (hne k hk)).1.const_mul _,
        mul_sub, (power_integral h0 hx.2 hqm).2, Finset.mul_sum]
      congr 1
      refine Finset.sum_congr rfl fun k hk => ?_
      rw [intervalIntegral.integral_const_mul, mul_left_comm, (power_integral h0 hx.2 (hne k hk)).2]
    have h3 : x ^ q - (∑ k ∈ range n, -c k * x ^ μ k + (1 + ∑ k ∈ range n, c k) * x ^ m) =
        (m - q) * ((x ^ m - x ^ q) / (q - m) - ∑ k ∈ range n, a k * ((x ^ m - x ^ μ k) / (μ k - m))) := by
      have e1 : (m - q) * ((x ^ m - x ^ q) / (q - m)) = x ^ q - x ^ m := by
        have := sub_ne_zero.2 hqm
        field_simp; ring
      rw [mul_sub, e1, Finset.mul_sum, add_mul, Finset.sum_mul, one_mul]
      have e2 : ∑ k ∈ range n, (m - q) * (a k * ((x ^ m - x ^ μ k) / (μ k - m))) =
          ∑ k ∈ range n, c k * x ^ m + ∑ k ∈ range n, -c k * x ^ μ k := by
        rw [← Finset.sum_add_distrib]
        exact Finset.sum_congr rfl fun k _ => by simp only [c]; ring
      rw [e2]; ring
    rw [h3, ← h2, abs_mul]
    calc |m - q| * _ ≤ |m - q| * (M / m) := by gcongr
      _ = M * |1 - q / m| := by
          rw [show 1 - q / m = (m - q) / m by field_simp, abs_div, abs_of_pos hm0]; ring

theorem prod_tendsto_zero {u v : ℕ → ℝ} (hu : ∀ k, 0 ≤ u k) {N : ℕ} (huv : ∀ k ≥ N, u k ≤ Real.exp (-v k))
    (hv : Tendsto (fun n => ∑ k ∈ range n, v (N + k)) atTop atTop) :
    Tendsto (fun n => ∏ k ∈ range n, u k) atTop (𝓝 0) := by
  rw [← tendsto_add_atTop_iff_nat N]
  have h1 : Tendsto (fun n => (∏ k ∈ range N, u k) * Real.exp (-∑ k ∈ range n, v (N + k))) atTop (𝓝 0) := by
    simpa using ((Real.tendsto_exp_neg_atTop_nhds_zero.comp hv).const_mul (∏ k ∈ range N, u k))
  refine squeeze_zero (fun n => Finset.prod_nonneg fun k _ => hu k) (fun n => ?_) h1
  rw [add_comm n N, Finset.prod_range_add, ← Finset.sum_neg_distrib, Real.exp_sum]
  refine mul_le_mul_of_nonneg_left ?_ (Finset.prod_nonneg fun k _ => hu k)
  exact Finset.prod_le_prod₀ (fun k _ => hu _) fun k _ => huv _ (by omega)

/-- If the products tend to zero, then `x^q` is in every closed subspace containing the powers `x^{μ_k}`. -/
theorem mem_of_prod {V : Submodule ℝ C(Icc (0 : ℝ) 1, ℝ)} (hV : IsClosed (V : Set C(Icc (0 : ℝ) 1, ℝ)))
    {μ : ℕ → ℝ} (hμ : ∀ k, 0 < μ k) (hinj : Function.Injective μ) (hmem : ∀ k, pw (μ k) (hμ k).le ∈ V)
    {q : ℝ} (hq : 0 < q) (h : Tendsto (fun n => ∏ k ∈ range n, |1 - q / μ k|) atTop (𝓝 0)) :
    pw q hq.le ∈ V := by
  by_cases hqμ : ∃ k, q = μ k
  · obtain ⟨k, hk⟩ := hqμ
    have : pw q hq.le = pw (μ k) (hμ k).le := by ext x; simp [pw, hk]
    rw [this]; exact hmem k
  · rw [not_exists] at hqμ
    choose a ha using approx hμ hinj hq hqμ
    have h1 : Tendsto (fun n => ∑ k ∈ range n, a n k • pw (μ k) (hμ k).le) atTop (𝓝 (pw q hq.le)) := by
      rw [tendsto_iff_norm_sub_tendsto_zero]
      refine squeeze_zero (fun _ => norm_nonneg _) (fun n => ?_) h
      refine (ContinuousMap.norm_le _ (Finset.prod_nonneg fun _ _ => abs_nonneg _)).2 fun x => ?_
      rw [Real.norm_eq_abs, ContinuousMap.sub_apply, abs_sub_comm, ContinuousMap.sum_apply]
      exact ha n x x.2
    exact hV.mem_of_tendsto h1 (.of_forall fun n => V.sum_mem fun k _ => V.smul_mem _ (hmem k))

/-- If the exponents converge to a positive limit `L`, then we obtain all powers `x^q` with `0 < q < 2 L`. -/
theorem mem_of_limit {V : Submodule ℝ C(Icc (0 : ℝ) 1, ℝ)} (hV : IsClosed (V : Set C(Icc (0 : ℝ) 1, ℝ)))
    {μ : ℕ → ℝ} (hμ : ∀ k, 0 < μ k) (hinj : Function.Injective μ) (hmem : ∀ k, pw (μ k) (hμ k).le ∈ V)
    {L : ℝ} (hL : 0 < L) (hlim : Tendsto μ atTop (𝓝 L)) {q : ℝ} (hq : 0 < q) (hqL : q < 2 * L) :
    pw q hq.le ∈ V := by
  refine mem_of_prod hV hμ hinj hmem hq ?_
  have h1 : Tendsto (fun k => |1 - q / μ k|) atTop (𝓝 |1 - q / L|) :=
    ((tendsto_const_nhds.sub (tendsto_const_nhds.div hlim hL.ne')).abs)
  have h2 : |1 - q / L| < 1 := by
    have h3 : 0 < q / L := by positivity
    have h4 : q / L < 2 := by rwa [div_lt_iff₀ hL]
    rw [abs_lt]; constructor <;> linarith
  obtain ⟨ρ, hρ1, hρ2⟩ := exists_between h2
  have hρ0 : 0 < ρ := (abs_nonneg _).trans_lt hρ1
  obtain ⟨N, hN⟩ := eventually_atTop.1 (h1.eventually_lt_const hρ1)
  refine prod_tendsto_zero (v := fun _ => -Real.log ρ) (N := N) (fun _ => abs_nonneg _) (fun k hk => ?_) ?_
  · rw [neg_neg, Real.exp_log hρ0]; exact (hN k hk).le
  · simp only [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
    exact tendsto_natCast_atTop_atTop.atTop_mul_const (neg_pos.2 (Real.log_neg hρ0 hρ2))

theorem mem_of_not_summable {V : Submodule ℝ C(Icc (0 : ℝ) 1, ℝ)} (hV : IsClosed (V : Set C(Icc (0 : ℝ) 1, ℝ)))
    {μ : ℕ → ℝ} (hμ : ∀ k, 0 < μ k) (hmono : StrictMono μ) (hmem : ∀ k, pw (μ k) (hμ k).le ∈ V)
    (hs : ¬ Summable fun k => 1 / μ k) {q : ℝ} (hq : 0 < q) : pw q hq.le ∈ V := by
  rcases tendsto_atTop_of_monotone hmono.monotone with h | ⟨L, hL⟩
  · refine mem_of_prod hV hμ hmono.injective hmem hq ?_
    obtain ⟨N, hN⟩ := eventually_atTop.1 (h.eventually_ge_atTop q)
    refine prod_tendsto_zero (v := fun k => q * (1 / μ k)) (N := N) (fun _ => abs_nonneg _) (fun k hk => ?_) ?_
    · have h1 : q / μ k ≤ 1 := (div_le_one (hμ k)).2 (hN k hk)
      rw [abs_of_nonneg (by linarith)]
      have := Real.add_one_le_exp (-(q * (1 / μ k)))
      have h2 : q * (1 / μ k) = q / μ k := by ring
      rw [h2] at this ⊢; linarith
    · simp_rw [← Finset.mul_sum]
      refine Tendsto.const_mul_atTop hq ?_
      refine (not_summable_iff_tendsto_nat_atTop_of_nonneg fun k => (one_div_pos.2 (hμ _)).le).1 fun h3 => hs ?_
      refine (summable_nat_add_iff N).1 ?_
      simpa [add_comm] using h3
  · -- bounded exponents
    have hL0 : 0 < L := (hμ 0).trans_le (hmono.monotone.ge_of_tendsto hL 0)
    have key : ∀ n : ℕ, ∀ q (hq : 0 < q), q < 2 ^ (n + 1) * L → pw q hq.le ∈ V := by
      intro n
      induction n with
      | zero => exact fun q hq h => mem_of_limit hV hμ hmono.injective hmem hL0 hL hq (by simpa using h)
      | succ n ih =>
        intro q hq h
        set M := 2 ^ (n + 1) * L with hM
        have hM0 : 0 < M := by positivity
        have hpos (k : ℕ) : 0 < M * (1 - 1 / ((k : ℝ) + 2)) := by
          refine mul_pos hM0 (sub_pos.2 ?_)
          rw [div_lt_one (by positivity)]; have : (0 : ℝ) ≤ k := Nat.cast_nonneg k; linarith
        refine mem_of_limit hV (μ := fun k => M * (1 - 1 / ((k : ℝ) + 2))) hpos ?_ (fun k => ih _ (hpos k) ?_) hM0 ?_ hq ?_
        · intro i j hij
          have h1 := mul_left_cancel₀ hM0.ne' hij
          have h2 : 1 / ((i : ℝ) + 2) = 1 / ((j : ℝ) + 2) := by linarith
          have h3 : (i : ℝ) + 2 = j + 2 := by rw [one_div, one_div] at h2; exact inv_injective h2
          have h4 : (i : ℝ) = j := by linarith
          exact_mod_cast h4
        · have : 0 < 1 / ((k : ℝ) + 2) := by positivity
          nlinarith
        · have h1 : Tendsto (fun k : ℕ => 1 / ((k : ℝ) + 2)) atTop (𝓝 0) := by
            refine tendsto_const_nhds.div_atTop ?_
            exact tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop
          simpa using (h1.const_sub 1).const_mul M
        · rw [hM]; rw [pow_succ] at h; linarith
    obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (q / L) (one_lt_two : (1 : ℝ) < 2)
    refine key n q hq ?_
    rw [div_lt_iff₀ hL0] at hn
    refine hn.trans_le ?_
    gcongr
    · exact one_le_two
    · omega

/-! ### Convergent series: a lower bound for the distance -/

/-- The square of the `L²([0,1])` norm of `∑ c_i x^{r_i}`, as a quadratic form in the coefficients. -/
theorem integral_sq {ι : Type*} (s : Finset ι) (r : ι → ℝ) (hr : ∀ i ∈ s, 0 ≤ r i) (c : ι → ℝ) :
    ∫ x in (0 : ℝ)..1, (∑ i ∈ s, c i * x ^ r i) ^ 2 =
      ∑ i ∈ s, ∑ j ∈ s, c i * c j / ((r i + 1 / 2) + (r j + 1 / 2)) := by
  have hcont : ∀ i ∈ s, Continuous fun x : ℝ => x ^ r i := fun i hi => Real.continuous_rpow_const (hr i hi)
  have h1 (x : ℝ) : (∑ i ∈ s, c i * x ^ r i) ^ 2 = ∑ i ∈ s, ∑ j ∈ s, c i * c j * (x ^ r i * x ^ r j) := by
    rw [sq, Finset.sum_mul_sum]
    exact Finset.sum_congr rfl fun i _ => Finset.sum_congr rfl fun j _ => by ring
  simp_rw [h1]
  have hint (i) (hi : i ∈ s) (j) (hj : j ∈ s) : IntervalIntegrable (fun x : ℝ => c i * c j * (x ^ r i * x ^ r j))
      MeasureTheory.volume 0 1 :=
    (continuous_const.mul ((hcont i hi).mul (hcont j hj))).intervalIntegrable _ _
  rw [intervalIntegral.integral_finsetSum fun i hi => by
    have := IntervalIntegrable.sum s (fun j hj => hint i hi j hj)
    simpa [Finset.sum_fn] using this]
  refine Finset.sum_congr rfl fun i hi => ?_
  rw [intervalIntegral.integral_finsetSum fun j hj => hint i hi j hj]
  refine Finset.sum_congr rfl fun j hj => ?_
  rw [intervalIntegral.integral_const_mul]
  have h2 : ∫ x in (0 : ℝ)..1, x ^ r i * x ^ r j = ∫ x in (0 : ℝ)..1, x ^ (r i + r j) := by
    refine intervalIntegral.integral_congr_ae (.of_forall fun x hx => ?_)
    rw [uIoc_of_le zero_le_one] at hx
    rw [Real.rpow_add hx.1]
  have h3 : 0 ≤ r i + r j := add_nonneg (hr i hi) (hr j hj)
  rw [h2, integral_rpow (Or.inl (by linarith)), Real.one_rpow, Real.zero_rpow (by linarith), sub_zero,
    div_eq_mul_one_div (c i * c j)]
  congr 2; ring

/-- Multiplication of the coefficients by the factors `(b_i - a)/(b_i + a)` does not increase the quadratic form. -/
theorem form_le {ι : Type*} (s : Finset ι) (b : ι → ℝ) (hb : ∀ i ∈ s, 0 < b i) {a : ℝ} (ha : 0 < a) (c : ι → ℝ) :
    ∑ i ∈ s, ∑ j ∈ s, (c i * ((b i - a) / (b i + a))) * (c j * ((b j - a) / (b j + a))) / (b i + b j) ≤
      ∑ i ∈ s, ∑ j ∈ s, c i * c j / (b i + b j) := by
  have h1 : ∑ i ∈ s, ∑ j ∈ s, c i * c j / (b i + b j) -
      ∑ i ∈ s, ∑ j ∈ s, (c i * ((b i - a) / (b i + a))) * (c j * ((b j - a) / (b j + a))) / (b i + b j) =
      2 * a * (∑ i ∈ s, c i / (b i + a)) ^ 2 := by
    rw [sq, Finset.sum_mul_sum, Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun i hi => ?_
    rw [Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun j hj => ?_
    have := hb i hi
    have := hb j hj
    field_simp
    ring
  have h2 : 0 ≤ 2 * a * (∑ i ∈ s, c i / (b i + a)) ^ 2 := by positivity
  linarith

/-- The distance of `x^q` from combinations of the powers `x^{μ_k}`, `k < n`. -/
theorem dist_ge {μ : ℕ → ℝ} (hμ : ∀ k, 0 ≤ μ k) {q : ℝ} (hq : 0 ≤ q) (n : ℕ) (a : ℕ → ℝ) {ε : ℝ}
    (hε : ∀ x ∈ Icc (0 : ℝ) 1, |x ^ q - ∑ k ∈ range n, a k * x ^ μ k| ≤ ε) :
    (∏ k ∈ range n, ((q - μ k) / (q + μ k + 1))) ^ 2 / (2 * q + 1) ≤ ε ^ 2 := by
  -- the exponent `q` has the index `none`
  let r : Option ℕ → ℝ := fun o => o.elim q μ
  let s : Finset (Option ℕ) := insertNone (range n)
  have hr : ∀ i ∈ s, 0 ≤ r i := by rintro (_ | i) - <;> simp [r, hq, hμ]
  have hb : ∀ i ∈ s, 0 < r i + 1 / 2 := fun i hi => by have := hr i hi; linarith
  let Q : (Option ℕ → ℝ) → ℝ := fun c => ∑ i ∈ s, ∑ j ∈ s, c i * c j / ((r i + 1 / 2) + (r j + 1 / 2))
  let c : ℕ → Option ℕ → ℝ := fun m o => o.elim 1 (fun k => -a k) *
    ∏ k ∈ range m, ((r o + 1 / 2 - (μ k + 1 / 2)) / (r o + 1 / 2 + (μ k + 1 / 2)))
  have hstep (m : ℕ) : Q (c (m + 1)) ≤ Q (c m) := by
    have h := form_le s (fun i => r i + 1 / 2) hb (a := μ m + 1 / 2) (by have := hμ m; linarith) (c m)
    have e (o : Option ℕ) : c (m + 1) o = c m o * ((r o + 1 / 2 - (μ m + 1 / 2)) / (r o + 1 / 2 + (μ m + 1 / 2))) := by
      simp only [c, Finset.prod_range_succ]; ring
    simp only [Q, e]
    exact h
  have hanti : ∀ m, Q (c m) ≤ Q (c 0) := by
    intro m
    induction m with
    | zero => exact le_rfl
    | succ m ih => exact (hstep m).trans ih
  have h0 : Q (c 0) ≤ ε ^ 2 := by
    simp only [Q]
    rw [← integral_sq s r hr]
    have hε0 : 0 ≤ ε := (abs_nonneg _).trans (hε 0 (by simp))
    have h1 (x : ℝ) : ∑ i ∈ s, c 0 i * x ^ r i = x ^ q - ∑ k ∈ range n, a k * x ^ μ k := by
      simp only [s, Finset.sum_insertNone, c, r, Finset.range_zero, Finset.prod_empty, mul_one, Option.elim]
      simp [sub_eq_add_neg]
    have hcont : Continuous fun x : ℝ => (∑ i ∈ s, c 0 i * x ^ r i) ^ 2 :=
      (continuous_finsetSum _ fun i hi => continuous_const.mul (Real.continuous_rpow_const (hr i hi))).pow 2
    calc ∫ x in (0 : ℝ)..1, (∑ i ∈ s, c 0 i * x ^ r i) ^ 2 ≤ ∫ _x in (0 : ℝ)..1, ε ^ 2 := by
          refine intervalIntegral.integral_mono_on zero_le_one (hcont.intervalIntegrable _ _) (by simp) fun x hx => ?_
          rw [h1, ← sq_abs]
          have := hε x hx
          gcongr
      _ = ε ^ 2 := by simp
  have hfin : Q (c n) = (∏ k ∈ range n, ((q - μ k) / (q + μ k + 1))) ^ 2 / (2 * q + 1) := by
    have hz : ∀ k ∈ range n, c n (some k) = 0 := by
      intro k hk
      simp only [c]
      rw [Finset.prod_eq_zero hk (by simp [r]), mul_zero]
    have hnone : c n none = ∏ k ∈ range n, ((q - μ k) / (q + μ k + 1)) := by
      simp only [c, r, Option.elim, one_mul]
      refine Finset.prod_congr rfl fun k _ => ?_
      congr 1 <;> ring
    simp only [Q, s, Finset.sum_insertNone]
    rw [Finset.sum_eq_zero (s := range n) fun k hk => by rw [hz k hk]; ring,
      Finset.sum_eq_zero (s := range n) fun k hk => by rw [hz k hk]; simp]
    rw [hnone]; simp only [r, Option.elim]
    rw [add_zero, add_zero, sq]; congr 1; ring
  rw [← hfin]
  exact (hanti n).trans h0

theorem one_sub_sum_le (s : Finset ℕ) (u : ℕ → ℝ) (h0 : ∀ k ∈ s, 0 ≤ u k) (h1 : ∀ k ∈ s, u k ≤ 1) :
    1 - ∑ k ∈ s, u k ≤ ∏ k ∈ s, (1 - u k) := by
  induction s using Finset.induction with
  | empty => simp
  | insert i s hi ih =>
    rw [Finset.sum_insert hi, Finset.prod_insert hi]
    have h2 := ih (fun k hk => h0 k (Finset.mem_insert_of_mem hk)) fun k hk => h1 k (Finset.mem_insert_of_mem hk)
    have h3 := h0 i (Finset.mem_insert_self _ _)
    have h4 := h1 i (Finset.mem_insert_self _ _)
    have h5 : 0 ≤ ∑ k ∈ s, u k := Finset.sum_nonneg fun k hk => h0 k (Finset.mem_insert_of_mem hk)
    have h6 := mul_le_mul_of_nonneg_left h2 (by linarith : 0 ≤ 1 - u i)
    nlinarith

/-- If `∑ 1/μ_k` converges, then the partial products are bounded away from zero. -/
theorem prod_ge {μ : ℕ → ℝ} (hμ : ∀ k, 0 < μ k) (hs : Summable fun k => 1 / μ k) {q : ℝ} (hq : 0 ≤ q)
    (hqμ : ∀ k, q ≠ μ k) : ∃ δ > 0, ∀ n, δ ≤ |∏ k ∈ range n, ((q - μ k) / (q + μ k + 1))| := by
  set u : ℕ → ℝ := fun k => (2 * q + 1) * (1 / μ k) with hu
  have hsu : Summable u := hs.mul_left _
  have hu0 (k) : 0 ≤ u k := mul_nonneg (by linarith) (one_div_pos.2 (hμ k)).le
  obtain ⟨N, hN⟩ : ∃ N, ∑' k, u (k + N) < 1 / 2 :=
    ((tendsto_sum_nat_add u).eventually_lt_const (by norm_num)).exists
  have hsN : Summable fun k => u (k + N) := (summable_nat_add_iff N).2 hsu
  have htail (m : ℕ) : ∑ k ∈ range m, u (N + k) ≤ 1 / 2 := by
    have := hsN.sum_le_tsum (range m) fun k _ => hu0 _
    simp only [add_comm _ N] at this hN
    linarith
  have hfac (k : ℕ) : 0 < |(q - μ k) / (q + μ k + 1)| := by
    have := hμ k
    exact abs_pos.2 (div_ne_zero (sub_ne_zero.2 (hqμ k)) (by positivity))
  have hfac1 (k : ℕ) : |(q - μ k) / (q + μ k + 1)| ≤ 1 := by
    have := hμ k
    rw [abs_div, abs_of_pos (by positivity : 0 < q + μ k + 1), div_le_one (by positivity), abs_le]
    constructor <;> linarith
  have hfac2 (k : ℕ) : 1 - u k ≤ |(q - μ k) / (q + μ k + 1)| := by
    have hk := hμ k
    have h1 : 1 - u k ≤ (μ k - q) / (q + μ k + 1) := by
      rw [le_div_iff₀ (by positivity), hu]
      have h2 : (2 * q + 1) * (1 / μ k) * (q + μ k + 1) = (2 * q + 1) + (2 * q + 1) * (q + 1) / μ k := by
        field_simp; ring
      have h3 : 0 ≤ (2 * q + 1) * (q + 1) / μ k := by positivity
      simp only; rw [sub_mul, h2]; linarith
    refine h1.trans ?_
    rw [show (q - μ k) / (q + μ k + 1) = -((μ k - q) / (q + μ k + 1)) by ring, abs_neg]
    exact le_abs_self _
  have huN (k : ℕ) : u (N + k) ≤ 1 := by
    have := Finset.single_le_sum (f := fun k => u (N + k)) (fun k _ => hu0 _) (Finset.mem_range.2 (Nat.lt_succ_self k))
    exact (this.trans (htail (k + 1))).trans (by norm_num)
  refine ⟨(∏ k ∈ range N, |(q - μ k) / (q + μ k + 1)|) * (1 / 2), by
    have := Finset.prod_pos fun k (_ : k ∈ range N) => hfac k
    positivity, fun n => ?_⟩
  rw [Finset.abs_prod]
  have hP : 0 ≤ ∏ k ∈ range N, |(q - μ k) / (q + μ k + 1)| := Finset.prod_nonneg fun _ _ => abs_nonneg _
  rcases le_total n N with hn | hn
  · calc _ ≤ ∏ k ∈ range N, |(q - μ k) / (q + μ k + 1)| := by linarith
      _ ≤ _ := Finset.prod_le_prod_of_subset_of_le_one₀ (Finset.range_mono hn) (fun _ _ => abs_nonneg _)
        fun k _ _ => hfac1 k
  · obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hn
    rw [Finset.prod_range_add]
    refine mul_le_mul_of_nonneg_left ?_ hP
    calc (1 : ℝ) / 2 ≤ 1 - ∑ k ∈ range m, u (N + k) := by linarith [htail m]
      _ ≤ ∏ k ∈ range m, (1 - u (N + k)) := one_sub_sum_le _ (fun k => u (N + k)) (fun k _ => hu0 _) fun k _ => huN k
      _ ≤ _ := Finset.prod_le_prod₀ (fun k _ => by linarith [huN k]) fun k _ => hfac2 _

/-! ### The theorem -/

/-- Q3527129, **Müntz–Szász theorem**: let `0 < λ_0 < λ_1 < …` be an increasing sequence of real numbers. The linear
span of the functions `1, x^{λ_0}, x^{λ_1}, …` is dense in the space `C([0, 1])` of continuous functions with the
maximum norm if and only if the series `∑ 1/λ_k` diverges. -/
theorem muntz_szasz {μ : ℕ → ℝ} (hμ : ∀ k, 0 < μ k) (hmono : StrictMono μ) :
    (Submodule.span ℝ (insert 1 (range fun k => pw (μ k) (hμ k).le))).topologicalClosure = ⊤ ↔
      ¬ Summable fun k => 1 / μ k := by
  set W := Submodule.span ℝ (insert 1 (Set.range fun k => pw (μ k) (hμ k).le)) with hW
  constructor
  · intro hdense hs
    -- choose an exponent which does not occur
    obtain ⟨q, hq0, hqμ⟩ : ∃ q, 0 < q ∧ ∀ k, q ≠ μ k :=
      ⟨μ 0 / 2, by have := hμ 0; positivity, fun k h => by
        have h1 := hmono.monotone (Nat.zero_le k); have := hμ 0; linarith⟩
    obtain ⟨δ, hδ, hprod⟩ := prod_ge hμ hs hq0.le hqμ
    set ε := δ * (q / (q + 1)) / (2 * q + 1) with hε
    have hε0 : 0 < ε := by positivity
    have hmem : pw q hq0.le ∈ closure (W : Set C(Icc (0 : ℝ) 1, ℝ)) := by
      rw [← Submodule.topologicalClosure_coe, hdense]; trivial
    obtain ⟨p, hp, hdist⟩ := Metric.mem_closure_iff.1 hmem ε hε0
    -- the function `p` is a finite combination
    obtain ⟨n, a, a', hpa⟩ : ∃ (n : ℕ) (a : ℕ → ℝ) (a' : ℝ), ∀ x : Icc (0 : ℝ) 1,
        p x = a' + ∑ k ∈ Finset.range n, a k * (x : ℝ) ^ μ k := by
      refine Submodule.span_induction (p := fun p _ => ∃ (n : ℕ) (a : ℕ → ℝ) (a' : ℝ), ∀ x : Icc (0 : ℝ) 1,
        p x = a' + ∑ k ∈ Finset.range n, a k * (x : ℝ) ^ μ k) ?_ ?_ ?_ ?_ hp
      · rintro p (rfl | ⟨k, rfl⟩)
        · exact ⟨0, 0, 1, fun x => by simp⟩
        · refine ⟨k + 1, Pi.single k 1, 0, fun x => ?_⟩
          rw [Finset.sum_eq_single k]
          · simp [pw]
          · intro j _ hj; simp [Pi.single_eq_of_ne hj]
          · simp
      · exact ⟨0, 0, 0, fun x => by simp⟩
      · rintro f g - - ⟨n, a, a', h⟩ ⟨m, b, b', h'⟩
        refine ⟨max n m, fun k => (if k < n then a k else 0) + if k < m then b k else 0, a' + b', fun x => ?_⟩
        rw [ContinuousMap.add_apply, h, h']
        have e (l : ℕ) (hl : l ≤ max n m) (a : ℕ → ℝ) : ∑ k ∈ Finset.range l, a k * (x : ℝ) ^ μ k =
            ∑ k ∈ Finset.range (max n m), (if k < l then a k else 0) * (x : ℝ) ^ μ k := by
          simp_rw [ite_mul, zero_mul]
          rw [← Finset.sum_filter]
          refine Finset.sum_congr ?_ fun _ _ => rfl
          ext k; simp only [Finset.mem_filter, Finset.mem_range]; omega
        rw [e n (le_max_left _ _), e m (le_max_right _ _)]
        simp_rw [add_mul]
        rw [Finset.sum_add_distrib]; ring
      · rintro c f - ⟨n, a, a', h⟩
        refine ⟨n, fun k => c * a k, c * a', fun x => ?_⟩
        rw [ContinuousMap.smul_apply, h, smul_eq_mul, mul_add, Finset.mul_sum]
        simp only [mul_assoc]
    -- the exponents with `0` in front
    let μ' : ℕ → ℝ := fun k => Nat.casesOn k 0 μ
    let b : ℕ → ℝ := fun k => Nat.casesOn k a' a
    have hμ' : ∀ k, 0 ≤ μ' k := by rintro (_ | k); exacts [le_rfl, (hμ k).le]
    have h1 := dist_ge hμ' hq0.le (n + 1) b (ε := ε) (fun x hx => by
      rw [Finset.sum_range_succ']
      have h2 := ContinuousMap.dist_apply_le_dist (f := pw q hq0.le) (g := p) ⟨x, hx⟩
      rw [Real.dist_eq, hpa] at h2
      have h3 : ∑ k ∈ Finset.range n, b (k + 1) * x ^ μ' (k + 1) + b 0 * x ^ μ' 0 =
          a' + ∑ k ∈ Finset.range n, a k * x ^ μ k := by
        simp [b, μ', add_comm]
      rw [h3]
      exact h2.trans hdist.le)
    rw [Finset.prod_range_succ'] at h1
    have h4 : ∏ k ∈ Finset.range n, ((q - μ' (k + 1)) / (q + μ' (k + 1) + 1)) =
      ∏ k ∈ Finset.range n, ((q - μ k) / (q + μ k + 1)) := rfl
    have h5 : (q - μ' 0) / (q + μ' 0 + 1) = q / (q + 1) := by simp [μ']
    rw [h4, h5, mul_pow, ← sq_abs (∏ k ∈ Finset.range n, _)] at h1
    have h6 : δ ^ 2 * (q / (q + 1)) ^ 2 / (2 * q + 1) ≤ ε ^ 2 := by
      refine le_trans ?_ h1
      have := hprod n
      gcongr
    have hκ : 0 < δ * (q / (q + 1)) := by positivity
    rw [hε, ← mul_pow] at h6
    set κ := δ * (q / (q + 1))
    have h7 : (κ / (2 * q + 1)) ^ 2 = κ ^ 2 / (2 * q + 1) * (2 * q + 1)⁻¹ := by field_simp
    have h8 : (2 * q + 1)⁻¹ < 1 := inv_lt_one_of_one_lt₀ (by linarith)
    have h9 : 0 < κ ^ 2 / (2 * q + 1) := by positivity
    rw [h7] at h6
    nlinarith
  · intro hs
    have hV : IsClosed (W.topologicalClosure : Set C(Icc (0 : ℝ) 1, ℝ)) := W.isClosed_topologicalClosure
    have hone : (1 : C(Icc (0 : ℝ) 1, ℝ)) ∈ W.topologicalClosure :=
      W.le_topologicalClosure (Submodule.subset_span (Set.mem_insert _ _))
    have hpow : ∀ k, pw (μ k) (hμ k).le ∈ W.topologicalClosure := fun k =>
      W.le_topologicalClosure (Submodule.subset_span (Set.mem_insert_of_mem _ ⟨k, rfl⟩))
    have hmon : ∀ p : Polynomial ℝ, p.toContinuousMapOn (Icc (0 : ℝ) 1) ∈ W.topologicalClosure := by
      intro p
      induction p using Polynomial.induction_on' with
      | add p q hp hq =>
        have : (p + q).toContinuousMapOn (Icc (0 : ℝ) 1) = p.toContinuousMapOn _ + q.toContinuousMapOn _ := by
          ext x; simp
        rw [this]; exact Submodule.add_mem _ hp hq
      | monomial n c =>
        rcases Nat.eq_zero_or_pos n with rfl | hn
        · have : (Polynomial.monomial 0 c).toContinuousMapOn (Icc (0 : ℝ) 1) = c • 1 := by ext x; simp
          rw [this]; exact Submodule.smul_mem _ _ hone
        · have hn' : (0 : ℝ) < n := by exact_mod_cast hn
          have : (Polynomial.monomial n c).toContinuousMapOn (Icc (0 : ℝ) 1) = c • pw n hn'.le := by
            ext x; simp [pw]
          rw [this]; exact Submodule.smul_mem _ _ (mem_of_not_summable hV hμ hmono hpow hs hn')
    have hpoly : (polynomialFunctions (Icc (0 : ℝ) 1)).topologicalClosure = ⊤ :=
      polynomialFunctions_closure_eq_top 0 1
    refine eq_top_iff.2 fun f _ => ?_
    have hf : f ∈ closure (polynomialFunctions (Icc (0 : ℝ) 1) : Set C(Icc (0 : ℝ) 1, ℝ)) := by
      rw [← Subalgebra.topologicalClosure_coe, hpoly]; trivial
    refine closure_minimal ?_ hV hf
    rintro _ ⟨p, -, rfl⟩
    exact hmon p

end Thousand.Muntz
