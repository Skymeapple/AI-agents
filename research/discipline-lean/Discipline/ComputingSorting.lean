import Mathlib

/-! # The comparison sorting bound (71) -/

namespace Discipline.Sorting

open Equiv

/-- A deterministic comparison sort for `n` items: it asks questions `a i ≤ a j`, may choose the next
question according to the earlier answers, and finally announces the order in which to list the items.
It has no other access to the keys. -/
inductive Sorter (n : ℕ)
  | done (σ : Perm (Fin n))
  | compare (i j : Fin n) (yes no : Sorter n)

namespace Sorter

variable {n : ℕ} {α : Type*} [LinearOrder α]

/-- The order announced on the keys `a`. -/
def run (a : Fin n → α) : Sorter n → Perm (Fin n)
  | done σ => σ
  | compare i j yes no => if a i ≤ a j then yes.run a else no.run a

/-- The number of comparisons made on the keys `a`. -/
def cost (a : Fin n → α) : Sorter n → ℕ
  | done _ => 0
  | compare i j yes no => 1 + if a i ≤ a j then yes.cost a else no.cost a

/-- The sorter is correct: for all natural-number keys, the announced order lists them increasingly. -/
def Correct (t : Sorter n) : Prop := ∀ a : Fin n → ℕ, Monotone (a ∘ t.run a)

/-- With at most `k` comparisons on each input of `X`, at most `2 ^ k` different answers occur. -/
theorem card_answers_le (t : Sorter n) : ∀ (k : ℕ) (X : Finset (Fin n → α)),
    (∀ a ∈ X, t.cost a ≤ k) → (X.image fun a => t.run a).card ≤ 2 ^ k := by
  classical
  induction t with
  | done σ =>
    intro k X _
    refine le_trans (Finset.card_le_one.2 ?_) Nat.one_le_two_pow
    simp [run]
  | compare i j yes no hy hn =>
    intro k X hX
    rcases k with _ | k
    · have : X = ∅ := Finset.eq_empty_of_forall_notMem fun a ha => by
        have := hX a ha; simp [cost] at this
      simp [this]
    · have h1 := hy k (X.filter fun a => a i ≤ a j) fun a ha => by
        rw [Finset.mem_filter] at ha
        have := hX a ha.1
        simp only [cost, if_pos ha.2] at this; omega
      have h2 := hn k (X.filter fun a => ¬ a i ≤ a j) fun a ha => by
        rw [Finset.mem_filter] at ha
        have := hX a ha.1
        simp only [cost, if_neg ha.2] at this; omega
      have h3 : (X.image fun a => (compare i j yes no).run a) ⊆
          ((X.filter fun a => a i ≤ a j).image fun a => yes.run a) ∪
          ((X.filter fun a => ¬ a i ≤ a j).image fun a => no.run a) := by
        intro σ hσ
        obtain ⟨a, ha, rfl⟩ := Finset.mem_image.1 hσ
        by_cases h : a i ≤ a j
        · exact Finset.mem_union_left _ (Finset.mem_image.2
            ⟨a, Finset.mem_filter.2 ⟨ha, h⟩, by simp [run, h]⟩)
        · exact Finset.mem_union_right _ (Finset.mem_image.2
            ⟨a, Finset.mem_filter.2 ⟨ha, h⟩, by simp only [run, if_neg h]⟩)
      calc _ ≤ _ := Finset.card_le_card h3
        _ ≤ _ := Finset.card_union_le _ _
        _ ≤ 2 ^ k + 2 ^ k := add_le_add h1 h2
        _ = 2 ^ (k + 1) := by ring

/-- On the keys given by a permutation, a correct sorter must answer with its inverse. -/
theorem run_perm {t : Sorter n} (ht : t.Correct) (τ : Perm (Fin n)) :
    t.run (fun i => (τ i : ℕ)) = τ⁻¹ := by
  have h := ht fun i => (τ i : ℕ)
  set σ := t.run fun i => (τ i : ℕ)
  have hm : StrictMono (σ.trans τ) := by
    refine Monotone.strictMono_of_injective (fun i j hij => ?_) (σ.trans τ).injective
    exact Fin.le_def.2 (h hij)
  have h1 : ∀ i, τ (σ i) = i := fun i => by
    have := congrFun (Subsingleton.elim (hm.orderIsoOfSurjective _ (σ.trans τ).surjective)
      (OrderIso.refl (Fin n)) ▸ rfl : ⇑(hm.orderIsoOfSurjective _ (σ.trans τ).surjective) =
        ⇑(OrderIso.refl (Fin n))) i
    simpa using this
  ext i
  rw [Perm.eq_inv_iff_eq.2 (h1 i)]

/-- Entry 71, **comparison sorting bound**: every correct comparison sort of `n` items makes at least
`log₂ (n!)` comparisons on some input, and the input can be taken to have distinct keys. -/
theorem exists_log_factorial_le_cost {t : Sorter n} (ht : t.Correct) :
    ∃ a : Fin n → ℕ, Function.Injective a ∧ Real.logb 2 (n.factorial : ℝ) ≤ t.cost a := by
  classical
  let key : Perm (Fin n) → Fin n → ℕ := fun τ i => (τ i : ℕ)
  let X : Finset (Fin n → ℕ) := Finset.univ.image key
  obtain ⟨a, ha, hmax⟩ := X.exists_max_image (fun a => t.cost a) ⟨key 1, by simp [X]⟩
  obtain ⟨τ, -, rfl⟩ := Finset.mem_image.1 ha
  refine ⟨key τ, fun i j h => τ.injective (Fin.ext h), ?_⟩
  have h1 := card_answers_le t _ X hmax
  have h2 : (X.image fun a => t.run a) = Finset.univ := by
    refine Finset.eq_univ_of_forall fun σ => Finset.mem_image.2
      ⟨key σ⁻¹, Finset.mem_image_of_mem _ (Finset.mem_univ _), ?_⟩
    rw [run_perm ht, inv_inv]
  rw [h2, Finset.card_univ, Fintype.card_perm, Fintype.card_fin] at h1
  rw [Real.logb_le_iff_le_rpow (by norm_num) (by exact_mod_cast n.factorial_pos), Real.rpow_natCast]
  exact_mod_cast h1

/-- Correct sorters exist, here for two items. -/
example : (compare 0 1 (done 1) (done (swap 0 1)) : Sorter 2).Correct := by
  intro a i j hij
  by_cases h : a 0 ≤ a 1
  · fin_cases i <;> fin_cases j <;> simp_all [run]
  · have := (not_le.1 h).le
    have e : run a (compare 0 1 (done 1) (done (swap 0 1))) = swap 0 1 := by
      simp only [run, if_neg h]
    rw [e]
    fin_cases i <;> fin_cases j <;> simp_all

end Sorter

end Discipline.Sorting
