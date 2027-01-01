import Mathlib.Analysis.Complex.PhragmenLindelof
import Mathlib.Analysis.Complex.RemovableSingularity
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Complex
import Mathlib.Analysis.Analytic.IsolatedZeros
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Arctan
import Mathlib.Analysis.Complex.Convex
import Mathlib.Analysis.SpecialFunctions.Trigonometric.DerivHyp

/-!
# Carlson's theorem

A function of exponential type in the right half-plane whose type on the imaginary axis is less than `π` and which
vanishes at the positive integers is zero.
-/

set_option autoImplicit false

open Set Filter Topology Complex Asymptotics Bornology
open scoped Real

namespace Thousand.Carlson

/-! ### The sine -/

theorem normSq_sin (z : ℂ) : ‖Complex.sin z‖ ^ 2 = Real.sin z.re ^ 2 + Real.sinh z.im ^ 2 := by
  have h : Complex.sin z = ((Real.sin z.re * Real.cosh z.im : ℝ) : ℂ) + ((Real.cos z.re * Real.sinh z.im : ℝ) : ℂ) * I := by
    rw [Complex.sin_eq]; push_cast; ring
  rw [h, Complex.sq_norm, Complex.normSq_add_mul_I]
  have h1 := Real.cosh_sq z.im
  have h2 := Real.sin_sq_add_cos_sq z.re
  linear_combination Real.sin z.re ^ 2 * h1 + Real.sinh z.im ^ 2 * h2

theorem norm_sin_ge {z : ℂ} (hz : 1 / 2 ≤ |z.im|) : Real.exp (π * |z.im|) / 4 ≤ ‖Complex.sin (π * z)‖ := by
  have h1 : Real.sinh (π * |z.im|) ^ 2 ≤ ‖Complex.sin (π * z)‖ ^ 2 := by
    rw [normSq_sin]
    have : (π * z : ℂ).im = π * z.im := by simp
    rw [this]
    have h2 : Real.sinh (π * |z.im|) ^ 2 = Real.sinh (π * z.im) ^ 2 := by
      rcases abs_cases z.im with ⟨h, -⟩ | ⟨h, -⟩ <;> rw [h]
      rw [mul_neg, Real.sinh_neg, neg_sq]
    rw [h2]; nlinarith [sq_nonneg (Real.sin (π * z : ℂ).re)]
  have hp := Real.pi_gt_three
  have h3 : 0 ≤ π * |z.im| := by positivity
  have h4 : Real.sinh (π * |z.im|) ≤ ‖Complex.sin (π * z)‖ :=
    (pow_le_pow_iff_left₀ (Real.sinh_nonneg_iff.2 h3) (norm_nonneg _) two_ne_zero).1 h1
  refine le_trans ?_ h4
  rw [Real.sinh_eq]
  have h5 : 2 ≤ Real.exp (π * |z.im|) := by
    have := Real.add_one_le_exp (π * |z.im|)
    nlinarith
  have h6 : Real.exp (-(π * |z.im|)) ≤ 1 := Real.exp_le_one_iff.2 (by linarith)
  linarith

theorem norm_sin_half {z : ℂ} (n : ℤ) (hz : z.re = n + 1 / 2) : 1 ≤ ‖Complex.sin (π * z)‖ := by
  have h1 : (1 : ℝ) ^ 2 ≤ ‖Complex.sin (π * z)‖ ^ 2 := by
    rw [normSq_sin]
    have : (π * z : ℂ).re = n * π + π / 2 := by simp [hz]; ring
    rw [this, Real.sin_add_pi_div_two]
    have h2 : Real.cos (n * π) ^ 2 = 1 := by
      have := Real.sin_sq_add_cos_sq (n * π)
      rw [Real.sin_int_mul_pi] at this; linarith
    rw [h2]; nlinarith [sq_nonneg (Real.sinh (π * z : ℂ).im)]
  exact (pow_le_pow_iff_left₀ zero_le_one (norm_nonneg _) two_ne_zero).1 h1

/-! ### The quotient `f(z) / sin(π z)` -/

/-- The function `f(z) / sin(π z)`, with the removable singularities filled in. -/
noncomputable def quot (f : ℂ → ℂ) (z : ℂ) : ℂ :=
  if Complex.sin (π * z) = 0 then deriv f z / (π * Complex.cos (π * z)) else f z / Complex.sin (π * z)

theorem quot_mul {f : ℂ → ℂ} {z : ℂ} (h : Complex.sin (π * z) ≠ 0) : quot f z * Complex.sin (π * z) = f z := by
  rw [quot, if_neg h, div_mul_cancel₀ _ h]

theorem norm_quot_le {f : ℂ → ℂ} {z : ℂ} {m : ℝ} (hm : 0 < m) (h : m ≤ ‖Complex.sin (π * z)‖) :
    ‖quot f z‖ ≤ ‖f z‖ / m := by
  have h0 : Complex.sin (π * z) ≠ 0 := norm_pos_iff.1 (hm.trans_le h)
  rw [quot, if_neg h0, norm_div]
  gcongr

theorem hasDerivAt_sin_pi (z : ℂ) : HasDerivAt (fun z : ℂ => Complex.sin (π * z)) (π * Complex.cos (π * z)) z := by
  have h := ((hasDerivAt_id z).const_mul (π : ℂ)).csin
  simp only [id, mul_one] at h
  rw [mul_comm]; exact h

theorem differentiableAt_quot {f : ℂ → ℂ} {U : Set ℂ} (hU : IsOpen U) (hf : DifferentiableOn ℂ f U)
    {z : ℂ} (hz : z ∈ U) (h0 : Complex.sin (π * z) = 0 → f z = 0) : DifferentiableAt ℂ (quot f) z := by
  have hs : Differentiable ℂ fun z : ℂ => Complex.sin (π * z) := fun z => (hasDerivAt_sin_pi z).differentiableAt
  by_cases h : Complex.sin (π * z) = 0
  · have hc : (π * Complex.cos (π * z) : ℂ) ≠ 0 := by
      refine mul_ne_zero (by exact_mod_cast Real.pi_ne_zero) fun hc => ?_
      have := Complex.sin_sq_add_cos_sq (π * z)
      rw [h, hc] at this; simp at this
    have h1 : DifferentiableAt ℂ (dslope f z) z :=
      ((Complex.differentiableOn_dslope (hU.mem_nhds hz)).2 hf).differentiableAt (hU.mem_nhds hz)
    have h2 : DifferentiableAt ℂ (dslope (fun z : ℂ => Complex.sin (π * z)) z) z :=
      ((Complex.differentiableOn_dslope univ_mem).2 hs.differentiableOn).differentiableAt univ_mem
    have h3 : dslope (fun z : ℂ => Complex.sin (π * z)) z z ≠ 0 := by
      rw [dslope_same, (hasDerivAt_sin_pi z).deriv]; exact hc
    refine (h1.div h2 h3).congr_of_eventuallyEq ?_
    filter_upwards [h2.continuousAt.eventually_ne h3] with w hw
    rcases eq_or_ne w z with rfl | hwz
    · rw [quot, if_pos h, Pi.div_apply, dslope_same, dslope_same, (hasDerivAt_sin_pi w).deriv]
    · have e1 : dslope (fun z : ℂ => Complex.sin (π * z)) z w = Complex.sin (π * w) / (w - z) := by
        rw [dslope_of_ne _ hwz, slope_def_field, h, sub_zero]
      have e2 : dslope f z w = f w / (w - z) := by
        rw [dslope_of_ne _ hwz, slope_def_field, h0 h, sub_zero]
      have h4 : Complex.sin (π * w) ≠ 0 := by
        intro h5; rw [e1, h5, zero_div] at hw; exact hw rfl
      rw [quot, if_neg h4, Pi.div_apply, e1, e2]
      have := sub_ne_zero.2 hwz
      field_simp
  · refine ((hf.differentiableAt (hU.mem_nhds hz)).div (hs z) h).congr_of_eventuallyEq ?_
    filter_upwards [(hs z).continuousAt.eventually_ne h] with w hw
    rw [quot, if_neg hw, Pi.div_apply]

/-! ### First application of the Phragmén–Lindelöf principle -/

/-- The data of the theorem. -/
structure Data (f : ℂ → ℂ) (C τ c : ℝ) : Prop where
  diff : DiffContOnCl ℂ f {z | 0 < z.re}
  hτ : 0 ≤ τ
  hc : 0 ≤ c
  hcπ : c < π
  bound : ∀ z : ℂ, 0 ≤ z.re → ‖f z‖ ≤ C * Real.exp (τ * ‖z‖)
  boundI : ∀ y : ℝ, ‖f (y * I)‖ ≤ C * Real.exp (c * |y|)
  zero : ∀ n : ℕ, 1 ≤ n → f n = 0

variable {f : ℂ → ℂ} {C τ c : ℝ}

theorem Data.C_nonneg (h : Data f C τ c) : 0 ≤ C := by
  have := (norm_nonneg _).trans (h.boundI 0)
  simpa using this

theorem quadrant_bound (h : Data f C τ c) (σ : ℝ) (hσ : σ = 1 ∨ σ = -1) {z : ℂ} (hz : 0 ≤ z.re)
    (hz' : 0 ≤ σ * z.im) : ‖f z‖ ≤ C * Real.exp (τ * z.re + c * (σ * z.im)) := by
  have hC := h.C_nonneg
  set F : ℂ → ℂ := fun z => Complex.exp (-τ * z + σ * c * I * z) * f z with hF
  have hFn (w : ℂ) : ‖F w‖ = Real.exp (-τ * w.re - c * (σ * w.im)) * ‖f w‖ := by
    rw [hF]; simp only [norm_mul, Complex.norm_exp]
    congr 2
    simp; ring
  have hdiff : DiffContOnCl ℂ F {z | 0 < z.re} := by
    have h1 : Differentiable ℂ fun z : ℂ => Complex.exp (-τ * z + σ * c * I * z) := by fun_prop
    exact ⟨h1.differentiableOn.mul h.diff.differentiableOn, h1.continuous.continuousOn.mul h.diff.continuousOn⟩
  have hgrowth : ∀ w : ℂ, 0 ≤ w.re → 0 ≤ σ * w.im → ‖F w‖ ≤ C * Real.exp (τ * ‖w‖ ^ (1 : ℝ)) := by
    intro w hw hw'
    rw [hFn, Real.rpow_one]
    calc _ ≤ 1 * (C * Real.exp (τ * ‖w‖)) := by
          gcongr
          · refine Real.exp_le_one_iff.2 ?_
            have := mul_nonneg h.hτ hw; have := mul_nonneg h.hc hw'; linarith
          · exact h.bound w hw
      _ = _ := one_mul _
  have hre : ∀ x : ℝ, 0 ≤ x → ‖F x‖ ≤ C := by
    intro x hx
    rw [hFn]
    calc _ ≤ Real.exp (-τ * x) * (C * Real.exp (τ * x)) := by
          have h1 := h.bound x (by simpa using hx)
          rw [Complex.norm_real, Real.norm_of_nonneg hx] at h1
          have h2 : -τ * (x : ℂ).re - c * (σ * (x : ℂ).im) = -τ * x := by simp
          rw [h2]; gcongr
      _ = C * Real.exp (-τ * x + τ * x) := by rw [Real.exp_add]; ring
      _ = C := by simp
  have him : ∀ x : ℝ, 0 ≤ x → ‖F ((σ * x : ℝ) * I)‖ ≤ C := by
    intro x hx
    have hσ2 : σ * (σ * x) = x := by rcases hσ with rfl | rfl <;> ring
    have hσ3 : |σ * x| = x := by rcases hσ with rfl | rfl <;> simp [abs_of_nonneg hx]
    rw [hFn]
    calc _ ≤ Real.exp (-c * x) * (C * Real.exp (c * x)) := by
          have h1 := h.boundI (σ * x)
          rw [hσ3] at h1
          have h2 : -τ * (((σ * x : ℝ) : ℂ) * I).re - c * (σ * (((σ * x : ℝ) : ℂ) * I).im) = -c * x := by
            have h3 : (((σ * x : ℝ) : ℂ) * I).re = 0 := by simp
            have h4 : (((σ * x : ℝ) : ℂ) * I).im = σ * x := by simp
            rw [h3, h4]; linear_combination -c * hσ2
          rw [h2]; gcongr
      _ = C * Real.exp (-c * x + c * x) := by rw [Real.exp_add]; ring
      _ = C := by simp
  have key : ‖F z‖ ≤ C := by
    rcases hσ with rfl | rfl
    · refine PhragmenLindelof.quadrant_I (hdiff.mono fun w hw => hw.1) ⟨1, by norm_num, τ, ?_⟩ hre
        (fun x hx => by simpa using him x hx) hz (by simpa using hz')
      refine IsBigO.of_bound C ?_
      filter_upwards [mem_inf_of_right (mem_principal_self _)] with w hw
      rw [Real.norm_of_nonneg (Real.exp_pos _).le]
      exact hgrowth w (le_of_lt hw.1) (by simpa using (le_of_lt hw.2))
    · refine PhragmenLindelof.quadrant_IV (hdiff.mono fun w hw => hw.1) ⟨1, by norm_num, τ, ?_⟩ hre
        (fun x hx => by simpa using him (-x) (by linarith)) hz (by simpa using hz')
      refine IsBigO.of_bound C ?_
      filter_upwards [mem_inf_of_right (mem_principal_self _)] with w hw
      rw [Real.norm_of_nonneg (Real.exp_pos _).le]
      have h2 : w.im < 0 := hw.2
      exact hgrowth w (le_of_lt hw.1) (by linarith)
  rw [hFn] at key
  calc ‖f z‖ = Real.exp (τ * z.re + c * (σ * z.im)) * (Real.exp (-τ * z.re - c * (σ * z.im)) * ‖f z‖) := by
        rw [← mul_assoc, ← Real.exp_add]
        have : τ * z.re + c * (σ * z.im) + (-τ * z.re - c * (σ * z.im)) = 0 := by ring
        rw [this, Real.exp_zero, one_mul]
    _ ≤ Real.exp (τ * z.re + c * (σ * z.im)) * C := by gcongr
    _ = _ := mul_comm _ _

theorem halfplane_bound (h : Data f C τ c) {z : ℂ} (hz : 0 ≤ z.re) :
    ‖f z‖ ≤ C * Real.exp (τ * z.re + c * |z.im|) := by
  rcases abs_cases z.im with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · rw [h1]; simpa using quadrant_bound h 1 (Or.inl rfl) hz (by linarith)
  · rw [h1]; simpa using quadrant_bound h (-1) (Or.inr rfl) hz (by linarith)

/-! ### The bound of the quotient -/

theorem quot_differentiableAt (h : Data f C τ c) {z : ℂ} (hz : 0 < z.re) : DifferentiableAt ℂ (quot f) z := by
  refine differentiableAt_quot (isOpen_lt continuous_const continuous_re) h.diff.differentiableOn hz fun h0 => ?_
  obtain ⟨n, hn⟩ := Complex.sin_eq_zero_iff.1 h0
  have h1 : z = n := by
    refine mul_left_cancel₀ (a := (π : ℂ)) (by exact_mod_cast Real.pi_ne_zero) ?_
    rw [hn, mul_comm]
  rw [h1] at hz ⊢
  have h2 : (0 : ℝ) < n := by simpa using hz
  have h3 : 0 < n := by exact_mod_cast h2
  obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le h3.le
  have := h.zero m (by omega)
  exact_mod_cast this

theorem quot_bound (h : Data f C τ c) {z : ℂ} (hz : 1 / 2 ≤ z.re) :
    ‖quot f z‖ ≤ 4 * C * Real.exp (τ + π / 2) * Real.exp (τ * z.re - (π - c) * |z.im|) := by
  have hC := h.C_nonneg
  have hτ := h.hτ
  have hc := h.hc
  have hcπ := h.hcπ
  rcases le_total (1 / 2) |z.im| with hy | hy
  · calc ‖quot f z‖ ≤ ‖f z‖ / (Real.exp (π * |z.im|) / 4) := norm_quot_le (by positivity) (norm_sin_ge hy)
      _ ≤ C * Real.exp (τ * z.re + c * |z.im|) / (Real.exp (π * |z.im|) / 4) := by
          gcongr; exact halfplane_bound h (by linarith)
      _ = 4 * C * 1 * Real.exp (τ * z.re - (π - c) * |z.im|) := by
          have : Real.exp (τ * z.re - (π - c) * |z.im|) =
              Real.exp (τ * z.re + c * |z.im|) / Real.exp (π * |z.im|) := by
            rw [← Real.exp_sub]; congr 1; ring
          rw [this]; field_simp
      _ ≤ _ := by
          gcongr
          exact Real.one_le_exp (by positivity)
  · -- a rectangle around an integer
    obtain ⟨n, hn1, hn2, hn3⟩ : ∃ n : ℤ, (n : ℝ) + 1 / 2 ≤ z.re ∧ z.re ≤ n + 1 + 1 / 2 ∧ 0 ≤ n := by
      refine ⟨⌊z.re - 1 / 2⌋, ?_, ?_, Int.floor_nonneg.2 (by linarith)⟩
      · linarith [Int.floor_le (z.re - 1 / 2)]
      · linarith [Int.lt_floor_add_one (z.re - 1 / 2)]
    have hn0 : (0 : ℝ) ≤ n := by exact_mod_cast hn3
    set R : Set ℂ := Ioo ((n : ℝ) + 1 / 2) (n + 1 + 1 / 2) ×ℂ Ioo (-(1 / 2) : ℝ) (1 / 2) with hR
    have hcl : closure R = Icc ((n : ℝ) + 1 / 2) (n + 1 + 1 / 2) ×ℂ Icc (-(1 / 2) : ℝ) (1 / 2) := by
      rw [hR, closure_reProdIm, closure_Ioo (by linarith), closure_Ioo (by norm_num)]
    have hzR : z ∈ closure R := by
      rw [hcl]; exact ⟨⟨hn1, hn2⟩, abs_le.1 hy⟩
    have hRb : IsBounded R := (Metric.isBounded_Ioo _ _).reProdIm (Metric.isBounded_Ioo _ _)
    have hd : DiffContOnCl ℂ (quot f) R := by
      refine DifferentiableOn.diffContOnCl fun w hw => ?_
      rw [hcl] at hw
      have h1 : (n : ℝ) + 1 / 2 ≤ w.re := hw.1.1
      exact (quot_differentiableAt h (by linarith)).differentiableWithinAt
    have hfr : ∀ w ∈ frontier R, ‖quot f w‖ ≤ 4 * (C * Real.exp (τ * (z.re + 1) + c * (1 / 2))) := by
      intro w hw
      have hw' : w ∈ closure R := frontier_subset_closure hw
      rw [hcl] at hw'
      obtain ⟨⟨a1, a2⟩, a3⟩ := hw'
      have a4 : |w.im| ≤ 1 / 2 := abs_le.2 a3
      have hs : 1 / 4 ≤ ‖Complex.sin (π * w)‖ := by
        rw [hR, frontier_reProdIm, frontier_Ioo (by norm_num), frontier_Ioo (by linarith)] at hw
        rcases hw with ⟨-, h1⟩ | ⟨h1, -⟩
        · have h2 : |w.im| = 1 / 2 := by
            rcases h1 with h1 | h1
            · rw [h1, abs_neg, abs_of_nonneg (by norm_num)]
            · rw [show w.im = 1 / 2 from h1, abs_of_nonneg (by norm_num)]
          refine le_trans ?_ (norm_sin_ge h2.ge)
          have := Real.one_le_exp (x := π * |w.im|) (by positivity)
          linarith
        · rcases h1 with h1 | h1
          · linarith [norm_sin_half (z := w) n h1]
          · have h1 : w.re = n + 1 + 1 / 2 := h1
            linarith [norm_sin_half (z := w) (n + 1) (by push_cast; exact h1)]
      calc ‖quot f w‖ ≤ ‖f w‖ / (1 / 4) := norm_quot_le (by norm_num) hs
        _ = 4 * ‖f w‖ := by ring
        _ ≤ 4 * (C * Real.exp (τ * w.re + c * |w.im|)) := by
            gcongr; exact halfplane_bound h (by linarith)
        _ ≤ _ := by gcongr; linarith
    refine (Complex.norm_le_of_forall_mem_frontier_norm_le hRb hd hfr hzR).trans ?_
    have h1 : 4 * (C * Real.exp (τ * (z.re + 1) + c * (1 / 2))) ≤
        4 * (C * Real.exp ((τ + π / 2) + (τ * z.re - (π - c) * |z.im|))) := by
      refine mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) hC) (by norm_num)
      have := mul_le_mul_of_nonneg_left hy (by linarith : 0 ≤ π - c)
      linarith
    rw [Real.exp_add (τ + π / 2)] at h1
    linarith

/-! ### Second application of the Phragmén–Lindelöf principle -/

theorem quot_eq_zero (h : Data f C τ c) {r : ℝ} (hr : 0 < r) : quot f (1 / 2 + r) = 0 := by
  have hC := h.C_nonneg
  have hτ := h.hτ
  set δ := π - c with hδ
  have hδ0 : 0 < δ := by have := h.hcπ; linarith
  set K := 4 * C * Real.exp (τ + π / 2) * Real.exp (τ / 2) with hK
  have hK0 : 0 ≤ K := by positivity
  -- the bound with an arbitrary exponential factor
  have key : ∀ N : ℝ, 0 < N → ‖quot f (1 / 2 + r)‖ * Real.exp (N * r) ≤ K := by
    intro N hN
    set θ := Real.arctan ((τ + N) / δ) with hθ
    have hθ0 : 0 < θ := Real.arctan_pos.2 (by positivity)
    have hθ1 : θ < π / 2 := Real.arctan_lt_pi_div_two _
    have hcos : 0 < Real.cos θ := Real.cos_arctan_pos _
    have htan : (τ + N) * Real.cos θ = δ * Real.sin θ := by
      have h1 : Real.sin θ / Real.cos θ = (τ + N) / δ := by rw [← Real.tan_eq_sin_div_cos, hθ, Real.tan_arctan]
      rw [div_eq_div_iff hcos.ne' hδ0.ne'] at h1
      linarith
    set Φ : ℂ → ℂ := fun ζ => quot f (1 / 2 + Complex.exp ζ) * Complex.exp (N * Complex.exp ζ) with hΦ
    have hre (ζ : ℂ) : (1 / 2 + Complex.exp ζ).re = 1 / 2 + Real.exp ζ.re * Real.cos ζ.im := by
      rw [Complex.add_re, Complex.exp_re]; norm_num
    have him (ζ : ℂ) : (1 / 2 + Complex.exp ζ).im = Real.exp ζ.re * Real.sin ζ.im := by
      rw [Complex.add_im, Complex.exp_im]; norm_num
    have hcosn {ζ : ℂ} (h1 : -θ ≤ ζ.im) (h2 : ζ.im ≤ θ) : 0 ≤ Real.cos ζ.im :=
      Real.cos_nonneg_of_neg_pi_div_two_le_of_le (by linarith) (by linarith)
    have hΦb {ζ : ℂ} (h1 : -θ ≤ ζ.im) (h2 : ζ.im ≤ θ) : ‖Φ ζ‖ ≤
        K * Real.exp (Real.exp ζ.re * ((τ + N) * Real.cos ζ.im - δ * |Real.sin ζ.im|)) := by
      have h3 := quot_bound h (z := 1 / 2 + Complex.exp ζ) (by
        rw [hre]; have := mul_nonneg (Real.exp_pos ζ.re).le (hcosn h1 h2); linarith)
      rw [hre, him, abs_mul, abs_of_pos (Real.exp_pos _)] at h3
      rw [hΦ]; simp only [norm_mul, Complex.norm_exp]
      have h4 : (N * Complex.exp ζ : ℂ).re = N * (Real.exp ζ.re * Real.cos ζ.im) := by
        rw [Complex.re_ofReal_mul, Complex.exp_re]
      rw [h4]
      calc _ ≤ (4 * C * Real.exp (τ + π / 2) * Real.exp (τ * (1 / 2 + Real.exp ζ.re * Real.cos ζ.im) -
              (π - c) * (Real.exp ζ.re * |Real.sin ζ.im|))) * Real.exp (N * (Real.exp ζ.re * Real.cos ζ.im)) := by
            gcongr
        _ = _ := by
            rw [hK, mul_assoc, mul_assoc (4 * C * _), ← Real.exp_add, ← Real.exp_add]
            congr 2; ring
    have hd : DiffContOnCl ℂ Φ (im ⁻¹' Ioo (-θ) θ) := by
      refine DifferentiableOn.diffContOnCl fun ζ hζ => ?_
      rw [Complex.closure_preimage_im, closure_Ioo (by linarith)] at hζ
      obtain ⟨h1, h2⟩ := hζ
      have h3 : 0 < (1 / 2 + Complex.exp ζ).re := by
        rw [hre]; have := mul_nonneg (Real.exp_pos ζ.re).le (hcosn h1 h2); linarith
      have h4 : DifferentiableAt ℂ (fun ζ : ℂ => 1 / 2 + Complex.exp ζ) ζ := by fun_prop
      have h5 : DifferentiableAt ℂ (fun ζ : ℂ => Complex.exp (N * Complex.exp ζ)) ζ := by fun_prop
      have h6 : DifferentiableAt ℂ (fun ζ : ℂ => quot f (1 / 2 + Complex.exp ζ)) ζ :=
        DifferentiableAt.comp (g := quot f) (f := fun ζ : ℂ => 1 / 2 + Complex.exp ζ) ζ
          (quot_differentiableAt h h3) h4
      exact (h6.mul h5).differentiableWithinAt
    have hgr : ∃ c < π / (θ - -θ), ∃ B, Φ =O[comap (_root_.abs ∘ re) atTop ⊓ 𝓟 (im ⁻¹' Ioo (-θ) θ)]
        fun z ↦ Real.exp (B * Real.exp (c * |z.re|)) := by
      refine ⟨1, by rw [lt_div_iff₀ (by linarith)]; linarith, τ + N, IsBigO.of_bound K ?_⟩
      filter_upwards [mem_inf_of_right (mem_principal_self _)] with ζ hζ
      rw [Real.norm_of_nonneg (Real.exp_pos _).le]
      refine (hΦb hζ.1.le hζ.2.le).trans (mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) hK0)
      have h1 : Real.exp ζ.re ≤ Real.exp (1 * |ζ.re|) := by
        rw [one_mul]; exact Real.exp_le_exp.2 (le_abs_self _)
      have h2 : (τ + N) * Real.cos ζ.im - δ * |Real.sin ζ.im| ≤ τ + N := by
        have h3 := mul_le_mul_of_nonneg_left (Real.cos_le_one ζ.im) (by positivity : 0 ≤ τ + N)
        have h4 := mul_nonneg hδ0.le (abs_nonneg (Real.sin ζ.im))
        linarith
      calc _ ≤ Real.exp ζ.re * (τ + N) := by gcongr
        _ ≤ Real.exp (1 * |ζ.re|) * (τ + N) := by gcongr
        _ = _ := mul_comm _ _
    have hsin : 0 < Real.sin θ := Real.sin_pos_of_pos_of_lt_pi hθ0 (by linarith)
    have hbd : ∀ ζ : ℂ, (ζ.im = -θ ∨ ζ.im = θ) → ‖Φ ζ‖ ≤ K := by
      intro ζ hζ
      have h1 : -θ ≤ ζ.im ∧ ζ.im ≤ θ := by rcases hζ with h | h <;> rw [h] <;> constructor <;> linarith
      refine (hΦb h1.1 h1.2).trans ?_
      have h2 : (τ + N) * Real.cos ζ.im - δ * |Real.sin ζ.im| = 0 := by
        rcases hζ with h | h <;> rw [h]
        · rw [Real.cos_neg, Real.sin_neg, abs_neg, abs_of_pos hsin]; linarith
        · rw [abs_of_pos hsin]; linarith
      rw [h2, mul_zero, Real.exp_zero, mul_one]
    have hfin := PhragmenLindelof.horizontal_strip (z := (Real.log r : ℂ)) hd hgr (fun ζ hζ => hbd ζ (Or.inl hζ))
      (fun ζ hζ => hbd ζ (Or.inr hζ)) (by simp; linarith) (by simp; linarith)
    have hexp : Complex.exp (Real.log r : ℂ) = r := by
      rw [← Complex.ofReal_exp, Real.exp_log hr]
    rw [hΦ] at hfin
    simp only [hexp, norm_mul, Complex.norm_exp] at hfin
    rwa [show ((N : ℂ) * (r : ℂ)).re = N * r by simp] at hfin
  by_contra hne
  have hpos : 0 < ‖quot f (1 / 2 + r)‖ := norm_pos_iff.2 hne
  have ht : Tendsto (fun N : ℝ => ‖quot f (1 / 2 + r)‖ * Real.exp (N * r)) atTop atTop :=
    (Real.tendsto_exp_atTop.comp (tendsto_id.atTop_mul_const hr)).const_mul_atTop hpos
  obtain ⟨N, hN1, hN2⟩ := ((ht.eventually_gt_atTop K).and (eventually_gt_atTop 0)).exists
  exact absurd (key N hN2) (not_le.2 hN1)

theorem eq_zero_of_data (h : Data f C τ c) {z : ℂ} (hz : 0 ≤ z.re) : f z = 0 := by
  have hreal : ∀ x : ℝ, 1 / 2 < x → f x = 0 := by
    intro x hx
    have h1 := quot_eq_zero h (r := x - 1 / 2) (by linarith)
    rw [show (1 / 2 + ((x - 1 / 2 : ℝ) : ℂ)) = x by push_cast; ring] at h1
    by_cases h0 : Complex.sin (π * x) = 0
    · obtain ⟨n, hn⟩ := Complex.sin_eq_zero_iff.1 h0
      have h2 : (x : ℂ) = n := by
        refine mul_left_cancel₀ (a := (π : ℂ)) (by exact_mod_cast Real.pi_ne_zero) ?_
        rw [hn, mul_comm]
      have h3 : x = n := by exact_mod_cast h2
      have h4 : (0 : ℝ) < n := by linarith
      have h5 : 0 < n := by exact_mod_cast h4
      obtain ⟨m, rfl⟩ := Int.eq_ofNat_of_zero_le h5.le
      rw [h2]
      have := h.zero m (by omega)
      exact_mod_cast this
    · rw [← quot_mul (f := f) h0, h1, zero_mul]
  have hopen : IsOpen {z : ℂ | 0 < z.re} := isOpen_lt continuous_const continuous_re
  have hconn : IsPreconnected {z : ℂ | 0 < z.re} := (convex_halfSpace_re_gt 0).isPreconnected
  have hEq : EqOn f 0 {z : ℂ | 0 < z.re} := by
    refine (h.diff.differentiableOn.analyticOnNhd hopen).eqOn_zero_of_preconnected_of_frequently_eq_zero hconn
      (z₀ := 1) (by simp) ?_
    have h1 : Tendsto (fun x : ℝ => (x : ℂ)) (𝓝[>] 1) (𝓝[≠] 1) := by
      refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
      · have := (Complex.continuous_ofReal.tendsto 1).mono_left (nhdsWithin_le_nhds (s := Ioi 1))
        simpa using this
      · filter_upwards [self_mem_nhdsWithin] with x hx
        have hx : 1 < x := hx
        have : (x : ℂ) ≠ 1 := by exact_mod_cast hx.ne'
        exact this
    refine h1.frequently (Eventually.frequently ?_)
    filter_upwards [self_mem_nhdsWithin] with x hx
    have hx : 1 < x := hx
    exact hreal x (by linarith)
  have hcl : closure {z : ℂ | 0 < z.re} = {z : ℂ | 0 ≤ z.re} := Complex.closure_setOf_lt_re 0
  exact (hEq.of_subset_closure h.diff.continuousOn continuousOn_const subset_closure subset_rfl) (by rw [hcl]; exact hz)

/-- Q5042898, **Carlson's theorem**: let `f` be continuous on the closed right half-plane and holomorphic in its
interior. Suppose that `f` is of exponential type there, `|f(z)| ≤ C e^{τ |z|}`, and that `|f(iy)| ≤ C e^{c |y|}` on
the imaginary axis with some `c < π`. If `f` vanishes at the positive integers, then `f = 0` on the closed right
half-plane. -/
theorem carlson {f : ℂ → ℂ} {C τ c : ℝ} (hf : DiffContOnCl ℂ f {z | 0 < z.re})
    (h1 : ∀ z : ℂ, 0 ≤ z.re → ‖f z‖ ≤ C * Real.exp (τ * ‖z‖)) (hc : c < π)
    (h2 : ∀ y : ℝ, ‖f (y * I)‖ ≤ C * Real.exp (c * |y|)) (h3 : ∀ n : ℕ, 1 ≤ n → f n = 0) :
    ∀ z : ℂ, 0 ≤ z.re → f z = 0 := by
  have hC : 0 ≤ C := by
    have := (norm_nonneg _).trans (h2 0)
    simpa using this
  have h : Data f C (max τ 0) (max c 0) := by
    refine ⟨hf, le_max_right _ _, le_max_right _ _, max_lt hc Real.pi_pos, fun z hz => (h1 z hz).trans ?_,
      fun y => (h2 y).trans ?_, h3⟩
    · gcongr; exact le_max_left _ _
    · gcongr; exact le_max_left _ _
  exact fun z hz => eq_zero_of_data h hz

/-- **Carlson's theorem** for entire functions: an entire function of exponential type, of type less than `π` on
the imaginary axis, which vanishes at the natural numbers is identically zero. -/
theorem carlson_entire {f : ℂ → ℂ} {C τ c : ℝ} (hf : Differentiable ℂ f)
    (h1 : ∀ z : ℂ, ‖f z‖ ≤ C * Real.exp (τ * ‖z‖)) (hc : c < π)
    (h2 : ∀ y : ℝ, ‖f (y * I)‖ ≤ C * Real.exp (c * |y|)) (h3 : ∀ n : ℕ, f n = 0) : f = 0 := by
  have h := carlson hf.diffContOnCl (fun z _ => h1 z) hc h2 fun n _ => h3 n
  have hopen : IsOpen {z : ℂ | 0 < z.re} := isOpen_lt continuous_const continuous_re
  have h4 : f =ᶠ[𝓝 1] 0 := by
    filter_upwards [hopen.mem_nhds (show (1 : ℂ) ∈ {z : ℂ | 0 < z.re} by simp)] with z hz
    exact h z (le_of_lt hz)
  exact AnalyticOnNhd.eq_of_eventuallyEq (fun z _ => hf.analyticAt z) (fun z _ => analyticAt_const) h4

end Thousand.Carlson
