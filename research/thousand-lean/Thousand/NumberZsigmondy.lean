import Mathlib.RingTheory.Polynomial.Cyclotomic.Eval
import Mathlib.RingTheory.Polynomial.Cyclotomic.Expand
import Mathlib.RingTheory.Polynomial.ScaleRoots
import Mathlib.NumberTheory.Multiplicity
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic

/-! # Zsigmondy's theorem on primitive prime divisors of `a ^ n - b ^ n` -/

open Finset Polynomial

namespace Thousand.NumberZsigmondy

/-- The homogeneous cyclotomic form `Φₙ(a, b) = b ^ φ(n) Φₙ(a / b)`. -/
noncomputable def form (n : ℕ) (a b : ℤ) : ℤ := ((cyclotomic n ℤ).scaleRoots b).eval a

theorem form_cast {K : Type*} [Field K] (n : ℕ) (a b : ℤ) (hb : (b : K) ≠ 0) :
    (form n a b : K) = (b : K) ^ n.totient * (cyclotomic n K).eval ((a : K) / b) := by
  have h := scaleRoots_eval₂_mul (p := cyclotomic n ℤ) (Int.castRingHom K) ((a : K) / b) b
  rw [eval₂_eq_eval_map (p := cyclotomic n ℤ), map_cyclotomic, natDegree_cyclotomic] at h
  simp only [eq_intCast] at h
  rw [← h, mul_div_cancel₀ _ hb, form]
  exact (eval₂_at_apply (p := (cyclotomic n ℤ).scaleRoots b) (Int.castRingHom K) a).symm

theorem prod_form {n : ℕ} (hn : 0 < n) (a b : ℤ) (hb : b ≠ 0) :
    ∏ d ∈ n.divisors, form d a b = a ^ n - b ^ n := by
  have hb' : (b : ℚ) ≠ 0 := by exact_mod_cast hb
  have h : ((∏ d ∈ n.divisors, form d a b : ℤ) : ℚ) = ((a ^ n - b ^ n : ℤ) : ℚ) := by
    push_cast
    rw [prod_congr rfl fun d _ => form_cast d a b hb', prod_mul_distrib, prod_pow_eq_pow_sum,
      Nat.sum_totient, ← eval_prod, prod_cyclotomic_eq_X_pow_sub_one hn]
    simp only [eval_sub, eval_pow, eval_X, eval_one]
    rw [mul_sub, mul_one, ← mul_pow, mul_div_cancel₀ _ hb']
  exact_mod_cast h

theorem form_dvd {n : ℕ} (hn : 0 < n) (a b : ℤ) (hb : b ≠ 0) : form n a b ∣ a ^ n - b ^ n := by
  rw [← prod_form hn a b hb]; exact dvd_prod_of_mem _ (Nat.mem_divisors_self n hn.ne')

theorem form_mul_dvd {n N : ℕ} (hn : 0 < n) (hN : N ∣ n) (hlt : N < n) (a b : ℤ) (hb : b ≠ 0) :
    form n a b * (a ^ N - b ^ N) ∣ a ^ n - b ^ n := by
  rw [← prod_form hn a b hb, ← prod_form (Nat.pos_of_dvd_of_pos hN hn) a b hb,
    ← Nat.cons_self_properDivisors hn.ne', prod_cons]
  refine mul_dvd_mul_left _ (prod_dvd_prod_of_subset _ _ _ fun d hd => ?_)
  rw [Nat.mem_properDivisors]
  rw [Nat.mem_divisors] at hd
  exact ⟨hd.1.trans hN, (Nat.le_of_dvd (Nat.pos_of_ne_zero hd.2) hd.1).trans_lt hlt⟩

theorem form_one (a b : ℤ) (hb : b ≠ 0) : form 1 a b = a - b := by
  simpa using prod_form one_pos a b hb

theorem form_two (a b : ℤ) (hb : b ≠ 0) : form 2 a b = a + b := by
  have hb' : (b : ℚ) ≠ 0 := by exact_mod_cast hb
  have h := form_cast 2 a b hb'
  rw [cyclotomic_two, Nat.totient_two, pow_one] at h
  simp only [eval_add, eval_X, eval_one] at h
  rw [mul_add, mul_div_cancel₀ _ hb', mul_one] at h
  exact_mod_cast h

section
variable {a b : ℕ} (hb : 0 < b) (hab : b < a) (hc : Nat.Coprime a b)
include hb hab hc

omit hab in
theorem not_dvd_of_dvd {p n : ℕ} (hp : p.Prime) (hn : 0 < n) (h : (p : ℤ) ∣ a ^ n - b ^ n) :
    ¬ p ∣ a ∧ ¬ p ∣ b := by
  have hp' : Prime (p : ℤ) := Nat.prime_iff_prime_int.1 hp
  have key : ¬ (p ∣ a ∧ p ∣ b) := fun h => hp.one_lt.ne' (Nat.dvd_one.1 (hc ▸ Nat.dvd_gcd h.1 h.2))
  refine ⟨fun h1 => key ⟨h1, ?_⟩, fun h1 => key ⟨?_, h1⟩⟩
  · have h2 : (p : ℤ) ∣ a ^ n := (Int.natCast_dvd_natCast.2 h1).trans (dvd_pow_self _ hn.ne')
    exact Int.natCast_dvd_natCast.1 (hp'.dvd_of_dvd_pow ((dvd_sub_right h2).1 h))
  · have h2 : (p : ℤ) ∣ b ^ n := (Int.natCast_dvd_natCast.2 h1).trans (dvd_pow_self _ hn.ne')
    exact Int.natCast_dvd_natCast.1 (hp'.dvd_of_dvd_pow ((dvd_sub_left h2).1 h))

omit hab in
/-- A prime divisor `p` of `Φₙ(a, b)` that is not primitive divides `n`, and `n = p ^ j * m` with
`m ∣ p - 1`. -/
theorem nonprimitive {p n k : ℕ} (hp : p.Prime) (hn : 0 < n) (hk0 : 0 < k) (hkn : k < n)
    (h : (p : ℤ) ∣ form n a b) (hk : (p : ℤ) ∣ a ^ k - b ^ k) :
    ∃ j m, 0 < j ∧ n = p ^ j * m ∧ m ∣ p - 1 ∧ (p : ℤ) ∣ a ^ m - b ^ m := by
  have : Fact p.Prime := ⟨hp⟩
  have hbz : (b : ℤ) ≠ 0 := by exact_mod_cast hb.ne'
  have hpb := (not_dvd_of_dvd hb hc hp hn (h.trans (form_dvd hn _ _ hbz))).2
  have hpa := (not_dvd_of_dvd hb hc hp hn (h.trans (form_dvd hn _ _ hbz))).1
  rw [← ZMod.natCast_eq_zero_iff] at hpb hpa
  have hpow (l : ℕ) : (p : ℤ) ∣ a ^ l - b ^ l ↔ ((a : ZMod p) / b) ^ l = 1 := by
    rw [← ZMod.intCast_zmod_eq_zero_iff_dvd]
    push_cast
    rw [div_pow, div_eq_one_iff_eq (pow_ne_zero _ hpb), sub_eq_zero]
  obtain ⟨j, m, hm, rfl⟩ := Nat.exists_eq_pow_mul_and_not_dvd hn.ne' p hp.ne_one
  have : NeZero (m : ZMod p) := ⟨by rwa [Ne, ZMod.natCast_eq_zero_iff]⟩
  have hroot : IsPrimitiveRoot ((a : ZMod p) / b) m := by
    rw [← isRoot_cyclotomic_prime_pow_mul_iff_of_charP (k := j) (p := p), IsRoot.def]
    have h1 := (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).2 h
    rw [form_cast _ _ _ (by exact_mod_cast hpb)] at h1
    rw [Int.cast_natCast, Int.cast_natCast] at h1
    exact (mul_eq_zero.1 h1).resolve_left (pow_ne_zero _ hpb)
  refine ⟨j, m, ?_, rfl, ?_, ?_⟩
  · by_contra hj
    obtain rfl : j = 0 := by omega
    rw [pow_zero, one_mul] at hkn
    exact absurd (Nat.le_of_dvd hk0 (hroot.dvd_of_pow_eq_one k ((hpow k).1 hk))) (by omega)
  · exact hroot.dvd_of_pow_eq_one _ (ZMod.pow_card_sub_one_eq_one (div_ne_zero hpa hpb))
  · exact (hpow m).2 hroot.pow_eq_one

/-- Such a prime divides `Φₙ(a, b)` only once, if `n > 2`. -/
theorem not_sq_dvd {p n j m : ℕ} (hp : p.Prime) (hn : 2 < n) (hj : 0 < j) (hnj : n = p ^ j * m)
    (hm : m ∣ p - 1) (hpm : (p : ℤ) ∣ a ^ m - b ^ m) : ¬ (p : ℤ) ^ 2 ∣ form n a b := by
  have : Fact p.Prime := ⟨hp⟩
  intro hsq
  obtain ⟨i, rfl⟩ : ∃ i, j = i + 1 := ⟨j - 1, by omega⟩
  have hbz : (b : ℤ) ≠ 0 := by exact_mod_cast hb.ne'
  have hm0 : 0 < m := Nat.pos_of_ne_zero (by rintro rfl; omega)
  set N := p ^ i * m with hN
  have hN0 : 0 < N := by have := hp.pos; positivity
  have hnN : n = N * p := by rw [hnj, hN]; ring
  have h1 := (mul_dvd_mul_right hsq _).trans
    (form_mul_dvd (by omega) ⟨p, hnN⟩ (by rw [hnN]; exact lt_mul_of_one_lt_right hN0 hp.one_lt)
      a b hbz)
  have hNp : (p : ℤ) ∣ a ^ N - b ^ N := hpm.trans <| by
    rw [hN, mul_comm, pow_mul, pow_mul]; exact sub_dvd_pow_sub_pow _ _ _
  obtain ⟨hpa, hpb⟩ := not_dvd_of_dvd hb hc hp hN0 hNp
  have hne : (a : ℤ) ^ N - b ^ N ≠ 0 := by
    have : (b : ℤ) ^ N < a ^ N := by exact_mod_cast Nat.pow_lt_pow_left hab hN0.ne'
    omega
  rw [hnN, pow_mul _ N p, pow_mul _ N p] at h1
  rcases hp.eq_two_or_odd' with rfl | hodd
  · have h2 : (4 : ℤ) ∣ a ^ N + b ^ N := by
      refine Int.dvd_of_mul_dvd_mul_right hne ?_
      have e : ((2 : ℕ) : ℤ) ^ 2 = 4 := by norm_num
      rw [e, sq_sub_sq] at h1
      exact h1
    obtain rfl : m = 1 := Nat.dvd_one.1 hm
    obtain ⟨l, rfl⟩ : ∃ l, i = l + 1 := by
      refine ⟨i - 1, ?_⟩
      have : i ≠ 0 := by rintro rfl; omega
      omega
    have hsq (x : ℕ) (hx : ¬ 2 ∣ x) : (x : ℤ) ^ N % 4 = 1 := by
      have h3 : (x : ℤ) ^ N = (x ^ (2 ^ l)) ^ 2 := by rw [hN, ← pow_mul]; congr 1; ring
      rw [h3]
      have h4 : Odd ((x : ℤ) ^ 2 ^ l) := by
        refine Odd.pow ?_
        rw [← Nat.not_even_iff_odd.trans (Int.odd_coe_nat x).symm, even_iff_two_dvd]; exact hx
      exact Int.sq_mod_four_eq_one_of_odd h4
    have := hsq a hpa
    have := hsq b hpb
    omega
  · have hfin : FiniteMultiplicity (p : ℤ) (a ^ N - b ^ N) :=
      Int.finiteMultiplicity_iff.2 ⟨by simpa using hp.ne_one, hne⟩
    have h2 := Int.emultiplicity_pow_sub_pow hp hodd hNp
      (fun h => hpa (hp.dvd_of_dvd_pow (by exact_mod_cast h))) p
    have h3 : emultiplicity p p = 1 := by
      simpa using (Nat.finiteMultiplicity_iff.2 ⟨hp.ne_one, hp.pos⟩ :
        FiniteMultiplicity p p).emultiplicity_self
    have h4 := emultiplicity_le_emultiplicity_of_dvd_right (a := (p : ℤ)) h1
    have hp' : Prime (p : ℤ) := Nat.prime_iff_prime_int.1 hp
    rw [h2, h3, emultiplicity_mul hp', emultiplicity_pow_self_of_prime hp',
      hfin.emultiplicity_eq_multiplicity] at h4
    norm_cast at h4
    omega

omit hc in
/-- `Φₙ(a, b) > (a - b) ^ φ(n)`. -/
theorem lt_form {n : ℕ} (hn : 2 ≤ n) : ((a - b : ℕ) : ℤ) ^ n.totient < form n a b := by
  have hb' : (0 : ℝ) < b := by exact_mod_cast hb
  have hab' : (b : ℝ) < a := by exact_mod_cast hab
  have h := sub_one_pow_totient_lt_cyclotomic_eval (q := (a : ℝ) / b) hn
    (by rwa [one_lt_div hb'])
  have h1 := form_cast (K := ℝ) n a b (by exact_mod_cast hb'.ne')
  push_cast at h1
  have h2 : ((a : ℝ) - b) ^ n.totient < form n a b := by
    rw [h1]
    calc ((a : ℝ) - b) ^ n.totient = (b : ℝ) ^ n.totient * ((a : ℝ) / b - 1) ^ n.totient := by
          rw [← mul_pow]; congr 1; field_simp
      _ < _ := mul_lt_mul_of_pos_left h (by positivity)
  have h3 : (((a - b : ℕ) : ℤ) : ℝ) = (a : ℝ) - b := by push_cast [Nat.cast_sub hab.le]; ring
  rw [← h3] at h2
  exact_mod_cast h2

omit hc in
/-- `Φₙ(a, b) ≤ (a + b) ^ φ(n)`. -/
theorem form_le (n : ℕ) : form n a b ≤ ((a + b : ℕ) : ℤ) ^ n.totient := by
  have hb' : (0 : ℝ) < b := by exact_mod_cast hb
  have hab' : (b : ℝ) < a := by exact_mod_cast hab
  have h := cyclotomic_eval_le_add_one_pow_totient (q := (a : ℝ) / b) (by rwa [one_lt_div hb']) n
  have h1 := form_cast (K := ℝ) n a b (by exact_mod_cast hb'.ne')
  push_cast at h1
  have h2 : (form n a b : ℝ) ≤ ((a : ℝ) + b) ^ n.totient := by
    rw [h1]
    calc _ ≤ (b : ℝ) ^ n.totient * ((a : ℝ) / b + 1) ^ n.totient :=
          mul_le_mul_of_nonneg_left h (by positivity)
      _ = _ := by rw [← mul_pow]; congr 1; field_simp
  exact_mod_cast h2

omit hab hc in
theorem form_expand {p n : ℕ} (hp : p.Prime) (h : p ∣ n) :
    form (n * p) a b = form n (a ^ p) (b ^ p) := by
  have hb' : (b : ℚ) ≠ 0 := by exact_mod_cast hb.ne'
  have h1 := form_cast (K := ℚ) (n * p) a b (by exact_mod_cast hb')
  have h2 := form_cast (K := ℚ) n (a ^ p) (b ^ p) (by push_cast; exact pow_ne_zero _ hb')
  push_cast at h1 h2
  rw [← cyclotomic_expand_eq_cyclotomic hp h, expand_eval, show (n * p).totient = p * n.totient by
    rw [mul_comm, Nat.totient_mul_of_dvd h], pow_mul,
    div_pow, ← h2] at h1
  exact_mod_cast h1

omit hab hc in
theorem form_expand_mul {p n : ℕ} (hp : p.Prime) (h : ¬ p ∣ n) :
    form (n * p) a b * form n a b = form n (a ^ p) (b ^ p) := by
  have hb' : (b : ℚ) ≠ 0 := by exact_mod_cast hb.ne'
  have h1 := form_cast (K := ℚ) (n * p) a b (by exact_mod_cast hb')
  have h3 := form_cast (K := ℚ) n a b (by exact_mod_cast hb')
  have h2 := form_cast (K := ℚ) n (a ^ p) (b ^ p) (by push_cast; exact pow_ne_zero _ hb')
  push_cast at h1 h2 h3
  rw [← div_pow, ← expand_eval, cyclotomic_expand_eq_cyclotomic_mul hp h, eval_mul] at h2
  have h4 : (form (n * p) a b : ℚ) * form n a b = form n (a ^ p) (b ^ p) := by
    rw [h1, h2, h3, mul_comm n p, Nat.totient_mul_of_prime_of_not_dvd hp h]
    have : (b : ℚ) ^ ((p - 1) * n.totient) * b ^ n.totient = (b ^ p) ^ n.totient := by
      rw [← pow_add, ← pow_mul]; congr 1
      have := hp.pos
      obtain ⟨q, rfl⟩ : ∃ q, p = q + 1 := ⟨p - 1, by omega⟩
      simp; ring
    rw [← this]; ring
  exact_mod_cast h4

end

theorem pow_diff_bound {b : ℕ} (hb : 0 < b) {p : ℕ} (hp : 5 ≤ p) :
    (p + 1) * (b + 1 + b) + b ^ p ≤ (b + 1) ^ p := by
  induction p, hp using Nat.le_induction with
  | base =>
    have : (b + 1) ^ 5 = b ^ 5 + 5 * b ^ 4 + 10 * b ^ 3 + 10 * b ^ 2 + 5 * b + 1 := by ring
    have h1 : 1 ≤ b ^ 4 := Nat.one_le_pow _ _ hb
    have h2 : 1 ≤ b ^ 3 := Nat.one_le_pow _ _ hb
    have h3 : b ≤ b ^ 2 := Nat.le_self_pow (by norm_num) b
    omega
  | succ p hp ih =>
    have h1 : (b + 1) * ((p + 1) * (b + 1 + b) + b ^ p) ≤ (b + 1) ^ (p + 1) := by
      rw [pow_succ']; exact Nat.mul_le_mul_left _ ih
    refine le_trans ?_ h1
    have h2 : 2 * ((p + 1) * (b + 1 + b)) ≤ (b + 1) * ((p + 1) * (b + 1 + b)) :=
      Nat.mul_le_mul_right _ (by omega)
    have h3 : (p + 1 + 1) * (b + 1 + b) ≤ 2 * ((p + 1) * (b + 1 + b)) := by nlinarith
    have h4 : b ^ (p + 1) ≤ (b + 1) * b ^ p := by
      rw [pow_succ']; exact Nat.mul_le_mul_right _ (by omega)
    rw [mul_add (b + 1)]
    omega

/-- Size estimate: `Φₙ(a, b) > p` for `n = p ^ j * m`, `m ∣ p - 1`, `n > 2`, except for
`Φ₆(2, 1) = 3`. -/
theorem prime_lt_form {a b : ℕ} (hb : 0 < b) (hab : b < a) {p n j m : ℕ} (hp : p.Prime)
    (hn : 2 < n) (hj : 0 < j) (hnj : n = p ^ j * m) (hm : m ∣ p - 1)
    (h6 : ¬ (n = 6 ∧ a = 2 ∧ b = 1)) : (p : ℤ) < form n a b := by
  have hm0 : 0 < m := Nat.pos_of_ne_zero (by rintro rfl; omega)
  have key {A B N : ℕ} (hB : 0 < B) (hAB : B + 2 ≤ A) (hN : 2 ≤ N) (hpN : p ∣ N) :
      (p : ℤ) < form N A B := by
    refine lt_of_le_of_lt ?_ (lt_form hB (by omega) hN)
    have h1 : p - 1 ≤ N.totient := by
      rw [← Nat.totient_prime hp]
      exact Nat.le_of_dvd (Nat.totient_pos.2 (by omega)) (Nat.totient_dvd_of_dvd hpN)
    have h2 : p ≤ 2 ^ (p - 1) := by
      have := Nat.lt_two_pow_self (n := p - 1); have := hp.pos; omega
    have h3 : 2 ^ (p - 1) ≤ (A - B) ^ N.totient :=
      (Nat.pow_le_pow_right (by norm_num) h1).trans (Nat.pow_le_pow_left (by omega) _)
    exact_mod_cast h2.trans h3
  have hpn : p ∣ n := by rw [hnj]; exact (dvd_pow_self p hj.ne').mul_right m
  by_cases hd : b + 2 ≤ a
  · exact key hb hd (by omega) hpn
  obtain rfl : a = b + 1 := by omega
  by_cases hj1 : j = 1
  · subst hj1
    rw [pow_one] at hnj
    have hpm : ¬ p ∣ m := fun h => by
      have := Nat.le_of_dvd (by have := hp.two_le; omega) (h.trans hm)
      have := hp.two_le; omega
    by_cases hp5 : 5 ≤ p
    · have h1 := form_expand_mul (a := b + 1) hb hp hpm
      rw [mul_comm m p, ← hnj] at h1
      have hlt : b ^ p < (b + 1) ^ p := Nat.pow_lt_pow_left (by omega) hp.ne_zero
      have h2 : (((b + 1) ^ p - b ^ p : ℕ) : ℤ) ^ m.totient ≤ form m ((b + 1) ^ p) (b ^ p) := by
        rcases Nat.lt_or_ge m 2 with h | h
        · obtain rfl : m = 1 := by omega
          have hbz : ((b : ℤ) ^ p) ≠ 0 := by positivity
          have := form_one (((b : ℤ) + 1) ^ p) _ hbz
          rw [this, Nat.totient_one, pow_one, Nat.cast_sub hlt.le]
          push_cast; rfl
        · have := (lt_form (by positivity) hlt h).le
          exact_mod_cast this
      have h3 := form_le hb hab m
      have h4 := pow_diff_bound hb hp5
      have hpos : 0 < m.totient := Nat.totient_pos.2 hm0
      have h5 : ((p + 1 : ℕ) : ℤ) ^ m.totient * ((b + 1 + b : ℕ) : ℤ) ^ m.totient ≤
          form n ((b + 1 : ℕ) : ℤ) b * ((b + 1 + b : ℕ) : ℤ) ^ m.totient := by
        have h6 : 0 ≤ form n ((b + 1 : ℕ) : ℤ) b :=
          le_trans (by positivity) (lt_form hb hab (by omega : 2 ≤ n)).le
        refine le_trans ?_ (mul_le_mul_of_nonneg_left h3 h6)
        rw [h1]
        refine le_trans ?_ h2
        rw [← mul_pow]
        refine pow_le_pow_left₀ (by positivity) ?_ _
        exact_mod_cast (by omega : (p + 1) * (b + 1 + b) ≤ (b + 1) ^ p - b ^ p)
      have h7 := le_of_mul_le_mul_right h5 (by positivity)
      have h8 : ((p + 1 : ℕ) : ℤ) ≤ ((p + 1 : ℕ) : ℤ) ^ m.totient := by
        exact_mod_cast Nat.le_self_pow hpos.ne' (p + 1)
      push_cast at h7 h8 ⊢
      omega
    · have hp2 := hp.two_le
      interval_cases p
      · obtain rfl : m = 1 := Nat.dvd_one.1 hm
        omega
      · have : m ≤ 2 := Nat.le_of_dvd (by norm_num) hm
        interval_cases m
        · have h1 := form_expand_mul (a := b + 1) hb hp hpm
          have hbz : (b : ℤ) ≠ 0 := by positivity
          rw [form_one _ _ hbz, form_one _ _ (pow_ne_zero _ hbz), ← mul_comm 3 1, ← hnj] at h1
          push_cast at h1 ⊢
          have hb1 : (1 : ℤ) ≤ b := by exact_mod_cast hb
          nlinarith
        · have h1 := form_expand_mul (a := b + 1) hb hp hpm
          have hbz : (b : ℤ) ≠ 0 := by positivity
          rw [form_two _ _ hbz, form_two _ _ (pow_ne_zero _ hbz), ← mul_comm 3 2, ← hnj] at h1
          push_cast at h1 ⊢
          have hb1 : (2 : ℤ) ≤ b := by
            have : b ≠ 1 := by rintro rfl; exact h6 ⟨hnj, rfl, rfl⟩
            exact_mod_cast (by omega : 2 ≤ b)
          have h3 : form n ((b : ℤ) + 1) b = b ^ 2 + b + 1 := by
            refine mul_right_cancel₀ (show (b : ℤ) + 1 + b ≠ 0 by positivity) ?_
            rw [h1]; ring
          rw [h3]; nlinarith
      · exact absurd hp (by norm_num)
  · obtain ⟨i, rfl⟩ : ∃ i, j = i + 2 := ⟨j - 2, by omega⟩
    have h1 : n = (p ^ (i + 1) * m) * p := by rw [hnj]; ring
    have h2 : p ∣ p ^ (i + 1) * m := (dvd_pow_self p (by omega)).mul_right m
    rw [h1, form_expand hb hp h2]
    have h3 : b ^ p + 2 ≤ (b + 1) ^ p := by
      obtain ⟨q, rfl⟩ : ∃ q, p = q + 1 := ⟨p - 1, by have := hp.pos; omega⟩
      have hq : q ≠ 0 := by rintro rfl; exact absurd hp (by norm_num)
      have h4 : b ^ q + 1 ≤ (b + 1) ^ q := Nat.pow_lt_pow_left (by omega) hq
      have h5 := Nat.mul_le_mul_left (b + 1) h4
      have h6 : 1 ≤ b ^ q := Nat.one_le_pow _ _ hb
      rw [pow_succ', pow_succ']
      nlinarith
    have h4 := key (pow_pos hb p) h3
      ((hp.two_le).trans (Nat.le_of_dvd (by have := hp.pos; positivity) h2)) h2
    exact_mod_cast h4

/-- Q8074796, **Zsigmondy's theorem**: let `a > b ≥ 1` be coprime and `n ≥ 1`. Then `a ^ n - b ^ n` has a
primitive prime divisor, that is a prime which divides `a ^ n - b ^ n` but no `a ^ k - b ^ k` with
`0 < k < n`, except in the following cases: `n = 1` and `a - b = 1`; `n = 2` and `a + b` is a power
of two; `n = 6`, `a = 2` and `b = 1`. -/
theorem zsigmondy {a b n : ℕ} (hb : 0 < b) (hab : b < a) (hc : Nat.Coprime a b) (hn : 0 < n)
    (h1 : ¬ (n = 1 ∧ a - b = 1)) (h2 : ¬ (n = 2 ∧ ∃ k, a + b = 2 ^ k))
    (h6 : ¬ (n = 6 ∧ a = 2 ∧ b = 1)) :
    ∃ p, p.Prime ∧ p ∣ a ^ n - b ^ n ∧ ∀ k, 0 < k → k < n → ¬ p ∣ a ^ k - b ^ k := by
  have hcast (p k : ℕ) : p ∣ a ^ k - b ^ k ↔ (p : ℤ) ∣ a ^ k - b ^ k := by
    rw [← Int.natCast_dvd_natCast, Nat.cast_sub (Nat.pow_le_pow_left hab.le k)]; push_cast; rfl
  simp only [hcast]
  have hbz : (b : ℤ) ≠ 0 := by exact_mod_cast hb.ne'
  rcases (show n = 1 ∨ n = 2 ∨ 2 < n by omega) with rfl | rfl | hn2
  · obtain ⟨p, hp, hpd⟩ := Nat.exists_prime_and_dvd (n := a - b) (by tauto)
    exact ⟨p, hp, by rw [← hcast]; simpa using hpd, fun k _ _ => by omega⟩
  · obtain ⟨p, hp, hpd, hp2⟩ : ∃ p, p.Prime ∧ p ∣ a + b ∧ p ≠ 2 := by
      by_contra hcon
      push Not at hcon
      exact h2 ⟨rfl, _, Nat.eq_prime_pow_of_unique_prime_dvd (by omega)
        fun {d} hd hdd => hcon d hd hdd⟩
    have hpd' : (p : ℤ) ∣ a + b := by exact_mod_cast hpd
    have hsq : (p : ℤ) ∣ a ^ 2 - b ^ 2 := by
      rw [sq_sub_sq]; exact hpd'.mul_right _
    refine ⟨p, hp, hsq, fun k hk0 hk h => ?_⟩
    obtain rfl : k = 1 := by omega
    have hpa := (not_dvd_of_dvd hb hc hp (by norm_num : 0 < 2) hsq).1
    rw [pow_one, pow_one] at h
    have h3 : (p : ℤ) ∣ ((2 * a : ℕ) : ℤ) := by
      have := dvd_add hpd' h
      push_cast; convert this using 1; ring
    rcases (Nat.Prime.dvd_mul hp).1 (by exact_mod_cast h3) with h4 | h4
    · exact hp2 ((Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).1 h4)
    · exact hpa h4
  · by_contra hcon
    push Not at hcon
    have hgt : 1 < form n a b := lt_of_le_of_lt (one_le_pow₀ (by
      have : 1 ≤ a - b := by omega
      exact_mod_cast this)) (lt_form hb hab (by omega : 2 ≤ n))
    have hnp (p : ℕ) (hp : p.Prime) (hpd : (p : ℤ) ∣ form n a b) :
        ∃ j m, 0 < j ∧ n = p ^ j * m ∧ m ∣ p - 1 ∧ (p : ℤ) ∣ a ^ m - b ^ m := by
      obtain ⟨k, hk0, hk, hkd⟩ := hcon p hp (hpd.trans (form_dvd hn _ _ hbz))
      exact nonprimitive hb hc hp hn hk0 hk hpd hkd
    obtain ⟨F, hF⟩ : ∃ F : ℕ, form n a b = F := ⟨(form n a b).toNat, by omega⟩
    rw [hF] at hgt hnp
    obtain ⟨p, hp, hpF⟩ := Nat.exists_prime_and_dvd (n := F) (by rintro rfl; norm_num at hgt)
    obtain ⟨j, m, hj, hnj, hm, hpm⟩ := hnp p hp (by exact_mod_cast hpF)
    have hlt := prime_lt_form hb hab hp hn2 hj hnj hm h6
    have hsq := not_sq_dvd hb hab hc hp hn2 hj hnj hm hpm
    rw [hF] at hlt hsq
    obtain ⟨c, rfl⟩ := hpF
    have hc1 : c ≠ 1 := by rintro rfl; simp at hlt
    obtain ⟨q, hq, hqc⟩ := Nat.exists_prime_and_dvd hc1
    obtain ⟨i, l, hi, hnl, hl, -⟩ := hnp q hq (by exact_mod_cast hqc.mul_left p)
    have hm0 : 0 < m := Nat.pos_of_ne_zero (by rintro rfl; omega)
    have hl0 : 0 < l := Nat.pos_of_ne_zero (by rintro rfl; omega)
    have hqp : q ≠ p := by
      rintro rfl
      exact hsq (by rw [pow_two]; exact_mod_cast Nat.mul_dvd_mul_left q hqc)
    have hp2 := hp.two_le
    have hq2 := hq.two_le
    have hq1 : q ≤ p - 1 := by
      have : q ∣ p ^ j * m := by rw [← hnj, hnl]; exact (dvd_pow_self q hi.ne').mul_right l
      have := (Nat.Coprime.dvd_mul_left
        (((Nat.coprime_primes hq hp).2 hqp).pow_right j)).1 this
      exact Nat.le_of_dvd (by omega) (this.trans hm)
    have hp1 : p ≤ q - 1 := by
      have : p ∣ q ^ i * l := by rw [← hnl, hnj]; exact (dvd_pow_self p hj.ne').mul_right m
      have := (Nat.Coprime.dvd_mul_left
        (((Nat.coprime_primes hp hq).2 hqp.symm).pow_right i)).1 this
      exact Nat.le_of_dvd (by omega) (this.trans hl)
    omega

/-- Q8074796, **Zsigmondy's theorem** for sums: let `a > b ≥ 1` be coprime and `n ≥ 1`. Then
`a ^ n + b ^ n` has a prime divisor that divides no `a ^ k + b ^ k` with `0 < k < n`, except for
`2 ^ 3 + 1 ^ 3 = 9`. -/
theorem zsigmondy_add {a b n : ℕ} (hb : 0 < b) (hab : b < a) (hc : Nat.Coprime a b) (hn : 0 < n)
    (h3 : ¬ (n = 3 ∧ a = 2 ∧ b = 1)) :
    ∃ p, p.Prime ∧ p ∣ a ^ n + b ^ n ∧ ∀ k, 0 < k → k < n → ¬ p ∣ a ^ k + b ^ k := by
  have hfac (k : ℕ) : a ^ (2 * k) - b ^ (2 * k) = (a ^ k + b ^ k) * (a ^ k - b ^ k) := by
    rw [mul_comm 2 k, pow_mul, pow_mul, Nat.sq_sub_sq]
  by_cases h1 : n = 1
  · subst h1
    obtain ⟨p, hp, hpd⟩ := Nat.exists_prime_and_dvd (n := a ^ 1 + b ^ 1) (by rw [pow_one, pow_one]; omega)
    exact ⟨p, hp, hpd, fun k _ _ => by omega⟩
  obtain ⟨p, hp, hpd, hprim⟩ := zsigmondy (n := 2 * n) hb hab hc (by omega) (by omega)
    (by omega) (by omega)
  refine ⟨p, hp, ?_, fun k hk0 hk h => hprim (2 * k) (by omega) (by omega) ?_⟩
  · rw [hfac] at hpd
    exact (hp.dvd_mul.1 hpd).resolve_right (hprim n hn (by omega))
  · rw [hfac]; exact h.mul_right _

end Thousand.NumberZsigmondy
