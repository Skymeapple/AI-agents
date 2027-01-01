import Mathlib.Combinatorics.Hall.Basic
import Mathlib.Data.Nat.Choose.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic

/-! # Baranyai's theorem

The proof is that of Brouwer and Schrijver: the partitions are built vertex by vertex; Hall's theorem tells to which part
the new vertex is added. -/

namespace Thousand.Baranyai

open Finset

variable {n m M : ℕ}

/-- The part `j` of the partition `i`, restricted to the first `l` vertices. -/
def part (a : Fin M → Fin n → Fin m) (l : ℕ) (i : Fin M) (j : Fin m) : Finset (Fin n) := {x | x.val < l ∧ a i x = j}

/-- How often a set with `s` of the first `l` vertices has to occur. -/
def mult (n r l s : ℕ) : ℕ := if s ≤ r then (n - l).choose (r - s) else 0

/-- How often the vertex `l` has to be added to a set with `s` elements. -/
def adds (n r l s : ℕ) : ℕ := if s < r then (n - l - 1).choose (r - s - 1) else 0

theorem mult_mul {r l s : ℕ} (hl : l < n) : mult n r l s * (r - s) = (n - l) * adds n r l s := by
  unfold mult adds
  rcases lt_trichotomy s r with h | rfl | h
  · rw [if_pos h.le, if_pos h]
    obtain ⟨p, hp⟩ : ∃ p, n - l = p + 1 := ⟨n - l - 1, by omega⟩
    obtain ⟨q, hq⟩ : ∃ q, r - s = q + 1 := ⟨r - s - 1, by omega⟩
    rw [hp, hq]; exact (Nat.add_one_mul_choose_eq p q).symm
  · simp
  · rw [if_neg (by omega), if_neg (by omega)]; simp

theorem mult_split {r l s : ℕ} (hl : l < n) : mult n r l s = adds n r l s + mult n r (l + 1) s := by
  unfold mult adds
  rcases lt_trichotomy s r with h | rfl | h
  · rw [if_pos h.le, if_pos h, if_pos h.le]
    obtain ⟨p, hp⟩ : ∃ p, n - l = p + 1 := ⟨n - l - 1, by omega⟩
    obtain ⟨q, hq⟩ : ∃ q, r - s = q + 1 := ⟨r - s - 1, by omega⟩
    rw [hp, hq, show n - (l + 1) = p by omega]; exact Nat.choose_succ_succ p q
  · simp
  · rw [if_neg (by omega), if_neg (by omega), if_neg (by omega)]

theorem mult_succ {r l s : ℕ} : mult n r (l + 1) (s + 1) = adds n r l s := by
  unfold mult adds
  rw [Nat.sub_sub, Nat.sub_sub]; rfl

theorem sum_card_part (a : Fin M → Fin n → Fin m) {l : ℕ} (hl : l ≤ n) (i : Fin M) : ∑ j, #(part a l i j) = l := by
  have h := card_eq_sum_card_fiberwise (f := a i) (s := ({x | x.val < l} : Finset (Fin n))) (t := univ) fun _ _ => mem_univ _
  rw [Fin.card_filter_val_lt, min_eq_right hl] at h
  conv_rhs => rw [h]
  refine sum_congr rfl fun j _ => ?_
  rw [filter_filter]; rfl

/-- One step: a part of each partition is chosen for the vertex `l`. -/
theorem choose_parts {r l : ℕ} (hn : r * m = n) (hl : l < n) (a : Fin M → Fin n → Fin m)
    (ha : ∀ S : Finset (Fin n), (∀ x ∈ S, x.val < l) → #{p : Fin M × Fin m | part a l p.1 p.2 = S} = mult n r l #S) :
    ∃ c : Fin M → Fin m, ∀ S : Finset (Fin n), (∀ x ∈ S, x.val < l) → #{i | part a l i (c i) = S} = adds n r l #S := by
  have hsub : ∀ i j, ∀ x ∈ part a l i j, x.val < l := fun i j x hx => (mem_filter.1 hx).2.1
  have hcard : ∀ i j, #(part a l i j) ≤ r := by
    intro i j
    by_contra h
    have h1 := ha _ (hsub i j)
    rw [mult, if_neg h, card_eq_zero, filter_eq_empty_iff] at h1
    exact h1 (mem_univ (i, j)) rfl
  -- the sets that occur in the partitions `J`
  let N : Finset (Fin M) → Finset (Finset (Fin n)) := fun J => J.biUnion fun i => univ.image (part a l i)
  have hN : ∀ J S, S ∈ N J ↔ ∃ i ∈ J, ∃ j, part a l i j = S := by intro J S; simp [N]
  have h1 : ∀ J : Finset (Fin M), (n - l) * #J = ∑ p ∈ J ×ˢ (univ : Finset (Fin m)), (r - #(part a l p.1 p.2)) := by
    intro J
    rw [sum_product, mul_comm, ← smul_eq_mul, ← sum_const]
    refine sum_congr rfl fun i _ => ?_
    have h2 := sum_card_part a hl.le i
    have h3 : ∑ j, (r - #(part a l i j)) + ∑ j, #(part a l i j) = r * m := by
      rw [← sum_add_distrib, sum_congr rfl fun j _ => Nat.sub_add_cancel (hcard i j)]; simp [mul_comm]
    have h4 : ∑ j, (r - #(part a l i j)) = n - l := by omega
    exact h4.symm
  have h2 : ∀ J : Finset (Fin M), (n - l) * ∑ S ∈ N J, adds n r l #S =
      ∑ p : Fin M × Fin m with part a l p.1 p.2 ∈ N J, (r - #(part a l p.1 p.2)) := by
    intro J
    rw [mul_sum, ← sum_fiberwise_of_maps_to (t := N J) (g := fun p : Fin M × Fin m => part a l p.1 p.2)
      (fun p hp => (mem_filter.1 hp).2)]
    refine sum_congr rfl fun S hS => ?_
    obtain ⟨i, -, j, hij⟩ := (hN J S).1 hS
    rw [← mult_mul hl, ← ha S (hij ▸ hsub i j), filter_filter, sum_congr rfl fun p hp => by rw [(mem_filter.1 hp).2.2],
      sum_const, smul_eq_mul]
    congr 2; ext p
    simp only [mem_filter, mem_univ, true_and]
    exact ⟨fun h => ⟨h ▸ hS, h⟩, fun h => h.2⟩
  have hpos : 0 < n - l := by omega
  let t : Fin M → Finset (Σ S : Finset (Fin n), Fin (adds n r l #S)) := fun i => (univ.image (part a l i)).sigma fun _ => univ
  have ht : ∀ J : Finset (Fin M), #(J.biUnion t) = ∑ S ∈ N J, adds n r l #S := by
    intro J
    have : J.biUnion t = (N J).sigma fun _ => univ := by
      ext ⟨S, q⟩; simp [t, N]
    rw [this, card_sigma]; simp
  obtain ⟨f, hf, hf'⟩ := (all_card_le_biUnion_card_iff_exists_injective t).1 (by
    intro J
    refine Nat.le_of_mul_le_mul_left ?_ hpos
    rw [ht, h1, h2]
    refine sum_le_sum_of_subset fun p hp => ?_
    rw [mem_filter]
    exact ⟨mem_univ _, (hN _ _).2 ⟨p.1, (mem_product.1 hp).1, p.2, rfl⟩⟩)
  have hf1 : ∀ i, ∃ j, part a l i j = (f i).1 := fun i => by
    have := (mem_sigma.1 (hf' i)).1; simpa using this
  choose c hc using hf1
  refine ⟨c, fun S hS => ?_⟩
  simp only [hc]
  -- all places are used
  have htot : #((univ : Finset (Fin M)).biUnion t) = M := by
    refine Nat.eq_of_mul_eq_mul_left hpos ?_
    rw [ht, h2]
    have := h1 univ
    rw [card_univ, Fintype.card_fin] at this
    rw [this]
    refine sum_congr ?_ fun _ _ => rfl
    ext p
    simp only [mem_filter, mem_univ, true_and, mem_product, iff_true, and_self]
    exact (hN _ _).2 ⟨p.1, mem_univ _, p.2, rfl⟩
  have himg : univ.image f = (univ : Finset (Fin M)).biUnion t := by
    refine eq_of_subset_of_card_le (fun x hx => ?_) ?_
    · obtain ⟨i, -, rfl⟩ := mem_image.1 hx
      exact mem_biUnion.2 ⟨i, mem_univ _, hf' i⟩
    · rw [htot, card_image_of_injective _ hf]; simp
  by_cases hSN : S ∈ N univ
  · have : ({i | (f i).1 = S} : Finset (Fin M)).image f = ({S} : Finset (Finset (Fin n))).sigma fun _ => univ := by
      ext ⟨S', q⟩
      constructor
      · intro h
        obtain ⟨i, hi, e⟩ := mem_image.1 h
        have := (mem_filter.1 hi).2
        rw [e] at this
        simpa using this
      · intro h
        have h' : S' = S := by simpa using h
        subst h'
        have : (⟨S', q⟩ : Σ S : Finset (Fin n), Fin (adds n r l #S)) ∈ univ.image f := by
          rw [himg]
          obtain ⟨i, -, j, hij⟩ := (hN _ _).1 hSN
          exact mem_biUnion.2 ⟨i, mem_univ _, mem_sigma.2 ⟨mem_image.2 ⟨j, mem_univ _, hij⟩, mem_univ _⟩⟩
        obtain ⟨i, -, e⟩ := mem_image.1 this
        exact mem_image.2 ⟨i, mem_filter.2 ⟨mem_univ _, by rw [e]⟩, e⟩
    rw [← card_image_of_injective _ hf, this, card_sigma]; simp
  · have h3 : mult n r l #S = 0 := by
      rw [← ha S hS, card_eq_zero, filter_eq_empty_iff]
      exact fun p _ h => hSN ((hN _ _).2 ⟨p.1, mem_univ _, p.2, h⟩)
    have h4 := mult_split (r := r) (s := #S) hl
    have h5 : adds n r l #S = 0 := by omega
    rw [h5, card_eq_zero, filter_eq_empty_iff]
    exact fun i _ h => hSN ((hN _ _).2 ⟨i, mem_univ _, c i, (hc i).trans h⟩)

theorem exists_assignment {r : ℕ} (hr : 0 < r) (hn : r * m = n) (l : ℕ) (hl : l ≤ n) :
    ∃ a : Fin ((n - 1).choose (r - 1)) → Fin n → Fin m, ∀ S : Finset (Fin n), (∀ x ∈ S, x.val < l) →
      #{p : Fin ((n - 1).choose (r - 1)) × Fin m | part a l p.1 p.2 = S} = mult n r l #S := by
  induction l with
  | zero =>
    have hm : 0 < n → 0 < m := fun h => Nat.pos_of_ne_zero (by rintro rfl; omega)
    refine ⟨fun _ x => ⟨0, hm x.pos⟩, fun S hS => ?_⟩
    obtain rfl : S = ∅ := eq_empty_of_forall_notMem fun x hx => absurd (hS x hx) (Nat.not_lt_zero _)
    have h1 : ∀ i j, part (fun (_ : Fin ((n - 1).choose (r - 1))) (x : Fin n) => (⟨0, hm x.pos⟩ : Fin m)) 0 i j = ∅ :=
      fun i j => by simp [part]
    simp only [h1, filter_true, card_univ, Fintype.card_prod, Fintype.card_fin, mult, card_empty, Nat.zero_le, if_true, Nat.sub_zero]
    refine Nat.eq_of_mul_eq_mul_right hr ?_
    rcases Nat.eq_zero_or_pos n with h0 | h0
    · have hm0 : m = 0 := by subst h0; exact (Nat.mul_eq_zero.1 hn).resolve_left hr.ne'
      subst h0; rw [hm0, Nat.choose_eq_zero_of_lt hr]; simp
    · obtain ⟨p, rfl⟩ : ∃ p, n = p + 1 := ⟨n - 1, by omega⟩
      obtain ⟨q, rfl⟩ : ∃ q, r = q + 1 := ⟨r - 1, by omega⟩
      have := Nat.add_one_mul_choose_eq p q
      simp only [Nat.add_sub_cancel]
      rw [← this, ← hn]; ring
  | succ l ih =>
    obtain ⟨a, ha⟩ := ih (by omega)
    obtain ⟨c, hc⟩ := choose_parts hn (show l < n by omega) a ha
    let v : Fin n := ⟨l, by omega⟩
    have hvp : ∀ i j, v ∉ part a l i j := fun i j h => lt_irrefl l (mem_filter.1 h).2.1
    let a' : Fin ((n - 1).choose (r - 1)) → Fin n → Fin m := fun i x => if x = v then c i else a i x
    have hp : ∀ i j, part a' (l + 1) i j = if j = c i then insert v (part a l i j) else part a l i j := by
      intro i j
      ext x
      have hx : x = v ∨ x ≠ v ∧ (x.val < l + 1 ↔ x.val < l) := by
        by_cases h : x = v
        · exact .inl h
        · have : x.val ≠ l := fun h' => h (Fin.ext h')
          exact .inr ⟨h, by omega⟩
      rcases hx with rfl | ⟨hx, hx'⟩
      · have h1 : v ∈ part a' (l + 1) i j ↔ c i = j := by simp [part, a', v]
        rw [h1]
        split_ifs with h
        · simp [h]
        · simp [hvp, Ne.symm h]
      · have h1 : x ∈ part a' (l + 1) i j ↔ x ∈ part a l i j := by
          rw [part, part, mem_filter, mem_filter, hx']; simp [a', hx]
        rw [h1]; split_ifs <;> simp [hx]
    refine ⟨a', fun S hS => ?_⟩
    simp only [hp]
    by_cases hv : v ∈ S
    · have hS' : ∀ x ∈ S.erase v, x.val < l := fun x hx => by
        have h1 := hS x (mem_of_mem_erase hx)
        have h2 : x.val ≠ l := fun h => ne_of_mem_erase hx (Fin.ext h)
        omega
      rw [← card_erase_add_one hv, mult_succ, ← hc _ hS', ← card_image_of_injective (f := fun i => (i, c i)) _ fun i j h => (Prod.mk.inj h).1]
      congr 1; ext ⟨i, j⟩
      simp only [mem_filter, mem_univ, true_and, mem_image, Prod.mk.injEq]
      constructor
      · intro h
        split_ifs at h with hj
        · subst hj
          exact ⟨i, by rw [← h, erase_insert (hvp _ _)], rfl, rfl⟩
        · rw [← h] at hv; exact absurd hv (hvp _ _)
      · rintro ⟨i', h, rfl, rfl⟩
        rw [if_pos rfl, h, insert_erase hv]
    · have hS' : ∀ x ∈ S, x.val < l := fun x hx => by
        have h1 := hS x hx
        have h2 : x.val ≠ l := fun h => hv (by rwa [show v = x from Fin.ext h.symm])
        omega
      have h1 := ha S hS'
      rw [mult_split (by omega), ← hc S hS'] at h1
      have h2 : #{p : Fin ((n - 1).choose (r - 1)) × Fin m | part a l p.1 p.2 = S} =
          #{i | part a l i (c i) = S} + #{p : Fin ((n - 1).choose (r - 1)) × Fin m |
            (if p.2 = c p.1 then insert v (part a l p.1 p.2) else part a l p.1 p.2) = S} := by
        rw [← card_image_of_injective (f := fun i => (i, c i)) _ fun i j h => (Prod.mk.inj h).1, ← card_union_of_disjoint]
        · congr 1; ext ⟨i, j⟩
          simp only [mem_filter, mem_univ, true_and, mem_image, Prod.mk.injEq, mem_union]
          constructor
          · intro h
            by_cases hj : j = c i
            · subst hj; exact .inl ⟨i, h, rfl, rfl⟩
            · right; rw [if_neg hj]; exact h
          · rintro (⟨i', h, rfl, rfl⟩ | h)
            · exact h
            · split_ifs at h with hj
              · rw [← h] at hv; exact absurd (mem_insert_self _ _) hv
              · exact h
        · rw [disjoint_left]
          rintro _ h h'
          obtain ⟨i, -, rfl⟩ := mem_image.1 h
          rw [mem_filter, if_pos rfl] at h'
          rw [← h'.2] at hv; exact hv (mem_insert_self _ _)
      omega

/-- Q790236, **Baranyai's theorem**: if `r ≥ 1` divides `n` then the `r`-element subsets of an `n`-element set can be
divided into classes (there are `(n-1).choose (r-1)` of them) such that each class is a partition of the set into
`r`-element subsets. -/
theorem baranyai {r n : ℕ} (hr : 0 < r) (h : r ∣ n) :
    ∃ P : Fin ((n - 1).choose (r - 1)) → Finset (Finset (Fin n)),
      (∀ i, ∀ S ∈ P i, #S = r) ∧ (∀ i x, ∃! S, S ∈ P i ∧ x ∈ S) ∧ ∀ S : Finset (Fin n), #S = r → ∃! i, S ∈ P i := by
  obtain ⟨m, rfl⟩ := h
  obtain ⟨a, ha⟩ := exists_assignment hr rfl (r * m) le_rfl
  have ha : ∀ S, #{p : Fin ((r * m - 1).choose (r - 1)) × Fin m | part a (r * m) p.1 p.2 = S} = if #S = r then 1 else 0 := by
    intro S
    rw [ha S fun x _ => x.2, mult, Nat.sub_self]
    rcases lt_trichotomy #S r with h | h | h
    · rw [if_pos h.le, if_neg h.ne, Nat.choose_eq_zero_of_lt (by omega)]
    · simp [h]
    · rw [if_neg (by omega), if_neg h.ne']
  have hmem : ∀ i x j, x ∈ part a (r * m) i j ↔ a i x = j := fun i x j => by simp [part]
  refine ⟨fun i => univ.image (part a (r * m) i), fun i S hS => ?_, fun i x => ?_, fun S hS => ?_⟩
  · obtain ⟨j, -, rfl⟩ := mem_image.1 hS
    by_contra h
    have := ha (part a (r * m) i j)
    rw [if_neg h, card_eq_zero, filter_eq_empty_iff] at this
    exact this (mem_univ (i, j)) rfl
  · refine ⟨part a (r * m) i (a i x), ⟨mem_image_of_mem _ (mem_univ _), (hmem _ _ _).2 rfl⟩, ?_⟩
    rintro S ⟨hS, hx⟩
    obtain ⟨j, -, rfl⟩ := mem_image.1 hS
    rw [(hmem _ _ _).1 hx]
  · have := ha S
    rw [if_pos hS, card_eq_one] at this
    obtain ⟨⟨i, j⟩, hij⟩ := this
    have h1 : ∀ p : Fin ((r * m - 1).choose (r - 1)) × Fin m, part a (r * m) p.1 p.2 = S ↔ p = (i, j) := fun p => by
      have := Finset.ext_iff.1 hij p; simpa using this
    refine ⟨i, mem_image.2 ⟨j, mem_univ _, (h1 (i, j)).2 rfl⟩, fun i' hi' => ?_⟩
    obtain ⟨j', -, e⟩ := mem_image.1 hi'
    exact (Prod.mk.inj ((h1 (i', j')).1 e)).1

end Thousand.Baranyai
