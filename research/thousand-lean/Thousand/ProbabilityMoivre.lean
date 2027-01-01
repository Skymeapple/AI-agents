import Mathlib.Probability.CentralLimitTheorem
import Mathlib.Probability.HasLawExists
import Mathlib.Probability.Distributions.Binomial
import Mathlib.Analysis.SpecialFunctions.Stirling
import Mathlib.Tactic
import Undergrad.Probability

/-!
# The theorem of de Moivre–Laplace

The local form (the binomial probabilities near the mean are asymptotic to the normal density) is
proved with Stirling's formula, the integral form is deduced from the central limit theorem.
-/

open MeasureTheory ProbabilityTheory Filter Topology
open scoped unitInterval Nat

namespace Thousand.Moivre

/-- The binomial probability of `k` successes in `n` trials. -/
noncomputable def binom (p : ℝ) (n k : ℕ) : ℝ := n.choose k * p ^ k * (1 - p) ^ (n - k)

/-- `binom p n k` is the mass of the binomial law `Bin(n, p)` at `k`. -/
theorem binomial_real_singleton_eq_binom (p : I) (n k : ℕ) : Bin(n, p).real {k} = binom p n k :=
  binomial_real_singleton n k p

/-- The normal approximation `(2π n p q)^(-1/2) exp (-(k - n p)² / (2 n p q))`, `q = 1 - p`. -/
noncomputable def normalApprox (p : ℝ) (n k : ℕ) : ℝ :=
  (√(2 * Real.pi * n * p * (1 - p)))⁻¹ * Real.exp (-(k - n * p) ^ 2 / (2 * n * p * (1 - p)))

/-- Second order Taylor estimate for `(1 + u) log (1 + u)`. -/
theorem abs_mul_log_sub_le {u : ℝ} (hu : |u| ≤ 1 / 2) :
    |(1 + u) * Real.log (1 + u) - u - u ^ 2 / 2| ≤ 4 * |u| ^ 3 := by
  have h := Real.abs_log_sub_add_sum_range_le (x := -u) (by rw [abs_neg]; linarith) 2
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, abs_neg, sub_neg_eq_add] at h
  set r := Real.log (1 + u) - u + u ^ 2 / 2 with hr
  have h1 : |r| ≤ 2 * |u| ^ 3 := by
    have e : r = 0 + (-u) ^ (0 + 1) / ((0 : ℕ) + 1) + (-u) ^ (1 + 1) / ((1 : ℕ) + 1)
        + Real.log (1 + u) := by rw [hr]; push_cast; ring
    rw [e]
    refine h.trans ?_
    rw [div_le_iff₀ (by linarith)]
    have h3 := pow_nonneg (abs_nonneg u) 3
    have h4 : |u| ^ (2 + 1) = |u| ^ 3 := rfl
    rw [h4]
    nlinarith [mul_nonneg h3 (sub_nonneg.2 hu)]
  have e : (1 + u) * Real.log (1 + u) - u - u ^ 2 / 2 = (1 + u) * r - u ^ 3 / 2 := by
    rw [hr]; ring
  rw [e]
  have h2 : |1 + u| ≤ 3 / 2 := by rw [abs_le] at hu ⊢; constructor <;> linarith
  calc _ ≤ |(1 + u) * r| + |u ^ 3 / 2| := abs_sub _ _
    _ = |1 + u| * |r| + |u| ^ 3 / 2 := by rw [abs_mul, abs_div, abs_pow]; norm_num
    _ ≤ 3 / 2 * (2 * |u| ^ 3) + |u| ^ 3 / 2 := by gcongr
    _ ≤ _ := by nlinarith [pow_nonneg (abs_nonneg u) 3]

section Local

variable {p : ℝ}

theorem log_ratio_eq (h0 : 0 < p) (h1 : p < 1) {n k : ℕ} (hk : 0 < k) (hkn : k < n) :
    Real.log (binom p n k / normalApprox p n k) =
      (Real.log (Stirling.stirlingSeq n) - Real.log (Stirling.stirlingSeq k) -
        Real.log (Stirling.stirlingSeq (n - k)) + 1 / 2 * Real.log Real.pi) +
      1 / 2 * (Real.log p + Real.log (1 - p) - Real.log (k / n) - Real.log (1 - k / n)) -
      (n * p * ((1 + (k - n * p) / (n * p)) * Real.log (1 + (k - n * p) / (n * p))
          - (k - n * p) / (n * p) - ((k - n * p) / (n * p)) ^ 2 / 2) +
        n * (1 - p) * ((1 + -(k - n * p) / (n * (1 - p))) *
          Real.log (1 + -(k - n * p) / (n * (1 - p)))
          - -(k - n * p) / (n * (1 - p)) - (-(k - n * p) / (n * (1 - p))) ^ 2 / 2)) := by
  have hq : 0 < 1 - p := by linarith
  have hn : (0 : ℝ) < n := by exact_mod_cast hk.trans hkn
  have hk' : (0 : ℝ) < k := by exact_mod_cast hk
  have hm' : (0 : ℝ) < n - k := by rw [sub_pos]; exact_mod_cast hkn
  have hc : ((n - k : ℕ) : ℝ) = n - k := by rw [Nat.cast_sub hkn.le]
  have e1 : 1 + (k - n * p) / (n * p) = k / (n * p) := by field_simp; ring
  have e2 : 1 + -(k - n * p) / (n * (1 - p)) = (n - k) / (n * (1 - p)) := by field_simp; ring
  have e3 : 1 - (k : ℝ) / n = (n - k) / n := by field_simp
  have f (j : ℕ) : Real.log (Stirling.stirlingSeq j) = _ := Stirling.log_stirlingSeq_formula j
  have hfac (j : ℕ) : Real.log (j ! : ℝ) ≠ 0 ∨ True := Or.inr trivial
  have hj (j : ℕ) : (j ! : ℝ) ≠ 0 := by exact_mod_cast j.factorial_ne_zero
  have hL (x : ℝ) (hx : 0 < x) : Real.log (x / Real.exp 1) = Real.log x - 1 := by
    rw [Real.log_div hx.ne' (Real.exp_pos 1).ne', Real.log_exp]
  have hb : Real.log (binom p n k) = Real.log (n ! : ℝ) - Real.log (k ! : ℝ) -
      Real.log ((n - k) ! : ℝ) + k * Real.log p + (n - k) * Real.log (1 - p) := by
    rw [binom, Nat.cast_choose ℝ hkn.le, Real.log_mul, Real.log_mul, Real.log_div,
      Real.log_mul, Real.log_pow, Real.log_pow, hc]
    · ring
    all_goals first | exact hj _ | positivity
  have ha : Real.log (normalApprox p n k) = -(1 / 2) * (Real.log 2 + Real.log Real.pi + Real.log n +
      Real.log p + Real.log (1 - p)) - (k - n * p) ^ 2 / (2 * n * p * (1 - p)) := by
    rw [normalApprox, Real.log_mul (by positivity) (Real.exp_pos _).ne', Real.log_exp, Real.log_inv,
      Real.log_sqrt (by positivity), Real.log_mul (by positivity) hq.ne',
      Real.log_mul (by positivity) h0.ne', Real.log_mul (by positivity) hn.ne',
      Real.log_mul (by positivity) Real.pi_pos.ne']
    ring
  have hbp : binom p n k ≠ 0 := by
    have : 0 < n.choose k := Nat.choose_pos hkn.le
    unfold binom; positivity
  have hap : normalApprox p n k ≠ 0 := by unfold normalApprox; positivity
  rw [Real.log_div hbp hap, hb, ha, f, f, f, e1, e2, e3, hc, hL _ hn, hL _ hk', hL _ hm',
    Real.log_mul two_ne_zero hn.ne', Real.log_mul two_ne_zero hk'.ne',
    Real.log_mul two_ne_zero hm'.ne', Real.log_div hk'.ne' hn.ne', Real.log_div hm'.ne' hn.ne',
    Real.log_div hk'.ne' (by positivity), Real.log_div hm'.ne' (by positivity),
    Real.log_mul hn.ne' h0.ne', Real.log_mul hn.ne' hq.ne']
  field_simp
  ring

/-- The local theorem for a sequence `k n` at distance `O(√n)` of the mean `n p`. -/
theorem tendsto_ratio (h0 : 0 < p) (h1 : p < 1) {K : ℝ} {k : ℕ → ℕ}
    (hk : ∀ᶠ n in atTop, |(k n : ℝ) - n * p| ≤ K * √n) :
    Tendsto (fun n => binom p n (k n) / normalApprox p n (k n)) atTop (𝓝 1) := by
  have hq : 0 < 1 - p := by linarith
  have hsq : Tendsto (fun n : ℕ => √(n : ℝ)) atTop atTop :=
    Real.tendsto_sqrt_atTop.comp tendsto_natCast_atTop_atTop
  have hsm (c : ℝ) : Tendsto (fun n : ℕ => c / √(n : ℝ)) atTop (𝓝 0) := hsq.const_div_atTop c
  have hfrac : Tendsto (fun n => (k n : ℝ) / n) atTop (𝓝 p) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    refine squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) ?_ (hsm K)
    filter_upwards [hk, eventually_gt_atTop 0] with n hn hn0
    have hn' : (0 : ℝ) < n := by exact_mod_cast hn0
    have e : (k n : ℝ) / n - p = (k n - n * p) / n := by field_simp
    rw [e, Real.norm_eq_abs, abs_div, abs_of_pos hn', div_le_div_iff₀ hn' (by positivity)]
    calc _ ≤ K * √n * √n := by gcongr
      _ = K * n := by rw [mul_assoc, Real.mul_self_sqrt hn'.le]
  have hpos : ∀ᶠ n in atTop, 0 < k n ∧ k n < n := by
    filter_upwards [hfrac.eventually_const_lt h0, hfrac.eventually_lt_const h1,
      eventually_gt_atTop 0] with n a b c
    have hn' : (0 : ℝ) < n := by exact_mod_cast c
    rw [div_lt_one hn'] at b
    constructor
    · rcases Nat.eq_zero_or_pos (k n) with h | h
      · simp [h] at a
      · exact h
    · exact_mod_cast b
  have hk1 : Tendsto k atTop atTop := by
    have : Tendsto (fun n => (k n : ℝ)) atTop atTop := by
      have h := (hfrac.pos_mul_atTop h0 (tendsto_natCast_atTop_atTop (R := ℝ)))
      refine h.congr' ?_
      filter_upwards [eventually_gt_atTop 0] with n hn
      have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
      field_simp
    exact tendsto_natCast_atTop_iff.1 this
  have hk2 : Tendsto (fun n => n - k n) atTop atTop := by
    have : Tendsto (fun n => ((n - k n : ℕ) : ℝ)) atTop atTop := by
      have h := ((tendsto_const_nhds (x := (1 : ℝ))).sub hfrac).pos_mul_atTop hq
        (tendsto_natCast_atTop_atTop (R := ℝ))
      refine h.congr' ?_
      filter_upwards [eventually_gt_atTop 0, hpos] with n hn hh
      have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
      rw [Nat.cast_sub hh.2.le]; field_simp
    exact tendsto_natCast_atTop_iff.1 this
  have hS : Tendsto (fun n => Real.log (Stirling.stirlingSeq n)) atTop (𝓝 (Real.log √Real.pi)) :=
    Stirling.tendsto_stirlingSeq_sqrt_pi.log (by positivity)
  have t1 := (((hS.sub (hS.comp hk1)).sub (hS.comp hk2)).add_const (1 / 2 * Real.log Real.pi))
  have t2 := (((tendsto_const_nhds (x := Real.log p + Real.log (1 - p))).sub
    (hfrac.log h0.ne')).sub ((tendsto_const_nhds (x := (1 : ℝ))).sub hfrac |>.log hq.ne')).const_mul
      (1 / 2)
  -- the error term of the second order expansion
  have herr (c : ℝ) (hc : 0 < c) (d : ℕ → ℝ) (hd : ∀ᶠ n in atTop, |d n| ≤ K * √n) :
      Tendsto (fun n : ℕ => n * c * ((1 + d n / (n * c)) * Real.log (1 + d n / (n * c))
          - d n / (n * c) - (d n / (n * c)) ^ 2 / 2)) atTop (𝓝 0) := by
    refine squeeze_zero_norm' ?_ (hsm (4 * (K / c) ^ 3 * c))
    filter_upwards [hd, eventually_gt_atTop 0,
      (hsm (K / c)).eventually_le_const (show (0 : ℝ) < 1 / 2 by norm_num)] with n hn hn0 hh
    have hn' : (0 : ℝ) < n := by exact_mod_cast hn0
    have hs : 0 < √(n : ℝ) := Real.sqrt_pos.2 hn'
    have hss : √(n : ℝ) * √n = n := Real.mul_self_sqrt hn'.le
    have hu : |d n / (n * c)| ≤ K / c / √n := by
      rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < n * c), div_div,
        div_le_div_iff₀ (by positivity) (by positivity)]
      calc |d n| * (c * √n) ≤ K * √n * (c * √n) := by gcongr
        _ = K * ((√n * √n) * c) := by ring
        _ = _ := by rw [hss]
    rw [Real.norm_eq_abs, abs_mul, abs_of_pos (by positivity : (0 : ℝ) < n * c)]
    calc _ ≤ n * c * (4 * |d n / (n * c)| ^ 3) := by
          gcongr; exact abs_mul_log_sub_le (hu.trans hh)
      _ ≤ n * c * (4 * (K / c / √n) ^ 3) := by gcongr
      _ = 4 * (K / c) ^ 3 * c * (n / (√n * √n * √n)) := by field_simp
      _ = _ := by rw [hss]; field_simp
  have t3 := (herr p h0 (fun n => k n - n * p) hk).add
    (herr (1 - p) hq (fun n => -(k n - n * p)) (by simpa only [abs_neg] using hk))
  have t := (t1.add t2).sub t3
  have e : Real.log √Real.pi - Real.log √Real.pi - Real.log √Real.pi + 1 / 2 * Real.log Real.pi +
      1 / 2 * (Real.log p + Real.log (1 - p) - Real.log p - Real.log (1 - p)) - (0 + 0) = 0 := by
    rw [Real.log_sqrt Real.pi_pos.le]; ring
  rw [e] at t
  have t' := (Real.continuous_exp.tendsto 0).comp t
  rw [Real.exp_zero] at t'
  refine t'.congr' ?_
  filter_upwards [hpos] with n hn
  have hpos' : 0 < binom p n (k n) / normalApprox p n (k n) := by
    have : 0 < n.choose (k n) := Nat.choose_pos hn.2.le
    have : 0 < n := hn.1.trans hn.2
    unfold binom normalApprox; positivity
  rw [← Real.exp_log hpos', log_ratio_eq h0 h1 hn.1 hn.2]
  rfl

/-- Q1855610, **Theorem of de Moivre–Laplace** (local form): let `0 < p < 1` and `q = 1 - p`. The ratio
of the binomial probability `(n choose k) p^k q^(n-k)` and of
`(2π n p q)^(-1/2) exp (-(k - n p)² / (2 n p q))` tends to `1` as `n → ∞`, uniformly for all `k` in a
neighbourhood `|k - n p| ≤ K √n` of the mean, for each constant `K`. -/
theorem de_moivre_laplace_local (h0 : 0 < p) (h1 : p < 1) (K : ℝ) {ε : ℝ} (hε : 0 < ε) :
    ∀ᶠ n : ℕ in atTop, ∀ k : ℕ, |(k : ℝ) - n * p| ≤ K * √n →
      |binom p n k / normalApprox p n k - 1| < ε := by
  classical
  let bad (n k : ℕ) : Prop := |(k : ℝ) - n * p| ≤ K * √n ∧ ε ≤ |binom p n k / normalApprox p n k - 1|
  let k : ℕ → ℕ := fun n => if h : ∃ k, bad n k then h.choose else ⌊n * p⌋₊
  have hk : ∀ᶠ n : ℕ in atTop, |(k n : ℝ) - n * p| ≤ max K 1 * √n := by
    filter_upwards [eventually_ge_atTop 1] with n hn
    have hn' : (1 : ℝ) ≤ √n := Real.one_le_sqrt.2 (by exact_mod_cast hn)
    by_cases h : ∃ k, bad n k
    · simp only [k, dif_pos h]
      exact h.choose_spec.1.trans (by gcongr; exact le_max_left _ _)
    · simp only [k, dif_neg h]
      have a1 := Nat.floor_le (show (0 : ℝ) ≤ n * p by positivity)
      have a2 := Nat.lt_floor_add_one ((n : ℝ) * p)
      have : |(⌊(n : ℝ) * p⌋₊ : ℝ) - n * p| ≤ 1 := by rw [abs_le]; constructor <;> linarith
      calc _ ≤ (1 : ℝ) * 1 := by simpa using this
        _ ≤ _ := by gcongr; exact le_max_right _ _
  have h := Metric.tendsto_nhds.1 (tendsto_ratio h0 h1 hk) ε hε
  filter_upwards [h] with n hn k' hk'
  by_contra hcon
  have hb : ∃ k, bad n k := ⟨k', hk', not_lt.1 hcon⟩
  have : k n = hb.choose := dif_pos hb
  rw [this, Real.dist_eq] at hn
  exact absurd hb.choose_spec.2 (not_le.2 hn)

end Local

/-- Q1855610, **Theorem of de Moivre–Laplace** (integral form): let `0 < p < 1`. If `S n` counts the
successes in `n` independent trials with probability `p`, i.e. has the binomial law `Bin(n, p)`, then
for `a ≤ b` the probability of `a ≤ (S n - n p) / √(n p (1 - p)) ≤ b` tends to
`(2π)^(-1/2) ∫_a^b exp (-x² / 2) dx`. -/
theorem de_moivre_laplace (p : I) (h0 : 0 < (p : ℝ)) (h1 : (p : ℝ) < 1) {a b : ℝ} (hab : a ≤ b) :
    Tendsto (fun n : ℕ => Bin(n, p).real
      {k | ((k : ℝ) - n * p) / √(n * p * (1 - p)) ∈ Set.Icc a b}) atTop
      (𝓝 ((√(2 * Real.pi))⁻¹ * ∫ x in a..b, Real.exp (-x ^ 2 / 2))) := by
  obtain ⟨Ω, mΩ, P, X, hXm, hXl, hXi, hP⟩ := exists_iid ℕ Bin(1, p)
  have hq : 0 < 1 - (p : ℝ) := by linarith
  set v : ℝ := p * (1 - p) with hv
  have hv0 : 0 < v := by positivity
  let Y : ℕ → Ω → ℝ := fun i ω => X i ω
  have hYi : iIndepFun Y P := hXi.comp (fun _ k => (k : ℝ)) fun _ => .of_discrete
  have hYd (i : ℕ) : IdentDistrib (Y i) (Y 0) P P :=
    (IdentDistrib.mk (hXm i).aemeasurable (hXm 0).aemeasurable
      ((hXl i).map_eq.trans (hXl 0).map_eq.symm)).comp (u := fun k : ℕ => (k : ℝ)) .of_discrete
  have hmom (f : ℕ → ℝ) : ∫ ω, f (X 0 ω) ∂P = (1 - p) * f 0 + p * f 1 := by
    rw [← integral_map (hXm 0).aemeasurable (Measurable.of_discrete.aestronglyMeasurable),
      (hXl 0).map_eq, integral_binomial, ← Nat.range_succ_eq_Iic]
    simp [Finset.sum_range_succ]
  have hb : ∀ᵐ ω ∂P, ‖Y 0 ω‖ ≤ 1 := by
    filter_upwards [ae_le_of_hasLaw_binomial (hXl 0)] with ω h
    simp only [Y, Real.norm_natCast]; exact_mod_cast h
  have hY2 : MemLp (Y 0) 2 P :=
    .of_bound (hYd 0).aemeasurable_fst.aestronglyMeasurable 1 hb
  have hmean : ∫ ω, Y 0 ω ∂P = p := by simpa using hmom fun k => (k : ℝ)
  have hvar : Var[Y 0; P] = v := by
    rw [variance_eq_sub hY2, hmean]
    have : ∫ ω, (Y 0 ^ 2) ω ∂P = p := by
      refine (hmom fun k => (k : ℝ) ^ 2).trans ?_
      norm_num
    rw [this, hv]; ring
  have hclt := tendstoInDistribution_inv_sqrt_mul_sum_sub (P := P) (P' := gaussianReal 0 v.toNNReal)
    (X := Y) (Y := id) (by rw [hvar]; exact HasLaw.id) hY2 hYi hYd
  have hclt2 := hclt.continuous_comp (g := fun x => x / √v) (by fun_prop)
  have hlaw : (gaussianReal 0 v.toNNReal).map ((fun x => x / √v) ∘ id) = gaussianReal 0 1 := by
    have h := (gaussianReal_div_const (X := id) (HasLaw.id (μ := gaussianReal 0 v.toNNReal)) √v).map_eq
    have e : v.toNNReal / NNReal.mk (√v ^ 2) (sq_nonneg _) = 1 := by
      ext; simp [Real.sq_sqrt hv0.le, hv0.le, hv0.ne']
    simpa [e] using h
  have hnull : (gaussianReal 0 v.toNNReal).map ((fun x => x / √v) ∘ id) (frontier (Set.Icc a b)) = 0 := by
    rw [hlaw, frontier_Icc hab]
    have := noAtoms_gaussianReal (μ := 0) (v := 1) one_ne_zero
    exact (Set.toFinite _).measure_zero _
  have hlim := ProbabilityMeasure.tendsto_measure_of_null_frontier_of_tendsto' hclt2.tendsto
    (E := Set.Icc a b) hnull
  have hlim' := (ENNReal.tendsto_toReal (measure_ne_top _ _)).comp hlim
  have hval : ((gaussianReal 0 v.toNNReal).map ((fun x => x / √v) ∘ id) (Set.Icc a b)).toReal =
      (√(2 * Real.pi))⁻¹ * ∫ x in a..b, Real.exp (-x ^ 2 / 2) := by
    rw [hlaw, gaussianReal_apply_eq_integral _ one_ne_zero, ENNReal.toReal_ofReal
      (integral_nonneg fun _ => gaussianPDFReal_nonneg _ _ _), integral_Icc_eq_integral_Ioc,
      ← intervalIntegral.integral_of_le hab, ← intervalIntegral.integral_const_mul]
    simp [gaussianPDFReal_def]
  rw [← hval]
  refine Tendsto.congr (fun n => ?_) hlim'
  have hsum : HasLaw (∑ i : Fin n, X i) Bin(n, p) P := by
    have := Undergrad.Probability.hasLaw_sum_binomial (X := fun i : Fin n => X i) (n := fun _ => 1)
      (fun i => hXl i) (hXi.precomp Fin.val_injective)
    simpa using this
  have hmeas : Measurable fun ω => (√(n : ℝ))⁻¹ * (∑ k ∈ Finset.range n, Y k ω - n * ∫ ω, Y 0 ω ∂P) := by
    have (i : ℕ) : Measurable (Y i) := (Measurable.of_discrete (f := fun k : ℕ => (k : ℝ))).comp (hXm i)
    fun_prop
  show (P.map _ (Set.Icc a b)).toReal = _
  have hdiv : Measurable fun x : ℝ => x / √v := by fun_prop
  rw [Measure.map_apply (hdiv.comp hmeas) measurableSet_Icc, ← hsum.map_eq,
    map_measureReal_apply (by fun_prop) (MeasurableSet.of_discrete)]
  congr 2
  ext ω
  simp only [Set.mem_preimage, Function.comp, Set.mem_ofPred, hmean, Y, Finset.sum_apply]
  rw [← Fin.sum_univ_eq_sum_range (fun k => (X k ω : ℝ)), hv,
    mul_assoc (n : ℝ), Real.sqrt_mul n.cast_nonneg]
  push_cast
  rw [inv_mul_eq_div, div_div]

end Thousand.Moivre
