import Mathlib.AlgebraicGeometry.EllipticCurve.Affine.Point
import Mathlib.GroupTheory.OrderOfElement
import Mathlib.Data.Rat.Lemmas
import Mathlib.Tactic

/-! # The Nagell–Lutz theorem

The points of `y² = x³ + a x + b` whose coordinates are not `p`-integral form a group with the filtration by
the powers of `p` that divide `t = x / y`. Modulo higher powers of `p` the function `t` is additive, so this
group has no torsion. -/

open WeierstrassCurve WeierstrassCurve.Affine

namespace Thousand.Number2NagellLutz

section divisibility

/-- `q` is divisible by `p ^ k` in the local ring at `p`. -/
def D (p k : ℕ) (q : ℚ) : Prop := ∃ u v : ℤ, ¬(p : ℤ) ∣ v ∧ q * v = p ^ k * u

variable {p : ℕ} {k l : ℕ} {q r : ℚ}

theorem D.ne_zero {v : ℤ} (h : ¬(p : ℤ) ∣ v) : (v : ℚ) ≠ 0 := by
  rintro h'
  exact h (by rw [Int.cast_eq_zero.1 h']; exact dvd_zero _)

theorem D.mono (h : D p k q) (hl : l ≤ k) : D p l q := by
  obtain ⟨u, v, hv, h⟩ := h
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hl
  exact ⟨p ^ m * u, v, hv, by rw [h]; push_cast; ring⟩

theorem D.int [hp : Fact p.Prime] (n : ℤ) : D p 0 n :=
  ⟨n, 1, fun h => hp.out.one_lt.ne' (by exact_mod_cast Int.eq_one_of_dvd_one (by positivity) h), by simp⟩

theorem D.zero [hp : Fact p.Prime] : D p k 0 :=
  ⟨0, 1, fun h => hp.out.one_lt.ne' (by exact_mod_cast Int.eq_one_of_dvd_one (by positivity) h), by simp⟩

theorem D.neg (h : D p k q) : D p k (-q) := by
  obtain ⟨u, v, hv, h⟩ := h
  exact ⟨-u, v, hv, by push_cast; linear_combination -h⟩

variable [hp : Fact p.Prime]

theorem not_dvd_mul {v w : ℤ} (hv : ¬(p : ℤ) ∣ v) (hw : ¬(p : ℤ) ∣ w) : ¬(p : ℤ) ∣ v * w := fun h =>
  ((Nat.prime_iff_prime_int.1 hp.out).dvd_or_dvd h).elim hv hw

theorem D.add (h : D p k q) (h' : D p k r) : D p k (q + r) := by
  obtain ⟨u, v, hv, h⟩ := h
  obtain ⟨u', v', hv', h'⟩ := h'
  exact ⟨u * v' + u' * v, v * v', not_dvd_mul hv hv', by push_cast; linear_combination v' * h + v * h'⟩

theorem D.sub (h : D p k q) (h' : D p k r) : D p k (q - r) := by
  rw [sub_eq_add_neg]; exact h.add h'.neg

theorem D.mul (h : D p k q) (h' : D p l r) : D p (k + l) (q * r) := by
  obtain ⟨u, v, hv, h⟩ := h
  obtain ⟨u', v', hv', h'⟩ := h'
  refine ⟨u * u', v * v', not_dvd_mul hv hv', ?_⟩
  push_cast
  calc q * r * (v * v') = (q * v) * (r * v') := by ring
    _ = _ := by rw [h, h']; ring

/-- Units of the local ring. -/
theorem D.unit {u : ℚ} (hu : D p 1 (u - 1)) : u ≠ 0 ∧ D p 0 (1 / u) := by
  obtain ⟨m, v, hv, h⟩ := hu
  have h1 : u * v = v + p * m := by linear_combination h
  have h2 : ¬(p : ℤ) ∣ v + p * m := fun h => hv ((Int.dvd_add_left (dvd_mul_right _ _)).1 h)
  have h3 : ((v : ℚ) + p * m) ≠ 0 := by exact_mod_cast D.ne_zero h2
  have hu0 : u ≠ 0 := by rintro rfl; rw [zero_mul] at h1; exact h3 h1.symm
  refine ⟨hu0, v, v + p * m, h2, ?_⟩
  push_cast
  rw [← h1]; field_simp

theorem D.div_unit {u : ℚ} (h : D p k q) (hu : D p 1 (u - 1)) : D p k (q / u) := by
  have := h.mul (D.unit hu).2
  rwa [mul_one_div] at this

/-- A number is integral at `p` or its inverse is divisible by `p`. -/
theorem D.or (hq : q ≠ 0) : D p 0 q ∨ D p 1 (1 / q) := by
  by_cases h : (p : ℤ) ∣ q.den
  · right
    obtain ⟨m, hm⟩ := h
    refine ⟨m, q.num, fun h' => ?_, ?_⟩
    · have h1 := Nat.dvd_gcd (Int.natCast_dvd.1 h') (Int.natCast_dvd_natCast.1 (Dvd.intro m hm.symm))
      rw [q.reduced.gcd_eq_one] at h1
      exact hp.out.one_lt.ne' (Nat.dvd_one.1 h1)
    · have h1 : q * q.den = q.num := Rat.mul_den_eq_num q
      have h2 : (q.den : ℚ) = p * m := by exact_mod_cast hm
      rw [← h1, h2]; field_simp
  · exact .inl ⟨q.num, q.den, h, by simpa using Rat.mul_den_eq_num q⟩

theorem D.of_sq (h : D p 1 (q ^ 2)) : D p 1 q := by
  rcases eq_or_ne q 0 with rfl | hq
  · exact D.zero
  have hP := Nat.prime_iff_prime_int.1 hp.out
  rcases D.or (p := p) (inv_ne_zero hq) with h1 | h1
  · -- `1 = q² · q⁻¹ · q⁻¹` is not divisible by `p`
    exfalso
    have h2 := (h.mul h1).mul h1
    rw [show q ^ 2 * q⁻¹ * q⁻¹ = 1 by field_simp] at h2
    obtain ⟨u, v, hv, h2⟩ := h2
    refine hv ⟨u, ?_⟩
    have : (v : ℚ) = p * u := by linear_combination h2
    exact_mod_cast this
  · rwa [one_div, inv_inv] at h1

theorem D.eq_zero (h : ∀ k, D p k q) : q = 0 := by
  have hP := Nat.prime_iff_prime_int.1 hp.out
  have h1 (k : ℕ) : (p : ℤ) ^ k ∣ q.num := by
    obtain ⟨u, v, hv, h⟩ := h k
    have h2 : q * q.den = q.num := Rat.mul_den_eq_num q
    have h3 : q.num * v = p ^ k * (u * q.den) := by
      have : (q.num : ℚ) * v = p ^ k * (u * q.den) := by rw [← h2]; linear_combination (q.den : ℚ) * h
      exact_mod_cast this
    exact hP.pow_dvd_of_dvd_mul_right k hv ⟨_, h3⟩
  by_contra hq
  have h2 := Int.le_of_dvd (abs_pos.2 (Rat.num_ne_zero.2 hq)) ((dvd_abs _ _).2 (h1 q.num.natAbs))
  have h3 : q.num.natAbs < p ^ q.num.natAbs := Nat.lt_pow_self hp.out.one_lt
  have h4 : (q.num.natAbs : ℤ) < (p : ℤ) ^ q.num.natAbs := by exact_mod_cast h3
  rw [Int.natCast_natAbs] at h4
  omega

/-- Division by a prime number. -/
theorem D.of_prime_mul {m : ℕ} (hm : m.Prime) (h : D p (k + 1) (m * q)) : D p k q := by
  obtain ⟨u, v, hv, h⟩ := h
  by_cases hmp : m = p
  · subst hmp
    have hm0 : (m : ℚ) ≠ 0 := by exact_mod_cast hm.ne_zero
    refine ⟨u, v, hv, mul_left_cancel₀ hm0 ?_⟩
    linear_combination h
  · refine ⟨p * u, m * v, not_dvd_mul (fun h' => hmp ?_) hv, ?_⟩
    · exact ((Nat.prime_dvd_prime_iff_eq hp.out hm).1 (Int.natCast_dvd_natCast.1 h')).symm
    · push_cast; linear_combination h

end divisibility

/-- A number which is integral at all primes is an integer. -/
theorem exists_int {q : ℚ} (h : ∀ p : ℕ, p.Prime → D p 0 q) : ∃ n : ℤ, q = n := by
  refine ⟨q.num, ?_⟩
  by_contra hq
  have hd : q.den ≠ 1 := fun h => hq (Rat.den_eq_one_iff q |>.1 h).symm
  obtain ⟨p, hp, hpd⟩ := Nat.exists_prime_and_dvd hd
  obtain ⟨u, v, hv, h1⟩ := h p hp
  have h2 : q * q.den = q.num := Rat.mul_den_eq_num q
  have h3 : q.num * v = q.den * u := by
    have : (q.num : ℚ) * v = q.den * u := by rw [← h2]; linear_combination (q.den : ℚ) * h1
    exact_mod_cast this
  have hP := Nat.prime_iff_prime_int.1 hp
  rcases hP.dvd_or_dvd (h3 ▸ (Int.natCast_dvd_natCast.2 hpd).mul_right u) with h4 | h4
  · have h5 := Nat.dvd_gcd (Int.natCast_dvd.1 h4) hpd
    rw [q.reduced.gcd_eq_one] at h5
    exact hp.one_lt.ne' (Nat.dvd_one.1 h5)
  · exact hv h4

section chords

variable {p : ℕ} [hp : Fact p.Prime] {a b : ℤ} {n : ℕ}

/-- The computation with the line through two points near infinity. -/
theorem third_point (hn : 1 ≤ n) {x₁ y₁ x₂ y₂ l : ℚ} (h₁ : y₁ ^ 2 = x₁ ^ 3 + a * x₁ + b)
    (h₂ : y₂ ^ 2 = x₂ ^ 3 + a * x₂ + b) (hy₁ : y₁ ≠ 0) (hy₂ : y₂ ≠ 0)
    (ht₁ : D p n (x₁ / y₁)) (ht₂ : D p n (x₂ / y₂)) (hs₁ : D p (3 * n) (1 / y₁)) (hs₂ : D p (3 * n) (1 / y₂))
    (hl : (x₁ ≠ x₂ ∧ l * (x₁ - x₂) = y₁ - y₂) ∨ (x₁ = x₂ ∧ y₁ = y₂ ∧ l * (2 * y₁) = 3 * x₁ ^ 2 + a))
    {x₃ y₃ : ℚ} (hx₃ : x₃ = l ^ 2 - x₁ - x₂) (hy₃ : y₃ = l * (x₃ - x₁) + y₁) :
    y₃ ≠ 0 ∧ D p n (x₃ / y₃) ∧ D p (3 * n) (1 / y₃) ∧ D p (5 * n) (x₁ / y₁ + x₂ / y₂ + x₃ / y₃) := by
  have ha : D p 0 (a : ℚ) := D.int a
  have hb : D p 0 (b : ℚ) := D.int b
  have H1 : l * (y₁ + y₂) = x₁ ^ 2 + x₁ * x₂ + x₂ ^ 2 + a := by
    rcases hl with ⟨hx, hl⟩ | ⟨rfl, rfl, hl⟩
    · refine mul_right_cancel₀ (sub_ne_zero.2 hx) ?_
      linear_combination (y₁ + y₂) * hl + h₁ - h₂
    · linear_combination hl
  have H2 : y₂ = y₁ + l * (x₂ - x₁) := by
    rcases hl with ⟨hx, hl⟩ | ⟨rfl, rfl, hl⟩
    · linear_combination hl
    · ring
  obtain ⟨m, hm⟩ : ∃ m, m = y₁ - l * x₁ := ⟨_, rfl⟩
  obtain ⟨t₁, et₁⟩ : ∃ t, t = x₁ / y₁ := ⟨_, rfl⟩
  obtain ⟨t₂, et₂⟩ : ∃ t, t = x₂ / y₂ := ⟨_, rfl⟩
  obtain ⟨s₁, es₁⟩ : ∃ t, t = 1 / y₁ := ⟨_, rfl⟩
  obtain ⟨s₂, es₂⟩ : ∃ t, t = 1 / y₂ := ⟨_, rfl⟩
  have c₁ : s₁ = t₁ ^ 3 + a * t₁ * s₁ ^ 2 + b * s₁ ^ 3 := by
    rw [et₁, es₁]; field_simp; linear_combination h₁
  have c₂ : s₂ = t₂ ^ 3 + a * t₂ * s₂ ^ 2 + b * s₂ ^ 3 := by
    rw [et₂, es₂]; field_simp; linear_combination h₂
  have l₁ : l * t₁ + m * s₁ = 1 := by rw [et₁, es₁, hm]; field_simp; ring
  have l₂ : l * t₂ + m * s₂ = 1 := by
    rw [et₂, es₂, hm]; field_simp; linear_combination -H2
  rw [← et₁] at ht₁
  rw [← et₂] at ht₂
  rw [← es₁] at hs₁
  rw [← es₂] at hs₂
  rw [← et₁, ← et₂]
  obtain ⟨den, hden⟩ : ∃ d, d = 1 - a * t₁ * (s₁ + s₂) - b * (s₁ ^ 2 + s₁ * s₂ + s₂ ^ 2) := ⟨_, rfl⟩
  obtain ⟨num, hnum⟩ : ∃ d, d = t₁ ^ 2 + t₁ * t₂ + t₂ ^ 2 + a * s₂ ^ 2 := ⟨_, rfl⟩
  have hden' : D p 1 (den - 1) := by
    have h1 : D p 1 (a * t₁ * (s₁ + s₂)) := ((ha.mul ht₁).mul (hs₁.add hs₂)).mono (by omega)
    have h2 : D p 1 (b * (s₁ ^ 2 + s₁ * s₂ + s₂ ^ 2)) := by
      rw [pow_two, pow_two]
      exact (hb.mul (((hs₁.mul hs₁).add (hs₁.mul hs₂)).add (hs₂.mul hs₂))).mono (by omega)
    rw [hden, show (1 : ℚ) - a * t₁ * (s₁ + s₂) - b * (s₁ ^ 2 + s₁ * s₂ + s₂ ^ 2) - 1 =
      -(a * t₁ * (s₁ + s₂)) - b * (s₁ ^ 2 + s₁ * s₂ + s₂ ^ 2) by ring]
    exact h1.neg.sub h2
  have hnum' : D p (2 * n) num := by
    have h1 : D p (2 * n) (a * s₂ ^ 2) := by rw [pow_two]; exact (ha.mul (hs₂.mul hs₂)).mono (by omega)
    have h2 : D p (2 * n) (t₁ ^ 2 + t₁ * t₂ + t₂ ^ 2) := by
      rw [pow_two, pow_two]; exact (((ht₁.mul ht₁).add (ht₁.mul ht₂)).add (ht₂.mul ht₂)).mono (by omega)
    rw [hnum]; exact h2.add h1
  have hd0 := (D.unit hden').1
  have key : (s₁ - s₂) * den = (t₁ - t₂) * num := by rw [hden, hnum]; linear_combination c₁ - c₂
  have slope : -l * den = m * num := by
    rcases hl with ⟨hx, hl⟩ | ⟨rfl, rfl, hl⟩
    · have ht : t₁ ≠ t₂ := by
        intro ht
        rw [ht, sub_self, zero_mul] at key
        have h3 := sub_eq_zero.1 ((mul_eq_zero.1 key).resolve_right hd0)
        refine hx ?_
        have h4 : y₁ = y₂ := by rw [es₁, es₂] at h3; field_simp at h3; exact h3.symm
        rw [et₁, et₂, h4] at ht
        field_simp at ht; exact ht
      refine mul_right_cancel₀ (sub_ne_zero.2 ht) ?_
      linear_combination m * key - den * (l₁ - l₂)
    · rw [hden, hnum, hm, et₁, et₂, es₁, es₂]
      have hl' : l = (3 * x₁ ^ 2 + a) / (2 * y₁) := by field_simp; linear_combination hl
      rw [hl']; field_simp
      linear_combination (-3 * (3 * x₁ ^ 2 + a)) * h₁
  have hm0 : m ≠ 0 := by
    rintro rfl
    rw [zero_mul] at slope
    have hl0 : l = 0 := by simpa using (mul_eq_zero.1 slope).resolve_right hd0
    rw [hl0] at l₁; simp at l₁
  obtain ⟨α, hα⟩ : ∃ α, α = -l / m := ⟨_, rfl⟩
  obtain ⟨β, hβ⟩ : ∃ β, β = 1 / m := ⟨_, rfl⟩
  have hα' : D p (2 * n) α := by
    have : α = num / den := by rw [hα, div_eq_div_iff hm0 hd0]; linear_combination slope
    rw [this]; exact hnum'.div_unit hden'
  have hβ' : D p (3 * n) β := by
    have : β = s₁ - α * t₁ := by rw [hα, hβ]; field_simp; linear_combination -l₁
    rw [this]; exact hs₁.sub ((hα'.mul ht₁).mono (by omega))
  obtain ⟨w, hw⟩ : ∃ w, w = 1 + a * α ^ 2 + b * α ^ 3 := ⟨_, rfl⟩
  have hw' : D p 1 (w - 1) := by
    have h1 : D p 1 (a * α ^ 2) := by rw [pow_two]; exact (ha.mul (hα'.mul hα')).mono (by omega)
    have h2 : D p 1 (b * α ^ 3) := by
      rw [pow_succ, pow_two]; exact (hb.mul ((hα'.mul hα').mul hα')).mono (by omega)
    rw [hw, show (1 : ℚ) + a * α ^ 2 + b * α ^ 3 - 1 = a * α ^ 2 + b * α ^ 3 by ring]; exact h1.add h2
  have hw0 := (D.unit hw').1
  have e₁ : y₁ = l * x₁ + m := by rw [hm]; ring
  have e₂ : y₂ = l * x₂ + m := by rw [hm, H2]; ring
  have e₃ : y₃ = l * x₃ + m := by rw [hm, hy₃]; ring
  have v₁ : x₁ + x₂ + x₃ = l ^ 2 := by rw [hx₃]; ring
  have v₂ : x₁ * x₂ + x₁ * x₃ + x₂ * x₃ = a - 2 * l * m := by
    rw [hx₃, hm]; linear_combination H1 - l * H2
  have v₃ : x₁ * x₂ * x₃ = m ^ 2 - b := by
    rw [e₁] at h₁
    linear_combination x₁ * v₂ - x₁ ^ 2 * v₁ - h₁
  have hD : y₁ * y₂ * y₃ = m ^ 3 * w := by
    have : m ^ 3 * w = m ^ 3 + a * l ^ 2 * m - b * l ^ 3 := by rw [hw, hα]; field_simp; ring
    rw [this, e₁, e₂, e₃]
    linear_combination l * m ^ 2 * v₁ + l ^ 2 * m * v₂ + l ^ 3 * v₃
  have hy0 : y₃ ≠ 0 := right_ne_zero_of_mul (hD ▸ mul_ne_zero (pow_ne_zero 3 hm0) hw0)
  have hsum : t₁ + t₂ + x₃ / y₃ = -(2 * a * (α * β) + 3 * b * (α * α * β)) / w := by
    have h1 : (t₁ + t₂ + x₃ / y₃) * (y₁ * y₂ * y₃) = x₁ * y₂ * y₃ + x₂ * y₁ * y₃ + x₃ * y₁ * y₂ := by
      rw [et₁, et₂]; field_simp
    have h2 : x₁ * y₂ * y₃ + x₂ * y₁ * y₃ + x₃ * y₁ * y₂ = 2 * a * l * m - 3 * b * l ^ 2 := by
      rw [e₁, e₂, e₃]
      linear_combination m ^ 2 * v₁ + 2 * l * m * v₂ + 3 * l ^ 2 * v₃
    rw [hD, h2] at h1
    rw [eq_div_iff hw0]
    refine mul_right_cancel₀ (pow_ne_zero 3 hm0) ?_
    rw [hα, hβ]
    have h3 : -(2 * a * (-l / m * (1 / m)) + 3 * b * (-l / m * (-l / m) * (1 / m))) * m ^ 3 =
        2 * a * l * m - 3 * b * l ^ 2 := by field_simp; ring
    rw [h3]; linear_combination h1
  have hsum' : D p (5 * n) (t₁ + t₂ + x₃ / y₃) := by
    rw [hsum]
    refine D.div_unit (D.neg ?_) hw'
    have h2 : D p 0 (2 * a : ℚ) := by exact_mod_cast D.int (p := p) (2 * a)
    have h3 : D p 0 (3 * b : ℚ) := by exact_mod_cast D.int (p := p) (3 * b)
    exact ((h2.mul (hα'.mul hβ')).mono (by omega)).add ((h3.mul ((hα'.mul hα').mul hβ')).mono (by omega))
  have ht₃ : D p n (x₃ / y₃) := by
    have := (hsum'.mono (by omega : n ≤ 5 * n)).sub (ht₁.add ht₂)
    rwa [add_sub_cancel_left] at this
  refine ⟨hy0, ht₃, ?_, hsum'⟩
  have : 1 / y₃ = α * (x₃ / y₃) + β := by
    rw [hα, hβ]; field_simp; linear_combination -e₃
  rw [this]
  exact ((hα'.mul ht₃).mono (by omega)).add hβ'

end chords

section curve

variable (a b : ℤ)

/-- The curve `y² = x³ + a x + b` over the rational numbers. -/
abbrev curve : WeierstrassCurve.Affine ℚ := ⟨0, 0, 0, a, b⟩

variable {a b}

theorem equation {x y : ℚ} (h : (curve a b).Nonsingular x y) : y ^ 2 = x ^ 3 + a * x + b := by
  have := (Affine.equation_iff _ _).1 h.1
  simpa [curve] using this

/-- The function `t = x / y`. -/
def tt : (curve a b).Point → ℚ
  | .zero => 0
  | .some x y _ => x / y

/-- The filtration. -/
def In (p n : ℕ) : (curve a b).Point → Prop
  | .zero => True
  | .some x y _ => y ≠ 0 ∧ D p n (x / y) ∧ D p (3 * n) (1 / y)

variable {p : ℕ} [hp : Fact p.Prime] {n : ℕ}

theorem In.add (hn : 1 ≤ n) {P Q : (curve a b).Point} (hP : In p n P) (hQ : In p n Q) :
    In p n (P + Q) ∧ D p (5 * n) (tt (P + Q) - tt P - tt Q) := by
  match P, Q, hP, hQ with
  | .zero, Q, _, hQ =>
    change In p n (0 + Q) ∧ D p (5 * n) (tt (0 + Q) - 0 - tt Q)
    rw [zero_add]; exact ⟨hQ, by simpa using D.zero⟩
  | .some x y h, .zero, hP, _ =>
    change In p n (.some x y h + 0) ∧ D p (5 * n) (tt (.some x y h + 0) - tt (.some x y h) - 0)
    rw [add_zero]; exact ⟨hP, by simpa using D.zero⟩
  | .some x₁ y₁ h₁, .some x₂ y₂ h₂, ⟨hy₁, ht₁, hs₁⟩, ⟨hy₂, ht₂, hs₂⟩ =>
    have hneg (x y : ℚ) : (curve a b).negY x y = -y := by simp [negY, curve]
    by_cases hxy : x₁ = x₂ ∧ y₁ = (curve a b).negY x₂ y₂
    · rw [Point.add_of_Y_eq hxy.1 hxy.2]
      refine ⟨trivial, ?_⟩
      change D p (5 * n) (0 - x₁ / y₁ - x₂ / y₂)
      rw [hxy.1, hxy.2, hneg, show 0 - x₂ / -y₂ - x₂ / y₂ = 0 by field_simp; ring]
      exact D.zero
    · rw [Point.add_some hxy]
      obtain ⟨l, hl⟩ : ∃ l, l = (curve a b).slope x₁ x₂ y₁ y₂ := ⟨_, rfl⟩
      have e₁ := equation h₁
      have e₂ := equation h₂
      have hslope : (x₁ ≠ x₂ ∧ l * (x₁ - x₂) = y₁ - y₂) ∨
          (x₁ = x₂ ∧ y₁ = y₂ ∧ l * (2 * y₁) = 3 * x₁ ^ 2 + a) := by
        by_cases hx : x₁ = x₂
        · right
          subst hx
          have hy : y₁ ≠ (curve a b).negY x₁ y₂ := fun h => hxy ⟨rfl, h⟩
          have hyy : y₁ = y₂ := Y_eq_of_Y_ne h₁.1 h₂.1 rfl hy
          refine ⟨rfl, hyy, ?_⟩
          rw [hl, slope_of_Y_ne rfl hy, hneg]
          have : y₁ - -y₁ ≠ 0 := by
            rw [sub_neg_eq_add, ← two_mul]; exact mul_ne_zero two_ne_zero hy₁
          simp only [curve]
          field_simp
          ring
        · left
          refine ⟨hx, ?_⟩
          rw [hl, slope_of_X_ne hx, div_mul_cancel₀ _ (sub_ne_zero.2 hx)]
      have hx₃ : (curve a b).addX x₁ x₂ l = l ^ 2 - x₁ - x₂ := by simp [addX, curve]
      have hy₃ : (curve a b).addY x₁ x₂ y₁ l = -(l * ((curve a b).addX x₁ x₂ l - x₁) + y₁) := by
        rw [addY, hneg, negAddY]
      obtain ⟨k1, k2, k3, k4⟩ := third_point hn e₁ e₂ hy₁ hy₂ ht₁ ht₂ hs₁ hs₂ hslope hx₃ rfl
      subst hl
      change (_ ≠ 0 ∧ D p n (_ / _) ∧ D p (3 * n) (1 / _)) ∧ D p (5 * n) (_ / _ - x₁ / y₁ - x₂ / y₂)
      rw [hy₃]
      refine ⟨⟨neg_ne_zero.2 k1, ?_, ?_⟩, ?_⟩
      · rw [div_neg]; exact k2.neg
      · rw [div_neg]; exact k3.neg
      · rw [div_neg, show ∀ u v w : ℚ, -w - u - v = -(u + v + w) by intros; ring]; exact k4.neg

theorem In.nsmul (hn : 1 ≤ n) {P : (curve a b).Point} (hP : In p n P) (m : ℕ) :
    In p n (m • P) ∧ D p (5 * n) (tt (m • P) - m * tt P) := by
  induction m with
  | zero =>
    rw [zero_nsmul]
    refine ⟨trivial, ?_⟩
    change D p (5 * n) (0 - _)
    simpa using D.zero
  | succ m ih =>
    rw [succ_nsmul]
    obtain ⟨h1, h2⟩ := In.add hn ih.1 hP
    refine ⟨h1, ?_⟩
    have := h2.add ih.2
    convert this using 1
    push_cast; ring

/-- There is no torsion near infinity. -/
theorem In.eq_zero {P : (curve a b).Point} (hP : In p 1 P) (hf : IsOfFinAddOrder P) : P = 0 := by
  by_contra hP0
  have hN : addOrderOf P ≠ 1 := fun h => hP0 (AddMonoid.addOrderOf_eq_one_iff.1 h)
  obtain ⟨q, hq, c, hc⟩ := Nat.exists_prime_and_dvd hN
  have hcpos : 0 < c := by
    rcases Nat.eq_zero_or_pos c with rfl | h
    · rw [mul_zero] at hc; exact absurd hc (hf.addOrderOf_pos).ne'
    · exact h
  have hQ := (hP.nsmul le_rfl c).1
  have hQ0 : c • P ≠ 0 := fun h => by
    have h1 := Nat.le_of_dvd hcpos (addOrderOf_dvd_of_nsmul_eq_zero h)
    have h2 := hq.two_le
    rw [hc] at h1; nlinarith
  have hqQ : q • (c • P) = 0 := by rw [← mul_nsmul', ← hc]; exact addOrderOf_nsmul_eq_zero P
  revert hQ hQ0 hqQ
  generalize c • P = Q
  intro hQ hQ0 hqQ
  match Q, hQ, hQ0 with
  | .zero, _, h => exact h rfl
  | .some x y h, hQ, _ =>
    have hy0 := hQ.1
    have he : 1 / y = (x / y) ^ 3 + a * (x / y) * (1 / y) ^ 2 + b * (1 / y) ^ 3 := by
      field_simp; linear_combination equation h
    have hu : 1 / y = (x / y) ^ 3 / (1 - a * (x / y) * (1 / y) - b * (1 / y) ^ 2) ∧
        D p 1 ((1 - a * (x / y) * (1 / y) - b * (1 / y) ^ 2) - 1) := by
      obtain ⟨_, h1, h2⟩ := hQ
      have h3 : D p 1 ((1 - a * (x / y) * (1 / y) - b * (1 / y) ^ 2) - 1) := by
        have h4 := (((D.int (p := p) a).mul h1).mul h2).mono (by omega : 1 ≤ _)
        have h5 := ((D.int (p := p) b).mul (h2.mul h2)).mono (by omega : 1 ≤ _)
        rw [show (1 - a * (x / y) * (1 / y) - b * (1 / y) ^ 2) - 1 =
          -(a * (x / y) * (1 / y)) - b * (1 / y * (1 / y)) by ring]
        exact h4.neg.sub h5
      refine ⟨?_, h3⟩
      rw [eq_div_iff (D.unit h3).1]; linear_combination he
    have hall (k : ℕ) : In p (k + 1) (.some x y h : (curve a b).Point) := by
      induction k with
      | zero => exact hQ
      | succ k ih =>
        have h1 := (ih.nsmul (Nat.le_add_left 1 k) q).2
        rw [hqQ] at h1
        have h2 : D p (k + 1 + 1) (x / y) := by
          refine D.of_prime_mul hq ?_
          have h3 := h1.neg
          rw [show -(tt (0 : (curve a b).Point) - q * tt (.some x y h : (curve a b).Point)) = q * (x / y) by
            change -(0 - q * (x / y)) = _; ring] at h3
          exact h3.mono (by omega)
        refine ⟨hy0, h2, ?_⟩
        rw [hu.1]
        refine D.div_unit ?_ hu.2
        rw [pow_succ, pow_two]
        exact ((h2.mul h2).mul h2).mono (by omega)
    have h0 : x / y = 0 := D.eq_zero fun k => (hall k).2.1.mono (Nat.le_succ k)
    rw [h0] at hu
    have := hu.1
    rw [zero_pow three_ne_zero, zero_div] at this
    exact one_div_ne_zero hy0 this

/-- A point is integral at `p` or near infinity. -/
theorem integral_or {x y : ℚ} (h : (curve a b).Nonsingular x y) :
    (D p 0 x ∧ D p 0 y) ∨ In p 1 (.some x y h : (curve a b).Point) := by
  have he := equation h
  have hint (hx : D p 0 x) : D p 0 y := by
    rcases eq_or_ne y 0 with rfl | hy
    · exact D.zero
    rcases D.or (p := p) hy with h1 | h1
    · exact h1
    -- `1 = y² / y²`
    have h2 : D p 0 (y ^ 2) := by
      rw [he, pow_succ, pow_two]
      exact (((hx.mul hx).mul hx).add ((D.int a).mul hx)).add (D.int b)
    have h3 := (h2.mul h1).mono (Nat.zero_le _)
    rwa [show y ^ 2 * (1 / y) = y by field_simp] at h3
  by_cases hx : D p 0 x
  · exact .inl ⟨hx, hint hx⟩
  have hx0 : x ≠ 0 := by rintro rfl; exact hx D.zero
  have h1 := (D.or (p := p) hx0).resolve_left hx
  obtain ⟨u, hu⟩ : ∃ u, u = 1 + a * (1 / x * (1 / x)) + b * (1 / x * (1 / x) * (1 / x)) := ⟨_, rfl⟩
  have hu' : D p 1 (u - 1) := by
    rw [hu, show (1 : ℚ) + a * (1 / x * (1 / x)) + b * (1 / x * (1 / x) * (1 / x)) - 1 =
      a * (1 / x * (1 / x)) + b * (1 / x * (1 / x) * (1 / x)) by ring]
    exact (((D.int a).mul (h1.mul h1)).mono (by omega)).add
      (((D.int b).mul ((h1.mul h1).mul h1)).mono (by omega))
  have hu0 := (D.unit hu').1
  have h2 : y ^ 2 = x ^ 3 * u := by rw [he, hu]; field_simp
  have hy0 : y ≠ 0 := by
    rintro rfl
    rw [zero_pow two_ne_zero] at h2
    exact mul_ne_zero (pow_ne_zero 3 hx0) hu0 h2.symm
  have h3 : D p 1 (x / y) := by
    refine D.of_sq ?_
    rw [show (x / y) ^ 2 = 1 / x / u by rw [div_pow, h2]; field_simp]
    exact h1.div_unit hu'
  refine .inr ⟨hy0, h3, ?_⟩
  have h4 : 1 / y = x / y * (x / y) * (x / y) * u := by
    field_simp; linear_combination h2
  have h5 : D p 0 u := by
    have := (hu'.mono (Nat.zero_le 1)).add (D.int 1)
    simpa using this
  rw [h4]
  exact (((h3.mul h3).mul h3).mul h5).mono (by omega)

theorem integral {x y : ℚ} (h : (curve a b).Nonsingular x y)
    (hf : IsOfFinAddOrder (.some x y h : (curve a b).Point)) : (∃ X : ℤ, x = X) ∧ ∃ Y : ℤ, y = Y := by
  have h1 (p : ℕ) (hp : p.Prime) : D p 0 x ∧ D p 0 y := by
    haveI := Fact.mk hp
    rcases integral_or (p := p) h with h1 | h1
    · exact h1
    · exact absurd (h1.eq_zero hf) (Point.some_ne_zero h)
  exact ⟨exists_int fun p hp => (h1 p hp).1, exists_int fun p hp => (h1 p hp).2⟩

/-- Q3527132, **Nagell–Lutz theorem**: let `a` and `b` be integers and let `(x, y)` be a rational point of
finite order on the elliptic curve `y² = x³ + a x + b`. Then `x` and `y` are integers, and either `y = 0`, in
which case the point has order two, or `y²` divides the discriminant `4 a³ + 27 b²`. -/
theorem nagell_lutz (a b : ℤ) (_ : 4 * a ^ 3 + 27 * b ^ 2 ≠ 0) {x y : ℚ} (h : (curve a b).Nonsingular x y)
    (hf : IsOfFinAddOrder (.some x y h : (curve a b).Point)) :
    ∃ X Y : ℤ, x = X ∧ y = Y ∧
      ((Y = 0 ∧ addOrderOf (.some x y h : (curve a b).Point) = 2) ∨ Y ^ 2 ∣ 4 * a ^ 3 + 27 * b ^ 2) := by
  obtain ⟨⟨X, rfl⟩, ⟨Y, rfl⟩⟩ := integral h hf
  refine ⟨X, Y, rfl, rfl, ?_⟩
  have hneg (x y : ℚ) : (curve a b).negY x y = -y := by simp [negY, curve]
  have he := equation h
  have he' : Y ^ 2 = X ^ 3 + a * X + b := by exact_mod_cast he
  by_cases hY : Y = 0
  · refine .inl ⟨hY, addOrderOf_eq_prime ?_ (Point.some_ne_zero h)⟩
    rw [two_nsmul]
    exact Point.add_self_of_Y_eq (by rw [hneg, hY]; simp)
  · right
    have hYq : (Y : ℚ) ≠ 0 := by exact_mod_cast hY
    have hY' : (Y : ℚ) ≠ (curve a b).negY X Y := by
      rw [hneg]; intro h
      exact hYq (by linarith)
    have h2 := Point.add_self_of_Y_ne (h₁ := h) hY'
    have h3 : IsOfFinAddOrder ((.some (X : ℚ) Y h : (curve a b).Point) + .some (X : ℚ) Y h) := by
      rw [← two_nsmul]; exact hf.nsmul
    rw [h2] at h3
    obtain ⟨⟨Z, hZ⟩, -⟩ := integral _ h3
    have hs : (curve a b).slope X X Y Y * (2 * Y) = 3 * X ^ 2 + a := by
      rw [slope_of_Y_ne rfl hY', hneg]
      have : (Y : ℚ) - -Y ≠ 0 := by rw [sub_neg_eq_add, ← two_mul]; exact mul_ne_zero two_ne_zero hYq
      simp only [curve]; field_simp; ring
    have hx : (curve a b).addX X X ((curve a b).slope X X Y Y) =
        (curve a b).slope X X Y Y ^ 2 - 2 * X := by simp [addX, curve]; ring
    rw [hx] at hZ
    have h4 : (3 * X ^ 2 + a) ^ 2 = 4 * Y ^ 2 * (Z + 2 * X) := by
      have : ((3 * X ^ 2 + a : ℚ)) ^ 2 = 4 * Y ^ 2 * (Z + 2 * X) := by
        rw [← hs, ← hZ]; ring
      exact_mod_cast this
    refine ⟨(3 * X ^ 2 + 4 * a) * (4 * Z) - (3 * X ^ 3 - 5 * a * X - 27 * b), ?_⟩
    linear_combination (3 * X ^ 2 + 4 * a) * h4 + (8 * X * (3 * X ^ 2 + 4 * a) + (3 * X ^ 3 - 5 * a * X - 27 * b)) * he'

end curve

end Thousand.Number2NagellLutz
