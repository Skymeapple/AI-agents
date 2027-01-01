import Mathlib

/-! # The damped and forced harmonic oscillator -/

namespace Discipline.Oscillator

open Real Filter Topology Set

/-- `x` solves `x'' + 2 γ x' + w₀² x = f(t)` on the whole line (`v` is the velocity). -/
def Solves (γ w₀ : ℝ) (f x : ℝ → ℝ) : Prop :=
  ∃ v : ℝ → ℝ, (∀ t, HasDerivAt x (v t) t) ∧
    ∀ t, HasDerivAt v (f t - 2 * γ * v t - w₀ ^ 2 * x t) t

/-- The homogeneous (unforced) equation. -/
abbrev Free (γ w₀ : ℝ) (x : ℝ → ℝ) : Prop := Solves γ w₀ (fun _ => 0) x

theorem const_of_deriv {f : ℝ → ℝ} (h : ∀ t, HasDerivAt f 0 t) (t : ℝ) : f t = f 0 :=
  is_const_of_deriv_eq_zero (fun t => (h t).differentiableAt) (fun t => (h t).deriv) t 0

/-- Difference with a particular solution. -/
theorem solves_iff_sub {γ w₀ : ℝ} {f p : ℝ → ℝ} (hp : Solves γ w₀ f p) (x : ℝ → ℝ) :
    Solves γ w₀ f x ↔ Free γ w₀ fun t => x t - p t := by
  obtain ⟨q, hq, hq'⟩ := hp
  constructor
  · rintro ⟨v, hv, hv'⟩
    exact ⟨fun t => v t - q t, fun t => (hv t).fun_sub (hq t), fun t =>
      ((hv' t).fun_sub (hq' t)).congr_deriv (by ring)⟩
  · rintro ⟨v, hv, hv'⟩
    refine ⟨fun t => v t + q t, fun t => ?_, fun t => ?_⟩
    · have := (hv t).fun_add (hq t)
      simpa using this
    · exact ((hv' t).fun_add (hq' t)).congr_deriv (by ring)

/-- All solutions of the homogeneous equation in terms of a pair `c`, `s` with `s' = c`, `c' = k s`,
`k = γ² - w₀²`, `c(0) = 1`, `s(0) = 0`. -/
theorem free_iff {γ w₀ k : ℝ} (hk : k = γ ^ 2 - w₀ ^ 2) {c s : ℝ → ℝ} (hc : ∀ t, HasDerivAt c (k * s t) t)
    (hs : ∀ t, HasDerivAt s (c t) t) (hc0 : c 0 = 1) (hs0 : s 0 = 0) (x : ℝ → ℝ) :
    Free γ w₀ x ↔ ∃ A B, ∀ t, x t = exp (-γ * t) * (A * c t + B * s t) := by
  have hpyth : ∀ t, c t ^ 2 - k * s t ^ 2 = 1 := fun t => by
    have := const_of_deriv (f := fun t => c t ^ 2 - k * s t ^ 2) (fun t =>
      (((hc t).fun_pow 2).fun_sub (((hs t).fun_pow 2).const_mul k)).congr_deriv (by push_cast; ring)) t
    simpa [hc0, hs0] using this
  have he : ∀ a t : ℝ, HasDerivAt (fun t => exp (a * t)) (a * exp (a * t)) t := fun a t =>
    (((hasDerivAt_id t).const_mul a).exp).congr_deriv (by simp only [id]; ring)
  constructor
  · rintro ⟨v, hv, hv'⟩
    -- `y = e^{γ t} x`, `w = y'`, `w' = k y`
    have hy : ∀ t, HasDerivAt (fun t => exp (γ * t) * x t) (exp (γ * t) * (v t + γ * x t)) t :=
      fun t => ((he γ t).fun_mul (hv t)).congr_deriv (by ring)
    have hw : ∀ t, HasDerivAt (fun t => exp (γ * t) * (v t + γ * x t)) (k * (exp (γ * t) * x t)) t :=
      fun t => ((he γ t).fun_mul ((hv' t).fun_add ((hv t).const_mul γ))).congr_deriv (by rw [hk]; ring)
    have h1 := const_of_deriv (f := fun t => exp (γ * t) * x t * c t - exp (γ * t) * (v t + γ * x t) * s t)
      fun t => (((hy t).fun_mul (hc t)).fun_sub ((hw t).fun_mul (hs t))).congr_deriv (by ring)
    have h2 := const_of_deriv (f := fun t => exp (γ * t) * (v t + γ * x t) * c t -
      k * (exp (γ * t) * x t * s t)) fun t =>
        (((hw t).fun_mul (hc t)).fun_sub (((hy t).fun_mul (hs t)).const_mul k)).congr_deriv (by ring)
    refine ⟨x 0, v 0 + γ * x 0, fun t => ?_⟩
    have e1 := h1 t
    have e2 := h2 t
    simp only [hc0, hs0, mul_zero, exp_zero, one_mul, mul_one, sub_zero] at e1 e2
    have e3 : exp (γ * t) * x t = x 0 * c t + (v 0 + γ * x 0) * s t := by
      linear_combination c t * e1 + s t * e2 - exp (γ * t) * x t * hpyth t
    rw [← e3, ← mul_assoc, ← exp_add]; simp
  · rintro ⟨A, B, h⟩
    obtain rfl : x = fun t => exp (-γ * t) * (A * c t + B * s t) := funext h
    have hb : ∀ t, HasDerivAt (fun t => A * c t + B * s t) (A * (k * s t) + B * c t) t := fun t =>
      ((hc t).const_mul A).fun_add ((hs t).const_mul B)
    have hb' : ∀ t, HasDerivAt (fun t => A * (k * s t) + B * c t) (A * (k * c t) + B * (k * s t)) t :=
      fun t => (((hs t).const_mul k).const_mul A).fun_add ((hc t).const_mul B)
    refine ⟨fun t => exp (-γ * t) * (A * (k * s t) + B * c t - γ * (A * c t + B * s t)), fun t => ?_,
      fun t => ?_⟩
    · exact ((he (-γ) t).fun_mul (hb t)).congr_deriv (by ring)
    · exact ((he (-γ) t).fun_mul ((hb' t).fun_sub ((hb t).const_mul γ))).congr_deriv (by rw [hk]; ring)

theorem hasDerivAt_cos_mul (w t : ℝ) : HasDerivAt (fun t => cos (w * t)) (-(w * sin (w * t))) t :=
  (((hasDerivAt_id t).const_mul w).cos).congr_deriv (by simp only [id]; ring)

theorem hasDerivAt_sin_mul (w t : ℝ) : HasDerivAt (fun t => sin (w * t)) (w * cos (w * t)) t :=
  (((hasDerivAt_id t).const_mul w).sin).congr_deriv (by simp only [id]; ring)

/-- Entry 7, **underdamped oscillator** (`γ² < w₀²`): the solutions of `x'' + 2 γ x' + w₀² x = 0` are
exactly the functions `e^{-γ t} (A cos w t + B sin w t)` with `w = √(w₀² - γ²)`. -/
theorem underdamped {γ w₀ : ℝ} (h : γ ^ 2 < w₀ ^ 2) (x : ℝ → ℝ) :
    Free γ w₀ x ↔ ∃ A B, ∀ t, x t = exp (-γ * t) *
      (A * cos (√(w₀ ^ 2 - γ ^ 2) * t) + B * sin (√(w₀ ^ 2 - γ ^ 2) * t)) := by
  set w := √(w₀ ^ 2 - γ ^ 2)
  have hw : 0 < w := sqrt_pos.2 (by linarith)
  have hw2 : w ^ 2 = w₀ ^ 2 - γ ^ 2 := sq_sqrt (by linarith)
  rw [free_iff (k := -w ^ 2) (c := fun t => cos (w * t)) (s := fun t => sin (w * t) / w)
    (by rw [hw2]; ring) (fun t => (hasDerivAt_cos_mul w t).congr_deriv (by field_simp))
    (fun t => ((hasDerivAt_sin_mul w t).div_const w).congr_deriv (by field_simp)) (by simp) (by simp)]
  constructor
  · rintro ⟨A, B, h⟩; exact ⟨A, B / w, fun t => by rw [h]; ring⟩
  · rintro ⟨A, B, h⟩; exact ⟨A, B * w, fun t => by rw [h]; field_simp⟩

/-- Entry 7, **critically damped oscillator** (`γ² = w₀²`): the solutions are exactly the functions
`e^{-γ t} (A + B t)`. -/
theorem critically_damped {γ w₀ : ℝ} (h : γ ^ 2 = w₀ ^ 2) (x : ℝ → ℝ) :
    Free γ w₀ x ↔ ∃ A B, ∀ t, x t = exp (-γ * t) * (A + B * t) := by
  rw [free_iff (k := 0) (c := fun _ => 1) (s := fun t => t) (by rw [h]; ring)
    (fun t => (hasDerivAt_const t (1 : ℝ)).congr_deriv (by ring)) (fun t => hasDerivAt_id t) rfl rfl]
  simp

/-- Entry 7, **overdamped oscillator** (`γ² > w₀²`): the solutions are exactly the functions
`A e^{r₊ t} + B e^{r₋ t}` with `r± = -γ ± √(γ² - w₀²)`. -/
theorem overdamped {γ w₀ : ℝ} (h : w₀ ^ 2 < γ ^ 2) (x : ℝ → ℝ) :
    Free γ w₀ x ↔ ∃ A B, ∀ t, x t = A * exp ((-γ + √(γ ^ 2 - w₀ ^ 2)) * t) +
      B * exp ((-γ - √(γ ^ 2 - w₀ ^ 2)) * t) := by
  set w := √(γ ^ 2 - w₀ ^ 2)
  have hw : 0 < w := sqrt_pos.2 (by linarith)
  have hw2 : w ^ 2 = γ ^ 2 - w₀ ^ 2 := sq_sqrt (by linarith)
  have hid : ∀ t, HasDerivAt (fun t => w * t) w t := fun t => by
    simpa using (hasDerivAt_id t).const_mul w
  rw [free_iff (k := w ^ 2) (c := fun t => cosh (w * t)) (s := fun t => sinh (w * t) / w)
    hw2 (fun t => (hid t).cosh.congr_deriv (by field_simp))
    (fun t => ((hid t).sinh.div_const w).congr_deriv (by field_simp)) (by simp) (by simp)]
  have e1 : ∀ t, exp ((-γ + w) * t) = exp (-γ * t) * exp (w * t) := fun t => by
    rw [← exp_add]; congr 1; ring
  have e2 : ∀ t, exp ((-γ - w) * t) = exp (-γ * t) * exp (-(w * t)) := fun t => by
    rw [← exp_add]; congr 1; ring
  simp only [e1, e2, cosh_eq, sinh_eq]
  constructor
  · rintro ⟨A, B, h⟩
    exact ⟨(A + B / w) / 2, (A - B / w) / 2, fun t => by rw [h]; ring⟩
  · rintro ⟨A, B, h⟩
    exact ⟨A + B, (A - B) * w, fun t => by rw [h]; field_simp; ring⟩

/-- With damping, every free motion tends to rest. -/
theorem free_tendsto_zero {γ w₀ : ℝ} (hγ : 0 < γ) (hw₀ : 0 < w₀) {x : ℝ → ℝ} (hx : Free γ w₀ x) :
    Tendsto x atTop (𝓝 0) := by
  have hexp : ∀ r : ℝ, r < 0 → Tendsto (fun t => exp (r * t)) atTop (𝓝 0) := fun r hr =>
    tendsto_exp_atBot.comp (tendsto_id.const_mul_atTop_of_neg hr)
  rcases lt_trichotomy (γ ^ 2) (w₀ ^ 2) with h | h | h
  · obtain ⟨A, B, hx⟩ := (underdamped h x).1 hx
    refine squeeze_zero_norm (a := fun t => exp (-γ * t) * (|A| + |B|)) (fun t => ?_)
      (by simpa using (hexp (-γ) (by linarith)).mul_const (|A| + |B|))
    rw [hx, norm_mul, norm_of_nonneg (exp_pos _).le]
    gcongr
    refine (abs_add_le _ _).trans ?_
    rw [abs_mul, abs_mul]
    gcongr
    · exact mul_le_of_le_one_right (abs_nonneg _) (abs_cos_le_one _)
    · exact mul_le_of_le_one_right (abs_nonneg _) (abs_sin_le_one _)
  · obtain ⟨A, B, hx⟩ := (critically_damped h x).1 hx
    have h1 : Tendsto (fun t => t * exp (-γ * t)) atTop (𝓝 0) := by
      have := (tendsto_pow_mul_exp_neg_atTop_nhds_zero 1).comp (tendsto_id.const_mul_atTop hγ)
      have h2 := this.const_mul γ⁻¹
      rw [mul_zero] at h2
      refine h2.congr fun t => ?_
      simp only [Function.comp, id, pow_one, neg_mul]; field_simp
    have h3 := ((hexp (-γ) (by linarith)).const_mul A).add (h1.const_mul B)
    simp only [mul_zero, add_zero] at h3
    exact h3.congr fun t => by rw [hx]; ring
  · obtain ⟨A, B, hx⟩ := (overdamped h x).1 hx
    have hlt : √(γ ^ 2 - w₀ ^ 2) < γ := by
      rw [sqrt_lt' hγ]; have := sq_pos_of_pos hw₀; linarith
    have h0 := sqrt_nonneg (γ ^ 2 - w₀ ^ 2)
    have h3 := ((hexp (-γ + √(γ ^ 2 - w₀ ^ 2)) (by linarith)).const_mul A).add
      ((hexp (-γ - √(γ ^ 2 - w₀ ^ 2)) (by linarith)).const_mul B)
    simp only [mul_zero, add_zero] at h3
    exact h3.congr fun t => (hx t).symm

/-- Amplitude of the response to the force `F cos (Ω t)`. -/
noncomputable def amplitude (γ w₀ F Ω : ℝ) : ℝ :=
  F / √((w₀ ^ 2 - Ω ^ 2) ^ 2 + (2 * γ * Ω) ^ 2)

/-- Entry 7, **forced oscillator**: if `γ` and `Ω` are not such that the forcing is resonant without
damping (`(w₀² - Ω²)² + (2 γ Ω)² > 0`), there is a phase `φ`, with the tangent
`2 γ Ω / (w₀² - Ω²)`, such that the solutions of `x'' + 2 γ x' + w₀² x = F cos (Ω t)` are exactly the
functions `amplitude · cos (Ω t - φ)` plus a solution of the homogeneous equation. If `γ > 0` and
`w₀ > 0`, every solution approaches `amplitude · cos (Ω t - φ)` as `t → ∞`. -/
theorem forced {γ w₀ F Ω : ℝ} (hD : 0 < (w₀ ^ 2 - Ω ^ 2) ^ 2 + (2 * γ * Ω) ^ 2) :
    ∃ φ : ℝ, cos φ = (w₀ ^ 2 - Ω ^ 2) / √((w₀ ^ 2 - Ω ^ 2) ^ 2 + (2 * γ * Ω) ^ 2) ∧
      sin φ = 2 * γ * Ω / √((w₀ ^ 2 - Ω ^ 2) ^ 2 + (2 * γ * Ω) ^ 2) ∧
      (∀ x, Solves γ w₀ (fun t => F * cos (Ω * t)) x ↔
        Free γ w₀ fun t => x t - amplitude γ w₀ F Ω * cos (Ω * t - φ)) ∧
      (0 < γ → 0 < w₀ → ∀ x, Solves γ w₀ (fun t => F * cos (Ω * t)) x →
        Tendsto (fun t => x t - amplitude γ w₀ F Ω * cos (Ω * t - φ)) atTop (𝓝 0)) := by
  set a := w₀ ^ 2 - Ω ^ 2 with ha
  set b := 2 * γ * Ω with hb
  set R := √(a ^ 2 + b ^ 2) with hR
  have hR0 : 0 < R := sqrt_pos.2 hD
  have hR2 : R ^ 2 = a ^ 2 + b ^ 2 := sq_sqrt hD.le
  obtain ⟨φ, hc, hs⟩ : ∃ φ : ℝ, cos φ = a / R ∧ sin φ = b / R := by
    have hz : (⟨a, b⟩ : ℂ) ≠ 0 := fun h => by
      have h1 := congrArg Complex.re h
      have h2 := congrArg Complex.im h
      simp only [Complex.zero_re, Complex.zero_im] at h1 h2
      rw [h1, h2] at hD; norm_num at hD
    have hn : ‖(⟨a, b⟩ : ℂ)‖ = R := by
      rw [Complex.norm_def, Complex.normSq_mk, hR]; congr 1; ring
    exact ⟨Complex.arg ⟨a, b⟩, by rw [Complex.cos_arg hz, hn], by rw [Complex.sin_arg, hn]⟩
  have hp : Solves γ w₀ (fun t => F * cos (Ω * t)) fun t => amplitude γ w₀ F Ω * cos (Ω * t - φ) := by
    have hid : ∀ t, HasDerivAt (fun t => Ω * t - φ) Ω t := fun t => by
      simpa using ((hasDerivAt_id t).const_mul Ω).sub_const φ
    refine ⟨fun t => amplitude γ w₀ F Ω * (-sin (Ω * t - φ) * Ω), fun t => (hid t).cos.const_mul _,
      fun t => (((hid t).sin.fun_neg.mul_const Ω).const_mul _).congr_deriv ?_⟩
    have hamp : amplitude γ w₀ F Ω = F / R := rfl
    have key : a * cos (Ω * t - φ) - b * sin (Ω * t - φ) = R * cos (Ω * t) := by
      rw [cos_sub, sin_sub, hc, hs]; field_simp; rw [hR2]; ring
    have h1 : F * cos (Ω * t) = F / R * (a * cos (Ω * t - φ) - b * sin (Ω * t - φ)) := by
      rw [key]; field_simp
    simp only [hamp]
    rw [h1, ha, hb]; ring
  exact ⟨φ, hc, hs, solves_iff_sub hp, fun hγ hw₀ x hx =>
    free_tendsto_zero hγ hw₀ ((solves_iff_sub hp x).1 hx)⟩

/-- Entry 7, **resonance**. For weak damping (`0 < γ`, `2 γ² < w₀²`) the amplitude of the response, as a
function of the frequency `Ω ≥ 0` of the force, is largest exactly at `Ω = √(w₀² - 2 γ²)`, where it is
`F / (2 γ √(w₀² - γ²))`. -/
theorem resonance {γ w₀ F : ℝ} (hγ : 0 < γ) (hw : 2 * γ ^ 2 < w₀ ^ 2) (hF : 0 < F) :
    amplitude γ w₀ F √(w₀ ^ 2 - 2 * γ ^ 2) = F / (2 * γ * √(w₀ ^ 2 - γ ^ 2)) ∧
      ∀ Ω, 0 ≤ Ω → amplitude γ w₀ F Ω ≤ amplitude γ w₀ F √(w₀ ^ 2 - 2 * γ ^ 2) ∧
        (amplitude γ w₀ F Ω = amplitude γ w₀ F √(w₀ ^ 2 - 2 * γ ^ 2) → Ω = √(w₀ ^ 2 - 2 * γ ^ 2)) := by
  have hγ2 := sq_pos_of_pos hγ
  have hr2 : √(w₀ ^ 2 - 2 * γ ^ 2) ^ 2 = w₀ ^ 2 - 2 * γ ^ 2 := sq_sqrt (by linarith)
  set r := √(w₀ ^ 2 - 2 * γ ^ 2)
  set m := 4 * γ ^ 2 * (w₀ ^ 2 - γ ^ 2) with hm
  have hm0 : 0 < m := mul_pos (by linarith) (by linarith)
  have hD : ∀ Ω : ℝ, (w₀ ^ 2 - Ω ^ 2) ^ 2 + (2 * γ * Ω) ^ 2 = (Ω ^ 2 - r ^ 2) ^ 2 + m := fun Ω => by
    rw [hr2, hm]; ring
  have hamp : ∀ Ω, amplitude γ w₀ F Ω = F / √((Ω ^ 2 - r ^ 2) ^ 2 + m) := fun Ω => by
    rw [amplitude, hD]
  have hr : amplitude γ w₀ F r = F / √m := by rw [hamp]; simp
  refine ⟨?_, fun Ω hΩ => ?_⟩
  · rw [hr, hm, sqrt_mul (by positivity), show 4 * γ ^ 2 = (2 * γ) ^ 2 by ring, sqrt_sq (by positivity)]
  · rw [hr, hamp]
    have hle : √m ≤ √((Ω ^ 2 - r ^ 2) ^ 2 + m) := sqrt_le_sqrt (by nlinarith [sq_nonneg (Ω ^ 2 - r ^ 2)])
    have hm1 := sqrt_pos.2 hm0
    refine ⟨div_le_div_of_nonneg_left hF.le hm1 hle, fun h => ?_⟩
    rw [div_eq_div_iff (hm1.trans_le hle).ne' hm1.ne'] at h
    have h1 := mul_left_cancel₀ hF.ne' h
    rw [sqrt_inj hm0.le (by positivity)] at h1
    have h2 : Ω ^ 2 - r ^ 2 = 0 := pow_eq_zero_iff two_ne_zero |>.1 (by linarith)
    exact (sq_eq_sq₀ hΩ (sqrt_nonneg _)).1 (by linarith)

/-- Entry 7, for strong damping (`w₀² ≤ 2 γ²`) there is no resonance: the amplitude decreases with the
frequency of the force. -/
theorem no_resonance {γ w₀ F : ℝ} (hw₀ : 0 < w₀) (hw : w₀ ^ 2 ≤ 2 * γ ^ 2) (hF : 0 < F) :
    StrictAntiOn (amplitude γ w₀ F) (Ici 0) := by
  intro Ω hΩ Ω' _ hlt
  have h1 : Ω ^ 2 < Ω' ^ 2 := by have : 0 ≤ Ω := hΩ; gcongr
  have h0 := sq_nonneg Ω
  have hlt' : (w₀ ^ 2 - Ω ^ 2) ^ 2 + (2 * γ * Ω) ^ 2 < (w₀ ^ 2 - Ω' ^ 2) ^ 2 + (2 * γ * Ω') ^ 2 := by
    nlinarith [mul_pos (sub_pos.2 h1) (by nlinarith : 0 < Ω' ^ 2 + Ω ^ 2 + 2 * (2 * γ ^ 2 - w₀ ^ 2))]
  have hpos : 0 < (w₀ ^ 2 - Ω ^ 2) ^ 2 + (2 * γ * Ω) ^ 2 := by
    have hw4 : 0 < w₀ ^ 4 := by positivity
    nlinarith [mul_nonneg h0 (sub_nonneg.2 hw), sq_nonneg (Ω ^ 2)]
  exact div_lt_div_of_pos_left hF (sqrt_pos.2 hpos) (sqrt_lt_sqrt hpos.le hlt')

/-- Entry 7, **resonance without damping**: for `γ = 0` and a force of the proper frequency `w₀ > 0`, the
solutions are `F t sin (w₀ t) / (2 w₀) + A cos (w₀ t) + B sin (w₀ t)`, and all of them are unbounded. -/
theorem undamped_resonance {w₀ F : ℝ} (hw₀ : 0 < w₀) (hF : 0 < F) (x : ℝ → ℝ) :
    (Solves 0 w₀ (fun t => F * cos (w₀ * t)) x ↔ ∃ A B, ∀ t, x t =
      F * t * sin (w₀ * t) / (2 * w₀) + A * cos (w₀ * t) + B * sin (w₀ * t)) ∧
    (Solves 0 w₀ (fun t => F * cos (w₀ * t)) x → ∀ M, ∃ t > 0, M < x t) := by
  have hp : Solves 0 w₀ (fun t => F * cos (w₀ * t)) fun t => F * t * sin (w₀ * t) / (2 * w₀) := by
    have hl : ∀ t, HasDerivAt (fun t => F * t) F t := fun t => by
      simpa using (hasDerivAt_id t).const_mul F
    refine ⟨fun t => (F * sin (w₀ * t) + F * t * (w₀ * cos (w₀ * t))) / (2 * w₀), fun t =>
      ((hl t).fun_mul (hasDerivAt_sin_mul w₀ t)).div_const _, fun t => ?_⟩
    refine ((((hasDerivAt_sin_mul w₀ t).const_mul F).fun_add ((hl t).fun_mul
      ((hasDerivAt_cos_mul w₀ t).const_mul w₀))).div_const _).congr_deriv ?_
    field_simp; ring
  have hiff : Solves 0 w₀ (fun t => F * cos (w₀ * t)) x ↔ ∃ A B, ∀ t, x t =
      F * t * sin (w₀ * t) / (2 * w₀) + A * cos (w₀ * t) + B * sin (w₀ * t) := by
    rw [solves_iff_sub hp, underdamped (by simpa using sq_pos_of_pos hw₀)]
    have : √(w₀ ^ 2 - 0 ^ 2) = w₀ := by simp [hw₀.le]
    simp only [this, neg_zero, zero_mul, exp_zero, one_mul, sub_eq_iff_eq_add]
    exact exists_congr fun A => exists_congr fun B => forall_congr' fun t => by
      rw [add_comm, add_assoc]
  refine ⟨hiff, fun hx M => ?_⟩
  obtain ⟨A, B, hx⟩ := hiff.1 hx
  obtain ⟨n, hn⟩ := exists_nat_gt ((M - B) * (2 * w₀) * w₀ / (F * (2 * π)))
  have hπ := pi_pos
  set t := (π / 2 + n * (2 * π)) / w₀ with ht
  have hwt : w₀ * t = π / 2 + n * (2 * π) := by rw [ht]; field_simp
  have hsin : sin (w₀ * t) = 1 := by rw [hwt, sin_add_nat_mul_two_pi, sin_pi_div_two]
  have hcos : cos (w₀ * t) = 0 := by rw [hwt, cos_add_nat_mul_two_pi, cos_pi_div_two]
  refine ⟨t, by positivity, ?_⟩
  rw [hx, hsin, hcos, ht]
  rw [div_lt_iff₀ (by positivity)] at hn
  have : M - B < F * ((π / 2 + n * (2 * π)) / w₀) * 1 / (2 * w₀) := by
    rw [mul_one, mul_div_assoc', div_div, lt_div_iff₀ (by positivity)]
    nlinarith [mul_pos hF hπ]
  linarith

end Discipline.Oscillator
