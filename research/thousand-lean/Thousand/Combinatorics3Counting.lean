import Mathlib.Algebra.Group.ForwardDiff
import Mathlib.Algebra.MvPolynomial.Funext
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Data.Nat.Choose.Sum
import Mathlib.Data.Finset.Interval
import Mathlib.Tactic

/-! # The Star of David theorem, the ugly duckling theorem and Abel's binomial theorem -/

namespace Thousand.Counting

/-! ### Star of David -/

/-- Q7601243, **Star of David theorem**: the six entries of Pascal's triangle around the entry `C(n, k)` form two triangles; the greatest
common divisors of the corners of the two triangles are equal. (Here `1 ≤ k ≤ n - 1`, so that the six entries exist and are positive.) -/
theorem star_of_david {n k : ℕ} (hk : 1 ≤ k) (hn : k + 1 ≤ n) :
    Nat.gcd (Nat.gcd ((n - 1).choose (k - 1)) (n.choose (k + 1))) ((n + 1).choose k) =
      Nat.gcd (Nat.gcd ((n - 1).choose k) (n.choose (k - 1))) ((n + 1).choose (k + 1)) := by
  obtain ⟨k, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  obtain ⟨m, rfl⟩ : ∃ j, n = (k + 1) + (j + 1) := ⟨n - (k + 2), by omega⟩
  simp only [Nat.add_sub_cancel, show k + 1 + (m + 1) - 1 = k + m + 1 by omega, show k + 1 + (m + 1) = k + m + 2 by omega]
  -- the six entries, with the one in the middle
  have p1 : (k + m + 2).choose (k + 1) = (k + m + 1).choose k + (k + m + 1).choose (k + 1) := Nat.choose_succ_succ _ _
  have p2 : (k + m + 3).choose (k + 1) = (k + m + 2).choose k + (k + m + 2).choose (k + 1) := Nat.choose_succ_succ _ _
  have p3 : (k + m + 3).choose (k + 2) = (k + m + 2).choose (k + 1) + (k + m + 2).choose (k + 2) := Nat.choose_succ_succ _ _
  have q1 : (k + m + 2) * (k + m + 1).choose k = (k + m + 2).choose (k + 1) * (k + 1) := Nat.add_one_mul_choose_eq _ _
  have q2 : (k + m + 2).choose (k + 2) * (k + 2) = (k + m + 2).choose (k + 1) * (m + 1) := by
    have := Nat.choose_succ_right_eq (k + m + 2) (k + 1); rwa [show k + m + 2 - (k + 1) = m + 1 by omega] at this
  have q3 : (k + m + 2).choose (k + 1) * (k + 1) = (k + m + 2).choose k * (m + 2) := by
    have := Nat.choose_succ_right_eq (k + m + 2) k; rwa [show k + m + 2 - k = m + 2 by omega] at this
  change Nat.gcd (Nat.gcd ((k + m + 1).choose k) ((k + m + 2).choose (k + 2))) ((k + m + 3).choose (k + 1)) =
    Nat.gcd (Nat.gcd ((k + m + 1).choose (k + 1)) ((k + m + 2).choose k)) ((k + m + 3).choose (k + 2))
  generalize (k + m + 1).choose k = a at *
  generalize (k + m + 1).choose (k + 1) = a' at *
  generalize (k + m + 2).choose (k + 1) = T at *
  generalize (k + m + 2).choose k = b' at *
  generalize (k + m + 2).choose (k + 2) = b at *
  generalize (k + m + 3).choose (k + 1) = c at *
  generalize (k + m + 3).choose (k + 2) = c' at *
  zify at p1 p2 p3 q1 q2 q3
  apply Nat.dvd_antisymm
  · set d := Nat.gcd (Nat.gcd a b) c with hd
    have ha : (d : ℤ) ∣ a := Int.natCast_dvd_natCast.2 ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_left _ _))
    have hb : (d : ℤ) ∣ b := Int.natCast_dvd_natCast.2 ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_right _ _))
    have hc : (d : ℤ) ∣ c := Int.natCast_dvd_natCast.2 (Nat.gcd_dvd_right _ _)
    have hT : (d : ℤ) ∣ T := by
      have e : (T : ℤ) = (m + 2) * c - (k + 2) * b - (k + m + 2) * a := by
        linear_combination (-(m + 2 : ℤ)) * p2 + q2 + q3 + q1
      rw [e]; exact ((hc.mul_left _).sub (hb.mul_left _)).sub (ha.mul_left _)
    refine Nat.dvd_gcd (Nat.dvd_gcd ?_ ?_) ?_ <;> rw [← Int.natCast_dvd_natCast]
    · rw [show (a' : ℤ) = T - a by linarith]; exact hT.sub ha
    · rw [show (b' : ℤ) = c - T by linarith]; exact hc.sub hT
    · rw [show (c' : ℤ) = T + b by linarith]; exact hT.add hb
  · set d := Nat.gcd (Nat.gcd a' b') c' with hd
    have ha : (d : ℤ) ∣ a' := Int.natCast_dvd_natCast.2 ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_left _ _))
    have hb : (d : ℤ) ∣ b' := Int.natCast_dvd_natCast.2 ((Nat.gcd_dvd_left _ _).trans (Nat.gcd_dvd_right _ _))
    have hc : (d : ℤ) ∣ c' := Int.natCast_dvd_natCast.2 (Nat.gcd_dvd_right _ _)
    have hT : (d : ℤ) ∣ T := by
      have e : (T : ℤ) = (k + 2) * c' - (m + 2) * b' - (k + m + 2) * a' := by
        linear_combination (-(k + 2 : ℤ)) * p3 - q2 - q3 - q1 - (k + m + 2 : ℤ) * p1
      rw [e]; exact ((hc.mul_left _).sub (hb.mul_left _)).sub (ha.mul_left _)
    refine Nat.dvd_gcd (Nat.dvd_gcd ?_ ?_) ?_ <;> rw [← Int.natCast_dvd_natCast]
    · rw [show (a : ℤ) = T - a' by linarith]; exact hT.sub ha
    · rw [show (b : ℤ) = c' - T by linarith]; exact hc.sub hT
    · rw [show (c : ℤ) = T + b' by linarith]; exact hT.add hb

/-- The **Star of David theorem** for products: the products of the corners of the two triangles are equal. -/
theorem star_of_david_prod {n k : ℕ} (hk : 1 ≤ k) (hn : k + 1 ≤ n) :
    (n - 1).choose (k - 1) * n.choose (k + 1) * (n + 1).choose k = (n - 1).choose k * n.choose (k - 1) * (n + 1).choose (k + 1) := by
  obtain ⟨k, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  obtain ⟨m, rfl⟩ : ∃ j, n = (k + 1) + (j + 1) := ⟨n - (k + 2), by omega⟩
  simp only [Nat.add_sub_cancel, show k + 1 + (m + 1) - 1 = k + m + 1 by omega, show k + 1 + (m + 1) = k + m + 2 by omega]
  have f : ∀ {n k j : ℕ}, n = k + j → (n.choose k : ℚ) * (k.factorial * j.factorial) = n.factorial := by
    rintro n k j rfl; rw [← mul_assoc]; have := Nat.choose_mul_factorial_mul_factorial (Nat.le_add_right k j); rw [Nat.add_sub_cancel_left] at this; exact_mod_cast this
  have a1 := f (show k + m + 1 = k + (m + 1) by omega)
  have a2 := f (show k + m + 2 = (k + 1 + 1) + m by omega)
  have a3 := f (show k + m + 2 + 1 = (k + 1) + (m + 2) by omega)
  have b1 := f (show k + m + 1 = (k + 1) + m by omega)
  have b2 := f (show k + m + 2 = k + (m + 2) by omega)
  have b3 := f (show k + m + 2 + 1 = (k + 1 + 1) + (m + 1) by omega)
  have p : ∀ n : ℕ, (n.factorial : ℚ) ≠ 0 := fun n => by exact_mod_cast n.factorial_ne_zero
  have h : ((k + m + 1).choose k * (k + m + 2).choose (k + 1 + 1) * (k + m + 2 + 1).choose (k + 1) : ℚ) *
      ((k.factorial * (m + 1).factorial) * ((k + 1 + 1).factorial * m.factorial) * ((k + 1).factorial * (m + 2).factorial)) =
      ((k + m + 1).choose (k + 1) * (k + m + 2).choose k * (k + m + 2 + 1).choose (k + 1 + 1) : ℚ) *
      ((k.factorial * (m + 1).factorial) * ((k + 1 + 1).factorial * m.factorial) * ((k + 1).factorial * (m + 2).factorial)) := by
    calc _ = ((k + m + 1).factorial : ℚ) * (k + m + 2).factorial * (k + m + 2 + 1).factorial := by rw [← a1, ← a2, ← a3]; ring
      _ = _ := by rw [← b1, ← b2, ← b3]; ring
  have := mul_right_cancel₀ (by simp [p]) h
  exact_mod_cast this

/-! ### Ugly duckling -/

open Finset in
/-- Q2473965, **Ugly duckling theorem**: a predicate on a finite set of `n` objects is a subset (its extension). Any two different objects
share the same number of predicates, `2 ^ (n - 2)`, whichever they are. The same holds if only the predicates with a given number
`r` of objects are counted: the number is `C(n - 2, r - 2)`. So no pair of objects is more similar than another one, unless some
predicates get more weight. -/
theorem ugly_duckling {α : Type*} [Fintype α] [DecidableEq α] {x y : α} (h : x ≠ y) :
    #{S : Finset α | x ∈ S ∧ y ∈ S} = 2 ^ (Fintype.card α - 2) ∧
      ∀ r, #{S : Finset α | (x ∈ S ∧ y ∈ S) ∧ #S = r + 2} = (Fintype.card α - 2).choose r := by
  constructor
  · have : ({S : Finset α | x ∈ S ∧ y ∈ S} : Finset (Finset α)) = Icc {x, y} univ := by
      ext S; simp [Finset.insert_subset_iff]
    rw [this, card_Icc_finset (subset_univ _), card_pair h, card_univ]
  · intro r
    rw [← card_pair h, ← card_univ, ← card_sdiff_of_subset (subset_univ _), ← card_powersetCard]
    refine card_bij' (fun S _ => S \ {x, y}) (fun S _ => S ∪ {x, y}) ?_ ?_ ?_ ?_
    · intro S hS
      obtain ⟨⟨h1, h2⟩, h3⟩ := (mem_filter.1 hS).2
      have hs : {x, y} ⊆ S := by simp [insert_subset_iff, h1, h2]
      rw [mem_powersetCard, card_sdiff_of_subset hs, h3, card_pair h]
      exact ⟨sdiff_subset_sdiff (subset_univ _) subset_rfl, by omega⟩
    · intro S hS
      obtain ⟨h1, h2⟩ := mem_powersetCard.1 hS
      have hd : Disjoint S {x, y} := (subset_sdiff.1 h1).2
      simp only [mem_filter, mem_univ, true_and]
      exact ⟨by simp, by rw [card_union_of_disjoint hd, h2, card_pair h]⟩
    · intro S hS
      obtain ⟨⟨h1, h2⟩, h3⟩ := (mem_filter.1 hS).2
      exact sdiff_union_of_subset (by simp [insert_subset_iff, h1, h2])
    · intro S hS
      exact union_sdiff_cancel_right (subset_sdiff.1 (mem_powersetCard.1 hS).1).2

/-! ### Abel -/

open Finset in
/-- The right-hand side of Abel's identity without the factor `x ^ (-1)` in the first summand. -/
def abelSum {R : Type*} [CommRing R] (n : ℕ) (x y z : R) : R :=
  y ^ n + ∑ k ∈ range n, (n.choose (k + 1) : R) * x * (x - (k + 1) * z) ^ k * (y + (k + 1) * z) ^ (n - (k + 1))

open Finset Polynomial in
theorem abel_at_neg (n : ℕ) (x z : ℝ) : abelSum (n + 1) x (-x) z = 0 := by
  have hP : ((C x - C z * X : ℝ[X]) ^ n).natDegree < n + 1 := by
    refine Nat.lt_succ_of_le (natDegree_pow_le.trans ?_)
    calc n * (C x - C z * X : ℝ[X]).natDegree ≤ n * 1 := Nat.mul_le_mul_left _ (by compute_degree)
      _ = n := mul_one n
  have h := congrFun (Polynomial.fwdDiff_iter_eq_zero_of_degree_lt hP) 0
  rw [fwdDiff_iter_eq_sum_shift, Finset.sum_range_succ'] at h
  simp only [Pi.zero_apply, eval_pow, eval_sub, eval_C, eval_mul, eval_X, zsmul_eq_mul, nsmul_eq_mul] at h
  have e : abelSum (n + 1) x (-x) z = x * 0 := by
    rw [← h, abelSum, mul_add, Finset.mul_sum, add_comm]
    congr 1
    · refine Finset.sum_congr rfl fun k hk => ?_
      have hk := Finset.mem_range.1 hk
      have e1 : (-x + (k + 1) * z) ^ (n + 1 - (k + 1)) = (-1) ^ (n + 1 - (k + 1)) * (x - (k + 1) * z) ^ (n - k) := by
        rw [show n + 1 - (k + 1) = n - k by omega, ← mul_pow]; congr 1; ring
      have e2 : (x - (k + 1) * z) ^ n = (x - (k + 1) * z) ^ k * (x - (k + 1) * z) ^ (n - k) := by
        rw [← pow_add]; congr 1; omega
      rw [e1]; push_cast
      rw [show x - z * (0 + (k + 1) * 1) = x - (k + 1) * z by ring, e2]; ring
    · push_cast; rw [neg_pow]; simp; ring
  rw [e, mul_zero]

open Finset in
theorem abel_real (n : ℕ) (x z : ℝ) : ∀ y, abelSum n x y z = (x + y) ^ n := by
  induction n with
  | zero => intro y; simp [abelSum]
  | succ n ih =>
    have hd : ∀ y, HasDerivAt (fun y => abelSum (n + 1) x y z - (x + y) ^ (n + 1)) 0 y := by
      intro y
      have h1 : HasDerivAt (fun y : ℝ => y ^ (n + 1)) ((n + 1 : ℕ) * y ^ n * 1) y := (hasDerivAt_id y).pow (n + 1)
      have h2 : HasDerivAt (fun y : ℝ => (x + y) ^ (n + 1)) ((n + 1 : ℕ) * (x + y) ^ n * 1) y :=
        ((hasDerivAt_id y).const_add x).pow (n + 1)
      have h3 : ∀ k ∈ range (n + 1), HasDerivAt (fun y : ℝ =>
          ((n + 1).choose (k + 1) : ℝ) * x * (x - (k + 1) * z) ^ k * (y + (k + 1) * z) ^ (n + 1 - (k + 1)))
          (((n + 1).choose (k + 1) : ℝ) * x * (x - (k + 1) * z) ^ k *
            ((n + 1 - (k + 1) : ℕ) * (y + (k + 1) * z) ^ (n + 1 - (k + 1) - 1) * 1)) y := fun k _ =>
        (((hasDerivAt_id y).add_const _).pow _).const_mul _
      have h4 := (h1.add (HasDerivAt.fun_sum h3)).sub h2
      refine (h4.congr_deriv ?_).congr_of_eventuallyEq (.of_forall fun y => rfl)
      symm
      rw [sum_range_succ, show n + 1 - (n + 1) = 0 by omega, ← ih y, abelSum, mul_one, mul_one, mul_add, Finset.mul_sum]
      have h5 : ∀ k ∈ range n, ((n + 1).choose (k + 1) : ℝ) * x * (x - (k + 1) * z) ^ k *
            ((n + 1 - (k + 1) : ℕ) * (y + (k + 1) * z) ^ (n + 1 - (k + 1) - 1) * 1) =
          ((n + 1 : ℕ) : ℝ) * ((n.choose (k + 1) : ℝ) * x * (x - (k + 1) * z) ^ k * (y + (k + 1) * z) ^ (n - (k + 1))) := by
        intro k _
        have h6 : (n.choose (k + 1) : ℝ) * ((n + 1 : ℕ) : ℝ) = (n + 1).choose (k + 1) * ((n + 1 - (k + 1) : ℕ) : ℝ) := by
          exact_mod_cast Nat.choose_mul_succ_eq n (k + 1)
        rw [show n + 1 - (k + 1) - 1 = n - (k + 1) by omega]
        linear_combination (-(x * (x - (k + 1) * z) ^ k * (y + (k + 1) * z) ^ (n - (k + 1)))) * h6
      rw [sum_congr rfl h5]; push_cast; ring
    have hc := is_const_of_deriv_eq_zero (fun y => (hd y).differentiableAt) (fun y => (hd y).deriv)
    intro y
    have := hc y (-x)
    simp only [abel_at_neg, add_neg_cancel, zero_pow (Nat.succ_ne_zero n), sub_zero] at this
    linarith

open Finset in
/-- Abel's identity over any commutative ring. The summand for `k = 0`, which is `y ^ n`, stands in front of the sum. -/
theorem abel_ring {R : Type*} [CommRing R] (n : ℕ) (x y z : R) :
    (x + y) ^ n = y ^ n + ∑ k ∈ range n,
      (n.choose (k + 1) : R) * x * (x - (k + 1) * z) ^ k * (y + (k + 1) * z) ^ (n - (k + 1)) := by
  have h : ∀ {A B : Type} [CommRing A] [CommRing B] (f : A →+* B) (a b c : A), f (abelSum n a b c) = abelSum n (f a) (f b) (f c) := by
    intro A B _ _ f a b c; simp [abelSum]
  let X : Fin 3 → MvPolynomial (Fin 3) ℤ := MvPolynomial.X
  have h1 : abelSum n (X 0) (X 1) (X 2) = (X 0 + X 1) ^ n := by
    refine MvPolynomial.map_injective (Int.castRingHom ℝ) Int.cast_injective ?_
    refine MvPolynomial.funext fun v => ?_
    have := h ((MvPolynomial.eval v).comp (MvPolynomial.map (Int.castRingHom ℝ))) (X 0) (X 1) (X 2)
    rw [RingHom.comp_apply] at this
    rw [this, abel_real]; simp [X]
  have h2 := congrArg (MvPolynomial.aeval (R := ℤ) ![x, y, z]) h1
  simp only [abelSum, X, map_add, map_pow, map_sum, map_mul, map_sub, map_natCast, map_one, MvPolynomial.aeval_X] at h2
  simpa using h2.symm

open Finset in
/-- Q268031, **Abel's binomial theorem**: `(x + y) ^ n = ∑ k ≤ n, C(n, k) * x * (x - k z) ^ (k - 1) * (y + k z) ^ (n - k)` for
`x ≠ 0` in a field. The exponent `k - 1` is an integer; it is `-1` for `k = 0`. For `z = 0` this is the binomial theorem. -/
theorem abel {K : Type*} [Field K] (n : ℕ) {x : K} (hx : x ≠ 0) (y z : K) :
    (x + y) ^ n = ∑ k ∈ range (n + 1), (n.choose k : K) * x * (x - k * z) ^ ((k : ℤ) - 1) * (y + k * z) ^ (n - k) := by
  rw [abel_ring n x y z, sum_range_succ', add_comm]
  congr 1
  · refine sum_congr rfl fun k _ => ?_
    push_cast; rw [add_sub_cancel_right, zpow_natCast]
  · simp [hx]

end Thousand.Counting
