import Mathlib

/-! # Numerical analysis: scalar equations, conditioning, quadrature, Euler's method

Entries 134, 150, 152-155, 157, 161-165 of the undergraduate list. -/

namespace Undergrad.Numerical

open Set Filter Topology

/-! ## Bisection (150) -/

/-- One bisection step: keep the half on which `f` changes sign. -/
noncomputable def bisectStep (f : ℝ → ℝ) (p : ℝ × ℝ) : ℝ × ℝ :=
  if f p.1 * f ((p.1 + p.2) / 2) ≤ 0 then (p.1, (p.1 + p.2) / 2) else ((p.1 + p.2) / 2, p.2)

/-- The bracketing intervals produced by bisection from `[a, b]`. -/
noncomputable def bisect (f : ℝ → ℝ) (a b : ℝ) (n : ℕ) : ℝ × ℝ := (bisectStep f)^[n] (a, b)

theorem bisect_succ (f : ℝ → ℝ) (a b : ℝ) (n : ℕ) :
    bisect f a b (n + 1) = bisectStep f (bisect f a b n) := by
  simp only [bisect, Function.iterate_succ_apply']

theorem bisect_length (f : ℝ → ℝ) (a b : ℝ) (n : ℕ) :
    (bisect f a b n).2 - (bisect f a b n).1 = (b - a) / 2 ^ n := by
  induction n with
  | zero => simp [bisect]
  | succ n ih =>
    rw [bisect_succ, bisectStep]
    split_ifs <;> simp only [pow_succ] <;> field_simp at ih ⊢ <;> linarith

theorem bisect_sign {f : ℝ → ℝ} {a b : ℝ} (h : f a * f b ≤ 0) (n : ℕ) :
    f (bisect f a b n).1 * f (bisect f a b n).2 ≤ 0 := by
  induction n with
  | zero => simpa [bisect] using h
  | succ n ih =>
    rw [bisect_succ, bisectStep]
    split_ifs with hs
    · exact hs
    · push Not at hs
      simp only
      set x := f (bisect f a b n).1
      set m := f (((bisect f a b n).1 + (bisect f a b n).2) / 2)
      set y := f (bisect f a b n).2
      by_contra hc
      push Not at hc
      have : 0 < (x * y) * m ^ 2 := by nlinarith [mul_pos hs hc]
      have hm : 0 ≤ m ^ 2 := sq_nonneg m
      nlinarith

theorem bisect_nested {f : ℝ → ℝ} {a b : ℝ} (hab : a ≤ b) (n : ℕ) :
    Icc (bisect f a b (n + 1)).1 (bisect f a b (n + 1)).2 ⊆
      Icc (bisect f a b n).1 (bisect f a b n).2 := by
  have h : (bisect f a b n).1 ≤ (bisect f a b n).2 := by
    have := bisect_length f a b n
    have h2 : 0 ≤ (b - a) / 2 ^ n := by have := sub_nonneg.2 hab; positivity
    linarith
  rw [bisect_succ, bisectStep]
  split_ifs <;> apply Icc_subset_Icc <;> simp only <;> linarith

/-- Entry 150, **bisection method**. If `f` is continuous on `[a, b]` and changes sign, there is a
root `x` of `f` in `[a, b]` lying in every bracket, so after `n` steps any point of the bracket
is within `(b - a) / 2 ^ n` of `x`, and both end sequences converge to `x`. -/
theorem bisection {f : ℝ → ℝ} {a b : ℝ} (hab : a ≤ b) (hf : ContinuousOn f (Icc a b))
    (h : f a * f b ≤ 0) :
    ∃ x ∈ Icc a b, f x = 0 ∧
      (∀ n, ∀ y ∈ Icc (bisect f a b n).1 (bisect f a b n).2, |y - x| ≤ (b - a) / 2 ^ n) ∧
      Tendsto (fun n => (bisect f a b n).1) atTop (𝓝 x) ∧
      Tendsto (fun n => (bisect f a b n).2) atTop (𝓝 x) := by
  have hle : ∀ n, (bisect f a b n).1 ≤ (bisect f a b n).2 := fun n => by
    have := bisect_length f a b n
    have h2 : 0 ≤ (b - a) / 2 ^ n := by have := sub_nonneg.2 hab; positivity
    linarith
  obtain ⟨x, hx⟩ := IsCompact.nonempty_iInter_of_sequence_nonempty_isCompact_isClosed
    (fun n => Icc (bisect f a b n).1 (bisect f a b n).2) (fun n => bisect_nested hab n)
    (fun n => nonempty_Icc.2 (hle n)) isCompact_Icc (fun n => isClosed_Icc)
  rw [mem_iInter] at hx
  have hanti : Antitone fun n => Icc (bisect f a b n).1 (bisect f a b n).2 :=
    antitone_nat_of_succ_le fun n => bisect_nested hab n
  have hsub : ∀ n, Icc (bisect f a b n).1 (bisect f a b n).2 ⊆ Icc a b := fun n => by
    simpa [bisect] using hanti (Nat.zero_le n)
  have herr : ∀ n, ∀ y ∈ Icc (bisect f a b n).1 (bisect f a b n).2, |y - x| ≤ (b - a) / 2 ^ n := by
    intro n y hy
    rw [← bisect_length f a b n, abs_le]
    have := hx n
    constructor <;> linarith [hy.1, hy.2, this.1, this.2]
  have hlim : Tendsto (fun n : ℕ => (b - a) / 2 ^ n) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_pow_atTop_atTop_of_one_lt one_lt_two)
  have h1 : Tendsto (fun n => (bisect f a b n).1) atTop (𝓝 x) :=
    tendsto_iff_dist_tendsto_zero.2 <| squeeze_zero (fun _ => dist_nonneg)
      (fun n => herr n _ (left_mem_Icc.2 (hle n))) hlim
  have h2 : Tendsto (fun n => (bisect f a b n).2) atTop (𝓝 x) :=
    tendsto_iff_dist_tendsto_zero.2 <| squeeze_zero (fun _ => dist_nonneg)
      (fun n => herr n _ (right_mem_Icc.2 (hle n))) hlim
  have hxab : x ∈ Icc a b := hsub 0 (hx 0)
  refine ⟨x, hxab, ?_, herr, h1, h2⟩
  have hc := hf x hxab
  have c1 := hc.tendsto.comp (tendsto_nhdsWithin_iff.2
    ⟨h1, Eventually.of_forall fun n => hsub n (left_mem_Icc.2 (hle n))⟩)
  have c2 := hc.tendsto.comp (tendsto_nhdsWithin_iff.2
    ⟨h2, Eventually.of_forall fun n => hsub n (right_mem_Icc.2 (hle n))⟩)
  have := le_of_tendsto (c1.mul c2) (Eventually.of_forall fun n => bisect_sign h n)
  nlinarith [mul_self_nonneg (f x)]

/-! ## Newton's method (152, 153) -/

/-- The Newton iteration map for `f` with derivative `f'`. -/
noncomputable def newtonStep (f f' : ℝ → ℝ) (x : ℝ) : ℝ := x - f x / f' x

/-- One Newton step squares the error, up to the constant `M / (2 m)`. -/
theorem newton_step_error {f f' f'' : ℝ → ℝ} {r δ m M : ℝ} (hm : 0 < m)
    (hf : ∀ x ∈ Icc (r - δ) (r + δ), HasDerivAt f (f' x) x)
    (hf' : ∀ x ∈ Icc (r - δ) (r + δ), HasDerivAt f' (f'' x) x)
    (hm' : ∀ x ∈ Icc (r - δ) (r + δ), m ≤ |f' x|)
    (hM : ∀ x ∈ Icc (r - δ) (r + δ), |f'' x| ≤ M) (hr : f r = 0)
    {x : ℝ} (hx : x ∈ Icc (r - δ) (r + δ)) :
    |newtonStep f f' x - r| ≤ M / (2 * m) * |x - r| ^ 2 := by
  have hδ : 0 ≤ δ := by linarith [hx.1, hx.2]
  have hrm : r ∈ Icc (r - δ) (r + δ) := ⟨by linarith, by linarith⟩
  have hfx : f' x ≠ 0 := by
    intro h0; have := hm' x hx; rw [h0, abs_zero] at this; linarith
  -- g t = f t + f' t (x - t) interpolates between f r + f' r (x - r) and f x; use it from x.
  have key : |f r - f x - f' x * (r - x)| ≤ M / 2 * |x - r| ^ 2 := by
    have hconv : Convex ℝ (Icc (r - δ) (r + δ)) := convex_Icc _ _
    have hlip : ∀ y ∈ Icc (r - δ) (r + δ), |f' y - f' x| ≤ M * |y - x| := fun y hy => by
      have := hconv.norm_image_sub_le_of_norm_hasDerivWithin_le
        (fun z hz => (hf' z hz).hasDerivWithinAt) (fun z hz => by simpa using hM z hz) hx hy
      simpa using this
    have hseg : ∀ t ∈ Icc (0 : ℝ) 1, x + t * (r - x) ∈ Icc (r - δ) (r + δ) := fun t ht => by
      have := hconv.add_smul_sub_mem hx hrm ht
      simpa using this
    let g : ℝ → ℝ := fun t => f (x + t * (r - x)) - f x - t * (f' x * (r - x))
    let g' : ℝ → ℝ := fun t => f' (x + t * (r - x)) * (r - x) - f' x * (r - x)
    have hg : ∀ t ∈ Icc (0 : ℝ) 1, HasDerivAt g (g' t) t := fun t ht => by
      have h1 : HasDerivAt (fun t : ℝ => x + t * (r - x)) (r - x) t := by
        simpa using ((hasDerivAt_id t).mul_const (r - x)).const_add x
      have h2 := (hf _ (hseg t ht)).comp t h1
      have h3 : HasDerivAt (fun t : ℝ => t * (f' x * (r - x))) (f' x * (r - x)) t := by
        simpa using (hasDerivAt_id t).mul_const (f' x * (r - x))
      exact (h2.sub_const (f x)).sub h3
    let B : ℝ → ℝ := fun t => M * |x - r| ^ 2 * (t ^ 2 / 2)
    have hB : ∀ t, HasDerivAt B (M * |x - r| ^ 2 * t) t := fun t => by
      have := ((hasDerivAt_pow 2 t).div_const 2).const_mul (M * |x - r| ^ 2)
      convert this using 1; simp
    have hbound : ∀ t ∈ Ico (0 : ℝ) 1, ‖g' t‖ ≤ M * |x - r| ^ 2 * t := fun t ht => by
      have h1 := hlip _ (hseg t (Ico_subset_Icc_self ht))
      have : g' t = (f' (x + t * (r - x)) - f' x) * (r - x) := by simp only [g']; ring
      rw [this, Real.norm_eq_abs, abs_mul]
      have h2 : |x + t * (r - x) - x| = t * |x - r| := by
        rw [add_sub_cancel_left, abs_mul, abs_of_nonneg ht.1, abs_sub_comm]
      rw [h2] at h1
      rw [abs_sub_comm r x]
      nlinarith [abs_nonneg (x - r)]
    have := image_norm_le_of_norm_deriv_right_le_deriv_boundary (f := g) (f' := g') (B := B)
      (B' := fun t => M * |x - r| ^ 2 * t) (a := 0) (b := 1)
      (fun t ht => (hg t ht).continuousAt.continuousWithinAt)
      (fun t ht => (hg t (Ico_subset_Icc_self ht)).hasDerivWithinAt)
      (by simp [g, B]) hB hbound (right_mem_Icc.2 zero_le_one)
    simp only [g, B, Real.norm_eq_abs, one_mul, add_sub_cancel] at this
    calc _ ≤ _ := this
      _ = _ := by ring
  have hid : newtonStep f f' x - r = (f r - f x - f' x * (r - x)) / f' x := by
    rw [newtonStep, hr]; field_simp; ring
  rw [hid, abs_div, div_le_iff₀ (abs_pos.2 hfx)]
  have h1 := hm' x hx
  have hM0 : 0 ≤ M := (abs_nonneg _).trans (hM x hx)
  have h2 : M / (2 * m) * |x - r| ^ 2 * m ≤ M / (2 * m) * |x - r| ^ 2 * |f' x| :=
    mul_le_mul_of_nonneg_left h1 (by positivity)
  have h3 : M / (2 * m) * |x - r| ^ 2 * m = M / 2 * |x - r| ^ 2 := by field_simp
  linarith

/-- Entries 152 and 153, **Newton's method** with its rate of convergence. Near a root `r` where
`|f'| ≥ m > 0` and `|f''| ≤ M`, and starting at distance at most `δ` with `M δ / (2 m) ≤ q < 1`,
every iterate stays within `δ`, the error is squared at each step, and the iterates converge
to `r`. -/
theorem newton_converges {f f' f'' : ℝ → ℝ} {r δ m M q : ℝ} (hm : 0 < m)
    (hf : ∀ x ∈ Icc (r - δ) (r + δ), HasDerivAt f (f' x) x)
    (hf' : ∀ x ∈ Icc (r - δ) (r + δ), HasDerivAt f' (f'' x) x)
    (hm' : ∀ x ∈ Icc (r - δ) (r + δ), m ≤ |f' x|)
    (hM : ∀ x ∈ Icc (r - δ) (r + δ), |f'' x| ≤ M) (hr : f r = 0)
    (hq : M / (2 * m) * δ ≤ q) (hq1 : q < 1) {x₀ : ℝ} (hx₀ : |x₀ - r| ≤ δ) :
    (∀ n, |(newtonStep f f')^[n + 1] x₀ - r| ≤
      M / (2 * m) * |(newtonStep f f')^[n] x₀ - r| ^ 2) ∧
    (∀ n, |(newtonStep f f')^[n] x₀ - r| ≤ q ^ n * δ) ∧
    Tendsto (fun n => (newtonStep f f')^[n] x₀) atTop (𝓝 r) := by
  have hδ : 0 ≤ δ := (abs_nonneg _).trans hx₀
  have hmem : ∀ {y}, |y - r| ≤ δ → y ∈ Icc (r - δ) (r + δ) := fun h => by
    rw [abs_le] at h; exact ⟨by linarith [h.1], by linarith [h.2]⟩
  have hM0 : 0 ≤ M := (abs_nonneg _).trans (hM r (hmem (by simpa using hδ)))
  have hC : 0 ≤ M / (2 * m) := by positivity
  have hq0 : 0 ≤ q := (by positivity : 0 ≤ M / (2 * m) * δ).trans hq
  have hlin : ∀ n, |(newtonStep f f')^[n] x₀ - r| ≤ q ^ n * δ := by
    intro n
    induction n with
    | zero => simpa using hx₀
    | succ n ih =>
      have hle : |(newtonStep f f')^[n] x₀ - r| ≤ δ :=
        ih.trans (mul_le_of_le_one_left hδ (pow_le_one₀ hq0 hq1.le))
      rw [Function.iterate_succ_apply']
      have h1 := newton_step_error hm hf hf' hm' hM hr (hmem hle)
      set e := |(newtonStep f f')^[n] x₀ - r|
      have he : 0 ≤ e := abs_nonneg _
      calc _ ≤ M / (2 * m) * e ^ 2 := h1
        _ = (M / (2 * m) * e) * e := by ring
        _ ≤ q * e := by
          apply mul_le_mul_of_nonneg_right _ he
          exact (mul_le_mul_of_nonneg_left hle hC).trans hq
        _ ≤ q * (q ^ n * δ) := mul_le_mul_of_nonneg_left ih hq0
        _ = q ^ (n + 1) * δ := by ring
  refine ⟨fun n => ?_, hlin, ?_⟩
  · rw [Function.iterate_succ_apply']
    exact newton_step_error hm hf hf' hm' hM hr
      (hmem ((hlin n).trans (mul_le_of_le_one_left hδ (pow_le_one₀ hq0 hq1.le))))
  · refine tendsto_iff_dist_tendsto_zero.2 (squeeze_zero (fun _ => dist_nonneg) hlin ?_)
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hq0 hq1).mul_const δ

end Undergrad.Numerical
