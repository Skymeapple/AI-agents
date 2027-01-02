import Mathlib.NumberTheory.GaussSum
import Mathlib.NumberTheory.LegendreSymbol.QuadraticChar.Basic
import Mathlib.RingTheory.RootsOfUnity.Minpoly
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Analysis.SpecialFunctions.Complex.CircleAddChar
import Mathlib.NumberTheory.DirichletCharacter.Basic
import Mathlib.Tactic

/-! # The Chowla–Mordell theorem on Gauss sums -/

open Polynomial Finset

namespace Thousand.Number4ChowlaMordell

variable {p : ℕ} [Fact p.Prime]

theorem norm_sq {χ : MulChar (ZMod p) ℂ} (hχ : χ ≠ 1) {ψ : AddChar (ZMod p) ℂ} (hψ : ψ.IsPrimitive) : (‖gaussSum χ ψ‖ : ℂ) ^ 2 = p := by
  rw [← Complex.mul_conj', starRingEnd_apply, star_gaussSum_eq, gaussSum_mul_gaussSum_eq_card hχ hψ, ZMod.card]

theorem conjugate {N c : ℕ} (hN : 0 < N) {ζ : ℂ} (hζ : IsPrimitiveRoot ζ N) (hc : c.Coprime N) {P : ℤ[X]} (h : aeval ζ P = 0) : aeval (ζ ^ c) P = 0 := by
  have h1 : minpoly ℤ ζ ∣ P := minpoly.isIntegrallyClosed_dvd (hζ.isIntegral hN) h
  rw [hζ.minpoly_eq_pow_coprime hc] at h1
  obtain ⟨Q, rfl⟩ := h1
  rw [map_mul, minpoly.aeval, zero_mul]

theorem pow_sub_one {χ : MulChar (ZMod p) ℂ} (x : (ZMod p)ˣ) : χ x ^ (p - 1) = 1 := by
  rw [← map_pow, ← Units.val_pow_eq_pow_val, ZMod.units_pow_card_sub_one_eq_one, Units.val_one, map_one]

/-- If the sign of the Gauss sum is a root of unity, then the character takes the values `1` and `-1`. -/
theorem sq_eq_one {χ : MulChar (ZMod p) ℂ} (hχ : χ ≠ 1) {ψ : AddChar (ZMod p) ℂ} (hψ : ψ.IsPrimitive) {n : ℕ} (hn : 0 < n)
    (h : (gaussSum χ ψ / ‖gaussSum χ ψ‖) ^ n = 1) (a : (ZMod p)ˣ) : χ a ^ 2 = 1 := by
  have hp : p.Prime := Fact.out
  have hp1 : 0 < p - 1 := by have := hp.two_le; omega
  have hp0 : (p : ℂ) ≠ 0 := Nat.cast_ne_zero.2 hp.ne_zero
  set G := gaussSum χ ψ with hG
  set u := (G / ‖G‖) ^ 2 with hu
  have hun : u ^ n = 1 := by rw [hu, ← pow_mul, mul_comm, pow_mul, h, one_pow]
  have hGu : G ^ 2 = p * u := by
    rw [hu, div_pow, norm_sq hχ hψ]; field_simp
  have hN : 0 < p * ((p - 1) * n) := Nat.mul_pos hp.pos (Nat.mul_pos hp1 hn)
  obtain ⟨j, m, hm, e⟩ := Nat.exists_eq_pow_mul_and_not_dvd hN.ne' p hp.ne_one
  have hpm : p.Coprime m := (hp.coprime_iff_not_dvd).2 hm
  obtain ⟨c, hc1, hc2⟩ := Nat.chineseRemainder hpm (ZMod.val (a : ZMod p)) 1
  have hca : (c : ZMod p) = a := by
    rw [(ZMod.natCast_eq_natCast_iff c _ p).2 hc1, ZMod.natCast_zmod_val]
  set N := p * ((p - 1) * n) with hNe
  have hcN : c.Coprime N := by
    rw [e]
    refine Nat.Coprime.mul_right (Nat.Coprime.pow_right _ ?_) ?_
    · rw [Nat.coprime_comm, hp.coprime_iff_not_dvd, ← ZMod.natCast_eq_zero_iff, hca]; exact a.ne_zero
    · rw [Nat.Coprime, hc2.gcd_eq, Nat.gcd_one_left]
  have hp1m : p - 1 ∣ m := by
    have h1 : p - 1 ∣ p ^ j * m := e ▸ (Dvd.intro _ rfl : p - 1 ∣ (p - 1) * n).mul_left p
    refine Nat.Coprime.dvd_of_dvd_mul_left (Nat.Coprime.pow_right _ ?_) h1
    rw [Nat.coprime_comm, hp.coprime_iff_not_dvd]
    exact fun h => absurd (Nat.le_of_dvd hp1 h) (by omega)
  have : NeZero N := ⟨hN.ne'⟩
  have hζ := Complex.isPrimitiveRoot_exp N hN.ne'
  set ζ := Complex.exp (2 * Real.pi * Complex.I / N)
  have hχN (x : (ZMod p)ˣ) : ∃ i, ζ ^ i = χ x := by
    obtain ⟨i, -, hi⟩ := hζ.eq_pow_of_pow_eq_one (ξ := χ x) (by rw [hNe, mul_left_comm, pow_mul, pow_sub_one, one_pow])
    exact ⟨i, hi⟩
  have hψN (x : ZMod p) : ∃ i, ζ ^ i = ψ x := by
    obtain ⟨i, -, hi⟩ := hζ.eq_pow_of_pow_eq_one (ξ := ψ x) (by
      rw [hNe, pow_mul, ← AddChar.map_nsmul_eq_pow, nsmul_eq_mul, ZMod.natCast_self, zero_mul, AddChar.map_zero_eq_one, one_pow])
    exact ⟨i, hi⟩
  obtain ⟨k, -, hk⟩ := hζ.eq_pow_of_pow_eq_one (ξ := u) (by rw [hNe, ← mul_assoc, mul_comm, pow_mul, hun, one_pow])
  choose i hi using hχN
  choose l hl using hψN
  have hsum (φ : AddChar (ZMod p) ℂ) : gaussSum χ φ = ∑ x : (ZMod p)ˣ, χ x * φ x := by
    refine Eq.trans ?_ (Finset.sum_map Finset.univ ⟨Units.val, Units.val_injective⟩ fun x : ZMod p => χ x * φ x)
    refine (Finset.sum_subset (Finset.subset_univ _) fun x _ hx => ?_).symm
    rw [χ.map_nonunit fun h => hx (Finset.mem_map.2 ⟨h.unit, Finset.mem_univ _, rfl⟩), zero_mul]
  let P : ℤ[X] := (∑ x : (ZMod p)ˣ, X ^ i x * X ^ l x) ^ 2 - C (p : ℤ) * X ^ k
  have hP : aeval ζ P = 0 := by
    simp only [P, map_sub, map_pow, map_sum, map_mul, aeval_X, aeval_C, hi, hl, hk]
    rw [← hsum, ← hG, hGu]; simp
  have hP' := conjugate hN hζ hcN hP
  have hχc (x : (ZMod p)ˣ) : χ x ^ c = χ x := by
    have h1 : c ≡ 1 [MOD p - 1] := hc2.of_dvd hp1m
    conv_rhs => rw [← pow_one (χ x)]
    exact pow_eq_pow_of_modEq h1 (pow_sub_one x)
  have hψc (x : ZMod p) : ψ x ^ c = ψ.mulShift a x := by
    rw [← AddChar.map_nsmul_eq_pow, nsmul_eq_mul, hca, AddChar.mulShift_apply]
  have hP2 : gaussSum χ (ψ.mulShift a) ^ 2 = p * u ^ c := by
    simp only [P, map_sub, map_pow, map_sum, map_mul, aeval_X, aeval_C, ← pow_mul, mul_comm c] at hP'
    simp only [pow_mul, hi, hl, hk, hχc, hψc] at hP'
    rw [← hsum] at hP'
    rw [sub_eq_zero.1 hP']; simp
  have h1 : χ a ^ 2 * u ^ c = u := by
    have := hGu
    rw [hG, ← gaussSum_mulShift χ ψ a, mul_pow, hP2] at this
    apply mul_left_cancel₀ hp0
    rw [← this]; ring
  have hu0 : u ≠ 0 := fun h => by rw [h, zero_pow hn.ne'] at hun; exact zero_ne_one hun
  have huN : u ^ (p ^ j * m) = 1 := by rw [← e, hNe, ← mul_assoc, mul_comm, pow_mul, hun, one_pow]
  have h2 : (χ a ^ 2) ^ p ^ j = 1 := by
    have h3 := congrArg (· ^ p ^ j) h1
    simp only [mul_pow] at h3
    have h4 : (u ^ c) ^ p ^ j = u ^ p ^ j := by
      rw [← pow_mul]
      refine pow_eq_pow_of_modEq ?_ huN
      rw [mul_comm c]
      simpa using hc2.mul_left' (p ^ j)
    rw [h4] at h3
    exact mul_right_cancel₀ (pow_ne_zero _ hu0) (h3.trans (one_mul _).symm)
  have h3 : (χ a ^ 2) ^ (p - 1) = 1 := by rw [← pow_mul, mul_comm, pow_mul, pow_sub_one, one_pow]
  have h4 : (p ^ j).Coprime (p - 1) := Nat.Coprime.pow_left _ ((hp.coprime_iff_not_dvd).2 fun h => absurd (Nat.le_of_dvd hp1 h) (by omega))
  rw [← orderOf_eq_one_iff, ← Nat.dvd_one, ← h4]
  exact Nat.dvd_gcd (orderOf_dvd_of_pow_eq_one h2) (orderOf_dvd_of_pow_eq_one h3)

theorem eq_quadraticChar {χ : MulChar (ZMod p) ℂ} (hχ : χ ≠ 1) (h : ∀ a : (ZMod p)ˣ, χ a ^ 2 = 1) :
    χ = (quadraticChar (ZMod p)).ringHomComp (Int.castRingHom ℂ) := by
  obtain ⟨g, hg⟩ := MulChar.ne_one_iff.1 hχ
  have hg : χ g = -1 := ((sq_eq_sq_iff_eq_or_eq_neg.1 ((h g).trans (one_pow 2).symm))).resolve_left hg
  have hsq (a : (ZMod p)) (ha : a ≠ 0) (hs : IsSquare a) : χ a = 1 := by
    obtain ⟨b, rfl⟩ := hs
    have hb : b ≠ 0 := left_ne_zero_of_mul ha
    have := h (Units.mk0 b hb)
    rwa [Units.val_mk0, sq, ← map_mul] at this
  have hgn : ¬ IsSquare (g : ZMod p) := fun h => by
    have := hsq _ g.ne_zero h
    rw [hg] at this; norm_num at this
  refine MulChar.ext fun a => ?_
  rw [MulChar.ringHomComp_apply, eq_intCast]
  by_cases hs : IsSquare (a : ZMod p)
  · rw [hsq _ a.ne_zero hs, (quadraticChar_one_iff_isSquare a.ne_zero).2 hs, Int.cast_one]
  · have h1 : quadraticChar (ZMod p) (a * g) = 1 := by
      rw [map_mul, quadraticChar_neg_one_iff_not_isSquare.2 hs, quadraticChar_neg_one_iff_not_isSquare.2 hgn]; norm_num
    have h2 := hsq _ (mul_ne_zero a.ne_zero g.ne_zero) ((quadraticChar_one_iff_isSquare (mul_ne_zero a.ne_zero g.ne_zero)).1 h1)
    rw [map_mul, hg] at h2
    rw [quadraticChar_neg_one_iff_not_isSquare.2 hs]
    push_cast
    linear_combination -h2

/-- The form for an arbitrary nontrivial additive character. -/
theorem chowla_mordell' (χ : MulChar (ZMod p) ℂ) (hχ : χ ≠ 1) {ψ : AddChar (ZMod p) ℂ} (hψ : ψ.IsPrimitive) :
    (∃ n, 0 < n ∧ (gaussSum χ ψ / ‖gaussSum χ ψ‖) ^ n = 1) ↔ χ = (quadraticChar (ZMod p)).ringHomComp (Int.castRingHom ℂ) := by
  constructor
  · rintro ⟨n, hn, h⟩
    exact eq_quadraticChar hχ (sq_eq_one hχ hψ hn h)
  · intro h
    have hq : χ.IsQuadratic := by rw [h]; exact (quadraticChar_isQuadratic _).comp _
    have h1 := gaussSum_sq hχ hq hψ
    rw [ZMod.card] at h1
    have hp0 : (p : ℂ) ≠ 0 := Nat.cast_ne_zero.2 (Fact.out : p.Prime).ne_zero
    have h2 : χ (-1) ^ 2 = 1 := by rw [← map_pow]; simp
    refine ⟨2 * 2, by norm_num, ?_⟩
    rw [pow_mul, div_pow, norm_sq hχ hψ, h1, mul_div_cancel_right₀ _ hp0, h2]

/-- Q4991415, **Chowla–Mordell theorem**: let `p` be a prime number, `χ` a nontrivial Dirichlet character modulo `p` and
`G = ∑ a, χ a * exp (2 π i a / p)` its Gauss sum. Then `G / |G|` is a root of unity if and only if `χ` is the quadratic residue symbol modulo `p`. -/
theorem chowla_mordell (p : ℕ) [Fact p.Prime] (χ : DirichletCharacter ℂ p) (hχ : χ ≠ 1) (G : ℂ)
    (hG : G = ∑ a : ZMod p, χ a * Complex.exp (2 * Real.pi * Complex.I * a.val / p)) :
    (∃ n, 0 < n ∧ (G / ‖G‖) ^ n = 1) ↔ ∀ a : ZMod p, χ a = (quadraticChar (ZMod p) a : ℂ) := by
  have h1 : G = gaussSum χ (ZMod.stdAddChar (N := p)) := by
    rw [hG, gaussSum]
    refine Finset.sum_congr rfl fun a _ => ?_
    congr 1
    conv_rhs => rw [← ZMod.natCast_zmod_val a]
    have := ZMod.stdAddChar_coe (N := p) a.val
    push_cast at this
    rw [this]
  rw [h1, chowla_mordell' χ hχ (ZMod.isPrimitive_stdAddChar p)]
  constructor
  · intro h a; rw [h]; rfl
  · intro h; exact MulChar.ext fun a => h a

end Thousand.Number4ChowlaMordell
