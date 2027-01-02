import Sol.Enum
import Sol.Clear
import Sol.EI

namespace Emergence

open Finset

variable {n : ℕ}

theorem term_nonneg (D : ℕ) : 0 ≤ (D : ℝ) * Real.logb 2 D := by
  rcases Nat.eq_zero_or_pos D with h | h
  · simp [h]
  · exact mul_nonneg (by positivity) (Real.logb_nonneg (by norm_num) (by exact_mod_cast h))

theorem term_eq_zero_iff (D : ℕ) : (D : ℝ) * Real.logb 2 D = 0 ↔ D ≤ 1 := by
  rw [mul_eq_zero, Real.logb_eq_zero]
  constructor
  · rintro (h | h | h | h | h | h | h)
    · have : D = 0 := by exact_mod_cast h
      omega
    · norm_num at h
    · norm_num at h
    · norm_num at h
    · have : D = 0 := by exact_mod_cast h
      omega
    · have : D = 1 := by exact_mod_cast h
      omega
    · have : (0 : ℝ) ≤ D := by positivity
      linarith
  · intro h
    interval_cases D <;> simp

/-- Full score means: at least two blocks, and the macro map sends distinct blocks to
distinct blocks. -/
theorem eff_eq_one_iff (f p : Fin n → Fin n) :
    eff f p = 1 ↔ 2 ≤ #(blocks p) ∧ ∀ x y, p (f x) = p (f y) → p x = p y := by
  have hB : (∀ b, indeg f p b ≤ 1) ↔ ∀ x y, p (f x) = p (f y) → p x = p y := by
    simp only [indeg, Finset.card_le_one, Finset.mem_image, Finset.mem_filter, Finset.mem_univ,
      true_and]
    constructor
    · intro h x y hxy
      exact h (p (f y)) _ ⟨x, hxy, rfl⟩ _ ⟨y, rfl, rfl⟩
    · rintro h b _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩
      exact h x y (hx.trans hy.symm)
  rw [← hB]
  unfold eff EI
  set k := #(blocks p)
  by_cases hk : 2 ≤ k
  · have hkR : (2 : ℝ) ≤ k := by exact_mod_cast hk
    have hlog : 0 < Real.logb 2 k := Real.logb_pos (by norm_num) (by linarith)
    have hk0 : (k : ℝ) ≠ 0 := by positivity
    rw [div_eq_one_iff_eq hlog.ne', sub_eq_self, div_eq_zero_iff]
    simp only [hk0, or_false, hk, true_and]
    rw [Finset.sum_eq_zero_iff_of_nonneg (fun b _ => term_nonneg _)]
    constructor
    · intro h b; exact (term_eq_zero_iff _).mp (h b (Finset.mem_univ b))
    · intro h b _; exact (term_eq_zero_iff _).mpr (h b)
  · have : k = 0 ∨ k = 1 := by omega
    have h0 : Real.logb 2 (k : ℝ) = 0 := by rcases this with h | h <;> simp [h]
    simp [h0, hk]

theorem eff_le_one (f p : Fin n → Fin n) : eff f p ≤ 1 := by
  unfold eff EI
  set k := #(blocks p)
  have hS : 0 ≤ ∑ b, (indeg f p b : ℝ) * Real.logb 2 (indeg f p b) :=
    Finset.sum_nonneg (fun b _ => term_nonneg _)
  by_cases hk : 2 ≤ k
  · have hkR : (2 : ℝ) ≤ k := by exact_mod_cast hk
    have hlog : 0 < Real.logb 2 k := Real.logb_pos (by norm_num) (by linarith)
    rw [div_le_one hlog]
    have : 0 ≤ (∑ b, (indeg f p b : ℝ) * Real.logb 2 (indeg f p b)) / k :=
      div_nonneg hS (by positivity)
    linarith
  · have : k = 0 ∨ k = 1 := by omega
    have h0 : Real.logb 2 (k : ℝ) = 0 := by rcases this with h | h <;> simp [h]
    simp [h0]

theorem eff_id_lt_one_iff (f : Fin n → Fin n) (hn : 2 ≤ n) :
    eff f id < 1 ↔ ¬ Function.Bijective f := by
  rw [lt_iff_le_and_ne]
  simp only [eff_le_one, true_and, ne_eq, eff_eq_one_iff, blocks_id', id]
  simp only [hn, true_and]
  rw [Finite.injective_iff_bijective.symm]
  rfl

/-- Sizes of the images of the iterates stabilise within `n` steps, so `f` is injective
on the image of `f^[n]`. -/
theorem injOn_iterate_image (f : Fin n → Fin n) :
    ∀ x y, f (f^[n] x) = f (f^[n] y) → f^[n] x = f^[n] y := by
  classical
  let I : ℕ → Finset (Fin n) := fun j => univ.image (f^[j])
  have hstep : ∀ j, I (j + 1) = (I j).image f := by
    intro j
    simp only [I, Finset.image_image]
    congr 1
    funext x
    simp [Function.iterate_succ_apply']
  have hsub : ∀ j, I (j + 1) ⊆ I j := by
    intro j y hy
    simp only [I, Finset.mem_image, Finset.mem_univ, true_and] at hy ⊢
    obtain ⟨x, rfl⟩ := hy
    exact ⟨f x, by simp [Function.iterate_succ_apply]⟩
  have hstab : ∀ i, I (i + 1) = I i → ∀ j, i ≤ j → I (j + 1) = I j := by
    intro i hi j hij
    induction j, hij using Nat.le_induction with
    | base => exact hi
    | succ j _ ih => rw [hstep (j + 1), ih, ← hstep j, ih]
  have hdec : ∀ j, (∀ i < j, #(I (i + 1)) < #(I i)) → #(I j) + j ≤ n := by
    intro j
    induction j with
    | zero => intro _; simp [I]
    | succ j ih =>
      intro h
      have h1 := ih (fun i hi => h i (by omega))
      have h2 := h j (by omega)
      omega
  have hn : I (n + 1) = I n := by
    by_contra hne
    have : ∀ i < n + 1, #(I (i + 1)) < #(I i) := by
      intro i hi
      have hle := Finset.card_le_card (hsub i)
      rcases hle.eq_or_lt with heq | hlt
      · exact absurd (hstab i (Finset.eq_of_subset_of_card_le (hsub i) heq.ge) n (by omega)) hne
      · exact hlt
    have := hdec (n + 1) this
    omega
  have hcard : #((I n).image f) = #(I n) := by rw [← hstep, hn]
  have hinj := Finset.card_image_iff.mp hcard
  intro x y hxy
  exact hinj (by simp [I]) (by simp [I]) hxy

/-- Combinatorial core: a non-trivial exact coarse-graining with injective macro map
exists iff `f^[n]` is not constant. -/
theorem exists_perm_quotient_iff (f : Fin n → Fin n) (hpos : 0 < n) :
    (∃ p, Exact f p ∧ 2 ≤ #(blocks p) ∧ ∀ x y, p (f x) = p (f y) → p x = p y) ↔
      ¬ ∃ c, ∀ x, f^[n] x = c := by
  constructor
  · rintro ⟨p, -, h2, hinj⟩ ⟨c, hc⟩
    have hiter : ∀ j x y, p (f^[j] x) = p (f^[j] y) → p x = p y := by
      intro j
      induction j with
      | zero => intro x y h; simpa using h
      | succ j ih =>
        intro x y h
        rw [Function.iterate_succ_apply', Function.iterate_succ_apply'] at h
        exact ih x y (hinj _ _ h)
    have : #(blocks p) ≤ 1 := by
      rw [Finset.card_le_one]
      simp only [blocks, Finset.mem_image, Finset.mem_univ, true_and]
      rintro _ ⟨x, rfl⟩ _ ⟨y, rfl⟩
      exact hiter n x y (by rw [hc x, hc y])
    omega
  · intro h
    refine ⟨f^[n], ?_, ?_, ?_⟩
    · intro x y hxy
      rw [← Function.iterate_succ_apply, ← Function.iterate_succ_apply,
        Function.iterate_succ_apply', Function.iterate_succ_apply', hxy]
    · by_contra hlt
      have hle : #(blocks (f^[n])) ≤ 1 := by omega
      rw [Finset.card_le_one] at hle
      apply h
      refine ⟨f^[n] ⟨0, hpos⟩, fun x => hle _ ?_ _ ?_⟩ <;> simp [blocks]
    · intro x y hxy
      rw [← Function.iterate_succ_apply, ← Function.iterate_succ_apply,
        Function.iterate_succ_apply', Function.iterate_succ_apply'] at hxy
      exact injOn_iterate_image f x y hxy

/-- Characterisation of normalised emergence. -/
theorem normEmergent_iff (f : Fin n → Fin n) (hn : 2 ≤ n) :
    NormEmergent f ↔ ¬ Function.Bijective f ∧ ¬ ∃ c, ∀ x, f^[n] x = c := by
  unfold NormEmergent
  rw [eff_id_lt_one_iff f hn, ← exists_perm_quotient_iff f (by omega)]
  simp only [eff_eq_one_iff]

/-- `f^[n]` is constant: the functional graph is a tree hanging off one fixed point. -/
def EvConst (f : Fin n → Fin n) : Prop := ∃ c, ∀ x, f^[n] x = c

instance (f : Fin n → Fin n) : Decidable (EvConst f) := by unfold EvConst; infer_instance

theorem not_evConst_of_bijective (f : Fin n → Fin n) (hn : 2 ≤ n) (hb : Function.Bijective f) :
    ¬ EvConst f := by
  rintro ⟨c, hc⟩
  have hinj : Function.Injective (f^[n]) := hb.1.iterate n
  have := hinj ((hc ⟨0, by omega⟩).trans (hc ⟨1, by omega⟩).symm)
  simp at this

/-- Decidable form of `NormEmergent` for `n ≥ 2`. -/
def NormNat (f : Fin n → Fin n) : Prop := ¬ Function.Injective f ∧ ¬ EvConst f

instance (f : Fin n → Fin n) : Decidable (NormNat f) := by unfold NormNat; infer_instance

theorem normEmergent_iff_nat (f : Fin n → Fin n) (hn : 2 ≤ n) : NormEmergent f ↔ NormNat f := by
  rw [normEmergent_iff f hn, NormNat, EvConst, Finite.injective_iff_bijective]

theorem count_norm (n : ℕ) [NeZero n] (hn : 2 ≤ n) :
    count n NormEmergent = ∑ i ∈ range (n ^ n), if NormNat (dec n i) then 1 else 0 := by
  classical
  rw [← card_filter_map]
  unfold count
  congr 1
  ext f
  simp [normEmergent_iff_nat f hn]

/-- Kernel check of the formula `1 − 1/n − n!/nⁿ` for `n = 2 … 5`. -/
theorem normCountUpTo_5 : NormCountUpTo 5 := by
  intro n h2 h5
  interval_cases n
  · rw [count_norm 2 (by norm_num)]; decide +kernel
  · rw [count_norm 3 (by norm_num)]; decide +kernel
  · rw [count_norm 4 (by norm_num)]; decide +kernel
  · rw [count_norm 5 (by norm_num)]; decide +kernel

/-- Cayley's formula for rooted trees, in functional-graph form: the number of maps on
`n` points whose `n`-th iterate is constant is `n^(n-1)`. Not proved here. -/
def CayleyStatement : Prop :=
  ∀ n : ℕ, 1 ≤ n → count n EvConst = n ^ (n - 1)

/-- The count formula follows from Cayley's formula. -/
theorem normCount_of_cayley (hC : CayleyStatement) : NormCountStatement := by
  classical
  intro n hn
  have hc := hC n (by omega)
  unfold count at hc ⊢
  have hE : (univ.filter NormEmergent : Finset (Fin n → Fin n)) =
      (univ.filter fun f => ¬ EvConst f).filter fun f => ¬ Function.Bijective f := by
    ext f
    simp [normEmergent_iff f hn, EvConst, and_comm]
  have hB : ((univ.filter fun f : Fin n → Fin n => ¬ EvConst f).filter
      fun f => Function.Bijective f) = univ.filter fun f => Function.Bijective f := by
    ext f
    simp only [Finset.mem_filter, Finset.mem_univ, true_and, and_iff_right_iff_imp]
    exact not_evConst_of_bijective f hn
  have h1 := Finset.card_filter_add_card_filter_not
    (s := (univ : Finset (Fin n → Fin n))) (p := fun f => EvConst f)
  have h2 := Finset.card_filter_add_card_filter_not
    (s := (univ.filter fun f : Fin n → Fin n => ¬ EvConst f)) (p := fun f => Function.Bijective f)
  rw [hB, card_bijective] at h2
  have hu : (univ : Finset (Fin n → Fin n)).card = n ^ n := by simp
  rw [hE]
  have hc' : #(univ.filter fun f : Fin n → Fin n => EvConst f) = n ^ (n - 1) := by
    convert hc
  omega

end Emergence
