import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic

/-!
# The Lee–Yang theorem

`V` is a finite set of sites, and `a i j ∈ [0, 1]` are symmetric weights. The Lee–Yang polynomial is
`∑_{S ⊆ V} z^|S| ∏_{i ∈ S, j ∉ S} a i j`; for `a i j = e^{-2 β J i j}` it is, up to a factor without zeros, the
partition function of the Ising ferromagnet with `z = e^{-2 β h}`.
-/

set_option autoImplicit false

open Finset Complex ComplexConjugate

namespace Thousand.LeeYang

/-! ### Polynomials in two variables of degree at most one in each variable -/

/-- The polynomial `A + B z + C w + D z w` has no zeros in the open bidisc. -/
def NoZero (A B C D : ℂ) : Prop := ∀ z w : ℂ, ‖z‖ < 1 → ‖w‖ < 1 → A + B * z + C * w + D * z * w ≠ 0

theorem NoZero.le {A B C D : ℂ} (h : NoZero A B C D) {z : ℂ} (hz : ‖z‖ < 1) : ‖C + D * z‖ ≤ ‖A + B * z‖ := by
  by_contra hlt
  rw [not_le] at hlt
  have h0 : C + D * z ≠ 0 := by intro h1; rw [h1, norm_zero] at hlt; exact (norm_nonneg _).not_gt hlt
  refine h z (-(A + B * z) / (C + D * z)) hz ?_ (by
    have : (C + D * z) * (-(A + B * z) / (C + D * z)) = -(A + B * z) := mul_div_cancel₀ _ h0
    linear_combination this)
  rw [norm_div, norm_neg, div_lt_one (norm_pos_iff.2 h0)]
  exact hlt

theorem NoZero.ne_zero {A B C D : ℂ} (h : NoZero A B C D) : A ≠ 0 := by
  have := h 0 0 (by simp) (by simp); simpa using this

theorem NoZero.swap {A B C D : ℂ} (h : NoZero A B C D) : NoZero A C B D := fun z w hz hw h0 =>
  h w z hw hz (by linear_combination h0)

theorem normSq_add_mul (A B z : ℂ) :
    normSq (A + B * z) = normSq A + normSq B * normSq z + 2 * (A * conj (B * z)).re := by
  rw [normSq_add, normSq_mul]

/-- The key step: the mixed coefficients may be multiplied by `a ∈ [0, 1]`. -/
theorem NoZero.scale {A B C D : ℂ} (h : NoZero A B C D) {a : ℝ} (ha0 : 0 ≤ a) (ha1 : a ≤ 1) :
    NoZero A (a * B) (a * C) D := by
  have hle {x y : ℂ} (hxy : ‖x‖ ≤ ‖y‖) : normSq x ≤ normSq y := by
    rw [normSq_eq_norm_sq, normSq_eq_norm_sq]; gcongr
  have key {z : ℂ} (hz : ‖z‖ < 1) : ‖a * C + D * z‖ ≤ ‖A + a * B * z‖ := by
    have h1 := hle (h.le hz)
    have h1' := hle (h.swap.le hz)
    have hz' : ‖-z‖ < 1 := by rwa [norm_neg]
    have h2 := hle (h.le hz')
    have h2' := hle (h.swap.le hz')
    have h3 : normSq (a * C + D * z) ≤ normSq (A + a * B * z) := by
      rw [normSq_add_mul, normSq_add_mul] at h1 h2 h1' h2' ⊢
      have e1 : (a * C * conj (D * z)).re = a * (C * conj (D * z)).re := by
        rw [mul_assoc, re_ofReal_mul]
      have e2 : (A * conj (a * B * z)).re = a * (A * conj (B * z)).re := by
        rw [mul_assoc, map_mul, conj_ofReal, ← mul_assoc, mul_comm A, mul_assoc, re_ofReal_mul]
      simp only [normSq_neg, mul_neg, map_neg, neg_re] at h2 h2'
      rw [e1, e2, normSq_mul, normSq_mul, normSq_ofReal]
      set r := normSq z
      set x := (A * conj (B * z)).re
      set y := (C * conj (D * z)).re
      -- `X = |A|² - r |D|²`, `Y = r |B|² - |C|²`
      have hX : normSq B * r - normSq C ≤ normSq A - normSq D * r := by
        have hr1 : r ≤ 1 := by
          rw [show r = ‖z‖ ^ 2 from normSq_eq_norm_sq z]; exact pow_le_one₀ (norm_nonneg _) hz.le
        nlinarith [mul_nonneg (sub_nonneg.2 hr1) (normSq_nonneg B), mul_nonneg (sub_nonneg.2 hr1) (normSq_nonneg C)]
      have hX' : 0 ≤ normSq A - normSq D * r - a * (normSq B * r - normSq C) := by
        have hr : 0 ≤ normSq A - normSq D * r := by linarith
        rcases le_or_gt 0 (normSq B * r - normSq C) with h5 | h5
        · nlinarith
        · nlinarith
      nlinarith [mul_nonneg (sub_nonneg.2 ha1) hX', mul_nonneg ha0 (show 0 ≤ normSq A + normSq B * r + 2 * x -
        (normSq C + normSq D * r + 2 * y) by linarith)]
    rw [normSq_eq_norm_sq, normSq_eq_norm_sq] at h3
    exact (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).1 h3
  intro z w hz hw h0
  have hA := norm_pos_iff.2 h.ne_zero
  have hB : ‖B‖ ≤ ‖A‖ := by simpa using h.swap.le (z := 0) (by simp)
  have h1 : A + a * B * z ≠ 0 := by
    intro h1
    have h2 : ‖A‖ = a * ‖B‖ * ‖z‖ := by
      rw [eq_neg_of_add_eq_zero_left h1, norm_neg, norm_mul, norm_mul, norm_real, Real.norm_of_nonneg ha0]
    have h3 : a * ‖B‖ ≤ ‖A‖ := (mul_le_of_le_one_left (norm_nonneg _) ha1).trans hB
    have h4 : a * ‖B‖ * ‖z‖ ≤ ‖A‖ * ‖z‖ := by gcongr
    nlinarith
  have h2 : ‖A + a * B * z‖ = ‖w‖ * ‖a * C + D * z‖ := by
    rw [← norm_mul, ← norm_neg (w * _)]; congr 1; linear_combination h0
  have h3 : ‖w‖ * ‖a * C + D * z‖ ≤ ‖w‖ * ‖A + a * B * z‖ := by gcongr; exact key hz
  have := norm_pos_iff.2 h1
  nlinarith

/-! ### Polynomials in many variables -/

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- The polynomial `∑_S c(S) ∏_{i ∈ S} z i`. -/
noncomputable def poly (c : Finset V → ℂ) (z : V → ℂ) : ℂ := ∑ S : Finset V, c S * ∏ i ∈ S, z i

/-- The four parts of the polynomial with respect to two variables. -/
theorem exists_split (c : Finset V → ℂ) {u v : V} (huv : u ≠ v) (z : V → ℂ) :
    ∃ A B C D : ℂ, ∀ (a : ℂ) (x y : ℂ),
      poly (fun S => if (u ∈ S ↔ v ∈ S) then c S else a * c S) (Function.update (Function.update z u x) v y) =
        A + a * B * x + a * C * y + D * x * y := by
  set s : Finset V := (univ.erase v).erase u with hs
  have hus : u ∉ s := by simp [hs]
  have hvs : v ∉ s := by simp [hs]
  have hvs' : u ∉ insert v s := by simp [hus, huv]
  have huniv : (univ : Finset (Finset V)) = (insert u (insert v s)).powerset := by
    rw [hs, insert_eq u, union_comm, ← powerset_univ]
    congr 1; ext i; by_cases h1 : i = u <;> by_cases h2 : i = v <;> simp [h1, h2]
  refine ⟨∑ S ∈ s.powerset, c S * ∏ i ∈ S, z i, ∑ S ∈ s.powerset, c (insert u S) * ∏ i ∈ S, z i,
    ∑ S ∈ s.powerset, c (insert v S) * ∏ i ∈ S, z i, ∑ S ∈ s.powerset, c (insert u (insert v S)) * ∏ i ∈ S, z i,
    fun a x y => ?_⟩
  rw [poly, huniv, sum_powerset_insert hvs', sum_powerset_insert hvs, sum_powerset_insert hvs]
  simp only [mul_sum, sum_mul, ← sum_add_distrib]
  refine sum_congr rfl fun S hS => ?_
  have hu : u ∉ S := fun h => hus (mem_powerset.1 hS h)
  have hv : v ∉ S := fun h => hvs (mem_powerset.1 hS h)
  have hu' : u ∉ insert v S := by simp [hu, huv]
  have hp : ∏ i ∈ S, Function.update (Function.update z u x) v y i = ∏ i ∈ S, z i :=
    prod_congr rfl fun i hi => by
      rw [Function.update_of_ne (ne_of_mem_of_not_mem hi hv), Function.update_of_ne (ne_of_mem_of_not_mem hi hu)]
  rw [prod_insert hv, prod_insert hu, prod_insert hu', prod_insert hv, hp]
  simp only [Function.update_self, Function.update_of_ne huv, mem_insert, hu, hv, huv, huv.symm, or_false, true_or,
    or_true, iff_true, iff_false, false_iff, true_iff, not_true_eq_false, if_true, if_false]
  ring

/-- If a polynomial has no zeros in the open polydisc, then this remains true if the coefficients of the sets that
separate `u` and `v` are multiplied by `a ∈ [0, 1]`. -/
theorem scale_edge {c : Finset V → ℂ} (h : ∀ z : V → ℂ, (∀ i, ‖z i‖ < 1) → poly c z ≠ 0) (u v : V) {a : ℝ}
    (ha0 : 0 ≤ a) (ha1 : a ≤ 1) (z : V → ℂ) (hz : ∀ i, ‖z i‖ < 1) :
    poly (fun S => if (u ∈ S ↔ v ∈ S) then c S else a * c S) z ≠ 0 := by
  by_cases huv : u = v
  · subst huv; simpa using h z hz
  obtain ⟨A, B, C, D, hsplit⟩ := exists_split c huv z
  have hone (w : V → ℂ) : poly (fun S => if (u ∈ S ↔ v ∈ S) then c S else 1 * c S) w = poly c w := by
    simp only [one_mul, ite_self]
  have h1 : NoZero A B C D := by
    intro x y hx hy
    have h2 := hsplit 1 x y
    rw [hone, one_mul, one_mul] at h2
    rw [← h2]
    refine h _ fun i => ?_
    by_cases hiv : i = v
    · subst hiv; rwa [Function.update_self]
    · rw [Function.update_of_ne hiv]
      by_cases hiu : i = u
      · subst hiu; rwa [Function.update_self]
      · rw [Function.update_of_ne hiu]; exact hz i
  have h3 := hsplit a (z u) (z v)
  rw [Function.update_eq_self, Function.update_eq_self] at h3
  rw [h3]
  exact h1.scale ha0 ha1 _ _ (hz u) (hz v)

/-- The Lee–Yang polynomial in many variables. -/
theorem poly_ne_zero {a : V → V → ℝ} (ha0 : ∀ i j, 0 ≤ a i j) (ha1 : ∀ i j, a i j ≤ 1) (E : Finset (V × V)) (z : V → ℂ)
    (hz : ∀ i, ‖z i‖ < 1) :
    poly (fun S => ∏ q ∈ E, if (q.1 ∈ S ↔ q.2 ∈ S) then (1 : ℂ) else a q.1 q.2) z ≠ 0 := by
  induction E using Finset.induction_on generalizing z with
  | empty =>
    have : poly (fun S : Finset V => ∏ q ∈ (∅ : Finset (V × V)), if (q.1 ∈ S ↔ q.2 ∈ S) then (1 : ℂ) else a q.1 q.2) z
        = ∏ i, (1 + z i) := by
      rw [prod_one_add, poly]; simp
    rw [this, prod_ne_zero_iff]
    intro i _ h
    have h1 : ‖z i‖ = 1 := by rw [eq_neg_of_add_eq_zero_right h]; simp
    exact (hz i).ne h1
  | insert q E hq ih =>
    have h1 := scale_edge ih q.1 q.2 (ha0 q.1 q.2) (ha1 q.1 q.2) z hz
    convert h1 using 2
    ext S
    rw [prod_insert hq]
    split_ifs <;> simp

/-! ### The Lee–Yang theorem -/

/-- The Lee–Yang polynomial `∑_S z^|S| ∏_{i ∈ S, j ∉ S} a i j`. -/
noncomputable def leeYang (a : V → V → ℝ) (z : ℂ) : ℂ := ∑ S : Finset V, (∏ i ∈ S, ∏ j ∈ Sᶜ, (a i j : ℂ)) * z ^ #S

/-- The product over all ordered pairs of sites that are separated by `S`. -/
theorem prod_pairs (b : V → V → ℂ) (S : Finset V) :
    (∏ q : V × V, if (q.1 ∈ S ↔ q.2 ∈ S) then (1 : ℂ) else b q.1 q.2) =
      (∏ i ∈ S, ∏ j ∈ Sᶜ, b i j) * ∏ i ∈ S, ∏ j ∈ Sᶜ, b j i := by
  rw [← univ_product_univ, prod_product, ← prod_mul_prod_compl S]
  congr 1
  · refine prod_congr rfl fun i hi => ?_
    rw [← prod_mul_prod_compl S, prod_congr rfl fun j hj => if_pos (by simp [hi, hj]), prod_const_one, one_mul]
    exact prod_congr rfl fun j hj => if_neg (by simp [hi, mem_compl.1 hj])
  · rw [prod_comm (s := S)]
    refine prod_congr rfl fun i hi => ?_
    have hi := mem_compl.1 hi
    rw [← prod_mul_prod_compl S, mul_comm, prod_congr rfl fun j hj => if_pos (by simp [hi, mem_compl.1 hj]),
      prod_const_one, one_mul]
    exact prod_congr rfl fun j hj => if_neg (by simp [hi, hj])

theorem leeYang_ne_zero {a : V → V → ℝ} (hsymm : ∀ i j, a i j = a j i) (ha0 : ∀ i j, 0 ≤ a i j)
    (ha1 : ∀ i j, a i j ≤ 1) {z : ℂ} (hz : ‖z‖ < 1) : leeYang a z ≠ 0 := by
  have h := poly_ne_zero (a := fun i j => √(a i j)) (fun i j => Real.sqrt_nonneg _)
    (fun i j => Real.sqrt_le_one.2 (ha1 i j)) univ (fun _ => z) fun _ => hz
  convert h using 1
  refine sum_congr rfl fun S _ => ?_
  change _ = (∏ q : V × V, if (q.1 ∈ S ↔ q.2 ∈ S) then (1 : ℂ) else ((√(a q.1 q.2) : ℝ) : ℂ)) * ∏ i ∈ S, z
  rw [prod_pairs fun i j => ((√(a i j) : ℝ) : ℂ), prod_const, ← prod_mul_distrib]
  congr 1
  refine prod_congr rfl fun i _ => ?_
  rw [← prod_mul_distrib]
  refine prod_congr rfl fun j _ => ?_
  rw [hsymm j i, ← ofReal_mul, Real.mul_self_sqrt (ha0 i j)]

/-- The symmetry `S ↦ V \ S`. -/
theorem leeYang_inv {a : V → V → ℝ} (hsymm : ∀ i j, a i j = a j i) {z : ℂ} (hz : z ≠ 0) :
    leeYang a z = z ^ Fintype.card V * leeYang a z⁻¹ := by
  rw [leeYang, leeYang, mul_sum]
  refine sum_nbij' (fun S => Sᶜ) (fun S => Sᶜ) (by simp) (by simp) (by simp) (by simp) fun S _ => ?_
  have h1 : ∏ i ∈ Sᶜ, ∏ j ∈ Sᶜᶜ, (a i j : ℂ) = ∏ i ∈ S, ∏ j ∈ Sᶜ, (a i j : ℂ) := by
    rw [compl_compl, prod_comm]
    exact prod_congr rfl fun i _ => prod_congr rfl fun j _ => by rw [hsymm]
  have h2 : z ^ Fintype.card V = z ^ #S * z ^ #Sᶜ := by rw [← pow_add, card_add_card_compl]
  rw [h1, h2, inv_pow]
  have := pow_ne_zero #Sᶜ hz
  field_simp

/-- The **circle theorem** for the polynomial: all zeros of the Lee–Yang polynomial lie on the unit circle. -/
theorem circle_theorem {a : V → V → ℝ} (hsymm : ∀ i j, a i j = a j i) (ha0 : ∀ i j, 0 ≤ a i j)
    (ha1 : ∀ i j, a i j ≤ 1) {z : ℂ} (hz : leeYang a z = 0) : ‖z‖ = 1 := by
  rcases lt_trichotomy ‖z‖ 1 with h | h | h
  · exact absurd hz (leeYang_ne_zero hsymm ha0 ha1 h)
  · exact h
  · have hz0 : z ≠ 0 := by rintro rfl; simp at h; linarith
    rw [leeYang_inv hsymm hz0, mul_eq_zero, or_iff_right (pow_ne_zero _ hz0)] at hz
    refine absurd hz (leeYang_ne_zero hsymm ha0 ha1 ?_)
    rw [norm_inv]; exact inv_lt_one_of_one_lt₀ h

/-- The value `σ i` of the spin at the site `i`, if `S` is the set of the sites with the spin `-1`. -/
def spin (S : Finset V) (i : V) : ℝ := if i ∈ S then -1 else 1

/-- The partition function of the Ising model with the pair interactions `J` at the inverse temperature `β` in the
complex magnetic field `h`: the sum of `exp (β (½ ∑ i j, J i j σ i σ j + h ∑ i, σ i))` over all configurations `σ`. -/
noncomputable def partitionFunction (J : V → V → ℝ) (β : ℝ) (h : ℂ) : ℂ :=
  ∑ S : Finset V, exp (β * ((1 / 2 * ∑ i, ∑ j, J i j * spin S i * spin S j : ℝ) + h * ∑ i, (spin S i : ℂ)))

theorem sum_spin (S : Finset V) : ∑ i, (spin S i : ℂ) = Fintype.card V - 2 * #S := by
  have h1 (i : V) : (spin S i : ℂ) = 1 - 2 * (if i ∈ S then 1 else 0) := by
    unfold spin; split_ifs <;> push_cast <;> ring
  rw [sum_congr rfl fun i _ => h1 i, sum_sub_distrib, ← mul_sum]; simp

theorem sum_pairs_spin {J : V → V → ℝ} (hsymm : ∀ i j, J i j = J j i) (S : Finset V) :
    ∑ i, ∑ j, J i j * spin S i * spin S j = ∑ i, ∑ j, J i j - 4 * ∑ i ∈ S, ∑ j ∈ Sᶜ, J i j := by
  have h1 (i j : V) : J i j * spin S i * spin S j =
      J i j - 2 * (if i ∈ S then (if j ∈ Sᶜ then J i j else 0) else 0) -
        2 * (if j ∈ S then (if i ∈ Sᶜ then J j i else 0) else 0) := by
    unfold spin
    rw [hsymm j i]
    by_cases hi : i ∈ S <;> by_cases hj : j ∈ S <;> simp [hi, hj] <;> ring
  have h2 : ∑ i, ∑ j, (if i ∈ S then (if j ∈ Sᶜ then J i j else 0) else 0) = ∑ i ∈ S, ∑ j ∈ Sᶜ, J i j := by
    calc _ = ∑ i, if i ∈ S then ∑ j ∈ Sᶜ, J i j else 0 := by
          refine sum_congr rfl fun i _ => ?_
          split_ifs
          · rw [sum_ite_mem, univ_inter]
          · exact sum_const_zero
      _ = _ := by rw [sum_ite_mem, univ_inter]
  simp only [h1, sum_sub_distrib, ← mul_sum]
  rw [h2, sum_comm (f := fun i j => if j ∈ S then (if i ∈ Sᶜ then J j i else 0) else 0), h2]; ring

theorem partitionFunction_eq {J : V → V → ℝ} (hsymm : ∀ i j, J i j = J j i) (β : ℝ) (h : ℂ) :
    partitionFunction J β h = exp (β * ((1 / 2 * ∑ i, ∑ j, J i j : ℝ) + h * Fintype.card V)) *
      leeYang (fun i j => Real.exp (-(2 * β * J i j))) (exp (-(2 * β * h))) := by
  rw [partitionFunction, leeYang, mul_sum]
  refine sum_congr rfl fun S _ => ?_
  have h1 : (∏ i ∈ S, ∏ j ∈ Sᶜ, ((Real.exp (-(2 * β * J i j)) : ℝ) : ℂ)) =
      exp (-(2 * β * (∑ i ∈ S, ∑ j ∈ Sᶜ, J i j : ℝ))) := by
    simp only [ofReal_exp, ← exp_sum]
    push_cast
    simp only [mul_sum, sum_neg_distrib]
  rw [h1, ← exp_nat_mul, ← exp_add, ← exp_add, sum_spin, sum_pairs_spin hsymm]
  congr 1; push_cast; ring

/-- Q6516611, **Lee–Yang theorem**: consider an Ising model on a finite set of sites with ferromagnetic pair interactions
`J i j = J j i ≥ 0` at the inverse temperature `β > 0`. All zeros of the partition function, as a function of the complex
magnetic field `h`, are purely imaginary; in other words, the zeros in the variable `z = exp (-2 β h)` lie on the unit
circle. -/
theorem lee_yang {J : V → V → ℝ} (hsymm : ∀ i j, J i j = J j i) (hJ : ∀ i j, 0 ≤ J i j) {β : ℝ} (hβ : 0 < β) {h : ℂ}
    (hz : partitionFunction J β h = 0) : h.re = 0 ∧ ‖exp (-(2 * β * h))‖ = 1 := by
  rw [partitionFunction_eq hsymm, mul_eq_zero, or_iff_right (exp_ne_zero _)] at hz
  have h1 := circle_theorem (fun i j => by rw [hsymm]) (fun i j => (Real.exp_pos _).le)
    (fun i j => Real.exp_le_one_iff.2 (by have := mul_nonneg hβ.le (hJ i j); linarith)) hz
  refine ⟨?_, h1⟩
  rw [norm_exp, Real.exp_eq_one_iff] at h1
  have h2 : (-(2 * β * h)).re = -(2 * β * h.re) := by simp
  rw [h2] at h1
  have := mul_ne_zero two_ne_zero hβ.ne'
  simpa [hβ.ne'] using h1

end Thousand.LeeYang
