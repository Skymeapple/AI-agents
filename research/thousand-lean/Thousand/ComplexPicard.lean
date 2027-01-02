import Undergrad.ComplexLaurent
import Mathlib.Tactic

/-!
# The theorems of Picard

The proof follows Landau and König: a function which omits `0` and `1` has the form
`exp (2 π i cos (π h))`, and the image of `h` contains no disc of radius `1`. A theorem of Bloch type bounds
`h'`, which gives the little theorem at once and the great theorem through a bound of Schottky type.
-/

open Set Filter Topology Metric

namespace Thousand.Picard

/-! ### A theorem of Bloch type -/

theorem bloch_closed {h : ℂ → ℂ} {c : ℂ} {r ρ : ℝ} (hr : 0 < r) (hρ : 0 < ρ)
    (hh : ∀ z ∈ closedBall c r, AnalyticAt ℂ h z) (hno : ∀ w, ¬ ball w ρ ⊆ h '' closedBall c r) :
    ‖deriv h c‖ * r ≤ 48 * ρ := by
  by_contra! hcon
  have hcont : ContinuousOn (fun z => ‖deriv h z‖ * (r - dist z c)) (closedBall c r) := fun z hz =>
    ((hh z hz).deriv.continuousAt.norm.mul (by fun_prop)).continuousWithinAt
  obtain ⟨a, ha, hmax⟩ := (isCompact_closedBall c r).exists_isMaxOn ⟨c, mem_closedBall_self hr.le⟩ hcont
  have hMa : 48 * ρ < ‖deriv h a‖ * (r - dist a c) := by
    have h1 := hmax (mem_closedBall_self hr.le)
    simp only [dist_self, sub_zero, mem_ofPred_eq] at h1
    exact hcon.trans_le h1
  set A := ‖deriv h a‖ with hA
  have hs0 : 0 < r - dist a c := by
    by_contra h0
    have := mul_nonpos_of_nonneg_of_nonpos (norm_nonneg (deriv h a)) (not_lt.1 h0)
    linarith
  have hA0 : 0 < A := by
    by_contra h0
    have := mul_nonpos_of_nonpos_of_nonneg (not_lt.1 h0) hs0.le
    linarith
  set s := (r - dist a c) / 2 with hs
  have hspos : 0 < s := by linarith
  have hsub : ∀ z ∈ ball a s, z ∈ closedBall c r ∧ s ≤ r - dist z c := by
    intro z hz
    have h1 := dist_triangle z a c
    have h2 : dist z a < s := hz
    exact ⟨mem_closedBall.2 (by linarith), by linarith⟩
  have hbound : ∀ z ∈ ball a s, ‖deriv h z‖ ≤ 2 * A := by
    intro z hz
    obtain ⟨h1, h2⟩ := hsub z hz
    have h3 : ‖deriv h z‖ * (r - dist z c) ≤ A * (r - dist a c) := hmax h1
    have h4 : ‖deriv h z‖ * s ≤ A * (2 * s) := by
      calc _ ≤ ‖deriv h z‖ * (r - dist z c) := by gcongr
        _ ≤ _ := by rw [hs]; linarith
    by_contra h5
    rw [not_le] at h5
    have := mul_lt_mul_of_pos_right h5 hspos
    linarith
  have hder : ∀ z ∈ ball a s, ‖deriv h z - deriv h a‖ ≤ 3 * A / s * ‖z - a‖ := by
    intro z hz
    have h1 := Complex.dist_le_div_mul_dist_of_mapsTo_ball (f := deriv h) (c := a) (R₁ := s)
      (R₂ := 3 * A) (fun z hz => (hh z (hsub z hz).1).deriv.differentiableAt.differentiableWithinAt)
      (fun z hz => by
        rw [mem_closedBall, dist_eq_norm]
        exact (norm_sub_le _ _).trans (by linarith [hbound z hz])) hz
    rwa [dist_eq_norm, dist_eq_norm] at h1
  set t := s / 6 with ht
  have ht0 : 0 < t := by positivity
  have htsub : closedBall a t ⊆ ball a s := closedBall_subset_ball (by rw [ht]; linarith)
  have hsph : ∀ z ∈ sphere a t, A * t / 2 ≤ ‖h z - h a‖ := by
    intro z hz
    have hz' : ‖z - a‖ = t := by rwa [mem_sphere, dist_eq_norm] at hz
    have h1 := (convex_closedBall a t).norm_image_sub_le_of_norm_hasDerivWithin_le
      (f := fun z => h z - deriv h a * z) (f' := fun z => deriv h z - deriv h a) (C := 3 * A / s * t)
      (fun w hw => by
        have h2 := (hh w (hsub w (htsub hw)).1).differentiableAt.hasDerivAt
        have h3 := h2.sub ((hasDerivAt_id w).const_mul (deriv h a))
        simp only [mul_one] at h3
        exact h3.hasDerivWithinAt)
      (fun w hw => (hder w (htsub hw)).trans (by
        have : ‖w - a‖ ≤ t := by simpa [dist_eq_norm] using hw
        gcongr))
      (mem_closedBall_self ht0.le) (sphere_subset_closedBall hz)
    have h2 : 3 * A / s * t * ‖z - a‖ = A * t / 2 := by rw [hz', ht]; field_simp; ring
    rw [h2] at h1
    have h3 : ‖deriv h a * (z - a)‖ = A * t := by rw [norm_mul, hz']
    have h4 : deriv h a * (z - a) = (h z - h a) - ((h z - deriv h a * z) - (h a - deriv h a * a)) := by
      ring
    have h5 := norm_sub_le (h z - h a) ((h z - deriv h a * z) - (h a - deriv h a * a))
    rw [← h4, h3] at h5
    linarith
  have hd : DiffContOnCl ℂ h (ball a t) :=
    DifferentiableOn.diffContOnCl_ball (U := closedBall a t) (fun z hz =>
      (hh z (hsub z (htsub hz)).1).differentiableAt.differentiableWithinAt) subset_rfl
  have hne : ∃ᶠ z in 𝓝 a, h z ≠ h a := by
    have h1 : ∀ᶠ z in 𝓝[≠] a, h z ≠ h a :=
      (hh a ha).differentiableAt.hasDerivAt.eventually_ne (norm_pos_iff.1 hA0)
    exact h1.frequently.filter_mono nhdsWithin_le_nhds
  have himg := hd.ball_subset_image_closedBall ht0 hsph hne
  refine hno (h a) (((ball_subset_ball ?_).trans himg).trans
    (image_mono fun z hz => (hsub z (htsub hz)).1))
  have : A * t / 2 / 2 = A * (r - dist a c) / 48 := by rw [ht, hs]; ring
  rw [this]; linarith

/-- If `h` is holomorphic on the disc `|z - c| < R` and its image contains no disc of radius `ρ`, then
`|h'(c)| R ≤ 48 ρ`. -/
theorem bloch {h : ℂ → ℂ} {c : ℂ} {R ρ : ℝ} (hρ : 0 < ρ) (hh : DifferentiableOn ℂ h (ball c R))
    (hno : ∀ w, ¬ ball w ρ ⊆ h '' ball c R) : ‖deriv h c‖ * R ≤ 48 * ρ := by
  rcases le_or_gt R 0 with hR | hR
  · exact (mul_nonpos_of_nonneg_of_nonpos (norm_nonneg _) hR).trans (by positivity)
  have key : ∀ r ∈ Ioo 0 R, ‖deriv h c‖ * r ≤ 48 * ρ := fun r hr =>
    bloch_closed hr.1 hρ
      (fun z hz => hh.analyticAt (isOpen_ball.mem_nhds (closedBall_subset_ball hr.2 hz)))
      fun w hw => hno w (hw.trans (image_mono (closedBall_subset_ball hr.2)))
  have h1 : Tendsto (fun r => ‖deriv h c‖ * r) (𝓝[<] R) (𝓝 (‖deriv h c‖ * R)) :=
    ((continuous_const.mul continuous_id).tendsto R).mono_left nhdsWithin_le_nhds
  refine le_of_tendsto h1 ?_
  filter_upwards [Ioo_mem_nhdsLT hR] with r hr using key r hr

/-! ### Functions omitting `0` and `1` -/

/-- Every holomorphic function on `U` has a primitive; true for discs and for the plane. -/
def HasPrimitives (U : Set ℂ) : Prop :=
  ∀ g : ℂ → ℂ, DifferentiableOn ℂ g U → ∃ G : ℂ → ℂ, ∀ z ∈ U, HasDerivAt G (g z) z

theorem exists_log {U : Set ℂ} (hU : IsOpen U) (hUc : IsPreconnected U) (hP : HasPrimitives U)
    {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f U) (h0 : ∀ z ∈ U, f z ≠ 0) {c L : ℂ} (hc : c ∈ U)
    (hL : Complex.exp L = f c) :
    ∃ g : ℂ → ℂ, DifferentiableOn ℂ g U ∧ g c = L ∧ ∀ z ∈ U, f z = Complex.exp (g z) := by
  obtain ⟨G, hG⟩ := hP (fun z => deriv f z / f z) ((hf.deriv hU).div hf h0)
  have hg (z : ℂ) (hz : z ∈ U) : HasDerivAt (fun z => G z - G c + L) (deriv f z / f z) z :=
    ((hG z hz).sub_const _).add_const _
  refine ⟨fun z => G z - G c + L, fun z hz => (hg z hz).differentiableAt.differentiableWithinAt,
    by ring, fun z hz => ?_⟩
  have hk (z : ℂ) (hz : z ∈ U) : HasDerivAt (fun z => f z * Complex.exp (-(G z - G c + L))) 0 z := by
    refine ((hf.differentiableAt (hU.mem_nhds hz)).hasDerivAt.mul (hg z hz).neg.cexp).congr_deriv ?_
    have := h0 z hz
    field_simp; ring
  have h1 := hU.is_const_of_deriv_eq_zero hUc
    (fun z hz => (hk z hz).differentiableAt.differentiableWithinAt) (fun z hz => (hk z hz).deriv) hz hc
  simp only [sub_self, zero_add] at h1
  rw [Complex.exp_neg L, hL, mul_inv_cancel₀ (h0 c hc), Complex.exp_neg,
    mul_inv_eq_one₀ (Complex.exp_ne_zero _)] at h1
  exact h1

/-- A holomorphic function omitting `0` and `1` has the form `exp (2 π i cos (π h))`, with control of `h` at
one point. -/
theorem exists_lift {U : Set ℂ} (hU : IsOpen U) (hUc : IsPreconnected U) (hP : HasPrimitives U)
    {f : ℂ → ℂ} (hf : DifferentiableOn ℂ f U) (h0 : ∀ z ∈ U, f z ≠ 0) (h1 : ∀ z ∈ U, f z ≠ 1) {c : ℂ}
    (hc : c ∈ U) : ∃ h : ℂ → ℂ, DifferentiableOn ℂ h U ∧
      (∀ z ∈ U, f z = Complex.exp (2 * Real.pi * Complex.I * Complex.cos (Real.pi * h z))) ∧
      |(h c).re| ≤ 1 ∧ 2 * Real.pi * Complex.I * Complex.cos (Real.pi * h c) = Complex.log (f c) := by
  have hpi : (Real.pi : ℂ) ≠ 0 := Complex.ofReal_ne_zero.2 Real.pi_ne_zero
  have h2pi : 2 * Real.pi * Complex.I ≠ 0 := Complex.two_pi_I_ne_zero
  obtain ⟨g, hg, hgc, hfg⟩ := exists_log hU hUc hP hf h0 hc (Complex.exp_log (h0 c hc))
  set A : ℂ → ℂ := fun z => g z / (2 * Real.pi * Complex.I) with hA
  have hAd : DifferentiableOn ℂ A U := hg.div_const _
  have hAg (z : ℂ) : 2 * Real.pi * Complex.I * A z = g z := by rw [hA]; field_simp
  have hAn (z : ℂ) (hz : z ∈ U) (n : ℤ) : A z ≠ n := fun h => by
    refine h1 z hz ?_
    rw [hfg z hz, ← hAg, h, mul_comm]
    exact Complex.exp_int_mul_two_pi_mul_I n
  have hq0 : ∀ z ∈ U, A z ^ 2 - 1 ≠ 0 := by
    intro z hz h
    rcases sq_eq_one_iff.1 (sub_eq_zero.1 h) with h | h
    · exact hAn z hz 1 (by simpa using h)
    · exact hAn z hz (-1) (by simpa using h)
  obtain ⟨l, hl, -, hql⟩ := exists_log hU hUc hP ((hAd.pow 2).sub_const 1) hq0 hc
    (Complex.exp_log (hq0 c hc))
  set B : ℂ → ℂ := fun z => Complex.exp (l z / 2)
  have hBd : DifferentiableOn ℂ B U := (hl.div_const 2).cexp
  have hB2 : ∀ z ∈ U, (A z + B z) * (A z - B z) = 1 := by
    intro z hz
    have h2 : B z * B z = A z ^ 2 - 1 := by
      rw [← Complex.exp_add, add_halves]; exact (hql z hz).symm
    linear_combination -h2
  have hs0 : ∀ z ∈ U, A z + B z ≠ 0 := fun z hz => left_ne_zero_of_mul_eq_one (hB2 z hz)
  obtain ⟨k, hk, hkc, hke⟩ := exists_log hU hUc hP (hAd.add hBd) hs0 hc (Complex.exp_log (hs0 c hc))
  have hcos : ∀ z ∈ U, Complex.cos (Real.pi * (k z / (Real.pi * Complex.I))) = A z := by
    intro z hz
    have e : Real.pi * (k z / (Real.pi * Complex.I)) * Complex.I = k z := by
      have := Complex.I_ne_zero
      field_simp
    have e2 : Complex.exp (-k z) = A z - B z := by
      rw [Complex.exp_neg, ← hke z hz]
      exact inv_eq_of_mul_eq_one_right (hB2 z hz)
    rw [Complex.cos, neg_mul, e, e2, ← hke z hz]
    simp only [Pi.add_apply]; ring
  refine ⟨fun z => k z / (Real.pi * Complex.I), hk.div_const _, fun z hz => ?_, ?_, ?_⟩
  · rw [hcos z hz, hAg, hfg z hz]
  · have e : k c / (Real.pi * Complex.I) = ((Real.pi⁻¹ : ℝ) : ℂ) * (-Complex.I * k c) := by
      have := Complex.I_ne_zero
      push_cast; field_simp; rw [Complex.I_sq]; ring
    have e3 : (k c / (Real.pi * Complex.I)).re = Real.pi⁻¹ * (k c).im := by
      rw [e, Complex.re_ofReal_mul]; simp
    show |(k c / (Real.pi * Complex.I)).re| ≤ 1
    rw [e3, hkc, abs_mul, abs_of_pos (inv_pos.2 Real.pi_pos), inv_mul_le_iff₀ Real.pi_pos, mul_one]
    rw [Complex.log_im]; exact Complex.abs_arg_le_pi _
  · rw [hcos c hc, hAg, hgc]

/-- Each disc of radius `1` contains a point `v` at which `cos (π v)` is an integer. -/
theorem exists_cos_int (w : ℂ) : ∃ v ∈ ball w 1, ∃ n : ℤ, Complex.cos (Real.pi * v) = n := by
  set m := round w.re
  set Y := |w.im| with hY
  have hY0 : 0 ≤ Y := abs_nonneg _
  have hcosh2 : 2 ≤ Real.cosh (Real.pi * (3 / 5)) := by
    have h1 : 9 / 5 ≤ Real.pi * (3 / 5) := by linarith [Real.pi_gt_three]
    have h2 := Real.self_le_sinh_iff.2 (show 0 ≤ Real.pi * (3 / 5) by positivity)
    have h3 := Real.cosh_sq (Real.pi * (3 / 5))
    have h4 := Real.cosh_pos (Real.pi * (3 / 5))
    nlinarith
  have hgrow : Real.cosh (Real.pi * Y) + 1 ≤ Real.cosh (Real.pi * (Y + 3 / 5)) := by
    rw [mul_add, Real.cosh_add]
    have h1 := Real.one_le_cosh (Real.pi * Y)
    have h2 : 0 ≤ Real.sinh (Real.pi * Y) * Real.sinh (Real.pi * (3 / 5)) :=
      mul_nonneg (Real.sinh_nonneg_iff.2 (by positivity)) (Real.sinh_nonneg_iff.2 (by positivity))
    nlinarith
  obtain ⟨y, ⟨hy1, hy2⟩, hy⟩ := intermediate_value_Icc (show Y ≤ Y + 3 / 5 by linarith)
    (f := fun y => Real.cosh (Real.pi * y)) (by fun_prop)
    (show (⌈Real.cosh (Real.pi * Y)⌉ : ℝ) ∈ Icc _ _ from
      ⟨Int.le_ceil _, (Int.ceil_lt_add_one _).le.trans hgrow⟩)
  -- choose the sign of the imaginary part
  obtain ⟨y', hy', hdist⟩ : ∃ y' : ℝ, |y'| = y ∧ |y' - w.im| ≤ 3 / 5 := by
    have hy0 : 0 ≤ y := hY0.trans hy1
    rcases le_total 0 w.im with h | h
    · rw [abs_of_nonneg h] at hY
      exact ⟨y, abs_of_nonneg hy0, abs_le.2 ⟨by linarith, by linarith⟩⟩
    · rw [abs_of_nonpos h] at hY
      exact ⟨-y, by rw [abs_neg, abs_of_nonneg hy0], abs_le.2 ⟨by linarith, by linarith⟩⟩
  refine ⟨⟨m, y'⟩, ?_, (-1) ^ m.natAbs * ⌈Real.cosh (Real.pi * Y)⌉, ?_⟩
  · rw [mem_ball, Complex.dist_eq_re_im, Real.sqrt_lt' one_pos]
    have h1 : |(m : ℝ) - w.re| ≤ 1 / 2 := by rw [abs_sub_comm]; exact abs_sub_round _
    have h2 := sq_le_sq' (abs_le.1 h1).1 (abs_le.1 h1).2
    have h3 := sq_le_sq' (abs_le.1 hdist).1 (abs_le.1 hdist).2
    show ((m : ℝ) - w.re) ^ 2 + (y' - w.im) ^ 2 < 1 ^ 2
    linarith
  · have e : (Real.pi : ℂ) * (⟨m, y'⟩ : ℂ) = ((m * Real.pi : ℝ) : ℂ) + ((Real.pi * y' : ℝ) : ℂ) * Complex.I := by
      apply Complex.ext <;> simp; ring
    have h1 : Real.cosh (Real.pi * y') = ⌈Real.cosh (Real.pi * Y)⌉ := by
      rw [← hy, ← Real.cosh_abs, abs_mul, abs_of_pos Real.pi_pos, hy']
    rw [e, Complex.cos_add_mul_I, ← Complex.ofReal_cos, ← Complex.ofReal_sin, ← Complex.ofReal_cosh,
      Real.sin_int_mul_pi, Real.cos_int_mul_pi, h1]
    have h2 : (-1 : ℝ) ^ m = (-1) ^ m.natAbs := by
      rcases Int.natAbs_eq m with h | h
      · conv_lhs => rw [h]
        exact zpow_natCast _ _
      · conv_lhs => rw [h]
        rw [zpow_neg, zpow_natCast, ← inv_pow]; norm_num
    rw [h2]; push_cast; ring

theorem no_ball {U : Set ℂ} {f h : ℂ → ℂ} (h1 : ∀ z ∈ U, f z ≠ 1)
    (hfh : ∀ z ∈ U, f z = Complex.exp (2 * Real.pi * Complex.I * Complex.cos (Real.pi * h z))) (w : ℂ) :
    ¬ ball w 1 ⊆ h '' U := by
  intro hsub
  obtain ⟨v, hv, n, hn⟩ := exists_cos_int w
  obtain ⟨z, hz, rfl⟩ := hsub hv
  refine h1 z hz ?_
  rw [hfh z hz, hn, mul_comm]
  exact Complex.exp_int_mul_two_pi_mul_I n

/-! ### The little theorem -/

theorem hasPrimitives_univ : HasPrimitives univ := fun _ hg =>
  (differentiableOn_univ.1 hg).isExactOn_univ

theorem hasPrimitives_ball (c : ℂ) (r : ℝ) : HasPrimitives (ball c r) := fun _ hg => hg.isExactOn_ball

/-- An entire function omitting `0` and `1` is constant. -/
theorem const_of_omits {f : ℂ → ℂ} (hf : Differentiable ℂ f) (h0 : ∀ z, f z ≠ 0) (h1 : ∀ z, f z ≠ 1)
    (z w : ℂ) : f z = f w := by
  obtain ⟨h, hh, hfh, -⟩ := exists_lift isOpen_univ isPreconnected_univ hasPrimitives_univ hf.differentiableOn
    (fun z _ => h0 z) (fun z _ => h1 z) (mem_univ 0)
  have hd (c : ℂ) : deriv h c = 0 := by
    by_contra hne
    have hpos := norm_pos_iff.2 hne
    have h2 := bloch (R := 49 / ‖deriv h c‖) one_pos (hh.mono (subset_univ (ball c _)))
      fun w hw => no_ball (U := univ) (fun z _ => h1 z) hfh w (hw.trans (image_mono (subset_univ _)))
    rw [mul_div_cancel₀ _ hpos.ne'] at h2
    norm_num at h2
  rw [hfh z (mem_univ z), hfh w (mem_univ w),
    is_const_of_deriv_eq_zero (differentiableOn_univ.1 hh) hd z w]

/-- Q1668861, **Picard's little theorem**: a non-constant entire function takes every complex value, with at
most one exception. -/
theorem little_picard {f : ℂ → ℂ} (hf : Differentiable ℂ f) (hne : ¬ ∃ c, ∀ z, f z = c) :
    ∃ w₀, ∀ w ≠ w₀, w ∈ range f := by
  by_contra! hcon
  obtain ⟨a, -, ha⟩ := hcon 0
  obtain ⟨b, hba, hb⟩ := hcon a
  have hba' : b - a ≠ 0 := sub_ne_zero.2 hba
  have h1 := const_of_omits (f := fun z => (f z - a) / (b - a)) (by fun_prop)
    (fun z h => ha ⟨z, by simpa [sub_eq_zero, hba'] using h⟩)
    (fun z h => hb ⟨z, by rw [div_eq_one_iff_eq hba'] at h; linear_combination h⟩)
  refine hne ⟨f 0, fun z => ?_⟩
  have := h1 z 0
  rw [div_left_inj' hba'] at this
  linear_combination this

/-! ### A bound of Schottky type -/

theorem abs_im_le_norm_cos (w : ℂ) : |w.im| ≤ ‖Complex.cos (Real.pi * w)‖ := by
  have e : (Real.pi : ℂ) * w = ((Real.pi * w.re : ℝ) : ℂ) + ((Real.pi * w.im : ℝ) : ℂ) * Complex.I := by
    apply Complex.ext <;> simp
  set x := Real.pi * w.re
  set y := Real.pi * w.im with hy
  have h1 : Real.sinh y ^ 2 ≤ ‖Complex.cos (Real.pi * w)‖ ^ 2 := by
    rw [e, Complex.cos_add_mul_I, ← Complex.normSq_eq_norm_sq, ← Complex.ofReal_cos, ← Complex.ofReal_sin,
      ← Complex.ofReal_cosh, ← Complex.ofReal_sinh, Complex.normSq_apply]
    simp only [Complex.sub_re, Complex.sub_im, Complex.mul_re, Complex.mul_im, Complex.ofReal_re,
      Complex.ofReal_im, Complex.I_re, Complex.I_im]
    have h2 := Real.cosh_sq y
    have h3 := Real.sin_sq_add_cos_sq x
    nlinarith [sq_nonneg (Real.cos x), sq_nonneg (Real.cos x * Real.cosh y)]
  have h2 : |Real.sinh y| ≤ ‖Complex.cos (Real.pi * w)‖ := abs_le_of_sq_le_sq h1 (norm_nonneg _)
  have h3 : |y| ≤ |Real.sinh y| := by
    rw [Real.abs_sinh]; exact Real.self_le_sinh_iff.2 (abs_nonneg y)
  have h4 : |w.im| ≤ |y| := by
    rw [hy, abs_mul, abs_of_pos Real.pi_pos]
    nlinarith [Real.pi_gt_three, abs_nonneg w.im]
  linarith

/-- For functions on a disc of radius `8` which omit `0` and `1`, a bound for `log f` at the centre implies
a bound for `f` on the disc of radius `4`. -/
theorem schottky (B : ℝ) : ∃ M : ℝ, ∀ (f : ℂ → ℂ) (c : ℂ), DifferentiableOn ℂ f (ball c 8) →
    (∀ z ∈ ball c 8, f z ≠ 0) → (∀ z ∈ ball c 8, f z ≠ 1) → ‖Complex.log (f c)‖ ≤ B →
    ∀ z ∈ closedBall c 4, ‖f z‖ ≤ M := by
  refine ⟨Real.exp (2 * Real.pi * Real.exp (Real.pi * (1 + B + 48))), fun f c hf h0 h1 hB z hz => ?_⟩
  have hc : c ∈ ball c (8 : ℝ) := mem_ball_self (by norm_num)
  obtain ⟨h, hh, hfh, hre, hlog⟩ := exists_lift isOpen_ball (convex_ball c 8).isPreconnected
    (hasPrimitives_ball c 8) hf h0 h1 hc
  have hder : ∀ w ∈ closedBall c 4, ‖deriv h w‖ ≤ 12 := by
    intro w hw
    have hsub : ball w 4 ⊆ ball c 8 := ball_subset_ball' (by
      have := mem_closedBall.1 hw; linarith)
    have := bloch one_pos (hh.mono hsub) fun v hv => no_ball h1 hfh v (hv.trans (image_mono hsub))
    linarith
  have hsub : closedBall c (4 : ℝ) ⊆ ball c 8 := closedBall_subset_ball (by norm_num)
  have h2 : ‖h z - h c‖ ≤ 48 := by
    have h3 := (convex_closedBall c (4 : ℝ)).norm_image_sub_le_of_norm_deriv_le
      (fun w hw => hh.differentiableAt (isOpen_ball.mem_nhds (hsub hw))) hder
      (mem_closedBall_self (by norm_num)) hz
    have h4 : ‖z - c‖ ≤ 4 := by simpa [dist_eq_norm] using hz
    linarith
  have hnorm (v : ℂ) : ‖2 * Real.pi * Complex.I * v‖ = 2 * Real.pi * ‖v‖ := by
    simp [abs_of_pos Real.pi_pos]
  have h3 : ‖Complex.cos (Real.pi * h c)‖ ≤ B := by
    rw [← hlog, hnorm] at hB
    nlinarith [Real.pi_gt_three, norm_nonneg (Complex.cos (Real.pi * h c))]
  have h4 : ‖h c‖ ≤ 1 + B :=
    (Complex.norm_le_abs_re_add_abs_im _).trans (add_le_add hre ((abs_im_le_norm_cos _).trans h3))
  have h5 : ‖h z‖ ≤ 1 + B + 48 := by
    have := norm_le_norm_add_norm_sub' (h z) (h c)
    linarith
  have h6 : ‖Complex.cos (Real.pi * h z)‖ ≤ Real.exp (Real.pi * (1 + B + 48)) := by
    have h7 : ‖(Real.pi : ℂ) * h z * Complex.I‖ ≤ Real.pi * (1 + B + 48) := by
      rw [norm_mul, norm_mul, Complex.norm_I, mul_one, Complex.norm_real, Real.norm_eq_abs,
        abs_of_pos Real.pi_pos]
      gcongr
    have h8 := (Complex.norm_exp_le_exp_norm (Real.pi * h z * Complex.I)).trans (Real.exp_le_exp.2 h7)
    have h9 : ‖Complex.exp (-(Real.pi * h z) * Complex.I)‖ ≤ Real.exp (Real.pi * (1 + B + 48)) := by
      refine (Complex.norm_exp_le_exp_norm _).trans (Real.exp_le_exp.2 ?_)
      rw [neg_mul, norm_neg]; exact h7
    rw [Complex.cos, norm_div, Complex.norm_ofNat, div_le_iff₀ two_pos]
    exact (norm_add_le _ _).trans (by linarith)
  rw [hfh z (hsub hz)]
  refine (Complex.norm_exp_le_exp_norm _).trans (Real.exp_le_exp.2 ?_)
  rw [hnorm]; gcongr

/-! ### The great theorem -/

open Undergrad.Singularity in
/-- A function omitting `0` and `1` near an isolated singularity does not have an essential singularity
there. -/
theorem bounded_or_not_essential {f : ℂ → ℂ} {z₀ : ℂ} (hess : IsEssential f z₀)
    (h0 : ∀ᶠ z in 𝓝[≠] z₀, f z ≠ 0) (h1 : ∀ᶠ z in 𝓝[≠] z₀, f z ≠ 1) : False := by
  have hiso : IsIsolatedSingularity f z₀ := hess.1
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff_ball.1
    (eventually_nhdsWithin_iff.1 (hiso.and (h0.and h1)))
  have hgood {z : ℂ} (hz : z ≠ z₀) (hz' : dist z z₀ < δ) :
      DifferentiableAt ℂ f z ∧ f z ≠ 0 ∧ f z ≠ 1 := hball z hz' hz
  -- values near `1/2` are taken arbitrarily close to `z₀`
  set B := ‖Complex.log (1 / 2)‖ + 1
  obtain ⟨M, hM⟩ := schottky B
  have hlogc : ContinuousAt Complex.log (1 / 2) :=
    continuousAt_clog (Or.inl (by norm_num))
  have hN : ∀ᶠ w in 𝓝 (1 / 2 : ℂ), ‖Complex.log w‖ < B :=
    hlogc.norm.eventually_lt_const (lt_add_one _)
  have hcirc : ∀ ε > 0, ∃ ρ, 0 < ρ ∧ ρ < ε ∧ ∀ z ∈ sphere z₀ ρ, ‖f z‖ ≤ M := by
    intro ε hε
    set ε' := min ε (δ * Real.exp (-8))
    have hε' : 0 < ε' := by positivity
    have hU : ball z₀ ε' \ {z₀} ∈ 𝓝[≠] z₀ := by
      rw [sdiff_eq, inter_comm]; exact inter_mem_nhdsWithin _ (ball_mem_nhds _ hε')
    obtain ⟨_, ⟨z₁, hz₁, rfl⟩, hw⟩ := ((isEssential_iff_dense_image hiso).1 hess _ hU).inter_nhds_nonempty hN
    have hz₁0 : z₁ - z₀ ≠ 0 := sub_ne_zero.2 hz₁.2
    have hz₁' : ‖z₁ - z₀‖ < ε' := by rw [← dist_eq_norm]; exact hz₁.1
    refine ⟨‖z₁ - z₀‖, norm_pos_iff.2 hz₁0, hz₁'.trans_le (min_le_left _ _), fun z hz => ?_⟩
    set c := Complex.log (z₁ - z₀)
    have hce : Complex.exp c = z₁ - z₀ := Complex.exp_log hz₁0
    have hmem : ∀ ζ ∈ ball c (8 : ℝ), z₀ + Complex.exp ζ ≠ z₀ ∧ dist (z₀ + Complex.exp ζ) z₀ < δ := by
      intro ζ hζ
      refine ⟨by simp, ?_⟩
      rw [dist_eq_norm, add_sub_cancel_left, Complex.norm_exp]
      have h2 : ζ.re - c.re < 8 := by
        have h3 := (Complex.abs_re_le_norm (ζ - c)).trans_lt (by rw [← dist_eq_norm]; exact hζ)
        rw [Complex.sub_re] at h3
        exact (le_abs_self _).trans_lt h3
      have h4 : Real.exp c.re < δ * Real.exp (-8) := by
        rw [← Complex.norm_exp, hce]; exact hz₁'.trans_le (min_le_right _ _)
      calc Real.exp ζ.re ≤ Real.exp (c.re + 8) := Real.exp_le_exp.2 (by linarith)
        _ = Real.exp c.re * Real.exp 8 := Real.exp_add _ _
        _ < δ * Real.exp (-8) * Real.exp 8 := by gcongr
        _ = δ := by rw [mul_assoc, ← Real.exp_add]; simp
    have h5 := hM (fun ζ => f (z₀ + Complex.exp ζ)) c
      (fun ζ hζ => by
        have h6 := (hgood (hmem ζ hζ).1 (hmem ζ hζ).2).1
        have h7 : DifferentiableAt ℂ (fun ζ => z₀ + Complex.exp ζ) ζ := by fun_prop
        exact (h6.comp ζ h7).differentiableWithinAt)
      (fun ζ hζ => (hgood (hmem ζ hζ).1 (hmem ζ hζ).2).2.1)
      (fun ζ hζ => (hgood (hmem ζ hζ).1 (hmem ζ hζ).2).2.2)
      (by simp only [hce, add_sub_cancel]; exact le_of_lt hw)
    -- write `z = z₀ + exp (c + i θ)` with `|θ| ≤ π`
    have hzn : ‖z - z₀‖ = ‖z₁ - z₀‖ := by rwa [mem_sphere, dist_eq_norm] at hz
    have hz0 : z - z₀ ≠ 0 := norm_pos_iff.1 (hzn ▸ norm_pos_iff.2 hz₁0)
    set θ := Complex.log ((z - z₀) / (z₁ - z₀))
    have hθe : Complex.exp (c + θ) = z - z₀ := by
      rw [Complex.exp_add, hce, Complex.exp_log (div_ne_zero hz0 hz₁0), mul_div_cancel₀ _ hz₁0]
    have hθ : ‖θ‖ ≤ 4 := by
      have h6 : θ.re = 0 := by
        rw [Complex.log_re, norm_div, hzn, div_self (norm_ne_zero_iff.2 hz₁0), Real.log_one]
      refine (Complex.norm_le_abs_re_add_abs_im _).trans ?_
      rw [h6, abs_zero, zero_add]
      rw [Complex.log_im]; exact (Complex.abs_arg_le_pi _).trans Real.pi_le_four
    have h8 := h5 (c + θ) (by rw [mem_closedBall, dist_eq_norm, add_sub_cancel_left]; exact hθ)
    simpa only [hθe, add_sub_cancel] using h8
  -- the maximum principle on annuli
  obtain ⟨ρ₀, hρ₀, hρ₀δ, hM₀⟩ := hcirc δ hδ
  refine hess.2.1 ((isRemovable_iff_bounded hiso).2 ⟨M, ?_⟩)
  rw [eventually_nhdsWithin_iff]
  filter_upwards [ball_mem_nhds z₀ hρ₀] with z hz hzne
  obtain ⟨ρ, hρ, hρz, hMρ⟩ := hcirc (dist z z₀) (dist_pos.2 hzne)
  set V := ball z₀ ρ₀ \ closedBall z₀ ρ with hV
  have hVo : IsOpen V := isOpen_ball.sdiff isClosed_closedBall
  have hcl : closure V ⊆ closedBall z₀ ρ₀ \ ball z₀ ρ := by
    refine closure_minimal (sdiff_subset_sdiff ball_subset_closedBall ball_subset_closedBall) ?_
    exact isClosed_closedBall.sdiff isOpen_ball
  refine Complex.norm_le_of_forall_mem_frontier_norm_le (U := V)
    (isBounded_ball.subset sdiff_subset) ?_ (fun w hw => ?_) (subset_closure ⟨hz, not_le.2 hρz⟩)
  · refine DifferentiableOn.diffContOnCl fun w hw => ?_
    obtain ⟨h2, h3⟩ := hcl hw
    refine (hgood ?_ ((mem_closedBall.1 h2).trans_lt hρ₀δ)).1.differentiableWithinAt
    rintro rfl
    exact h3 (mem_ball_self hρ)
  · rw [hVo.frontier_eq] at hw
    obtain ⟨h2, h3⟩ := hcl hw.1
    rcases (mem_closedBall.1 h2).lt_or_eq with h4 | h4
    · refine hMρ w (le_antisymm ?_ (not_lt.1 h3))
      by_contra h5
      exact hw.2 ⟨h4, h5⟩
    · exact hM₀ w h4

open Undergrad.Singularity in
/-- Q1668861, **Picard's great theorem**: if `z₀` is an essential singularity of `f` (`f` is holomorphic on a
punctured neighbourhood of `z₀`, and the singularity is neither removable nor a pole), then on every
punctured neighbourhood of `z₀` the function `f` takes every complex value, with at most one exception,
infinitely often. -/
theorem great_picard {f : ℂ → ℂ} {z₀ : ℂ} (hess : IsEssential f z₀) :
    ∃ w₀, ∀ w ≠ w₀, ∀ V ∈ 𝓝[≠] z₀, {z ∈ V | f z = w}.Infinite := by
  have hfreq : ∃ w₀, ∀ w ≠ w₀, ∃ᶠ z in 𝓝[≠] z₀, f z = w := by
    by_contra! hcon
    obtain ⟨a, -, ha⟩ := hcon 0
    obtain ⟨b, hba, hb⟩ := hcon a
    have hba' : b - a ≠ 0 := sub_ne_zero.2 hba
    have hiso : IsIsolatedSingularity f z₀ := hess.1
    set F : ℂ → ℂ := fun z => (f z - a) / (b - a) with hF
    have hisoF : IsIsolatedSingularity F z₀ := by
      filter_upwards [hiso] with z hz
      exact (hz.sub_const a).div_const _
    have hessF : IsEssential F z₀ := by
      rw [isEssential_iff_dense_image hisoF]
      intro U hU
      have h1 := (isEssential_iff_dense_image hiso).1 hess U hU
      have e : F '' U = (fun w => (w - a) / (b - a)) '' (f '' U) := by rw [image_image]
      rw [e]
      refine DenseRange.dense_image (Function.Surjective.denseRange fun w => ?_) (by fun_prop) h1
      exact ⟨w * (b - a) + a, by simp [hba']⟩
    refine bounded_or_not_essential hessF ?_ ?_
    · filter_upwards [ha] with z hz h
      exact hz (by simpa [F, sub_eq_zero, hba'] using h)
    · filter_upwards [hb] with z hz h
      rw [hF, div_eq_one_iff_eq hba'] at h
      exact hz (by linear_combination h)
  obtain ⟨w₀, hw₀⟩ := hfreq
  refine ⟨w₀, fun w hw V hV hfin => ?_⟩
  have h1 : {z ∈ V | f z = w}ᶜ ∪ {z₀} ∈ 𝓝 z₀ := by
    have h2 : ({z ∈ V | f z = w} \ {z₀})ᶜ ∈ 𝓝 z₀ :=
      (hfin.subset sdiff_subset).isClosed.isOpen_compl.mem_nhds (by simp)
    refine mem_of_superset h2 fun z hz => ?_
    by_cases h : z = z₀
    · exact Or.inr h
    · exact Or.inl fun h' => hz ⟨h', h⟩
  obtain ⟨z, hz, hzV, hz1, hz2⟩ := ((hw₀ w hw).and_eventually (inter_mem hV
    (inter_mem (mem_nhdsWithin_of_mem_nhds h1) self_mem_nhdsWithin))).exists
  exact hz1.elim (fun h => h ⟨hzV, hz⟩) hz2

end Thousand.Picard
