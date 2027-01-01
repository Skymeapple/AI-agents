import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Tactic

/-! # The Erdős–Gallai theorem on degree sequences

The sufficiency proof is that of Tripathi, Venugopalan and West: a graph with too small degrees is improved step by
step. Graphs are handled through their adjacency matrices. -/

namespace Thousand.DegreeSequences

open Finset

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- `A` is the adjacency matrix of a simple graph. -/
structure IsAdj (A : V → V → ℤ) : Prop where
  symm : ∀ i j, A i j = A j i
  irrefl : ∀ i, A i i = 0
  zero_or_one : ∀ i j, A i j = 0 ∨ A i j = 1

/-- Add `c` to the entries `(a, b)` and `(b, a)`. -/
def tog (A : V → V → ℤ) (a b : V) (c : ℤ) : V → V → ℤ := fun i j =>
  A i j + c * ((if i = a ∧ j = b then 1 else 0) + if i = b ∧ j = a then 1 else 0)

theorem tog_of_ne {A : V → V → ℤ} {a b : V} {c : ℤ} {i j : V} (h : ¬ (i = a ∧ j = b)) (h' : ¬ (i = b ∧ j = a)) :
    tog A a b c i j = A i j := by simp [tog, h, h']

theorem tog_self {A : V → V → ℤ} {a b : V} {c : ℤ} (hab : a ≠ b) : tog A a b c a b = A a b + c := by
  simp [tog, hab]

theorem IsAdj.tog {A : V → V → ℤ} (hA : IsAdj A) {a b : V} (hab : a ≠ b) {c : ℤ} (h : A a b + c = 0 ∨ A a b + c = 1) :
    IsAdj (tog A a b c) where
  symm i j := by
    unfold DegreeSequences.tog; rw [hA.symm i j, add_comm (if i = a ∧ j = b then (1 : ℤ) else 0)]
    simp only [and_comm]
  irrefl i := by
    rw [tog_of_ne (fun h => hab (h.1.symm.trans h.2)) fun h => hab (h.2.symm.trans h.1), hA.irrefl]
  zero_or_one i j := by
    by_cases h1 : i = a ∧ j = b
    · obtain ⟨rfl, rfl⟩ := h1; rwa [tog_self hab]
    by_cases h2 : i = b ∧ j = a
    · obtain ⟨rfl, rfl⟩ := h2
      have : DegreeSequences.tog A j i c i j = A j i + c := by simp [DegreeSequences.tog, hab.symm, hA.symm i j]
      rwa [this]
    · rw [tog_of_ne h1 h2]; exact hA.zero_or_one i j

/-- The degree of `i`. -/
def deg (A : V → V → ℤ) (i : V) : ℤ := ∑ j, A i j

theorem deg_tog (A : V → V → ℤ) (a b : V) (c : ℤ) (i : V) :
    deg (tog A a b c) i = deg A i + c * ((if i = a then 1 else 0) + if i = b then 1 else 0) := by
  simp only [deg, tog, sum_add_distrib, ← mul_sum]
  congr 2
  congr 1
  · by_cases h : i = a <;> simp [h]
  · by_cases h : i = b <;> simp [h]

theorem sum_deg_tog (A : V → V → ℤ) (a b : V) (c : ℤ) : ∑ i, deg (tog A a b c) i = ∑ i, deg A i + 2 * c := by
  simp only [deg_tog, sum_add_distrib, ← mul_sum, sum_ite_eq', mem_univ, if_true]; ring

theorem exists_nbr {A : V → V → ℤ} (hA : IsAdj A) {i r : V} (h : deg A r < deg A i) (hir : A i r = 0) :
    ∃ u, u ≠ r ∧ u ≠ i ∧ A i u = 1 ∧ A u r = 0 := by
  by_contra hcon
  push Not at hcon
  refine absurd h (not_lt.2 (sum_le_sum fun u _ => ?_))
  rcases hA.zero_or_one i u with h1 | h1
  · rw [h1]; rcases hA.zero_or_one r u with h | h <;> rw [h]; norm_num
  · have h2 := hcon u (by rintro rfl; rw [hir] at h1; exact zero_ne_one h1) (by rintro rfl; rw [hA.irrefl] at h1; exact zero_ne_one h1) h1
    rw [h1, hA.symm r u, (hA.zero_or_one u r).resolve_left h2]

variable {n : ℕ}

/-- A graph whose degrees are at most `d`, with equality before `r`, with no edge after `r`. -/
structure Sub (d : Fin n → ℕ) (r : Fin n) (A : Fin n → Fin n → ℤ) : Prop where
  adj : IsAdj A
  le : ∀ i, deg A i ≤ d i
  eq : ∀ i, i < r → deg A i = d i
  indep : ∀ i j, r < i → r < j → A i j = 0
  even : Even (∑ i, deg A i)

/-- The improvement step. -/
theorem improve {d : Fin n → ℕ} (hd : Antitone d) (heven : Even (∑ i, d i))
    (hEG : ∀ r : Fin n, ∑ i with i ≤ r, (d i : ℤ) ≤ (r + 1) * r + ∑ i with r < i, min (d i : ℤ) (r + 1))
    {r : Fin n} {A : Fin n → Fin n → ℤ} (hA : Sub d r A) (hlt : deg A r < d r) :
    ∃ A', Sub d r A' ∧ deg A r < deg A' r := by
  have adj := hA.adj
  have hind : ∀ {a b : Fin n}, a ≤ r ∨ b ≤ r → ∀ i j, r < i → r < j → ¬ (i = a ∧ j = b) ∧ ¬ (i = b ∧ j = a) := by
    rintro a b h i j hi hj
    constructor <;> rintro ⟨rfl, rfl⟩ <;> rcases h with h | h <;> omega
  -- case 0
  by_cases h0 : ∃ k, k ≠ r ∧ A k r = 0 ∧ deg A k < d k
  · obtain ⟨k, hkr, hk, hkd⟩ := h0
    have hk' : ¬ k < r := fun h => by rw [hA.eq k h] at hkd; exact lt_irrefl _ hkd
    refine ⟨tog A k r 1, ⟨adj.tog hkr (by simp [hk]), fun i => ?_, fun i hi => ?_, fun i j hi hj => ?_, ?_⟩, ?_⟩
    · rw [deg_tog]; have := hA.le i
      split_ifs with h1 h2 h2 <;> subst_vars <;> first | exact absurd rfl hkr | omega
    · rw [deg_tog, if_neg (by rintro rfl; exact hk' hi), if_neg hi.ne, hA.eq i hi]; simp
    · obtain ⟨h1, h2⟩ := hind (a := k) (b := r) (.inr le_rfl) i j hi hj
      rw [tog_of_ne h1 h2, hA.indep i j hi hj]
    · rw [sum_deg_tog]; exact hA.even.add (by decide)
    · rw [deg_tog, if_neg hkr.symm, if_pos rfl]; omega
  push Not at h0
  have hdi : ∀ i, i < r → deg A r < deg A i := fun i hi => by
    rw [hA.eq i hi]; exact hlt.trans_le (by exact_mod_cast hd hi.le)
  -- case 1
  by_cases h1 : ∃ i, i < r ∧ A i r = 0
  · obtain ⟨i, hir, hi⟩ := h1
    obtain ⟨u, hur, hui, hiu, hu⟩ := exists_nbr adj (hdi i hir) hi
    have a1 := adj.tog (a := u) (b := i) (c := -1) hui (by rw [adj.symm, hiu]; simp)
    have v1 : tog A u i (-1) u r = 0 := by rw [tog_of_ne (by simp [hir.ne']) (by simp [hur.symm, hui]), hu]
    have a2 := a1.tog (a := u) (b := r) (c := 1) hur (by rw [v1]; simp)
    have v2 : tog (tog A u i (-1)) u r 1 i r = 0 := by
      rw [tog_of_ne (by simp [hui.symm]) (by simp [hir.ne]), tog_of_ne (by simp [hui.symm]) (by simp [hur.symm]), hi]
    have a3 := a2.tog (a := i) (b := r) (c := 1) hir.ne (by rw [v2]; simp)
    set A3 := tog (tog (tog A u i (-1)) u r 1) i r 1 with hA3
    have d3 : ∀ x, deg A3 x = deg A x + if x = r then 2 else 0 := by
      intro x; rw [hA3, deg_tog, deg_tog, deg_tog]
      split_ifs <;> subst_vars <;> first | omega | (exfalso; simp_all)
    have i3 : ∀ x y, r < x → r < y → A3 x y = 0 := by
      intro x y hx hy
      obtain ⟨h1, h2⟩ := hind (a := u) (b := i) (.inr hir.le) x y hx hy
      obtain ⟨h3, h4⟩ := hind (a := u) (b := r) (.inr le_rfl) x y hx hy
      obtain ⟨h5, h6⟩ := hind (a := i) (b := r) (.inr le_rfl) x y hx hy
      rw [hA3, tog_of_ne h5 h6, tog_of_ne h3 h4, tog_of_ne h1 h2, hA.indep x y hx hy]
    have e3 : Even (∑ x, deg A3 x) := by
      rw [hA3, sum_deg_tog, sum_deg_tog, sum_deg_tog]
      have := hA.even
      rw [Int.even_iff] at this ⊢; omega
    by_cases h2 : deg A r + 2 ≤ d r
    · refine ⟨A3, ⟨a3, fun x => ?_, fun x hx => ?_, i3, e3⟩, ?_⟩
      · rw [d3]; have := hA.le x; split_ifs with h
        · subst h; exact h2
        · simpa using this
      · rw [d3, if_neg hx.ne, add_zero]; exact hA.eq x hx
      · rw [d3, if_pos rfl]; omega
    · obtain ⟨k, hkr, hk⟩ : ∃ k, k ≠ r ∧ deg A k < d k := by
        by_contra hcon
        push Not at hcon
        have h3 : ∀ k, k ≠ r → deg A k = d k := fun k hk => le_antisymm (hA.le k) (hcon k hk)
        have h4 : ∑ k, (d k : ℤ) = ∑ k, deg A k + 1 := by
          rw [← add_sum_erase _ _ (mem_univ r), ← add_sum_erase _ (deg A) (mem_univ r),
            sum_congr rfl fun k hk => h3 k (ne_of_mem_erase hk)]
          omega
        have h5 := hA.even
        have h6 : Even (∑ k, (d k : ℤ)) := by exact_mod_cast heven
        rw [Int.even_iff] at h5 h6; omega
      have hkr1 : A k r = 1 := (adj.zero_or_one k r).resolve_left fun h => absurd hk (not_lt.2 (h0 k hkr h))
      have hku : k ≠ u := by rintro rfl; rw [hu] at hkr1; exact zero_ne_one hkr1
      have hki : k ≠ i := by rintro rfl; rw [hi] at hkr1; exact zero_ne_one hkr1
      have hkr' : ¬ k < r := fun h => by rw [hA.eq k h] at hk; exact lt_irrefl _ hk
      have v3 : A3 k r = 1 := by
        rw [hA3, tog_of_ne (by simp [hki]) (by simp [hkr]), tog_of_ne (by simp [hku]) (by simp [hkr]),
          tog_of_ne (by simp [hku]) (by simp [hki]), hkr1]
      refine ⟨tog A3 k r (-1), ⟨a3.tog hkr (by simp [v3]), fun x => ?_, fun x hx => ?_, fun x y hx hy => ?_, ?_⟩, ?_⟩
      · rw [deg_tog, d3]; have := hA.le x
        split_ifs <;> subst_vars <;> omega
      · rw [deg_tog, d3, if_neg hx.ne, if_neg (by rintro rfl; exact hkr' hx), hA.eq x hx, if_neg hx.ne]; simp
      · obtain ⟨h1, h2⟩ := hind (a := k) (b := r) (.inr le_rfl) x y hx hy
        rw [tog_of_ne h1 h2, i3 x y hx hy]
      · rw [sum_deg_tog]; rw [Int.even_iff] at e3 ⊢; omega
      · rw [deg_tog, d3, if_pos rfl, if_neg hkr.symm, if_pos rfl]; omega
  push Not at h1
  have h1 : ∀ i, i < r → A i r = 1 := fun i hi => (adj.zero_or_one i r).resolve_left (h1 i hi)
  have hgt : ∀ u, u ≠ r → A u r = 0 → r < u := fun u hu h => by
    rcases lt_trichotomy u r with h' | h' | h'
    · rw [h1 u h'] at h; exact absurd h one_ne_zero
    · exact absurd h' hu
    · exact h'
  have nbr : ∀ i, i < r → ∃ u, r < u ∧ A i u = 1 ∧ A u r = 0 := by
    intro i hi
    -- `i` has a neighbour that `r` lacks, by counting
    by_contra hcon
    push Not at hcon
    have hsum : deg A i ≤ deg A r := by
      have e1 : deg A i = A i r + ∑ u ∈ (univ.erase r).erase i, A i u := by
        rw [deg, ← add_sum_erase _ _ (mem_univ r), ← add_sum_erase _ _ (mem_erase.2 ⟨hi.ne, mem_univ i⟩), adj.irrefl, zero_add]
      have e2 : deg A r = A r i + ∑ u ∈ (univ.erase r).erase i, A r u := by
        rw [deg, ← add_sum_erase _ _ (mem_univ r), ← add_sum_erase _ _ (mem_erase.2 ⟨hi.ne, mem_univ i⟩), adj.irrefl, zero_add]
      rw [e1, e2, adj.symm r i]
      refine add_le_add_right (sum_le_sum fun u hu => ?_) _
      have hur : u ≠ r := ne_of_mem_erase (mem_of_mem_erase hu)
      rcases adj.zero_or_one i u with h | h
      · rw [h]; rcases adj.zero_or_one r u with h | h <;> rw [h]; norm_num
      · rw [h, adj.symm r u]
        rcases adj.zero_or_one u r with h' | h'
        · exact absurd h' (hcon u (hgt u hur h') h)
        · rw [h']
    exact absurd (hdi i hi) (not_lt.2 hsum)
  -- case 2
  by_cases h2 : ∃ k, r < k ∧ deg A k < r + 1 ∧ deg A k < d k
  · obtain ⟨k, hrk, hk, hkd⟩ := h2
    have hkr : A k r = 1 := (adj.zero_or_one k r).resolve_left fun h => absurd hkd (not_lt.2 (h0 k hrk.ne' h))
    obtain ⟨i, hi, hik⟩ : ∃ i, i < r ∧ A i k = 0 := by
      by_contra hcon
      push Not at hcon
      have : ((r : ℕ) + 1 : ℤ) ≤ deg A k := by
        have e : #(univ.filter fun i : Fin n => i ≤ r) = (r : ℕ) + 1 := by
          rw [show (univ.filter fun i : Fin n => i ≤ r) = Iic r by ext; simp, Fin.card_Iic]
        calc ((r : ℕ) + 1 : ℤ) = ∑ i with i ≤ r, (1 : ℤ) := by rw [sum_const, e]; simp
          _ ≤ ∑ i with i ≤ r, A k i := sum_le_sum fun i hi => by
              rcases (mem_filter.1 hi).2.lt_or_eq with h | rfl
              · rw [adj.symm, (adj.zero_or_one i k).resolve_left (hcon i h)]
              · rw [hkr]
          _ ≤ deg A k := sum_le_sum_of_subset_of_nonneg (filter_subset _ _) fun i _ _ => by
              rcases adj.zero_or_one k i with h | h <;> rw [h]; norm_num
      omega
    obtain ⟨u, hru, hiu, hu⟩ := nbr i hi
    have hui : u ≠ i := (hi.trans hru).ne'
    have hku : k ≠ u := by rintro rfl; rw [hu] at hkr; exact zero_ne_one hkr
    have hki : k ≠ i := (hi.trans hrk).ne'
    have a1 := adj.tog (a := u) (b := i) (c := -1) hui (by rw [adj.symm, hiu]; simp)
    have v1 : tog A u i (-1) u r = 0 := by rw [tog_of_ne (by simp [hi.ne']) (by simp [hui]), hu]
    have a2 := a1.tog (a := u) (b := r) (c := 1) hru.ne' (by rw [v1]; simp)
    have v2 : tog (tog A u i (-1)) u r 1 i k = 0 := by
      rw [tog_of_ne (by simp [hui.symm]) (by simp [hi.ne]), tog_of_ne (by simp [hui.symm]) (by simp [hku]), hik]
    refine ⟨tog (tog (tog A u i (-1)) u r 1) i k 1, ⟨a2.tog hki.symm (by rw [v2]; simp), fun x => ?_, fun x hx => ?_,
      fun x y hx hy => ?_, ?_⟩, ?_⟩
    · rw [deg_tog, deg_tog, deg_tog]; have := hA.le x
      split_ifs <;> subst_vars <;> first | omega | (exfalso; simp_all)
    · rw [deg_tog, deg_tog, deg_tog, if_neg hx.ne, if_neg (hx.trans hrk).ne, if_neg (hx.trans hru).ne, hA.eq x hx]; ring
    · obtain ⟨h1, h2⟩ := hind (a := u) (b := i) (.inr hi.le) x y hx hy
      obtain ⟨h3, h4⟩ := hind (a := u) (b := r) (.inr le_rfl) x y hx hy
      obtain ⟨h5, h6⟩ := hind (a := i) (b := k) (.inl hi.le) x y hx hy
      rw [tog_of_ne h5 h6, tog_of_ne h3 h4, tog_of_ne h1 h2, hA.indep x y hx hy]
    · rw [sum_deg_tog, sum_deg_tog, sum_deg_tog]
      have := hA.even
      rw [Int.even_iff] at this ⊢; omega
    · rw [deg_tog, deg_tog, deg_tog, if_pos rfl, if_neg hi.ne', if_neg hrk.ne, if_neg hru.ne]; omega
  push Not at h2
  -- case 3
  by_cases h3 : ∃ i j, i < r ∧ j < r ∧ i ≠ j ∧ A i j = 0
  · obtain ⟨i, j, hi, hj, hij, h⟩ := h3
    obtain ⟨u, hru, hiu, hu⟩ := nbr i hi
    obtain ⟨w, hrw, hjw, hw⟩ := nbr j hj
    have hui : u ≠ i := (hi.trans hru).ne'
    have huj : u ≠ j := (hj.trans hru).ne'
    have hwi : w ≠ i := (hi.trans hrw).ne'
    have hwj : w ≠ j := (hj.trans hrw).ne'
    have a1 := adj.tog (a := u) (b := i) (c := -1) hui (by rw [adj.symm, hiu]; simp)
    have v1 : tog A u i (-1) w j = 1 := by rw [tog_of_ne (by simp [hij.symm]) (by simp [hwi]), adj.symm, hjw]
    have a2 := a1.tog (a := w) (b := j) (c := -1) hwj (by rw [v1]; simp)
    have v2 : tog (tog A u i (-1)) w j (-1) i j = 0 := by
      rw [tog_of_ne (by simp [hwi.symm]) (by simp [hij]), tog_of_ne (by simp [hui.symm]) (by simp [huj.symm]), h]
    have a3 := a2.tog (a := i) (b := j) (c := 1) hij (by rw [v2]; simp)
    have v3 : tog (tog (tog A u i (-1)) w j (-1)) i j 1 u r = 0 := by
      rw [tog_of_ne (by simp [hui]) (by simp [huj]), tog_of_ne (by simp [hj.ne']) (by simp [huj]),
        tog_of_ne (by simp [hi.ne']) (by simp [hui]), hu]
    refine ⟨tog (tog (tog (tog A u i (-1)) w j (-1)) i j 1) u r 1, ⟨a3.tog hru.ne' (by rw [v3]; simp), fun x => ?_,
      fun x hx => ?_, fun x y hx hy => ?_, ?_⟩, ?_⟩
    · rw [deg_tog, deg_tog, deg_tog, deg_tog]; have := hA.le x
      split_ifs <;> subst_vars <;> first | omega | (exfalso; simp_all)
    · rw [deg_tog, deg_tog, deg_tog, deg_tog, if_neg hx.ne, if_neg (hx.trans hrw).ne, if_neg (hx.trans hru).ne, hA.eq x hx]
      ring
    · obtain ⟨h1, h2⟩ := hind (a := u) (b := i) (.inr hi.le) x y hx hy
      obtain ⟨h3, h4⟩ := hind (a := w) (b := j) (.inr hj.le) x y hx hy
      obtain ⟨h5, h6⟩ := hind (a := i) (b := j) (.inl hi.le) x y hx hy
      obtain ⟨h7, h8⟩ := hind (a := u) (b := r) (.inr le_rfl) x y hx hy
      rw [tog_of_ne h7 h8, tog_of_ne h5 h6, tog_of_ne h3 h4, tog_of_ne h1 h2, hA.indep x y hx hy]
    · rw [sum_deg_tog, sum_deg_tog, sum_deg_tog, sum_deg_tog]
      have := hA.even
      rw [Int.even_iff] at this ⊢; omega
    · rw [deg_tog, deg_tog, deg_tog, deg_tog, if_pos rfl, if_neg hi.ne', if_neg hj.ne', if_neg hrw.ne, if_neg hru.ne]
      omega
  push Not at h3
  -- otherwise the inequality fails
  exfalso
  have hcl : ∀ i ≤ r, ∀ j ≤ r, i ≠ j → A i j = 1 := by
    intro i hi j hj hij
    rcases hi.lt_or_eq with hi | rfl <;> rcases hj.lt_or_eq with hj | rfl
    · exact (adj.zero_or_one i j).resolve_left (h3 i j hi hj hij)
    · exact h1 i hi
    · rw [adj.symm]; exact h1 j hj
    · exact absurd rfl hij
  have hcard : #(univ.filter fun i : Fin n => i ≤ r) = (r : ℕ) + 1 := by
    rw [show (univ.filter fun i : Fin n => i ≤ r) = Iic r by ext; simp, Fin.card_Iic]
  have hS1 : ∑ i with i ≤ r, deg A i = (r + 1) * r + ∑ i with r < i, deg A i := by
    have e1 : ∀ i, deg A i = ∑ j with j ≤ r, A i j + ∑ j with r < j, A i j := fun i => by
      rw [deg, ← sum_filter_add_sum_filter_not univ (fun j => j ≤ r)]; simp only [not_le]
    have e2 : ∑ i with r < i, deg A i = ∑ i with r < i, ∑ j with j ≤ r, A i j := sum_congr rfl fun i hi => by
      rw [e1, sum_eq_zero (s := univ.filter fun j => r < j) fun j hj =>
        hA.indep i j (mem_filter.1 hi).2 (mem_filter.1 hj).2, add_zero]
    rw [e2, sum_comm, sum_congr rfl fun i _ => e1 i, sum_add_distrib]
    congr 1
    · have : ∀ i ∈ univ.filter (fun i : Fin n => i ≤ r), ∑ j with j ≤ r, A i j = r := by
        intro i hi
        rw [← add_sum_erase _ _ hi, adj.irrefl, zero_add,
          sum_congr rfl fun j hj => hcl i (mem_filter.1 hi).2 j (mem_filter.1 (mem_of_mem_erase hj)).2 (ne_of_mem_erase hj).symm,
          sum_const, card_erase_of_mem hi, hcard]
        simp
      rw [sum_congr rfl this, sum_const, hcard]; simp
    · exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => adj.symm _ _
  have hS2 : ∑ i with r < i, min (d i : ℤ) (r + 1) ≤ ∑ i with r < i, deg A i := sum_le_sum fun k hk => by
    have := h2 k (mem_filter.1 hk).2
    by_cases h : deg A k < r + 1
    · exact (min_le_left _ _).trans (this h)
    · exact (min_le_right _ _).trans (not_lt.1 h)
  have hS3 : ∑ i with i ≤ r, deg A i < ∑ i with i ≤ r, (d i : ℤ) :=
    sum_lt_sum (fun i _ => hA.le i) ⟨r, by simp, hlt⟩
  have := hEG r
  omega

theorem reach {d : Fin n → ℕ} (hd : Antitone d) (heven : Even (∑ i, d i))
    (hEG : ∀ r : Fin n, ∑ i with i ≤ r, (d i : ℤ) ≤ (r + 1) * r + ∑ i with r < i, min (d i : ℤ) (r + 1))
    (r : Fin n) (m : ℕ) : ∀ A, Sub d r A → ((d r : ℤ) - deg A r).toNat = m → ∃ A', Sub d r A' ∧ deg A' r = d r := by
  induction m using Nat.strong_induction_on with
  | _ m ih =>
    intro A hA hm
    rcases (hA.le r).lt_or_eq with h | h
    · obtain ⟨A', hA', hlt⟩ := improve hd heven hEG hA h
      exact ih _ (by omega) A' hA' rfl
    · exact ⟨A, hA, h⟩

/-- Q5385323, **Erdős–Gallai theorem**: a sequence `d 0 ≥ d 1 ≥ … ≥ d (n-1)` of natural numbers is the sequence of degrees
of a simple graph with `n` vertices iff its sum is even and, for every `k ≤ n`,
`∑_{i < k} d i ≤ k (k - 1) + ∑_{i ≥ k} min (d i) k`. -/
theorem erdos_gallai {n : ℕ} {d : Fin n → ℕ} (hd : Antitone d) :
    (∃ G : SimpleGraph (Fin n), ∀ _ : DecidableRel G.Adj, ∀ i, G.degree i = d i) ↔
      Even (∑ i, d i) ∧ ∀ k ≤ n, ∑ i with i.val < k, d i ≤ k * (k - 1) + ∑ i with k ≤ i.val, min (d i) k := by
  classical
  constructor
  · rintro ⟨G, hG⟩
    have hG := hG inferInstance
    constructor
    · simp only [← hG, G.sum_degrees_eq_twice_card_edges]; exact even_two_mul _
    · intro k hk
      have hdeg : ∀ i, d i = ∑ j, if G.Adj i j then 1 else 0 := fun i => by
        rw [← hG, ← SimpleGraph.card_neighborFinset_eq_degree, ← card_filter]; congr 1; ext; simp
      have hcard : #(univ.filter fun i : Fin n => i.val < k) = k := by
        rw [Fin.card_filter_val_lt]; exact min_eq_right hk
      have e1 : ∀ i, d i = ∑ j with j.val < k, (if G.Adj i j then 1 else 0) +
          ∑ j with k ≤ j.val, if G.Adj i j then 1 else 0 := fun i => by
        rw [hdeg, ← sum_filter_add_sum_filter_not univ (fun j : Fin n => j.val < k)]; simp only [not_lt]
      rw [sum_congr rfl fun i _ => e1 i, sum_add_distrib]
      refine add_le_add ?_ ?_
      · calc _ ≤ ∑ i : Fin n with i.val < k, (k - 1) := sum_le_sum fun i hi => ?_
          _ = k * (k - 1) := by rw [sum_const, hcard, smul_eq_mul]
        rw [← card_filter]
        calc _ ≤ #((univ.filter fun i : Fin n => i.val < k).erase i) := card_le_card fun j hj => by
                rw [mem_filter] at hj; exact mem_erase.2 ⟨(G.ne_of_adj hj.2).symm, hj.1⟩
          _ = k - 1 := by rw [card_erase_of_mem hi, hcard]
      · rw [sum_comm]
        refine sum_le_sum fun j _ => le_min ?_ ?_
        · rw [hdeg j]; simp only [G.adj_comm j]
          exact sum_le_sum_of_subset (filter_subset _ _)
        · rw [← card_filter]; exact (card_le_card (filter_subset _ _)).trans hcard.le
  · rintro ⟨heven, hEG⟩
    have hEG' : ∀ r : Fin n, ∑ i with i ≤ r, (d i : ℤ) ≤ (r + 1) * r + ∑ i with r < i, min (d i : ℤ) (r + 1) := by
      intro r
      have h := hEG (r + 1) r.2
      have e1 : (univ.filter fun i : Fin n => i.val < r.val + 1) = univ.filter fun i => i ≤ r := by
        ext i; simp only [mem_filter, mem_univ, true_and, Fin.le_def]; omega
      have e2 : (univ.filter fun i : Fin n => r.val + 1 ≤ i.val) = univ.filter fun i => r < i := by
        ext i; simp only [mem_filter, mem_univ, true_and, Fin.lt_def]; omega
      rw [e1, e2, Nat.add_sub_cancel] at h
      exact_mod_cast h
    have key : ∀ k, k ≤ n → ∃ A : Fin n → Fin n → ℤ, IsAdj A ∧ (∀ i, deg A i ≤ d i) ∧ (∀ i, i.val < k → deg A i = d i) ∧
        (∀ i j, k ≤ i.val → k ≤ j.val → A i j = 0) ∧ Even (∑ i, deg A i) := by
      intro k
      induction k with
      | zero =>
        intro _
        exact ⟨fun _ _ => 0, ⟨fun _ _ => rfl, fun _ => rfl, fun _ _ => .inl rfl⟩, fun i => by simp [deg], fun i hi => by omega,
          fun _ _ _ _ => rfl, by simp [deg]⟩
      | succ k ih =>
        intro hk
        obtain ⟨A, h1, h2, h3, h4, h5⟩ := ih (by omega)
        obtain ⟨A', hA', h⟩ := reach hd heven hEG' ⟨k, hk⟩ _ A
          ⟨h1, h2, fun i hi => h3 i hi, fun i j hi hj => h4 i j (le_of_lt hi) (le_of_lt hj), h5⟩ rfl
        refine ⟨A', hA'.adj, hA'.le, fun i hi => ?_, fun i j hi hj => hA'.indep i j hi hj, hA'.even⟩
        rcases (show i.val < k ∨ i.val = k by omega) with h' | h'
        · exact hA'.eq i h'
        · rw [show i = ⟨k, hk⟩ from Fin.ext h']; exact h
    obtain ⟨A, hA, -, h, -⟩ := key n le_rfl
    refine ⟨⟨fun i j => A i j = 1, ⟨fun i j h => by rw [hA.symm]; exact h⟩, ⟨fun i h => ?_⟩⟩, fun _ i => ?_⟩
    · rw [hA.irrefl] at h; exact zero_ne_one h
    · have := h i i.2
      have h2 : deg A i = ∑ j, if A i j = 1 then 1 else 0 := sum_congr rfl fun j _ => by
        rcases hA.zero_or_one i j with h | h <;> simp [h]
      rw [← sum_filter, sum_const, nsmul_one] at h2
      rw [h2] at this
      rw [← SimpleGraph.card_neighborFinset_eq_degree, ← (Nat.cast_inj (R := ℤ)).1 this]
      congr 1; ext j; simp

end Thousand.DegreeSequences
