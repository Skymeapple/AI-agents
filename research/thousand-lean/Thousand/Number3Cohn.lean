import Mathlib.Data.Nat.Digits.Lemmas
import Mathlib.Analysis.Complex.Polynomial.Basic
import Mathlib.Algebra.Polynomial.Splits
import Mathlib.Algebra.Order.Field.GeomSum
import Mathlib.RingTheory.Polynomial.Basic
import Mathlib.Tactic

/-! # Cohn's irreducibility criterion -/

open Polynomial

namespace Thousand.Number3Cohn

theorem getD_lt {L : List ℕ} {k : ℕ} (h : k < L.length) : L.getD k 0 = L[k] := by simp [List.getD, h]

theorem getD_ge {L : List ℕ} {k : ℕ} (h : L.length ≤ k) : L.getD k 0 = 0 := by simp [List.getD, h]

/-- The polynomial whose coefficients are the digits of `p` in base `b`. -/
noncomputable def digitPoly (b p : ℕ) : ℤ[X] := ∑ i ∈ Finset.range (b.digits p).length, C (((b.digits p).getD i 0 : ℕ) : ℤ) * X ^ i

theorem coeff_digitPoly (b p i : ℕ) : (digitPoly b p).coeff i = ((b.digits p).getD i 0 : ℕ) := by
  rw [digitPoly, finsetSum_coeff]
  simp only [coeff_C_mul, coeff_X_pow, mul_ite, mul_one, mul_zero]
  rw [Finset.sum_ite_eq]
  split_ifs with h
  · rfl
  · rw [getD_ge (by simpa using h)]; rfl

theorem eval_digitPoly (b p : ℕ) : (digitPoly b p).eval (b : ℤ) = p := by
  have h := Nat.ofDigits_digits b p
  rw [digitPoly, eval_finsetSum]
  simp only [eval_mul, eval_C, eval_pow, eval_X]
  have key : ∀ L : List ℕ, ∑ i ∈ Finset.range L.length, ((L.getD i 0 : ℕ) : ℤ) * (b : ℤ) ^ i = (Nat.ofDigits b L : ℕ) := by
    intro L
    induction L with
    | nil => simp
    | cons a L ih =>
      rw [List.length_cons, Finset.sum_range_succ', Nat.ofDigits_cons]
      rw [Nat.cast_add, Nat.cast_mul, ← ih, Finset.mul_sum]
      simp only [List.getD_cons_succ, List.getD_cons_zero, pow_zero, mul_one]
      rw [add_comm]
      congr 1
      exact Finset.sum_congr rfl fun i _ => by ring
  rw [key, h]

theorem tail_lt {c : ℕ → ℝ} {H : ℝ} (hH : 0 < H) (hc : ∀ k, 0 ≤ c k ∧ c k ≤ H) {z : ℂ} (hz0 : z ≠ 0) (hz : ‖z‖ < 1)
    {m N : ℕ} (hmN : m ≤ N) : ‖∑ k ∈ Finset.Ico m N, (c k : ℂ) * z ^ k‖ < H * (‖z‖ ^ m / (1 - ‖z‖)) := by
  have h0 : 0 < ‖z‖ := norm_pos_iff.2 hz0
  have h1 : ‖∑ k ∈ Finset.Ico m N, (c k : ℂ) * z ^ k‖ ≤ H * ∑ k ∈ Finset.Ico m N, ‖z‖ ^ k := by
    refine (norm_sum_le _ _).trans ?_
    rw [Finset.mul_sum]
    refine Finset.sum_le_sum fun k _ => ?_
    rw [norm_mul, norm_pow, Complex.norm_real, Real.norm_of_nonneg (hc k).1]
    exact mul_le_mul_of_nonneg_right (hc k).2 (by positivity)
  refine h1.trans_lt (mul_lt_mul_of_pos_left ?_ hH)
  rw [geom_sum_Ico hz.ne hmN, ← neg_div_neg_eq, neg_sub, neg_sub]
  have : 0 < ‖z‖ ^ N := by positivity
  exact div_lt_div_of_pos_right (by linarith) (by linarith)

theorem sum_ne_zero_of_re {c : ℕ → ℝ} {H : ℝ} (hH : 0 < H) (hc : ∀ k, 0 ≤ c k ∧ c k ≤ H) {z : ℂ} (hz0 : z ≠ 0)
    (hz : ‖z‖ < 1) {m N : ℕ} (hmN : m ≤ N) (hre : 1 ≤ (∑ k ∈ Finset.range m, (c k : ℂ) * z ^ k).re)
    (hb : H * (‖z‖ ^ m / (1 - ‖z‖)) ≤ 1) : ∑ k ∈ Finset.range N, (c k : ℂ) * z ^ k ≠ 0 := by
  intro h
  rw [← Finset.sum_range_add_sum_Ico _ hmN] at h
  have h1 := tail_lt hH hc hz0 hz hmN
  have h2 := congrArg Complex.re h
  rw [Complex.add_re, Complex.zero_re] at h2
  have h3 := (abs_le.1 (Complex.abs_re_le_norm (∑ k ∈ Finset.Ico m N, (c k : ℂ) * z ^ k))).1
  linarith

/-- Complex zeros `a` of polynomials with leading coefficient at least `1` and coefficients in `[0, b - 1]`:
`|b - a| > 1` for `b ≥ 3`, and `|2 - a| > |1 - a|` for `b = 2`. -/
theorem root_far {b n : ℕ} (hb : 2 ≤ b) {c : ℕ → ℝ} (hc : ∀ k, 0 ≤ c k ∧ c k ≤ b - 1) (hcn : 1 ≤ c n) {a : ℂ}
    (ha : ∑ k ∈ Finset.range (n + 1), (c k : ℂ) * a ^ k = 0) :
    (3 ≤ b → 1 < ‖(b : ℂ) - a‖) ∧ (b = 2 → ‖(1 : ℂ) - a‖ < ‖(2 : ℂ) - a‖) := by
  have hbR : (2 : ℝ) ≤ b := by exact_mod_cast hb
  have hH : (0 : ℝ) < b - 1 := by linarith
  let c' : ℕ → ℝ := fun k => if k ≤ n then c (n - k) else 0
  have hc' : ∀ k, 0 ≤ c' k ∧ c' k ≤ b - 1 := fun k => by
    by_cases h : k ≤ n
    · simp only [c', h, if_true]; exact hc _
    · simp only [c', h, if_false]; exact ⟨le_rfl, hH.le⟩
  have hc0 : 1 ≤ c' 0 := by simpa [c'] using hcn
  -- the reversed polynomial
  have hrev (ha0 : a ≠ 0) (N : ℕ) (hN : n + 1 ≤ N) : ∑ k ∈ Finset.range N, (c' k : ℂ) * a⁻¹ ^ k = 0 := by
    have h1 : ∑ k ∈ Finset.range N, (c' k : ℂ) * a⁻¹ ^ k = ∑ k ∈ Finset.range (n + 1), (c' k : ℂ) * a⁻¹ ^ k := by
      refine (Finset.sum_subset (Finset.range_mono hN) fun k _ hk => ?_).symm
      have : ¬ k ≤ n := fun h => hk (Finset.mem_range.2 (by omega))
      simp [c', this]
    rw [h1]
    have h2 : a ^ n * ∑ k ∈ Finset.range (n + 1), (c' k : ℂ) * a⁻¹ ^ k = 0 := by
      rw [← ha, ← Finset.sum_range_reflect, Finset.mul_sum]
      refine Finset.sum_congr rfl fun k hk => ?_
      have hk' : k ≤ n := Nat.lt_succ_iff.1 (Finset.mem_range.1 hk)
      have h3 : n + 1 - 1 - k = n - k := by omega
      have h4 : n - (n - k) = k := by omega
      simp only [c', h3, Nat.sub_le, if_true, h4]
      have h5 : a ^ n = a ^ k * a ^ (n - k) := by rw [← pow_add]; congr 1; omega
      rw [h5, inv_pow]
      field_simp
    exact (mul_eq_zero.1 h2).resolve_left (pow_ne_zero _ ha0)
  constructor
  · intro hb3
    have hb3R : (3 : ℝ) ≤ b := by exact_mod_cast hb3
    by_contra hcon
    rw [not_lt] at hcon
    have h1 : (b : ℝ) - 1 ≤ a.re := by
      have := (abs_le.1 ((Complex.abs_re_le_norm _).trans hcon)).2
      rw [Complex.sub_re, Complex.natCast_re] at this; linarith
    have h2 : a.re ≤ ‖a‖ := (le_abs_self _).trans (Complex.abs_re_le_norm a)
    have ha0 : a ≠ 0 := by rintro rfl; rw [Complex.zero_re] at h1; linarith
    have hpos : 0 < ‖a‖ := norm_pos_iff.2 ha0
    refine sum_ne_zero_of_re hH hc' (inv_ne_zero ha0) ?_ (m := 2) (N := n + 2) (by omega) ?_ ?_ (hrev ha0 _ (by omega))
    · rw [norm_inv]; exact inv_lt_one_of_one_lt₀ (by linarith)
    · rw [Finset.sum_range_succ, Finset.sum_range_one, pow_zero, mul_one, pow_one, Complex.add_re, Complex.ofReal_re,
        Complex.re_ofReal_mul, Complex.inv_re]
      have := mul_nonneg (hc' 1).1 (div_nonneg (show 0 ≤ a.re by linarith) (Complex.normSq_nonneg a))
      linarith
    · rw [norm_inv]
      have h3 : ‖a‖⁻¹ ^ 2 / (1 - ‖a‖⁻¹) = 1 / (‖a‖ * (‖a‖ - 1)) := by
        have : ‖a‖ - 1 ≠ 0 := by linarith
        field_simp
      rw [h3, mul_one_div, div_le_one (by nlinarith)]
      nlinarith
  · rintro rfl
    by_contra hcon
    rw [not_lt] at hcon
    have h1 : (3 / 2 : ℝ) ≤ a.re := by
      have h2 := mul_self_le_mul_self (norm_nonneg _) hcon
      rw [← pow_two, ← pow_two, ← Complex.normSq_eq_norm_sq, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply,
        Complex.normSq_apply] at h2
      simp at h2
      nlinarith
    have h2 : a.re ≤ ‖a‖ := (le_abs_self _).trans (Complex.abs_re_le_norm a)
    have ha0 : a ≠ 0 := by rintro rfl; rw [Complex.zero_re] at h1; linarith
    have hpos : 0 < ‖a‖ := norm_pos_iff.2 ha0
    have hlt : ‖a⁻¹‖ < 1 := by rw [norm_inv]; exact inv_lt_one_of_one_lt₀ (by linarith)
    have hre1 : 0 ≤ c' 1 * (a⁻¹).re := by
      rw [Complex.inv_re]
      exact mul_nonneg (hc' 1).1 (div_nonneg (by linarith) (Complex.normSq_nonneg a))
    have hnsq : ‖a‖ * ‖a‖ = a.re * a.re + a.im * a.im := by
      rw [← pow_two ‖a‖, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply]
    rcases le_or_gt 0 ((a⁻¹ ^ 2).re) with hs | hs
    · refine sum_ne_zero_of_re hH hc' (inv_ne_zero ha0) hlt (m := 3) (N := n + 3) (by omega) ?_ ?_ (hrev ha0 _ (by omega))
      · rw [Finset.sum_range_succ, Finset.sum_range_succ, Finset.sum_range_one, pow_zero, mul_one, pow_one,
          Complex.add_re, Complex.add_re, Complex.ofReal_re, Complex.re_ofReal_mul, Complex.re_ofReal_mul]
        have := mul_nonneg (hc' 2).1 hs
        linarith
      · rw [norm_inv]
        have h3 : ‖a‖⁻¹ ^ 3 / (1 - ‖a‖⁻¹) = 1 / (‖a‖ ^ 2 * (‖a‖ - 1)) := by
          have : ‖a‖ - 1 ≠ 0 := by linarith
          field_simp
        have h4 : (9 / 4 : ℝ) ≤ ‖a‖ ^ 2 := by nlinarith
        rw [h3, mul_one_div, div_le_one (by nlinarith)]
        push_cast
        nlinarith
    · have h5 : a.re * a.re < a.im * a.im := by
        have h6 : a⁻¹ ^ 2 = (a ^ 2)⁻¹ := inv_pow a 2
        rw [h6, Complex.inv_re] at hs
        have h7 : (a ^ 2).re < 0 := by
          by_contra h8
          exact absurd (div_nonneg (not_lt.1 h8) (Complex.normSq_nonneg _)) (not_le.2 hs)
        rw [pow_two, Complex.mul_re] at h7
        linarith
      have h8 : (2 : ℝ) ≤ ‖a‖ := by nlinarith
      refine sum_ne_zero_of_re hH hc' (inv_ne_zero ha0) hlt (m := 2) (N := n + 2) (by omega) ?_ ?_ (hrev ha0 _ (by omega))
      · rw [Finset.sum_range_succ, Finset.sum_range_one, pow_zero, mul_one, pow_one, Complex.add_re,
          Complex.ofReal_re, Complex.re_ofReal_mul]
        linarith
      · rw [norm_inv]
        have h3 : ‖a‖⁻¹ ^ 2 / (1 - ‖a‖⁻¹) = 1 / (‖a‖ * (‖a‖ - 1)) := by
          have : ‖a‖ - 1 ≠ 0 := by linarith
          field_simp
        rw [h3, mul_one_div, div_le_one (by nlinarith)]
        push_cast
        nlinarith

theorem prod_lt {u v : ℂ → ℝ} (s : Multiset ℂ) (h : ∀ a ∈ s, 0 ≤ u a ∧ u a < v a) (hs : s ≠ 0) :
    (s.map u).prod < (s.map v).prod := by
  induction s using Multiset.induction_on with
  | empty => exact absurd rfl hs
  | cons a s ih =>
    rw [Multiset.map_cons, Multiset.prod_cons, Multiset.map_cons, Multiset.prod_cons]
    have h1 := h a (Multiset.mem_cons_self a s)
    by_cases h0 : s = 0
    · subst h0; simpa using h1.2
    · have h2 := ih (fun x hx => h x (Multiset.mem_cons_of_mem hx)) h0
      have h3 : 0 ≤ (s.map u).prod := Multiset.prod_nonneg fun x hx => by
        obtain ⟨y, hy, rfl⟩ := Multiset.mem_map.1 hx
        exact (h y (Multiset.mem_cons_of_mem hy)).1
      exact mul_lt_mul'' h1.2 h2 h1.1 h3

theorem norm_eval (g : ℤ[X]) (x : ℤ) : ((|g.eval x| : ℤ) : ℝ) =
    ‖((g.leadingCoeff : ℤ) : ℂ)‖ * (((g.map (Int.castRingHom ℂ)).roots).map fun a => ‖(x : ℂ) - a‖).prod := by
  have h1 := IsAlgClosed.splits (g.map (Int.castRingHom ℂ))
  have h2 := h1.eval_eq_prod_roots (x : ℂ)
  have h3 : (g.map (Int.castRingHom ℂ)).eval (x : ℂ) = ((g.eval x : ℤ) : ℂ) := by
    rw [eval_map]
    exact (hom_eval₂ g (RingHom.id ℤ) (Int.castRingHom ℂ) x).symm
  have h4 : ((|g.eval x| : ℤ) : ℝ) = ‖((g.eval x : ℤ) : ℂ)‖ := by rw [Complex.norm_intCast]; push_cast; rfl
  have h5 : (g.map (Int.castRingHom ℂ)).leadingCoeff = ((g.leadingCoeff : ℤ) : ℂ) :=
    leadingCoeff_map_of_injective Int.cast_injective g
  rw [h4, ← h3, h2, norm_mul, h5]
  congr 1
  refine (Multiset.prod_hom _ (normHom : ℂ →*₀ ℝ)).symm.trans ?_
  rw [Multiset.map_map]
  rfl

/-- Q2269888, **Cohn's irreducibility criterion**: if the prime number `p` is written in base `b ≥ 2` as
`p = a_n b ^ n + ⋯ + a_1 b + a_0` with digits `0 ≤ a_i < b`, then the polynomial
`a_n X ^ n + ⋯ + a_1 X + a_0` is irreducible in `ℤ[X]`. -/
theorem cohn {b p : ℕ} (hb : 2 ≤ b) (hp : p.Prime) :
    Irreducible (∑ i ∈ Finset.range (b.digits p).length, C (((b.digits p).getD i 0 : ℕ) : ℤ) * X ^ i : ℤ[X]) := by
  change Irreducible (digitPoly b p)
  set f := digitPoly b p with hf
  have hdig : b.digits p ≠ [] := Nat.digits_ne_nil_iff_ne_zero.2 hp.ne_zero
  obtain ⟨n, hn⟩ : ∃ n, (b.digits p).length = n + 1 :=
    ⟨(b.digits p).length - 1, by have := List.length_pos_iff.2 hdig; omega⟩
  let c : ℕ → ℕ := fun k => (b.digits p).getD k 0
  have hcoef (k) : f.coeff k = c k := coeff_digitPoly b p k
  have hc (k) : c k < b := by
    by_cases hk : k < (b.digits p).length
    · change (b.digits p).getD k 0 < b
      rw [getD_lt hk]
      exact Nat.digits_lt_base hb (List.getElem_mem hk)
    · change (b.digits p).getD k 0 < b
      rw [getD_ge (not_lt.1 hk)]; omega
  have hcn : 1 ≤ c n := by
    have h1 := Nat.getLast_digit_ne_zero b hp.ne_zero
    rw [List.getLast_eq_getElem] at h1
    change 1 ≤ (b.digits p).getD n 0
    rw [getD_lt (by omega)]
    have : (b.digits p).length - 1 = n := by omega
    simp only [this] at h1
    omega
  have hdeg : f.natDegree = n := by
    refine natDegree_eq_of_le_of_coeff_ne_zero ?_ (by rw [hcoef]; exact_mod_cast (by omega : c n ≠ 0))
    rw [natDegree_le_iff_coeff_eq_zero]
    intro k hk
    rw [hcoef]
    change (((b.digits p).getD k 0 : ℕ) : ℤ) = 0
    rw [getD_ge (by omega)]; rfl
  have hf0 : f ≠ 0 := by rintro h0; rw [h0] at hcoef; have := hcoef n; rw [coeff_zero] at this; omega
  have heval : f.eval (b : ℤ) = p := eval_digitPoly b p
  have hsum (x : ℤ) : f.eval x = ∑ k ∈ Finset.range (n + 1), (c k : ℤ) * x ^ k := by
    rw [eval_eq_sum_range, hdeg]; exact Finset.sum_congr rfl fun k _ => by rw [hcoef]
  -- the complex zeros
  have hroot (g : ℤ[X]) (hg : g ∣ f) (a : ℂ) (ha : a ∈ (g.map (Int.castRingHom ℂ)).roots) :
      (3 ≤ b → 1 < ‖(b : ℂ) - a‖) ∧ (b = 2 → ‖(1 : ℂ) - a‖ < ‖(2 : ℂ) - a‖) := by
    refine root_far (n := n) (c := fun k => (c k : ℝ)) hb (fun k => ⟨Nat.cast_nonneg _, ?_⟩) (by exact_mod_cast hcn) ?_
    · have := hc k
      have : ((c k + 1 : ℕ) : ℝ) ≤ b := by exact_mod_cast this
      push_cast at this; linarith
    · obtain ⟨h, hh⟩ := hg
      have h1 : (f.map (Int.castRingHom ℂ)).eval a = 0 := by
        rw [hh, Polynomial.map_mul, eval_mul, (isRoot_of_mem_roots ha).eq_zero, zero_mul]
      rw [eval_map, eval₂_eq_sum_range, hdeg] at h1
      rw [← h1]
      exact Finset.sum_congr rfl fun k _ => by rw [hcoef]; simp
  -- a factor of positive degree does not have the value `±1` at `b`
  have hval (g : ℤ[X]) (hg : g ∣ f) (hgd : 0 < g.natDegree) : 1 < |g.eval (b : ℤ)| := by
    have hg0 : g ≠ 0 := by rintro rfl; simp at hgd
    have hroots : (g.map (Int.castRingHom ℂ)).roots ≠ 0 := by
      intro h0
      have h1 := (IsAlgClosed.splits (g.map (Int.castRingHom ℂ))).natDegree_eq_card_roots
      rw [h0, natDegree_map_eq_of_injective Int.cast_injective] at h1
      simp at h1; omega
    have hlc : 1 ≤ ‖((g.leadingCoeff : ℤ) : ℂ)‖ := by
      rw [Complex.norm_intCast]
      exact_mod_cast Int.one_le_abs (leadingCoeff_ne_zero.2 hg0)
    rcases Nat.lt_or_ge 2 b with h3 | h3
    · have h4 := prod_lt (u := fun _ => 1) (v := fun a => ‖((b : ℤ) : ℂ) - a‖) _ (fun a ha => ⟨zero_le_one, by
        have := (hroot g hg a ha).1 h3; simpa using this⟩) hroots
      have h5 := norm_eval g b
      rw [Multiset.map_const', Multiset.prod_replicate, one_pow] at h4
      have h6 : (1 : ℝ) < ((|g.eval (b : ℤ)| : ℤ) : ℝ) := by rw [h5]; nlinarith
      exact_mod_cast h6
    · have h2 : b = 2 := by omega
      have h4 := prod_lt (u := fun a => ‖((1 : ℤ) : ℂ) - a‖) (v := fun a => ‖((b : ℤ) : ℂ) - a‖) _ (fun a ha => ⟨norm_nonneg _, by
        have := (hroot g hg a ha).2 h2; rw [h2]; simpa using this⟩) hroots
      have h5 := norm_eval g b
      have h6 := norm_eval g 1
      have h7 : g.eval 1 ≠ 0 := by
        intro h0
        obtain ⟨h, hh⟩ := hg
        have h8 : f.eval 1 = 0 := by rw [hh, eval_mul, h0, zero_mul]
        rw [hsum] at h8
        have h9 : (c n : ℤ) * 1 ^ n ≤ ∑ k ∈ Finset.range (n + 1), (c k : ℤ) * 1 ^ k :=
          Finset.single_le_sum (f := fun k => (c k : ℤ) * 1 ^ k) (fun k _ => by positivity) (Finset.mem_range.2 (Nat.lt_succ_self n))
        rw [h8] at h9
        simp at h9; omega
      have h8 : (1 : ℝ) ≤ ((|g.eval 1| : ℤ) : ℝ) := by exact_mod_cast Int.one_le_abs h7
      have h9 : ((|g.eval 1| : ℤ) : ℝ) < ((|g.eval (b : ℤ)| : ℤ) : ℝ) := by
        rw [h5, h6]; exact mul_lt_mul_of_pos_left h4 (by linarith)
      have h10 : |g.eval 1| < |g.eval (b : ℤ)| := by exact_mod_cast h9
      have := Int.one_le_abs h7
      omega
  refine ⟨fun hu => ?_, fun g h hgh => ?_⟩
  · have h1 := hu.map (evalRingHom (b : ℤ))
    rw [coe_evalRingHom, heval] at h1
    exact (Nat.prime_iff_prime_int.1 hp).not_unit h1
  -- constant factors with value `±1`, and products with the value `p`
  have hunit (h : ℤ[X]) (hh : h ∣ f) (h1 : |h.eval (b : ℤ)| = 1) : IsUnit h := by
    have h2 : h.natDegree = 0 := by
      by_contra h3
      have := hval h hh (Nat.pos_of_ne_zero h3); omega
    obtain ⟨d, rfl⟩ : ∃ d, h = C d := ⟨_, eq_C_of_natDegree_eq_zero h2⟩
    rw [eval_C] at h1
    exact isUnit_C.2 (Int.isUnit_iff_abs_eq.2 h1)
  have h1 : (g.eval (b : ℤ)).natAbs * (h.eval (b : ℤ)).natAbs = p := by
    rw [← Int.natAbs_mul, ← eval_mul, ← hgh, heval, Int.natAbs_natCast]
  rcases (Nat.prime_mul_iff.1 (h1.symm ▸ hp)) with ⟨-, h2⟩ | ⟨-, h2⟩
  · exact .inr (hunit h ⟨g, by rw [hgh, mul_comm]⟩ (by rw [Int.abs_eq_natAbs, h2]; rfl))
  · exact .inl (hunit g ⟨h, hgh⟩ (by rw [Int.abs_eq_natAbs, h2]; rfl))

end Thousand.Number3Cohn
