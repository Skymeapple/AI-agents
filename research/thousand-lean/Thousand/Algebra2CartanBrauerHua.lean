import Mathlib.Algebra.Field.Subfield.Basic
import Mathlib.Tactic

/-! # The Cartan–Brauer–Hua theorem -/

namespace Thousand.Algebra2CartanBrauerHua

variable {D : Type*} [DivisionRing D]

/-- Elements of `K` commute with the elements outside of `K`. -/
theorem commute_of_notMem {K : Subfield D} (hK : ∀ x : D, x ≠ 0 → ∀ k ∈ K, x * k * x⁻¹ ∈ K) {a b : D}
    (ha : a ∈ K) (hb : b ∉ K) : a * b = b * a := by
  have hb0 : b ≠ 0 := by rintro rfl; exact hb K.zero_mem
  have hb1 : b + 1 ≠ 0 := by
    intro h
    exact hb (by rw [eq_neg_of_add_eq_zero_left h]; exact K.neg_mem K.one_mem)
  have hu := hK b hb0 a ha
  have hv := hK (b + 1) hb1 a ha
  have eu : b * a = b * a * b⁻¹ * b := by rw [mul_assoc (b * a), inv_mul_cancel₀ hb0, mul_one]
  have ev : (b + 1) * a = (b + 1) * a * (b + 1)⁻¹ * (b + 1) := by
    rw [mul_assoc ((b + 1) * a), inv_mul_cancel₀ hb1, mul_one]
  generalize b * a * b⁻¹ = u at *
  generalize (b + 1) * a * (b + 1)⁻¹ = v at *
  have h1 : (u - v) * b = v - a := by
    have : u * b + a = v * b + v := by rw [← eu, ← mul_add_one v b, ← ev]; noncomm_ring
    rw [sub_mul, sub_eq_sub_iff_add_eq_add, this, add_comm]
  by_cases huv : u = v
  · rw [huv, sub_self, zero_mul] at h1
    rw [eu, huv, ← sub_eq_zero.1 h1.symm]
  · refine absurd ?_ hb
    have : b = (u - v)⁻¹ * (v - a) := by
      rw [← h1, ← mul_assoc, inv_mul_cancel₀ (sub_ne_zero.2 huv), one_mul]
    rw [this]
    exact K.mul_mem (K.inv_mem (K.sub_mem hu hv)) (K.sub_mem hv ha)

/-- Q5047046, **Cartan–Brauer–Hua theorem**: let `K` be a division subring of the division ring `D`, and
`K ≠ D`. If `x K x⁻¹ ⊆ K` for all `x ≠ 0` in `D`, then `K` is contained in the center of `D`. -/
theorem cartan_brauer_hua (K : Subfield D) (hne : K ≠ ⊤)
    (hK : ∀ x : D, x ≠ 0 → ∀ k ∈ K, x * k * x⁻¹ ∈ K) : (K : Set D) ⊆ Set.center D := by
  intro a ha
  rw [Semigroup.mem_center_iff]
  intro b
  by_cases hb : b ∈ K
  · obtain ⟨c, hc⟩ : ∃ c, c ∉ K := by
      by_contra! h
      exact hne (eq_top_iff.2 fun x _ => h x)
    have h1 := commute_of_notMem hK ha hc
    have h2 := commute_of_notMem hK (b := b + c) ha fun h => hc ((add_mem_cancel_left hb).1 h)
    rw [mul_add, add_mul, h1] at h2
    exact (add_right_cancel h2).symm
  · exact (commute_of_notMem hK ha hb).symm

end Thousand.Algebra2CartanBrauerHua
