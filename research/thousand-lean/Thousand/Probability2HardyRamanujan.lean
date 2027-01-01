import Mathlib.NumberTheory.LSeries.PrimesInAP
import Mathlib.NumberTheory.Chebyshev
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.NumberTheory.ArithmeticFunction.Misc
import Mathlib.Analysis.SpecialFunctions.Log.Sum
import Mathlib.Analysis.SpecialFunctions.Stirling

/-!
# The Hardy–Ramanujan theorem

Almost all numbers `n` have about `log log n` prime factors. The proof is Turán's: the mean of
`(ω(n) - ∑_{p ≤ N} 1/p)²` over `n ≤ N` is at most `3 ∑_{p ≤ N} 1/p`, and by Mertens's theorem the sum
`∑_{p ≤ N} 1/p` differs from `log log N` by a bounded quantity.
-/

set_option autoImplicit false

open Filter Topology Finset Real
open ArithmeticFunction (vonMangoldt)

namespace Thousand.HardyRamanujan

/-! ### Mertens's theorems -/

/-- `∑_{k ≤ n} Λ(k)/k = log n + O(1)`. -/
theorem sum_vonMangoldt_div (n : ℕ) (hn : 1 ≤ n) :
    |∑ k ∈ Ioc 0 n, vonMangoldt k / k - log n| ≤ log 4 + 5 := by
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
  set S := ∑ k ∈ Ioc 0 n, vonMangoldt k / k
  have h1 : ∑ k ∈ Ioc 0 n, vonMangoldt k * ((n / k : ℕ) : ℝ) = log n.factorial := by
    rw [← ArithmeticFunction.sum_Ioc_mul_zeta_eq_sum, ArithmeticFunction.vonMangoldt_mul_zeta, ← sum_log_eq_log_factorial]
    rfl
  have h2 : log n.factorial ≤ n * S := by
    rw [← h1, Finset.mul_sum]
    refine Finset.sum_le_sum fun k hk => ?_
    have := mul_le_mul_of_nonneg_left (Nat.cast_div_le (m := n) (n := k) (α := ℝ))
      (ArithmeticFunction.vonMangoldt_nonneg (n := k))
    refine this.trans_eq (by ring)
  have h3 : n * S - (log 4 + 4) * n ≤ log n.factorial := by
    have h4 := Chebyshev.psi_le_const_mul_self (x := n) hn0.le
    rw [Chebyshev.psi, Nat.floor_natCast] at h4
    have h5 : n * S - ∑ k ∈ Ioc 0 n, vonMangoldt k ≤ log n.factorial := by
      rw [← h1, Finset.mul_sum, ← Finset.sum_sub_distrib]
      refine Finset.sum_le_sum fun k hk => ?_
      have hk0 : 0 < k := (mem_Ioc.1 hk).1
      have h6 : (n : ℝ) / k - 1 ≤ ((n / k : ℕ) : ℝ) := by
        have := Nat.lt_floor_add_one ((n : ℝ) / k)
        rw [Nat.floor_div_eq_div] at this
        linarith
      have := mul_le_mul_of_nonneg_left h6 (ArithmeticFunction.vonMangoldt_nonneg (n := k))
      refine le_trans (le_of_eq (by ring)) this
    linarith
  have h7 : log n.factorial ≤ n * log n := by
    have : (n.factorial : ℝ) ≤ (n : ℝ) ^ n := by exact_mod_cast Nat.factorial_le_pow n
    have := log_le_log (by exact_mod_cast n.factorial_pos) this
    rwa [log_pow] at this
  have h8 : n * log n - n ≤ log n.factorial := by
    have := Stirling.le_log_factorial_stirling (n := n) (by omega)
    have h9 : 0 ≤ log n := log_nonneg (by exact_mod_cast hn)
    have h10 : 0 ≤ log (2 * π) := log_nonneg (by linarith [pi_gt_three])
    linarith
  have h11 : n * (log n - 1) ≤ n * S := by linarith
  have h12 : n * S ≤ n * (log n + (log 4 + 4)) := by linarith
  have h13 := le_of_mul_le_mul_left h11 hn0
  have h14 := le_of_mul_le_mul_left h12 hn0
  have h15 : 0 ≤ log 4 := log_nonneg (by norm_num)
  rw [abs_le]; constructor <;> linarith

/-- The sum of `Λ(k)/k` over the prime powers which are not primes converges. -/
theorem summable_nonprime : Summable fun n : ℕ => (if n.Prime then 0 else vonMangoldt n) / n := by
  have h := ArithmeticFunction.vonMangoldt.summable_residueClass_non_primes_div (q := 1) 0
  refine h.congr fun n => ?_
  have : ArithmeticFunction.vonMangoldt.residueClass (0 : ZMod 1) n = vonMangoldt n :=
    Set.indicator_of_mem (Subsingleton.elim _ _) _
  rw [this]

/-- **Mertens's first theorem**. -/
theorem mertens_first : ∃ C : ℝ, 0 ≤ C ∧ ∀ n : ℕ, 1 ≤ n →
    |∑ k ∈ Ioc 0 n, (if k.Prime then log k / k else 0) - log n| ≤ C := by
  set B := ∑' n : ℕ, (if n.Prime then 0 else vonMangoldt n) / n
  have h0 (n : ℕ) : 0 ≤ (if n.Prime then 0 else vonMangoldt n) / n := by
    split_ifs
    · simp
    · exact div_nonneg ArithmeticFunction.vonMangoldt_nonneg n.cast_nonneg
  have hB : 0 ≤ B := tsum_nonneg h0
  have h4 : 0 ≤ log 4 := log_nonneg (by norm_num)
  refine ⟨log 4 + 5 + B, by positivity, fun n hn => ?_⟩
  have h1 := sum_vonMangoldt_div n hn
  have h2 : ∑ k ∈ Ioc 0 n, vonMangoldt k / k = ∑ k ∈ Ioc 0 n, (if k.Prime then log k / k else 0) +
      ∑ k ∈ Ioc 0 n, (if k.Prime then 0 else vonMangoldt k) / k := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun k _ => ?_
    split_ifs with h
    · rw [ArithmeticFunction.vonMangoldt_apply_prime h]; simp
    · simp
  have h3 := summable_nonprime.sum_le_tsum (Ioc 0 n) fun i _ => h0 i
  have h5 := Finset.sum_nonneg fun i (_ : i ∈ Ioc 0 n) => h0 i
  rw [h2, abs_le] at h1
  rw [abs_le]
  constructor <;> linarith [h1.1, h1.2]

/-- The sum of the reciprocals of the primes up to `n`. -/
noncomputable def primeSum (n : ℕ) : ℝ := ∑ k ∈ Ioc 0 n, if k.Prime then 1 / (k : ℝ) else 0

/-- **Mertens's second theorem**, without the value of the constant. -/
theorem mertens_second : ∃ C : ℝ, 0 ≤ C ∧ ∀ n : ℕ, 2 ≤ n → |primeSum n - log (log n)| ≤ C := by
  obtain ⟨C, hC0, hC⟩ := mertens_first
  set A : ℕ → ℝ := fun n => ∑ k ∈ Ioc 0 n, (if k.Prime then log k / k else 0) with hA
  set E : ℕ → ℝ := fun n => A n - log n with hE
  set C₀ := |primeSum 2 - log (log (2 : ℕ)) - E 2 / log (2 : ℕ)|
  have hlog (n : ℕ) (hn : 2 ≤ n) : 0 < log n := log_pos (by exact_mod_cast hn)
  have key (n : ℕ) (hn : 2 ≤ n) : |primeSum n - log (log n) - E n / log n| ≤
      C₀ + (C + 1) * (1 / log (2 : ℕ) - 1 / log n) := by
    induction n, hn using Nat.le_induction with
    | base => simp [C₀]
    | succ n hn ih =>
      set L := log n with hLdef
      set L' := log ((n + 1 : ℕ) : ℝ) with hL'def
      have hL : 0 < L := hlog n hn
      have hn0 : (0 : ℝ) < n := by exact_mod_cast (by omega : 0 < n)
      have hLL : L < L' := log_lt_log hn0 (by push_cast; linarith)
      have hL' : 0 < L' := hL.trans hLL
      have hδ : L' - L ≤ 1 := by
        rw [hLdef, hL'def, ← log_div (by positivity) hn0.ne']
        have h1 := log_le_sub_one_of_pos (show (0 : ℝ) < ((n + 1 : ℕ) : ℝ) / n by positivity)
        have h2 : ((n + 1 : ℕ) : ℝ) / n - 1 ≤ 1 := by
          push_cast
          rw [add_div, div_self hn0.ne', add_sub_cancel_left, div_le_one hn0]
          exact_mod_cast (by omega : 1 ≤ n)
        linarith
      have hps : primeSum (n + 1) = primeSum n + (A (n + 1) - A n) / L' := by
        simp only [primeSum, hA]
        rw [Finset.sum_Ioc_succ_top (Nat.zero_le n), Finset.sum_Ioc_succ_top (Nat.zero_le n), add_sub_cancel_left]
        congr 1
        rw [← hL'def]
        split_ifs
        · field_simp
        · simp
      have hll1 : log L' - log L ≤ (L' - L) / L := by
        rw [← log_div hL'.ne' hL.ne', sub_div, div_self hL.ne']
        exact log_le_sub_one_of_pos (by positivity)
      have hll2 : (L' - L) / L' ≤ log L' - log L := by
        have := log_le_sub_one_of_pos (show 0 < L / L' by positivity)
        rw [log_div hL.ne' hL'.ne'] at this
        rw [sub_div, div_self hL'.ne']; linarith
      have hinv : 0 ≤ 1 / L - 1 / L' := sub_nonneg.2 (one_div_le_one_div_of_le hL hLL.le)
      have hbr : -(1 / L - 1 / L') ≤ (L' - L) / L' - (log L' - log L) := by
        have h1 : (L' - L) / L - (L' - L) / L' = (L' - L) * (1 / L - 1 / L') := by ring
        have h2 := mul_le_of_le_one_left hinv hδ
        linarith
      have hEn : |E n| ≤ C := hC n (by omega)
      have heq : primeSum (n + 1) - log L' - E (n + 1) / L' = (primeSum n - log L - E n / L) +
          (((L' - L) / L' - (log L' - log L)) + E n * (1 / L - 1 / L')) := by
        rw [hps]
        have h1 : A (n + 1) = E (n + 1) + L' := by simp [hE, hL'def]
        have h2 : A n = E n + L := by simp [hE, hLdef]
        rw [h1, h2]; ring
      rw [heq]
      refine (abs_add_le _ _).trans ?_
      have h3 : |((L' - L) / L' - (log L' - log L)) + E n * (1 / L - 1 / L')| ≤ (C + 1) * (1 / L - 1 / L') := by
        refine (abs_add_le _ _).trans ?_
        rw [abs_mul, abs_of_nonneg hinv, add_mul, one_mul, add_comm]
        refine add_le_add (mul_le_mul_of_nonneg_right hEn hinv) ?_
        rw [abs_le]; constructor <;> linarith
      refine (add_le_add ih h3).trans_eq (by ring)
  have hl2 : 0 < log (2 : ℕ) := hlog 2 le_rfl
  refine ⟨C₀ + (C + 1) * (1 / log (2 : ℕ)) + C / log (2 : ℕ), by positivity, fun n hn => ?_⟩
  have hL := hlog n hn
  have h1 := key n hn
  have h2 : |E n / log n| ≤ C / log (2 : ℕ) := by
    rw [abs_div, abs_of_pos hL]
    exact div_le_div₀ hC0 (hC n (by omega)) hl2 (log_le_log (by norm_num) (by exact_mod_cast hn))
  have h3 : 0 ≤ (C + 1) * (1 / log n) := by positivity
  have h4 := abs_sub_abs_le_abs_sub (primeSum n - log (log n)) (E n / log n)
  rw [mul_sub] at h1
  linarith

/-! ### Turán's inequality -/

/-- The number of the distinct prime factors, as a sum. -/
theorem omega_eq {n N : ℕ} (hn : n ∈ Ioc 0 N) :
    ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) = ∑ p ∈ (Ioc 0 N).filter Nat.Prime, if p ∣ n then (1 : ℝ) else 0 := by
  rw [ArithmeticFunction.cardDistinctFactors_eq_card_primeFactors, Finset.sum_boole, Finset.filter_filter]
  congr 2
  ext p
  rw [mem_Ioc] at hn
  simp only [Nat.mem_primeFactors, mem_filter, mem_Ioc]
  constructor
  · rintro ⟨h1, h2, h3⟩
    exact ⟨⟨h1.pos, (Nat.le_of_dvd hn.1 h2).trans hn.2⟩, h1, h2⟩
  · rintro ⟨-, h1, h2⟩
    exact ⟨h1, h2, by omega⟩

theorem primeSum_eq (N : ℕ) : primeSum N = ∑ p ∈ (Ioc 0 N).filter Nat.Prime, 1 / (p : ℝ) := by
  rw [primeSum, Finset.sum_filter]

theorem turan (N : ℕ) : ∑ n ∈ Ioc 0 N, (((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) - primeSum N) ^ 2 ≤
    3 * N * primeSum N := by
  set P := (Ioc 0 N).filter Nat.Prime with hP
  set M := primeSum N with hM
  have hMP : M = ∑ p ∈ P, 1 / (p : ℝ) := primeSum_eq N
  have hM0 : 0 ≤ M := by rw [hMP]; positivity
  have hprime (p : ℕ) (hp : p ∈ P) : p.Prime := (mem_filter.1 hp).2
  have hcount (d : ℕ) : ∑ n ∈ Ioc 0 N, (if d ∣ n then (1 : ℝ) else 0) = ((N / d : ℕ) : ℝ) := by
    rw [Finset.sum_boole, Nat.Ioc_filter_dvd_card_eq_div]
  have h1 : N * M - N ≤ ∑ n ∈ Ioc 0 N, ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) := by
    rw [Finset.sum_congr rfl fun n hn => omega_eq hn, Finset.sum_comm]
    simp_rw [hcount]
    have h2 : ∑ p ∈ P, ((N : ℝ) / p - 1) ≤ ∑ p ∈ P, ((N / p : ℕ) : ℝ) := by
      refine Finset.sum_le_sum fun p _ => ?_
      have := Nat.lt_floor_add_one ((N : ℝ) / p)
      rw [Nat.floor_div_eq_div] at this
      linarith
    have h3 : (P.card : ℝ) ≤ N := by
      have := Finset.card_filter_le (Ioc 0 N) Nat.Prime
      rw [Nat.card_Ioc] at this
      exact_mod_cast this
    rw [Finset.sum_sub_distrib, Finset.sum_const, nsmul_eq_mul, mul_one] at h2
    have h4 : ∑ p ∈ P, (N : ℝ) / p = N * M := by
      rw [hMP, Finset.mul_sum]; exact Finset.sum_congr rfl fun p _ => by ring
    linarith
  have h5 : ∑ n ∈ Ioc 0 N, ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) ^ 2 ≤ N * M ^ 2 + N * M := by
    have h6 : ∀ n ∈ Ioc 0 N, ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) ^ 2 =
        ∑ p ∈ P, ∑ q ∈ P, if p ∣ n ∧ q ∣ n then (1 : ℝ) else 0 := fun n hn => by
      rw [omega_eq hn, sq, Finset.sum_mul_sum]
      refine Finset.sum_congr rfl fun p _ => Finset.sum_congr rfl fun q _ => ?_
      by_cases h1 : p ∣ n <;> by_cases h2 : q ∣ n <;> simp [h1, h2]
    rw [Finset.sum_congr rfl h6, Finset.sum_comm]
    have h7 : ∀ p ∈ P, ∑ n ∈ Ioc 0 N, ∑ q ∈ P, (if p ∣ n ∧ q ∣ n then (1 : ℝ) else 0) ≤
        N * (1 / p * M) + N * (1 / p) := by
      intro p hp
      rw [Finset.sum_comm]
      have h8 : ∀ q ∈ P, ∑ n ∈ Ioc 0 N, (if p ∣ n ∧ q ∣ n then (1 : ℝ) else 0) ≤
          N * (1 / p * (1 / q)) + if p = q then N * (1 / (p : ℝ)) else 0 := by
        intro q hq
        split_ifs with h
        · subst h
          simp only [and_self]
          rw [hcount]
          have := Nat.cast_div_le (m := N) (n := p) (α := ℝ)
          have h9 : 0 ≤ (N : ℝ) * (1 / p * (1 / p)) := by positivity
          have h10 : (N : ℝ) * (1 / p) = N / p := by ring
          rw [h10]; linarith
        · have hcop := (Nat.coprime_primes (hprime p hp) (hprime q hq)).2 h
          have h9 (n : ℕ) : (p ∣ n ∧ q ∣ n) ↔ p * q ∣ n :=
            ⟨fun h => hcop.mul_dvd_of_dvd_of_dvd h.1 h.2, fun h => ⟨dvd_of_mul_right_dvd h, dvd_of_mul_left_dvd h⟩⟩
          simp_rw [h9]
          rw [hcount, add_zero]
          refine (Nat.cast_div_le (m := N) (n := p * q) (α := ℝ)).trans_eq ?_
          push_cast
          rw [div_mul_div_comm, one_mul, mul_one_div]
      refine (Finset.sum_le_sum h8).trans_eq ?_
      rw [Finset.sum_add_distrib, Finset.sum_ite_eq, if_pos hp, hMP, Finset.mul_sum, Finset.mul_sum]
    refine (Finset.sum_le_sum h7).trans_eq ?_
    rw [Finset.sum_add_distrib, ← Finset.mul_sum, ← Finset.mul_sum, ← Finset.sum_mul, ← hMP]
    ring
  have h10 : ∑ n ∈ Ioc 0 N, (((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) - M) ^ 2 =
      ∑ n ∈ Ioc 0 N, ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) ^ 2 -
        2 * M * ∑ n ∈ Ioc 0 N, ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) + N * M ^ 2 := by
    simp_rw [sub_sq]
    rw [Finset.sum_add_distrib, Finset.sum_sub_distrib, Finset.sum_const, Nat.card_Ioc, nsmul_eq_mul, Finset.mul_sum]
    congr 2
    · exact Finset.sum_congr rfl fun n _ => by ring
  rw [h10]
  nlinarith [mul_le_mul_of_nonneg_left h1 hM0]

/-! ### Prime factors with multiplicity -/

theorem omega_le_Omega (n : ℕ) : ArithmeticFunction.cardDistinctFactors n ≤ ArithmeticFunction.cardFactors n := by
  rcases eq_or_ne n 0 with rfl | hn
  · simp
  have h1 : ArithmeticFunction.cardFactors n = ∑ p ∈ n.primeFactors, n.factorization p := by
    rw [ArithmeticFunction.cardFactors_eq_sum_factorization]; rfl
  rw [h1, ArithmeticFunction.cardDistinctFactors_eq_card_primeFactors, Finset.card_eq_sum_ones]
  refine Finset.sum_le_sum fun p hp => ?_
  have h3 := Nat.mem_primeFactors.1 hp
  exact h3.1.factorization_pos_of_dvd hn h3.2.1

theorem Omega_sub_omega_le {n : ℕ} (hn : n ≠ 0) :
    ArithmeticFunction.cardFactors n ≤ ArithmeticFunction.cardDistinctFactors n +
      (n.divisors.filter fun d => IsPrimePow d ∧ ¬ d.Prime).card := by
  have h1 : ArithmeticFunction.cardFactors n = ∑ p ∈ n.primeFactors, n.factorization p := by
    rw [ArithmeticFunction.cardFactors_eq_sum_factorization]; rfl
  have h2 : ∑ p ∈ n.primeFactors, n.factorization p =
      ∑ p ∈ n.primeFactors, 1 + ∑ p ∈ n.primeFactors, (Icc 2 (n.factorization p)).card := by
    rw [← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun p hp => ?_
    have h3 := Nat.mem_primeFactors.1 hp
    have := h3.1.factorization_pos_of_dvd hn h3.2.1
    rw [Nat.card_Icc]; omega
  rw [h1, h2, ArithmeticFunction.cardDistinctFactors_eq_card_primeFactors, Finset.card_eq_sum_ones]
  refine Nat.add_le_add_left ?_ _
  rw [← Finset.card_sigma]
  refine Finset.card_le_card_of_injOn (fun x => x.1 ^ x.2) ?_ ?_
  · rintro ⟨p, j⟩ hx
    simp only [mem_coe, mem_sigma, mem_Icc, Nat.mem_primeFactors] at hx
    obtain ⟨⟨hp, -, -⟩, hj, hj'⟩ := hx
    simp only [coe_filter, Nat.mem_divisors, Set.mem_ofPred_eq]
    exact ⟨⟨(hp.pow_dvd_iff_le_factorization hn).2 hj', hn⟩, hp.isPrimePow.pow (by omega),
      Nat.Prime.not_prime_pow hj⟩
  · rintro ⟨p, j⟩ hx ⟨q, k⟩ hy h
    simp only [mem_coe, mem_sigma, mem_Icc, Nat.mem_primeFactors] at hx hy
    obtain ⟨⟨hp, -, -⟩, hj, -⟩ := hx
    obtain ⟨⟨hq, -, -⟩, hk, -⟩ := hy
    simp only at h
    have hpq : p = q := by
      have : p ∣ q ^ k := h ▸ dvd_pow_self p (by omega)
      exact (Nat.prime_dvd_prime_iff_eq hp hq).1 (hp.dvd_of_dvd_pow this)
    subst hpq
    rw [Nat.pow_right_injective hp.two_le h]

theorem exists_Omega_bound : ∃ D : ℝ, 0 ≤ D ∧ ∀ N : ℕ,
    ∑ n ∈ Ioc 0 N, (((ArithmeticFunction.cardFactors n : ℕ) : ℝ) - (ArithmeticFunction.cardDistinctFactors n : ℕ)) ≤
      D * N := by
  have hl2 : 0 < log 2 := log_pos one_lt_two
  have h0 (n : ℕ) : 0 ≤ (if n.Prime then 0 else vonMangoldt n) / n := by
    split_ifs
    · simp
    · exact div_nonneg ArithmeticFunction.vonMangoldt_nonneg n.cast_nonneg
  refine ⟨(∑' n : ℕ, (if n.Prime then 0 else vonMangoldt n) / n) / log 2, div_nonneg (tsum_nonneg h0) hl2.le,
    fun N => ?_⟩
  set Q := (Ioc 0 N).filter fun d => IsPrimePow d ∧ ¬ d.Prime
  calc _ ≤ ∑ n ∈ Ioc 0 N, ∑ d ∈ Q, (if d ∣ n then (1 : ℝ) else 0) := by
        refine Finset.sum_le_sum fun n hn => ?_
        have hn' := mem_Ioc.1 hn
        have h1 := Omega_sub_omega_le (n := n) (by omega)
        have h2 : n.divisors.filter (fun d => IsPrimePow d ∧ ¬ d.Prime) = Q.filter (· ∣ n) := by
          ext d
          simp only [Q, mem_filter, Nat.mem_divisors, mem_Ioc]
          constructor
          · rintro ⟨⟨h1, h2⟩, h3⟩
            exact ⟨⟨⟨Nat.pos_of_dvd_of_pos h1 hn'.1, (Nat.le_of_dvd hn'.1 h1).trans hn'.2⟩, h3⟩, h1⟩
          · rintro ⟨⟨-, h3⟩, h1⟩
            exact ⟨⟨h1, by omega⟩, h3⟩
        rw [h2] at h1
        rw [Finset.sum_boole, sub_le_iff_le_add']
        exact_mod_cast h1
    _ = ∑ d ∈ Q, ((N / d : ℕ) : ℝ) := by
        rw [Finset.sum_comm]
        exact Finset.sum_congr rfl fun d _ => by rw [Finset.sum_boole, Nat.Ioc_filter_dvd_card_eq_div]
    _ ≤ ∑ d ∈ Q, (if d.Prime then 0 else vonMangoldt d) / d * (N / log 2) := by
        refine Finset.sum_le_sum fun d hd => ?_
        obtain ⟨hd1, hd2, hd3⟩ := mem_filter.1 hd
        have hd0 : (0 : ℝ) < d := by exact_mod_cast (mem_Ioc.1 hd1).1
        rw [if_neg hd3, ArithmeticFunction.vonMangoldt_apply, if_pos hd2]
        have h1 : log 2 ≤ log (d.minFac : ℝ) :=
          log_le_log two_pos (by exact_mod_cast (Nat.minFac_prime hd2.ne_one).two_le)
        refine (Nat.cast_div_le (m := N) (n := d) (α := ℝ)).trans ?_
        rw [div_mul_div_comm, div_le_div_iff₀ hd0 (by positivity)]
        have := mul_le_mul_of_nonneg_left h1 (by positivity : (0 : ℝ) ≤ N * d)
        linarith
    _ ≤ (∑' n : ℕ, (if n.Prime then 0 else vonMangoldt n) / n) * (N / log 2) := by
        rw [← Finset.sum_mul]
        exact mul_le_mul_of_nonneg_right (summable_nonprime.sum_le_tsum Q fun i _ => h0 i) (by positivity)
    _ = _ := by ring

/-! ### The theorem -/

/-- The bound for functions which are in the mean close to `ω`. -/
theorem density_zero {f : ℕ → ℝ} {D : ℝ} (hD : 0 ≤ D)
    (hf : ∀ n, ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) ≤ f n)
    (hf2 : ∀ N : ℕ, ∑ n ∈ Ioc 0 N, (f n - (ArithmeticFunction.cardDistinctFactors n : ℕ)) ≤ D * N)
    {ψ : ℕ → ℝ} (hψ : Tendsto ψ atTop atTop) :
    Tendsto (fun N : ℕ => (((Ioc 0 N).filter fun n : ℕ =>
      ψ n * √(log (log n)) ≤ |f n - log (log n)|).card : ℝ) / N) atTop (𝓝 0) := by
  obtain ⟨C, hC0, hC⟩ := mertens_second
  have hX : Tendsto (fun N : ℕ => log (log N)) atTop atTop :=
    tendsto_log_atTop.comp (tendsto_log_atTop.comp tendsto_natCast_atTop_atTop)
  have key (K : ℝ) (hK : 0 < K) : ∃ m₀ : ℕ, ∀ᶠ N : ℕ in atTop,
      (((Ioc 0 N).filter fun n : ℕ => ψ n * √(log (log n)) ≤ |f n - log (log n)|).card : ℝ) ≤
        (m₀ + Nat.sqrt N) + 384 * N / K ^ 2 + 8 * D * N / (K * √(log (log N))) := by
    obtain ⟨m₀, hm₀⟩ := eventually_atTop.1 (hψ.eventually_ge_atTop K)
    refine ⟨max m₀ 3, ?_⟩
    filter_upwards [hX.eventually_ge_atTop (max (max 1 C) (max (4 * log 2) ((8 * (log 2 + C) / K) ^ 2))),
      eventually_ge_atTop 2] with N hN hN2
    set X := log (log N)
    have hl2 : 0 < log 2 := log_pos one_lt_two
    have hX1 : 1 ≤ X := ((le_max_left _ _).trans (le_max_left _ _)).trans hN
    have hXC : C ≤ X := ((le_max_right _ _).trans (le_max_left _ _)).trans hN
    have hX2 : 4 * log 2 ≤ X := ((le_max_left _ _).trans (le_max_right _ _)).trans hN
    have hX3 : (8 * (log 2 + C) / K) ^ 2 ≤ X := ((le_max_right _ _).trans (le_max_right _ _)).trans hN
    have hX0 : 0 < X := by linarith
    have hsX : 0 < √X := sqrt_pos.2 hX0
    have hM := abs_le.1 (hC N hN2)
    set t := K / 8 * √X with ht
    have ht0 : 0 < t := by positivity
    have hlC : log 2 + C ≤ t := by
      have := le_sqrt_of_sq_le hX3
      rw [div_le_iff₀ hK] at this
      rw [ht]; linarith
    set B₁ := (Ioc 0 N).filter fun n : ℕ => t ≤ |((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) - primeSum N|
    set B₂ := (Ioc 0 N).filter fun n : ℕ => t ≤ f n - (ArithmeticFunction.cardDistinctFactors n : ℕ)
    have hsub : ((Ioc 0 N).filter fun n : ℕ => ψ n * √(log (log n)) ≤ |f n - log (log n)|) ⊆
        (Ioc 0 (max m₀ 3 + Nat.sqrt N) ∪ B₁) ∪ B₂ := by
      intro n hn
      obtain ⟨hn1, hn2⟩ := mem_filter.1 hn
      have hnN := mem_Ioc.1 hn1
      rw [mem_union, mem_union]
      by_cases h1 : n ≤ max m₀ 3 + Nat.sqrt N
      · exact Or.inl (Or.inl (mem_Ioc.2 ⟨hnN.1, h1⟩))
      by_contra hcon
      simp only [not_or, B₁, B₂, mem_filter, hn1, true_and, not_le] at hcon
      obtain ⟨⟨-, h2⟩, h3⟩ := hcon
      have hm := le_max_left m₀ 3
      have hm' := le_max_right m₀ 3
      have hψn : K ≤ ψ n := hm₀ n (by omega)
      have hnsq : N < n ^ 2 := by
        have := Nat.lt_succ_sqrt N
        calc N < (Nat.sqrt N).succ * (Nat.sqrt N).succ := this
          _ ≤ n * n := Nat.mul_le_mul (by omega) (by omega)
          _ = n ^ 2 := by ring
      have hn3 : (3 : ℝ) ≤ n := by exact_mod_cast (by omega : 3 ≤ n)
      have hln : 0 < log n := log_pos (by linarith)
      have hlN : 0 < log N := log_pos (by exact_mod_cast (by omega : 1 < N))
      have hu : log (log n) ≤ X := log_le_log hln (log_le_log (by linarith) (by exact_mod_cast hnN.2))
      have hlo : X - log 2 ≤ log (log n) := by
        rw [← log_div hlN.ne' two_ne_zero]
        refine log_le_log (by positivity) ?_
        have h4 : log N ≤ log ((n : ℝ) ^ 2) :=
          log_le_log (by exact_mod_cast (by omega : 0 < N)) (by exact_mod_cast hnsq.le)
        rw [log_pow] at h4
        push_cast at h4
        linarith
      have hsq : √X ≤ 2 * √(log (log n)) := by
        rw [show (2 : ℝ) = √4 by rw [show (4 : ℝ) = 2 ^ 2 by norm_num, sqrt_sq two_pos.le], ← sqrt_mul (by norm_num)]
        exact sqrt_le_sqrt (by linarith)
      have h5 : 4 * t ≤ |f n - log (log n)| := by
        refine le_trans ?_ hn2
        have := mul_le_mul_of_nonneg_right hψn (sqrt_nonneg (log (log n)))
        have h6 := mul_le_mul_of_nonneg_left hsq hK.le
        rw [ht]; linarith
      have h7 : |f n - log (log n)| < 2 * t + (log 2 + C) := by
        rw [abs_lt] at h2
        rw [abs_lt]
        have := hf n
        constructor <;> linarith [h2.1, h2.2, hM.1, hM.2]
      linarith
    have hB₁ : (B₁.card : ℝ) ≤ 384 * N / K ^ 2 := by
      have h1 : (B₁.card : ℝ) * t ^ 2 ≤ 3 * N * primeSum N := by
        refine le_trans ?_ (turan N)
        rw [← nsmul_eq_mul, ← Finset.sum_const]
        refine (Finset.sum_le_sum fun n hn => ?_).trans
          (Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) fun n _ _ => sq_nonneg _)
        rw [← sq_abs (((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) - primeSum N)]
        exact pow_le_pow_left₀ ht0.le (mem_filter.1 hn).2 2
      have h2 : 3 * N * primeSum N ≤ 3 * N * (2 * X) := by gcongr; linarith [hM.2]
      have h3 : t ^ 2 = K ^ 2 / 64 * X := by rw [ht, mul_pow, sq_sqrt hX0.le]; ring
      rw [h3] at h1
      rw [le_div_iff₀ (by positivity)]
      have h4 : (B₁.card * K ^ 2) * X ≤ (384 * N) * X := by linarith
      exact le_of_mul_le_mul_right h4 hX0
    have hB₂ : (B₂.card : ℝ) ≤ 8 * D * N / (K * √X) := by
      have h1 : (B₂.card : ℝ) * t ≤ D * N := by
        refine le_trans ?_ (hf2 N)
        rw [← nsmul_eq_mul, ← Finset.sum_const]
        exact (Finset.sum_le_sum fun n hn => (mem_filter.1 hn).2).trans
          (Finset.sum_le_sum_of_subset_of_nonneg (Finset.filter_subset _ _) fun n _ _ => sub_nonneg.2 (hf n))
      rw [le_div_iff₀ (by positivity)]
      rw [ht] at h1
      linarith
    have hcard := (Finset.card_le_card hsub).trans ((Finset.card_union_le _ _).trans
      (Nat.add_le_add_right (Finset.card_union_le _ _) _))
    rw [Nat.card_Ioc, Nat.sub_zero] at hcard
    have hcard' : (((Ioc 0 N).filter fun n : ℕ => ψ n * √(log (log n)) ≤ |f n - log (log n)|).card : ℝ) ≤
        ((max m₀ 3 : ℕ) : ℝ) + Nat.sqrt N + B₁.card + B₂.card := by exact_mod_cast hcard
    linarith
  rw [Metric.tendsto_atTop']
  have main (ε : ℝ) (hε : 0 < ε) : ∀ᶠ N : ℕ in atTop, (((Ioc 0 N).filter fun n : ℕ =>
      ψ n * √(log (log n)) ≤ |f n - log (log n)|).card : ℝ) / N < ε := by
    obtain ⟨K, hK, hKε⟩ : ∃ K : ℝ, 0 < K ∧ 384 / K ^ 2 < ε := by
      have h1 : Tendsto (fun K : ℝ => 384 / K ^ 2) atTop (𝓝 0) :=
        tendsto_const_nhds.div_atTop (tendsto_pow_atTop two_ne_zero)
      obtain ⟨K, h2, h3⟩ := ((eventually_gt_atTop 0).and (h1.eventually_lt_const hε)).exists
      exact ⟨K, h2, h3⟩
    obtain ⟨m₀, hm₀⟩ := key K hK
    have hlim : Tendsto (fun N : ℕ => (m₀ : ℝ) / N + 1 / √N + 384 / K ^ 2 + 8 * D / (K * √(log (log N)))) atTop
        (𝓝 (0 + 0 + 384 / K ^ 2 + 0)) := by
      have hN : Tendsto (fun N : ℕ => (N : ℝ)) atTop atTop := tendsto_natCast_atTop_atTop
      refine ((Tendsto.add ?_ ?_).add tendsto_const_nhds).add ?_
      · exact tendsto_const_nhds.div_atTop hN
      · exact tendsto_const_nhds.div_atTop (tendsto_sqrt_atTop.comp hN)
      · exact tendsto_const_nhds.div_atTop ((tendsto_sqrt_atTop.comp hX).const_mul_atTop hK)
    rw [zero_add, zero_add, add_zero] at hlim
    filter_upwards [hm₀, hlim.eventually_lt_const hKε, eventually_ge_atTop 1] with N h1 h2 h3
    have hN0 : (0 : ℝ) < N := by exact_mod_cast h3
    refine lt_of_le_of_lt ?_ h2
    rw [div_le_iff₀ hN0]
    refine h1.trans ?_
    have h4 : (Nat.sqrt N : ℝ) ≤ √N := by exact_mod_cast Real.nat_sqrt_le_real_sqrt
    have h5 : 1 / √N * N = √N := by
      rw [one_div, inv_mul_eq_div, div_sqrt]
    have h6 : ((m₀ : ℝ) / N + 1 / √N + 384 / K ^ 2 + 8 * D / (K * √(log (log N)))) * N =
        m₀ + √N + 384 * N / K ^ 2 + 8 * D * N / (K * √(log (log N))) := by
      rw [add_mul, add_mul, add_mul, h5, div_mul_cancel₀ _ hN0.ne']; ring
    rw [h6]
    linarith
  intro ε hε
  obtain ⟨N₀, h⟩ := eventually_atTop.1 (main ε hε)
  refine ⟨N₀, fun N hN => ?_⟩
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity)]
  exact h N hN.le

/-- Q5656674, **Hardy–Ramanujan theorem**: let `ω(n)` be the number of distinct prime factors of `n`, and let
`ψ(n) → ∞`. Then `|ω(n) - log log n| < ψ(n) √(log log n)` for almost all `n`: the proportion of the exceptions among the
numbers `1, …, N` tends to `0`. -/
theorem hardy_ramanujan {ψ : ℕ → ℝ} (hψ : Tendsto ψ atTop atTop) :
    Tendsto (fun N : ℕ => (((Ioc 0 N).filter fun n : ℕ => ¬ |((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ) -
      log (log n)| < ψ n * √(log (log n))).card : ℝ) / N) atTop (𝓝 0) := by
  simp_rw [not_lt]
  exact density_zero (f := fun n => ((ArithmeticFunction.cardDistinctFactors n : ℕ) : ℝ)) le_rfl (fun _ => le_rfl)
    (fun N => by simp) hψ

/-- The Hardy–Ramanujan theorem for the number `Ω(n)` of the prime factors of `n` counted with multiplicity. -/
theorem hardy_ramanujan_Omega {ψ : ℕ → ℝ} (hψ : Tendsto ψ atTop atTop) :
    Tendsto (fun N : ℕ => (((Ioc 0 N).filter fun n : ℕ => ¬ |((ArithmeticFunction.cardFactors n : ℕ) : ℝ) -
      log (log n)| < ψ n * √(log (log n))).card : ℝ) / N) atTop (𝓝 0) := by
  obtain ⟨D, hD, h⟩ := exists_Omega_bound
  simp_rw [not_lt]
  exact density_zero (f := fun n => ((ArithmeticFunction.cardFactors n : ℕ) : ℝ)) hD
    (fun n => by exact_mod_cast omega_le_Omega n) h hψ

end Thousand.HardyRamanujan
