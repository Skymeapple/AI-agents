import Mathlib

/-! # Snell's law from Fermat's principle -/

namespace Discipline.Snell

open Set Real

/-- Time of travel from `(0, a)` to `(d, -b)` along the broken line through the point `(x, 0)` of the
interface `y = 0`, with speed `v₁` above and `v₂` below the interface. -/
noncomputable def time (a b d v₁ v₂ x : ℝ) : ℝ :=
  dist !₂[(0 : ℝ), a] !₂[x, 0] / v₁ + dist !₂[x, 0] !₂[d, -b] / v₂

/-- Angle of incidence: the signed angle between the normal and the ray from `(0, a)` to `(x, 0)`. -/
noncomputable def angle₁ (a x : ℝ) : ℝ := arctan (x / a)

/-- Angle of refraction: the signed angle between the normal and the ray from `(x, 0)` to `(d, -b)`. -/
noncomputable def angle₂ (b d x : ℝ) : ℝ := arctan ((d - x) / b)

theorem time_eq (a b d v₁ v₂ x : ℝ) :
    time a b d v₁ v₂ x = √(x ^ 2 + a ^ 2) / v₁ + √((x - d) ^ 2 + b ^ 2) / v₂ := by
  simp [time, EuclideanSpace.dist_eq, Fin.sum_univ_two, Real.dist_eq, sq_abs]

theorem sin_arctan_div {a : ℝ} (ha : 0 < a) (x : ℝ) : sin (arctan (x / a)) = x / √(x ^ 2 + a ^ 2) := by
  have h : √(x ^ 2 + a ^ 2) = a * √(1 + (x / a) ^ 2) := by
    rw [← sqrt_sq ha.le, ← sqrt_mul (sq_nonneg _), sqrt_sq ha.le]; congr 1; field_simp; ring
  rw [sin_arctan, h]; field_simp

theorem strictMono_sin {a : ℝ} (ha : 0 < a) : StrictMono fun x => sin (arctan (x / a)) :=
  fun _ _ h => strictMonoOn_sin ⟨(neg_pi_div_two_lt_arctan _).le, (arctan_lt_pi_div_two _).le⟩
    ⟨(neg_pi_div_two_lt_arctan _).le, (arctan_lt_pi_div_two _).le⟩
    (arctan_strictMono (div_lt_div_of_pos_right h ha))

variable {a b d v₁ v₂ : ℝ}

theorem hasDerivAt_time (ha : 0 < a) (hb : 0 < b) (x : ℝ) : HasDerivAt (time a b d v₁ v₂)
    (sin (angle₁ a x) / v₁ - sin (angle₂ b d x) / v₂) x := by
  have hroot : ∀ c e : ℝ, 0 < c → HasDerivAt (fun x => √((x - e) ^ 2 + c ^ 2))
      (sin (arctan ((x - e) / c))) x := fun c e hc => by
    have h1 := ((((hasDerivAt_id x).sub_const e).fun_pow 2).add_const (c ^ 2)).sqrt
      (by simp only [id]; positivity)
    refine h1.congr_deriv ?_
    rw [sin_arctan_div hc]; simp only [id]
    have : 0 < √((x - e) ^ 2 + c ^ 2) := by positivity
    field_simp; push_cast; ring
  have h := ((hroot a 0 ha).div_const v₁).fun_add ((hroot b d hb).div_const v₂)
  have e : time a b d v₁ v₂ = fun x => √((x - 0) ^ 2 + a ^ 2) / v₁ + √((x - d) ^ 2 + b ^ 2) / v₂ := by
    funext x; rw [time_eq, sub_zero]
  rw [e]
  refine h.congr_deriv ?_
  rw [angle₁, angle₂, ← neg_sub x d, neg_div, arctan_neg, sin_neg, sub_zero]; ring

/-- Entry 46, **Snell's law from Fermat's principle**, in the plane of incidence (for space see
`snell_space`). Let the points `(0, a)` and `(d, -b)` lie on
opposite sides of the interface `y = 0` between two media with speeds of light `v₁` and `v₂`. Among the
paths made of a segment in each medium there is exactly one of least travel time, and a path is the one
of least time if and only if `sin θ₁ / v₁ = sin θ₂ / v₂`. -/
theorem snell (ha : 0 < a) (hb : 0 < b) (h₁ : 0 < v₁) (h₂ : 0 < v₂) :
    (∃! x, ∀ y, time a b d v₁ v₂ x ≤ time a b d v₁ v₂ y) ∧
      ∀ x, (∀ y, time a b d v₁ v₂ x ≤ time a b d v₁ v₂ y) ↔
        sin (angle₁ a x) / v₁ = sin (angle₂ b d x) / v₂ := by
  obtain ⟨g, hg⟩ : ∃ g : ℝ → ℝ, g = fun x => sin (angle₁ a x) / v₁ - sin (angle₂ b d x) / v₂ :=
    ⟨_, rfl⟩
  have hd := fun x => hasDerivAt_time (d := d) (v₁ := v₁) (v₂ := v₂) ha hb x
  have hderiv : deriv (time a b d v₁ v₂) = g := by rw [hg]; exact funext fun x => (hd x).deriv
  have hmono : StrictMono g := fun x y hxy => by
    have e1 := div_lt_div_of_pos_right (strictMono_sin ha hxy) h₁
    have e2 := div_lt_div_of_pos_right (strictMono_sin hb (sub_lt_sub_left hxy d)) h₂
    rw [hg]; exact sub_lt_sub e1 e2
  have hcont : Continuous g := by
    rw [hg]
    exact ((continuous_sin.comp (continuous_arctan.comp (continuous_id.div_const a))).div_const v₁).sub
      ((continuous_sin.comp (continuous_arctan.comp
        ((continuous_const.sub continuous_id).div_const b))).div_const v₂)
  have hconv : StrictConvexOn ℝ univ (time a b d v₁ v₂) := by
    refine StrictMonoOn.strictConvexOn_of_deriv convex_univ
      (fun x _ => (hd x).continuousAt.continuousWithinAt) ?_
    rw [hderiv]; exact hmono.strictMonoOn _
  have hmin : ∀ x, (∀ y, time a b d v₁ v₂ x ≤ time a b d v₁ v₂ y) ↔ g x = 0 := fun x => by
    constructor
    · intro h
      have : IsLocalMin (time a b d v₁ v₂) x := Filter.Eventually.of_forall h
      rw [← hderiv]; exact this.deriv_eq_zero
    · intro h y
      have h0 : IsLocalMin (time a b d v₁ v₂) x := by
        have hdiff : Differentiable ℝ (time a b d v₁ v₂) := fun z => (hd z).differentiableAt
        refine isLocalMin_of_deriv_Ioo (f := time a b d v₁ v₂) (a := x - 1) (c := x + 1)
          (sub_one_lt x) (lt_add_one x) (hd x).continuousAt hdiff.differentiableOn
          hdiff.differentiableOn ?_ ?_
        · intro z hz; rw [hderiv, ← h]; exact (hmono hz.2).le
        · intro z hz; rw [hderiv, ← h]; exact (hmono hz.1).le
      exact IsMinOn.of_isLocalMin_of_convex_univ h0 hconv.convexOn y
  have hex : ∃ x, g x = 0 := by
    have s0 : ∀ {c : ℝ}, 0 < c → ∀ {x : ℝ}, 0 ≤ x → 0 ≤ sin (arctan (x / c)) := fun hc x hx => by
      rw [sin_arctan_div hc]; positivity
    have s1 : ∀ {c : ℝ}, 0 < c → ∀ {x : ℝ}, x ≤ 0 → sin (arctan (x / c)) ≤ 0 := fun hc x hx => by
      rw [sin_arctan_div hc]; exact div_nonpos_of_nonpos_of_nonneg hx (sqrt_nonneg _)
    have n1 : g (-|d|) ≤ 0 := by
      have e1 := div_nonpos_of_nonpos_of_nonneg (s1 ha (neg_nonpos.2 (abs_nonneg d))) h₁.le
      have e2 := div_nonneg (s0 hb (x := d - -|d|) (by linarith [neg_abs_le d])) h₂.le
      simp only [hg, angle₁, angle₂]; linarith
    have n2 : 0 ≤ g |d| := by
      have e1 := div_nonneg (s0 ha (abs_nonneg d)) h₁.le
      have e2 := div_nonpos_of_nonpos_of_nonneg (s1 hb (x := d - |d|) (by linarith [le_abs_self d])) h₂.le
      simp only [hg, angle₁, angle₂]; linarith
    obtain ⟨x, -, hx⟩ := intermediate_value_Icc (neg_le_self (abs_nonneg d)) hcont.continuousOn
      ⟨n1, n2⟩
    exact ⟨x, hx⟩
  refine ⟨?_, fun x => (hmin x).trans (by rw [hg]; exact sub_eq_zero)⟩
  obtain ⟨x, hx⟩ := hex
  exact ⟨x, (hmin x).2 hx, fun y hy => hmono.injective (((hmin y).1 hy).trans hx.symm)⟩

/-- Time of travel in space from `(0, 0, a)` to `(d, 0, -b)` along the broken line through the point
`(x, y, 0)` of the plane interface `z = 0`. -/
noncomputable def timeSpace (a b d v₁ v₂ x y : ℝ) : ℝ :=
  dist !₂[(0 : ℝ), 0, a] !₂[x, y, 0] / v₁ + dist !₂[x, y, 0] !₂[d, 0, -b] / v₂

theorem timeSpace_eq (a b d v₁ v₂ x y : ℝ) : timeSpace a b d v₁ v₂ x y =
    √(x ^ 2 + y ^ 2 + a ^ 2) / v₁ + √((x - d) ^ 2 + y ^ 2 + b ^ 2) / v₂ := by
  simp [timeSpace, EuclideanSpace.dist_eq, Fin.sum_univ_three, Real.dist_eq, sq_abs]

theorem timeSpace_zero (x : ℝ) : timeSpace a b d v₁ v₂ x 0 = time a b d v₁ v₂ x := by
  simp [timeSpace_eq, time_eq]

/-- Leaving the plane of incidence costs time. -/
theorem time_lt_timeSpace (h₁ : 0 < v₁) (h₂ : 0 < v₂) (x : ℝ) {y : ℝ} (hy : y ≠ 0) :
    time a b d v₁ v₂ x < timeSpace a b d v₁ v₂ x y := by
  have hy2 : 0 < y ^ 2 := by positivity
  rw [timeSpace_eq, time_eq]
  have e1 : √(x ^ 2 + a ^ 2) < √(x ^ 2 + y ^ 2 + a ^ 2) := sqrt_lt_sqrt (by positivity) (by linarith)
  have e2 : √((x - d) ^ 2 + b ^ 2) < √((x - d) ^ 2 + y ^ 2 + b ^ 2) :=
    sqrt_lt_sqrt (by positivity) (by linarith)
  gcongr

/-- Entry 46, **Snell's law in space**. Let `(0, 0, a)` and `(d, 0, -b)` lie on opposite sides of the plane
interface `z = 0`, and let the ray cross it at any point `(x, y, 0)`. Exactly one crossing point gives the
least travel time; a crossing point does so if and only if it lies in the plane of incidence (`y = 0`) and
`sin θ₁ / v₁ = sin θ₂ / v₂`. -/
theorem snell_space (ha : 0 < a) (hb : 0 < b) (h₁ : 0 < v₁) (h₂ : 0 < v₂) :
    (∃! z : ℝ × ℝ, ∀ w : ℝ × ℝ, timeSpace a b d v₁ v₂ z.1 z.2 ≤ timeSpace a b d v₁ v₂ w.1 w.2) ∧
      ∀ x y, (∀ x' y', timeSpace a b d v₁ v₂ x y ≤ timeSpace a b d v₁ v₂ x' y') ↔
        y = 0 ∧ sin (angle₁ a x) / v₁ = sin (angle₂ b d x) / v₂ := by
  have hle : ∀ x y, time a b d v₁ v₂ x ≤ timeSpace a b d v₁ v₂ x y := fun x y => by
    by_cases hy : y = 0
    · rw [hy, timeSpace_zero]
    · exact (time_lt_timeSpace h₁ h₂ x hy).le
  obtain ⟨⟨x₀, hx₀, huniq⟩, hiff⟩ := snell (d := d) ha hb h₁ h₂
  have hmin : ∀ x y, (∀ x' y', timeSpace a b d v₁ v₂ x y ≤ timeSpace a b d v₁ v₂ x' y') ↔
      y = 0 ∧ ∀ x', time a b d v₁ v₂ x ≤ time a b d v₁ v₂ x' := fun x y => by
    constructor
    · intro h
      have hy : y = 0 := by
        by_contra hy
        have := h x 0
        rw [timeSpace_zero] at this
        exact (time_lt_timeSpace h₁ h₂ x hy).not_ge this
      subst hy
      exact ⟨rfl, fun x' => by simpa only [timeSpace_zero] using h x' 0⟩
    · rintro ⟨rfl, h⟩ x' y'
      rw [timeSpace_zero]; exact (h x').trans (hle x' y')
  refine ⟨⟨(x₀, 0), fun w => (hmin x₀ 0).2 ⟨rfl, hx₀⟩ w.1 w.2, fun z hz => ?_⟩,
    fun x y => (hmin x y).trans (and_congr_right fun _ => hiff x)⟩
  obtain ⟨h0, h1⟩ := (hmin z.1 z.2).1 fun x' y' => hz (x', y')
  exact Prod.ext (huniq z.1 h1) h0

end Discipline.Snell
