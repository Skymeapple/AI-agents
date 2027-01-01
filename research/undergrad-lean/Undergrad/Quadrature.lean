import Mathlib

/-! # Numerical integration: rectangle rule, product rule, Monte Carlo (154-158) -/

namespace Undergrad.Quadrature

open Set Filter Topology MeasureTheory intervalIntegral

/-- The left rectangle rule with `n` equal steps on `[a, b]`. -/
noncomputable def rectangle (f : ℝ → ℝ) (a b : ℝ) (n : ℕ) : ℝ :=
  (b - a) / n * ∑ k ∈ Finset.range n, f (a + k * ((b - a) / n))

/-- Error of one rectangle: `K h² / 2` for a `K`-Lipschitz integrand. -/
theorem rectangle_one {f : ℝ → ℝ} {c h K : ℝ} (hh : 0 ≤ h)
    (hf : ∀ x ∈ Icc c (c + h), ∀ y ∈ Icc c (c + h), |f x - f y| ≤ K * |x - y|)
    (hi : IntervalIntegrable f volume c (c + h)) :
    |(∫ x in c..(c + h), f x) - h * f c| ≤ K * h ^ 2 / 2 := by
  have h1 : (∫ x in c..(c + h), f x) - h * f c = ∫ x in c..(c + h), (f x - f c) := by
    rw [integral_sub hi (by simp), intervalIntegral.integral_const]; simp
  have h2 : ∫ x in c..(c + h), K * (x - c) = K * h ^ 2 / 2 := by
    rw [intervalIntegral.integral_const_mul, integral_comp_sub_right (fun x => x) c, integral_id]
    ring
  rw [h1, ← h2, ← Real.norm_eq_abs]
  refine norm_integral_le_of_norm_le (by linarith) ?_ (Continuous.intervalIntegrable (by fun_prop) _ _)
  refine Eventually.of_forall fun x hx => ?_
  have := hf x (Ioc_subset_Icc_self hx) c ⟨le_refl _, by linarith⟩
  rwa [abs_of_nonneg (show 0 ≤ x - c by linarith [hx.1])] at this

/-- Entries 154, 155, 157, **rectangle method** with error estimate: for a `K`-Lipschitz function on
`[a, b]` the error with `n` steps is at most `K (b - a)² / (2 n)`. -/
theorem rectangle_error {f : ℝ → ℝ} {a b K : ℝ} (hab : a ≤ b)
    (hf : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, |f x - f y| ≤ K * |x - y|) {n : ℕ} (hn : 0 < n) :
    |(∫ x in a..b, f x) - rectangle f a b n| ≤ K * (b - a) ^ 2 / (2 * n) := by
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  set h := (b - a) / n with hh
  have hh0 : 0 ≤ h := div_nonneg (by linarith) hn'.le
  have hnh : n * h = b - a := by rw [hh]; field_simp
  let u : ℕ → ℝ := fun k => a + k * h
  have hu : ∀ k, u (k + 1) = u k + h := fun k => by simp only [u]; push_cast; ring
  have hsub : ∀ k < n, Icc (u k) (u k + h) ⊆ Icc a b := fun k hk => by
    have : (k : ℝ) + 1 ≤ n := by exact_mod_cast hk
    apply Icc_subset_Icc
    · simp only [u]; nlinarith [(Nat.cast_nonneg k : (0 : ℝ) ≤ k)]
    · simp only [u]; nlinarith
  have hc : ContinuousOn f (Icc a b) := by
    refine (LipschitzOnWith.of_dist_le_mul (K := K.toNNReal) fun x hx y hy => ?_).continuousOn
    rw [Real.dist_eq, Real.dist_eq]
    exact (hf x hx y hy).trans (mul_le_mul_of_nonneg_right (Real.le_coe_toNNReal K) (abs_nonneg _))
  have hi : ∀ k < n, IntervalIntegrable f volume (u k) (u (k + 1)) := fun k hk => by
    rw [hu]
    exact (hc.mono (hsub k hk)).intervalIntegrable_of_Icc (by linarith)
  have hsum : ∫ x in a..b, f x = ∑ k ∈ Finset.range n, ∫ x in u k..u (k + 1), f x := by
    rw [sum_integral_adjacent_intervals hi]
    simp only [u]; rw [hnh]; simp
  rw [hsum, rectangle, ← hh, Finset.mul_sum, ← Finset.sum_sub_distrib]
  calc _ ≤ ∑ k ∈ Finset.range n, |(∫ x in u k..u (k + 1), f x) - h * f (a + k * h)| :=
        Finset.abs_sum_le_sum_abs _ _
    _ ≤ ∑ k ∈ Finset.range n, K * h ^ 2 / 2 := by
        refine Finset.sum_le_sum fun k hk => ?_
        have hk := Finset.mem_range.1 hk
        have hi' := hi k hk
        rw [hu] at hi' ⊢
        exact rectangle_one hh0
          (fun x hx y hy => hf x (hsub k hk hx) y (hsub k hk hy)) hi'
    _ = _ := by rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul, hh]; field_simp

/-- Entry 157, the rectangle rule converges, at rate `1 / n`, for Lipschitz integrands. -/
theorem rectangle_tendsto {f : ℝ → ℝ} {a b K : ℝ} (hab : a ≤ b)
    (hf : ∀ x ∈ Icc a b, ∀ y ∈ Icc a b, |f x - f y| ≤ K * |x - y|) :
    Tendsto (rectangle f a b) atTop (𝓝 (∫ x in a..b, f x)) := by
  rw [tendsto_iff_dist_tendsto_zero]
  have hlim : Tendsto (fun n : ℕ => K * (b - a) ^ 2 / 2 / (n : ℝ)) atTop (𝓝 0) :=
    tendsto_const_div_atTop_nhds_zero_nat _
  refine squeeze_zero' (Eventually.of_forall fun _ => dist_nonneg) ?_ hlim
  filter_upwards [eventually_gt_atTop 0] with n hn
  rw [dist_comm, Real.dist_eq]
  exact (rectangle_error hab hf hn).trans_eq (by field_simp)

/-- Entry 158, **numerical computation of a double integral** by iterating the rectangle rule.
If `f` is `K`-Lipschitz in each variable on `[a, b] × [c, d]`, the product
rule with `n × m` cells has error at most
`(d - c) K (b - a)² / (2 n) + (b - a) K (d - c)² / (2 m)`. -/
theorem rectangle_double_error {f : ℝ → ℝ → ℝ} {a b c d K : ℝ} (hab : a ≤ b) (hcd : c ≤ d)
    (h1 : ∀ y ∈ Icc c d, ∀ x ∈ Icc a b, ∀ x' ∈ Icc a b, |f x y - f x' y| ≤ K * |x - x'|)
    (h2 : ∀ x ∈ Icc a b, ∀ y ∈ Icc c d, ∀ y' ∈ Icc c d, |f x y - f x y'| ≤ K * |y - y'|)
    {n m : ℕ} (hn : 0 < n) (hm : 0 < m) :
    |(∫ x in a..b, ∫ y in c..d, f x y) -
        rectangle (fun x => rectangle (f x) c d m) a b n| ≤
      (d - c) * (K * (b - a) ^ 2 / (2 * n)) + (b - a) * (K * (d - c) ^ 2 / (2 * m)) := by
  have hn' : (0 : ℝ) < n := by exact_mod_cast hn
  let F : ℝ → ℝ := fun x => ∫ y in c..d, f x y
  have hfx : ∀ x ∈ Icc a b, IntervalIntegrable (f x) volume c d := fun x hx => by
    refine ContinuousOn.intervalIntegrable_of_Icc hcd
      (LipschitzOnWith.of_dist_le_mul (K := K.toNNReal) fun y hy y' hy' => ?_).continuousOn
    rw [Real.dist_eq, Real.dist_eq]
    exact (h2 x hx y hy y' hy').trans
      (mul_le_mul_of_nonneg_right (Real.le_coe_toNNReal K) (abs_nonneg _))
  have hF : ∀ x ∈ Icc a b, ∀ x' ∈ Icc a b, |F x - F x'| ≤ ((d - c) * K) * |x - x'| := by
    intro x hx x' hx'
    simp only [F]
    rw [← integral_sub (hfx x hx) (hfx x' hx'), ← Real.norm_eq_abs]
    refine (norm_integral_le_of_norm_le_const (C := K * |x - x'|) fun y hy => ?_).trans_eq ?_
    · rw [uIoc_of_le hcd] at hy
      exact h1 y (Ioc_subset_Icc_self hy) x hx x' hx'
    · rw [abs_of_nonneg (sub_nonneg.2 hcd)]; ring
  have e1 := rectangle_error hab hF hn
  have e2 : |rectangle F a b n - rectangle (fun x => rectangle (f x) c d m) a b n| ≤
      (b - a) * (K * (d - c) ^ 2 / (2 * m)) := by
    have hh0 : 0 ≤ (b - a) / n := div_nonneg (by linarith) hn'.le
    rw [rectangle, rectangle, ← mul_sub, ← Finset.sum_sub_distrib, abs_mul, abs_of_nonneg hh0]
    calc _ ≤ (b - a) / n * ∑ k ∈ Finset.range n, K * (d - c) ^ 2 / (2 * m) := by
          refine mul_le_mul_of_nonneg_left ((Finset.abs_sum_le_sum_abs _ _).trans
            (Finset.sum_le_sum fun k hk => ?_)) hh0
          have hk : (k : ℝ) ≤ n := by exact_mod_cast (Finset.mem_range.1 hk).le
          refine rectangle_error hcd (h2 _ ⟨?_, ?_⟩) hm
          · have : 0 ≤ (k : ℝ) * ((b - a) / n) := by positivity
            linarith
          · have : (k : ℝ) * ((b - a) / n) ≤ n * ((b - a) / n) :=
              mul_le_mul_of_nonneg_right hk hh0
            have h3 : (n : ℝ) * ((b - a) / n) = b - a := by field_simp
            linarith
      _ = _ := by rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]; field_simp
  calc _ ≤ _ := abs_sub_le _ (rectangle F a b n) _
    _ ≤ _ := add_le_add e1 e2
    _ = _ := by ring

open ProbabilityTheory in
/-- Entry 156, **Monte Carlo method**. If `X 0, X 1, …` are pairwise independent random points with
law `ν` and `f` is `ν`-integrable, the sample means of `f (X i)` converge almost surely
to `∫ f dν`. Here `ν` lives on any measurable space, so this covers integrals in any dimension. -/
theorem monte_carlo {Ω S : Type*} [MeasurableSpace Ω] [MeasurableSpace S] {P : Measure Ω}
    {ν : Measure S} {X : ℕ → Ω → S} (hX : ∀ i, Measurable (X i)) (hlaw : ∀ i, P.map (X i) = ν)
    (hind : Pairwise fun i j => IndepFun (X i) (X j) P) {f : S → ℝ} (hfm : Measurable f)
    (hf : Integrable f ν) :
    ∀ᵐ ω ∂P, Tendsto (fun n : ℕ => (∑ i ∈ Finset.range n, f (X i ω)) / n) atTop
      (𝓝 (∫ s, f s ∂ν)) := by
  have h := strong_law_ae_real (fun i => f ∘ X i) (μ := P)
    ((integrable_map_measure hfm.aestronglyMeasurable (hX 0).aemeasurable).1 (by rwa [hlaw 0]))
    (fun i j hij => (hind hij).comp hfm hfm)
    (fun i => IdentDistrib.comp ⟨(hX i).aemeasurable, (hX 0).aemeasurable, by rw [hlaw, hlaw]⟩ hfm)
  have e : ∫ ω, (f ∘ X 0) ω ∂P = ∫ s, f s ∂ν := by
    rw [← hlaw 0, integral_map (hX 0).aemeasurable hfm.aestronglyMeasurable]; rfl
  rw [e] at h
  exact h

open ProbabilityTheory in
/-- Entry 156, error of the Monte Carlo method: the mean square error is `Var f / n`. -/
theorem monte_carlo_variance {Ω S : Type*} [MeasurableSpace Ω] [MeasurableSpace S] {P : Measure Ω}
    [IsProbabilityMeasure P] {ν : Measure S} {X : ℕ → Ω → S} (hX : ∀ i, Measurable (X i))
    (hlaw : ∀ i, P.map (X i) = ν) (hind : Pairwise fun i j => IndepFun (X i) (X j) P)
    {f : S → ℝ} (hfm : Measurable f) (hf : MemLp f 2 ν) {n : ℕ} (hn : 0 < n) :
    ∫ ω, ((∑ i ∈ Finset.range n, f (X i ω)) / n - ∫ s, f s ∂ν) ^ 2 ∂P = Var[f; ν] / n := by
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  have hν : IsProbabilityMeasure ν := hlaw 0 ▸ inferInstance
  have hL : ∀ i, MemLp (fun ω => f (X i ω)) 2 P := fun i =>
    (memLp_map_measure_iff hfm.aestronglyMeasurable (hX i).aemeasurable).1 (by rwa [hlaw i])
  have hE : ∀ i, ∫ ω, f (X i ω) ∂P = ∫ s, f s ∂ν := fun i => by
    rw [← hlaw i, integral_map (hX i).aemeasurable hfm.aestronglyMeasurable]
  have hV : ∀ i, Var[fun ω => f (X i ω); P] = Var[f; ν] := fun i => by
    have := variance_map (μ := P) (X := f) (Y := X i) hfm.aemeasurable (hX i).aemeasurable
    rw [hlaw i] at this; exact this.symm
  let S' : Ω → ℝ := fun ω => (n : ℝ)⁻¹ * (∑ i ∈ Finset.range n, fun ω => f (X i ω)) ω
  have hm : ∫ ω, S' ω ∂P = ∫ s, f s ∂ν := by
    simp only [S', Finset.sum_apply]
    rw [MeasureTheory.integral_const_mul, MeasureTheory.integral_finsetSum _ fun i _ => (hL i).integrable one_le_two]
    simp only [hE, Finset.sum_const, Finset.card_range, nsmul_eq_mul]; field_simp
  have hSm : AEMeasurable S' P := by
    have : Measurable S' := by
      simp only [S', Finset.sum_apply]
      exact (Finset.measurable_fun_sum _ fun i _ => hfm.comp (hX i)).const_mul _
    exact this.aemeasurable
  have hvar : Var[S'; P] = Var[f; ν] / n := by
    simp only [S']
    rw [variance_const_mul, IndepFun.variance_sum (fun i _ => hL i)
      (fun i _ j _ hij => (hind hij).comp hfm hfm)]
    simp only [hV, Finset.sum_const, Finset.card_range, nsmul_eq_mul]; field_simp
  rw [← hvar, variance_eq_integral hSm, hm]
  refine integral_congr_ae (Eventually.of_forall fun ω => ?_)
  simp only [S', Finset.sum_apply]; rw [div_eq_inv_mul]

end Undergrad.Quadrature
