import Thousand.AlgebraLagrangeInversion

/-! # The Lagrange reversion theorem -/

open PowerSeries Finset Thousand.AlgebraLagrangeInversion
open scoped Topology

namespace Thousand.Algebra3LagrangeReversion

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜] [CharZero 𝕜] [CompleteSpace 𝕜]

theorem taylorSeries_deriv {a : 𝕜} {u : 𝕜 → 𝕜} : taylorSeries a (deriv u) = d⁄dX (taylorSeries a u) := by
  ext n
  rw [coeff_derivative, taylorSeries, taylorSeries, coeff_mk, coeff_mk, ← iteratedDeriv_succ', Nat.factorial_succ]
  have h1 : ((n.factorial : ℕ) : 𝕜) ≠ 0 := Nat.cast_ne_zero.2 (Nat.factorial_ne_zero _)
  have h2 : ((n + 1 : ℕ) : 𝕜) ≠ 0 := Nat.cast_ne_zero.2 (Nat.succ_ne_zero _)
  push_cast at h2 ⊢
  field_simp

/-- The derivatives of `G` with `G ∘ f = g`. -/
theorem iteratedDeriv_buermann {f g G : 𝕜 → 𝕜} {a : 𝕜} (hf : AnalyticAt 𝕜 f a) (hf' : deriv f a ≠ 0)
    (hγ : AnalyticAt 𝕜 g a) (hg : AnalyticAt 𝕜 G (f a)) (hgf : ∀ᶠ w in 𝓝 a, G (f w) = g w) {n : ℕ} (hn : 0 < n) :
    iteratedDeriv n G (f a) = iteratedDeriv (n - 1) (fun w => deriv g w * ((dslope f a w)⁻¹) ^ n) a := by
  have hs : AnalyticAt 𝕜 (dslope f a) a := hf.dslope a
  have hs0 : dslope f a a ≠ 0 := by rwa [dslope_same]
  have hi : AnalyticAt 𝕜 (fun w => (dslope f a w)⁻¹) a := hs.inv hs0
  set ψ := taylorSeries a (dslope f a) with hψ
  set φ := taylorSeries a (fun w => (dslope f a w)⁻¹) with hφ
  have hone : φ * ψ = 1 := by
    rw [hφ, hψ, ← taylorSeries_mul hi hs, ← map_one (C (R := 𝕜)), ← taylorSeries_const a 1]
    refine taylorSeries_congr ?_
    filter_upwards [hs.continuousAt.eventually_ne hs0] with w hw using inv_mul_cancel₀ hw
  have hF : taylorSeries a (fun w => f w - f a) = X * ψ := by
    have h1 : (fun w => f w - f a) = fun w => (w - a) * dslope f a w := by
      funext w; rw [← smul_eq_mul, sub_smul_dslope]
    have h2 : taylorSeries a (fun w => w - a) = X := by
      have : (fun w : 𝕜 => w - a) = fun w => w + (fun _ => -a) w := by funext w; ring
      rw [this, taylorSeries_add (by fun_prop) (by fun_prop), taylorSeries_id, taylorSeries_const]
      simp
    rw [h1, taylorSeries_mul (u := fun w => w - a) (by fun_prop) hs, h2]
  have hFa : AnalyticAt 𝕜 (fun w => f w - f a) a := hf.sub analyticAt_const
  have hg0 : AnalyticAt 𝕜 (fun z => G (f a + z)) 0 := by
    have : AnalyticAt 𝕜 (fun z : 𝕜 => f a + z) 0 := by fun_prop
    exact AnalyticAt.comp_of_eq hg this (by simp)
  obtain ⟨R, hR, hRe⟩ := hg0.exists_eventuallyEq_sum_add_pow_mul (n + 1)
  have hRf : AnalyticAt 𝕜 (fun w => R (f w - f a)) a :=
    AnalyticAt.comp_of_eq hR hFa (by simp)
  set c : ℕ → 𝕜 := fun i => iteratedDeriv i G (f a) / i.factorial with hc
  have hH : taylorSeries a g =
      ∑ k ∈ range (n + 1), C (c k) * (X * ψ) ^ k +
        X ^ (n + 1) * (ψ ^ (n + 1) * taylorSeries a (fun w => R (f w - f a))) := by
    have h1 : g =ᶠ[𝓝 a] fun w =>
        (∑ k ∈ range (n + 1), c k * (f w - f a) ^ k) + (f w - f a) ^ (n + 1) * R (f w - f a) := by
      have h2 : Filter.Tendsto (fun w => f w - f a) (𝓝 a) (𝓝 0) := by
        have := hFa.continuousAt.tendsto; simpa using this
      filter_upwards [hgf, h2.eventually hRe] with w hw1 hw2
      rw [add_sub_cancel, hw1] at hw2
      refine hw2.trans ?_
      refine congrArg₂ (· + ·) (sum_congr rfl fun i _ => ?_) rfl
      simp only [smul_eq_mul, hc, iteratedDeriv_comp_const_add, add_zero]
      ring
    have h3 (i : ℕ) : AnalyticAt 𝕜 (fun w => c i * (f w - f a) ^ i) a := by fun_prop
    have h4 (i : ℕ) : taylorSeries a (fun w => c i * (f w - f a) ^ i) = C (c i) * (X * ψ) ^ i := by
      rw [taylorSeries_mul (u := fun _ => c i) (v := fun w => (f w - f a) ^ i) (by fun_prop)
        (by fun_prop), taylorSeries_const, taylorSeries_pow hFa, hF]
    rw [taylorSeries_congr h1, taylorSeries_add
      (u := fun w => ∑ k ∈ range (n + 1), c k * (f w - f a) ^ k)
      (v := fun w => (f w - f a) ^ (n + 1) * R (f w - f a)) (by fun_prop)
      ((hFa.fun_pow (n + 1)).fun_mul hRf),
      taylorSeries_sum h3, taylorSeries_mul (u := fun w => (f w - f a) ^ (n + 1)) (by fun_prop) hRf,
      taylorSeries_pow hFa, hF, mul_pow, mul_assoc, sum_congr rfl fun i _ => h4 i]
  have key := core hone hn c hH
  rw [← taylorSeries_deriv, hφ, ← taylorSeries_pow hi, ← taylorSeries_mul hγ.deriv (hi.fun_pow n), taylorSeries,
    coeff_mk, hc] at key
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  have h1 : ((m.factorial : ℕ) : 𝕜) ≠ 0 := Nat.cast_ne_zero.2 (Nat.factorial_ne_zero _)
  have h2 : ((m + 1 : ℕ) : 𝕜) ≠ 0 := Nat.cast_ne_zero.2 (Nat.succ_ne_zero _)
  simp only [Nat.factorial_succ, Nat.add_sub_cancel] at key ⊢
  push_cast at key h2
  field_simp at key
  simpa only [one_div] using key

/-- Near `(0, x)` the equation `v = x + y * f v` has at most one solution `v` for each `y`. -/
theorem unique {f : 𝕜 → 𝕜} {x : 𝕜} (hf : AnalyticAt 𝕜 f x) {v : 𝕜 → 𝕜} (hv : ContinuousAt v 0) (hv0 : v 0 = x)
    (hve : ∀ᶠ y in 𝓝 0, v y = x + y * f (v y)) :
    ∀ᶠ p : 𝕜 × 𝕜 in 𝓝 (0, x), p.2 = x + p.1 * f p.2 → p.2 = v p.1 := by
  obtain ⟨K, s, hs, hK⟩ := hf.hasStrictDerivAt.hasStrictFDerivAt.exists_lipschitzOnWith
  have h1 : Filter.Tendsto (fun p : 𝕜 × 𝕜 => p.1) (𝓝 (0, x)) (𝓝 0) := continuous_fst.tendsto (0, x)
  have h2 : Filter.Tendsto (fun p : 𝕜 × 𝕜 => p.2) (𝓝 (0, x)) (𝓝 x) := continuous_snd.tendsto (0, x)
  have h3 : ∀ᶠ y in 𝓝 (0 : 𝕜), ‖y‖ * K < 1 := by
    have : ContinuousAt (fun y : 𝕜 => ‖y‖ * K) 0 := by fun_prop
    exact this.eventually_lt continuousAt_const (by simp)
  have h4 : ∀ᶠ y in 𝓝 (0 : 𝕜), v y ∈ s := hv.eventually_mem (by rwa [hv0])
  filter_upwards [h1.eventually hve, h1.eventually h3, h1.eventually h4, h2.eventually_mem hs] with p p1 p2 p3 p4 h
  by_contra hne
  have h5 : p.2 - v p.1 = p.1 * (f p.2 - f (v p.1)) := by linear_combination h - p1
  have h6 := hK.dist_le_mul _ p4 _ p3
  rw [dist_eq_norm, dist_eq_norm] at h6
  have h7 : 0 < ‖p.2 - v p.1‖ := norm_pos_iff.2 (sub_ne_zero.2 hne)
  have h8 := congrArg norm h5
  rw [norm_mul] at h8
  have h9 := mul_le_mul_of_nonneg_left h6 (norm_nonneg p.1)
  nlinarith

theorem hasSum_taylor {u : 𝕜 → 𝕜} (hu : AnalyticAt 𝕜 u 0) :
    ∀ᶠ y in 𝓝 0, HasSum (fun k : ℕ => y ^ k / k.factorial * iteratedDeriv k u 0) (u y) := by
  obtain ⟨p, r, hp⟩ := hu
  have h1 : ∀ᶠ z in 𝓝 (0 : 𝕜), z ∈ Metric.eball (0 : 𝕜) r := Metric.eball_mem_nhds _ hp.r_pos
  filter_upwards [h1] with z hz
  have h2 := hp.hasSum_iteratedFDeriv (y := z) hz
  rw [zero_add] at h2
  convert h2 using 2 with n
  rw [iteratedFDeriv_apply_eq_iteratedDeriv_mul_prod]
  simp; ring

/-- Q6402928, **Lagrange reversion theorem**: let `f` and `g` be analytic at `x` (over `ℝ`, `ℂ` or any complete
normed field of characteristic zero). For small `y` the equation `v = x + y * f v` has a solution `v = v(y)`, it
is the only one near `x`, it depends analytically on `y`, and
`g v = g x + ∑ k ≥ 1, y ^ k / k! * (d / dx) ^ (k - 1) (f x ^ k * g' x)`. -/
theorem lagrange_reversion {f g : 𝕜 → 𝕜} {x : 𝕜} (hf : AnalyticAt 𝕜 f x) (hg : AnalyticAt 𝕜 g x) :
    ∃ v : 𝕜 → 𝕜, AnalyticAt 𝕜 v 0 ∧ v 0 = x ∧ (∀ᶠ y in 𝓝 0, v y = x + y * f (v y)) ∧
      (∀ᶠ p : 𝕜 × 𝕜 in 𝓝 (0, x), p.2 = x + p.1 * f p.2 → p.2 = v p.1) ∧
      ∀ᶠ y in 𝓝 0, HasSum (fun k : ℕ => if k = 0 then g x else
        y ^ k / k.factorial * iteratedDeriv (k - 1) (fun w => f w ^ k * deriv g w) x) (g (v y)) := by
  by_cases h0 : f x = 0
  · have hve : ∀ᶠ y in 𝓝 (0 : 𝕜), (fun _ => x) y = x + y * f ((fun _ : 𝕜 => x) y) := .of_forall fun y => by simp [h0]
    refine ⟨fun _ => x, analyticAt_const, rfl, hve, unique hf continuousAt_const rfl hve, .of_forall fun y => ?_⟩
    have h1 (k : ℕ) (hk : k ≠ 0) : iteratedDeriv (k - 1) (fun w => f w ^ k * deriv g w) x = 0 := by
      have h2 : X ∣ taylorSeries x f := by
        rw [X_dvd_iff, ← coeff_zero_eq_constantCoeff_apply, taylorSeries, coeff_mk]; simp [h0]
      have h3 : X ^ k ∣ taylorSeries x (fun w => f w ^ k * deriv g w) := by
        rw [taylorSeries_mul (u := fun w => f w ^ k) (by fun_prop) hg.deriv, taylorSeries_pow hf]
        exact (pow_dvd_pow_of_dvd h2 k).mul_right _
      have h4 := X_pow_dvd_iff.1 h3 (k - 1) (by omega)
      rw [taylorSeries, coeff_mk, div_eq_zero_iff] at h4
      exact h4.resolve_right (Nat.cast_ne_zero.2 (Nat.factorial_ne_zero _))
    have h2 : (fun k : ℕ => if k = 0 then g x else
        y ^ k / k.factorial * iteratedDeriv (k - 1) (fun w => f w ^ k * deriv g w) x) = fun k => if k = 0 then g x else 0 := by
      funext k
      split_ifs with hk
      · rfl
      · rw [h1 k hk, mul_zero]
    rw [h2]
    exact hasSum_ite_eq 0 (g x)
  · set h : 𝕜 → 𝕜 := fun w => (w - x) * (f w)⁻¹ with hh
    have hi : AnalyticAt 𝕜 (fun w => (f w)⁻¹) x := hf.inv h0
    have ha : AnalyticAt 𝕜 h x := (by fun_prop : AnalyticAt 𝕜 (fun w => w - x) x).mul hi
    have hx : h x = 0 := by simp [hh]
    have hd : HasDerivAt h (f x)⁻¹ x := by
      have h1 : HasDerivAt h (1 * (f x)⁻¹ + (x - x) * deriv (fun w => (f w)⁻¹) x) x :=
        ((hasDerivAt_id x).sub_const x).mul hi.differentiableAt.hasDerivAt
      rwa [sub_self, zero_mul, add_zero, one_mul] at h1
    have hd' : deriv h x ≠ 0 := by rw [hd.deriv]; exact inv_ne_zero h0
    have hds (w : 𝕜) : dslope h x w = (f w)⁻¹ := by
      by_cases hw : w = x
      · rw [hw, dslope_same, hd.deriv]
      · rw [dslope_of_ne _ hw, slope_def_field, hx, sub_zero, hh]
        have : w - x ≠ 0 := sub_ne_zero.2 hw
        field_simp
    obtain ⟨v, -, hv, hv0, hhv, hvh, -, -⟩ := lagrange_inversion_analytic ha hd'
    rw [hx] at hv hv0 hhv
    have hve : ∀ᶠ y in 𝓝 0, v y = x + y * f (v y) := by
      have h1 : ∀ᶠ y in 𝓝 0, f (v y) ≠ 0 := by
        have : ContinuousAt (fun y => f (v y)) 0 :=
          ContinuousAt.comp_of_eq hf.continuousAt hv.continuousAt hv0
        exact this.eventually_ne (by rwa [hv0])
      filter_upwards [hhv, h1] with y h2 h3
      rw [hh] at h2
      field_simp at h2
      linear_combination h2
    refine ⟨v, hv, hv0, hve, unique hf hv.continuousAt hv0 hve, ?_⟩
    have hgv : AnalyticAt 𝕜 (fun y => g (v y)) 0 := AnalyticAt.comp_of_eq hg hv hv0
    filter_upwards [hasSum_taylor hgv] with y hy
    convert hy using 2 with k
    split_ifs with hk
    · subst hk; simp [hv0]
    · have h1 := iteratedDeriv_buermann (G := fun y => g (v y)) ha hd' hg (by rw [hx]; exact hgv)
        (hvh.mono fun w hw => by rw [hw]) (Nat.pos_of_ne_zero hk)
      rw [hx] at h1
      rw [h1]
      simp only [hds, inv_inv]
      congr 2
      funext w; ring

end Thousand.Algebra3LagrangeReversion
