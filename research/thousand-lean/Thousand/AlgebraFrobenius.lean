import Mathlib.Algebra.QuaternionBasis
import Mathlib.Algebra.Quaternion
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.LinearAlgebra.Complex.Module
import Mathlib.FieldTheory.Minpoly.Field
import Mathlib.Tactic

/-! # Frobenius's theorem on real division algebras -/

open Polynomial
open scoped Quaternion

namespace Thousand.AlgebraFrobenius

variable {D : Type*} [DivisionRing D] [Algebra ℝ D]

local notation "ι" => algebraMap ℝ D

/-- A square root of a nonnegative real number is real. -/
theorem real_of_sq {v : D} {d : ℝ} (hd : 0 ≤ d) (hv : v * v = ι d) : ∃ r, v = ι r := by
  have h : (v - ι (√d)) * (v + ι (√d)) = 0 := by
    have hc := Algebra.commutes (√d) v
    have : ι (√d) * ι (√d) = ι d := by rw [← map_mul, Real.mul_self_sqrt hd]
    calc _ = v * v + (v * ι (√d) - ι (√d) * v) - ι (√d) * ι (√d) := by noncomm_ring
      _ = 0 := by rw [hv, this, hc]; simp
  rcases mul_eq_zero.1 h with h | h
  · exact ⟨√d, sub_eq_zero.1 h⟩
  · exact ⟨-√d, by rw [map_neg]; exact eq_neg_of_add_eq_zero_left h⟩

/-- Every element is real, or a real number plus a positive multiple of a square root of `-1`. -/
theorem quadratic [FiniteDimensional ℝ D] (x : D) :
    (∃ r, x = ι r) ∨ ∃ (r s : ℝ) (i : D), 0 < s ∧ i * i = -1 ∧ x = ι r + ι s * i := by
  have hx : IsIntegral ℝ x := IsIntegral.of_finite ℝ x
  have hirr := minpoly.irreducible hx
  have hdeg := hirr.natDegree_le_two
  have hmon := minpoly.monic hx
  have hev := minpoly.aeval ℝ x
  have hpos := minpoly.natDegree_pos hx
  set p := minpoly ℝ x
  rw [aeval_eq_sum_range] at hev
  rcases (show p.natDegree = 1 ∨ p.natDegree = 2 by omega) with h | h
  · left
    have h1 : p.coeff 1 = 1 := by rw [← h]; exact hmon
    rw [h, Finset.sum_range_succ, Finset.sum_range_one, h1] at hev
    refine ⟨-p.coeff 0, ?_⟩
    rw [map_neg, Algebra.algebraMap_eq_smul_one]
    refine eq_neg_of_add_eq_zero_right ?_
    simpa using hev
  · have h2 : p.coeff 2 = 1 := by rw [← h]; exact hmon
    rw [h, Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_one, h2] at hev
    set b := p.coeff 1
    set c := p.coeff 0
    have hev' : x * x = -(ι b * x) - ι c := by
      rw [pow_zero, pow_one, pow_two, one_smul, ← Algebra.algebraMap_eq_smul_one,
        Algebra.smul_def] at hev
      rw [← sub_eq_zero, ← hev]; abel
    set v := x + ι (b / 2) with hv
    have hvv : v * v = ι (b ^ 2 / 4 - c) := by
      have hc := Algebra.commutes (b / 2) x
      have h3 : ι b * x = ι (b / 2) * x + ι (b / 2) * x := by
        rw [← add_mul, ← map_add, add_halves]
      have h4 : ι (b / 2) * ι (b / 2) = ι (b ^ 2 / 4) := by rw [← map_mul]; congr 1; ring
      calc v * v = x * x + ι (b / 2) * x + x * ι (b / 2) + ι (b / 2) * ι (b / 2) := by
            rw [hv]; noncomm_ring
        _ = _ := by rw [hev', h3, ← hc, h4, map_sub]; abel
    have hxv : x = ι (-(b / 2)) + v := by rw [hv, map_neg]; abel
    rcases le_or_gt 0 (b ^ 2 / 4 - c) with hd | hd
    · left
      obtain ⟨r, hr⟩ := real_of_sq hd hvv
      exact ⟨-(b / 2) + r, by rw [map_add, ← hr]; exact hxv⟩
    · right
      set s := √(-(b ^ 2 / 4 - c))
      have hs : 0 < s := Real.sqrt_pos.2 (by linarith)
      have hss : s * s = -(b ^ 2 / 4 - c) := Real.mul_self_sqrt (by linarith)
      refine ⟨-(b / 2), s, ι s⁻¹ * v, hs, ?_, ?_⟩
      · have hc := Algebra.commutes s⁻¹ v
        calc ι s⁻¹ * v * (ι s⁻¹ * v) = ι s⁻¹ * (v * ι s⁻¹) * v := by noncomm_ring
          _ = ι s⁻¹ * ι s⁻¹ * (v * v) := by rw [← hc]; noncomm_ring
          _ = ι (s⁻¹ * s⁻¹ * (b ^ 2 / 4 - c)) := by rw [hvv, ← map_mul, ← map_mul]
          _ = ι (-1) := by
            congr 1
            have : b ^ 2 / 4 - c = -(s * s) := by rw [hss]; ring
            rw [this]; field_simp
          _ = -1 := by simp
      · rw [← mul_assoc, ← map_mul, mul_inv_cancel₀ hs.ne', map_one, one_mul]
        exact hxv

/-- An element that commutes with a square root `i` of `-1` lies in `ℝ + ℝ i`. -/
theorem of_commute [FiniteDimensional ℝ D] {i x : D} (hi : i * i = -1) (hx : x * i = i * x) :
    ∃ r s : ℝ, x = ι r + ι s * i := by
  rcases quadratic x with ⟨r, rfl⟩ | ⟨r, s, k, hs, hk, rfl⟩
  · exact ⟨r, 0, by simp⟩
  have hki : k * i = i * k := by
    have h1 := Algebra.commutes r i
    have h2 := Algebra.commutes s i
    have h3 : ι s * (k * i) = ι s * (i * k) := by
      have : ι r * i + ι s * (k * i) = i * ι r + i * ι s * k := by
        rw [← mul_assoc, ← add_mul, hx, mul_add, mul_assoc]
      rw [h1, ← h2] at this
      rw [add_left_cancel this, mul_assoc]
    exact mul_left_cancel₀ (by rw [Ne, map_eq_zero]; exact hs.ne') h3
  have h : (k - i) * (k + i) = 0 := by
    calc _ = k * k + (k * i - i * k) - i * i := by noncomm_ring
      _ = 0 := by rw [hk, hi, hki]; simp
  rcases mul_eq_zero.1 h with h | h
  · exact ⟨r, s, by rw [sub_eq_zero.1 h]⟩
  · refine ⟨r, -s, ?_⟩
    rw [eq_neg_of_add_eq_zero_left h, map_neg]; noncomm_ring

/-- Q1361031, **Frobenius theorem**: every finite-dimensional associative division algebra over the real
numbers is isomorphic, as a real algebra, to `ℝ`, `ℂ` or the quaternions `ℍ`. -/
theorem frobenius [FiniteDimensional ℝ D] :
    Nonempty (D ≃ₐ[ℝ] ℝ) ∨ Nonempty (D ≃ₐ[ℝ] ℂ) ∨ Nonempty (D ≃ₐ[ℝ] ℍ[ℝ]) := by
  by_cases h0 : ∀ x : D, ∃ r, x = ι r
  · left
    refine ⟨(AlgEquiv.ofBijective (Algebra.ofId ℝ D) ⟨(algebraMap ℝ D).injective, fun x => ?_⟩).symm⟩
    obtain ⟨r, hr⟩ := h0 x
    exact ⟨r, hr.symm⟩
  right
  push Not at h0
  obtain ⟨x, hx⟩ := h0
  obtain ⟨i, hi⟩ : ∃ i : D, i * i = -1 := by
    rcases quadratic x with ⟨r, hr⟩ | ⟨_, _, i, -, hi, -⟩
    · exact absurd hr (hx r)
    · exact ⟨i, hi⟩
  have hi0 : i ≠ 0 := by rintro rfl; simp at hi
  have two : (2 : D) ≠ 0 := by
    have : (2 : D) = ι 2 := (map_ofNat _ 2).symm
    rw [this, Ne, map_eq_zero]; norm_num
  -- the splitting into the parts that commute and anticommute with `i`
  by_cases h1 : ∀ x : D, x * i = i * x
  · left
    let f : ℂ →ₐ[ℝ] D := Complex.liftAux i hi
    refine ⟨(AlgEquiv.ofBijective f ⟨f.toRingHom.injective, fun x => ?_⟩).symm⟩
    obtain ⟨r, s, h⟩ := of_commute hi (h1 x)
    refine ⟨⟨r, s⟩, ?_⟩
    rw [h, Complex.liftAux_apply, Algebra.smul_def]
  right
  push Not at h1
  obtain ⟨y, hy⟩ := h1
  have anti (x : D) : (x + i * x * i) * i = -(i * (x + i * x * i)) := by
    have e1 : (x + i * x * i) * i = x * i + i * x * (i * i) := by noncomm_ring
    have e2 : i * (x + i * x * i) = i * x + (i * i) * x * i := by noncomm_ring
    rw [e1, e2, hi]; noncomm_ring
  have comm (x : D) : (x - i * x * i) * i = i * (x - i * x * i) := by
    have e1 : (x - i * x * i) * i = x * i - i * x * (i * i) := by noncomm_ring
    have e2 : i * (x - i * x * i) = i * x - (i * i) * x * i := by noncomm_ring
    rw [e1, e2, hi]; noncomm_ring
  set z := y + i * y * i with hz
  have hz0 : z ≠ 0 := by
    intro h
    apply hy
    have h2 : z * i = 0 := by rw [h, zero_mul]
    have h3 : z * i = y * i - i * y := by
      rw [hz, add_mul, mul_assoc (i * y), hi]; noncomm_ring
    rw [h3] at h2; exact sub_eq_zero.1 h2
  have hzi : z * i = -(i * z) := anti y
  obtain ⟨j, hj, hji⟩ : ∃ j : D, j * j = -1 ∧ j * i = -(i * j) := by
    have hzz : (z * z) * i = i * (z * z) := by
      calc z * z * i = z * (z * i) := by noncomm_ring
        _ = z * -(i * z) := by rw [hzi]
        _ = -(z * i) * z := by noncomm_ring
        _ = - -(i * z) * z := by rw [hzi]
        _ = i * (z * z) := by noncomm_ring
    obtain ⟨r, s, hrs⟩ := of_commute hi hzz
    have hs : s = 0 := by
      have e1 : z * (z * z) = z * z * z := by noncomm_ring
      rw [hrs] at e1
      have h2 : z * (ι r + ι s * i) = ι r * z - ι s * (i * z) := by
        rw [mul_add, ← Algebra.commutes r z, ← mul_assoc, ← Algebra.commutes s z, mul_assoc, hzi]
        noncomm_ring
      have h3 : (ι r + ι s * i) * z = ι r * z + ι s * (i * z) := by noncomm_ring
      rw [h2, h3] at e1
      have h4 : 2 * (ι s * (i * z)) = 0 := by
        have := sub_eq_zero.2 e1
        rw [two_mul]
        calc _ = -(ι r * z - ι s * (i * z) - (ι r * z + ι s * (i * z))) := by abel
          _ = 0 := by rw [this, neg_zero]
      rcases mul_eq_zero.1 h4 with h5 | h5
      · exact absurd h5 two
      rcases mul_eq_zero.1 h5 with h5 | h5
      · exact (map_eq_zero _).1 h5
      · exact absurd h5 (mul_ne_zero hi0 hz0)
    rw [hs, map_zero, zero_mul, add_zero] at hrs
    have hr : r < 0 := by
      by_contra hr
      obtain ⟨t, ht⟩ := real_of_sq (not_lt.1 hr) hrs
      have h2 : z * i = i * z := by rw [ht]; exact Algebra.commutes t i
      rw [h2] at hzi
      have h3 : 2 * (i * z) = 0 := by rw [two_mul]; nth_rw 1 [hzi]; simp
      rcases mul_eq_zero.1 h3 with h5 | h5
      · exact two h5
      · exact mul_ne_zero hi0 hz0 h5
    set s' := (√(-r))⁻¹
    have hs' : s' * s' * r = -1 := by
      have h5 : √(-r) * √(-r) = -r := Real.mul_self_sqrt (by linarith)
      have h6 : √(-r) ≠ 0 := (Real.sqrt_pos.2 (by linarith)).ne'
      have h7 : r = -(√(-r) * √(-r)) := by rw [h5]; ring
      calc s' * s' * r = s' * s' * -(√(-r) * √(-r)) := by rw [← h7]
        _ = -1 := by simp only [s']; field_simp
    refine ⟨ι s' * z, ?_, ?_⟩
    · calc ι s' * z * (ι s' * z) = ι s' * (z * ι s') * z := by noncomm_ring
        _ = ι s' * ι s' * (z * z) := by rw [← Algebra.commutes s' z]; noncomm_ring
        _ = -1 := by rw [hrs, ← map_mul, ← map_mul, hs']; simp
    · rw [mul_assoc, hzi, ← mul_assoc i, ← Algebra.commutes s' i]; noncomm_ring
  let q : QuaternionAlgebra.Basis D (-1 : ℝ) 0 (-1) :=
    { i := i, j := j, k := i * j
      i_mul_i := by simp [hi]
      j_mul_j := by simp [hj]
      i_mul_j := rfl
      j_mul_i := by simp [hji] }
  let f : ℍ[ℝ] →ₐ[ℝ] D := q.liftHom
  refine ⟨(AlgEquiv.ofBijective f ⟨f.toRingHom.injective, fun x => ?_⟩).symm⟩
  obtain ⟨r, s, h2⟩ := of_commute hi (comm x)
  have h3 : ((x + i * x * i) * j) * i = i * ((x + i * x * i) * j) := by
    have := anti x
    calc ((x + i * x * i) * j) * i = (x + i * x * i) * (j * i) := by noncomm_ring
      _ = -((x + i * x * i) * i) * j := by rw [hji]; noncomm_ring
      _ = _ := by rw [this]; noncomm_ring
  obtain ⟨t, u, h4⟩ := of_commute hi h3
  refine ⟨⟨r / 2, s / 2, -t / 2, -u / 2⟩, ?_⟩
  have h5 : x + i * x * i = -((ι t + ι u * i) * j) := by
    rw [← h4, mul_assoc _ j j, hj]; simp
  have h6 : 2 * x = ι r + ι s * i - (ι t + ι u * i) * j := by
    rw [sub_eq_add_neg, ← h5, ← h2, two_mul]; abel
  refine mul_left_cancel₀ two ?_
  rw [h6]
  change 2 * q.lift _ = _
  simp only [QuaternionAlgebra.Basis.lift, q]
  simp only [Algebra.smul_def]
  have h7 (a : ℝ) : (2 : D) * ι (a / 2) = ι a := by
    have : (2 : D) = ι 2 := (map_ofNat _ 2).symm
    rw [this, ← map_mul]; congr 1; ring
  rw [mul_add, mul_add, mul_add, ← mul_assoc, ← mul_assoc 2, ← mul_assoc 2, h7, h7, h7, h7, map_neg,
    map_neg]
  noncomm_ring

end Thousand.AlgebraFrobenius
