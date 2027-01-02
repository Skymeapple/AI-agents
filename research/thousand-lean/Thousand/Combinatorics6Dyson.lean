import Mathlib.LinearAlgebra.Lagrange
import Mathlib.Algebra.MvPolynomial.Basic
import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Algebra.MvPolynomial.Eval
import Mathlib.Algebra.MonoidAlgebra.Basic
import Mathlib.Algebra.Order.BigOperators.Group.LocallyFinite
import Mathlib.FieldTheory.RatFunc.Basic
import Mathlib.Data.Fin.Tuple.Sort
import Mathlib.Tactic

/-! # The Zeilberger–Bressoud theorem (q-Dyson theorem) -/

namespace Thousand.QDyson

open Finset

theorem pow_mul_prod' {M : Type*} [CommMonoid M] (x : M) (f : ℕ → M) (m : ℕ) : x ^ m * ∏ t ∈ range m, f t = ∏ t ∈ range m, x * f t := by
  rw [prod_mul_distrib, prod_const, card_range]

theorem prod_mul_pow' {M : Type*} [CommMonoid M] (x : M) (f : ℕ → M) (m : ℕ) : (∏ t ∈ range m, f t) * x ^ m = ∏ t ∈ range m, f t * x := by
  rw [prod_mul_distrib, prod_const, card_range]

theorem telescope {K : Type*} [Field K] (f : ℕ → K) (hf : ∀ i, f i ≠ 0) (n : ℕ) : ∏ i ∈ range n, f i / f (i + 1) = f 0 / f n := by
  induction n with
  | zero => simp [hf]
  | succ n ih => rw [prod_range_succ, ih, div_mul_div_cancel₀ (hf n)]

/-! ### Coefficients from values -/

section Coefficient

variable {K : Type*} [Field K] [DecidableEq K]

/-- The sum of `c ^ m / ∏ (c - b)` over a finite set. -/
theorem sum_pow_div (C : Finset K) {d m : ℕ} (hC : C.card = d + 1) (hm : m ≤ d) : ∑ c ∈ C, c ^ m / ∏ b ∈ C.erase c, (c - b) = if m = d then 1 else 0 := by
  have h := Lagrange.coeff_eq_sum (s := C) (v := id) (fun _ _ _ _ h => h) (P := (Polynomial.X : Polynomial K) ^ m) (by rw [Polynomial.degree_X_pow, hC]; exact_mod_cast Nat.lt_succ_of_le hm)
  rw [hC, Nat.add_sub_cancel, Polynomial.coeff_X_pow] at h
  simp only [Polynomial.eval_pow, Polynomial.eval_X, id] at h
  rw [← h]; simp only [eq_comm]

variable {ι : Type*} [Fintype ι] [DecidableEq ι]

/-- The coefficient of a monomial of the highest possible degree is a weighted sum of values on a grid (the quantitative form of the combinatorial Nullstellensatz). -/
theorem coeff_eq_sum_grid (F : MvPolynomial ι K) (d : ι →₀ ℕ) (hF : F.totalDegree ≤ ∑ i, d i) (C : ι → Finset K) (hC : ∀ i, (C i).card = d i + 1) :
    F.coeff d = ∑ c ∈ Fintype.piFinset C, MvPolynomial.eval c F / ∏ i, ∏ b ∈ (C i).erase (c i), (c i - b) := by
  have mono : ∀ m ∈ F.support, ∑ c ∈ Fintype.piFinset C, (∏ i, c i ^ m i) / ∏ i, ∏ b ∈ (C i).erase (c i), (c i - b) = if m = d then 1 else 0 := by
    intro m hm
    have hmd : ∑ i, m i ≤ ∑ i, d i := by
      refine le_trans ?_ hF
      have := MvPolynomial.le_totalDegree hm
      rwa [Finsupp.sum_fintype _ _ (fun _ => rfl)] at this
    have e : ∑ c ∈ Fintype.piFinset C, (∏ i, c i ^ m i) / ∏ i, ∏ b ∈ (C i).erase (c i), (c i - b) = ∏ i, ∑ c ∈ C i, c ^ m i / ∏ b ∈ (C i).erase c, (c - b) := by
      rw [prod_univ_sum]; exact sum_congr rfl fun c _ => (prod_div_distrib _ _).symm
    rw [e]
    by_cases h : m = d
    · rw [if_pos h, h]; exact prod_eq_one fun i _ => by rw [sum_pow_div _ (hC i) le_rfl, if_pos rfl]
    · rw [if_neg h]
      obtain ⟨i, hi⟩ : ∃ i, m i < d i := by
        by_contra hcon
        push Not at hcon
        have h1 := (sum_eq_sum_iff_of_le fun i (_ : i ∈ univ) => hcon i).1 (le_antisymm (sum_le_sum fun i _ => hcon i) hmd)
        exact h (Finsupp.ext fun i => (h1 i (mem_univ i)).symm)
      exact prod_eq_zero (mem_univ i) (by rw [sum_pow_div _ (hC i) hi.le, if_neg hi.ne])
  have e1 : ∀ c, MvPolynomial.eval c F = ∑ m ∈ F.support, F.coeff m * ∏ i, c i ^ m i := fun c => MvPolynomial.eval_eq' c F
  simp_rw [e1, sum_div, mul_div_assoc]
  rw [sum_comm]
  simp_rw [← mul_sum]
  rw [sum_congr rfl fun m hm => by rw [mono m hm]]
  simp only [mul_ite, mul_one, mul_zero]
  rw [sum_ite_eq' F.support d]
  split_ifs with h
  · rfl
  · exact MvPolynomial.notMem_support_iff.1 h

end Coefficient

/-! ### Products over consecutive intervals -/

/-- The partial sums. -/
def S (a : ℕ → ℕ) (k : ℕ) : ℕ := ∑ i ∈ range k, a i

theorem S_succ (a : ℕ → ℕ) (k : ℕ) : S a (k + 1) = S a k + a k := sum_range_succ _ _

theorem S_mono (a : ℕ → ℕ) : Monotone (S a) := monotone_nat_of_le_succ fun k => by rw [S_succ]; omega

theorem prod_blocks {M : Type*} [CommMonoid M] (a : ℕ → ℕ) (f : ℕ → M) {m n : ℕ} (h : m ≤ n) : ∏ j ∈ Ico m n, ∏ t ∈ range (a j), f (S a j + t) = ∏ b ∈ Ico (S a m) (S a n), f b := by
  induction n, h using Nat.le_induction with
  | base => simp
  | succ n h ih =>
    rw [prod_Ico_succ_top h, ih, ← prod_Ico_consecutive f (S_mono a h) (S_mono a n.le_succ), S_succ, prod_Ico_eq_prod_range f (S a n), Nat.add_sub_cancel_left]

/-- The only exponents for which the product does not vanish. -/
theorem exponents {n : ℕ} (a : ℕ → ℕ) (α : Fin n → ℕ) (hα : ∀ i, α i + a i ≤ S a n) (h1 : ∀ i j : Fin n, i < j → ∀ t < a i, α j ≠ α i + t) (h2 : ∀ i j : Fin n, i < j → ∀ t < a j, α i ≠ α j + (t + 1)) :
    ∀ i, α i = S a i := by
  cases n with
  | zero => exact fun i => i.elim0
  | succ N =>
    let π := Tuple.sort α
    obtain ⟨hmon, hstab⟩ := (Tuple.eq_sort_iff (σ := π) (f := α)).1 rfl
    let b : ℕ → ℕ := fun m => if h : m < N + 1 then a (π ⟨m, h⟩) else 0
    have hb : ∀ i : Fin (N + 1), b i = a (π i) := fun i => by simp only [b, i.isLt, dif_pos]
    have hSb : S b (N + 1) = S a (N + 1) := by
      have e1 : S b (N + 1) = ∑ i : Fin (N + 1), a (π i) := by rw [S, ← Fin.sum_univ_eq_sum_range]; exact sum_congr rfl fun i _ => hb i
      have e2 : S a (N + 1) = ∑ i : Fin (N + 1), a i := by rw [S, ← Fin.sum_univ_eq_sum_range]
      rw [e1, e2, Equiv.sum_comp π fun i : Fin (N + 1) => a i]
    -- neighbours in the sorted order
    have nb : ∀ i (hi : i + 1 < N + 1), α (π ⟨i, by omega⟩) + b i ≤ α (π ⟨i + 1, hi⟩) ∧ (π ⟨i + 1, hi⟩ < π ⟨i, by omega⟩ → α (π ⟨i, by omega⟩) + b i < α (π ⟨i + 1, hi⟩)) := by
      intro i hi
      set k := π ⟨i, by omega⟩ with hk
      set l := π ⟨i + 1, hi⟩ with hl
      have hbi : b i = a k := hb ⟨i, by omega⟩
      have hle : α k ≤ α l := hmon (show (⟨i, by omega⟩ : Fin (N + 1)) ≤ ⟨i + 1, hi⟩ from Nat.le_succ i)
      have hkl : k ≠ l := fun h => by have := Fin.ext_iff.1 (π.injective h); simp at this
      rw [hbi]
      rcases lt_or_gt_of_ne hkl with h | h
      · refine ⟨?_, fun h' => absurd h h'.not_gt⟩
        by_contra hcon
        exact h1 k l h (α l - α k) (by omega) (by omega)
      · have hne : α k ≠ α l := fun he => absurd (hstab (show (⟨i, by omega⟩ : Fin (N + 1)) ≤ ⟨i + 1, hi⟩ from Nat.le_succ i) he) h.not_ge
        have : α k + a k < α l := by
          by_contra hcon
          exact h2 l k h (α l - α k - 1) (by omega) (by omega)
        exact ⟨this.le, fun _ => this⟩
    have low : ∀ i (hi : i < N + 1), S b i ≤ α (π ⟨i, hi⟩) := by
      intro i
      induction i with
      | zero => intro _; simp [S]
      | succ i ih => intro hi; rw [S_succ]; exact (Nat.add_le_add_right (ih (by omega)) _).trans (nb i hi).1
    have gap : ∀ i (hi : i < N + 1) k (hk : i + k < N + 1), α (π ⟨i, hi⟩) + (S b (i + k) - S b i) ≤ α (π ⟨i + k, hk⟩) := by
      intro i hi k
      induction k with
      | zero => intro hk; simp
      | succ k ih =>
        intro hk
        have := ih (by omega); have h3 := (nb (i + k) hk).1
        have h4 := S_succ b (i + k); have h5 := S_mono b (show i ≤ i + k by omega)
        change α (π ⟨i, hi⟩) + (S b (i + k + 1) - S b i) ≤ α (π ⟨i + k + 1, hk⟩)
        change α (π ⟨i + k, _⟩) + b (i + k) ≤ α (π ⟨i + k + 1, hk⟩) at h3
        omega
    have top : α (π ⟨N, by omega⟩) ≤ S b N := by
      have := hα (π ⟨N, by omega⟩)
      have h3 := hb ⟨N, by omega⟩
      rw [← hSb, S_succ] at this; simp only at h3; omega
    have eq : ∀ i (hi : i < N + 1), α (π ⟨i, hi⟩) = S b i := by
      intro i hi
      have h3 := gap i hi (N - i) (by omega)
      have h4 := low i hi; have h5 := S_mono b (show i ≤ N by omega)
      have h6 : (⟨i + (N - i), by omega⟩ : Fin (N + 1)) = ⟨N, by omega⟩ := Fin.ext (by simp only; omega)
      rw [h6, show i + (N - i) = N by omega] at h3
      omega
    have hπm : StrictMono π := by
      refine Fin.strictMono_iff_lt_succ.2 fun i => ?_
      by_contra hcon
      have hne : π i.succ ≠ π i.castSucc := fun h => absurd (π.injective h) (Fin.castSucc_lt_succ).ne'
      have hlt : π i.succ < π i.castSucc := lt_of_le_of_ne (not_lt.1 hcon) hne
      have h3 := (nb i.val (by omega)).2 hlt
      rw [eq, eq, S_succ] at h3; omega
    have hπ : ∀ i, π i = i := fun i => by
      have h5 : (π : Fin (N + 1) → Fin (N + 1)) = id := by
        have h6 := hπm.id_le
        by_contra hcon
        have h7 : ∑ i, ((π i : Fin (N + 1)) : ℕ) = ∑ i : Fin (N + 1), (i : ℕ) := Equiv.sum_comp π fun i : Fin (N + 1) => (i : ℕ)
        have h8 := (sum_eq_sum_iff_of_le fun i (_ : i ∈ univ) => (show ((i : Fin (N + 1)) : ℕ) ≤ π i from h6 i)).1 h7.symm
        exact hcon (funext fun i => Fin.ext (h8 i (mem_univ i)).symm)
      exact congrFun h5 i
    intro i
    have h3 := eq i i.isLt
    rw [show (⟨i.val, i.isLt⟩ : Fin (N + 1)) = i from rfl, hπ] at h3
    rw [h3]; refine sum_congr rfl fun m hm => ?_
    have hm' : m < N + 1 := (mem_range.1 hm).trans i.isLt
    have := hb ⟨m, hm'⟩; rw [hπ] at this; exact this

/-! ### The polynomial and its value -/

section Main

variable {K : Type*} [Field K]

/-- `(q; q)_m` for an element of a commutative ring. -/
def qfac {R : Type*} [CommRing R] (q : R) (m : ℕ) : R := ∏ t ∈ range m, (1 - q ^ (t + 1))

theorem qfac_add {R : Type*} [CommRing R] (q : R) (a m : ℕ) : qfac q (a + m) = qfac q a * ∏ t ∈ range m, (1 - q ^ (a + t + 1)) := prod_range_add _ _ _

theorem qfac_ne_zero {q : K} (hq : ∀ k, 0 < k → q ^ k ≠ 1) (m : ℕ) : qfac q m ≠ 0 := prod_ne_zero_iff.2 fun t _ => sub_ne_zero.2 (hq _ t.succ_pos).symm

theorem pow_inj {q : K} (h0 : q ≠ 0) (hq : ∀ k, 0 < k → q ^ k ≠ 1) : Function.Injective fun k : ℕ => q ^ k := by
  have key : ∀ i j : ℕ, i < j → q ^ i ≠ q ^ j := fun i j hij he => by
    refine hq (j - i) (by omega) ?_
    have h1 : q ^ i * q ^ (j - i) = q ^ i * 1 := by rw [← pow_add, Nat.add_sub_cancel' hij.le, mul_one, he]
    exact mul_left_cancel₀ (pow_ne_zero _ h0) h1
  intro i j hij
  rcases lt_trichotomy i j with h | h | h
  · exact absurd hij (key i j h)
  · exact h
  · exact absurd hij.symm (key j i h)

theorem prod_Ioi_fin {M : Type*} [CommMonoid M] {n : ℕ} (i : Fin n) (f : ℕ → M) : ∏ j ∈ Ioi i, f j = ∏ j ∈ Ico (i.val + 1) n, f j := by
  refine prod_bij (fun j _ => j.val) (fun j hj => ?_) (fun _ _ _ _ h => Fin.ext h) (fun j hj => ?_) fun _ _ => rfl
  · have := mem_Ioi.1 hj; exact mem_Ico.2 ⟨this, j.isLt⟩
  · have := mem_Ico.1 hj; exact ⟨⟨j, this.2⟩, mem_Ioi.2 this.1, rfl⟩

theorem prod_Iio_fin {M : Type*} [CommMonoid M] {n : ℕ} (i : Fin n) (f : ℕ → M) : ∏ j ∈ Iio i, f j = ∏ j ∈ Ico 0 i.val, f j := by
  refine prod_bij (fun j _ => j.val) (fun j hj => ?_) (fun _ _ _ _ h => Fin.ext h) (fun j hj => ?_) fun _ _ => rfl
  · have := mem_Iio.1 hj; exact mem_Ico.2 ⟨Nat.zero_le _, this⟩
  · have := mem_Ico.1 hj; exact ⟨⟨j, this.2.trans i.isLt⟩, mem_Iio.2 this.2, rfl⟩

theorem prod_swap {M : Type*} [CommMonoid M] {n : ℕ} (f : Fin n → Fin n → M) : ∏ i, ∏ j ∈ Ioi i, f i j = ∏ j, ∏ i ∈ Iio j, f i j :=
  prod_comm' (by simp)

/-- The homogeneous polynomial. -/
noncomputable def poly {n : ℕ} (a : ℕ → ℕ) (q : K) : MvPolynomial (Fin n) K :=
  ∏ i : Fin n, ∏ j ∈ Ioi i, ((∏ t ∈ range (a i), (MvPolynomial.X j - MvPolynomial.C (q ^ t) * MvPolynomial.X i)) * ∏ t ∈ range (a j), (MvPolynomial.X i - MvPolynomial.C (q ^ (t + 1)) * MvPolynomial.X j))

theorem eval_poly {n : ℕ} (a : ℕ → ℕ) (q : K) (c : Fin n → K) :
    MvPolynomial.eval c (poly a q) = ∏ i : Fin n, ∏ j ∈ Ioi i, ((∏ t ∈ range (a i), (c j - q ^ t * c i)) * ∏ t ∈ range (a j), (c i - q ^ (t + 1) * c j)) := by
  simp only [poly, map_prod, map_mul, map_sub, MvPolynomial.eval_X, MvPolynomial.eval_C]

theorem sum_pairs {n : ℕ} (a : ℕ → ℕ) : ∑ i : Fin n, ∑ j ∈ Ioi i, (a i + a j) = ∑ i : Fin n, (S a n - a i) := by
  have h1 : ∑ i : Fin n, ∑ j ∈ Ioi i, (a i + a j) = ∑ i : Fin n, (∑ j ∈ Iio i, a j + ∑ j ∈ Ioi i, a j) := by
    simp_rw [sum_add_distrib]
    congr 1
    exact sum_comm' (by simp)
  rw [h1]
  refine sum_congr rfl fun i _ => ?_
  have h2 : ∑ j ∈ Iio i, a j = S a i := by
    rw [S, range_eq_Ico]
    refine sum_bij (fun j _ => j.val) (fun j hj => ?_) (fun _ _ _ _ h => Fin.ext h) (fun j hj => ?_) fun _ _ => rfl
    · have := mem_Iio.1 hj; exact mem_Ico.2 ⟨Nat.zero_le _, this⟩
    · have := mem_Ico.1 hj; exact ⟨⟨j, this.2.trans i.isLt⟩, mem_Iio.2 this.2, rfl⟩
  have h3 : ∑ j ∈ Ioi i, a j = ∑ j ∈ Ico (i.val + 1) n, a j := by
    refine sum_bij (fun j _ => j.val) (fun j hj => ?_) (fun _ _ _ _ h => Fin.ext h) (fun j hj => ?_) fun _ _ => rfl
    · have := mem_Ioi.1 hj; exact mem_Ico.2 ⟨this, j.isLt⟩
    · have := mem_Ico.1 hj; exact ⟨⟨j, this.2⟩, mem_Ioi.2 this.1, rfl⟩
  have h4 : S a (i + 1) + ∑ j ∈ Ico (i.val + 1) n, a j = S a n := sum_range_add_sum_Ico _ i.isLt
  rw [S_succ] at h4
  rw [h2, h3]; omega

theorem totalDegree_poly {n : ℕ} (a : ℕ → ℕ) (q : K) : (poly (n := n) a q).totalDegree ≤ ∑ i : Fin n, (S a n - a i) := by
  have lin : ∀ (i j : Fin n) (r : K), (MvPolynomial.X j - MvPolynomial.C r * MvPolynomial.X i : MvPolynomial (Fin n) K).totalDegree ≤ 1 := fun i j r => by
    refine (MvPolynomial.totalDegree_sub _ _).trans (max_le (MvPolynomial.totalDegree_X j).le ?_)
    refine (MvPolynomial.totalDegree_mul _ _).trans ?_
    rw [MvPolynomial.totalDegree_C, MvPolynomial.totalDegree_X]
  rw [← sum_pairs]
  refine (MvPolynomial.totalDegree_finsetProd _ _).trans (sum_le_sum fun i _ => ?_)
  refine (MvPolynomial.totalDegree_finsetProd _ _).trans (sum_le_sum fun j _ => ?_)
  refine (MvPolynomial.totalDegree_mul _ _).trans (Nat.add_le_add ?_ ?_)
  · refine (MvPolynomial.totalDegree_finsetProd _ _).trans ((sum_le_sum fun t _ => lin _ _ _).trans ?_)
    simp
  · refine (MvPolynomial.totalDegree_finsetProd _ _).trans ((sum_le_sum fun t _ => lin _ _ _).trans ?_)
    simp

/-- The value at the surviving point, divided by the derivative of the grid polynomial. -/
theorem value_quot {n : ℕ} (a : ℕ → ℕ) {q : K} (h0 : q ≠ 0) (hq : ∀ k, 0 < k → q ^ k ≠ 1) (k : ℕ) (hk : k < n) :
    ((∏ b ∈ Ico 0 (S a k), (q ^ S a k - q ^ b)) * ∏ b ∈ Ico (S a (k + 1)) (S a n), (q ^ S a k - q ^ (b + 1))) / (∏ b ∈ (range (S a n - a k + 1)).erase (S a k), (q ^ S a k - q ^ b)) * qfac q (a k) =
      qfac q (S a n - S a k) / qfac q (S a n - S a (k + 1)) := by
  have hle : S a (k + 1) ≤ S a n := S_mono a hk
  have hs := S_succ a k
  set s := S a k
  set σ := S a n
  have hm : ∃ m, σ = s + a k + m := ⟨σ - (s + a k), by omega⟩
  obtain ⟨m, hm⟩ := hm
  have hset : (range (σ - a k + 1)).erase s = Ico 0 s ∪ Ico (s + 1) (s + 1 + m) := by ext b; simp only [mem_erase, mem_range, mem_union, mem_Ico]; omega
  have hdis : Disjoint (Ico 0 s) (Ico (s + 1) (s + 1 + m)) := disjoint_left.2 fun b h1 h2 => by simp only [mem_Ico] at h1 h2; omega
  have hinj := pow_inj h0 hq
  have hA : ∏ b ∈ Ico 0 s, (q ^ s - q ^ b) ≠ 0 := prod_ne_zero_iff.2 fun b hb => sub_ne_zero.2 fun h => by have := hinj h; have := (mem_Ico.1 hb).2; omega
  have hB : ∏ b ∈ Ico (S a (k + 1)) σ, (q ^ s - q ^ (b + 1)) = (q ^ s) ^ m * ∏ t ∈ range m, (1 - q ^ (a k + t + 1)) := by
    rw [prod_Ico_eq_prod_range, show σ - S a (k + 1) = m by omega, pow_mul_prod']
    refine prod_congr rfl fun t _ => ?_
    rw [hs, mul_sub, mul_one, ← pow_add]; congr 2; ring
  have hC : ∏ b ∈ Ico (s + 1) (s + 1 + m), (q ^ s - q ^ b) = (q ^ s) ^ m * qfac q m := by
    rw [prod_Ico_eq_prod_range, Nat.add_sub_cancel_left, qfac, pow_mul_prod']
    refine prod_congr rfl fun t _ => ?_
    rw [mul_sub, mul_one, ← pow_add]; congr 2; ring
  rw [hset, prod_union hdis, hB, hC, show σ - s = a k + m by omega, show σ - S a (k + 1) = m by omega, qfac_add]
  have h1 := qfac_ne_zero hq m
  have h2 : (q ^ s) ^ m ≠ 0 := pow_ne_zero _ (pow_ne_zero _ h0)
  field_simp

/-- The coefficient of the balanced monomial. -/
theorem coeff_poly [DecidableEq K] {n : ℕ} (a : ℕ → ℕ) {q : K} (h0 : q ≠ 0) (hq : ∀ k, 0 < k → q ^ k ≠ 1) :
    (poly (n := n) a q).coeff (Finsupp.equivFunOnFinite.symm fun i : Fin n => S a n - a i) * ∏ i : Fin n, qfac q (a i) = qfac q (S a n) := by
  have hinj := pow_inj h0 hq
  have hai : ∀ i : Fin n, S a i + a i ≤ S a n := fun i => by rw [← S_succ]; exact S_mono a i.isLt
  rw [coeff_eq_sum_grid (poly a q) _ (by simpa using totalDegree_poly a q) (fun i => (range (S a n - a i + 1)).image fun k => q ^ k) (fun i => by rw [card_image_of_injective _ hinj, card_range]; rfl)]
  rw [sum_eq_single (fun i : Fin n => q ^ S a i)]
  · rw [eval_poly]
    have e1 : ∏ i : Fin n, ∏ j ∈ Ioi i, ((∏ t ∈ range (a i), (q ^ S a j - q ^ t * q ^ S a i)) * ∏ t ∈ range (a j), (q ^ S a i - q ^ (t + 1) * q ^ S a j)) =
        ∏ i : Fin n, ((∏ b ∈ Ico 0 (S a i), (q ^ S a i - q ^ b)) * ∏ b ∈ Ico (S a (i + 1)) (S a n), (q ^ S a i - q ^ (b + 1))) := by
      simp_rw [prod_mul_distrib]
      rw [prod_swap]
      congr 1
      · refine prod_congr rfl fun j _ => ?_
        rw [prod_Iio_fin j fun i => ∏ t ∈ range (a i), (q ^ S a j - q ^ t * q ^ S a i)]
        have := prod_blocks a (fun b => q ^ S a j - q ^ b) (Nat.zero_le j.val)
        rw [show S a 0 = 0 from rfl] at this
        rw [← this]
        exact prod_congr rfl fun i _ => prod_congr rfl fun t _ => by rw [← pow_add, add_comm]
      · refine prod_congr rfl fun i _ => ?_
        rw [prod_Ioi_fin i fun j => ∏ t ∈ range (a j), (q ^ S a i - q ^ (t + 1) * q ^ S a j), ← prod_blocks a (fun b => q ^ S a i - q ^ (b + 1)) i.isLt]
        exact prod_congr rfl fun j _ => prod_congr rfl fun t _ => by rw [← pow_add]; congr 2; ring
    rw [e1, ← prod_div_distrib, ← prod_mul_distrib]
    have e2 : ∀ i : Fin n, ((∏ b ∈ Ico 0 (S a i), (q ^ S a i - q ^ b)) * ∏ b ∈ Ico (S a (i + 1)) (S a n), (q ^ S a i - q ^ (b + 1))) / (∏ b ∈ ((range (S a n - a i + 1)).image fun k => q ^ k).erase (q ^ S a i), (q ^ S a i - b)) * qfac q (a i) = qfac q (S a n - S a i) / qfac q (S a n - S a (i + 1)) := fun i => by
      rw [← value_quot a h0 hq i i.isLt, ← image_erase hinj, prod_image fun _ _ _ _ h => hinj h]
    rw [prod_congr rfl fun i _ => e2 i, Fin.prod_univ_eq_prod_range (fun i => qfac q (S a n - S a i) / qfac q (S a n - S a (i + 1))) n, telescope (fun i => qfac q (S a n - S a i)) fun i => qfac_ne_zero hq _]
    simp [S, qfac]
  · intro c hc hne
    rw [Fintype.mem_piFinset] at hc
    have : ∀ i : Fin n, ∃ α, α + a i ≤ S a n ∧ q ^ α = c i := fun i => by
      obtain ⟨α, h1, h2⟩ := mem_image.1 (hc i)
      have := mem_range.1 h1; have := hai i
      exact ⟨α, by omega, h2⟩
    choose α hα hc' using this
    have hz : MvPolynomial.eval c (poly a q) = 0 := by
      by_contra hcon
      rw [eval_poly, ← ne_eq, prod_ne_zero_iff] at hcon
      have h3 := fun i j (h : i < j) => mul_ne_zero_iff.1 (prod_ne_zero_iff.1 (hcon i (mem_univ i)) j (mem_Ioi.2 h))
      refine hne (funext fun i => ?_)
      rw [← hc', exponents a α hα]
      · intro i j hij t ht he
        refine prod_ne_zero_iff.1 (h3 i j hij).1 t (mem_range.2 ht) ?_
        rw [← hc', ← hc', he, pow_add]; ring
      · intro i j hij t ht he
        refine prod_ne_zero_iff.1 (h3 i j hij).2 t (mem_range.2 ht) ?_
        rw [← hc', ← hc', he, pow_add]; ring
    rw [hz, zero_div]
  · intro h
    exact absurd (Fintype.mem_piFinset.2 fun i => mem_image_of_mem _ (mem_range.2 (by have := hai i; omega))) h

end Main

/-! ### Laurent polynomials -/

/-- Laurent polynomials in `x₀, …, x_{n-1}`: the group algebra of the lattice of exponents. -/
abbrev Laurent (R : Type*) [CommRing R] (n : ℕ) := AddMonoidAlgebra R (Fin n → ℤ)

/-- The Laurent monomial with a given vector of exponents. -/
noncomputable def mono {R : Type*} [CommRing R] {n : ℕ} (v : Fin n → ℤ) : Laurent R n := AddMonoidAlgebra.single v 1

/-- The quotient `x_i / x_j`. -/
noncomputable def ratio {R : Type*} [CommRing R] {n : ℕ} (i j : Fin n) : Laurent R n := mono (Pi.single i 1 - Pi.single j 1)

/-- The `q`-shifted factorial `(y; q)_k = (1 - y)(1 - y q) ⋯ (1 - y q ^ (k - 1))`. -/
noncomputable def poch {R : Type*} [CommRing R] {n : ℕ} (q : R) (y : Laurent R n) (k : ℕ) : Laurent R n := ∏ t ∈ range k, (1 - q ^ t • y)

/-- The product of the Zeilberger–Bressoud theorem. -/
noncomputable def dyson {R : Type*} [CommRing R] {n : ℕ} (q : R) (a : Fin n → ℕ) : Laurent R n :=
  ∏ i, ∏ j ∈ Ioi i, (poch q (ratio i j) (a i) * poch q (q • ratio j i) (a j))

section Transfer

variable {R : Type*} [CommRing R] {n : ℕ}

theorem mono_mul (v w : Fin n → ℤ) : (mono v : Laurent R n) * mono w = mono (v + w) := by
  rw [mono, mono, AddMonoidAlgebra.single_mul_single, one_mul, mono]

theorem mono_zero : (mono 0 : Laurent R n) = 1 := rfl

theorem mono_prod {ι : Type*} (s : Finset ι) (v : ι → Fin n → ℤ) : ∏ i ∈ s, (mono (v i) : Laurent R n) = mono (∑ i ∈ s, v i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [mono_zero]
  | insert i s hi ih => rw [prod_insert hi, ih, mono_mul, sum_insert hi]

/-- Polynomials as Laurent polynomials. -/
noncomputable def toLaurent : MvPolynomial (Fin n) R →ₐ[R] Laurent R n := MvPolynomial.aeval fun i => mono (Pi.single i 1)

theorem toLaurent_monomial (m : Fin n →₀ ℕ) (r : R) : toLaurent (MvPolynomial.monomial m r) = r • mono (fun i => (m i : ℤ)) := by
  rw [toLaurent, MvPolynomial.aeval_monomial, Algebra.smul_def, Finsupp.prod_fintype _ _ (fun i => pow_zero _)]
  congr 1
  have : ∀ i, (mono (Pi.single i 1) : Laurent R n) ^ m i = mono (Pi.single i (m i : ℤ)) := fun i => by
    rw [← card_range (m i), ← prod_const, mono_prod]; congr 1; ext k; simp [Pi.single_apply]
  rw [prod_congr rfl fun i _ => this i, mono_prod]
  congr 1
  exact univ_sum_single _

theorem coeff_toLaurent (F : MvPolynomial (Fin n) R) (d : Fin n →₀ ℕ) : (toLaurent F).coeff (fun i => (d i : ℤ)) = F.coeff d := by
  induction F using MvPolynomial.induction_on' with
  | monomial m r =>
    rw [toLaurent_monomial, AddMonoidAlgebra.coeff_smul_apply, mono, AddMonoidAlgebra.coeff_single, MvPolynomial.coeff_monomial, Finsupp.single_apply, smul_eq_mul]
    by_cases h : d = m
    · simp [h]
    · rw [if_neg h, if_neg, mul_zero]
      exact fun h' => h (Finsupp.ext fun i => by exact_mod_cast congrFun h' i)
  | add p q hp hq => rw [map_add, AddMonoidAlgebra.coeff_add, Finsupp.add_apply, hp, hq, MvPolynomial.coeff_add]

theorem ratio_mul (i j : Fin n) : (ratio i j : Laurent R n) * mono (Pi.single j 1) = mono (Pi.single i 1) := by
  rw [ratio, mono_mul, sub_add_cancel]

theorem poch_ratio (q : R) (i j : Fin n) (k : ℕ) : poch q (ratio i j) k * mono (Pi.single j 1) ^ k = ∏ t ∈ range k, (mono (Pi.single j 1) - q ^ t • mono (Pi.single i 1)) := by
  rw [poch, prod_mul_pow']
  exact prod_congr rfl fun t _ => by rw [sub_mul, one_mul, smul_mul_assoc, ratio_mul]

theorem poch_ratio' (q : R) (i j : Fin n) (k : ℕ) : poch q (q • ratio j i) k * mono (Pi.single i 1) ^ k = ∏ t ∈ range k, (mono (Pi.single i 1) - q ^ (t + 1) • mono (Pi.single j 1)) := by
  rw [poch, prod_mul_pow']
  exact prod_congr rfl fun t _ => by rw [sub_mul, one_mul, smul_smul, smul_mul_assoc, ratio_mul, pow_succ]

end Transfer

theorem toLaurent_poly {K : Type*} [Field K] {n : ℕ} (a : ℕ → ℕ) (q : K) :
    toLaurent (poly (n := n) a q) = dyson q (fun i : Fin n => a i) * mono (fun i => ((S a n - a i : ℕ) : ℤ)) := by
  have h1 : toLaurent (poly (n := n) a q) = ∏ i : Fin n, ∏ j ∈ Ioi i, ((poch q (ratio i j) (a i) * poch q (q • ratio j i) (a j)) * (mono (Pi.single j 1) ^ a i * mono (Pi.single i 1) ^ a j)) := by
    simp only [poly, map_prod, map_mul, map_sub]
    refine prod_congr rfl fun i _ => prod_congr rfl fun j _ => ?_
    rw [mul_mul_mul_comm, poch_ratio, poch_ratio']
    simp only [toLaurent, MvPolynomial.aeval_X, MvPolynomial.aeval_C, Algebra.smul_def]
  rw [h1]
  simp_rw [prod_mul_distrib]
  rw [dyson]
  simp_rw [prod_mul_distrib]
  congr 1
  rw [prod_swap]
  rw [← prod_mul_distrib]
  have hp : ∀ (i : Fin n) (k : ℕ), (mono (Pi.single i 1) : Laurent K n) ^ k = mono (Pi.single i (k : ℤ)) := fun i k => by
    rw [← card_range k, ← prod_const, mono_prod]; congr 1; ext l; simp [Pi.single_apply]
  have h2 : ∀ i : Fin n, (∏ j ∈ Iio i, (mono (Pi.single i 1) : Laurent K n) ^ a j) * ∏ j ∈ Ioi i, mono (Pi.single i 1) ^ a j = mono (Pi.single i ((S a n - a i : ℕ) : ℤ)) := fun i => by
    rw [prod_pow_eq_pow_sum, prod_pow_eq_pow_sum, ← pow_add, hp]
    congr 3
    rw [S, ← Fin.sum_univ_eq_sum_range, ← add_sum_erase _ (fun j : Fin n => a j) (mem_univ i), Nat.add_sub_cancel_left, ← sum_union (disjoint_left.2 fun j h1 h2 => absurd (mem_Iio.1 h1) (mem_Ioi.1 h2).not_gt)]
    congr 1; ext j; simp [lt_or_lt_iff_ne]
  rw [prod_congr rfl fun i _ => h2 i, mono_prod]
  congr 1
  exact univ_sum_single _

/-- Q5319505, **Zeilberger–Bressoud theorem** (the `q`-analogue of Dyson's conjecture): for natural numbers `a_0, …, a_{n-1}`, the constant term (the coefficient of `x^0`) of the Laurent polynomial `∏_{i<j} (x_i / x_j; q)_{a_i} (q x_j / x_i; q)_{a_j}` is the `q`-multinomial coefficient `(q; q)_{a_0 + ⋯ + a_{n-1}} / ∏ (q; q)_{a_i}`. Here `q` is any nonzero element of a field that is not a root of unity (so that the denominators do not vanish), for instance an indeterminate (`zeilberger_bressoud_X`). -/
theorem zeilberger_bressoud {K : Type*} [Field K] {q : K} (h0 : q ≠ 0) (hq : ∀ k, 0 < k → q ^ k ≠ 1) {n : ℕ} (a : Fin n → ℕ) :
    (dyson q a).coeff 0 = qfac q (∑ i, a i) / ∏ i, qfac q (a i) := by
  classical
  let b : ℕ → ℕ := fun m => if h : m < n then a ⟨m, h⟩ else 0
  have hb : (fun i : Fin n => b i) = a := funext fun i => by simp only [b, i.isLt, dif_pos]
  have hS : S b n = ∑ i, a i := by rw [S, ← Fin.sum_univ_eq_sum_range, ← hb]
  have h1 := coeff_poly (n := n) b h0 hq
  rw [← coeff_toLaurent, toLaurent_poly, hb] at h1
  have h2 : (dyson q a * mono (fun i : Fin n => ((S b n - b i : ℕ) : ℤ))).coeff (fun i : Fin n => ((S b n - b i : ℕ) : ℤ)) = (dyson q a).coeff 0 := by
    rw [mono, AddMonoidAlgebra.coeff_mul_single_apply, mul_one, add_neg_cancel]
  rw [eq_div_iff (prod_ne_zero_iff.2 fun i _ => qfac_ne_zero hq _), ← hS, ← h1, ← h2]
  congr 1
  exact prod_congr rfl fun i _ => by rw [← hb]

/-- The theorem with `q` an indeterminate. -/
theorem zeilberger_bressoud_X {n : ℕ} (a : Fin n → ℕ) :
    (dyson (RatFunc.X : RatFunc ℚ) a).coeff 0 = qfac RatFunc.X (∑ i, a i) / ∏ i, qfac RatFunc.X (a i) := by
  refine zeilberger_bressoud RatFunc.X_ne_zero (fun k hk h => ?_) a
  have h1 : (Polynomial.X : Polynomial ℚ) ^ k = 1 := RatFunc.algebraMap_injective ℚ (by rw [map_pow, RatFunc.algebraMap_X, h, map_one])
  have h2 := congrArg Polynomial.natDegree h1
  rw [Polynomial.natDegree_X_pow, Polynomial.natDegree_one] at h2; omega

end Thousand.QDyson
