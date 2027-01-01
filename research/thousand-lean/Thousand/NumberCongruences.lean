import Mathlib.NumberTheory.LucasPrimality
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.NumberTheory.LegendreSymbol.Basic
import Mathlib.Algebra.BigOperators.Intervals
import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Data.Nat.Prime.Factorial
import Mathlib.Tactic

/-! # Nicomachus's theorem, Proth's theorem and Wolstenholme's theorem -/

open Finset Polynomial Nat

namespace Thousand.NumberCongruences

/-- Q2197859, **Nicomachus's theorem**: the sum of the first `n` cubes is the square of the sum of the
first `n` natural numbers, `1³ + 2³ + ⋯ + n³ = (1 + 2 + ⋯ + n)²`. -/
theorem nicomachus (n : ℕ) : ∑ k ∈ Icc 1 n, k ^ 3 = (∑ k ∈ Icc 1 n, k) ^ 2 := by
  have h : ∀ n : ℕ, 2 * ∑ k ∈ Icc 1 n, k = n * (n + 1) := by
    intro n
    induction n with
    | zero => simp
    | succ n ih => rw [sum_Icc_succ_top (by omega), mul_add, ih]; ring
  induction n with
  | zero => simp
  | succ n ih =>
    rw [sum_Icc_succ_top (by omega), sum_Icc_succ_top (by omega), ih, add_sq, h]
    ring

/-- The sufficient condition in Proth's theorem; `k` need not be odd. -/
theorem prime_of_proth {k n N : ℕ} (hN : N = k * 2 ^ n + 1) (hn : 0 < n) (hk0 : 0 < k)
    (hk : k < 2 ^ n) (a : ZMod N) (ha : a ^ ((N - 1) / 2) = -1) : N.Prime := by
  have hkn : 0 < k * 2 ^ n := by positivity
  have hN1 : N ≠ 1 := by omega
  have hq := Nat.minFac_prime hN1
  set q := N.minFac
  have : Fact q.Prime := ⟨hq⟩
  have hqN : q ∣ N := N.minFac_dvd
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
  have hexp : (N - 1) / 2 = k * 2 ^ m := by rw [hN, pow_succ, ← mul_assoc]; omega
  have hq2 : q ≠ 2 := by
    intro h
    rw [h, hN, pow_succ, ← mul_assoc] at hqN
    omega
  let f := ZMod.castHom hqN (ZMod q)
  have h1 : (f a ^ k) ^ 2 ^ m = -1 := by
    rw [← pow_mul, ← hexp, ← map_pow, ha, map_neg, map_one]
  have hne : (-1 : ZMod q) ≠ 1 := by
    have : Fact (2 < q) := ⟨lt_of_le_of_ne hq.two_le (Ne.symm hq2)⟩
    exact ZMod.neg_one_ne_one
  have hord : orderOf (f a ^ k) = 2 ^ (m + 1) :=
    orderOf_eq_prime_pow (by rw [h1]; exact hne) (by rw [pow_succ, pow_mul, h1]; norm_num)
  have h0 : f a ^ k ≠ 0 := by
    intro h; rw [h, zero_pow (by positivity)] at h1
    exact one_ne_zero (neg_eq_zero.1 h1.symm)
  have hdvd : 2 ^ (m + 1) ∣ q - 1 := by
    rw [← hord]; exact orderOf_dvd_of_pow_eq_one (ZMod.pow_card_sub_one_eq_one h0)
  have hle : 2 ^ (m + 1) + 1 ≤ q := by
    have := Nat.le_of_dvd (by have := hq.two_le; omega) hdvd
    have := hq.two_le
    omega
  by_contra hp
  have hsq := Nat.minFac_sq_le_self (by omega : 0 < N) hp
  change q ^ 2 ≤ N at hsq
  have h2 : (2 ^ (m + 1) + 1) ^ 2 ≤ q ^ 2 := Nat.pow_le_pow_left hle 2
  have h3 : k * 2 ^ (m + 1) ≤ 2 ^ (m + 1) * 2 ^ (m + 1) := Nat.mul_le_mul_right _ hk.le
  nlinarith

/-- Q3771212, **Proth's theorem**: let `N = k 2ⁿ + 1` be a Proth number, that is `k` is odd and
`k < 2ⁿ`. Then `N` is prime if and only if there is an integer `a` with
`a ^ ((N - 1) / 2) ≡ -1 (mod N)`. -/
theorem proth {k n : ℕ} (hn : 0 < n) (hodd : Odd k) (hk : k < 2 ^ n) :
    (k * 2 ^ n + 1).Prime ↔
      ∃ a : ℤ, a ^ ((k * 2 ^ n + 1 - 1) / 2) ≡ -1 [ZMOD (k * 2 ^ n + 1 : ℕ)] := by
  constructor
  · intro hp
    have : Fact (k * 2 ^ n + 1).Prime := ⟨hp⟩
    have hN2 : k * 2 ^ n + 1 ≠ 2 := by
      have : 2 ∣ k * 2 ^ n := Dvd.dvd.mul_left (dvd_pow_self 2 hn.ne') k
      have := hodd.pos
      have : 0 < k * 2 ^ n := by positivity
      omega
    obtain ⟨a, ha⟩ := FiniteField.exists_nonsquare (F := ZMod (k * 2 ^ n + 1))
      (by rw [ZMod.ringChar_zmod_n]; exact hN2)
    have ha0 : a ≠ 0 := by rintro rfl; exact ha (IsSquare.zero)
    have h1 := ZMod.pow_div_two_eq_neg_one_or_one _ ha0
    rw [← ZMod.euler_criterion _ ha0] at h1
    refine ⟨a.valMinAbs, ?_⟩
    rw [← ZMod.intCast_eq_intCast_iff]
    push_cast [ZMod.coe_valMinAbs]
    have h2 : (k * 2 ^ n + 1 - 1) / 2 = (k * 2 ^ n + 1) / 2 := by
      obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
      rw [pow_succ, ← mul_assoc]; omega
    have h3 := h1.resolve_left ha
    rw [← h2] at h3
    exact h3
  · rintro ⟨a, ha⟩
    refine prime_of_proth rfl hn hodd.pos hk (a : ZMod _) ?_
    rw [← ZMod.intCast_eq_intCast_iff] at ha
    exact_mod_cast ha

theorem prod_Icc_factorial (n : ℕ) : ∏ k ∈ Icc 1 n, k = n ! := by
  induction n with
  | zero => simp
  | succ n ih => rw [prod_Icc_succ_top (by omega), ih, Nat.factorial_succ, mul_comm]

/-- For a prime `p ≥ 5` the polynomial `(X + 1)(X + 2)⋯(X + p - 1)`. -/
noncomputable def risingPoly (p : ℕ) : ℤ[X] := ∏ k ∈ Icc 1 (p - 1), (X + C (k : ℤ))

theorem eval_risingPoly (p : ℕ) (x : ℤ) :
    (risingPoly p).eval x = ∏ k ∈ Icc 1 (p - 1), (x + k) := by
  simp [risingPoly, eval_prod]

theorem eval_risingPoly_neg {p : ℕ} (hp : p.Prime) (h5 : 5 ≤ p) :
    (risingPoly p).eval (-(p : ℤ)) = (risingPoly p).eval 0 := by
  rw [eval_risingPoly, eval_risingPoly]
  have h1 : ∏ k ∈ Icc 1 (p - 1), (-(p : ℤ) + (k : ℤ)) = ∏ k ∈ Icc 1 (p - 1), ((-1 : ℤ) * (0 + (k : ℤ))) := by
    refine prod_bij' (fun k _ => p - k) (fun k _ => p - k) ?_ ?_ ?_ ?_ ?_ <;>
      intro k hk <;> rw [mem_Icc] at hk
    · rw [mem_Icc]; omega
    · rw [mem_Icc]; omega
    · omega
    · omega
    · push_cast [Nat.cast_sub (by omega : k ≤ p)]; ring
  rw [h1, prod_mul_distrib, prod_const, Nat.card_Icc]
  have : Even (p - 1 + 1 - 1) := by
    have := hp.eq_two_or_odd
    rw [Nat.even_iff]; omega
  rw [this.neg_one_pow, one_mul]

theorem dvd_coeff_two {p : ℕ} (hp : p.Prime) (h5 : 5 ≤ p) : (p : ℤ) ∣ (risingPoly p).coeff 2 := by
  have : Fact p.Prime := ⟨hp⟩
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
  have h1 : (risingPoly p).map (Int.castRingHom (ZMod p)) = X ^ (p - 1) - 1 := by
    have hmon : (∏ k ∈ Icc 1 (p - 1), (X + C (k : ZMod p))).Monic :=
      monic_prod_of_monic _ _ fun k _ => monic_X_add_C _
    have hd : (∏ k ∈ Icc 1 (p - 1), (X + C (k : ZMod p))).natDegree = p - 1 := by
      rw [natDegree_prod_of_monic _ _ fun k _ => monic_X_add_C _]; simp [-map_natCast]
    have hm : (risingPoly p).map (Int.castRingHom (ZMod p)) =
        ∏ k ∈ Icc 1 (p - 1), (X + C (k : ZMod p)) := by
      simp [risingPoly, Polynomial.map_prod]
    have hmon' : (X ^ (p - 1) - C (1 : ZMod p)).Monic := monic_X_pow_sub_C _ (by omega)
    have hd' : (X ^ (p - 1) - C (1 : ZMod p)).natDegree = p - 1 := natDegree_X_pow_sub_C _
    rw [hm, ← C_1]
    refine Polynomial.eq_of_degree_sub_lt_of_eval_finset_eq (univ.erase 0) ?_ ?_
    · rw [card_erase_of_mem (mem_univ _), Finset.card_univ, ZMod.card]
      refine lt_of_lt_of_le (degree_sub_lt ?_ hmon.ne_zero ?_) ?_
      · rw [degree_eq_natDegree hmon.ne_zero, degree_eq_natDegree hmon'.ne_zero, hd, hd']
      · rw [hmon, hmon']
      · rw [degree_eq_natDegree hmon.ne_zero, hd]
    · intro y hy
      have hy0 : y ≠ 0 := (mem_erase.1 hy).1
      have h1 : y ^ (p - 1) = 1 := ZMod.pow_card_sub_one_eq_one hy0
      rw [eval_prod, prod_eq_zero (i := (-y).val)]
      · simp [h1]
      · rw [mem_Icc]
        have := ZMod.val_lt (-y)
        have : (-y).val ≠ 0 := by rw [Ne, ZMod.val_eq_zero]; simpa using hy0
        omega
      · simp
  have h2 := congrArg (fun q => q.coeff 2) h1
  simp only [coeff_map, coeff_sub, coeff_X_pow, coeff_one] at h2
  rw [if_neg (by omega), if_neg (by omega), sub_zero] at h2
  exact h2

/-- `f(x) = e₀ + e₁ x + e₂ x² + x³ r` for an integer polynomial `f`. -/
theorem eval_mod_cube (f : ℤ[X]) (x : ℤ) :
    ∃ r, f.eval x = f.coeff 0 + f.coeff 1 * x + f.coeff 2 * x ^ 2 + x ^ 3 * r := by
  refine ⟨f.divX.divX.divX.eval x, ?_⟩
  have h (g : ℤ[X]) : g.eval x = g.divX.eval x * x + g.coeff 0 := by
    conv_lhs => rw [← divX_mul_X_add g]
    simp
  rw [h f, h f.divX, h f.divX.divX]
  simp only [coeff_divX]
  ring

/-- The two congruences behind Wolstenholme's theorem: `p²` divides the linear coefficient of
`(X + 1)⋯(X + p - 1)`, and the value at `p` is `(p - 1)!` modulo `p³`. -/
theorem risingPoly_congr {p : ℕ} (hp : p.Prime) (h5 : 5 ≤ p) :
    (p : ℤ) ^ 2 ∣ (risingPoly p).coeff 1 ∧
      (p : ℤ) ^ 3 ∣ (risingPoly p).eval (p : ℤ) - (risingPoly p).eval 0 := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  obtain ⟨r, hr⟩ := eval_mod_cube (risingPoly p) (-(p : ℤ))
  obtain ⟨s, hs⟩ := eval_mod_cube (risingPoly p) p
  obtain ⟨t, ht⟩ := dvd_coeff_two hp h5
  have h0 : (risingPoly p).eval 0 = (risingPoly p).coeff 0 := (coeff_zero_eq_eval_zero _).symm
  rw [eval_risingPoly_neg hp h5, h0, ht] at hr
  rw [ht] at hs
  have h1 : (risingPoly p).coeff 1 = p ^ 2 * (t - r) := by
    refine mul_left_cancel₀ hp0 ?_
    linear_combination hr
  refine ⟨⟨_, h1⟩, ⟨t - r + t + s, ?_⟩⟩
  rw [h0, hs, h1]; ring

/-- Q1724049, **Wolstenholme's theorem**: for every prime `p ≥ 5`,
`C(2p - 1, p - 1) ≡ 1 (mod p³)`. -/
theorem wolstenholme {p : ℕ} (hp : p.Prime) (h5 : 5 ≤ p) :
    (2 * p - 1).choose (p - 1) ≡ 1 [MOD p ^ 3] := by
  have h := (risingPoly_congr hp h5).2
  rw [eval_risingPoly, eval_risingPoly] at h
  have h1 : ∏ k ∈ Icc 1 (p - 1), (0 + (k : ℤ)) = ((p - 1).factorial : ℕ) := by
    rw [← prod_Icc_factorial]; push_cast; simp
  have h2 : ∏ k ∈ Icc 1 (p - 1), ((p : ℤ) + k) =
      (((p - 1).factorial * (2 * p - 1).choose (p - 1) : ℕ) : ℤ) := by
    have key : ∀ m : ℕ, p ! * ∏ k ∈ Icc 1 m, (p + k) = (p + m)! := by
      intro m
      induction m with
      | zero => simp
      | succ m ih =>
        rw [prod_Icc_succ_top (by omega), ← mul_assoc, ih, ← add_assoc, Nat.factorial_succ]; ring
    have h3 := Nat.choose_mul_factorial_mul_factorial (show p - 1 ≤ 2 * p - 1 by omega)
    rw [show 2 * p - 1 - (p - 1) = p by omega, show 2 * p - 1 = p + (p - 1) by omega, ← key] at h3
    have h4 : ∏ k ∈ Icc 1 (p - 1), (p + k) = (p - 1)! * (p + (p - 1)).choose (p - 1) := by
      refine Nat.eq_of_mul_eq_mul_left (Nat.factorial_pos p) ?_
      rw [← h3]; ring
    rw [show 2 * p - 1 = p + (p - 1) by omega, ← h4]
    push_cast; rfl
  rw [h1, h2] at h
  have h3 : ((p : ℤ) ^ 3) ∣ ((p - 1).factorial : ℤ) * (((2 * p - 1).choose (p - 1) : ℕ) - 1) := by
    convert h using 1; push_cast; ring
  have hc : IsCoprime ((p : ℤ) ^ 3) ((p - 1).factorial : ℤ) := by
    refine IsCoprime.pow_left ?_
    rw [Nat.isCoprime_iff_coprime]
    exact (hp.coprime_iff_not_dvd).2 (by rw [hp.dvd_factorial]; have := hp.pos; omega)
  have h4 := hc.dvd_of_dvd_mul_left h3
  symm
  rw [Nat.modEq_iff_dvd]
  exact_mod_cast h4

/-- Q1724049, **Wolstenholme's theorem**, second form: for a prime `p ≥ 5`, `p²` divides the numerator of
`1 + 1/2 + ⋯ + 1/(p - 1)`. -/
theorem wolstenholme_harmonic {p : ℕ} (hp : p.Prime) (h5 : 5 ≤ p) :
    (p : ℤ) ^ 2 ∣ (∑ k ∈ Icc 1 (p - 1), (1 / k : ℚ)).num := by
  set H : ℚ := ∑ k ∈ Icc 1 (p - 1), (1 / k : ℚ) with hH
  have h1 : (((p - 1)! : ℕ) : ℚ) * H = ((risingPoly p).coeff 1 : ℤ) := by
    have h2 : (risingPoly p).coeff 1 =
        ∑ k ∈ Icc 1 (p - 1), ∏ j ∈ (Icc 1 (p - 1)).erase k, (j : ℤ) := by
      have h3 : (risingPoly p).coeff 1 = (derivative (risingPoly p)).eval 0 := by
        rw [← coeff_zero_eq_eval_zero, coeff_derivative]; simp
      rw [h3, risingPoly, derivative_prod_finset]
      simp [eval_finsetSum, eval_prod]
    rw [h2, hH, mul_sum]
    push_cast
    refine sum_congr rfl fun k hk => ?_
    have hk0 : (k : ℚ) ≠ 0 := by have := (mem_Icc.1 hk).1; positivity
    rw [← prod_Icc_factorial, ← mul_prod_erase _ _ hk]
    push_cast
    field_simp
  have h2 : ((p - 1)! : ℤ) * H.num = (risingPoly p).coeff 1 * H.den := by
    have h3 : (H.den : ℚ) ≠ 0 := by exact_mod_cast H.den_nz
    have h4 : H * H.den = H.num := Rat.mul_den_eq_num H
    have h5 : (((p - 1)! : ℕ) : ℚ) * H.num = ((risingPoly p).coeff 1 : ℤ) * H.den := by
      rw [← h4, ← mul_assoc, h1]
    exact_mod_cast h5
  have hc : IsCoprime ((p : ℤ) ^ 2) ((p - 1)! : ℤ) := by
    refine IsCoprime.pow_left ?_
    rw [Nat.isCoprime_iff_coprime]
    exact (hp.coprime_iff_not_dvd).2 (by rw [hp.dvd_factorial]; have := hp.pos; omega)
  refine hc.dvd_of_dvd_mul_left ?_
  rw [h2]
  exact Dvd.dvd.mul_right (risingPoly_congr hp h5).1 _

end Thousand.NumberCongruences
