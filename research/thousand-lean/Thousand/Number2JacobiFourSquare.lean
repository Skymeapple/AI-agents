import Mathlib.NumberTheory.SumTwoSquares
import Mathlib.NumberTheory.LegendreSymbol.ZModChar
import Mathlib.NumberTheory.ArithmeticFunction.Misc
import Mathlib.Tactic

/-! # Jacobi's four-square theorem

The elementary proof of Jacobi and Dirichlet: the number of representations by two squares is expressed by
the character modulo four, and the sum of the products of these numbers is computed with an involution. -/

open Finset ZMod

namespace Thousand.Number2JacobiFourSquare

section two

/-- The representations of `n` as a sum of two squares. -/
def R2 (n : ℕ) : Finset (ℤ × ℤ) :=
  (Icc (-(n : ℤ)) n ×ˢ Icc (-(n : ℤ)) n).filter fun v => v.1 ^ 2 + v.2 ^ 2 = n

theorem bound {x y : ℤ} {n : ℕ} (h : x ^ 2 + y = n) (hy : 0 ≤ y) : -(n : ℤ) ≤ x ∧ x ≤ n := by
  have h1 : |x| ≤ x ^ 2 := by rw [← sq_abs]; nlinarith [abs_nonneg x, Int.le_self_sq |x|]
  exact abs_le.1 (by linarith)

theorem mem_R2 {n : ℕ} {v : ℤ × ℤ} : v ∈ R2 n ↔ v.1 ^ 2 + v.2 ^ 2 = n := by
  simp only [R2, mem_filter, mem_product, mem_Icc, and_iff_right_iff_imp]
  intro h
  exact ⟨bound h (sq_nonneg _), bound (by rw [add_comm] at h; exact h) (sq_nonneg _)⟩

/-- The sum of the character over the divisors. -/
def ff (n : ℕ) : ℤ := ∑ d ∈ n.divisors, χ₄ (d : ℕ)

/-- The number of representations of `k / p`. -/
def quo (F : ℕ → ℤ) (p k : ℕ) : ℤ := if p ∣ k then F (k / p) else 0

theorem ff_mul {p k : ℕ} (hp : p.Prime) (hk : k ≠ 0) :
    ff (p * k) = ff k + χ₄ (p : ℕ) * ff k - χ₄ (p : ℕ) * quo ff p k := by
  have hinj : Function.Injective fun d => p * d := fun a b h => Nat.eq_of_mul_eq_mul_left hp.pos h
  have h1 : (p * k).divisors = k.divisors ∪ k.divisors.image fun d => p * d := by
    ext d
    simp only [Nat.mem_divisors, mem_union, mem_image]
    constructor
    · rintro ⟨h, h0⟩
      by_cases hd : d ∣ k
      · exact .inl ⟨hd, hk⟩
      · right
        have hpd : p ∣ d := by
          by_contra hpd
          exact hd (((Nat.Prime.coprime_iff_not_dvd hp).2 hpd).symm.dvd_of_dvd_mul_left h)
        obtain ⟨e, rfl⟩ := hpd
        exact ⟨e, ⟨Nat.dvd_of_mul_dvd_mul_left hp.pos h, hk⟩, rfl⟩
    · rintro (⟨h, h0⟩ | ⟨e, ⟨h, h0⟩, rfl⟩)
      · exact ⟨h.mul_left p, mul_ne_zero hp.ne_zero hk⟩
      · exact ⟨mul_dvd_mul_left p h, mul_ne_zero hp.ne_zero hk⟩
  have h2 : ∑ d ∈ k.divisors ∩ k.divisors.image (fun d => p * d), χ₄ (d : ℕ) = χ₄ (p : ℕ) * quo ff p k := by
    unfold quo
    split_ifs with h
    · obtain ⟨l, rfl⟩ := h
      rw [Nat.mul_div_cancel_left _ hp.pos, ff, mul_sum]
      have : (p * l).divisors ∩ (p * l).divisors.image (fun d => p * d) = l.divisors.image fun d => p * d := by
        ext d
        simp only [Nat.mem_divisors, mem_inter, mem_image]
        constructor
        · rintro ⟨⟨h1, h0⟩, e, -, rfl⟩
          exact ⟨e, ⟨Nat.dvd_of_mul_dvd_mul_left hp.pos h1, right_ne_zero_of_mul h0⟩, rfl⟩
        · rintro ⟨e, ⟨h1, h0⟩, rfl⟩
          exact ⟨⟨mul_dvd_mul_left p h1, hk⟩, e, ⟨h1.mul_left p, hk⟩, rfl⟩
      rw [this, sum_image hinj.injOn]
      refine sum_congr rfl fun d _ => ?_
      push_cast; rw [map_mul]
    · rw [mul_zero]
      refine sum_eq_zero fun d hd => ?_
      simp only [Nat.mem_divisors, mem_inter, mem_image] at hd
      obtain ⟨⟨h1, -⟩, e, -, rfl⟩ := hd
      exact absurd ((dvd_mul_right p e).trans h1) h
  have h3 := sum_union_inter (s₁ := k.divisors) (s₂ := k.divisors.image fun d => p * d)
    (f := fun d : ℕ => χ₄ (d : ℕ))
  rw [← h1, h2, sum_image hinj.injOn] at h3
  have h4 : ∑ d ∈ k.divisors, χ₄ ((p * d : ℕ) : ZMod 4) = χ₄ (p : ℕ) * ff k := by
    rw [ff, mul_sum]; refine sum_congr rfl fun d _ => ?_
    push_cast; rw [map_mul]
  rw [h4] at h3
  change ff (p * k) + _ = ff k + _ at h3
  linarith

/-- The number of representations, as an integer. -/
def rr (n : ℕ) : ℤ := (R2 n).card

theorem card_image_mul (p k : ℕ) (hp : p.Prime) :
    (((R2 (p * k)).filter fun v => (p : ℤ) ∣ v.1 ∧ (p : ℤ) ∣ v.2).card : ℤ) = quo rr p k := by
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  unfold quo
  split_ifs with h
  · obtain ⟨l, rfl⟩ := h
    rw [Nat.mul_div_cancel_left _ hp.pos, rr]
    congr 1
    symm
    refine card_bij (fun v _ => ((p : ℤ) * v.1, (p : ℤ) * v.2)) ?_ ?_ ?_
    · intro v hv
      rw [mem_R2] at hv
      refine mem_filter.2 ⟨mem_R2.2 ?_, dvd_mul_right _ _, dvd_mul_right _ _⟩
      push_cast; rw [← hv]; ring
    · rintro ⟨a, b⟩ _ ⟨c, d⟩ _ h
      simp only [Prod.mk.injEq] at h
      exact Prod.ext (mul_left_cancel₀ hp0 h.1) (mul_left_cancel₀ hp0 h.2)
    · rintro ⟨a, b⟩ h
      obtain ⟨h1, ⟨c, hc⟩, ⟨d, hd⟩⟩ := mem_filter.1 h
      simp only at hc hd
      subst hc hd
      refine ⟨(c, d), mem_R2.2 ?_, rfl⟩
      rw [mem_R2] at h1
      push_cast at h1
      refine mul_left_cancel₀ (pow_ne_zero 2 hp0) ?_
      linear_combination h1
  · rw [Int.natCast_eq_zero, card_eq_zero]
    refine filter_eq_empty_iff.2 fun v hv => ?_
    rintro ⟨⟨c, hc⟩, ⟨d, hd⟩⟩
    rw [mem_R2, hc, hd] at hv
    refine h (Int.natCast_dvd_natCast.1 ⟨c ^ 2 + d ^ 2, ?_⟩)
    push_cast at hv
    refine mul_left_cancel₀ hp0 ?_
    linear_combination -hv

theorem rr_mul_inert {p : ℕ} (k : ℕ) (hp : p.Prime) (h3 : p % 4 = 3) : rr (p * k) = quo rr p k := by
  rw [← card_image_mul p k hp, rr]
  congr 2
  refine (filter_eq_self.2 fun v hv => ?_).symm
  haveI := Fact.mk hp
  have hP := Nat.prime_iff_prime_int.1 hp
  rw [mem_R2] at hv
  have h1 : ((v.1 : ZMod p)) ^ 2 + (v.2 : ZMod p) ^ 2 = 0 := by
    have := congrArg (Int.cast : ℤ → ZMod p) hv
    push_cast at this
    rw [this]; simp
  have h2 : (v.2 : ZMod p) = 0 := by
    by_contra h0
    refine ZMod.exists_sq_eq_neg_one_iff.1 ⟨(v.1 : ZMod p) * (v.2 : ZMod p)⁻¹, ?_⟩ h3
    field_simp
    linear_combination -h1
  rw [h2, zero_pow two_ne_zero, add_zero] at h1
  exact ⟨(ZMod.intCast_zmod_eq_zero_iff_dvd _ _).1 (pow_eq_zero_iff two_ne_zero |>.1 h1),
    (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).1 h2⟩

theorem rr_mul_split {p : ℕ} (k : ℕ) (hp : p.Prime) (h1 : p % 4 = 1) : rr (p * k) = 2 * rr k - quo rr p k := by
  haveI := Fact.mk hp
  have hP := Nat.prime_iff_prime_int.1 hp
  have hp0 : (p : ℤ) ≠ 0 := by exact_mod_cast hp.ne_zero
  obtain ⟨a, b, hab⟩ : ∃ a b : ℤ, a ^ 2 + b ^ 2 = p := by
    obtain ⟨a, b, h⟩ := Nat.Prime.sq_add_sq (p := p) (by omega)
    exact ⟨a, b, by exact_mod_cast h⟩
  -- the multiples of `a + b i`
  have key (a b : ℤ) (hab : a ^ 2 + b ^ 2 = p) :
      ((R2 (p * k)).filter fun v => (p : ℤ) ∣ a * v.1 + b * v.2).card = (R2 k).card := by
    symm
    refine card_bij (fun v _ => (a * v.1 - b * v.2, b * v.1 + a * v.2)) ?_ ?_ ?_
    · intro v hv
      rw [mem_R2] at hv
      refine mem_filter.2 ⟨mem_R2.2 ?_, v.1, ?_⟩
      · push_cast; rw [← hab, ← hv]; ring
      · simp only; rw [← hab]; ring
    · rintro ⟨x, y⟩ _ ⟨z, w⟩ _ h
      simp only [Prod.mk.injEq] at h
      refine Prod.ext (mul_left_cancel₀ hp0 ?_) (mul_left_cancel₀ hp0 ?_)
      · rw [← hab]; linear_combination a * h.1 + b * h.2
      · rw [← hab]; linear_combination -b * h.1 + a * h.2
    · rintro ⟨x, y⟩ h
      obtain ⟨h1, c, hc⟩ := mem_filter.1 h
      rw [mem_R2] at h1
      simp only at h1 hc
      push_cast at h1
      obtain ⟨d, hd⟩ : (p : ℤ) ∣ a * y - b * x := by
        refine hP.dvd_of_dvd_pow (n := 2) ⟨p * k - p * c ^ 2, ?_⟩
        linear_combination (a ^ 2 + b ^ 2) * h1 + (p * k : ℤ) * hab - (a * x + b * y + p * c) * hc
      refine ⟨(c, d), mem_R2.2 ?_, Prod.ext (mul_left_cancel₀ hp0 ?_) (mul_left_cancel₀ hp0 ?_)⟩
      · refine mul_left_cancel₀ (pow_ne_zero 2 hp0) ?_
        simp only
        linear_combination (a ^ 2 + b ^ 2) * h1 + (p * k : ℤ) * hab - (a * x + b * y + p * c) * hc -
          (a * y - b * x + p * d) * hd
      · simp only; linear_combination -a * hc + b * hd + x * hab
      · simp only; linear_combination -b * hc - a * hd + y * hab
  have h2 := key a b hab
  have h3 := key a (-b) (by rw [neg_sq]; exact hab)
  have hp2a : ¬(p : ℤ) ∣ 2 * a := by
    intro h
    have hp2 : ¬(p : ℤ) ∣ 2 := by
      intro h
      have := Int.le_of_dvd (by norm_num) h
      have := hp.two_le
      omega
    obtain ⟨c, rfl⟩ := (hP.dvd_or_dvd h).resolve_left hp2
    obtain ⟨d, rfl⟩ : (p : ℤ) ∣ b := hP.dvd_of_dvd_pow (n := 2) ⟨1 - p * c ^ 2, by linear_combination hab⟩
    have h4 : (p : ℤ) * (c ^ 2 + d ^ 2) = 1 := mul_left_cancel₀ hp0 (by linear_combination hab)
    exact hP.not_unit (IsUnit.of_mul_eq_one _ h4)
  have hp2b : ¬(p : ℤ) ∣ 2 * b := by
    intro h
    have hp2 : ¬(p : ℤ) ∣ 2 := by
      intro h
      have := Int.le_of_dvd (by norm_num) h
      have := hp.two_le
      omega
    obtain ⟨c, rfl⟩ := (hP.dvd_or_dvd h).resolve_left hp2
    obtain ⟨d, rfl⟩ : (p : ℤ) ∣ a := hP.dvd_of_dvd_pow (n := 2) ⟨1 - p * c ^ 2, by linear_combination hab⟩
    have h4 : (p : ℤ) * (c ^ 2 + d ^ 2) = 1 := mul_left_cancel₀ hp0 (by linear_combination hab)
    exact hP.not_unit (IsUnit.of_mul_eq_one _ h4)
  have h4 := card_union_add_card_inter ((R2 (p * k)).filter fun v => (p : ℤ) ∣ a * v.1 + b * v.2)
    ((R2 (p * k)).filter fun v => (p : ℤ) ∣ a * v.1 + -b * v.2)
  rw [h2, h3, ← filter_or, ← filter_and] at h4
  have h5 : ((R2 (p * k)).filter fun v => (p : ℤ) ∣ a * v.1 + b * v.2 ∨ (p : ℤ) ∣ a * v.1 + -b * v.2) =
      R2 (p * k) := by
    refine filter_eq_self.2 fun v hv => hP.dvd_or_dvd ?_
    rw [mem_R2] at hv
    push_cast at hv
    exact ⟨a ^ 2 * k - v.2 ^ 2, by linear_combination a ^ 2 * hv - v.2 ^ 2 * hab⟩
  have h6 : ((R2 (p * k)).filter fun v => (p : ℤ) ∣ a * v.1 + b * v.2 ∧ (p : ℤ) ∣ a * v.1 + -b * v.2) =
      (R2 (p * k)).filter fun v => (p : ℤ) ∣ v.1 ∧ (p : ℤ) ∣ v.2 := by
    refine filter_congr fun v _ => ⟨fun ⟨h, h'⟩ => ⟨?_, ?_⟩, fun ⟨h, h'⟩ => ⟨?_, ?_⟩⟩
    · have : (p : ℤ) ∣ 2 * a * v.1 := by
        rw [show 2 * a * v.1 = (a * v.1 + b * v.2) + (a * v.1 + -b * v.2) by ring]; exact dvd_add h h'
      exact (hP.dvd_or_dvd this).resolve_left hp2a
    · have : (p : ℤ) ∣ 2 * b * v.2 := by
        rw [show 2 * b * v.2 = (a * v.1 + b * v.2) - (a * v.1 + -b * v.2) by ring]; exact dvd_sub h h'
      exact (hP.dvd_or_dvd this).resolve_left hp2b
    · exact dvd_add (h.mul_left _) (h'.mul_left _)
    · exact dvd_add (h.mul_left _) (h'.mul_left _)
  rw [h5, h6] at h4
  rw [← card_image_mul p k hp, rr, rr]
  push_cast [← h4]
  have : ((R2 (p * k)).card : ℤ) + (((R2 (p * k)).filter fun v => (p : ℤ) ∣ v.1 ∧ (p : ℤ) ∣ v.2).card : ℤ) =
    (R2 k).card + (R2 k).card := by exact_mod_cast h4
  linarith

/-- The two-square theorem of Jacobi for odd numbers. -/
theorem two_squares (n : ℕ) : n % 2 = 1 → rr n = 4 * ff n := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro hn
  by_cases h1 : n = 1
  · subst h1; decide +kernel
  have hp := Nat.minFac_prime h1
  obtain ⟨k, hk⟩ := Nat.minFac_dvd n
  generalize n.minFac = p at hp hk
  subst hk
  have hk0 : k ≠ 0 := by rintro rfl; simp at hn
  have hodd : p % 2 = 1 ∧ k % 2 = 1 := by
    rw [← Nat.odd_iff, Nat.odd_mul, Nat.odd_iff, Nat.odd_iff] at hn; exact hn
  have hk1 := ih k (by nlinarith [hp.two_le, Nat.pos_of_ne_zero hk0]) hodd.2
  have hq : quo rr p k = 4 * quo ff p k := by
    unfold quo
    split_ifs with h
    · obtain ⟨l, rfl⟩ := h
      rw [Nat.mul_div_cancel_left _ hp.pos]
      have hl0 : 0 < l := Nat.pos_of_ne_zero (right_ne_zero_of_mul hk0)
      refine ih l ?_ ?_
      · have := hp.two_le
        calc l < p * l := by nlinarith
          _ ≤ p * (p * l) := Nat.le_mul_of_pos_left _ hp.pos
      · have := hodd.2
        rw [← Nat.odd_iff, Nat.odd_mul, Nat.odd_iff, Nat.odd_iff] at this; exact this.2
    · rfl
  rw [ff_mul hp hk0]
  rcases (by omega : p % 4 = 1 ∨ p % 4 = 3) with h | h
  · rw [rr_mul_split k hp h, χ₄_nat_one_mod_four h, hk1, hq]; ring
  · rw [rr_mul_inert k hp h, χ₄_nat_three_mod_four h, hq]; ring

end two

section involution

/-- The quadruples `(a, x, b, y)` of odd numbers with `a x + b y = 2 m`. -/
def Q (m : ℕ) : Finset (ℕ × ℕ × ℕ × ℕ) :=
  (range (2 * m + 1) ×ˢ range (2 * m + 1) ×ˢ range (2 * m + 1) ×ˢ range (2 * m + 1)).filter fun v =>
    (v.1 % 2 = 1 ∧ v.2.1 % 2 = 1 ∧ v.2.2.1 % 2 = 1 ∧ v.2.2.2 % 2 = 1) ∧
      v.1 * v.2.1 + v.2.2.1 * v.2.2.2 = 2 * m

theorem mem_Q {m a x b y : ℕ} : (a, x, b, y) ∈ Q m ↔
    (a % 2 = 1 ∧ x % 2 = 1 ∧ b % 2 = 1 ∧ y % 2 = 1) ∧ a * x + b * y = 2 * m := by
  simp only [Q, mem_filter, mem_product, mem_range, and_iff_right_iff_imp]
  rintro ⟨⟨h1, h2, h3, h4⟩, h5⟩
  have a1 : a ≤ a * x := Nat.le_mul_of_pos_right _ (by omega)
  have a2 : x ≤ a * x := Nat.le_mul_of_pos_left _ (by omega)
  have a3 : b ≤ b * y := Nat.le_mul_of_pos_right _ (by omega)
  have a4 : y ≤ b * y := Nat.le_mul_of_pos_left _ (by omega)
  omega

theorem chi_mul {a b : ℕ} (ha : a % 2 = 1) (hb : b % 2 = 1) :
    χ₄ (a : ℕ) * χ₄ (b : ℕ) = if a % 4 = b % 4 then 1 else -1 := by
  rcases (by omega : a % 4 = 1 ∨ a % 4 = 3) with h | h <;>
    rcases (by omega : b % 4 = 1 ∨ b % 4 = 3) with h' | h' <;>
    simp only [χ₄_nat_eq_if_mod_four, ha, hb, h, h'] <;> norm_num

/-- The involution of Dirichlet. -/
def inv (v : ℕ × ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ × ℕ :=
  (v.2.1 + (v.2.2.1 / (v.1 - v.2.2.1) + 1) * (v.2.1 + v.2.2.2), v.2.2.1 % (v.1 - v.2.2.1),
    v.2.1 + v.2.2.1 / (v.1 - v.2.2.1) * (v.2.1 + v.2.2.2), v.1 - v.2.2.1 - v.2.2.1 % (v.1 - v.2.2.1))

theorem inv_eq {s t r x y : ℕ} (hr : r < s) :
    inv (t * s + r + s, x, t * s + r, y) = (x + (t + 1) * (x + y), r, x + t * (x + y), s - r) := by
  have h1 : t * s + r + s - (t * s + r) = s := by omega
  have h2 : (t * s + r) % s = r := by rw [mul_comm, Nat.mul_add_mod, Nat.mod_eq_of_lt hr]
  have h3 : (t * s + r) / s = t := by
    rw [mul_comm, Nat.mul_add_div (by omega), Nat.div_eq_of_lt hr, add_zero]
  simp only [inv, h1, h2, h3]

theorem params {m a x b y : ℕ} (hm : m % 2 = 1) (h : (a, x, b, y) ∈ Q m) (hab : b < a) :
    ∃ s t r, r < s ∧ a = t * s + r + s ∧ b = t * s + r ∧ r % 2 = 1 ∧ s % 2 = 0 ∧
      (s / 2 + (x + y) / 2) % 2 = 1 := by
  obtain ⟨⟨h1, h2, h3, h4⟩, h5⟩ := mem_Q.1 h
  obtain ⟨s, rfl⟩ := Nat.exists_eq_add_of_lt hab
  obtain ⟨q, hq⟩ : ∃ q, s + 1 = 2 * q := ⟨(s + 1) / 2, by omega⟩
  have hb : b / (2 * q) * (2 * q) + b % (2 * q) = b := by rw [mul_comm]; exact Nat.div_add_mod _ _
  refine ⟨2 * q, b / (2 * q), b % (2 * q), Nat.mod_lt _ (by omega), by omega, hb.symm, ?_, by omega, ?_⟩
  · have : b / (2 * q) * (2 * q) = 2 * (b / (2 * q) * q) := by ring
    omega
  · obtain ⟨p, hp⟩ : ∃ p, x + y = 2 * p := ⟨(x + y) / 2, by omega⟩
    obtain ⟨i, rfl⟩ : ∃ i, x = 2 * i + 1 := ⟨x / 2, by omega⟩
    obtain ⟨j, rfl⟩ : ∃ i, b = 2 * i + 1 := ⟨b / 2, by omega⟩
    have h6 : m = 2 * (q * i + j * p) + q + p := by
      have h7 : 2 * m = (s + 1) * (2 * i + 1) + (2 * j + 1) * (2 * i + 1 + y) := by rw [← h5]; ring
      rw [hq, hp] at h7
      nlinarith
    rw [hp]; omega

theorem inv_spec {m a x b y : ℕ} (hm : m % 2 = 1) (h : (a, x, b, y) ∈ Q m) (hab : b < a) :
    inv (a, x, b, y) ∈ (Q m).filter (fun v => v.2.2.1 < v.1) ∧ inv (inv (a, x, b, y)) = (a, x, b, y) ∧
      χ₄ (a : ℕ) * χ₄ (b : ℕ) + χ₄ ((inv (a, x, b, y)).1 : ℕ) * χ₄ ((inv (a, x, b, y)).2.2.1 : ℕ) = 0 := by
  obtain ⟨s, t, r, hr, rfl, rfl, hr2, hs2, hst⟩ := params hm h hab
  obtain ⟨⟨h1, h2, h3, h4⟩, h5⟩ := mem_Q.1 h
  obtain ⟨p, hp⟩ : ∃ p, x + y = 2 * p := ⟨(x + y) / 2, by omega⟩
  obtain ⟨q, rfl⟩ : ∃ p, s = 2 * p := ⟨s / 2, by omega⟩
  obtain ⟨u, hu⟩ : ∃ u, u = x + t * (x + y) := ⟨_, rfl⟩
  have hu2 : u = x + 2 * (t * p) := by rw [hu, hp]; ring
  have e1 : x + (t + 1) * (x + y) = u + (x + y) := by rw [hu]; ring
  rw [inv_eq hr]
  refine ⟨mem_filter.2 ⟨mem_Q.2 ⟨⟨?_, hr2, ?_, ?_⟩, ?_⟩, ?_⟩, ?_, ?_⟩
  · omega
  · omega
  · omega
  · rw [← h5]
    obtain ⟨w, hw⟩ := Nat.exists_eq_add_of_le hr.le
    rw [hw, Nat.add_sub_cancel_left]; ring
  · simp only; omega
  · rw [show x + (t + 1) * (x + y) = t * (x + y) + x + (x + y) by ring, show x + t * (x + y) =
      t * (x + y) + x by ring, inv_eq (by omega)]
    rw [show r + (2 * q - r) = 2 * q by omega, show x + y - x = y by omega]
    refine Prod.ext ?_ (Prod.ext rfl (Prod.ext ?_ rfl))
    · change r + (t + 1) * (2 * q) = _; ring
    · change r + t * (2 * q) = _; ring
  · simp only
    rw [chi_mul h1 h3, chi_mul (by omega) (by omega)]
    obtain ⟨v, hv⟩ : ∃ v, v = t * (2 * q) + r := ⟨_, rfl⟩
    rw [e1, ← hu, ← hv]
    have hc : (v + 2 * q) % 4 = v % 4 ↔ ¬(u + (x + y)) % 4 = u % 4 := by omega
    by_cases h6 : (v + 2 * q) % 4 = v % 4
    · rw [if_pos h6, if_neg (hc.1 h6)]; norm_num
    · rw [if_neg h6, if_pos (by by_contra h7; exact h6 (hc.2 h7))]; norm_num

theorem sum_gt {m : ℕ} (hm : m % 2 = 1) :
    ∑ v ∈ (Q m).filter (fun v => v.2.2.1 < v.1), χ₄ (v.1 : ℕ) * χ₄ (v.2.2.1 : ℕ) = 0 := by
  refine sum_involution (fun v _ => inv v) ?_ ?_ ?_ ?_
  · rintro ⟨a, x, b, y⟩ h
    exact (inv_spec hm (mem_filter.1 h).1 (mem_filter.1 h).2).2.2
  · rintro ⟨a, x, b, y⟩ h h0 h1
    have := (inv_spec hm (mem_filter.1 h).1 (mem_filter.1 h).2).2.2
    rw [h1] at this
    simp only at this h0
    exact h0 (by linarith)
  · rintro ⟨a, x, b, y⟩ h
    exact (inv_spec hm (mem_filter.1 h).1 (mem_filter.1 h).2).1
  · rintro ⟨a, x, b, y⟩ h
    exact (inv_spec hm (mem_filter.1 h).1 (mem_filter.1 h).2).2.1

theorem sum_lt {m : ℕ} (hm : m % 2 = 1) :
    ∑ v ∈ (Q m).filter (fun v => v.1 < v.2.2.1), χ₄ (v.1 : ℕ) * χ₄ (v.2.2.1 : ℕ) = 0 := by
  rw [← sum_gt hm]
  refine sum_bij (fun v _ => (v.2.2.1, v.2.2.2, v.1, v.2.1)) ?_ ?_ ?_ ?_
  · rintro ⟨a, x, b, y⟩ h
    obtain ⟨h1, h2⟩ := mem_filter.1 h
    rw [mem_Q] at h1
    exact mem_filter.2 ⟨mem_Q.2 ⟨⟨h1.1.2.2.1, h1.1.2.2.2, h1.1.1, h1.1.2.1⟩, by rw [← h1.2, add_comm]⟩, h2⟩
  · rintro ⟨a, x, b, y⟩ _ ⟨a', x', b', y'⟩ _ h
    simp only [Prod.mk.injEq] at h ⊢
    tauto
  · rintro ⟨a, x, b, y⟩ h
    obtain ⟨h1, h2⟩ := mem_filter.1 h
    rw [mem_Q] at h1
    exact ⟨(b, y, a, x), mem_filter.2 ⟨mem_Q.2 ⟨⟨h1.1.2.2.1, h1.1.2.2.2, h1.1.1, h1.1.2.1⟩,
      by rw [← h1.2, add_comm]⟩, h2⟩, rfl⟩
  · rintro ⟨a, x, b, y⟩ _; exact mul_comm _ _

theorem sum_diag {m : ℕ} (hm : m % 2 = 1) :
    ∑ v ∈ (Q m).filter (fun v => v.1 = v.2.2.1), χ₄ (v.1 : ℕ) * χ₄ (v.2.2.1 : ℕ) = ∑ d ∈ m.divisors, (d : ℤ) := by
  have h1 : ∀ v ∈ (Q m).filter (fun v => v.1 = v.2.2.1), χ₄ (v.1 : ℕ) * χ₄ (v.2.2.1 : ℕ) = 1 := by
    rintro ⟨a, x, b, y⟩ h
    obtain ⟨h1, h2⟩ := mem_filter.1 h
    rw [mem_Q] at h1
    simp only at h2 ⊢
    subst h2
    rw [chi_mul h1.1.1 h1.1.1, if_pos rfl]
  rw [sum_congr rfl h1, sum_const, nsmul_one]
  have hm0 : 0 < m := by omega
  have h2 : ((Q m).filter (fun v => v.1 = v.2.2.1)).card = (m.divisorsAntidiagonal.sigma fun p => range p.2).card := by
    symm
    refine card_bij (fun q _ => (q.1.1, 2 * q.2 + 1, q.1.1, 2 * (q.1.2 - q.2) - 1)) ?_ ?_ ?_
    · rintro ⟨⟨a, c⟩, j⟩ h
      obtain ⟨h1, h2⟩ := mem_sigma.1 h
      simp only [Nat.mem_divisorsAntidiagonal, mem_range] at h1 h2
      have h3 : a % 2 = 1 := by
        have := h1.1 ▸ hm
        rw [← Nat.odd_iff, Nat.odd_mul, Nat.odd_iff] at this; exact this.1
      refine mem_filter.2 ⟨mem_Q.2 ⟨⟨h3, ?_, h3, ?_⟩, ?_⟩, rfl⟩
      · simp only; omega
      · simp only; omega
      simp only
      rw [← mul_add, show 2 * j + 1 + (2 * (c - j) - 1) = 2 * c by omega, ← h1.1]; ring
    · rintro ⟨⟨a, c⟩, j⟩ h ⟨⟨a', c'⟩, j'⟩ h' heq
      obtain ⟨-, h2⟩ := mem_sigma.1 h
      obtain ⟨-, h2'⟩ := mem_sigma.1 h'
      simp only [mem_range] at h2 h2'
      simp only [Prod.mk.injEq] at heq
      obtain ⟨rfl, h3, -, h4⟩ := heq
      obtain rfl : j = j' := by omega
      obtain rfl : c = c' := by omega
      rfl
    · rintro ⟨a, x, b, y⟩ h
      obtain ⟨h1, h2⟩ := mem_filter.1 h
      rw [mem_Q] at h1
      simp only at h2
      subst h2
      obtain ⟨⟨h3, h4, -, h5⟩, h6⟩ := h1
      refine ⟨⟨(a, (x + y) / 2), x / 2⟩, mem_sigma.2 ⟨?_, ?_⟩, ?_⟩
      · rw [Nat.mem_divisorsAntidiagonal]
        refine ⟨?_, hm0.ne'⟩
        have h7 : x + y = 2 * ((x + y) / 2) := by omega
        rw [← mul_add, h7] at h6
        simp only
        nlinarith
      · simp only [mem_range]; omega
      · simp only [Prod.mk.injEq, true_and]; omega
  rw [h2, card_sigma]
  simp only [card_range]
  push_cast
  exact Nat.sum_divisorsAntidiagonal' (f := fun _ d => (d : ℤ)) |>.trans (by
    simpa using Nat.sum_div_divisors m fun d => (d : ℤ))

theorem sum_Q {m : ℕ} (hm : m % 2 = 1) :
    ∑ v ∈ Q m, χ₄ (v.1 : ℕ) * χ₄ (v.2.2.1 : ℕ) = ∑ d ∈ m.divisors, (d : ℤ) := by
  have h1 := sum_filter_add_sum_filter_not (Q m) (fun v => v.1 = v.2.2.1) fun v => χ₄ (v.1 : ℕ) * χ₄ (v.2.2.1 : ℕ)
  have h2 := sum_filter_add_sum_filter_not ((Q m).filter fun v => ¬v.1 = v.2.2.1) (fun v => v.2.2.1 < v.1)
    fun v => χ₄ (v.1 : ℕ) * χ₄ (v.2.2.1 : ℕ)
  rw [filter_filter, filter_filter,
    filter_congr (q := fun v : ℕ × ℕ × ℕ × ℕ => v.2.2.1 < v.1) (fun v _ => by omega),
    filter_congr (p := fun v : ℕ × ℕ × ℕ × ℕ => ¬v.1 = v.2.2.1 ∧ ¬v.2.2.1 < v.1)
      (q := fun v : ℕ × ℕ × ℕ × ℕ => v.1 < v.2.2.1) (fun v _ => by omega),
    sum_gt hm, sum_lt hm] at h2
  rw [← h1, ← h2, sum_diag hm]; ring

/-- The convolution of the numbers of representations by two squares. -/
theorem sum_ff {m : ℕ} (hm : m % 2 = 1) :
    ∑ p ∈ (antidiagonal (2 * m)).filter (fun p => p.1 % 2 = 1), ff p.1 * ff p.2 = ∑ d ∈ m.divisors, (d : ℤ) := by
  rw [← sum_Q hm]
  rw [← sum_fiberwise_of_maps_to (g := fun v : ℕ × ℕ × ℕ × ℕ => (v.1 * v.2.1, v.2.2.1 * v.2.2.2))
    (t := (antidiagonal (2 * m)).filter (fun p => p.1 % 2 = 1))]
  · refine sum_congr rfl ?_
    rintro ⟨k, l⟩ h
    obtain ⟨h1, h2⟩ := mem_filter.1 h
    rw [mem_antidiagonal] at h1
    simp only at h1 h2
    have hl : l % 2 = 1 := by omega
    simp only
    have hf (k : ℕ) : ff k = ∑ i ∈ k.divisorsAntidiagonal, χ₄ (i.1 : ℕ) :=
      (Nat.sum_divisorsAntidiagonal (f := fun d _ => χ₄ (d : ℕ))).symm
    rw [hf, hf, sum_mul_sum, ← sum_product']
    refine sum_bij (fun q _ => (q.1.1, q.1.2, q.2.1, q.2.2)) ?_ ?_ ?_ ?_
    · rintro ⟨⟨a, x⟩, ⟨b, y⟩⟩ h
      simp only [mem_product, Nat.mem_divisorsAntidiagonal] at h
      obtain ⟨⟨rfl, -⟩, ⟨rfl, -⟩⟩ := h
      rw [← Nat.odd_iff, Nat.odd_mul, Nat.odd_iff, Nat.odd_iff] at h2 hl
      exact mem_filter.2 ⟨mem_Q.2 ⟨⟨h2.1, h2.2, hl.1, hl.2⟩, h1⟩, rfl⟩
    · rintro ⟨⟨a, x⟩, ⟨b, y⟩⟩ _ ⟨⟨a', x'⟩, ⟨b', y'⟩⟩ _ h
      simp only [Prod.mk.injEq] at h ⊢
      tauto
    · rintro ⟨a, x, b, y⟩ h
      obtain ⟨-, h3⟩ := mem_filter.1 h
      simp only [Prod.mk.injEq] at h3
      refine ⟨((a, x), (b, y)), ?_, rfl⟩
      simp only [mem_product, Nat.mem_divisorsAntidiagonal]
      exact ⟨⟨h3.1, by omega⟩, h3.2, by omega⟩
    · rintro ⟨⟨a, x⟩, ⟨b, y⟩⟩ _; rfl
  · rintro ⟨a, x, b, y⟩ h
    obtain ⟨⟨h1, h2, h3, h4⟩, h5⟩ := mem_Q.1 h
    refine mem_filter.2 ⟨mem_antidiagonal.2 h5, ?_⟩
    simp only
    rw [← Nat.odd_iff, Nat.odd_mul, Nat.odd_iff, Nat.odd_iff]; exact ⟨h1, h2⟩

end involution

section four

/-- The representations of `n` as a sum of four squares. -/
def R4 (n : ℕ) : Finset (ℤ × ℤ × ℤ × ℤ) :=
  (Icc (-(n : ℤ)) n ×ˢ Icc (-(n : ℤ)) n ×ˢ Icc (-(n : ℤ)) n ×ˢ Icc (-(n : ℤ)) n).filter fun v =>
    v.1 ^ 2 + v.2.1 ^ 2 + v.2.2.1 ^ 2 + v.2.2.2 ^ 2 = n

theorem mem_R4 {n : ℕ} {w x y z : ℤ} : (w, x, y, z) ∈ R4 n ↔ w ^ 2 + x ^ 2 + y ^ 2 + z ^ 2 = n := by
  simp only [R4, mem_filter, mem_product, mem_Icc, and_iff_right_iff_imp]
  intro h
  exact ⟨bound (y := x ^ 2 + y ^ 2 + z ^ 2) (by linarith) (by positivity),
    bound (y := w ^ 2 + y ^ 2 + z ^ 2) (by linarith) (by positivity),
    bound (y := w ^ 2 + x ^ 2 + z ^ 2) (by linarith) (by positivity),
    bound (y := w ^ 2 + x ^ 2 + y ^ 2) (by linarith) (by positivity)⟩

theorem sq_mod (x : ℤ) : (x % 2 = 0 ∧ x ^ 2 % 4 = 0) ∨ (x % 2 = 1 ∧ x ^ 2 % 4 = 1) := by
  rcases Int.emod_two_eq_zero_or_one x with h | h
  · left
    obtain ⟨y, rfl⟩ : ∃ y, x = 2 * y := ⟨x / 2, by omega⟩
    exact ⟨h, by ring_nf; omega⟩
  · right
    obtain ⟨y, rfl⟩ : ∃ y, x = 2 * y + 1 := ⟨x / 2, by omega⟩
    refine ⟨h, ?_⟩
    rw [show (2 * y + 1) ^ 2 = 1 + 4 * (y ^ 2 + y) by ring]; omega

/-- The rotation by 45 degrees in two planes. -/
theorem card_rotate (n : ℕ) : ((R4 (2 * n)).filter fun v => (v.1 + v.2.1) % 2 = 0).card = (R4 n).card := by
  symm
  refine card_bij (fun v _ => (v.1 + v.2.1, v.1 - v.2.1, v.2.2.1 + v.2.2.2, v.2.2.1 - v.2.2.2)) ?_ ?_ ?_
  · rintro ⟨w, x, y, z⟩ h
    rw [mem_R4] at h
    refine mem_filter.2 ⟨mem_R4.2 ?_, ?_⟩
    · push_cast; rw [← h]; ring
    · simp only; omega
  · rintro ⟨w, x, y, z⟩ _ ⟨w', x', y', z'⟩ _ h
    simp only [Prod.mk.injEq] at h ⊢
    omega
  · rintro ⟨w, x, y, z⟩ h
    obtain ⟨h1, h2⟩ := mem_filter.1 h
    rw [mem_R4] at h1
    simp only at h2
    push_cast at h1
    have hw := sq_mod w
    have hx := sq_mod x
    have hy := sq_mod y
    have hz := sq_mod z
    obtain ⟨a, ha⟩ : ∃ a, w + x = 2 * a := ⟨(w + x) / 2, by omega⟩
    obtain ⟨b, hb⟩ : ∃ a, y + z = 2 * a := ⟨(y + z) / 2, by omega⟩
    obtain rfl : x = 2 * a - w := by omega
    obtain rfl : z = 2 * b - y := by omega
    refine ⟨(a, w - a, b, y - b), mem_R4.2 ?_, ?_⟩
    · nlinarith
    · simp only [Prod.mk.injEq]; omega

theorem card_four_mul (n : ℕ) : (R4 (4 * n)).card = (R4 (2 * n)).card := by
  rw [← card_rotate (2 * n), show 2 * (2 * n) = 4 * n by ring]
  congr 1
  refine (filter_eq_self.2 ?_).symm
  rintro ⟨w, x, y, z⟩ h
  rw [mem_R4] at h
  push_cast at h
  have hw := sq_mod w
  have hx := sq_mod x
  have hy := sq_mod y
  have hz := sq_mod z
  simp only
  omega

theorem card_odd {m : ℕ} (hm : m % 2 = 1) :
    (((R4 (2 * m)).filter fun v => (v.1 + v.2.1) % 2 = 1).card : ℤ) = 16 * ∑ d ∈ m.divisors, (d : ℤ) := by
  rw [← sum_ff hm, card_eq_sum_card_fiberwise
    (f := fun v : ℤ × ℤ × ℤ × ℤ => ((v.1 ^ 2 + v.2.1 ^ 2).toNat, (v.2.2.1 ^ 2 + v.2.2.2 ^ 2).toNat))
    (t := (antidiagonal (2 * m)).filter (fun p => p.1 % 2 = 1)), mul_sum]
  · push_cast
    refine sum_congr rfl ?_
    rintro ⟨k, l⟩ h
    obtain ⟨h1, h2⟩ := mem_filter.1 h
    rw [mem_antidiagonal] at h1
    simp only at h1 h2
    have h3 := two_squares k h2
    have h4 := two_squares l (by omega)
    rw [show 16 * (ff k * ff l) = (4 * ff k) * (4 * ff l) by ring, ← h3, ← h4, rr, rr, ← Nat.cast_mul,
      ← card_product]
    congr 1
    symm
    refine card_bij (fun q _ => (q.1.1, q.1.2, q.2.1, q.2.2)) ?_ ?_ ?_
    · rintro ⟨⟨w, x⟩, ⟨y, z⟩⟩ h
      obtain ⟨h5, h6⟩ := mem_product.1 h
      rw [mem_R2] at h5 h6
      simp only at h5 h6
      have hw := sq_mod w
      have hx := sq_mod x
      refine mem_filter.2 ⟨mem_filter.2 ⟨mem_R4.2 (by push_cast [← h1]; linarith), ?_⟩, ?_⟩
      · simp only; omega
      · simp only [h5, h6, Int.toNat_natCast]
    · rintro ⟨⟨a, x⟩, ⟨b, y⟩⟩ _ ⟨⟨a', x'⟩, ⟨b', y'⟩⟩ _ h
      simp only [Prod.mk.injEq] at h ⊢
      tauto
    · rintro ⟨w, x, y, z⟩ h
      obtain ⟨-, h5⟩ := mem_filter.1 h
      simp only [Prod.mk.injEq] at h5
      have h6 : 0 ≤ w ^ 2 + x ^ 2 := by positivity
      have h7 : 0 ≤ y ^ 2 + z ^ 2 := by positivity
      refine ⟨((w, x), (y, z)), mem_product.2 ⟨mem_R2.2 ?_, mem_R2.2 ?_⟩, rfl⟩ <;> simp only <;> omega
  · rintro ⟨w, x, y, z⟩ h
    obtain ⟨h1, h2⟩ := mem_filter.1 (mem_coe.1 h)
    rw [mem_R4] at h1
    push_cast at h1
    simp only at h2
    have h6 : 0 ≤ w ^ 2 + x ^ 2 := by positivity
    have h7 : 0 ≤ y ^ 2 + z ^ 2 := by positivity
    have hw := sq_mod w
    have hx := sq_mod x
    refine mem_coe.2 (mem_filter.2 ⟨mem_antidiagonal.2 ?_, ?_⟩) <;> simp only <;> omega

theorem card_three {m : ℕ} (hm : m % 2 = 1) : (R4 (2 * m)).card = 3 * (R4 m).card := by
  have e1 : ((R4 (2 * m)).filter fun v => (v.1 + v.2.2.1) % 2 = 0).card = (R4 m).card := by
    rw [← card_rotate]
    refine card_bij (fun v _ => (v.1, v.2.2.1, v.2.1, v.2.2.2)) ?_ ?_ ?_
    · rintro ⟨w, x, y, z⟩ h
      obtain ⟨h1, h2⟩ := mem_filter.1 h
      rw [mem_R4] at h1
      exact mem_filter.2 ⟨mem_R4.2 (by linarith), h2⟩
    · rintro ⟨w, x, y, z⟩ _ ⟨w', x', y', z'⟩ _ h
      simp only [Prod.mk.injEq] at h ⊢; tauto
    · rintro ⟨w, x, y, z⟩ h
      obtain ⟨h1, h2⟩ := mem_filter.1 h
      rw [mem_R4] at h1
      exact ⟨(w, y, x, z), mem_filter.2 ⟨mem_R4.2 (by linarith), h2⟩, rfl⟩
  have e2 : ((R4 (2 * m)).filter fun v => (v.1 + v.2.2.2) % 2 = 0).card = (R4 m).card := by
    rw [← card_rotate]
    refine card_bij (fun v _ => (v.1, v.2.2.2, v.2.2.1, v.2.1)) ?_ ?_ ?_
    · rintro ⟨w, x, y, z⟩ h
      obtain ⟨h1, h2⟩ := mem_filter.1 h
      rw [mem_R4] at h1
      exact mem_filter.2 ⟨mem_R4.2 (by linarith), h2⟩
    · rintro ⟨w, x, y, z⟩ _ ⟨w', x', y', z'⟩ _ h
      simp only [Prod.mk.injEq] at h ⊢; tauto
    · rintro ⟨w, x, y, z⟩ h
      obtain ⟨h1, h2⟩ := mem_filter.1 h
      rw [mem_R4] at h1
      exact ⟨(w, z, y, x), mem_filter.2 ⟨mem_R4.2 (by linarith), h2⟩, rfl⟩
  have h1 := card_filter_add_card_filter_not (s := R4 (2 * m)) (fun v => (v.1 + v.2.1) % 2 = 0)
  have h2 := card_filter_add_card_filter_not (s := (R4 (2 * m)).filter fun v => ¬(v.1 + v.2.1) % 2 = 0)
    (fun v => (v.1 + v.2.2.1) % 2 = 0)
  have hpar : ∀ v ∈ R4 (2 * m), ((¬(v.1 + v.2.1) % 2 = 0 ∧ (v.1 + v.2.2.1) % 2 = 0) ↔ (v.1 + v.2.2.1) % 2 = 0) ∧
      ((¬(v.1 + v.2.1) % 2 = 0 ∧ ¬(v.1 + v.2.2.1) % 2 = 0) ↔ (v.1 + v.2.2.2) % 2 = 0) := by
    rintro ⟨w, x, y, z⟩ h
    rw [mem_R4] at h
    push_cast at h
    have hw := sq_mod w
    have hx := sq_mod x
    have hy := sq_mod y
    have hz := sq_mod z
    simp only
    omega
  rw [filter_filter, filter_filter, filter_congr fun v hv => (hpar v hv).1,
    filter_congr fun v hv => (hpar v hv).2, e1, e2] at h2
  rw [card_rotate] at h1
  omega

theorem card_of_odd {m : ℕ} (hm : m % 2 = 1) : ((R4 m).card : ℤ) = 8 * ∑ d ∈ m.divisors, (d : ℤ) := by
  have h1 := card_filter_add_card_filter_not (s := R4 (2 * m)) (fun v => (v.1 + v.2.1) % 2 = 0)
  rw [card_rotate, card_three hm, filter_congr (p := fun v : ℤ × ℤ × ℤ × ℤ => ¬(v.1 + v.2.1) % 2 = 0)
    (q := fun v => (v.1 + v.2.1) % 2 = 1) (fun v _ => by omega)] at h1
  have h2 := card_odd hm
  have h3 : ((R4 m).card : ℤ) + ((R4 (2 * m)).filter fun v => (v.1 + v.2.1) % 2 = 1).card = 3 * (R4 m).card := by
    exact_mod_cast h1
  linarith

theorem card_even {m : ℕ} (hm : m % 2 = 1) (k : ℕ) :
    ((R4 (2 ^ (k + 1) * m)).card : ℤ) = 24 * ∑ d ∈ m.divisors, (d : ℤ) := by
  induction k with
  | zero =>
    have h1 := card_of_odd hm
    have h2 := card_three hm
    rw [zero_add, pow_one, h2]; push_cast; rw [h1]; ring
  | succ k ih =>
    rw [← ih, show 2 ^ (k + 1 + 1) * m = 4 * (2 ^ k * m) by ring, card_four_mul,
      show 2 * (2 ^ k * m) = 2 ^ (k + 1) * m by ring]

theorem divisors_even {m : ℕ} (hm : m % 2 = 1) (k : ℕ) :
    ∑ d ∈ (2 ^ (k + 1) * m).divisors.filter (fun d => ¬4 ∣ d), d = 3 * ∑ d ∈ m.divisors, d := by
  have hm0 : m ≠ 0 := by rintro rfl; simp at hm
  have h1 : (2 ^ (k + 1) * m).divisors.filter (fun d => ¬4 ∣ d) =
      m.divisors ∪ m.divisors.image fun d => 2 * d := by
    ext d
    simp only [mem_filter, Nat.mem_divisors, mem_union, mem_image]
    constructor
    · rintro ⟨⟨h1, h2⟩, h3⟩
      rcases Nat.mod_two_eq_zero_or_one d with h | h
      · obtain ⟨e, rfl⟩ : ∃ e, d = 2 * e := ⟨d / 2, by omega⟩
        refine .inr ⟨e, ⟨?_, hm0⟩, rfl⟩
        have he : Nat.Coprime e (2 ^ (k + 1)) := Nat.Coprime.pow_right _ (Nat.coprime_two_right.2
          (Nat.odd_iff.2 (by omega)))
        exact he.dvd_of_dvd_mul_left ((dvd_mul_left e 2).trans h1)
      · have he : Nat.Coprime d (2 ^ (k + 1)) := Nat.Coprime.pow_right _ (Nat.coprime_two_right.2
          (Nat.odd_iff.2 h))
        exact .inl ⟨he.dvd_of_dvd_mul_left h1, hm0⟩
    · have hne : 2 ^ (k + 1) * m ≠ 0 := by positivity
      rintro (⟨h1, -⟩ | ⟨e, ⟨h1, -⟩, rfl⟩)
      · have := Odd.of_dvd_nat (Nat.odd_iff.2 hm) h1
        rw [Nat.odd_iff] at this
        exact ⟨⟨h1.mul_left _, hne⟩, by omega⟩
      · have := Odd.of_dvd_nat (Nat.odd_iff.2 hm) h1
        rw [Nat.odd_iff] at this
        exact ⟨⟨mul_dvd_mul (dvd_pow_self 2 (Nat.succ_ne_zero k)) h1, hne⟩, by omega⟩
  rw [h1, sum_union, sum_image (fun a _ b _ h => by simpa using h), ← mul_sum]
  · ring
  · rw [disjoint_left]
    intro d hd hd'
    obtain ⟨e, -, rfl⟩ := mem_image.1 hd'
    have := Odd.of_dvd_nat (Nat.odd_iff.2 hm) (Nat.dvd_of_mem_divisors hd)
    rw [Nat.odd_iff] at this
    omega

/-- Q3527095, **Jacobi's four-square theorem**: for `n ≥ 1` the number of quadruples of integers
`(w, x, y, z)` with `w² + x² + y² + z² = n` is eight times the sum of the divisors of `n` which are not
divisible by four. -/
theorem jacobi_four_square {n : ℕ} (hn : 1 ≤ n) :
    Nat.card {v : ℤ × ℤ × ℤ × ℤ // v.1 ^ 2 + v.2.1 ^ 2 + v.2.2.1 ^ 2 + v.2.2.2 ^ 2 = n} =
      8 * ∑ d ∈ n.divisors.filter (fun d => ¬4 ∣ d), d := by
  have h1 : Nat.card {v : ℤ × ℤ × ℤ × ℤ // v.1 ^ 2 + v.2.1 ^ 2 + v.2.2.1 ^ 2 + v.2.2.2 ^ 2 = n} = (R4 n).card :=
    Nat.subtype_card _ fun ⟨_, _, _, _⟩ => mem_R4
  rw [h1]
  obtain ⟨k, m, hm, rfl⟩ := Nat.exists_eq_two_pow_mul_odd (by omega : n ≠ 0)
  rw [Nat.odd_iff] at hm
  rcases k with _ | k
  · rw [pow_zero, one_mul, filter_eq_self.2]
    · have := card_of_odd hm
      zify; exact this
    · intro d hd h4
      have := Odd.of_dvd_nat (Nat.odd_iff.2 hm) (Nat.dvd_of_mem_divisors hd)
      rw [Nat.odd_iff] at this
      omega
  · rw [divisors_even hm k]
    have := card_even hm k
    have h2 : (R4 (2 ^ (k + 1) * m)).card = 24 * ∑ d ∈ m.divisors, d := by zify; exact this
    rw [h2]; ring

/-- The usual form for odd numbers and for even numbers. -/
theorem jacobi_odd {n : ℕ} (hn : n % 2 = 1) :
    Nat.card {v : ℤ × ℤ × ℤ × ℤ // v.1 ^ 2 + v.2.1 ^ 2 + v.2.2.1 ^ 2 + v.2.2.2 ^ 2 = n} =
      8 * ∑ d ∈ n.divisors, d := by
  rw [jacobi_four_square (by omega), filter_eq_self.2]
  intro d hd h4
  have := Odd.of_dvd_nat (Nat.odd_iff.2 hn) (Nat.dvd_of_mem_divisors hd)
  rw [Nat.odd_iff] at this
  omega

end four

end Thousand.Number2JacobiFourSquare
