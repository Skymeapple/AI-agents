import Thousand.Probability2HardyRamanujan
import Mathlib.Tactic

/-! # The Turán–Kubilius theorem -/

open Filter Topology Finset Real
open ArithmeticFunction (vonMangoldt)

namespace Thousand.Number3TuranKubilius

/-- The prime powers `p ^ ν ≤ N` with `ν ≥ 1`. -/
def PP (N : ℕ) : Finset ℕ := (Ioc 0 N).filter IsPrimePow

theorem mem_PP {N q : ℕ} : q ∈ PP N ↔ q ≤ N ∧ IsPrimePow q := by
  rw [PP, mem_filter, mem_Ioc]
  exact ⟨fun h => ⟨h.1.2, h.2⟩, fun h => ⟨⟨h.2.pos, h.1⟩, h.2⟩⟩

/-- `q` exactly divides `n`, for a prime power `q`. -/
def Ex (q n : ℕ) : Prop := q ∣ n ∧ ¬ q * q.minFac ∣ n

instance (q n : ℕ) : Decidable (Ex q n) := inferInstanceAs (Decidable (_ ∧ _))

theorem ex_iff {p k n : ℕ} (hp : p.Prime) (hk : k ≠ 0) (hn : n ≠ 0) : Ex (p ^ k) n ↔ n.factorization p = k := by
  rw [Ex, hp.pow_minFac hk, ← pow_succ, hp.pow_dvd_iff_le_factorization hn, hp.pow_dvd_iff_le_factorization hn]
  omega

/-! ### Counting -/

/-- The number of `n ≤ N` with a given property, as a real number. -/
theorem card_multiples (N d : ℕ) : (∑ n ∈ Ioc 0 N, if d ∣ n then (1 : ℝ) else 0) = ((N / d : ℕ) : ℝ) := by
  rw [Finset.sum_boole, Nat.Ioc_filter_dvd_card_eq_div]

/-- The density of the numbers that `q` exactly divides. -/
noncomputable def a (q : ℕ) : ℝ := 1 / q * (1 - 1 / q.minFac)

theorem ind_eq (q n : ℕ) : (if Ex q n then (1 : ℝ) else 0) =
    (if q ∣ n then 1 else 0) - (if q * q.minFac ∣ n then 1 else 0) := by
  by_cases h1 : q * q.minFac ∣ n
  · have h2 : q ∣ n := (dvd_mul_right _ _).trans h1
    simp [Ex, h1, h2]
  · by_cases h2 : q ∣ n <;> simp [Ex, h1, h2]

theorem floor_le (N d : ℕ) : ((N / d : ℕ) : ℝ) ≤ N / d := Nat.cast_div_le
theorem le_floor (N d : ℕ) : (N : ℝ) / d - 1 ≤ ((N / d : ℕ) : ℝ) := by
  have := Nat.lt_floor_add_one ((N : ℝ) / d)
  rw [Nat.floor_div_eq_div] at this
  linarith

variable {N : ℕ}

theorem a_nonneg {q : ℕ} : 0 ≤ a q := by
  rw [a]
  refine mul_nonneg (by positivity) (sub_nonneg.2 ?_)
  rcases Nat.eq_zero_or_pos q.minFac with h | h
  · simp [h]
  · rw [div_le_one (by exact_mod_cast h)]; exact_mod_cast h

theorem a_le (q : ℕ) : a q ≤ 1 / q := by
  rw [a]
  refine mul_le_of_le_one_right (by positivity) ?_
  have : (0 : ℝ) ≤ 1 / q.minFac := by positivity
  linarith

theorem count_le (q : ℕ) : (∑ n ∈ Ioc 0 N, if Ex q n then (1 : ℝ) else 0) ≤ N / q := by
  refine le_trans (Finset.sum_le_sum fun n _ => ?_) ((card_multiples N q).trans_le (floor_le N q))
  by_cases h : Ex q n
  · rw [if_pos h, if_pos h.1]
  · rw [if_neg h]; split_ifs <;> norm_num

theorem le_count (q : ℕ) : N * a q - 1 ≤ ∑ n ∈ Ioc 0 N, if Ex q n then (1 : ℝ) else 0 := by
  simp only [ind_eq, Finset.sum_sub_distrib, card_multiples]
  have h1 := le_floor N q
  have h2 := floor_le N (q * q.minFac)
  have h3 : N * a q = (N : ℝ) / q - N / ((q * q.minFac : ℕ) : ℝ) := by rw [a]; push_cast; ring
  linarith

theorem ind_mul {d e n : ℕ} (h : d.Coprime e) : (if d ∣ n then (1 : ℝ) else 0) * (if e ∣ n then 1 else 0) =
    if d * e ∣ n then 1 else 0 := by
  by_cases h1 : d ∣ n
  · by_cases h2 : e ∣ n
    · rw [if_pos h1, if_pos h2, if_pos (h.mul_dvd_of_dvd_of_dvd h1 h2), mul_one]
    · rw [if_neg h2, if_neg fun h3 => h2 ((dvd_mul_left _ _).trans h3), mul_zero]
  · rw [if_neg h1, if_neg fun h3 => h1 ((dvd_mul_right _ _).trans h3), zero_mul]

/-- The number of `n ≤ N` that two prime powers exactly divide. -/
theorem count_pair {q r : ℕ} (hq : IsPrimePow q) (hr : IsPrimePow r) (hqr : q ≠ r) :
    (∑ n ∈ Ioc 0 N, (if Ex q n then (1 : ℝ) else 0) * (if Ex r n then 1 else 0)) ≤
      N * (a q * a r) + 2 * if q.Coprime r ∧ q * r ≤ N then 1 else 0 := by
  have h0 : 0 ≤ N * (a q * a r) := mul_nonneg (Nat.cast_nonneg _) (mul_nonneg a_nonneg a_nonneg)
  split_ifs with h
  · obtain ⟨p, k, hp, hk, rfl⟩ := (isPrimePow_nat_iff _).1 hq
    obtain ⟨s, l, hs, hl, rfl⟩ := (isPrimePow_nat_iff _).1 hr
    have hps : p.Coprime s := ((Nat.coprime_pow_left_iff hk _ _).1 ((Nat.coprime_pow_right_iff hl _ _).1 h.1))
    have e1 (n : ℕ) : (if Ex (p ^ k) n then (1 : ℝ) else 0) * (if Ex (s ^ l) n then 1 else 0) =
        (if p ^ k * s ^ l ∣ n then 1 else 0) - (if p ^ k * (s ^ l * s) ∣ n then 1 else 0) -
          (if p ^ k * p * s ^ l ∣ n then 1 else 0) + (if p ^ k * p * (s ^ l * s) ∣ n then 1 else 0) := by
      rw [ind_eq, ind_eq, hp.pow_minFac hk.ne', hs.pow_minFac hl.ne', ← pow_succ, ← pow_succ,
        ← ind_mul (Nat.Coprime.pow _ _ hps), ← ind_mul (Nat.Coprime.pow _ _ hps), ← ind_mul (Nat.Coprime.pow _ _ hps),
        ← ind_mul (Nat.Coprime.pow _ _ hps)]
      ring
    simp only [e1, Finset.sum_add_distrib, Finset.sum_sub_distrib, card_multiples]
    have h1 := floor_le N (p ^ k * s ^ l)
    have h2 := le_floor N (p ^ k * (s ^ l * s))
    have h3 := le_floor N (p ^ k * p * s ^ l)
    have h4 := floor_le N (p ^ k * p * (s ^ l * s))
    have h5 : (N : ℝ) * (a (p ^ k) * a (s ^ l)) = (N : ℝ) / ((p ^ k * s ^ l : ℕ) : ℝ) -
        (N : ℝ) / ((p ^ k * (s ^ l * s) : ℕ) : ℝ) - (N : ℝ) / ((p ^ k * p * s ^ l : ℕ) : ℝ) +
          (N : ℝ) / ((p ^ k * p * (s ^ l * s) : ℕ) : ℝ) := by
      rw [a, a, hp.pow_minFac hk.ne', hs.pow_minFac hl.ne']; push_cast; ring
    linarith
  · refine le_of_eq_of_le (Finset.sum_eq_zero fun n hn => ?_) (by linarith)
    by_contra hne
    have h1 : Ex q n := by by_contra h1; exact hne (by rw [if_neg h1, zero_mul])
    have h2 : Ex r n := by by_contra h1; exact hne (by rw [if_neg h1, mul_zero])
    obtain ⟨p, k, hp, hk, rfl⟩ := (isPrimePow_nat_iff _).1 hq
    obtain ⟨s, l, hs, hl, rfl⟩ := (isPrimePow_nat_iff _).1 hr
    rw [mem_Ioc] at hn
    have hn0 : n ≠ 0 := by omega
    have hps : p ≠ s := by
      rintro rfl
      rw [ex_iff hp hk.ne' hn0] at h1
      rw [ex_iff hp hl.ne' hn0] at h2
      exact hqr (by rw [← h1, ← h2])
    have hcop : (p ^ k).Coprime (s ^ l) := Nat.Coprime.pow _ _ ((Nat.coprime_primes hp hs).2 hps)
    exact h ⟨hcop, (Nat.le_of_dvd hn.1 (hcop.mul_dvd_of_dvd_of_dvd h1.1 h2.1)).trans hn.2⟩

/-! ### The main inequality for non-negative functions -/

/-- The additive function with values `g q` at prime powers, on numbers up to `N`. -/
noncomputable def F (N : ℕ) (g : ℕ → ℝ) (n : ℕ) : ℝ := ∑ q ∈ PP N, if Ex q n then g q else 0

/-- The pairs of coprime prime powers with product at most `N`. -/
def R (N : ℕ) : Finset (ℕ × ℕ) := (PP N ×ˢ PP N).filter fun x => x.1.Coprime x.2 ∧ x.1 * x.2 ≤ N

/-- The error term. -/
noncomputable def δ (N : ℕ) : ℝ :=
  2 * √((R N).card / N) + 2 * √((∑ q ∈ PP N, 1 / (q : ℝ)) * ((PP N).card / N))

theorem cauchy {ι : Type*} (s : Finset ι) (f g : ι → ℝ) (hf : ∀ i ∈ s, 0 ≤ f i) (hg : ∀ i ∈ s, 0 ≤ g i) :
    ∑ i ∈ s, √(f i) * √(g i) ≤ √(∑ i ∈ s, f i) * √(∑ i ∈ s, g i) := by
  refine (Real.sum_mul_le_sqrt_mul_sqrt _ _ _).trans (le_of_eq ?_)
  congr 2 <;> refine Finset.sum_congr rfl fun i hi => ?_
  · exact Real.sq_sqrt (hf i hi)
  · exact Real.sq_sqrt (hg i hi)

theorem nonneg_case (hN : 1 ≤ N) (g : ℕ → ℝ) (hg : ∀ q, 0 ≤ g q) :
    ∑ n ∈ Ioc 0 N, (F N g n - ∑ q ∈ PP N, g q * a q) ^ 2 ≤ N * ((1 + δ N) * ∑ q ∈ PP N, g q ^ 2 / q) := by
  set A := ∑ q ∈ PP N, g q * a q with hA
  set B := ∑ q ∈ PP N, g q ^ 2 / q with hB
  have hN0 : (0 : ℝ) < N := by exact_mod_cast hN
  have hA0 : 0 ≤ A := Finset.sum_nonneg fun q _ => mul_nonneg (hg q) a_nonneg
  have hB0 : 0 ≤ B := Finset.sum_nonneg fun q _ => by positivity
  have hq0 (q) (hq : q ∈ PP N) : (0 : ℝ) < q := by exact_mod_cast (mem_PP.1 hq).2.pos
  have hF (n) : F N g n = ∑ q ∈ PP N, g q * if Ex q n then 1 else 0 :=
    Finset.sum_congr rfl fun q _ => by rw [mul_ite, mul_one, mul_zero]
  -- first moment
  have h1 : N * A - ∑ q ∈ PP N, g q ≤ ∑ n ∈ Ioc 0 N, F N g n := by
    simp only [hF]
    rw [Finset.sum_comm, hA, Finset.mul_sum, ← Finset.sum_sub_distrib]
    refine Finset.sum_le_sum fun q _ => ?_
    rw [← Finset.mul_sum]
    have := mul_le_mul_of_nonneg_left (le_count (N := N) q) (hg q)
    linarith
  -- second moment
  have h2 : ∑ n ∈ Ioc 0 N, F N g n ^ 2 ≤ N * B + N * A ^ 2 + 2 * ∑ x ∈ R N, g x.1 * g x.2 := by
    have e1 : ∑ n ∈ Ioc 0 N, F N g n ^ 2 = ∑ q ∈ PP N, ∑ r ∈ PP N, g q * g r *
        ∑ n ∈ Ioc 0 N, (if Ex q n then (1 : ℝ) else 0) * (if Ex r n then 1 else 0) := by
      simp only [hF, sq, Finset.sum_mul_sum]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun q _ => ?_
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun r _ => ?_
      rw [Finset.mul_sum]
      exact Finset.sum_congr rfl fun n _ => by ring
    have e2 : ∑ x ∈ R N, g x.1 * g x.2 = ∑ q ∈ PP N, ∑ r ∈ PP N, g q * g r *
        if q.Coprime r ∧ q * r ≤ N then 1 else 0 := by
      rw [R, Finset.sum_filter, Finset.sum_product]
      refine Finset.sum_congr rfl fun q _ => Finset.sum_congr rfl fun r _ => ?_
      rw [mul_ite, mul_one, mul_zero]
    have e3 : N * B = ∑ q ∈ PP N, ∑ r ∈ PP N, if q = r then N * (g q ^ 2 / q) else 0 := by
      rw [hB, Finset.mul_sum]
      refine Finset.sum_congr rfl fun q hq => ?_
      rw [Finset.sum_ite_eq, if_pos hq]
    have e4 : N * A ^ 2 = ∑ q ∈ PP N, ∑ r ∈ PP N, N * ((g q * a q) * (g r * a r)) := by
      rw [sq, hA, Finset.sum_mul_sum, Finset.mul_sum]
      exact Finset.sum_congr rfl fun q _ => by rw [Finset.mul_sum]
    rw [e1, e2, e3, e4, Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_le_sum fun q hq => ?_
    rw [Finset.mul_sum, ← Finset.sum_add_distrib, ← Finset.sum_add_distrib]
    refine Finset.sum_le_sum fun r hr => ?_
    have hqr := mul_nonneg (hg q) (hg r)
    have hind : (0 : ℝ) ≤ if q.Coprime r ∧ q * r ≤ N then 1 else 0 := by split_ifs <;> norm_num
    by_cases h : q = r
    · subst h
      rw [if_pos rfl]
      have e5 : ∑ n ∈ Ioc 0 N, (if Ex q n then (1 : ℝ) else 0) * (if Ex q n then 1 else 0) =
          ∑ n ∈ Ioc 0 N, if Ex q n then (1 : ℝ) else 0 :=
        Finset.sum_congr rfl fun n _ => by split_ifs <;> norm_num
      rw [e5]
      have h3 := mul_le_mul_of_nonneg_left (count_le (N := N) q) hqr
      have h4 : 0 ≤ N * ((g q * a q) * (g q * a q)) := mul_nonneg hN0.le (mul_self_nonneg _)
      have h5 : g q * g q * (N / q) = N * (g q ^ 2 / q) := by ring
      have h6 := mul_nonneg hqr hind
      linarith
    · rw [if_neg h, zero_add]
      have h3 := mul_le_mul_of_nonneg_left (count_pair (N := N) (mem_PP.1 hq).2 (mem_PP.1 hr).2 h) hqr
      refine h3.trans (le_of_eq ?_); ring
  -- Cauchy–Schwarz for the two error terms
  have h3 : ∑ x ∈ R N, g x.1 * g x.2 ≤ N * (B * √((R N).card / N)) := by
    have hR (x) (hx : x ∈ R N) : x.1 ∈ PP N ∧ x.2 ∈ PP N ∧ x.1 * x.2 ≤ N := by
      rw [R, mem_filter, mem_product] at hx; exact ⟨hx.1.1, hx.1.2, hx.2.2⟩
    have e1 : ∑ x ∈ R N, g x.1 * g x.2 =
        ∑ x ∈ R N, √((g x.1 ^ 2 / x.1) * (g x.2 ^ 2 / x.2)) * √((x.1 * x.2 : ℝ)) := by
      refine Finset.sum_congr rfl fun x hx => ?_
      have p1 := hq0 _ (hR x hx).1
      have p2 := hq0 _ (hR x hx).2.1
      rw [← Real.sqrt_mul (by positivity), show (g x.1 ^ 2 / x.1) * (g x.2 ^ 2 / x.2) * (x.1 * x.2 : ℝ) =
        (g x.1 * g x.2) ^ 2 by field_simp, Real.sqrt_sq (mul_nonneg (hg _) (hg _))]
    rw [e1]
    refine (cauchy _ _ _ (fun x _ => by positivity) fun x _ => by positivity).trans ?_
    have e2 : ∑ x ∈ R N, (g x.1 ^ 2 / x.1) * (g x.2 ^ 2 / x.2) ≤ B ^ 2 := by
      rw [sq, hB, Finset.sum_mul_sum, ← Finset.sum_product']
      exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) fun x _ _ => by positivity
    have e3 : ∑ x ∈ R N, (x.1 * x.2 : ℝ) ≤ N ^ 2 * ((R N).card / N) := by
      have : ∑ x ∈ R N, (x.1 * x.2 : ℝ) ≤ ∑ x ∈ R N, (N : ℝ) :=
        Finset.sum_le_sum fun x hx => by exact_mod_cast (hR x hx).2.2
      refine this.trans (le_of_eq ?_)
      rw [Finset.sum_const, nsmul_eq_mul]; field_simp
    calc _ ≤ √(B ^ 2) * √(N ^ 2 * ((R N).card / N)) :=
          mul_le_mul (Real.sqrt_le_sqrt e2) (Real.sqrt_le_sqrt e3) (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
      _ = _ := by rw [Real.sqrt_sq hB0, Real.sqrt_mul (by positivity), Real.sqrt_sq hN0.le]; ring
  have h4 : A * ∑ q ∈ PP N, g q ≤ N * (B * √((∑ q ∈ PP N, 1 / (q : ℝ)) * ((PP N).card / N))) := by
    have e1 : A ≤ √B * √(∑ q ∈ PP N, 1 / (q : ℝ)) := by
      have : A ≤ ∑ q ∈ PP N, √(g q ^ 2 / q) * √(1 / q) := by
        refine Finset.sum_le_sum fun q hq => ?_
        have p1 := hq0 q hq
        rw [← Real.sqrt_mul (by positivity), show g q ^ 2 / q * (1 / q) = (g q * (1 / q)) ^ 2 by ring,
          Real.sqrt_sq (mul_nonneg (hg q) (by positivity))]
        exact mul_le_mul_of_nonneg_left (a_le q) (hg q)
      exact this.trans (cauchy _ _ _ (fun q _ => by positivity) fun q _ => by positivity)
    have e2 : ∑ q ∈ PP N, g q ≤ √B * √(N ^ 2 * ((PP N).card / N)) := by
      have : ∑ q ∈ PP N, g q = ∑ q ∈ PP N, √(g q ^ 2 / q) * √q := by
        refine Finset.sum_congr rfl fun q hq => ?_
        have p1 := hq0 q hq
        rw [← Real.sqrt_mul (by positivity), div_mul_cancel₀ _ p1.ne', Real.sqrt_sq (hg q)]
      rw [this]
      refine (cauchy _ _ _ (fun q _ => by positivity) fun q _ => by positivity).trans ?_
      refine mul_le_mul_of_nonneg_left (Real.sqrt_le_sqrt ?_) (Real.sqrt_nonneg _)
      have : ∑ q ∈ PP N, (q : ℝ) ≤ ∑ q ∈ PP N, (N : ℝ) :=
        Finset.sum_le_sum fun q hq => by exact_mod_cast (mem_PP.1 hq).1
      refine this.trans (le_of_eq ?_)
      rw [Finset.sum_const, nsmul_eq_mul]; field_simp
    have hs : 0 ≤ ∑ q ∈ PP N, 1 / (q : ℝ) := Finset.sum_nonneg fun q _ => by positivity
    refine (mul_le_mul e1 e2 (Finset.sum_nonneg fun q _ => hg q) (by positivity)).trans (le_of_eq ?_)
    rw [Real.sqrt_mul (by positivity) _, Real.sqrt_sq hN0.le, Real.sqrt_mul hs]
    linear_combination (N * √(∑ q ∈ PP N, 1 / (q : ℝ)) * √((PP N).card / N)) * Real.mul_self_sqrt hB0
  have h5 : ∑ n ∈ Ioc 0 N, (F N g n - A) ^ 2 =
      ∑ n ∈ Ioc 0 N, F N g n ^ 2 - 2 * A * ∑ n ∈ Ioc 0 N, F N g n + N * A ^ 2 := by
    have : ∀ n, (F N g n - A) ^ 2 = F N g n ^ 2 - 2 * A * F N g n + A ^ 2 := fun n => by ring
    simp only [this, Finset.sum_add_distrib, Finset.sum_sub_distrib, ← Finset.mul_sum, Finset.sum_const,
      Nat.card_Ioc, Nat.sub_zero, nsmul_eq_mul]
  rw [h5]
  have h6 := mul_le_mul_of_nonneg_left h1 (show 0 ≤ 2 * A by positivity)
  have h7 : N * ((1 + δ N) * B) = N * B + 2 * (N * (B * √((R N).card / N))) +
      2 * (N * (B * √((∑ q ∈ PP N, 1 / (q : ℝ)) * ((PP N).card / N)))) := by rw [δ]; ring
  rw [h7]
  nlinarith

/-! ### The error term tends to zero -/

open Thousand.HardyRamanujan

theorem log_two_le {q : ℕ} (hq : IsPrimePow q) : log 2 ≤ vonMangoldt q := by
  rw [ArithmeticFunction.vonMangoldt_apply, if_pos hq]
  exact log_le_log two_pos (by exact_mod_cast (Nat.minFac_prime hq.one_lt.ne').two_le)

theorem sum_inv_le : ∃ C : ℝ, 0 ≤ C ∧ ∀ N : ℕ, 2 ≤ N → ∑ q ∈ PP N, 1 / (q : ℝ) ≤ log (log N) + C := by
  obtain ⟨C, hC0, hC⟩ := mertens_second
  set D := ∑' n : ℕ, (if n.Prime then 0 else vonMangoldt n) / n with hD
  have h0 (n : ℕ) : 0 ≤ (if n.Prime then 0 else vonMangoldt n) / n := by
    split_ifs
    · simp
    · exact div_nonneg ArithmeticFunction.vonMangoldt_nonneg (Nat.cast_nonneg _)
  have hl : 0 < log 2 := log_pos one_lt_two
  have hD0 : 0 ≤ D := tsum_nonneg h0
  refine ⟨C + D / log 2, by positivity, fun N hN => ?_⟩
  have h1 : ∑ q ∈ PP N, 1 / (q : ℝ) ≤
      ∑ q ∈ PP N, ((if q.Prime then 1 / (q : ℝ) else 0) + (if q.Prime then 0 else vonMangoldt q) / q / log 2) := by
    refine Finset.sum_le_sum fun q hq => ?_
    split_ifs with h
    · simp
    · rw [zero_add, le_div_iff₀ hl, one_div, inv_mul_eq_div]
      exact div_le_div_of_nonneg_right (log_two_le (mem_PP.1 hq).2) (Nat.cast_nonneg _)
  refine h1.trans ?_
  rw [Finset.sum_add_distrib]
  have h2 : ∑ q ∈ PP N, (if q.Prime then 1 / (q : ℝ) else 0) ≤ primeSum N := by
    rw [primeSum]
    exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) fun q _ _ => by positivity
  have h3 : ∑ q ∈ PP N, (if q.Prime then 0 else vonMangoldt q) / q / log 2 ≤ D / log 2 := by
    rw [← Finset.sum_div]
    exact div_le_div_of_nonneg_right (summable_nonprime.sum_le_tsum _ fun n _ => h0 n) hl.le
  have h4 := (abs_le.1 (hC N hN)).2
  linarith

theorem card_PP_le : ∃ C : ℝ, 0 ≤ C ∧ ∀ᶠ N : ℕ in atTop, ((PP N).card : ℝ) ≤ C * N / log N := by
  obtain ⟨C, hC⟩ := Chebyshev.psi_sub_theta_le_mul_sqrt
  have hl : 0 < log 2 := log_pos one_lt_two
  have hl4 : 0 < log 4 := log_pos (by norm_num)
  refine ⟨(log 4 + 1) + |C| / log 2, by positivity, ?_⟩
  have h1 := tendsto_natCast_atTop_atTop (R := ℝ) |>.eventually (Chebyshev.eventually_primeCounting_le one_pos)
  have h2 : ∀ᶠ N : ℕ in atTop, log N ≤ √N := by
    have h3 := (isLittleO_log_rpow_atTop (r := 1 / 2) (by norm_num)).bound one_pos
    filter_upwards [tendsto_natCast_atTop_atTop (R := ℝ) |>.eventually h3, eventually_ge_atTop 1] with N hN hN1
    rw [one_mul, ← Real.sqrt_eq_rpow, Real.norm_of_nonneg (Real.sqrt_nonneg _)] at hN
    exact (le_abs_self _).trans hN
  filter_upwards [h1, h2, eventually_ge_atTop 2] with N h1 h2 hN
  rw [Nat.floor_natCast] at h1
  have hlog : 0 < log N := log_pos (by exact_mod_cast hN)
  have hN0 : (0 : ℝ) < N := by positivity
  have h3 : ((PP N).card : ℝ) ≤ (Nat.primeCounting N : ℝ) + (((Ioc 0 N).filter fun n => ¬ n.Prime).filter IsPrimePow).card := by
    have e1 : PP N ⊆ (Ioc 0 N).filter Nat.Prime ∪ ((Ioc 0 N).filter fun n => ¬ n.Prime).filter IsPrimePow := by
      intro q hq
      rw [PP, mem_filter] at hq
      by_cases h : q.Prime
      · exact mem_union_left _ (mem_filter.2 ⟨hq.1, h⟩)
      · exact mem_union_right _ (mem_filter.2 ⟨mem_filter.2 ⟨hq.1, h⟩, hq.2⟩)
    have e2 : ((Ioc 0 N).filter Nat.Prime).card ≤ Nat.primeCounting N := by
      rw [Nat.primeCounting, Nat.primeCounting', Nat.count_eq_card_filter_range]
      refine Finset.card_le_card fun q hq => ?_
      rw [mem_filter, mem_Ioc] at hq
      exact mem_filter.2 ⟨Finset.mem_range.2 (by omega), hq.2⟩
    exact_mod_cast (Finset.card_le_card e1).trans ((Finset.card_union_le _ _).trans (Nat.add_le_add_right e2 _))
  have h4 : (((Ioc 0 N).filter fun n => ¬ n.Prime).filter IsPrimePow).card * log 2 ≤ |C| * √N := by
    have e1 := Chebyshev.psi_sub_theta_eq_sum_not_prime N
    rw [Nat.floor_natCast] at e1
    refine le_trans ?_ ((hC N).trans (mul_le_mul_of_nonneg_right (le_abs_self C) (Real.sqrt_nonneg _)))
    rw [e1, ← nsmul_eq_mul, ← Finset.sum_const]
    exact (Finset.sum_le_sum fun q hq => log_two_le (mem_filter.1 hq).2).trans
      (Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) fun _ _ _ =>
        ArithmeticFunction.vonMangoldt_nonneg)
  have h5 : √N ≤ N / log N := by
    rw [le_div_iff₀ hlog]
    exact (mul_le_mul_of_nonneg_left h2 (Real.sqrt_nonneg _)).trans_eq (Real.mul_self_sqrt hN0.le)
  have h6 : ((((Ioc 0 N).filter fun n => ¬ n.Prime).filter IsPrimePow).card : ℝ) ≤ |C| / log 2 * (N / log N) := by
    rw [← le_div_iff₀ hl] at h4
    refine h4.trans ?_
    rw [mul_div_right_comm]
    exact mul_le_mul_of_nonneg_left h5 (by positivity)
  calc _ ≤ _ := h3
    _ ≤ (log 4 + 1) * N / log N + |C| / log 2 * (N / log N) := add_le_add h1 h6
    _ = _ := by ring

theorem primeSum_tendsto : Tendsto primeSum atTop atTop := by
  obtain ⟨C, hC0, hC⟩ := mertens_second
  have h1 : Tendsto (fun N : ℕ => log (log N) - C) atTop atTop :=
    tendsto_atTop_add_const_right _ _ (tendsto_log_atTop.comp (tendsto_log_atTop.comp tendsto_natCast_atTop_atTop))
  refine tendsto_atTop_mono' _ ?_ h1
  filter_upwards [eventually_ge_atTop 2] with N hN
  have := (abs_le.1 (hC N hN)).1
  linarith

theorem card_R_le (N : ℕ) : (R N).card ≤ 2 * ((Ioc 0 N).filter fun n =>
    ArithmeticFunction.cardDistinctFactors n ≤ 2).card := by
  classical
  set S := (Ioc 0 N).filter fun n => ArithmeticFunction.cardDistinctFactors n ≤ 2
  have h1 : (R N).card ≤ (S.sigma fun n => n.primeFactors).card := by
    refine Finset.card_le_card_of_injOn (fun x => ⟨x.1 * x.2, x.1.minFac⟩) ?_ ?_
    · rintro ⟨q, r⟩ hx
      rw [R, mem_coe, mem_filter, mem_product] at hx
      obtain ⟨⟨hq, hr⟩, hcop, hle⟩ := hx
      have hq' := (mem_PP.1 hq).2
      have hr' := (mem_PP.1 hr).2
      have h0 : q * r ≠ 0 := mul_ne_zero hq'.ne_zero hr'.ne_zero
      refine mem_coe.2 (mem_sigma.2 ⟨mem_filter.2 ⟨mem_Ioc.2 ⟨Nat.pos_of_ne_zero h0, hle⟩, ?_⟩, ?_⟩)
      · obtain ⟨p, k, hp, hk, rfl⟩ := (isPrimePow_nat_iff _).1 hq'
        obtain ⟨s, l, hs, hl, rfl⟩ := (isPrimePow_nat_iff _).1 hr'
        rw [ArithmeticFunction.cardDistinctFactors_eq_card_primeFactors, hcop.primeFactors_mul,
          Nat.primeFactors_prime_pow hk.ne' hp, Nat.primeFactors_prime_pow hl.ne' hs]
        exact Finset.card_union_le _ _
      · exact Nat.mem_primeFactors.2 ⟨Nat.minFac_prime hq'.one_lt.ne', (Nat.minFac_dvd q).mul_right _, h0⟩
    · rintro ⟨q, r⟩ hx ⟨q', r'⟩ hx' he
      rw [R, mem_coe, mem_filter, mem_product] at hx hx'
      obtain ⟨⟨hq, hr⟩, hcop, -⟩ := hx
      obtain ⟨⟨hq', hr'⟩, hcop', -⟩ := hx'
      rw [Sigma.mk.injEq] at he
      obtain ⟨he1, he2⟩ := he
      have he2 := eq_of_heq he2
      have key : ∀ {q r : ℕ}, IsPrimePow q → IsPrimePow r → q.Coprime r → q = q.minFac ^ (q * r).factorization q.minFac := by
        intro q r hq hr hcop
        obtain ⟨p, k, hp, hk, rfl⟩ := (isPrimePow_nat_iff _).1 hq
        have h0 : p ^ k * r ≠ 0 := mul_ne_zero hq.ne_zero hr.ne_zero
        rw [hp.pow_minFac hk.ne']
        congr 1
        refine ((ex_iff hp hk.ne' h0).1 ⟨dvd_mul_right _ _, ?_⟩).symm
        rw [hp.pow_minFac hk.ne', Nat.mul_dvd_mul_iff_left (Nat.pos_of_ne_zero hq.ne_zero)]
        intro h
        exact hp.one_lt.ne' (Nat.eq_one_of_dvd_coprimes hcop (dvd_pow_self p hk.ne') h)
      have e1 : q = q' := by
        have k1 : q = q.minFac ^ (q * r).factorization q.minFac := key (mem_PP.1 hq).2 (mem_PP.1 hr).2 hcop
        have k2 : q' = q'.minFac ^ (q' * r').factorization q'.minFac := key (mem_PP.1 hq').2 (mem_PP.1 hr').2 hcop'
        change (q * r) = q' * r' at he1
        change q.minFac = q'.minFac at he2
        refine k1.trans (Eq.trans ?_ k2.symm)
        rw [he1, he2]
      subst e1
      exact Prod.ext rfl (Nat.eq_of_mul_eq_mul_left (mem_PP.1 hq).2.pos he1)
  refine h1.trans ?_
  rw [Finset.card_sigma, mul_comm]
  refine (Finset.sum_le_card_nsmul _ _ 2 fun n hn => ?_)
  have := (mem_filter.1 hn).2
  rwa [ArithmeticFunction.cardDistinctFactors_eq_card_primeFactors] at this

theorem card_R_tendsto : Tendsto (fun N : ℕ => ((R N).card : ℝ) / N) atTop (𝓝 0) := by
  have h1 : Tendsto (fun N : ℕ => 24 / primeSum N) atTop (𝓝 0) := primeSum_tendsto.const_div_atTop 24
  refine squeeze_zero' (Eventually.of_forall fun N => by positivity) ?_ h1
  filter_upwards [primeSum_tendsto.eventually_ge_atTop 4, eventually_ge_atTop 1] with N hM hN
  have hN0 : (0 : ℝ) < N := by exact_mod_cast hN
  set S := (Ioc 0 N).filter fun n => ArithmeticFunction.cardDistinctFactors n ≤ 2 with hS
  have h2 : (S.card : ℝ) * (primeSum N / 2) ^ 2 ≤ 3 * N * primeSum N := by
    refine le_trans ?_ (turan N)
    rw [← nsmul_eq_mul, ← Finset.sum_const]
    refine (Finset.sum_le_sum fun n hn => ?_).trans
      (Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) fun _ _ _ => sq_nonneg _)
    have : ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) ≤ 2 := by exact_mod_cast (mem_filter.1 hn).2
    nlinarith
  have h3 : ((R N).card : ℝ) ≤ 2 * S.card := by exact_mod_cast card_R_le N
  have hM0 : 0 < primeSum N := by linarith
  rw [div_le_div_iff₀ hN0 hM0]
  have h4 : (S.card : ℝ) * primeSum N ≤ 12 * N := by
    have : (S.card : ℝ) * primeSum N * primeSum N ≤ 12 * N * primeSum N := by nlinarith
    exact le_of_mul_le_mul_right this hM0
  nlinarith

theorem δ_nonneg (N : ℕ) : 0 ≤ δ N := by rw [δ]; positivity

theorem δ_tendsto : Tendsto δ atTop (𝓝 0) := by
  have h1 : Tendsto (fun N : ℕ => (∑ q ∈ PP N, 1 / (q : ℝ)) * (((PP N).card : ℝ) / N)) atTop (𝓝 0) := by
    obtain ⟨C, hC0, hC⟩ := sum_inv_le
    obtain ⟨D, hD0, hD⟩ := card_PP_le
    have h2 : Tendsto (fun N : ℕ => D * (log (log N) / log N + C / log N)) atTop (𝓝 0) := by
      have e1 : Tendsto (fun N : ℕ => log N) atTop atTop := tendsto_log_atTop.comp tendsto_natCast_atTop_atTop
      have e2 : Tendsto (fun x : ℝ => log x / x) atTop (𝓝 0) := isLittleO_log_id_atTop.tendsto_div_nhds_zero
      have := ((e2.comp e1).add (e1.const_div_atTop C)).const_mul D
      rwa [add_zero, mul_zero] at this
    refine squeeze_zero' (Eventually.of_forall fun N => by positivity) ?_ h2
    filter_upwards [hD, eventually_ge_atTop 2] with N h3 hN
    have hN0 : (0 : ℝ) < N := by positivity
    have h4 := hC N hN
    have h5 : ((PP N).card : ℝ) / N ≤ D / log N := by
      rw [div_le_iff₀ hN0]; exact h3.trans_eq (by ring)
    have h6 : 0 ≤ ∑ q ∈ PP N, 1 / (q : ℝ) := Finset.sum_nonneg fun q _ => by positivity
    refine (mul_le_mul h4 h5 (by positivity) (h6.trans h4)).trans_eq (by ring)
  have h2 := (((Real.continuous_sqrt.tendsto 0).comp card_R_tendsto).const_mul 2).add
    (((Real.continuous_sqrt.tendsto 0).comp h1).const_mul 2)
  rw [Real.sqrt_zero, mul_zero, add_zero] at h2
  exact h2

/-! ### Real and complex functions -/

theorem real_case {N : ℕ} (hN : 1 ≤ N) (g : ℕ → ℝ) :
    ∑ n ∈ Ioc 0 N, (F N g n - ∑ q ∈ PP N, g q * a q) ^ 2 ≤ N * ((2 + 2 * δ N) * ∑ q ∈ PP N, g q ^ 2 / q) := by
  have h1 := nonneg_case hN (fun q => max (g q) 0) fun q => le_max_right _ _
  have h2 := nonneg_case hN (fun q => max (-g q) 0) fun q => le_max_right _ _
  have e0 (x : ℝ) : x = max x 0 - max (-x) 0 := by
    rcases le_total 0 x with h | h
    · rw [max_eq_left h, max_eq_right (by linarith), sub_zero]
    · rw [max_eq_right h, max_eq_left (by linarith)]; ring
  have e1 (x : ℝ) : x ^ 2 = max x 0 ^ 2 + max (-x) 0 ^ 2 := by
    rcases le_total 0 x with h | h
    · rw [max_eq_left h, max_eq_right (by linarith)]; ring
    · rw [max_eq_right h, max_eq_left (by linarith)]; ring
  have e2 (n) : F N g n = F N (fun q => max (g q) 0) n - F N (fun q => max (-g q) 0) n := by
    rw [F, F, F, ← Finset.sum_sub_distrib]
    refine Finset.sum_congr rfl fun q _ => ?_
    split_ifs
    · exact e0 _
    · rw [sub_zero]
  have e3 : ∑ q ∈ PP N, g q * a q = ∑ q ∈ PP N, max (g q) 0 * a q - ∑ q ∈ PP N, max (-g q) 0 * a q := by
    rw [← Finset.sum_sub_distrib]
    exact Finset.sum_congr rfl fun q _ => by rw [← sub_mul, ← e0]
  have e4 : ∑ q ∈ PP N, g q ^ 2 / q = ∑ q ∈ PP N, max (g q) 0 ^ 2 / q + ∑ q ∈ PP N, max (-g q) 0 ^ 2 / q := by
    rw [← Finset.sum_add_distrib]
    exact Finset.sum_congr rfl fun q _ => by rw [← add_div, ← e1]
  have h3 : ∑ n ∈ Ioc 0 N, (F N g n - ∑ q ∈ PP N, g q * a q) ^ 2 ≤
      2 * ∑ n ∈ Ioc 0 N, (F N (fun q => max (g q) 0) n - ∑ q ∈ PP N, max (g q) 0 * a q) ^ 2 +
      2 * ∑ n ∈ Ioc 0 N, (F N (fun q => max (-g q) 0) n - ∑ q ∈ PP N, max (-g q) 0 * a q) ^ 2 := by
    rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
    refine Finset.sum_le_sum fun n _ => ?_
    rw [e2, e3]
    nlinarith [sq_nonneg ((F N (fun q => max (g q) 0) n - ∑ q ∈ PP N, max (g q) 0 * a q) +
      (F N (fun q => max (-g q) 0) n - ∑ q ∈ PP N, max (-g q) 0 * a q))]
  rw [e4]
  refine h3.trans ((add_le_add (mul_le_mul_of_nonneg_left h1 two_pos.le)
    (mul_le_mul_of_nonneg_left h2 two_pos.le)).trans_eq ?_)
  ring

/-- An additive function: `f (m n) = f m + f n` for coprime `m` and `n`. -/
def IsAdditive (f : ℕ → ℂ) : Prop := ∀ m n : ℕ, m.Coprime n → f (m * n) = f m + f n

theorem IsAdditive.eq_sum {f : ℕ → ℂ} (hf : IsAdditive f) {N n : ℕ} (hn : n ∈ Ioc 0 N) :
    f n = ∑ q ∈ PP N, if Ex q n then f q else 0 := by
  rw [mem_Ioc] at hn
  have hn0 : n ≠ 0 := by omega
  have h1 : f 1 = 0 := by simpa using hf 1 1 (Nat.coprime_one_left 1)
  have h2 : f n = ∑ p ∈ n.primeFactors, f (p ^ n.factorization p) := by
    have := Nat.multiplicative_factorization (β := Multiplicative ℂ) (fun n => Multiplicative.ofAdd (f n))
      (fun x y h => by rw [hf x y h]; rfl) (by rw [h1]; rfl) hn0
    have h3 := congrArg Multiplicative.toAdd this
    rw [Finsupp.prod, toAdd_prod] at h3
    exact h3
  rw [h2, ← Finset.sum_filter]
  refine Finset.sum_bij (fun p _ => p ^ n.factorization p) (fun p hp => ?_) (fun p hp q hq h => ?_) (fun q hq => ?_)
    fun p _ => rfl
  · have hp' := Nat.prime_of_mem_primeFactors hp
    have hk : n.factorization p ≠ 0 := Finsupp.mem_support_iff.1 (by rwa [Nat.support_factorization])
    refine mem_filter.2 ⟨mem_PP.2 ⟨(Nat.ordProj_le p hn0).trans hn.2, hp'.isPrimePow.pow hk⟩, ?_⟩
    exact (ex_iff hp' hk hn0).2 rfl
  · have hp' := Nat.prime_of_mem_primeFactors hp
    have hq' := Nat.prime_of_mem_primeFactors hq
    have hk : n.factorization p ≠ 0 := Finsupp.mem_support_iff.1 (by rwa [Nat.support_factorization])
    have hk' : n.factorization q ≠ 0 := Finsupp.mem_support_iff.1 (by rwa [Nat.support_factorization])
    have := congrArg Nat.minFac h
    rwa [hp'.pow_minFac hk, hq'.pow_minFac hk'] at this
  · obtain ⟨hq1, hq2⟩ := mem_filter.1 hq
    obtain ⟨p, k, hp, hk, rfl⟩ := (isPrimePow_nat_iff _).1 (mem_PP.1 hq1).2
    have h3 := (ex_iff hp hk.ne' hn0).1 hq2
    refine ⟨p, Nat.mem_primeFactors.2 ⟨hp, (dvd_pow_self p hk.ne').trans hq2.1, hn0⟩, by rw [h3]⟩

/-- The expected value `A(x) = ∑_{p ^ ν ≤ x} f(p ^ ν) p ^ (-ν) (1 - 1 / p)`. -/
noncomputable def A (f : ℕ → ℂ) (x : ℝ) : ℂ :=
  ∑ q ∈ (Ioc 0 ⌊x⌋₊).filter IsPrimePow, f q / q * (1 - 1 / q.minFac)

/-- The square `B(x)² = ∑_{p ^ ν ≤ x} |f(p ^ ν)|² p ^ (-ν)`. -/
noncomputable def Bsq (f : ℕ → ℂ) (x : ℝ) : ℝ := ∑ q ∈ (Ioc 0 ⌊x⌋₊).filter IsPrimePow, ‖f q‖ ^ 2 / q

/-- Q7856599, **Turán–Kubilius theorem**: there is a function `ε(x)` that tends to `0` as `x → ∞` such that for every
complex-valued additive arithmetic function `f` and every `x ≥ 1`
`(1 / x) ∑_{n ≤ x} |f(n) - A(x)|² ≤ (2 + ε(x)) B(x)²`, where the sums
`A(x) = ∑ f(p ^ ν) p ^ (-ν) (1 - 1 / p)` and `B(x)² = ∑ |f(p ^ ν)|² p ^ (-ν)` extend over the prime powers
`p ^ ν ≤ x` (for a prime power `q` the prime `p` is `q.minFac`). -/
theorem turan_kubilius : ∃ ε : ℝ → ℝ, Tendsto ε atTop (𝓝 0) ∧ ∀ f : ℕ → ℂ, IsAdditive f → ∀ x : ℝ, 1 ≤ x →
    1 / x * ∑ n ∈ Ioc 0 ⌊x⌋₊, ‖f n - A f x‖ ^ 2 ≤ (2 + ε x) * Bsq f x := by
  refine ⟨fun x => 2 * δ ⌊x⌋₊, ?_, fun f hf x hx => ?_⟩
  · have := (δ_tendsto.comp (tendsto_nat_floor_atTop (α := ℝ))).const_mul 2
    rwa [mul_zero] at this
  set N := ⌊x⌋₊ with hN
  have hN1 : 1 ≤ N := Nat.one_le_floor_iff _ |>.2 hx
  have hNx : (N : ℝ) ≤ x := Nat.floor_le (by linarith)
  have hx0 : 0 < x := by linarith
  have hre (q : ℕ) : f q / q * (1 - 1 / q.minFac) = f q * (a q : ℂ) := by rw [a]; push_cast; ring
  have hA : A f x = ∑ q ∈ PP N, f q * (a q : ℂ) := Finset.sum_congr rfl fun q _ => hre q
  have h1 := real_case hN1 fun q => (f q).re
  have h2 := real_case hN1 fun q => (f q).im
  have h3 : ∑ n ∈ Ioc 0 N, ‖f n - A f x‖ ^ 2 =
      ∑ n ∈ Ioc 0 N, (F N (fun q => (f q).re) n - ∑ q ∈ PP N, (f q).re * a q) ^ 2 +
      ∑ n ∈ Ioc 0 N, (F N (fun q => (f q).im) n - ∑ q ∈ PP N, (f q).im * a q) ^ 2 := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun n hn => ?_
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply, hA, hf.eq_sum hn, Complex.sub_re, Complex.sub_im,
      Complex.re_sum, Complex.im_sum, Complex.re_sum, Complex.im_sum]
    simp only [F, Complex.re_mul_ofReal, Complex.im_mul_ofReal, apply_ite Complex.re, apply_ite Complex.im,
      Complex.zero_re, Complex.zero_im]
    ring
  have h4 : Bsq f x = ∑ q ∈ PP N, (f q).re ^ 2 / q + ∑ q ∈ PP N, (f q).im ^ 2 / q := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun q _ => ?_
    rw [← Complex.normSq_eq_norm_sq, Complex.normSq_apply]; ring
  have hB : 0 ≤ Bsq f x := Finset.sum_nonneg fun q _ => by positivity
  have h5 : ∑ n ∈ Ioc 0 N, ‖f n - A f x‖ ^ 2 ≤ N * ((2 + 2 * δ N) * Bsq f x) := by
    rw [h3, h4]
    exact (add_le_add h1 h2).trans_eq (by ring)
  have h6 : 0 ≤ (2 + 2 * δ N) * Bsq f x := mul_nonneg (by have := δ_nonneg N; linarith) hB
  rw [one_div, inv_mul_le_iff₀ hx0]
  exact h5.trans (mul_le_mul_of_nonneg_right hNx h6)

end Thousand.Number3TuranKubilius
