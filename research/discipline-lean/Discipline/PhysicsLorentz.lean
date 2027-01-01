import Mathlib

/-! # Lorentz transformations -/

namespace Discipline.Lorentz

open Real

/-- The Lorentz factor `γ = 1 / √(1 - v² / c²)`, as a function of `c` and of `v²`. -/
noncomputable def gammaSq (c s : ℝ) : ℝ := 1 / √(1 - s / c ^ 2)

/-- The Lorentz factor `γ(v) = 1 / √(1 - v² / c²)`. -/
noncomputable def gamma (c v : ℝ) : ℝ := gammaSq c (v ^ 2)

/-- The interval `c² t² - x²` of an event `(t, x)` of 1+1 dimensional space-time. -/
def interval (c : ℝ) (p : ℝ × ℝ) : ℝ := c ^ 2 * p.1 ^ 2 - p.2 ^ 2

/-- The boost to the frame that moves with velocity `v`:
`t' = γ (t - v x / c²)`, `x' = γ (x - v t)`. -/
noncomputable def boost (c v : ℝ) : ℝ × ℝ →ₗ[ℝ] ℝ × ℝ where
  toFun p := (gamma c v * (p.1 - v * p.2 / c ^ 2), gamma c v * (p.2 - v * p.1))
  map_add' p q := by ext <;> simp <;> ring
  map_smul' r p := by ext <;> simp <;> ring

theorem boost_apply (c v t x : ℝ) :
    boost c v (t, x) = (gamma c v * (t - v * x / c ^ 2), gamma c v * (x - v * t)) := rfl

variable {c : ℝ}

theorem sq_lt (hc : 0 < c) {v : ℝ} (hv : |v| < c) : v ^ 2 < c ^ 2 := by
  rw [← sq_abs]; gcongr

theorem gammaSq_pos (hc : 0 < c) {s : ℝ} (hs : s < c ^ 2) :
    0 < gammaSq c s ∧ gammaSq c s ^ 2 * (c ^ 2 - s) = c ^ 2 := by
  have h : 0 < 1 - s / c ^ 2 := by rw [sub_pos, div_lt_one (by positivity)]; exact hs
  refine ⟨by unfold gammaSq; positivity, ?_⟩
  rw [gammaSq, div_pow, sq_sqrt h.le]
  have h2 : c ^ 2 - s ≠ 0 := by linarith
  field_simp

/-- Entry 14, boosts preserve the interval. -/
theorem interval_boost (hc : 0 < c) {v : ℝ} (hv : |v| < c) (p : ℝ × ℝ) :
    interval c (boost c v p) = interval c p := by
  obtain ⟨-, h⟩ := gammaSq_pos hc (sq_lt hc hv)
  simp only [interval, boost, gamma, LinearMap.coe_mk, AddHom.coe_mk]
  field_simp
  linear_combination (c ^ 2 * p.1 ^ 2 - p.2 ^ 2) * h

/-- Entry 14, **the Lorentz transformations of 1+1 space-time**: a linear map preserves the interval
`c² t² - x²` if and only if it is a boost of velocity `v`, `|v| < c`, followed by a possible reversal of
time and of space. -/
theorem preserves_interval_iff (hc : 0 < c) (L : ℝ × ℝ →ₗ[ℝ] ℝ × ℝ) :
    (∀ p, interval c (L p) = interval c p) ↔
      ∃ v ε₁ ε₂ : ℝ, |v| < c ∧ (ε₁ = 1 ∨ ε₁ = -1) ∧ (ε₂ = 1 ∨ ε₂ = -1) ∧
        ∀ p, L p = (ε₁ * (boost c v p).1, ε₂ * (boost c v p).2) := by
  constructor
  · intro h
    obtain ⟨⟨p, q⟩, hL1⟩ : ∃ z, L (1, 0) = z := ⟨_, rfl⟩
    obtain ⟨⟨r, s⟩, hL2⟩ : ∃ z, L (0, 1) = z := ⟨_, rfl⟩
    have hL : ∀ t x, L (t, x) = (t * p + x * r, t * q + x * s) := fun t x => by
      have : ((t, x) : ℝ × ℝ) = t • (1, 0) + x • (0, 1) := by simp
      rw [this, map_add, map_smul, map_smul, hL1, hL2]; simp
    have e1 := h (1, 0)
    have e2 := h (0, 1)
    have e3 := h (1, 1)
    simp only [hL, interval] at e1 e2 e3
    have f1 : q ^ 2 = c ^ 2 * p ^ 2 - c ^ 2 := by linear_combination -e1
    have f2 : s ^ 2 = c ^ 2 * r ^ 2 + 1 := by linear_combination -e2
    have f3 : q * s = c ^ 2 * (p * r) := by linear_combination (e1 + e2 - e3) / 2
    have f4 : p ^ 2 = c ^ 2 * r ^ 2 + 1 := by
      have : c ^ 2 * (p ^ 2 - (c ^ 2 * r ^ 2 + 1)) = 0 := by
        have h4 : (q * s) ^ 2 = (c ^ 2 * (p * r)) ^ 2 := by rw [f3]
        rw [mul_pow, f1, f2] at h4
        linear_combination h4
      have h5 := (mul_eq_zero.1 this).resolve_left (by positivity)
      linarith
    have hp : p ≠ 0 := by rintro rfl; nlinarith [sq_nonneg (c * r)]
    have hs : s ^ 2 = p ^ 2 := by rw [f2, f4]
    set v := -(c ^ 2 * r / p) with hv
    have hvp : v * p = -(c ^ 2 * r) := by rw [hv]; field_simp
    have hv2 : p ^ 2 * (c ^ 2 - v ^ 2) = c ^ 2 := by
      linear_combination c ^ 2 * f4 - (v * p - c ^ 2 * r) * hvp
    have hvc : v ^ 2 < c ^ 2 := by
      have h1 : 0 < p ^ 2 := by positivity
      have h2 : 0 < p ^ 2 * (c ^ 2 - v ^ 2) := by rw [hv2]; positivity
      linarith [(mul_pos_iff_of_pos_left h1).1 h2]
    obtain ⟨g0, g1⟩ := gammaSq_pos hc hvc
    have hγ : gamma c v ^ 2 = p ^ 2 := by
      have : c ^ 2 - v ^ 2 ≠ 0 := by linarith
      exact mul_right_cancel₀ this (g1.trans hv2.symm)
    have hγ0 : gamma c v ≠ 0 := g0.ne'
    have hsign : ∀ y : ℝ, y ^ 2 = p ^ 2 → ∃ ε : ℝ, (ε = 1 ∨ ε = -1) ∧ y = ε * gamma c v := fun y hy => by
      rcases sq_eq_sq_iff_eq_or_eq_neg.1 (hy.trans hγ.symm) with h | h
      exacts [⟨1, .inl rfl, by rw [h]; ring⟩, ⟨-1, .inr rfl, by rw [h]; ring⟩]
    obtain ⟨ε₁, he₁, h1⟩ := hsign p rfl
    obtain ⟨ε₂, he₂, h2⟩ := hsign s hs
    have hs0 : s ≠ 0 := by rintro rfl; exact hp (by simpa using hs.symm)
    have hq : q = -v * s := by
      apply mul_right_cancel₀ hs0
      apply mul_right_cancel₀ hp
      linear_combination p * f3 + p * v * hs + p ^ 2 * hvp
    have hr : r = -(v * p) / c ^ 2 := by rw [hvp]; field_simp
    refine ⟨v, ε₁, ε₂, abs_lt_of_sq_lt_sq hvc hc.le, he₁, he₂, fun ⟨t, x⟩ => ?_⟩
    rw [hL, boost_apply]
    ext
    · simp only; rw [hr, h1]; ring
    · simp only; rw [hq, h2]; ring
  · rintro ⟨v, ε₁, ε₂, hv, h1, h2, h⟩ p
    rw [← interval_boost hc hv p, h]
    have h1 : ε₁ ^ 2 = 1 := by rcases h1 with h | h <;> rw [h] <;> norm_num
    have h2 : ε₂ ^ 2 = 1 := by rcases h2 with h | h <;> rw [h] <;> norm_num
    simp only [interval, mul_pow, h1, h2, one_mul]

/-- Relativistic composition of collinear velocities. -/
noncomputable def addVel (c u v : ℝ) : ℝ := (u + v) / (1 + u * v / c ^ 2)

theorem one_add_pos (hc : 0 < c) {u v : ℝ} (hu : |u| < c) (hv : |v| < c) : 0 < 1 + u * v / c ^ 2 := by
  have h : |u * v| < c * c := by rw [abs_mul]; gcongr
  have h1 : -(c ^ 2) < u * v := by rw [sq]; exact (abs_lt.1 h).1
  have : -1 < u * v / c ^ 2 := by rw [lt_div_iff₀ (by positivity)]; linarith
  linarith

/-- Entry 14, the composition of velocities smaller than `c` is smaller than `c`. -/
theorem abs_addVel_lt (hc : 0 < c) {u v : ℝ} (hu : |u| < c) (hv : |v| < c) : |addVel c u v| < c := by
  have h0 := one_add_pos hc hu hv
  have hu := abs_lt.1 hu
  have hv := abs_lt.1 hv
  have e : c * (1 + u * v / c ^ 2) = (c ^ 2 + u * v) / c := by field_simp
  rw [addVel, abs_div, abs_of_pos h0, div_lt_iff₀ h0, e, lt_div_iff₀ hc]
  rcases abs_cases (u + v) with ⟨h, -⟩ | ⟨h, -⟩ <;> rw [h]
  · nlinarith [mul_pos (sub_pos.2 hu.2) (sub_pos.2 hv.2)]
  · nlinarith [mul_pos (neg_lt_iff_pos_add.1 hu.1) (neg_lt_iff_pos_add.1 hv.1)]

/-- Entry 14, **composition of velocities**: the boosts of velocities `u` and `v` along the same axis
compose to the boost of velocity `(u + v) / (1 + u v / c²)`, which is again smaller than `c`. -/
theorem boost_comp (hc : 0 < c) {u v : ℝ} (hu : |u| < c) (hv : |v| < c) :
    boost c u ∘ₗ boost c v = boost c (addVel c u v) ∧ |addVel c u v| < c := by
  refine ⟨?_, abs_addVel_lt hc hu hv⟩
  have h0 := one_add_pos hc hu hv
  obtain ⟨a0, a1⟩ := gammaSq_pos hc (sq_lt hc hu)
  obtain ⟨b0, b1⟩ := gammaSq_pos hc (sq_lt hc hv)
  have hwlt := sq_lt hc (abs_addVel_lt hc hu hv)
  obtain ⟨w0, w1⟩ := gammaSq_pos hc hwlt
  change 0 < gamma c u at a0
  change 0 < gamma c v at b0
  change 0 < gamma c (addVel c u v) at w0
  change gamma c u ^ 2 * _ = _ at a1
  change gamma c v ^ 2 * _ = _ at b1
  change gamma c (addVel c u v) ^ 2 * _ = _ at w1
  have hw : addVel c u v * (1 + u * v / c ^ 2) = u + v := by
    rw [addVel, div_mul_cancel₀ _ h0.ne']
  set w := addVel c u v with hwd
  have hγ : gamma c w = gamma c u * gamma c v * (1 + u * v / c ^ 2) := by
    rw [← sq_eq_sq₀ w0.le (by positivity)]
    have : c ^ 2 - w ^ 2 ≠ 0 := by linarith
    apply mul_right_cancel₀ this
    rw [w1]
    have h3 : (1 + u * v / c ^ 2) ^ 2 * (c ^ 2 - w ^ 2) = (c ^ 2 - u ^ 2) * (c ^ 2 - v ^ 2) / c ^ 2 := by
      have : (1 + u * v / c ^ 2) ^ 2 * (c ^ 2 - w ^ 2) =
        (1 + u * v / c ^ 2) ^ 2 * c ^ 2 - (w * (1 + u * v / c ^ 2)) ^ 2 := by ring
      rw [this, hw]; field_simp; ring
    calc c ^ 2 = (gamma c u ^ 2 * (c ^ 2 - u ^ 2)) * (gamma c v ^ 2 * (c ^ 2 - v ^ 2)) / c ^ 2 := by
          rw [a1, b1]; field_simp
      _ = gamma c u ^ 2 * gamma c v ^ 2 * ((1 + u * v / c ^ 2) ^ 2 * (c ^ 2 - w ^ 2)) := by
          rw [h3]; ring
      _ = _ := by ring
  have hγw : gamma c w * w = gamma c u * gamma c v * (u + v) := by rw [hγ, mul_assoc, mul_comm _ w, hw]
  refine LinearMap.ext fun ⟨t, x⟩ => ?_
  rw [LinearMap.comp_apply, boost_apply, boost_apply, boost_apply]
  ext
  · simp only
    linear_combination (-t) * hγ + x / c ^ 2 * hγw
  · simp only
    linear_combination (-x) * hγ + t * hγw

/-- Entry 14, velocities seen from two frames: a point that moves with velocity `u` in the frame of
velocity `v` moves with velocity `(u + v) / (1 + u v / c²)` in the original frame. -/
theorem velocity_addition (hc : 0 < c) {u v : ℝ} (hu : |u| < c) (hv : |v| < c) {t x : ℝ}
    (h : (boost c v (t, x)).2 = u * (boost c v (t, x)).1) : x = addVel c u v * t := by
  have h0 := one_add_pos hc hu hv
  have g0 : 0 < gamma c v := (gammaSq_pos hc (sq_lt hc hv)).1
  rw [boost_apply] at h
  have h1 : x - v * t = u * (t - v * x / c ^ 2) :=
    mul_left_cancel₀ g0.ne' (by simp only at h; linear_combination h)
  rw [addVel, div_mul_eq_mul_div, eq_div_iff h0.ne']
  linear_combination h1

/-- Entry 14, **time dilation**: for a clock at rest in the frame of velocity `v` (its events have
`x = v t`), the time `t'` it shows and the time `t` of the original frame are related by `t = γ t'`. In
particular `t'` is `√(1 - v² / c²) t`, and the clock runs slow. -/
theorem time_dilation (hc : 0 < c) {v : ℝ} (hv : |v| < c) (t : ℝ) :
    (boost c v (t, v * t)).2 = 0 ∧ t = gamma c v * (boost c v (t, v * t)).1 ∧
      (boost c v (t, v * t)).1 = √(1 - v ^ 2 / c ^ 2) * t ∧ 1 ≤ gamma c v := by
  obtain ⟨g0, g1⟩ := gammaSq_pos hc (sq_lt hc hv)
  change 0 < gamma c v at g0
  change gamma c v ^ 2 * _ = _ at g1
  have hdil : t = gamma c v * (boost c v (t, v * t)).1 := by
    rw [boost_apply]; simp only
    field_simp
    linear_combination (-t) * g1
  have hs : √(1 - v ^ 2 / c ^ 2) * gamma c v = 1 := by
    have : gamma c v = 1 / √(1 - v ^ 2 / c ^ 2) := rfl
    have h2 : √(1 - v ^ 2 / c ^ 2) ≠ 0 := fun h => by rw [this, h] at g0; simp at g0
    rw [this, mul_one_div_cancel h2]
  refine ⟨by simp [boost_apply], hdil, ?_, ?_⟩
  · conv_rhs => rw [hdil, ← mul_assoc, hs, one_mul]
  · by_contra hlt
    push Not at hlt
    have h1 : gamma c v ^ 2 < 1 := by nlinarith
    have h2 : 0 < c ^ 2 - v ^ 2 := by linarith [sq_lt hc hv]
    nlinarith [sq_nonneg v, mul_lt_mul_of_pos_right h1 h2]

section Space

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

open scoped InnerProductSpace

/-- The boost of velocity `v ∈ E` on the space-time `ℝ × E`, for `E = ℝ³` in the usual case:
`t' = γ (t - v · x / c²)` and `x' = x + (γ² / (c² (γ + 1)) (v · x) - γ t) v`. The coefficient
`γ² / (c² (γ + 1))` is `(γ - 1) / |v|²` when `v ≠ 0`, see `boostE_coeff`. -/
noncomputable def boostE (c : ℝ) (v : E) : ℝ × E →ₗ[ℝ] ℝ × E where
  toFun p := (gamma c ‖v‖ * (p.1 - ⟪v, p.2⟫_ℝ / c ^ 2),
    p.2 + (gamma c ‖v‖ ^ 2 / (c ^ 2 * (gamma c ‖v‖ + 1)) * ⟪v, p.2⟫_ℝ - gamma c ‖v‖ * p.1) • v)
  map_add' p q := by
    ext
    · simp [inner_add_right]; ring
    · simp only [Prod.snd_add, Prod.fst_add, inner_add_right]; module
  map_smul' r p := by
    ext
    · simp [inner_smul_right]; ring
    · simp only [Prod.smul_snd, Prod.smul_fst, inner_smul_right, RingHom.id_apply, smul_eq_mul]; module

theorem boostE_coeff (hc : 0 < c) {v : E} (hv : ‖v‖ < c) (hv0 : v ≠ 0) :
    gamma c ‖v‖ ^ 2 / (c ^ 2 * (gamma c ‖v‖ + 1)) = (gamma c ‖v‖ - 1) / ‖v‖ ^ 2 := by
  obtain ⟨g0, g1⟩ := gammaSq_pos hc (sq_lt hc (v := ‖v‖) (by rwa [abs_norm]))
  change 0 < gamma c ‖v‖ at g0
  change gamma c ‖v‖ ^ 2 * _ = _ at g1
  have : 0 < ‖v‖ := norm_pos_iff.2 hv0
  rw [div_eq_div_iff (by positivity) (by positivity)]
  linear_combination -g1

/-- Entry 14, **boosts of 1+3 space-time preserve the interval** `c² t² - |x|²`, in any direction and in
fact in any number of space dimensions. -/
theorem interval_boostE (hc : 0 < c) {v : E} (hv : ‖v‖ < c) (p : ℝ × E) :
    c ^ 2 * (boostE c v p).1 ^ 2 - ‖(boostE c v p).2‖ ^ 2 = c ^ 2 * p.1 ^ 2 - ‖p.2‖ ^ 2 := by
  obtain ⟨g0, g1⟩ := gammaSq_pos hc (sq_lt hc (v := ‖v‖) (by rwa [abs_norm]))
  change 0 < gamma c ‖v‖ at g0
  change gamma c ‖v‖ ^ 2 * _ = _ at g1
  simp only [boostE, LinearMap.coe_mk, AddHom.coe_mk]
  rw [norm_add_sq_real, norm_smul, inner_smul_right, real_inner_comm v, mul_pow, mul_pow,
    Real.norm_eq_abs, sq_abs]
  set γ := gamma c ‖v‖
  set s := ⟪v, p.2⟫_ℝ
  have e : ‖v‖ ^ 2 = c ^ 2 - c ^ 2 / γ ^ 2 := by field_simp; linear_combination -g1
  rw [e]
  have : γ + 1 ≠ 0 := by positivity
  field_simp
  ring

end Space

end Discipline.Lorentz
