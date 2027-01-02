import Mathlib.Analysis.SpecialFunctions.Gamma.Basic
import Mathlib.Analysis.SpecialFunctions.Integrals.Basic
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.Topology.ContinuousMap.Weierstrass
import Mathlib.Tactic

/-!
# The Hardy–Littlewood tauberian theorem

Karamata's proof: the Laplace transform controls the integrals of `e^{-sx} p(e^{-sx})` for polynomials `p`,
hence, by the Weierstrass approximation theorem, for continuous functions `p`, and the indicator function of
`[0, t]` lies between two functions of this form.
-/

set_option autoImplicit false

open MeasureTheory Filter Topology Set

namespace Thousand.Tauberian

variable {μ : Measure ℝ} {ρ C : ℝ}

/-- `s^ρ ∫ e^{-sx} g(e^{-sx}) dμ(x)`. -/
noncomputable def L (μ : Measure ℝ) (ρ : ℝ) (g : ℝ → ℝ) (s : ℝ) : ℝ :=
  s ^ ρ * ∫ x, Real.exp (-(s * x)) * g (Real.exp (-(s * x))) ∂μ

/-- The expected limit of `L μ ρ g s`. -/
noncomputable def Λ (ρ C : ℝ) (g : ℝ → ℝ) : ℝ :=
  C / Real.Gamma ρ * ∫ y in Ioi 0, y ^ (ρ - 1) * (Real.exp (-y) * g (Real.exp (-y)))

theorem exp_mem {x : ℝ} (hx : 0 ≤ x) : Real.exp (-x) ∈ Icc (0 : ℝ) 1 :=
  ⟨(Real.exp_pos _).le, Real.exp_le_one_iff.2 (by linarith)⟩

theorem exp_lt_one {x : ℝ} (hx : x < 0) : Real.exp x < 1 := Real.exp_zero ▸ Real.exp_lt_exp.2 hx

theorem ae_nonneg (hμ : μ (Iio 0) = 0) : ∀ᵐ x ∂μ, 0 ≤ x := by
  exact measure_mono_null (fun x (hx : ¬ 0 ≤ x) => not_le.1 hx) hμ

theorem integrable_L (hμ : μ (Iio 0) = 0) (hint : ∀ s, 0 < s → Integrable (fun x => Real.exp (-(s * x))) μ)
    {g : ℝ → ℝ} (hg : Continuous g) {s : ℝ} (hs : 0 < s) :
    Integrable (fun x => Real.exp (-(s * x)) * g (Real.exp (-(s * x)))) μ := by
  obtain ⟨M, hM⟩ := (isCompact_Icc (a := (0 : ℝ)) (b := 1)).exists_bound_of_continuousOn hg.continuousOn
  refine ((hint s hs).mul_const M).mono' (by fun_prop) ?_
  filter_upwards [ae_nonneg hμ] with x hx
  rw [norm_mul, Real.norm_of_nonneg (Real.exp_pos _).le]
  gcongr
  exact hM _ (exp_mem (by positivity))

theorem integrable_Λ (hρ : 0 < ρ) {g : ℝ → ℝ} (hg : Continuous g) :
    IntegrableOn (fun y => y ^ (ρ - 1) * (Real.exp (-y) * g (Real.exp (-y)))) (Ioi 0) := by
  obtain ⟨M, hM⟩ := (isCompact_Icc (a := (0 : ℝ)) (b := 1)).exists_bound_of_continuousOn hg.continuousOn
  have h := (Real.GammaIntegral_convergent hρ).mul_const M
  refine Integrable.mono' h ?_ ?_
  · refine ContinuousOn.aestronglyMeasurable ?_ measurableSet_Ioi
    have hc : Continuous fun y => Real.exp (-y) * g (Real.exp (-y)) := by fun_prop
    refine ContinuousOn.mul (fun y hy => ?_) hc.continuousOn
    exact (Real.continuousAt_rpow_const _ _ (Or.inl (ne_of_gt hy))).continuousWithinAt
  · filter_upwards [ae_restrict_mem measurableSet_Ioi] with y hy
    have hy : 0 < y := hy
    rw [norm_mul, norm_mul, Real.norm_of_nonneg (Real.exp_pos _).le,
      Real.norm_of_nonneg (Real.rpow_nonneg hy.le _)]
    have := hM _ (exp_mem hy.le)
    have h1 := Real.rpow_nonneg hy.le (ρ - 1)
    calc y ^ (ρ - 1) * (Real.exp (-y) * ‖g (Real.exp (-y))‖) ≤ y ^ (ρ - 1) * (Real.exp (-y) * M) := by gcongr
      _ = _ := by ring

theorem tendsto_L_pow (hρ : 0 < ρ)
    (h : Tendsto (fun s => s ^ ρ * ∫ x, Real.exp (-(s * x)) ∂μ) (𝓝[>] 0) (𝓝 C)) (k : ℕ) :
    Tendsto (L μ ρ fun u => u ^ k) (𝓝[>] 0) (𝓝 (Λ ρ C fun u => u ^ k)) := by
  have hk : (0 : ℝ) < k + 1 := by positivity
  have e1 : Λ ρ C (fun u => u ^ k) = ((k : ℝ) + 1) ^ (-ρ) * C := by
    have h1 := Real.integral_rpow_mul_exp_neg_mul_Ioi hρ hk
    have h2 : ∫ y in Ioi (0 : ℝ), y ^ (ρ - 1) * (Real.exp (-y) * Real.exp (-y) ^ k) =
        ∫ y in Ioi (0 : ℝ), y ^ (ρ - 1) * Real.exp (-((k + 1) * y)) := by
      refine integral_congr_ae (ae_of_all _ fun y => ?_)
      simp only
      rw [← pow_succ', ← Real.exp_nat_mul]; congr 2; push_cast; ring
    have h3 := (Real.Gamma_pos_of_pos hρ).ne'
    rw [Λ, h2, h1, one_div, Real.inv_rpow hk.le, Real.rpow_neg hk.le]
    field_simp
  have hscale : Tendsto (fun s : ℝ => ((k : ℝ) + 1) * s) (𝓝[>] 0) (𝓝[>] 0) := by
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have : Tendsto (fun s : ℝ => ((k : ℝ) + 1) * s) (𝓝 0) (𝓝 (((k : ℝ) + 1) * 0)) :=
        tendsto_id.const_mul _
      rw [mul_zero] at this; exact this.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with s hs using mul_pos hk hs
  rw [e1]
  refine ((h.comp hscale).const_mul (((k : ℝ) + 1) ^ (-ρ))).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with s hs
  have hs : 0 < s := hs
  simp only [Function.comp, L]
  rw [Real.mul_rpow hk.le hs.le, ← mul_assoc, ← mul_assoc, ← Real.rpow_add hk, neg_add_cancel,
    Real.rpow_zero, one_mul]
  congr 1
  refine integral_congr_ae (ae_of_all _ fun y => ?_)
  simp only
  rw [← pow_succ', ← Real.exp_nat_mul]; congr 1; push_cast; ring

open Polynomial in
theorem tendsto_L_polynomial (hμ : μ (Iio 0) = 0)
    (hint : ∀ s, 0 < s → Integrable (fun x => Real.exp (-(s * x))) μ) (hρ : 0 < ρ)
    (h : Tendsto (fun s => s ^ ρ * ∫ x, Real.exp (-(s * x)) ∂μ) (𝓝[>] 0) (𝓝 C)) (p : ℝ[X]) :
    Tendsto (L μ ρ fun u => p.eval u) (𝓝[>] 0) (𝓝 (Λ ρ C fun u => p.eval u)) := by
  have e1 : Λ ρ C (fun u => p.eval u) =
      ∑ k ∈ Finset.range (p.natDegree + 1), p.coeff k * Λ ρ C (fun u => u ^ k) := by
    simp only [Λ, eval_eq_sum_range, Finset.mul_sum]
    have hi : ∀ k ∈ Finset.range (p.natDegree + 1), IntegrableOn
        (fun y : ℝ => y ^ (ρ - 1) * (Real.exp (-y) * (p.coeff k * Real.exp (-y) ^ k))) (Ioi 0) := fun k _ => by
      have := (integrable_Λ hρ (continuous_pow k)).const_mul (p.coeff k)
      refine this.congr (ae_of_all _ fun y => ?_)
      simp only; ring
    rw [integral_finsetSum _ hi, Finset.mul_sum]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [mul_left_comm, ← integral_const_mul (p.coeff k)]
    refine congrArg (_ * ·) (integral_congr_ae (ae_of_all _ fun y => ?_))
    ring
  rw [e1]
  refine (tendsto_finsetSum _ fun k _ => (tendsto_L_pow hρ h k).const_mul (p.coeff k)).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with s hs
  simp only [L, eval_eq_sum_range, Finset.mul_sum]
  have hi : ∀ k ∈ Finset.range (p.natDegree + 1), Integrable
      (fun x : ℝ => Real.exp (-(s * x)) * (p.coeff k * Real.exp (-(s * x)) ^ k)) μ := fun k _ => by
    have := (integrable_L hμ hint (continuous_pow k) hs).const_mul (p.coeff k)
    refine this.congr (ae_of_all _ fun y => ?_)
    simp only; ring
  rw [integral_finsetSum _ hi, Finset.mul_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [mul_left_comm, ← integral_const_mul (p.coeff k)]
  refine congrArg (_ * ·) (integral_congr_ae (ae_of_all _ fun y => ?_))
  ring

theorem tendsto_L (hμ : μ (Iio 0) = 0)
    (hint : ∀ s, 0 < s → Integrable (fun x => Real.exp (-(s * x))) μ) (hρ : 0 < ρ)
    (h : Tendsto (fun s => s ^ ρ * ∫ x, Real.exp (-(s * x)) ∂μ) (𝓝[>] 0) (𝓝 C)) {g : ℝ → ℝ}
    (hg : Continuous g) : Tendsto (L μ ρ g) (𝓝[>] 0) (𝓝 (Λ ρ C g)) := by
  have hone : Λ ρ C (fun _ => 1) = C := by
    simp only [Λ, mul_one]
    have := (Real.Gamma_pos_of_pos hρ).ne'
    rw [show (∫ y in Ioi (0 : ℝ), y ^ (ρ - 1) * Real.exp (-y)) = Real.Gamma ρ by
      rw [Real.Gamma_eq_integral hρ]; simp only [mul_comm]]
    field_simp
  have hC : 0 ≤ C := by
    refine ge_of_tendsto h ?_
    filter_upwards [self_mem_nhdsWithin] with s hs
    exact mul_nonneg (Real.rpow_nonneg (le_of_lt hs) _) (integral_nonneg fun x => (Real.exp_pos _).le)
  have hG := Real.Gamma_pos_of_pos hρ
  rw [Metric.tendsto_nhds]
  intro ε hε
  set η := ε / (2 * (C + 1) + 1) with hη
  have hη0 : 0 < η := by positivity
  obtain ⟨p, hp⟩ := exists_polynomial_near_of_continuousOn 0 1 g hg.continuousOn η hη0
  have h1 := (tendsto_L_polynomial hμ hint hρ h p).eventually (Metric.ball_mem_nhds _ hη0)
  have h2 := h.eventually_lt_const (show C < C + 1 by linarith)
  filter_upwards [h1, h2, self_mem_nhdsWithin] with s h1 h2 hs
  have hs : 0 < s := hs
  have a1 : |L μ ρ g s - L μ ρ (fun u => p.eval u) s| ≤ η * (C + 1) := by
    rw [L, L, ← mul_sub, ← integral_sub (integrable_L hμ hint hg hs)
      (integrable_L hμ hint p.continuous hs), abs_mul, abs_of_nonneg (Real.rpow_nonneg hs.le _)]
    have h3 : |∫ x, (Real.exp (-(s * x)) * g (Real.exp (-(s * x))) -
        Real.exp (-(s * x)) * p.eval (Real.exp (-(s * x)))) ∂μ| ≤ ∫ x, Real.exp (-(s * x)) * η ∂μ := by
      rw [← Real.norm_eq_abs]
      refine norm_integral_le_of_norm_le ((hint s hs).mul_const η) ?_
      filter_upwards [ae_nonneg hμ] with x hx
      rw [← mul_sub, norm_mul, Real.norm_of_nonneg (Real.exp_pos _).le, Real.norm_eq_abs, abs_sub_comm]
      have := (hp _ (exp_mem (x := s * x) (by positivity))).le
      gcongr
    rw [integral_mul_const] at h3
    calc s ^ ρ * _ ≤ s ^ ρ * ((∫ x, Real.exp (-(s * x)) ∂μ) * η) := by
          have := Real.rpow_nonneg hs.le ρ
          gcongr
      _ = (s ^ ρ * ∫ x, Real.exp (-(s * x)) ∂μ) * η := by ring
      _ ≤ (C + 1) * η := by gcongr
      _ = η * (C + 1) := by ring
  have a2 : |Λ ρ C (fun u => p.eval u) - Λ ρ C g| ≤ η * (C + 1) := by
    rw [Λ, Λ, ← mul_sub, ← integral_sub (integrable_Λ hρ p.continuous) (integrable_Λ hρ hg), abs_mul,
      abs_of_nonneg (by positivity)]
    have h3 : |∫ y in Ioi (0 : ℝ), (y ^ (ρ - 1) * (Real.exp (-y) * p.eval (Real.exp (-y))) -
        y ^ (ρ - 1) * (Real.exp (-y) * g (Real.exp (-y))))| ≤
        ∫ y in Ioi (0 : ℝ), Real.exp (-y) * y ^ (ρ - 1) * η := by
      rw [← Real.norm_eq_abs]
      refine norm_integral_le_of_norm_le ((Real.GammaIntegral_convergent hρ).mul_const η) ?_
      filter_upwards [ae_restrict_mem measurableSet_Ioi] with y hy
      have hy : 0 < y := hy
      have h4 := Real.rpow_nonneg hy.le (ρ - 1)
      rw [← mul_sub, ← mul_sub, norm_mul, norm_mul, Real.norm_of_nonneg (Real.exp_pos _).le,
        Real.norm_of_nonneg h4, Real.norm_eq_abs]
      have := (hp _ (exp_mem hy.le)).le
      calc _ ≤ y ^ (ρ - 1) * (Real.exp (-y) * η) := by gcongr
        _ = _ := by ring
    rw [integral_mul_const, ← Real.Gamma_eq_integral hρ] at h3
    calc C / Real.Gamma ρ * _ ≤ C / Real.Gamma ρ * (Real.Gamma ρ * η) := by gcongr
      _ = C * η := by field_simp
      _ ≤ η * (C + 1) := by nlinarith
  rw [Real.dist_eq] at h1
  rw [Real.dist_eq]
  have h3 : |L μ ρ g s - Λ ρ C g| ≤ |L μ ρ g s - L μ ρ (fun u => p.eval u) s| +
      |L μ ρ (fun u => p.eval u) s - Λ ρ C (fun u => p.eval u)| +
      |Λ ρ C (fun u => p.eval u) - Λ ρ C g| := by
    have := abs_sub_le (L μ ρ g s) (L μ ρ (fun u => p.eval u) s) (Λ ρ C g)
    have := abs_sub_le (L μ ρ (fun u => p.eval u) s) (Λ ρ C (fun u => p.eval u)) (Λ ρ C g)
    linarith
  have h4 : η * (2 * (C + 1) + 1) = ε := by rw [hη]; field_simp
  linarith

/-- A continuous function between the indicator functions of `[e^{-a}, ∞)` and of `[e^{-b}, ∞)`, divided
by `u`. -/
noncomputable def g (a b u : ℝ) : ℝ :=
  max 0 (min 1 ((u - Real.exp (-b)) / (Real.exp (-a) - Real.exp (-b)))) / max u (Real.exp (-b))

theorem continuous_g (a b : ℝ) : Continuous (g a b) := by
  unfold g
  have h1 : Continuous fun u : ℝ =>
      max 0 (min 1 ((u - Real.exp (-b)) / (Real.exp (-a) - Real.exp (-b)))) := by fun_prop
  have h2 : Continuous fun u : ℝ => max u (Real.exp (-b)) := by fun_prop
  refine h1.div h2 fun u => ?_
  exact ((Real.exp_pos _).trans_le (le_max_right _ _)).ne'

theorem g_bounds {a b : ℝ} (hab : a < b) (y : ℝ) :
    (Iic a).indicator (fun _ => (1 : ℝ)) y ≤ Real.exp (-y) * g a b (Real.exp (-y)) ∧
      Real.exp (-y) * g a b (Real.exp (-y)) ≤ (Iic b).indicator (fun _ => (1 : ℝ)) y := by
  have hlt : 0 < Real.exp (-a) - Real.exp (-b) := sub_pos.2 (Real.exp_lt_exp.2 (by linarith))
  have hy := Real.exp_pos (-y)
  have hm : 0 < max (Real.exp (-y)) (Real.exp (-b)) := hy.trans_le (le_max_left _ _)
  have hg0 : 0 ≤ Real.exp (-y) * g a b (Real.exp (-y)) := by unfold g; positivity
  constructor
  · by_cases h : y ≤ a
    · rw [indicator_of_mem (show y ∈ Iic a from h)]
      have h1 : Real.exp (-a) ≤ Real.exp (-y) := Real.exp_le_exp.2 (by linarith)
      have h2 : Real.exp (-b) ≤ Real.exp (-y) := Real.exp_le_exp.2 (by linarith)
      have h3 : 1 ≤ (Real.exp (-y) - Real.exp (-b)) / (Real.exp (-a) - Real.exp (-b)) := by
        rw [le_div_iff₀ hlt]; linarith
      rw [g, min_eq_left h3, max_eq_right zero_le_one, max_eq_left h2, mul_one_div, div_self hy.ne']
    · rw [indicator_of_notMem (show y ∉ Iic a from h)]; exact hg0
  · by_cases h : y ≤ b
    · rw [indicator_of_mem (show y ∈ Iic b from h), g, ← mul_div_assoc, div_le_one hm]
      have h1 : max 0 (min 1 ((Real.exp (-y) - Real.exp (-b)) / (Real.exp (-a) - Real.exp (-b)))) ≤ 1 :=
        max_le zero_le_one (min_le_left _ _)
      calc _ ≤ Real.exp (-y) * 1 := by gcongr
        _ ≤ _ := by rw [mul_one]; exact le_max_left _ _
    · rw [indicator_of_notMem (show y ∉ Iic b from h)]
      have h1 : Real.exp (-y) ≤ Real.exp (-b) := Real.exp_le_exp.2 (by linarith)
      have h2 : (Real.exp (-y) - Real.exp (-b)) / (Real.exp (-a) - Real.exp (-b)) ≤ 0 :=
        div_nonpos_of_nonpos_of_nonneg (by linarith) hlt.le
      rw [g, max_eq_left ((min_le_right _ _).trans h2), zero_div, mul_zero]

theorem measure_lt_top (hint : ∀ s, 0 < s → Integrable (fun x => Real.exp (-(s * x))) μ) (t : ℝ) :
    μ (Iic t) < ⊤ := by
  have h := (hint 1 one_pos).measure_ge_lt_top (Real.exp_pos (-t))
  refine (measure_mono fun x hx => ?_).trans_lt h
  have hx : x ≤ t := hx
  show Real.exp (-t) ≤ Real.exp (-(1 * x))
  exact Real.exp_le_exp.2 (by linarith)

/-- `s^ρ μ([0, a/s]) ≤ L(g) ≤ s^ρ μ([0, b/s])`. -/
theorem L_bounds (hμ : μ (Iio 0) = 0) (hint : ∀ s, 0 < s → Integrable (fun x => Real.exp (-(s * x))) μ)
    {a b : ℝ} (hab : a < b) {s : ℝ} (hs : 0 < s) :
    s ^ ρ * μ.real (Iic (a / s)) ≤ L μ ρ (g a b) s ∧ L μ ρ (g a b) s ≤ s ^ ρ * μ.real (Iic (b / s)) := by
  have hi (c : ℝ) : Integrable ((Iic (c / s)).indicator fun _ => (1 : ℝ)) μ :=
    (integrable_indicator_iff measurableSet_Iic).2 (integrableOn_const (measure_lt_top hint _).ne)
  have he (c x : ℝ) : (Iic (c / s)).indicator (fun _ => (1 : ℝ)) x = (Iic c).indicator (fun _ => 1) (s * x) := by
    by_cases h : s * x ≤ c
    · rw [indicator_of_mem (show s * x ∈ Iic c from h), indicator_of_mem]
      show x ≤ c / s; rw [le_div_iff₀ hs]; linarith
    · rw [indicator_of_notMem (show s * x ∉ Iic c from h), indicator_of_notMem]
      intro h'; have h' : x ≤ c / s := h'; rw [le_div_iff₀ hs] at h'; exact h (by linarith)
  have hv (c : ℝ) : ∫ x, (Iic (c / s)).indicator (fun _ => (1 : ℝ)) x ∂μ = μ.real (Iic (c / s)) := by
    rw [integral_indicator_const _ measurableSet_Iic]; simp
  have hp := Real.rpow_nonneg hs.le ρ
  have hgi := integrable_L hμ hint (continuous_g a b) hs
  constructor
  · rw [L, ← hv]
    refine mul_le_mul_of_nonneg_left (integral_mono (hi a) hgi fun x => ?_) hp
    simp only [he]; exact (g_bounds hab _).1
  · rw [L, ← hv]
    refine mul_le_mul_of_nonneg_left (integral_mono hgi (hi b) fun x => ?_) hp
    simp only [he]; exact (g_bounds hab _).2

theorem Λ_bounds (hρ : 0 < ρ) (hC : 0 ≤ C) {a b : ℝ} (ha : 0 ≤ a) (hab : a < b) :
    C / Real.Gamma (ρ + 1) * a ^ ρ ≤ Λ ρ C (g a b) ∧ Λ ρ C (g a b) ≤ C / Real.Gamma (ρ + 1) * b ^ ρ := by
  have hG := Real.Gamma_pos_of_pos hρ
  have hq (c : ℝ) (hc : 0 ≤ c) : C / Real.Gamma (ρ + 1) * c ^ ρ =
      C / Real.Gamma ρ * ∫ y in Ioi (0 : ℝ), (Iic c).indicator (fun y => y ^ (ρ - 1)) y := by
    rw [setIntegral_indicator measurableSet_Iic, Ioi_inter_Iic, ← intervalIntegral.integral_of_le hc,
      integral_rpow (Or.inl (by linarith)), sub_add_cancel, Real.zero_rpow hρ.ne', sub_zero,
      Real.Gamma_add_one hρ.ne']
    field_simp
  have hi (c : ℝ) (hc : 0 ≤ c) : IntegrableOn ((Iic c).indicator fun y => y ^ (ρ - 1)) (Ioi 0) := by
    rw [IntegrableOn, integrable_indicator_iff measurableSet_Iic, IntegrableOn, Measure.restrict_restrict
      measurableSet_Iic, inter_comm, Ioi_inter_Iic, ← IntegrableOn,
      ← intervalIntegrable_iff_integrableOn_Ioc_of_le hc]
    exact intervalIntegral.intervalIntegrable_rpow' (by linarith)
  have hgi := integrable_Λ hρ (continuous_g a b)
  have hE {c y : ℝ} : (Iic c).indicator (fun y => y ^ (ρ - 1)) y =
      y ^ (ρ - 1) * (Iic c).indicator (fun _ => (1 : ℝ)) y := by
    by_cases h : y ∈ Iic c
    · rw [indicator_of_mem h, indicator_of_mem h, mul_one]
    · rw [indicator_of_notMem h, indicator_of_notMem h, mul_zero]
  constructor
  · rw [hq a ha, Λ]
    refine mul_le_mul_of_nonneg_left (setIntegral_mono_on (hi a ha) hgi measurableSet_Ioi fun y hy => ?_)
      (by positivity)
    rw [hE]
    exact mul_le_mul_of_nonneg_left (g_bounds hab _).1 (Real.rpow_nonneg (le_of_lt hy) _)
  · rw [hq b (ha.trans hab.le), Λ]
    refine mul_le_mul_of_nonneg_left (setIntegral_mono_on hgi (hi b (ha.trans hab.le)) measurableSet_Ioi
      fun y hy => ?_) (by positivity)
    rw [hE]
    exact mul_le_mul_of_nonneg_left (g_bounds hab _).2 (Real.rpow_nonneg (le_of_lt hy) _)

/-- Q5656673, **Hardy–Littlewood tauberian theorem**, integral (Karamata) form: let `μ` be a measure on
`[0, ∞)`, with distribution function `F t = μ [0, t]`, whose Laplace transform `ω s = ∫ e^{-sx} dF(x)` is finite
for all `s > 0`, and let `ρ > 0`. If `s^ρ ω s → C` as `s → 0+`, then `F t / t^ρ → C / Γ(ρ + 1)` as
`t → ∞`. -/
theorem karamata (hμ : μ (Iio 0) = 0) (hint : ∀ s, 0 < s → Integrable (fun x => Real.exp (-(s * x))) μ)
    (hρ : 0 < ρ) (h : Tendsto (fun s => s ^ ρ * ∫ x, Real.exp (-(s * x)) ∂μ) (𝓝[>] 0) (𝓝 C)) :
    Tendsto (fun t => μ.real (Iic t) / t ^ ρ) atTop (𝓝 (C / Real.Gamma (ρ + 1))) := by
  have hC : 0 ≤ C := by
    refine ge_of_tendsto h ?_
    filter_upwards [self_mem_nhdsWithin] with s hs
    exact mul_nonneg (Real.rpow_nonneg (le_of_lt hs) _) (integral_nonneg fun x => (Real.exp_pos _).le)
  set A := C / Real.Gamma (ρ + 1)
  have hcont : Tendsto (fun c : ℝ => A * c ^ ρ) (𝓝 1) (𝓝 A) := by
    have := ((Real.continuousAt_rpow_const 1 ρ (Or.inl one_ne_zero)).const_mul A).tendsto
    simpa using this
  have key : Tendsto (fun s => s ^ ρ * μ.real (Iic (1 / s))) (𝓝[>] 0) (𝓝 A) := by
    refine tendsto_order.2 ⟨fun x hx => ?_, fun x hx => ?_⟩
    · have h1 : ∀ᶠ c in 𝓝[<] (1 : ℝ), x < A * c ^ ρ ∧ 0 < c := by
        refine ((hcont.eventually_const_lt hx).and (lt_mem_nhds one_pos)).filter_mono nhdsWithin_le_nhds
      obtain ⟨c, ⟨hc1, hc2⟩, hc3⟩ := (h1.and self_mem_nhdsWithin).exists
      have h2 := (tendsto_L hμ hint hρ h (continuous_g c 1)).eventually_const_lt
        (hc1.trans_le (Λ_bounds hρ hC hc2.le hc3).1)
      filter_upwards [h2, self_mem_nhdsWithin] with s h2 hs
      exact h2.trans_le (L_bounds hμ hint hc3 hs).2
    · have h1 : ∀ᶠ c in 𝓝[>] (1 : ℝ), A * c ^ ρ < x :=
        (hcont.eventually_lt_const hx).filter_mono nhdsWithin_le_nhds
      obtain ⟨c, hc1, hc3⟩ := (h1.and self_mem_nhdsWithin).exists
      have h2 := (tendsto_L hμ hint hρ h (continuous_g 1 c)).eventually_lt_const
        ((Λ_bounds hρ hC zero_le_one hc3).2.trans_lt hc1)
      filter_upwards [h2, self_mem_nhdsWithin] with s h2 hs
      exact (L_bounds hμ hint hc3 hs).1.trans_lt h2
  refine (key.comp tendsto_inv_atTop_nhdsGT_zero).congr' ?_
  filter_upwards [eventually_gt_atTop 0] with t ht
  simp only [Function.comp, one_div, inv_inv]
  rw [Real.inv_rpow ht.le, inv_mul_eq_div]

/-- Q5656673, **Hardy–Littlewood tauberian theorem**, for series: let `a n ≥ 0` and suppose that
`∑ a n e^{-ny}` converges for all `y > 0` and that `y ∑ a n e^{-ny} → C` as `y → 0+`. Then
`(a 0 + … + a n) / n → C`. For `C = 1` this is the original statement: if `∑ a n e^{-ny} ∼ 1/y`, then
`a 0 + … + a n ∼ n`. -/
theorem hardy_littlewood {a : ℕ → ℝ} (ha : ∀ n, 0 ≤ a n)
    (hsum : ∀ y, 0 < y → Summable fun n : ℕ => a n * Real.exp (-(n * y)))
    (h : Tendsto (fun y => y * ∑' n : ℕ, a n * Real.exp (-(n * y))) (𝓝[>] 0) (𝓝 C)) :
    Tendsto (fun n : ℕ => (∑ k ∈ Finset.range (n + 1), a k) / n) atTop (𝓝 C) := by
  let ν : ℕ → Measure ℝ := fun n => ENNReal.ofReal (a n) • Measure.dirac (n : ℝ)
  have hνi (f : ℝ → ℝ) (n : ℕ) : ∫ x, f x ∂(ν n) = a n * f n := by
    simp only [ν]
    rw [integral_smul_measure, integral_dirac, ENNReal.toReal_ofReal (ha n), smul_eq_mul]
  have hνI (f : ℝ → ℝ) (n : ℕ) : Integrable f (ν n) :=
    (integrable_dirac (by simp)).smul_measure ENNReal.ofReal_ne_top
  have hint : ∀ s, 0 < s → Integrable (fun x => Real.exp (-(s * x))) (Measure.sum ν) := fun s hs => by
    refine integrable_sum_measure (fun n => hνI _ n) ?_
    simp only [hνi, Real.norm_eq_abs, abs_of_pos (Real.exp_pos _)]
    exact (hsum s hs).congr fun n => by rw [mul_comm s]
  have hμ : (Measure.sum ν) (Iio 0) = 0 := by
    rw [Measure.sum_apply _ measurableSet_Iio, ENNReal.tsum_eq_zero]
    intro n; simp [ν]
  have hF (n : ℕ) : (Measure.sum ν).real (Iic (n : ℝ)) = ∑ k ∈ Finset.range (n + 1), a k := by
    rw [measureReal_def, Measure.sum_apply _ measurableSet_Iic, tsum_eq_sum (s := Finset.range (n + 1))]
    · rw [ENNReal.toReal_sum (fun k _ => by simp [ν, ENNReal.mul_eq_top, indicator_apply]; try split_ifs <;> simp)]
      refine Finset.sum_congr rfl fun k hk => ?_
      have hk : k ≤ n := by simpa [Nat.lt_succ_iff] using hk
      simp [ν, hk, ha k]
    · intro k hk
      have hk : ¬ k ≤ n := by simpa [Nat.lt_succ_iff] using hk
      simp [ν, hk]
  have h1 := karamata (ρ := 1) hμ hint one_pos (C := C) (h.congr' (by
    filter_upwards [self_mem_nhdsWithin] with s hs
    rw [Real.rpow_one, integral_sum_measure (hint s hs)]
    simp only [hνi, mul_comm s]))
  have h2 := h1.comp tendsto_natCast_atTop_atTop
  have e : Real.Gamma (1 + 1) = 1 := by rw [Real.Gamma_add_one one_ne_zero, Real.Gamma_one, one_mul]
  rw [e, div_one] at h2
  refine h2.congr fun n => ?_
  simp only [Function.comp, hF, Real.rpow_one]

/-- Q5656673, **Hardy–Littlewood tauberian theorem**, for power series: if `a n ≥ 0`, the series
`∑ a n x^n` converges for `0 ≤ x < 1` and `(1 - x) ∑ a n x^n → C` as `x → 1-`, then
`(a 0 + … + a n) / n → C`. -/
theorem hardy_littlewood_powerSeries {a : ℕ → ℝ} (ha : ∀ n, 0 ≤ a n)
    (hsum : ∀ x, 0 ≤ x → x < 1 → Summable fun n : ℕ => a n * x ^ n)
    (h : Tendsto (fun x => (1 - x) * ∑' n : ℕ, a n * x ^ n) (𝓝[<] 1) (𝓝 C)) :
    Tendsto (fun n : ℕ => (∑ k ∈ Finset.range (n + 1), a k) / n) atTop (𝓝 C) := by
  have he (n : ℕ) (y : ℝ) : Real.exp (-(n * y)) = Real.exp (-y) ^ n := by
    rw [← Real.exp_nat_mul]; congr 1; ring
  refine hardy_littlewood ha (fun y hy => ?_) ?_
  · simp only [he]
    exact hsum _ (Real.exp_pos _).le (exp_lt_one (by linarith))
  · have h1 : Tendsto (fun y : ℝ => Real.exp (-y)) (𝓝[>] 0) (𝓝[<] 1) := by
      refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
      · have : Continuous fun y : ℝ => Real.exp (-y) := by fun_prop
        have := this.tendsto 0
        rw [neg_zero, Real.exp_zero] at this
        exact this.mono_left nhdsWithin_le_nhds
      · filter_upwards [self_mem_nhdsWithin] with y hy
        have hy : 0 < y := hy
        exact exp_lt_one (by linarith)
    have h2 : Tendsto (fun y : ℝ => (1 - Real.exp (-y)) / y) (𝓝[>] 0) (𝓝 1) := by
      have hd : HasDerivAt (fun y : ℝ => 1 - Real.exp (-y)) 1 0 := by
        have := ((hasDerivAt_neg (0 : ℝ)).exp).const_sub 1
        simpa using this
      have h4 := (hasDerivAt_iff_tendsto_slope.1 hd).mono_left
        (nhdsWithin_mono (0 : ℝ) (show Ioi (0 : ℝ) ⊆ {0}ᶜ from fun x hx => ne_of_gt hx))
      refine h4.congr fun s => ?_
      simp [slope_def_field]
    have h3 := (h.comp h1).div h2 one_ne_zero
    rw [div_one] at h3
    refine h3.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with y hy
    have hy : 0 < y := hy
    have h5 : 1 - Real.exp (-y) ≠ 0 := (sub_pos.2 (exp_lt_one (by linarith))).ne'
    simp only [Pi.div_apply, Function.comp, he]
    field_simp

end Thousand.Tauberian
