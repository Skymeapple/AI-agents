import Mathlib.RingTheory.PowerSeries.Derivative
import Mathlib.RingTheory.PowerSeries.Substitution
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.Analysis.Analytic.Order
import Mathlib.Analysis.Calculus.DSlope
import Mathlib.Analysis.Calculus.FDeriv.Analytic
import Mathlib.Analysis.Calculus.IteratedDeriv.Lemmas
import Mathlib.Analysis.Calculus.InverseFunctionTheorem.Deriv
import Mathlib.Tactic

/-! # The Lagrange inversion theorem, for power series and for analytic functions -/

open PowerSeries Finset
open scoped Topology

namespace Thousand.AlgebraLagrangeInversion

section Formal

variable {K : Type*} [Field K] [CharZero K]

/-- With `F = X ψ` and `φ = 1 / ψ`, the coefficient of `X ^ (n - 1)` in `(F ^ k)' φ ^ n` is `n` for
`k = n` and `0` for `k < n`. This is the residue of `F ^ (k - 1 - n) F'`. -/
theorem coeff_deriv_pow {φ ψ : K⟦X⟧} (h : φ * ψ = 1) {n k : ℕ} (hk : k ≤ n) (hn : 0 < n) :
    coeff (n - 1) (d⁄dX ((X * ψ) ^ k) * φ ^ n) = if k = n then (n : K) else 0 := by
  rcases Nat.eq_zero_or_pos k with rfl | hk0
  · rw [pow_zero, derivative_one, zero_mul, map_zero, if_neg hn.ne]
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  obtain ⟨m, rfl⟩ : ∃ m, n = j + 1 + m := ⟨n - (j + 1), by omega⟩
  have hd : φ * d⁄dX ψ = - (ψ * d⁄dX φ) := by
    have := congrArg (d⁄dX) h
    rw [Derivation.leibniz, derivative_one, smul_eq_mul, smul_eq_mul] at this
    linear_combination this
  have hpow (i : ℕ) : φ ^ i * ψ ^ i = 1 := by rw [← mul_pow, h, one_pow]
  have h1 : d⁄dX ((X * ψ) ^ (j + 1)) * φ ^ (j + 1 + m) =
      X ^ j * (((j + 1 : ℕ) : K⟦X⟧) * (φ ^ m * (1 - X * (ψ * d⁄dX φ)))) := by
    rw [derivative_pow, Derivation.leibniz, derivative_X]
    simp only [smul_eq_mul, mul_one, Nat.add_sub_cancel]
    have h2 := hpow j
    rw [mul_pow, pow_add, pow_succ]
    linear_combination (((j + 1 : ℕ) : K⟦X⟧) * X ^ j * φ ^ m * (φ * ψ + X * (φ * d⁄dX ψ))) * h2 +
      (((j + 1 : ℕ) : K⟦X⟧) * X ^ j * φ ^ m) * h +
      (((j + 1 : ℕ) : K⟦X⟧) * X ^ j * φ ^ m * X) * hd
  rw [h1, show j + 1 + m - 1 = m + j by omega, coeff_X_pow_mul, ← map_natCast (C (R := K)),
    coeff_C_mul]
  rcases Nat.eq_zero_or_pos m with rfl | hm
  · simp
  · rw [if_neg (by omega)]
    obtain ⟨l, rfl⟩ : ∃ l, m = l + 1 := ⟨m - 1, by omega⟩
    have h3 : φ ^ (l + 1) * (1 - X * (ψ * d⁄dX φ)) = φ ^ (l + 1) - X * (φ ^ l * d⁄dX φ) := by
      rw [pow_succ]; linear_combination (- φ ^ l * X * d⁄dX φ) * h
    have h4 : ((l + 1 : ℕ) : K) * coeff (l + 1) (φ ^ (l + 1)) =
        ((l + 1 : ℕ) : K) * coeff l (φ ^ l * d⁄dX φ) := by
      have := coeff_derivative (φ ^ (l + 1)) l
      rw [derivative_pow, Nat.add_sub_cancel, mul_assoc, ← map_natCast (C (R := K)),
        coeff_C_mul] at this
      rw [this]; push_cast; ring
    have h5 := mul_left_cancel₀ (Nat.cast_ne_zero.2 (Nat.succ_ne_zero l)) h4
    rw [h3, map_sub, coeff_succ_X_mul, h5, sub_self, mul_zero]

/-- The core of both versions: if `H = ∑ k ≤ n, h k * F ^ k + O(X ^ (n + 1))` with `F = X ψ`,
`φ = 1 / ψ`, then `n * h n` is the coefficient of `X ^ (n - 1)` in `H' φ ^ n`. -/
theorem core {φ ψ H R : K⟦X⟧} (h : φ * ψ = 1) {n : ℕ} (hn : 0 < n) (c : ℕ → K)
    (hH : H = ∑ k ∈ range (n + 1), C (c k) * (X * ψ) ^ k + X ^ (n + 1) * R) :
    (n : K) * c n = coeff (n - 1) (d⁄dX H * φ ^ n) := by
  rw [hH, map_add, map_sum, add_mul, Finset.sum_mul, map_add, map_sum]
  have h1 : coeff (n - 1) (d⁄dX (X ^ (n + 1) * R) * φ ^ n) = 0 := by
    have : d⁄dX (X ^ (n + 1) * R) * φ ^ n =
        X ^ n * ((X * d⁄dX R + R * ((n + 1 : ℕ) : K⟦X⟧)) * φ ^ n) := by
      rw [Derivation.leibniz, derivative_pow, derivative_X, smul_eq_mul, smul_eq_mul,
        Nat.add_sub_cancel]
      ring
    rw [this, coeff_X_pow_mul', if_neg (by omega)]
  have h2 : ∀ k ∈ range (n + 1), coeff (n - 1) (d⁄dX (C (c k) * (X * ψ) ^ k) * φ ^ n) =
      if k = n then (n : K) * c n else 0 := by
    intro k hk
    rw [Derivation.leibniz, derivative_C, smul_zero, add_zero, smul_eq_mul, mul_assoc, coeff_C_mul,
      coeff_deriv_pow h (by have := mem_range.1 hk; omega) hn]
    split_ifs with h
    · rw [h, mul_comm]
    · rw [mul_zero]
  rw [h1, sum_congr rfl h2]
  simp

/-- Q544292, **Lagrange inversion theorem** (Lagrange-Bürmann formula) for formal power series: let
`f` be a power series over a field of characteristic zero with `f = X / φ` (so `f` has no constant term
and a nonzero linear term), and let `g` be its compositional inverse, `f(g(X)) = X`. Then
`n * [X ^ n] H(g(X)) = [X ^ (n - 1)] (H'(X) * φ(X) ^ n)` for every power series `H` and `n ≥ 1`. -/
theorem lagrange_buermann {f φ g : K⟦X⟧} (hφ : φ * f = X) (hg : constantCoeff g = 0)
    (hfg : f.subst g = X) (H : K⟦X⟧) {n : ℕ} (hn : 0 < n) :
    (n : K) * coeff n (H.subst g) = coeff (n - 1) (d⁄dX H * φ ^ n) := by
  have hg' : HasSubst g := HasSubst.of_constantCoeff_zero' hg
  have hf : constantCoeff f = 0 := by
    have h1 := congrArg constantCoeff hfg
    rw [constantCoeff_X] at h1
    rw [← h1]
    exact (constantCoeff_subst_of_constantCoeff_zero (S := K) hg f).symm
  obtain ⟨ψ, hψ⟩ := X_dvd_iff.2 hf
  have hone : φ * ψ = 1 := by
    refine mul_left_cancel₀ (X_ne_zero (R := K)) ?_
    calc X * (φ * ψ) = φ * (X * ψ) := by ring
      _ = X * 1 := by rw [← hψ, hφ, mul_one]
  have hf' : HasSubst f := HasSubst.of_constantCoeff_zero' hf
  have hunit : IsUnit (coeff 1 f) := by
    rw [hψ, show (1 : ℕ) = 0 + 1 from rfl, coeff_succ_X_mul]
    have := congrArg constantCoeff hone
    rw [map_mul, map_one] at this
    rw [coeff_zero_eq_constantCoeff_apply]; exact IsUnit.of_mul_eq_one_right _ this
  have hgf : g.subst f = X := subst_eq_X_of_subst_eq_X f hf hunit hg' hfg
  set h := H.subst g with hh
  have hH : H = PowerSeries.subst f h := by
    rw [hh, subst_comp_subst_apply hg' hf', hgf, X_subst]
  refine core hone hn (fun k => coeff k h) (H := H)
    (R := ψ ^ (n + 1) * PowerSeries.subst f (PowerSeries.mk fun i => coeff (i + (n + 1)) h)) ?_
  have h4 : PowerSeries.subst (S := K) f ((trunc (n + 1) h : Polynomial K) : K⟦X⟧) =
      ∑ k ∈ range (n + 1), C (coeff k h) * (X * ψ) ^ k := by
    rw [subst_coe hf', Polynomial.aeval_eq_sum_range' (natDegree_trunc_lt h n)]
    refine sum_congr rfl fun k hk => ?_
    rw [coeff_trunc, if_pos (mem_range.1 hk), ← hψ, smul_eq_C_mul]
  rw [← h4]
  conv_lhs => rw [hH, eq_X_pow_mul_shift_add_trunc (n + 1) h]
  rw [subst_add hf', subst_mul hf', subst_pow hf', subst_X hf', add_comm]
  congr 1
  rw [← mul_assoc, ← mul_pow, ← hψ]

/-- Q544292, **Lagrange inversion theorem** for formal power series:
`[X ^ n] g = 1 / n * [X ^ (n - 1)] φ ^ n` if `f = X / φ` and `f(g(X)) = X`; the inverse `g` exists and is
unique. -/
theorem lagrange_inversion {f φ : K⟦X⟧} (hφ : φ * f = X) (hf : constantCoeff f = 0) :
    ∃! g : K⟦X⟧, constantCoeff g = 0 ∧ f.subst g = X ∧ g.subst f = X ∧
      ∀ n, 0 < n → coeff n g = 1 / (n : K) * coeff (n - 1) (φ ^ n) := by
  obtain ⟨ψ, hψ⟩ := X_dvd_iff.2 hf
  have hone : φ * ψ = 1 := by
    refine mul_left_cancel₀ (X_ne_zero (R := K)) ?_
    calc X * (φ * ψ) = φ * (X * ψ) := by ring
      _ = X * 1 := by rw [← hψ, hφ, mul_one]
  have hunit : IsUnit (coeff 1 f) := by
    rw [hψ, show (1 : ℕ) = 0 + 1 from rfl, coeff_succ_X_mul]
    have := congrArg constantCoeff hone
    rw [map_mul, map_one] at this
    rw [coeff_zero_eq_constantCoeff_apply]; exact IsUnit.of_mul_eq_one_right _ this
  refine ⟨f.substInvOfIsUnit hunit, ⟨by simp, subst_substInvOfIsUnit_right f hf hunit,
    subst_substInvOfIsUnit_left f hf hunit, fun n hn => ?_⟩, ?_⟩
  · have h := lagrange_buermann hφ (by simp : constantCoeff (f.substInvOfIsUnit hunit) = 0)
      (subst_substInvOfIsUnit_right f hf hunit) X hn
    rw [subst_X (HasSubst.substInvOfIsUnit f hunit), derivative_X, one_mul] at h
    have : (n : K) ≠ 0 := Nat.cast_ne_zero.2 hn.ne'
    rw [← h]; field_simp
  · rintro g ⟨h1, h2, -, -⟩
    exact eq_substInvOfIsUnit_of_subst_eq_X f hf hunit (HasSubst.of_constantCoeff_zero' h1) h2

end Formal

section Analytic

variable {𝕜 : Type*} [NontriviallyNormedField 𝕜] [CharZero 𝕜] [CompleteSpace 𝕜]

/-- The Taylor series of `u` at `a` as a formal power series. -/
noncomputable def taylorSeries (a : 𝕜) (u : 𝕜 → 𝕜) : 𝕜⟦X⟧ :=
  PowerSeries.mk fun n => iteratedDeriv n u a / n.factorial

theorem taylorSeries_congr {a : 𝕜} {u v : 𝕜 → 𝕜} (h : u =ᶠ[𝓝 a] v) :
    taylorSeries a u = taylorSeries a v := by
  ext n; simp [taylorSeries, h.iteratedDeriv_eq]

theorem taylorSeries_mul {a : 𝕜} {u v : 𝕜 → 𝕜} (hu : AnalyticAt 𝕜 u a) (hv : AnalyticAt 𝕜 v a) :
    taylorSeries a (fun w => u w * v w) = taylorSeries a u * taylorSeries a v := by
  ext n
  rw [taylorSeries, coeff_mk, iteratedDeriv_fun_mul hu.contDiffAt hv.contDiffAt, coeff_mul,
    Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk, sum_div]
  refine sum_congr rfl fun i hi => ?_
  rw [Nat.cast_choose _ (by have := mem_range.1 hi; omega)]
  simp only [taylorSeries, coeff_mk]
  field_simp [Nat.factorial_ne_zero]

theorem taylorSeries_add {a : 𝕜} {u v : 𝕜 → 𝕜} (hu : AnalyticAt 𝕜 u a) (hv : AnalyticAt 𝕜 v a) :
    taylorSeries a (fun w => u w + v w) = taylorSeries a u + taylorSeries a v := by
  ext n
  simp only [taylorSeries, coeff_mk, map_add]
  rw [iteratedDeriv_fun_add hu.contDiffAt hv.contDiffAt, add_div]

theorem taylorSeries_const (a c : 𝕜) : taylorSeries a (fun _ => c) = C c := by
  ext n
  simp only [taylorSeries, coeff_mk, iteratedDeriv_const, coeff_C]
  split_ifs with h
  · simp [h]
  · simp

theorem taylorSeries_id (a : 𝕜) : taylorSeries a (fun w => w) = C a + X := by
  ext n
  simp only [taylorSeries, coeff_mk, iteratedDeriv_fun_id, map_add, coeff_C, coeff_X]
  rcases n with _ | _ | n <;> simp

theorem taylorSeries_pow {a : 𝕜} {u : 𝕜 → 𝕜} (hu : AnalyticAt 𝕜 u a) (n : ℕ) :
    taylorSeries a (fun w => u w ^ n) = taylorSeries a u ^ n := by
  induction n with
  | zero => simpa using taylorSeries_const a (1 : 𝕜)
  | succ n ih =>
    simp only [pow_succ]
    rw [taylorSeries_mul (u := fun w => u w ^ n) (by fun_prop) hu, ih]

theorem taylorSeries_sum {a : 𝕜} {u : ℕ → 𝕜 → 𝕜} (hu : ∀ i, AnalyticAt 𝕜 (u i) a) (s : Finset ℕ) :
    taylorSeries a (fun w => ∑ i ∈ s, u i w) = ∑ i ∈ s, taylorSeries a (u i) := by
  induction s using Finset.induction_on with
  | empty => simpa using taylorSeries_const a (0 : 𝕜)
  | insert i s hi ih =>
    simp only [Finset.sum_insert hi]
    rw [taylorSeries_add (v := fun w => ∑ j ∈ s, u j w) (hu i)
      (s.analyticAt_fun_sum fun i _ => hu i), ih]

/-- The `n`-th derivative of the local inverse. -/
theorem iteratedDeriv_inverse {f g : 𝕜 → 𝕜} {a : 𝕜} (hf : AnalyticAt 𝕜 f a) (hf' : deriv f a ≠ 0)
    (hg : AnalyticAt 𝕜 g (f a)) (hgf : ∀ᶠ w in 𝓝 a, g (f w) = w) {n : ℕ} (hn : 0 < n) :
    iteratedDeriv n g (f a) = iteratedDeriv (n - 1) (fun w => ((dslope f a w)⁻¹) ^ n) a := by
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
  have hg0 : AnalyticAt 𝕜 (fun z => g (f a + z)) 0 := by
    have : AnalyticAt 𝕜 (fun z : 𝕜 => f a + z) 0 := by fun_prop
    exact AnalyticAt.comp_of_eq hg this (by simp)
  obtain ⟨R, hR, hRe⟩ := hg0.exists_eventuallyEq_sum_add_pow_mul (n + 1)
  have hRf : AnalyticAt 𝕜 (fun w => R (f w - f a)) a :=
    AnalyticAt.comp_of_eq hR hFa (by simp)
  set c : ℕ → 𝕜 := fun i => iteratedDeriv i g (f a) / i.factorial with hc
  have hH : taylorSeries a (fun w => w) =
      ∑ k ∈ range (n + 1), C (c k) * (X * ψ) ^ k +
        X ^ (n + 1) * (ψ ^ (n + 1) * taylorSeries a (fun w => R (f w - f a))) := by
    have h1 : (fun w : 𝕜 => w) =ᶠ[𝓝 a] fun w =>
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
  rw [taylorSeries_id, map_add, derivative_C, derivative_X, zero_add, one_mul, hφ,
    ← taylorSeries_pow hi, taylorSeries, coeff_mk, hc] at key
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  have h1 : ((m.factorial : ℕ) : 𝕜) ≠ 0 := Nat.cast_ne_zero.2 (Nat.factorial_ne_zero _)
  have h2 : ((m + 1 : ℕ) : 𝕜) ≠ 0 := Nat.cast_ne_zero.2 (Nat.succ_ne_zero _)
  simp only [Nat.factorial_succ, Nat.add_sub_cancel] at key ⊢
  push_cast at key h2
  field_simp at key
  simpa only [one_div] using key

/-- Q544292, **Lagrange inversion theorem** for analytic functions: let `f` be analytic at `a` with
`f'(a) ≠ 0` (over `ℝ`, `ℂ` or any complete normed field of characteristic zero). Then `f` has a local
inverse `g`, analytic at `f a`, and near `f a` it is the sum of its power series
`g z = a + ∑ n ≥ 1, gₙ (z - f a) ^ n / n!`, where `gₙ` is the limit for `w → a` of the `(n - 1)`-st
derivative of `((w - a) / (f w - f a)) ^ n`. -/
theorem lagrange_inversion_analytic {f : 𝕜 → 𝕜} {a : 𝕜} (hf : AnalyticAt 𝕜 f a)
    (hf' : deriv f a ≠ 0) :
    ∃ (g : 𝕜 → 𝕜) (c : ℕ → 𝕜), AnalyticAt 𝕜 g (f a) ∧ g (f a) = a ∧
      (∀ᶠ z in 𝓝 (f a), f (g z) = z) ∧ (∀ᶠ w in 𝓝 a, g (f w) = w) ∧
      (∀ n, 0 < n → Filter.Tendsto
        (iteratedDeriv (n - 1) fun w => ((w - a) / (f w - f a)) ^ n) (𝓝[≠] a) (𝓝 (c n))) ∧
      ∀ᶠ z in 𝓝 (f a), HasSum (fun n : ℕ => if n = 0 then a else c n * (z - f a) ^ n / n.factorial)
        (g z) := by
  let i : 𝕜 ≃L[𝕜] 𝕜 := ContinuousLinearEquiv.unitsEquivAut 𝕜 (Units.mk0 _ hf')
  have hi : (i : 𝕜 →L[𝕜] 𝕜) = fderiv 𝕜 f a := by
    ext; simp [i]
  have hst : HasStrictFDerivAt f (i : 𝕜 →L[𝕜] 𝕜) a := by rw [hi]; exact hf.hasStrictFDerivAt
  let e := hst.toOpenPartialHomeomorph f
  have hea : a ∈ e.source := hst.mem_toOpenPartialHomeomorph_source
  have hef : ∀ w, e w = f w := fun _ => rfl
  have hg : AnalyticAt 𝕜 e.symm (f a) := e.analyticAt_symm' hea hf hi.symm
  have hga : e.symm (f a) = a := e.left_inv hea
  have hgf : ∀ᶠ w in 𝓝 a, e.symm (f w) = w := e.eventually_left_inverse hea
  have hs0 : dslope f a a ≠ 0 := by rwa [dslope_same]
  refine ⟨e.symm, fun n => iteratedDeriv n e.symm (f a), hg, hga,
    e.eventually_right_inverse (e.map_source hea), hgf, ?_, ?_⟩
  · intro n hn
    change Filter.Tendsto _ _ (𝓝 (iteratedDeriv n e.symm (f a)))
    rw [iteratedDeriv_inverse hf hf' hg hgf hn]
    have hv : AnalyticAt 𝕜 (fun w => ((dslope f a w)⁻¹) ^ n) a :=
      ((hf.dslope a).inv hs0).fun_pow n
    have h1 := (hv.iterated_deriv (n - 1)).continuousAt
    rw [← iteratedDeriv_eq_iterate] at h1
    refine (h1.tendsto.mono_left nhdsWithin_le_nhds).congr' ?_
    filter_upwards [self_mem_nhdsWithin] with w hw
    refine Filter.EventuallyEq.iteratedDeriv_eq _ ?_
    filter_upwards [isOpen_ne.mem_nhds hw] with v hv
    rw [dslope_of_ne _ hv, slope_def_field, inv_div]
  · obtain ⟨p, r, hp⟩ := hg
    have h1 : ∀ᶠ z in 𝓝 (f a), z ∈ Metric.eball (f a) r := Metric.eball_mem_nhds _ hp.r_pos
    filter_upwards [h1] with z hz
    have h2 := hp.hasSum_iteratedFDeriv (y := z - f a) (by
      simpa [edist_eq_enorm_sub] using hz)
    rw [add_sub_cancel] at h2
    convert h2 using 2 with n
    rw [iteratedFDeriv_apply_eq_iteratedDeriv_mul_prod]
    split_ifs with h
    · subst h; simp [hga]
    · simp; ring

end Analytic

end Thousand.AlgebraLagrangeInversion
