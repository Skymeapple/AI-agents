import Mathlib.RingTheory.Polynomial.Cyclotomic.Eval
import Mathlib.RingTheory.Polynomial.ScaleRoots
import Mathlib.RingTheory.IntegralClosure.IntegrallyClosed
import Mathlib.NumberTheory.LucasLehmer
import Mathlib.Data.Nat.Fib.Basic
import Mathlib.Tactic

/-! # Carmichael's theorem on primitive prime divisors of Lucas sequences -/

open Polynomial Finset

namespace Thousand.Number3Carmichael

/-- The Lucas sequence of the first kind: `U 0 = 0`, `U 1 = 1` and `U (n + 2) = P * U (n + 1) - Q * U n`. -/
def U (P Q : ℤ) : ℕ → ℤ
  | 0 => 0
  | 1 => 1
  | n + 2 => P * U P Q (n + 1) - Q * U P Q n

/-- The Lucas sequence of the second kind. -/
def V (P Q : ℤ) : ℕ → ℤ
  | 0 => 2
  | 1 => P
  | n + 2 => P * V P Q (n + 1) - Q * V P Q n

variable {P Q : ℤ}

theorem U_zero : U P Q 0 = 0 := rfl
theorem U_one : U P Q 1 = 1 := rfl
theorem U_succ (n : ℕ) : U P Q (n + 2) = P * U P Q (n + 1) - Q * U P Q n := rfl
theorem U_two : U P Q 2 = P := by rw [U_succ, U_zero, U_one]; ring
theorem V_succ (n : ℕ) : V P Q (n + 2) = P * V P Q (n + 1) - Q * V P Q n := rfl

/-! ### Identities -/

theorem U_add (m : ℕ) : ∀ k, U P Q (m + 1 + k) = U P Q (m + 1) * U P Q (k + 1) - Q * U P Q m * U P Q k
  | 0 => by rw [U_one, U_zero]; ring_nf
  | 1 => by rw [show m + 1 + 1 = m + 2 by ring, U_succ, U_one, U_two]; ring
  | k + 2 => by
    rw [show m + 1 + (k + 2) = (m + 1 + k) + 2 by ring, U_succ, show m + 1 + k + 1 = m + 1 + (k + 1) by ring, U_add m (k + 1),
      U_add m k, U_succ (k + 1), U_succ k]
    ring

theorem U_docagne (d i : ℕ) : U P Q (i + d) * U P Q (i + 1) - U P Q i * U P Q (i + d + 1) = Q ^ i * U P Q d := by
  induction i with
  | zero => rw [U_one, U_zero, Nat.zero_add]; ring
  | succ i ih =>
    rw [show i + 1 + d = i + d + 1 by ring, show i + d + 1 + 1 = i + d + 2 by ring, show i + 1 + 1 = i + 2 by ring, U_succ,
      U_succ, pow_succ, mul_right_comm, ← ih]
    ring

/-- The two roots. -/
noncomputable def al (P Q : ℤ) : ℝ := (P + √((P : ℝ) ^ 2 - 4 * Q)) / 2
/-- The two roots. -/
noncomputable def be (P Q : ℤ) : ℝ := (P - √((P : ℝ) ^ 2 - 4 * Q)) / 2

theorem al_add_be : al P Q + be P Q = P := by rw [al, be]; ring

theorem al_mul_be (hD : 0 < P ^ 2 - 4 * Q) : al P Q * be P Q = Q := by
  have hD' : (0 : ℝ) < (P : ℝ) ^ 2 - 4 * Q := by exact_mod_cast hD
  have := Real.sq_sqrt hD'.le
  rw [al, be]; linear_combination (-1 / 4 : ℝ) * this

theorem al_ne_be (hD : 0 < P ^ 2 - 4 * Q) : al P Q - be P Q ≠ 0 := by
  have hD' : (0 : ℝ) < (P : ℝ) ^ 2 - 4 * Q := by exact_mod_cast hD
  have := Real.sqrt_pos.2 hD'
  rw [al, be]; linarith

theorem al_sq (hD : 0 < P ^ 2 - 4 * Q) : al P Q ^ 2 = P * al P Q - Q := by
  rw [← al_mul_be hD, ← al_add_be (P := P) (Q := Q)]; ring

theorem be_sq (hD : 0 < P ^ 2 - 4 * Q) : be P Q ^ 2 = P * be P Q - Q := by
  rw [← al_mul_be hD, ← al_add_be (P := P) (Q := Q)]; ring

theorem binet (hD : 0 < P ^ 2 - 4 * Q) : ∀ n, (U P Q n : ℝ) * (al P Q - be P Q) = al P Q ^ n - be P Q ^ n
  | 0 => by rw [U_zero]; simp
  | 1 => by rw [U_one]; simp
  | n + 2 => by
    rw [U_succ]; push_cast
    rw [sub_mul, mul_assoc, mul_assoc, binet hD (n + 1), binet hD n, pow_add _ n 2, pow_add _ n 2, al_sq hD, be_sq hD]; ring

theorem binetV (hD : 0 < P ^ 2 - 4 * Q) : ∀ n, (V P Q n : ℝ) = al P Q ^ n + be P Q ^ n
  | 0 => by rw [V]; norm_num
  | 1 => by rw [V, pow_one, pow_one, al_add_be]
  | n + 2 => by
    rw [V_succ]; push_cast
    rw [binetV hD (n + 1), binetV hD n, pow_add _ n 2, pow_add _ n 2, al_sq hD, be_sq hD]; ring

theorem V_sq (hD : 0 < P ^ 2 - 4 * Q) (m : ℕ) : V P Q m ^ 2 - 4 * Q ^ m = (P ^ 2 - 4 * Q) * U P Q m ^ 2 := by
  have h1 : ((V P Q m ^ 2 - 4 * Q ^ m : ℤ) : ℝ) = (((P ^ 2 - 4 * Q) * U P Q m ^ 2 : ℤ) : ℝ) := by
    push_cast
    have h2 : (P : ℝ) ^ 2 - 4 * Q = (al P Q - be P Q) ^ 2 := by
      rw [← al_mul_be hD, ← al_add_be (P := P) (Q := Q)]; ring
    rw [h2, ← mul_pow, mul_comm (al P Q - be P Q), binet hD, binetV hD, ← al_mul_be hD, mul_pow]; ring
  exact_mod_cast h1

theorem U_mul (hD : 0 < P ^ 2 - 4 * Q) (m : ℕ) : ∀ k, U P Q (m * k) = U P Q m * U (V P Q m) (Q ^ m) k
  | 0 => by simp [U_zero]
  | 1 => by simp [U_one]
  | k + 2 => by
    have h1 : U P Q (m * (k + 2)) = V P Q m * U P Q (m * (k + 1)) - Q ^ m * U P Q (m * k) := by
      have h2 : ((U P Q (m * (k + 2)) : ℤ) : ℝ) * (al P Q - be P Q) =
          ((V P Q m * U P Q (m * (k + 1)) - Q ^ m * U P Q (m * k) : ℤ) : ℝ) * (al P Q - be P Q) := by
        push_cast
        rw [sub_mul, mul_assoc, mul_assoc, binet hD, binet hD, binet hD, binetV hD, ← al_mul_be hD]
        simp only [mul_add, pow_add, mul_one, mul_two, mul_pow]; ring
      exact_mod_cast mul_right_cancel₀ (al_ne_be hD) h2
    rw [h1, U_mul hD m (k + 1), U_mul hD m k, U_succ]; ring

theorem U_even (hD : 0 < P ^ 2 - 4 * Q) (m : ℕ) : U P Q (m * 2) = U P Q m * V P Q m := by rw [U_mul hD, U_two]

/-- Modulo the discriminant, `2 ^ k * U (k + 1)` is `(k + 1) * P ^ k`. -/
theorem U_mod (P Q : ℤ) : ∀ k : ℕ, (P ^ 2 - 4 * Q) ∣ 2 ^ k * U P Q (k + 1) - (k + 1) * P ^ k
  | 0 => by simp [U_one]
  | 1 => by rw [U_two]; simp
  | k + 2 => by
    obtain ⟨a, ha⟩ := U_mod P Q (k + 1)
    obtain ⟨b, hb⟩ := U_mod P Q k
    refine ⟨2 * P * a - 4 * Q * b + (k + 1) * P ^ k, ?_⟩
    rw [U_succ]
    push_cast at ha hb ⊢
    have ha' : 2 ^ (k + 1) * U P Q (k + 1 + 1) = (P ^ 2 - 4 * Q) * a + (k + 1 + 1) * P ^ (k + 1) := by linarith
    have hb' : 2 ^ k * U P Q (k + 1) = (P ^ 2 - 4 * Q) * b + (k + 1) * P ^ k := by linarith
    calc (2 : ℤ) ^ (k + 2) * (P * U P Q (k + 1 + 1) - Q * U P Q (k + 1)) - (k + 2 + 1) * P ^ (k + 2)
        = 2 * P * (2 ^ (k + 1) * U P Q (k + 1 + 1)) - 4 * Q * (2 ^ k * U P Q (k + 1)) - (k + 2 + 1) * P ^ (k + 2) := by ring
      _ = _ := by rw [ha', hb']; ring

/-! ### Divisibility -/

section rank

variable {p : ℕ}

theorem not_dvd_Q (hc : IsCoprime P Q) (hp : p.Prime) {n : ℕ} (hn : 0 < n) (h : (p : ℤ) ∣ U P Q n) : ¬ (p : ℤ) ∣ Q := by
  intro hQ
  have hp' := Nat.prime_iff_prime_int.1 hp
  have hP : ¬ (p : ℤ) ∣ P := fun hP => hp'.not_unit (hc.isUnit_of_dvd' hP hQ)
  have key : ∀ k, ¬ (p : ℤ) ∣ U P Q (k + 1) := by
    intro k
    induction k with
    | zero => rw [U_one]; exact hp'.not_dvd_one
    | succ k ih =>
      rw [U_succ]
      intro h
      have h1 := (dvd_sub_left (dvd_mul_of_dvd_left hQ (U P Q k))).1 h
      rcases hp'.dvd_or_dvd h1 with h | h
      · exact hP h
      · exact ih h
  obtain ⟨k, rfl⟩ := Nat.exists_eq_succ_of_ne_zero hn.ne'
  exact key k h

theorem exists_rank (hp : p.Prime) (hQ : ¬ (p : ℤ) ∣ Q) : ∃ k, 0 < k ∧ k ≤ p + 1 ∧ (p : ℤ) ∣ U P Q k := by
  by_contra hcon
  push Not at hcon
  haveI : Fact p.Prime := ⟨hp⟩
  have hne (k : ℕ) (h0 : 0 < k) (h1 : k ≤ p + 1) : ((U P Q k : ℤ) : ZMod p) ≠ 0 := fun h =>
    hcon k h0 h1 ((ZMod.intCast_zmod_eq_zero_iff_dvd _ _).1 h)
  let f : ℕ → ZMod p := fun k => (U P Q (k + 1) : ZMod p) / (U P Q k : ZMod p)
  obtain ⟨i, hi, j, hj, hij, hf⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to
    (s := Finset.Icc 1 p) (t := Finset.univ.erase (0 : ZMod p)) (f := f)
    (by rw [Finset.card_erase_of_mem (Finset.mem_univ _), Finset.card_univ, ZMod.card, Nat.card_Icc]
        have := hp.pos; omega)
    (fun k hk => by
      have hk := Finset.mem_Icc.1 hk
      exact Finset.mem_coe.2 (Finset.mem_erase.2 ⟨div_ne_zero (hne _ (by omega) (by omega)) (hne _ (by omega) (by omega)), Finset.mem_univ _⟩))
  wlog hlt : i < j generalizing i j
  · exact this j hj i hi hij.symm hf.symm (by omega)
  have hi := Finset.mem_Icc.1 hi
  have hj := Finset.mem_Icc.1 hj
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_lt hlt
  have h1 := U_docagne (P := P) (Q := Q) (d + 1) i
  have h2 := (div_eq_div_iff (hne i (by omega) (by omega)) (hne _ (by omega) (by omega))).1 hf
  have h3 : ((Q ^ i * U P Q (d + 1) : ℤ) : ZMod p) = 0 := by
    rw [← h1]; push_cast
    rw [show i + (d + 1) = i + d + 1 by ring]
    linear_combination h2
  rw [Int.cast_mul, Int.cast_pow, mul_eq_zero] at h3
  rcases h3 with h3 | h3
  · exact hQ ((ZMod.intCast_zmod_eq_zero_iff_dvd _ _).1 (eq_zero_of_pow_eq_zero h3))
  · exact hne _ (by omega) (by omega) h3

/-- The rank of apparition: `p` divides exactly the terms whose index is a multiple of `z`, and `2 ≤ z ≤ p + 1`. -/
theorem rank (hp : p.Prime) (hQ : ¬ (p : ℤ) ∣ Q) : ∃ z, 2 ≤ z ∧ z ≤ p + 1 ∧ ∀ n, (p : ℤ) ∣ U P Q n ↔ z ∣ n := by
  classical
  have hp' := Nat.prime_iff_prime_int.1 hp
  obtain ⟨k, hk0, hk1, hk⟩ := exists_rank (P := P) hp hQ
  have hex : ∃ k, 0 < k ∧ (p : ℤ) ∣ U P Q k := ⟨k, hk0, hk⟩
  obtain ⟨hz0, hz⟩ := Nat.find_spec hex
  have hmin := fun m (hm : m < Nat.find hex) => Nat.find_min hex hm
  have hle := (Nat.find_min' hex ⟨hk0, hk⟩).trans hk1
  generalize Nat.find hex = z at *
  have hz1 : z ≠ 1 := by rintro rfl; exact hp'.not_dvd_one hz
  obtain ⟨w, rfl⟩ : ∃ w, z = w + 1 := ⟨z - 1, by omega⟩
  have hw : ¬ (p : ℤ) ∣ U P Q w := fun h => hmin w (by omega) ⟨by omega, h⟩
  have hstep (n) : (p : ℤ) ∣ U P Q (w + 1 + n) ↔ (p : ℤ) ∣ U P Q n := by
    rw [U_add, dvd_sub_right (dvd_mul_of_dvd_left hz _), mul_assoc]
    constructor
    · intro h
      exact ((hp'.dvd_or_dvd ((hp'.dvd_or_dvd h).resolve_left hQ))).resolve_left hw
    · exact fun h => dvd_mul_of_dvd_right (dvd_mul_of_dvd_right h _) _
  refine ⟨w + 1, by omega, hle, fun n => ?_⟩
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · simp [U_zero]
    · by_cases h : n < w + 1
      · exact ⟨fun h' => absurd ⟨hn, h'⟩ (hmin n h), fun h' => absurd (Nat.le_of_dvd hn h') (by omega)⟩
      · obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le (not_lt.1 h)
        rw [hstep, ih m (by omega)]
        exact (Nat.dvd_add_right (dvd_refl _)).symm

end rank

/-! ### The cyclotomic factors -/

/-- The homogeneous cyclotomic form `Φₙ(a, b)`. -/
noncomputable def frm (n : ℕ) (a b : ℝ) : ℝ := ((cyclotomic n ℤ).map (Int.castRingHom ℝ)).scaleRoots b |>.eval a

theorem frm_eq (n : ℕ) (a b : ℝ) (hb : b ≠ 0) : frm n a b = b ^ n.totient * (cyclotomic n ℝ).eval (a / b) := by
  have h := scaleRoots_eval₂_mul (p := cyclotomic n ℝ) (RingHom.id ℝ) (a / b) b
  rw [natDegree_cyclotomic, RingHom.id_apply, mul_div_cancel₀ _ hb] at h
  rw [frm, map_cyclotomic]
  simpa [eval₂_id] using h

theorem prod_frm {n : ℕ} (hn : 0 < n) (a b : ℝ) (hb : b ≠ 0) : ∏ d ∈ n.divisors, frm d a b = a ^ n - b ^ n := by
  rw [prod_congr rfl fun d _ => frm_eq d a b hb, prod_mul_distrib, prod_pow_eq_pow_sum, Nat.sum_totient, ← eval_prod,
    prod_cyclotomic_eq_X_pow_sub_one hn]
  simp only [eval_sub, eval_pow, eval_X, eval_one]
  rw [mul_sub, mul_one, ← mul_pow, mul_div_cancel₀ _ hb]

theorem frm_one (a b : ℝ) (hb : b ≠ 0) : frm 1 a b = a - b := by simpa using prod_frm one_pos a b hb

theorem frm_integral {a b : ℝ} (ha : IsIntegral ℤ a) (hb : IsIntegral ℤ b) (n : ℕ) : IsIntegral ℤ (frm n a b) := by
  rw [frm, eval_eq_sum_range]
  refine IsIntegral.sum _ fun i _ => ?_
  rw [coeff_scaleRoots, coeff_map]
  exact ((isIntegral_algebraMap (R := ℤ) (x := (cyclotomic n ℤ).coeff i)).mul (hb.pow _)).mul (ha.pow _)

theorem abs_frm {n : ℕ} (hn : 0 < n) (a b : ℝ) (hb : b ≠ 0) :
    |frm n a b| = ∏ ζ ∈ primitiveRoots n ℂ, ‖(a : ℂ) - ζ * b‖ := by
  have hζ := Complex.isPrimitiveRoot_exp n hn.ne'
  have hb' : (b : ℂ) ≠ 0 := by exact_mod_cast hb
  have h1 : (((cyclotomic n ℝ).eval (a / b) : ℝ) : ℂ) = (cyclotomic n ℂ).eval ((a : ℂ) / b) := by
    rw [← map_cyclotomic n (algebraMap ℝ ℂ), ← Complex.ofReal_div]
    rw [eval_map]
    exact (eval₂_at_apply (p := cyclotomic n ℝ) (algebraMap ℝ ℂ) (a / b)).symm
  rw [← Real.norm_eq_abs, ← Complex.norm_real, frm_eq n a b hb, Complex.ofReal_mul, h1, Complex.ofReal_pow,
    cyclotomic_eq_prod_X_sub_primitiveRoots hζ, eval_prod, ← hζ.card_primitiveRoots, ← prod_const, ← prod_mul_distrib, norm_prod]
  refine prod_congr rfl fun ζ _ => ?_
  rw [eval_sub, eval_X, eval_C, mul_sub, mul_div_cancel₀ _ hb', mul_comm]

theorem one_le_frm {n : ℕ} (hn : 3 ≤ n) {σ : ℝ} (hσ : σ = 1 ∨ σ = -1) : 1 ≤ |frm n σ 1| := by
  obtain ⟨s, hs, hs'⟩ : ∃ s : ℤ, (s : ℝ) = σ ∧ (s = 1 ∨ s = -1) := by
    rcases hσ with rfl | rfl
    · exact ⟨1, by simp, Or.inl rfl⟩
    · exact ⟨-1, by simp, Or.inr rfl⟩
  have h1 : frm n σ 1 = (((cyclotomic n ℤ).eval s : ℤ) : ℝ) := by
    rw [frm_eq n σ 1 one_ne_zero, one_pow, one_mul, div_one, ← hs, ← map_cyclotomic n (Int.castRingHom ℝ)]
    rw [eval_map]
    exact eval₂_at_apply (p := cyclotomic n ℤ) (Int.castRingHom ℝ) s
  have h2 : frm n σ 1 ≠ 0 := by
    rw [← abs_ne_zero, abs_frm (by omega) σ 1 one_ne_zero, prod_ne_zero_iff]
    intro ζ hζ h
    have hζ := (mem_primitiveRoots (by omega)).1 hζ
    rw [norm_eq_zero, Complex.ofReal_one, mul_one, sub_eq_zero] at h
    have h3 : ζ ^ 2 = 1 := by
      rw [← h, ← hs]
      rcases hs' with rfl | rfl <;> norm_num
    have := Nat.le_of_dvd two_pos (hζ.dvd_of_pow_eq_one _ h3)
    omega
  rw [h1] at h2 ⊢
  have h3 : (cyclotomic n ℤ).eval s ≠ 0 := by exact_mod_cast h2
  exact_mod_cast Int.one_le_abs h3

theorem frm_bound (hP : P ≠ 0) (hQ : Q ≠ 0) (hD : 0 < P ^ 2 - 4 * Q) {n : ℕ} (hn : 3 ≤ n) (hb : be P Q ≠ 0) :
    2 ^ n.totient ≤ frm n (al P Q) (be P Q) ^ 2 := by
  obtain ⟨σ, hσ, hpt⟩ : ∃ σ : ℝ, (σ = 1 ∨ σ = -1) ∧ ∀ c s : ℝ, c ^ 2 + s ^ 2 = 1 → ∀ w : ℝ, w ^ 2 = (σ - c) ^ 2 + s ^ 2 →
      2 * w ≤ (al P Q - c * be P Q) ^ 2 + (s * be P Q) ^ 2 := by
    have e (c s : ℝ) (h : c ^ 2 + s ^ 2 = 1) : (al P Q - c * be P Q) ^ 2 + (s * be P Q) ^ 2 = (P : ℝ) ^ 2 - Q * (2 + 2 * c) := by
      rw [← al_mul_be hD, ← al_add_be (P := P) (Q := Q)]; linear_combination (be P Q) ^ 2 * h
    rcases lt_or_gt_of_ne hQ with h | h
    · refine ⟨-1, Or.inr rfl, fun c s hcs w hw => ?_⟩
      have h1 : (Q : ℝ) ≤ -1 := by exact_mod_cast (by omega : Q ≤ -1)
      have h2 : (1 : ℝ) ≤ (P : ℝ) ^ 2 := by exact_mod_cast (by have := sq_pos_of_ne_zero hP; omega : 1 ≤ P ^ 2)
      have h3 : w ^ 2 = 2 + 2 * c := by rw [hw]; linear_combination hcs
      rw [e c s hcs, ← h3]
      nlinarith [sq_nonneg (w - 1), mul_nonneg (by linarith : (0 : ℝ) ≤ -1 - Q) (sq_nonneg w)]
    · refine ⟨1, Or.inl rfl, fun c s hcs w hw => ?_⟩
      have h1 : (1 : ℝ) ≤ Q := by exact_mod_cast (by omega : 1 ≤ Q)
      have h2 : (1 : ℝ) ≤ (P : ℝ) ^ 2 - 4 * Q := by exact_mod_cast (by omega : 1 ≤ P ^ 2 - 4 * Q)
      have h3 : w ^ 2 = 2 - 2 * c := by rw [hw]; linear_combination hcs
      rw [e c s hcs, show (P : ℝ) ^ 2 - Q * (2 + 2 * c) = ((P : ℝ) ^ 2 - 4 * Q) + Q * w ^ 2 by rw [h3]; ring]
      nlinarith [sq_nonneg (w - 1), mul_nonneg (by linarith : (0 : ℝ) ≤ Q - 1) (sq_nonneg w)]
  have hζ := Complex.isPrimitiveRoot_exp n (by omega)
  have h1 := one_le_frm hn hσ
  rw [abs_frm (by omega) σ 1 one_ne_zero] at h1
  rw [← sq_abs, abs_frm (by omega) _ _ hb, ← prod_pow]
  calc (2 : ℝ) ^ n.totient ≤ 2 ^ n.totient * ∏ ζ ∈ primitiveRoots n ℂ, ‖(σ : ℂ) - ζ * (1 : ℝ)‖ := le_mul_of_one_le_right (by positivity) h1
    _ = ∏ ζ ∈ primitiveRoots n ℂ, (2 * ‖(σ : ℂ) - ζ * (1 : ℝ)‖) := by rw [prod_mul_distrib, prod_const, hζ.card_primitiveRoots]
    _ ≤ _ := by
      refine prod_le_prod₀ (fun _ _ => by positivity) fun ζ hz => ?_
      have hz := (mem_primitiveRoots (by omega)).1 hz
      have hn1 : ‖ζ‖ = 1 := hz.norm'_eq_one (by omega)
      have h2 : ζ.re ^ 2 + ζ.im ^ 2 = 1 := by
        have := Complex.sq_norm ζ
        rw [hn1, Complex.normSq_apply] at this; linarith
      have h3 (x y : ℝ) : ‖(x : ℂ) - ζ * y‖ ^ 2 = (x - ζ.re * y) ^ 2 + (ζ.im * y) ^ 2 := by
        rw [Complex.sq_norm, Complex.normSq_apply]; simp; ring
      rw [h3]
      refine hpt _ _ h2 _ ?_
      rw [h3]; ring

theorem be_ne_zero (hQ : Q ≠ 0) (hD : 0 < P ^ 2 - 4 * Q) : be P Q ≠ 0 := by
  intro h
  have := al_mul_be hD
  rw [h, mul_zero] at this
  exact hQ (by exact_mod_cast this.symm)

theorem frm_two (hb : be P Q ≠ 0) : frm 2 (al P Q) (be P Q) = P := by
  rw [frm_eq _ _ _ hb, cyclotomic_two, Nat.totient_two, pow_one, ← al_add_be (P := P) (Q := Q)]
  simp only [eval_add, eval_X, eval_one]
  rw [mul_add, mul_div_cancel₀ _ hb, mul_one]

/-- The terms of the Lucas sequence are products of integers `F d`, the values of the cyclotomic forms. -/
theorem exists_F (hP : P ≠ 0) (hQ : Q ≠ 0) (hD : 0 < P ^ 2 - 4 * Q) : ∃ F : ℕ → ℤ,
    (∀ n, 2 ≤ n → F n ≠ 0) ∧ (∀ n, 3 ≤ n → 2 ^ n.totient ≤ F n ^ 2) ∧ ∀ n, 0 < n → U P Q n = ∏ d ∈ n.divisors.erase 1, F d := by
  classical
  have hb := be_ne_zero hQ hD
  have hne (n : ℕ) (hn : 2 ≤ n) : frm n (al P Q) (be P Q) ≠ 0 := by
    rcases hn.eq_or_lt with rfl | hn
    · rw [frm_two hb]; exact_mod_cast hP
    · intro h
      have := frm_bound hP hQ hD hn hb
      rw [h] at this
      have h2 : (0 : ℝ) < 2 ^ n.totient := by positivity
      norm_num at this; linarith
  have hprod (n : ℕ) (hn : 0 < n) : (U P Q n : ℝ) = ∏ d ∈ n.divisors.erase 1, frm d (al P Q) (be P Q) := by
    have h1 := prod_frm hn (al P Q) (be P Q) hb
    rw [← mul_prod_erase _ _ (Nat.one_mem_divisors.2 hn.ne'), frm_one _ _ hb, ← binet hD, mul_comm] at h1
    exact (mul_right_cancel₀ (al_ne_be hD) h1).symm
  have hint (a : ℝ) (ha : a ^ 2 = P * a - Q) : IsIntegral ℤ a := by
    refine ⟨X ^ 2 - C P * X + C Q, ?_, ?_⟩
    · monicity!
    · simp only [eval₂_add, eval₂_sub, eval₂_mul, eval₂_pow, eval₂_X, eval₂_C]
      rw [ha]; simp
  have hF (n : ℕ) : 2 ≤ n → ∃ z : ℤ, (z : ℝ) = frm n (al P Q) (be P Q) := by
    induction n using Nat.strong_induction_on with
    | _ n ih =>
      intro hn
      have h1 : ∃ q : ℚ, (q : ℝ) = frm n (al P Q) (be P Q) := by
        have hmem : n ∈ n.divisors.erase 1 := mem_erase.2 ⟨by omega, Nat.mem_divisors_self n (by omega)⟩
        have h2 := hprod n (by omega)
        rw [← mul_prod_erase _ _ hmem] at h2
        have h3 : ∃ q : ℚ, (q : ℝ) = ∏ d ∈ (n.divisors.erase 1).erase n, frm d (al P Q) (be P Q) := by
          choose! g hg using ih
          refine ⟨∏ d ∈ (n.divisors.erase 1).erase n, (g d : ℚ), ?_⟩
          push_cast
          refine prod_congr rfl fun d hd => ?_
          obtain ⟨hd1, hd2, hd3⟩ := by simpa only [mem_erase, Nat.mem_divisors] using hd
          have h4 := Nat.le_of_dvd (by omega) hd3.1
          have h5 := Nat.pos_of_dvd_of_pos hd3.1 (by omega)
          exact hg d (by omega) (by omega)
        obtain ⟨q, hq⟩ := h3
        have hq0 : (q : ℝ) ≠ 0 := by
          rw [hq, prod_ne_zero_iff]
          intro d hd
          obtain ⟨hd1, hd2, hd3⟩ := by simpa only [mem_erase, Nat.mem_divisors] using hd
          have h5 := Nat.pos_of_dvd_of_pos hd3.1 (by omega)
          exact hne d (by omega)
        refine ⟨U P Q n / q, ?_⟩
        push_cast
        rw [div_eq_iff hq0, h2, hq]
      obtain ⟨q, hq⟩ := h1
      have h2 : IsIntegral ℤ (q : ℝ) := by rw [hq]; exact frm_integral (hint _ (al_sq hD)) (hint _ (be_sq hD)) n
      have h3 : IsIntegral ℤ q := isIntegral_algebraMap_iff (A := ℚ) (B := ℝ) |>.1 h2
      obtain ⟨z, hz⟩ := IsIntegrallyClosed.isIntegral_iff.1 h3
      exact ⟨z, by rw [← hq, ← hz]; simp⟩
  choose! F hF using hF
  refine ⟨F, fun n hn h => hne n hn (by rw [← hF n hn, h]; simp), fun n hn => ?_, fun n hn => ?_⟩
  · have := frm_bound hP hQ hD hn hb
    rw [← hF n (by omega)] at this
    exact_mod_cast this
  · have h1 : (U P Q n : ℝ) = ((∏ d ∈ n.divisors.erase 1, F d : ℤ) : ℝ) := by
      rw [hprod n hn]; push_cast
      refine prod_congr rfl fun d hd => ?_
      obtain ⟨hd1, hd2⟩ := by simpa only [mem_erase, Nat.mem_divisors] using hd
      have h5 := Nat.pos_of_dvd_of_pos hd2.1 hn
      exact (hF d (by omega)).symm
    exact_mod_cast h1

/-! ### Primes that are not primitive -/

theorem U_odd {P' Q' : ℤ} (hP' : (2 : ℤ) ∣ P') (hQ' : ¬ (2 : ℤ) ∣ Q') : ∀ k, ¬ (2 : ℤ) ∣ U P' Q' (2 * k + 1)
  | 0 => by rw [U_one]; decide
  | k + 1 => by
    rw [show 2 * (k + 1) + 1 = (2 * k + 1) + 2 by ring, U_succ, dvd_sub_right (dvd_mul_of_dvd_left hP' _)]
    exact fun h => (Int.prime_two.dvd_or_dvd h).elim hQ' (U_odd hP' hQ' k)

/-- If `p` divides `U m` and `U (m * q) / U m`, then `p = q`, and for `p ≠ 2` the square of `p` does not divide the quotient. -/
theorem quotient_dvd (hD : 0 < P ^ 2 - 4 * Q) {p q m : ℕ} (hp : p.Prime) (hq : q.Prime) (hQ : ¬ (p : ℤ) ∣ Q)
    (hm : (p : ℤ) ∣ U P Q m) (h : (p : ℤ) ∣ U (V P Q m) (Q ^ m) q) :
    p = q ∧ (p ≠ 2 → ¬ (p : ℤ) ^ 2 ∣ U (V P Q m) (Q ^ m) q) := by
  have hp' := Nat.prime_iff_prime_int.1 hp
  have hdisc : (p : ℤ) ^ 2 ∣ V P Q m ^ 2 - 4 * Q ^ m := by
    rw [V_sq hD]; exact dvd_mul_of_dvd_right (pow_dvd_pow_of_dvd hm 2) _
  rcases eq_or_ne p 2 with rfl | hp2
  · refine ⟨?_, fun h => absurd rfl h⟩
    by_contra hne
    obtain ⟨k, rfl⟩ := hq.odd_of_ne_two (Ne.symm hne)
    have h1 : (2 : ℤ) ∣ V P Q m := by
      have h2 : (2 : ℤ) ∣ V P Q m ^ 2 := by
        have h3 := (dvd_pow_self (2 : ℤ) two_ne_zero).trans hdisc
        have h4 := dvd_add h3 (dvd_mul_of_dvd_left (show (2 : ℤ) ∣ 4 by norm_num) (Q ^ m))
        rwa [sub_add_cancel] at h4
      exact Int.prime_two.dvd_of_dvd_pow h2
    exact U_odd h1 (fun h => hQ (Int.prime_two.dvd_of_dvd_pow h)) k h
  · have hVp : ¬ (p : ℤ) ∣ V P Q m := by
      intro hV
      have h3 := (dvd_pow_self (p : ℤ) two_ne_zero).trans hdisc
      have h4 : (p : ℤ) ∣ 4 * Q ^ m := (dvd_sub_right (dvd_pow hV two_ne_zero)).1 h3
      rcases hp'.dvd_or_dvd h4 with h5 | h5
      · have h6 : p ∣ 2 ^ 2 := by exact_mod_cast h5
        exact hp2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).1 (hp.dvd_of_dvd_pow h6))
      · exact hQ (hp'.dvd_of_dvd_pow h5)
    obtain ⟨k, rfl⟩ : ∃ k, q = k + 1 := ⟨q - 1, by have := hq.pos; omega⟩
    have hmod := hdisc.trans (U_mod (V P Q m) (Q ^ m) k)
    have hpq : p = k + 1 := by
      have h1 : (p : ℤ) ∣ (k + 1) * V P Q m ^ k :=
        (dvd_sub_right (dvd_mul_of_dvd_right h _)).1 ((dvd_pow_self (p : ℤ) two_ne_zero).trans hmod)
      have h2 := (hp'.dvd_or_dvd h1).resolve_right fun h => hVp (hp'.dvd_of_dvd_pow h)
      exact (Nat.prime_dvd_prime_iff_eq hp hq).1 (by exact_mod_cast h2)
    refine ⟨hpq, fun _ h2 => hVp ?_⟩
    have h1 : (p : ℤ) ^ 2 ∣ (k + 1) * V P Q m ^ k := (dvd_sub_right (dvd_mul_of_dvd_right h2 _)).1 hmod
    have h3 : ((k : ℤ) + 1) = p := by rw [hpq]; push_cast; ring
    rw [h3, pow_two] at h1
    exact hp'.dvd_of_dvd_pow (Int.dvd_of_mul_dvd_mul_left (by exact_mod_cast hp.ne_zero) h1)

theorem F_dvd {F : ℕ → ℤ} (hD : 0 < P ^ 2 - 4 * Q) (hF0 : ∀ n, 2 ≤ n → F n ≠ 0)
    (hF : ∀ n, 0 < n → U P Q n = ∏ d ∈ n.divisors.erase 1, F d) {m q : ℕ} (hm : 0 < m) (hq : 2 ≤ q) :
    F (m * q) ∣ U (V P Q m) (Q ^ m) q := by
  have hU0 : U P Q m ≠ 0 := by
    rw [hF m hm, prod_ne_zero_iff]
    intro d hd
    obtain ⟨h1, h2⟩ := by simpa only [mem_erase, Nat.mem_divisors] using hd
    have := Nat.pos_of_dvd_of_pos h2.1 hm
    exact hF0 d (by omega)
  have hn : 2 * m ≤ m * q := by rw [mul_comm]; exact Nat.mul_le_mul_left m hq
  refine Int.dvd_of_mul_dvd_mul_left hU0 ?_
  rw [← U_mul hD, hF (m * q) (by omega), hF m hm, mul_comm,
    ← mul_prod_erase _ _ (mem_erase.2 ⟨by omega, Nat.mem_divisors_self (m * q) (by omega)⟩)]
  refine mul_dvd_mul_left _ (prod_dvd_prod_of_subset _ _ _ fun d hd => ?_)
  obtain ⟨h1, h2⟩ := by simpa only [mem_erase, Nat.mem_divisors] using hd
  have := Nat.le_of_dvd hm h2.1
  exact mem_erase.2 ⟨by omega, mem_erase.2 ⟨h1, Nat.mem_divisors.2 ⟨h2.1.mul_right q, by omega⟩⟩⟩

theorem nonprimitive {F : ℕ → ℤ} (hc : IsCoprime P Q) (hD : 0 < P ^ 2 - 4 * Q) (hF0 : ∀ n, 2 ≤ n → F n ≠ 0)
    (hF : ∀ n, 0 < n → U P Q n = ∏ d ∈ n.divisors.erase 1, F d) {n p k : ℕ} (hn : 3 ≤ n) (hp : p.Prime) (hpF : (p : ℤ) ∣ F n)
    (hk0 : 0 < k) (hkn : k < n) (hk : (p : ℤ) ∣ U P Q k) :
    ∃ j z, 1 ≤ j ∧ 2 ≤ z ∧ z ≤ p + 1 ∧ n = p ^ j * z ∧ (p : ℤ) ∣ U P Q z ∧ (n ≠ 6 → ¬ (p : ℤ) ^ 2 ∣ F n) := by
  have hpU : (p : ℤ) ∣ U P Q n := by
    rw [hF n (by omega)]
    exact hpF.trans (dvd_prod_of_mem _ (mem_erase.2 ⟨by omega, Nat.mem_divisors_self n (by omega)⟩))
  have hQ := not_dvd_Q hc hp (by omega) hpU
  obtain ⟨z, hz2, hzp, hz⟩ := rank (P := P) hp hQ
  obtain ⟨t, rfl⟩ := (hz n).1 hpU
  have hzk := Nat.le_of_dvd hk0 ((hz k).1 hk)
  have ht0 : t ≠ 0 := by rintro rfl; omega
  have ht1 : t ≠ 1 := by rintro rfl; omega
  have key (q : ℕ) (hq : q.Prime) (hqt : q ∣ t) : ∃ s, t = s * q ∧ 0 < z * s ∧ (p : ℤ) ∣ U P Q (z * s) ∧
      F (z * t) ∣ U (V P Q (z * s)) (Q ^ (z * s)) q := by
    obtain ⟨s, rfl⟩ := hqt
    have hs : 0 < z * s := Nat.pos_of_ne_zero (by rintro h; rw [show z * (q * s) = z * s * q by ring, h] at hn; omega)
    refine ⟨s, by ring, hs, (hz _).2 (dvd_mul_right _ _), ?_⟩
    rw [show z * (q * s) = z * s * q by ring]
    exact F_dvd hD hF0 hF hs hq.two_le
  have huniq : ∀ {q : ℕ}, q.Prime → q ∣ t → q = p := fun {q} hq hqt => by
    obtain ⟨s, -, -, h1, h2⟩ := key q hq hqt
    exact (quotient_dvd hD hp hq hQ h1 (hpF.trans h2)).1.symm
  obtain ⟨j, hj⟩ : ∃ j, t = p ^ j := ⟨_, Nat.eq_prime_pow_of_unique_prime_dvd ht0 huniq⟩
  have hj1 : 1 ≤ j := Nat.one_le_iff_ne_zero.2 (by rintro rfl; exact ht1 (by rw [hj, pow_zero]))
  refine ⟨j, z, hj1, hz2, hzp, by rw [hj, mul_comm], (hz z).2 dvd_rfl, fun h6 hsq => ?_⟩
  obtain ⟨s, hs, hs0, h1, h2⟩ := key p hp (by rw [hj]; exact dvd_pow_self p (by omega))
  by_cases hp2 : p = 2
  · subst hp2
    have h3 : (4 : ℤ) ∣ V P Q (z * s) := by
      rw [U_two] at h2; exact (show (4 : ℤ) = ((2 : ℕ) : ℤ) ^ 2 by norm_num) ▸ hsq.trans h2
    push_cast at hQ h1
    obtain ⟨i, rfl⟩ : ∃ i, j = i + 1 := ⟨j - 1, by omega⟩
    have hsi : s = 2 ^ i := by rw [pow_succ] at hj; omega
    rcases Nat.eq_zero_or_pos i with rfl | hi
    · rw [pow_zero] at hsi
      subst hsi
      rw [mul_one] at h1 h3
      have hz23 : z = 2 ∨ z = 3 := by omega
      rcases hz23 with rfl | rfl
      · rw [U_two] at h1
        rw [V_succ] at h3
        change (4 : ℤ) ∣ P * P - Q * 2 at h3
        obtain ⟨a, rfl⟩ := h1
        obtain ⟨b, hb⟩ := h3
        exact hQ ⟨a * a - b, by linarith⟩
      · omega
    · obtain ⟨l, rfl⟩ : ∃ l, i = l + 1 := ⟨i - 1, by omega⟩
      have h4 : z * s = z * 2 ^ l * 2 := by rw [hsi]; ring
      have h5 : (2 : ℤ) ∣ U P Q (z * 2 ^ l) := (hz _).2 (dvd_mul_right _ _)
      have h6 : (2 : ℤ) ∣ V P Q (z * 2 ^ l) := by
        have h7 := V_sq hD (z * 2 ^ l)
        refine Int.prime_two.dvd_of_dvd_pow (n := 2) ?_
        rw [show V P Q (z * 2 ^ l) ^ 2 = (P ^ 2 - 4 * Q) * U P Q (z * 2 ^ l) ^ 2 + 4 * Q ^ (z * 2 ^ l) by linarith]
        exact dvd_add (dvd_mul_of_dvd_right (dvd_pow h5 two_ne_zero) _) (dvd_mul_of_dvd_left (by norm_num) _)
      have h7 : (4 : ℤ) ∣ U P Q (z * s) := by
        rw [h4, U_even hD]; exact (show (4 : ℤ) = 2 * 2 by norm_num) ▸ mul_dvd_mul h5 h6
      have h8 := V_sq hD (z * s)
      obtain ⟨a, ha⟩ := h3
      obtain ⟨b, hb⟩ := h7
      rw [ha, hb] at h8
      refine hQ (Int.prime_two.dvd_of_dvd_pow (n := z * s) ⟨2 * a ^ 2 - 2 * (P ^ 2 - 4 * Q) * b ^ 2, ?_⟩)
      linarith
  · exact (quotient_dvd hD hp hp hQ h1 (hpF.trans h2)).2 hp2 (hsq.trans h2)

theorem sq_lt_two_pow (p : ℕ) (hp : 7 ≤ p) : p ^ 2 < 2 ^ (p - 1) := by
  induction p, hp using Nat.le_induction with
  | base => decide
  | succ p hp ih =>
    rw [show p + 1 - 1 = (p - 1) + 1 by omega, pow_succ 2 (p - 1)]
    nlinarith

theorem totient_bound {p j z n : ℕ} (hp : p.Prime) (hn : n = p ^ j * z) (hj : 1 ≤ j) (hz : 2 ≤ z) (hzp : z ≤ p + 1)
    (h4 : n ≠ 4) (h6 : n ≠ 6) (h10 : n ≠ 10) (h12 : n ≠ 12) : p ^ 2 < 2 ^ n.totient := by
  have hn0 : 0 < n := by rw [hn]; exact Nat.mul_pos (pow_pos hp.pos _) (by omega)
  have key (a : ℕ) (ha : a ∣ n) (h : p ^ 2 < 2 ^ a.totient) : p ^ 2 < 2 ^ n.totient :=
    h.trans_le (Nat.pow_le_pow_right two_pos (Nat.le_of_dvd (Nat.totient_pos.2 hn0) (Nat.totient_dvd_of_dvd ha)))
  have hpn (i : ℕ) (hi : i ≤ j) : p ^ i ∣ n := hn ▸ (pow_dvd_pow p hi).mul_right z
  rcases le_or_gt 7 p with h7 | h7
  · refine key p (by simpa using hpn 1 hj) ?_
    rw [Nat.totient_prime hp]; exact sq_lt_two_pow p h7
  · interval_cases p
    · exact absurd hp (by decide)
    · exact absurd hp (by decide)
    · have hz' : z = 2 ∨ z = 3 := by omega
      refine key 8 ?_ (by decide)
      rcases hz' with rfl | rfl
      · rcases hj.eq_or_lt with rfl | hj
        · omega
        · obtain ⟨i, rfl⟩ := Nat.exists_eq_add_of_le (show 2 ≤ j from hj)
          exact ⟨2 ^ i, by rw [hn]; ring⟩
      · rcases Nat.lt_or_ge j 3 with hj3 | hj3
        · interval_cases j <;> omega
        · exact hpn 3 hj3
    · rcases hj.eq_or_lt with rfl | hj
      · have : n = 9 := by interval_cases z <;> omega
        subst this; decide
      · exact key 9 (hpn 2 hj) (by decide)
    · exact absurd hp (by decide)
    · rcases hj.eq_or_lt with rfl | hj
      · interval_cases z
        · omega
        all_goals (rw [hn]; decide)
      · exact key 25 (hpn 2 hj) (by decide)
    · exact absurd hp (by decide)

/-- Two different primes can be non-primitive at the same index only for `6` and `12`. -/
theorem two_primes {p q i j y z n : ℕ} (hp : p.Prime) (hq : q.Prime) (hpq : p < q) (hi : 1 ≤ i) (hj : 1 ≤ j)
    (hy0 : 2 ≤ y) (hy : y ≤ p + 1) (hz : z ≤ q + 1) (h1 : n = p ^ i * y) (h2 : n = q ^ j * z) : n = 6 ∨ n = 12 := by
  have hqn : q ∣ n := h2 ▸ (dvd_pow_self q (by omega)).mul_right z
  have hqy : q ∣ y := by
    rw [h1] at hqn
    refine (hq.dvd_mul.1 hqn).resolve_left fun h => hpq.ne' ?_
    exact (Nat.prime_dvd_prime_iff_eq hq hp).1 (hq.dvd_of_dvd_pow h)
  have hqp : q = p + 1 := le_antisymm ((Nat.le_of_dvd (by omega) hqy).trans hy) hpq
  have hp2 : p = 2 := by
    by_contra h
    have h3 := hp.odd_of_ne_two h
    have h4 := hq.odd_of_ne_two (by have := hp.two_le; omega)
    rw [hqp] at h4
    exact (Nat.not_odd_iff_even.2 h3.add_one) h4
  subst hp2
  subst hqp
  have hy3 : y = 3 := by have := Nat.le_of_dvd (by omega) hqy; omega
  subst hy3
  have hj1 : j = 1 := by
    by_contra h
    have h3 : 3 ^ 2 ∣ 2 ^ i * 3 := by rw [← h1, h2]; exact (pow_dvd_pow 3 (by omega)).mul_right z
    have h4 : 3 ∣ 2 ^ i := Nat.dvd_of_mul_dvd_mul_right (by norm_num : 0 < 3) (by simpa [pow_two] using h3)
    exact absurd (Nat.prime_three.dvd_of_dvd_pow h4) (by decide)
  subst hj1
  have h2n : 2 ∣ n := h1 ▸ (dvd_pow_self 2 (by omega)).mul_right 3
  have hz0 : z ≠ 0 := by rintro rfl; rw [h2] at h1; have := pow_pos two_pos i (M₀ := ℕ); omega
  omega

theorem exists_primitive (hP : P ≠ 0) (hQ : Q ≠ 0) (hc : IsCoprime P Q) (hD : 0 < P ^ 2 - 4 * Q) {n : ℕ} (hn : 3 ≤ n) (h6 : n ≠ 6)
    (h12 : ¬ (n = 12 ∧ (P = 1 ∨ P = -1) ∧ Q = -1)) :
    ∃ p : ℕ, p.Prime ∧ (p : ℤ) ∣ U P Q n ∧ ∀ k, 0 < k → k < n → ¬ (p : ℤ) ∣ U P Q k := by
  classical
  obtain ⟨F, hF0, hFb, hF⟩ := exists_F hP hQ hD
  have hFU : F n ∣ U P Q n := by
    rw [hF n (by omega)]
    exact dvd_prod_of_mem _ (mem_erase.2 ⟨by omega, Nat.mem_divisors_self n (by omega)⟩)
  by_contra hcon
  push Not at hcon
  have hnp (p : ℕ) (hp : p.Prime) (hpF : (p : ℤ) ∣ F n) :
      ∃ j z, 1 ≤ j ∧ 2 ≤ z ∧ z ≤ p + 1 ∧ n = p ^ j * z ∧ (p : ℤ) ∣ U P Q z ∧ (n ≠ 6 → ¬ (p : ℤ) ^ 2 ∣ F n) := by
    obtain ⟨k, hk0, hkn, hk⟩ := hcon p hp (hpF.trans hFU)
    exact nonprimitive hc hD hF0 hF hn hp hpF hk0 hkn hk
  set N := (F n).natAbs with hN
  have hdN (d : ℕ) : d ∣ N ↔ (d : ℤ) ∣ F n := by rw [hN, Int.natCast_dvd]
  have hN0 : N ≠ 0 := Int.natAbs_ne_zero.2 (hF0 n (by omega))
  have hNsq : (N : ℤ) ^ 2 = F n ^ 2 := Int.natAbs_sq _
  have hNb : 2 ^ n.totient ≤ N ^ 2 := by
    have := hFb n hn
    rw [← hNsq] at this
    exact_mod_cast this
  have hsq : Squarefree N := by
    rw [Nat.squarefree_iff_prime_squarefree]
    intro p hp h
    have h1 := (hdN (p * p)).1 h
    push_cast at h1
    obtain ⟨-, -, -, -, -, -, -, h2⟩ := hnp p hp ((dvd_mul_right _ _).trans h1)
    exact h2 h6 (by rw [pow_two]; exact h1)
  have hprod := Nat.prod_primeFactors_of_squarefree hsq
  have hU2 : F 2 = P := by
    have h1 := hF 2 (by norm_num)
    rw [U_two, show (Nat.divisors 2).erase 1 = {2} by decide, prod_singleton] at h1
    exact h1.symm
  by_cases hn12 : n = 12
  · have hle : N ≤ 6 := by
      rw [← hprod]
      refine Nat.le_of_dvd (by norm_num) ((prod_dvd_prod_of_subset N.primeFactors {2, 3} _ fun p hp => ?_).trans (by decide))
      obtain ⟨hp, hpN, -⟩ := Nat.mem_primeFactors.1 hp
      obtain ⟨j, z, hj, -, -, h1, -⟩ := hnp p hp ((hdN p).1 hpN)
      have h2 : p ∣ 2 ^ 2 * 3 := by
        rw [show 2 ^ 2 * 3 = n by omega, h1]; exact (dvd_pow_self p (by omega)).mul_right z
      rcases hp.dvd_mul.1 h2 with h2 | h2
      · rw [(Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).1 (hp.dvd_of_dvd_pow h2)]; decide
      · rw [(Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).1 h2]; decide
    have hval : F 12 = P ^ 4 - 4 * P ^ 2 * Q + Q ^ 2 := by
      have e4 := hF 4 (by norm_num)
      have e6 := hF 6 (by norm_num)
      have e12 := hF 12 (by norm_num)
      rw [show (Nat.divisors 4).erase 1 = {2, 4} by decide] at e4
      rw [show (Nat.divisors 6).erase 1 = {2, 3, 6} by decide] at e6
      rw [show (Nat.divisors 12).erase 1 = {2, 3, 4, 6, 12} by decide] at e12
      simp only [mem_insert, mem_singleton, not_false_eq_true, prod_insert, prod_singleton, Nat.reduceEqDiff, or_self, hU2] at e4 e6 e12
      have h4 : F 4 = P ^ 2 - 2 * Q := by
        refine mul_left_cancel₀ hP ?_
        rw [← e4]; simp only [U]; ring
      have h6 : U P Q 12 = U P Q 6 * ((P ^ 2 - 2 * Q) * (P ^ 4 - 4 * P ^ 2 * Q + Q ^ 2)) := by simp only [U]; ring
      have h7 : U P Q 6 ≠ 0 := by
        rw [e6]; exact mul_ne_zero hP (mul_ne_zero (hF0 3 (by norm_num)) (hF0 6 (by norm_num)))
      have h8 : F 4 * F 12 = F 4 * (P ^ 4 - 4 * P ^ 2 * Q + Q ^ 2) := by
        refine mul_left_cancel₀ h7 ?_
        rw [h4, ← h6, e12, e6, ← h4]; ring
      exact mul_left_cancel₀ (hF0 4 (by norm_num)) h8
    subst hn12
    have h1 : F 12 ≤ 6 := (Int.le_natAbs).trans (by exact_mod_cast hle)
    rw [hval] at h1
    have hP2 : 1 ≤ P ^ 2 := by have := sq_pos_of_ne_zero hP; omega
    rcases lt_or_gt_of_ne hQ with h | h
    · by_cases hQ1 : Q = -1
      · subst hQ1
        refine h12 ⟨rfl, ?_, rfl⟩
        have h2 : P ^ 2 ≤ 1 := by nlinarith
        have h3 : (P - 1) * (P + 1) = 0 := by linarith
        rcases mul_eq_zero.1 h3 with h3 | h3
        · exact Or.inl (by omega)
        · exact Or.inr (by omega)
      · nlinarith [mul_pos (by omega : 0 < P ^ 2) (by omega : 0 < -Q - 1)]
    · have h2 : 9 ≤ P ^ 2 := by
        have h3 : 5 ≤ P ^ 2 := by omega
        have h4 : 3 ≤ |P| := by
          by_contra h5
          have h6 : |P| ≤ 2 := by omega
          have := abs_le.1 h6
          nlinarith
        rw [← sq_abs]; nlinarith
      nlinarith [mul_nonneg (by omega : 0 ≤ P ^ 2) (by omega : 0 ≤ P ^ 2 - 4 * Q - 1)]
  · have hN1 : N ≠ 1 := by
      intro h
      rw [h] at hNb
      have h1 : 2 ^ 1 ≤ 2 ^ n.totient := Nat.pow_le_pow_right two_pos (Nat.totient_pos.2 (by omega))
      omega
    obtain ⟨p, hp, hpN⟩ := Nat.exists_prime_and_dvd hN1
    obtain ⟨j, z, hj, hz2, hzp, h1, hpz, -⟩ := hnp p hp ((hdN p).1 hpN)
    have hNp : N = p := by
      have h2 : N.primeFactors = {p} := by
        ext q
        rw [mem_singleton, Nat.mem_primeFactors]
        constructor
        · rintro ⟨hq, hqN, -⟩
          obtain ⟨i, y, hi, hy2, hyp, h3, -⟩ := hnp q hq ((hdN q).1 hqN)
          rcases lt_trichotomy q p with h | h | h
          · exact ((two_primes hq hp h hi hj hy2 hyp hzp h3 h1).elim h6 hn12).elim
          · exact h
          · exact ((two_primes hp hq h hj hi hz2 hzp hyp h1 h3).elim h6 hn12).elim
        · rintro rfl; exact ⟨hp, hpN, hN0⟩
      rw [← hprod, h2, prod_singleton]
    by_cases h4 : n = 4
    · subst h4
      have hp2 : p = 2 := by
        have h3 : p ∣ 2 ^ 2 := by
          rw [show 2 ^ 2 = 4 by norm_num, h1]; exact (dvd_pow_self p (by omega)).mul_right z
        exact (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).1 (hp.dvd_of_dvd_pow h3)
      subst hp2
      have hz : z = 2 := by
        have : z ≠ 3 := by rintro rfl; omega
        omega
      subst hz
      rw [U_two] at hpz
      have hval : F 4 = P ^ 2 - 2 * Q := by
        have e4 := hF 4 (by norm_num)
        rw [show (Nat.divisors 4).erase 1 = {2, 4} by decide, prod_pair (by norm_num), hU2] at e4
        refine mul_left_cancel₀ hP ?_
        rw [← e4]; simp only [U]; ring
      have h2 : F 4 ≤ 2 := Int.le_natAbs.trans (by rw [← hN, hNp]; norm_num)
      rw [hval] at h2
      obtain ⟨a, rfl⟩ := hpz
      push_cast at h2 hD
      have ha : 1 ≤ a ^ 2 := by have := sq_pos_of_ne_zero (right_ne_zero_of_mul hP); omega
      rcases lt_or_gt_of_ne hQ with h | h <;> nlinarith
    by_cases h10 : n = 10
    · subst h10
      have hp5 : p = 5 := by
        have h3 : p ∣ 2 * 5 := by
          rw [show 2 * 5 = 10 by norm_num, h1]; exact (dvd_pow_self p (by omega)).mul_right z
        rcases hp.dvd_mul.1 h3 with h | h
        · exfalso
          have := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).1 h
          subst this
          have hz : z = 2 ∨ z = 3 := by omega
          have h4 : 5 ∣ 2 ^ j * z := ⟨2, by omega⟩
          rcases (Nat.Prime.dvd_mul (by norm_num)).1 h4 with h4 | h4
          · exact absurd (Nat.Prime.dvd_of_dvd_pow (by norm_num) h4) (by decide)
          · rcases hz with rfl | rfl <;> revert h4 <;> decide
        · exact (Nat.prime_dvd_prime_iff_eq hp (by norm_num)).1 h
      subst hp5
      have hz : z = 2 := by
        obtain ⟨i, rfl⟩ : ∃ i, j = i + 1 := ⟨j - 1, by omega⟩
        rw [pow_succ] at h1
        have h3 : 2 = 5 ^ i * z := by nlinarith
        have h4 : z ∣ 2 := ⟨5 ^ i, by rw [h3]; ring⟩
        have := Nat.le_of_dvd two_pos h4
        omega
      subst hz
      rw [U_two] at hpz
      have hval : F 10 = P ^ 4 - 5 * P ^ 2 * Q + 5 * Q ^ 2 := by
        have e5 := hF 5 (by norm_num)
        have e10 := hF 10 (by norm_num)
        rw [show (Nat.divisors 5).erase 1 = {5} by decide, prod_singleton] at e5
        rw [show (Nat.divisors 10).erase 1 = {2, 5, 10} by decide] at e10
        simp only [mem_insert, mem_singleton, not_false_eq_true, prod_insert, prod_singleton, Nat.reduceEqDiff, or_self, hU2] at e10
        have h3 : U P Q 10 = P * (U P Q 5 * (P ^ 4 - 5 * P ^ 2 * Q + 5 * Q ^ 2)) := by simp only [U]; ring
        rw [h3, e5] at e10
        exact (mul_left_cancel₀ (hF0 5 (by norm_num)) (mul_left_cancel₀ hP e10)).symm
      have h2 : F 10 ≤ 5 := Int.le_natAbs.trans (by rw [← hN, hNp]; norm_num)
      rw [hval] at h2
      have hx : 25 ≤ P ^ 2 := by
        obtain ⟨a, rfl⟩ := hpz
        have ha : 1 ≤ a ^ 2 := by have := sq_pos_of_ne_zero (right_ne_zero_of_mul hP); omega
        push_cast; nlinarith
      rw [show P ^ 4 = P ^ 2 * P ^ 2 by ring] at h2
      generalize P ^ 2 = x at *
      rcases lt_or_gt_of_ne hQ with h | h
      · nlinarith [mul_pos (by omega : 0 < x) (by omega : 0 < -Q)]
      · nlinarith [mul_nonneg (by omega : 0 ≤ x - 4 * Q - 1) (by omega : 0 ≤ x - Q)]
    have := totient_bound hp h1 hj hz2 hzp h4 h6 h10 hn12
    rw [← hNp] at this
    omega

/-- Q3889376, **Carmichael's theorem**: let `P`, `Q` be coprime non-zero integers with `P ^ 2 - 4 * Q > 0`, and let `U n` be the
Lucas sequence of the first kind with these parameters. For every `n ≠ 0, 1, 2, 6` the term `U n` has a prime divisor that
divides no earlier term `U k`, `0 < k < n`, except for `n = 12` and `(P, Q) = (±1, -1)`. -/
theorem carmichael (P Q : ℤ) (hP : P ≠ 0) (hQ : Q ≠ 0) (hc : IsCoprime P Q) (hD : 0 < P ^ 2 - 4 * Q) (n : ℕ) (h0 : n ≠ 0)
    (h1 : n ≠ 1) (h2 : n ≠ 2) (h6 : n ≠ 6) (h12 : ¬ (n = 12 ∧ (P = 1 ∨ P = -1) ∧ Q = -1)) :
    ∃ p : ℕ, p.Prime ∧ (p : ℤ) ∣ U P Q n ∧ ∀ k, 0 < k → k < n → ¬ (p : ℤ) ∣ U P Q k :=
  exists_primitive hP hQ hc hD (by omega) h6 h12

theorem U_fib : ∀ n, U 1 (-1) n = Nat.fib n
  | 0 => rfl
  | 1 => rfl
  | n + 2 => by rw [U_succ, U_fib (n + 1), U_fib n, Nat.fib_add_two]; push_cast; ring

/-- In particular every Fibonacci number with an index `n ≠ 0, 1, 2, 6, 12` has a prime divisor that divides no earlier one. -/
theorem carmichael_fib (n : ℕ) (h0 : n ≠ 0) (h1 : n ≠ 1) (h2 : n ≠ 2) (h6 : n ≠ 6) (h12 : n ≠ 12) :
    ∃ p : ℕ, p.Prime ∧ p ∣ Nat.fib n ∧ ∀ k, 0 < k → k < n → ¬ p ∣ Nat.fib k := by
  obtain ⟨p, hp, h, hk⟩ := carmichael 1 (-1) (by decide) (by decide) isCoprime_one_left (by decide) n h0 h1 h2 h6 fun h => h12 h.1
  refine ⟨p, hp, ?_, fun k hk0 hkn hk' => hk k hk0 hkn ?_⟩
  · rw [U_fib] at h; exact_mod_cast h
  · rw [U_fib]; exact_mod_cast hk'

end Thousand.Number3Carmichael
