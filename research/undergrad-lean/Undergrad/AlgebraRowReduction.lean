import Mathlib

/-! # Row-reduced matrices (entry 4) -/

open Matrix

namespace Undergrad.RowReduction

variable {K : Type*} [Field K] {m n : ℕ}

/-- The first `k` columns of `B` are in reduced row echelon form, with `r` pivots, the pivot of row
`i < r` being in column `c i`. -/
structure Reduced (B : Matrix (Fin m) (Fin n) K) (k r : ℕ) (c : Fin m → Fin n) : Prop where
  zero : ∀ i j, r ≤ i.1 → j.1 < k → B i j = 0
  lt : ∀ i, i.1 < r → (c i).1 < k
  one : ∀ i, i.1 < r → B i (c i) = 1
  left : ∀ i j, i.1 < r → j < c i → B i j = 0
  col : ∀ i i', i.1 < r → i' ≠ i → B i' (c i) = 0
  mono : ∀ i i', i < i' → i'.1 < r → c i < c i'

theorem exists_pivot (B : Matrix (Fin m) (Fin n) K) (r : Fin m) (k : Fin n) (h : B r k ≠ 0) :
    ∃ g : GL (Fin m) K, (∀ j, (g • B) r j = B r j / B r k) ∧
      ∀ i ≠ r, ∀ j, (g • B) i j = B i j - B i k * (B r j / B r k) := by
  let u : Fin m → K := fun i => if i = r then (B r k)⁻¹ - 1 else -(B i k / B r k)
  let E : Matrix (Fin m) (Fin m) K := 1 + vecMulVec u (Pi.single r 1)
  have hE : E.det ≠ 0 := by
    have : E.det = (B r k)⁻¹ := by
      simp only [E, vecMulVec_eq Unit, det_one_add_replicateCol_mul_replicateRow]
      simp [u]
    rw [this]; exact inv_ne_zero h
  refine ⟨GeneralLinearGroup.mkOfDetNeZero E hE, ?_, ?_⟩
  all_goals
    have key : ∀ i j, (GeneralLinearGroup.mkOfDetNeZero E hE • B) i j = B i j + u i * B r j := by
      intro i j
      change (E * B) i j = _
      simp [E, Matrix.mul_apply, vecMulVec_apply, Pi.single_apply, Matrix.one_apply, add_mul,
        Finset.sum_add_distrib]
  · intro j; rw [key]; simp only [u, if_true]; field_simp; ring
  · intro i hi j; rw [key]; simp only [u, hi, if_false]; field_simp; ring

theorem exists_reduced (A : Matrix (Fin m) (Fin n) K) (c₀ : Fin m → Fin n) :
    ∀ k ≤ n, ∃ (g : GL (Fin m) K) (r : ℕ) (c : Fin m → Fin n), Reduced (g • A) k r c := by
  intro k
  induction k with
  | zero => exact fun _ => ⟨1, 0, c₀, ⟨by simp, by simp, by simp, by simp, by simp, by simp⟩⟩
  | succ k ih =>
    intro hk
    obtain ⟨g, r, c, h⟩ := ih (by omega)
    set B := g • A
    let κ : Fin n := ⟨k, hk⟩
    by_cases h0 : ∀ i : Fin m, r ≤ i.1 → B i κ = 0
    · refine ⟨g, r, c, ⟨fun i j hi hj => ?_, fun i hi => (h.lt i hi).trans (Nat.lt_succ_self k),
        h.one, h.left, h.col, h.mono⟩⟩
      rcases Nat.lt_succ_iff_lt_or_eq.1 hj with hj | hj
      · exact h.zero i j hi hj
      · rw [show j = κ from Fin.ext hj]; exact h0 i hi
    · push Not at h0
      obtain ⟨i₀, hi₀, hne⟩ := h0
      let ρ : Fin m := ⟨r, hi₀.trans_lt i₀.2⟩
      let B₁ : Matrix (Fin m) (Fin n) K := GeneralLinearGroup.swap K ρ i₀ • B
      have hB₁ : ∀ i j, B₁ i j = B (Equiv.swap ρ i₀ i) j := by
        intro i j
        change (Matrix.swap K ρ i₀ * B) i j = _
        by_cases h1 : i = ρ
        · subst h1; simp
        · by_cases h2 : i = i₀
          · subst h2; simp
          · rw [swap_mul_of_ne h1 h2, Equiv.swap_apply_of_ne_of_ne h1 h2]
      have hσ : ∀ i : Fin m, i.1 < r → Equiv.swap ρ i₀ i = i := fun i hi =>
        Equiv.swap_apply_of_ne_of_ne (fun h => by rw [h] at hi; exact lt_irrefl _ hi)
          (fun h => by rw [h] at hi; omega)
      have hσ' : ∀ i : Fin m, r ≤ i.1 → r ≤ (Equiv.swap ρ i₀ i).1 := fun i hi => by
        by_contra hlt
        rw [not_le] at hlt
        have := hσ _ hlt
        rw [Equiv.swap_apply_self] at this
        rw [← this] at hlt; omega
      have h1 : Reduced B₁ k r c := by
        refine ⟨fun i j hi hj => ?_, h.lt, fun i hi => ?_, fun i j hi hj => ?_, fun i i' hi hi' => ?_,
          h.mono⟩
        · rw [hB₁]; exact h.zero _ j (hσ' i hi) hj
        · rw [hB₁, hσ i hi]; exact h.one i hi
        · rw [hB₁, hσ i hi]; exact h.left i j hi hj
        · rw [hB₁]
          refine h.col i _ hi fun h2 => hi' ?_
          rw [← hσ i hi] at h2
          exact (Equiv.swap ρ i₀).injective h2
      have hp : B₁ ρ κ ≠ 0 := by rw [hB₁, Equiv.swap_apply_left]; exact hne
      obtain ⟨g', hr, hnr⟩ := exists_pivot B₁ ρ κ hp
      have hρ0 : ∀ j : Fin n, j.1 < k → B₁ ρ j = 0 := fun j hj => h1.zero ρ j le_rfl hj
      have hsame : ∀ (i : Fin m) (j : Fin n), j.1 < k → (g' • B₁) i j = B₁ i j := by
        intro i j hj
        by_cases hi : i = ρ
        · subst hi; rw [hr, hρ0 j hj, zero_div]
        · rw [hnr i hi, hρ0 j hj]; simp
      have hlt : ∀ i : Fin m, i.1 < r + 1 → i ≠ ρ → i.1 < r := fun i hi hne => by
        have : i.1 ≠ r := fun h => hne (Fin.ext h)
        omega
      refine ⟨g' * (GeneralLinearGroup.swap K ρ i₀ * g), r + 1, Function.update c ρ κ, ?_⟩
      rw [mul_smul, mul_smul]
      change Reduced (g' • B₁) _ _ _
      refine ⟨fun i j hi hj => ?_, fun i hi => ?_, fun i hi => ?_, fun i j hi hj => ?_,
        fun i i' hi hi' => ?_, fun i i' hi hi' => ?_⟩
      · rcases Nat.lt_succ_iff_lt_or_eq.1 hj with hj | hj
        · rw [hsame i j hj]; exact h1.zero i j (by omega) hj
        · rw [show j = κ from Fin.ext hj, hnr i (fun h => by rw [h] at hi; exact absurd hi (by simp [ρ])),
            div_self hp, mul_one, sub_self]
      · by_cases h2 : i = ρ
        · subst h2; simp [κ]
        · rw [Function.update_of_ne h2]; exact (h1.lt i (hlt i hi h2)).trans (Nat.lt_succ_self k)
      · by_cases h2 : i = ρ
        · subst h2; rw [Function.update_self, hr, div_self hp]
        · rw [Function.update_of_ne h2, hsame _ _ (h1.lt i (hlt i hi h2))]
          exact h1.one i (hlt i hi h2)
      · by_cases h2 : i = ρ
        · subst h2
          rw [Function.update_self] at hj
          rw [hsame _ _ hj]; exact hρ0 j hj
        · rw [Function.update_of_ne h2] at hj
          have h3 := h1.lt i (hlt i hi h2)
          rw [hsame _ _ (lt_trans hj h3)]
          exact h1.left i j (hlt i hi h2) hj
      · by_cases h2 : i = ρ
        · subst h2
          rw [Function.update_self, hnr i' hi', div_self hp, mul_one, sub_self]
        · rw [Function.update_of_ne h2, hsame _ _ (h1.lt i (hlt i hi h2))]
          exact h1.col i i' (hlt i hi h2) hi'
      · by_cases h2 : i' = ρ
        · subst h2
          rw [Function.update_self, Function.update_of_ne hi.ne]
          exact h1.lt i hi
        · have h3 := hlt i' hi' h2
          have h4 : i.1 < r := lt_trans hi h3
          rw [Function.update_of_ne h2, Function.update_of_ne (fun h => by
            rw [h] at h4; exact lt_irrefl _ h4)]
          exact h1.mono i i' hi h3

/-- **Entry 4, row-reduced matrices.** Over a field every matrix is row-equivalent (i.e. equivalent
under left multiplication by an invertible matrix) to a matrix in reduced row echelon form. -/
theorem exists_isReducedRowEchelon (A : Matrix (Fin m) (Fin n) K) :
    ∃ R : Matrix (Fin m) (Fin n) K, A.RowEquivalent R ∧ R.IsReducedRowEchelon := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · exact ⟨A, .refl A, ⟨fun _ _ _ j => j.elim0, fun _ j => j.elim0, fun _ _ j => j.elim0⟩⟩
  obtain ⟨g, r, c, h⟩ := exists_reduced A (fun _ => ⟨0, hn⟩) n le_rfl
  have hlead : ∀ i j, (g • A).IsLeadingEntry i j → i.1 < r ∧ j = c i := by
    intro i j hij
    have hi : i.1 < r := by
      by_contra hi
      exact hij.2 (h.zero i j (not_lt.1 hi) j.2)
    exact ⟨hi, hij.unique ⟨fun j' hj' => h.left i j' hi hj', by rw [h.one i hi]; exact one_ne_zero⟩⟩
  refine ⟨g • A, ⟨g, rfl⟩, ⟨fun i₁ i₂ hi j hj => ?_, fun i j hij => ?_, fun i₁ i₂ j hi hij => ?_⟩⟩
  · by_cases h2 : i₂.1 < r
    · have h1 : i₁.1 < r := lt_trans hi h2
      refine h.left i₂ j h2 (lt_of_le_of_lt ?_ (h.mono i₁ i₂ hi h2))
      by_contra hlt
      have := hj (c i₁) (not_le.1 hlt)
      rw [h.one i₁ h1] at this
      exact one_ne_zero this
    · exact h.zero i₂ j (not_lt.1 h2) j.2
  · obtain ⟨hi, rfl⟩ := hlead i j hij
    exact h.one i hi
  · obtain ⟨hi2, rfl⟩ := hlead i₂ j hij
    exact h.col i₂ i₁ hi2 hi.ne

theorem exists_dependency {A : Matrix (Fin m) (Fin n) K} (hA : A.IsReducedRowEchelon) {j : Fin n}
    (hj : ∀ i, ¬ A.IsLeadingEntry i j) :
    ∃ x : Fin n → K, (∀ l, j ≤ l → x l = 0) ∧ A *ᵥ x = A.col j := by
  classical
  have hc : ∀ i, ∃ y : Fin n → K, (∀ l, j ≤ l → y l = 0) ∧ A *ᵥ y = Pi.single i (A i j) := by
    intro i
    by_cases h : ∃ c < j, A.IsLeadingEntry i c
    · obtain ⟨c, hc, hl⟩ := h
      refine ⟨Pi.single c (A i j), fun l hl' => Pi.single_eq_of_ne (hc.trans_le hl').ne' _, ?_⟩
      ext i'
      rw [mulVec_single]
      by_cases hi : i' = i
      · subst hi; simp [hA.eq_one hl]
      · simp [hi, hA.eq_zero_of_ne_of_isLeadingEntry hi hl]
    · have h0 : A i j = 0 := by
        by_contra hne
        obtain ⟨c, hl⟩ := row_ne_zero_iff_exists_isLeadingEntry.1
          (fun h : A i = 0 => hne (congrFun h j))
        have h1 : c ≤ j := by
          by_contra hlt; exact hne (hl.1 j (not_le.1 hlt))
        rcases h1.lt_or_eq with h1 | rfl
        · exact h ⟨c, h1, hl⟩
        · exact hj i hl
      exact ⟨0, by simp, by simp [h0]⟩
  choose y hy1 hy2 using hc
  refine ⟨∑ i, y i, fun l hl => ?_, ?_⟩
  · rw [Finset.sum_apply]; exact Finset.sum_eq_zero fun i _ => hy1 i l hl
  · have h1 : A *ᵥ (∑ i, y i) = ∑ i, A *ᵥ y i := map_sum A.mulVecLin y Finset.univ
    rw [h1]; simp only [hy2]
    exact Finset.univ_sum_single (M := fun _ => K) (A.col j)

theorem col_eq_of_not_pivot {A B : Matrix (Fin m) (Fin n) K} (hA : A.IsReducedRowEchelon)
    (h : A.RowEquivalent B) {j : Fin n} (hlt : ∀ l < j, A.col l = B.col l)
    (hj : ∀ i, ¬ A.IsLeadingEntry i j) : A.col j = B.col j := by
  obtain ⟨g, rfl⟩ := h
  obtain ⟨x, hx, hAx⟩ := exists_dependency hA hj
  have h1 : (g • A) *ᵥ x = (g • A).col j := by
    change ((g : Matrix (Fin m) (Fin m) K) * A) *ᵥ x = _
    rw [← mulVec_mulVec, hAx]; rfl
  change A.col j = (g • A).col j
  rw [← h1, ← hAx]
  ext i
  change ∑ l, A i l * x l = ∑ l, (g • A) i l * x l
  refine Finset.sum_congr rfl fun l _ => ?_
  by_cases hl : l < j
  · rw [show A i l = (g • A) i l from congrFun (hlt l hl) i]
  · rw [hx l (not_lt.1 hl), mul_zero, mul_zero]

/-- **Entry 4, uniqueness.** Two row-equivalent matrices in reduced row echelon form are equal. -/
theorem isReducedRowEchelon_unique {A B : Matrix (Fin m) (Fin n) K} (hA : A.IsReducedRowEchelon)
    (hB : B.IsReducedRowEchelon) (h : A.RowEquivalent B) : A = B := by
  have key : ∀ j, A.col j = B.col j := by
    intro j
    induction j using WellFoundedLT.induction with
    | ind j ih =>
    by_cases h1 : ∃ i, A.IsLeadingEntry i j
    · by_cases h2 : ∃ i, B.IsLeadingEntry i j
      · obtain ⟨i, hi⟩ := h1
        obtain ⟨i', hi'⟩ := h2
        have e : ∀ i l, l < j → A i l = B i l := fun i l hl => congrFun (ih l hl) i
        have hii : i = i' := by
          rcases lt_trichotomy i i' with hlt | heq | hlt
          · refine absurd (hB.isRowEchelon hlt fun l hl => ?_) hi'.2
            rw [← e i l hl]; exact hi.1 l hl
          · exact heq
          · refine absurd (hA.isRowEchelon hlt fun l hl => ?_) hi.2
            rw [e i' l hl]; exact hi'.1 l hl
        subst hii
        ext a
        change A a j = B a j
        by_cases ha : a = i
        · subst ha; rw [hA.eq_one hi, hB.eq_one hi']
        · rw [hA.eq_zero_of_ne_of_isLeadingEntry ha hi, hB.eq_zero_of_ne_of_isLeadingEntry ha hi']
      · push Not at h2
        exact (col_eq_of_not_pivot hB h.symm (fun l hl => (ih l hl).symm) h2).symm
    · push Not at h1
      exact col_eq_of_not_pivot hA h ih h1
  ext i j
  exact congrFun (key j) i

/-! ### Row equivalence and sequences of elementary operations -/

/-- `B` is obtained from `A` by one elementary row operation: exchange of two rows, multiplication of a
row by a nonzero scalar, addition to a row of a multiple of another row. -/
inductive ElementaryStep (A : Matrix (Fin m) (Fin n) K) : Matrix (Fin m) (Fin n) K → Prop
  | swap (i j : Fin m) : ElementaryStep A (Matrix.swap K i j * A)
  | scale (i : Fin m) (c : Kˣ) : ElementaryStep A (rowScale i (c : K) * A)
  | add (i j : Fin m) (h : i ≠ j) (c : K) : ElementaryStep A (transvection i j c * A)

theorem reachable_diagonal (D : Fin m → K) (hD : ∀ i, D i ≠ 0) (A : Matrix (Fin m) (Fin n) K) :
    Relation.ReflTransGen ElementaryStep A (diagonal D * A) := by
  have key : ∀ s : Finset (Fin m), Relation.ReflTransGen ElementaryStep A
      (diagonal (fun i => if i ∈ s then D i else 1) * A) := by
    intro s
    induction s using Finset.induction_on with
    | empty => simpa using Relation.ReflTransGen.refl
    | insert a s ha ih =>
      refine ih.tail ?_
      have h : diagonal (fun i => if i ∈ insert a s then D i else 1) * A =
          rowScale a ((Units.mk0 (D a) (hD a) : Kˣ) : K) *
            (diagonal (fun i => if i ∈ s then D i else 1) * A) := by
        ext i j
        rw [rowScale_mul]
        by_cases hi : i = a
        · subst hi; simp [ha]
        · simp [hi]
      rw [h]; exact .scale _ _
  simpa using key Finset.univ

/-- **Entry 4, row operations.** Two matrices over a field are row-equivalent, in the sense that one is
obtained from the other by left multiplication by an invertible matrix, iff one passes from the first to
the second by finitely many elementary row operations. -/
theorem rowEquivalent_iff_elementarySteps (A B : Matrix (Fin m) (Fin n) K) :
    A.RowEquivalent B ↔ Relation.ReflTransGen ElementaryStep A B := by
  constructor
  · rintro ⟨g, rfl⟩
    have hg : (g : Matrix (Fin m) (Fin m) K).det ≠ 0 :=
      ((Matrix.isUnit_iff_isUnit_det _).1 g.isUnit).ne_zero
    change Relation.ReflTransGen ElementaryStep A ((g : Matrix (Fin m) (Fin m) K) * A)
    generalize (g : Matrix (Fin m) (Fin m) K) = M at hg
    revert A
    refine diagonal_transvection_induction_of_det_ne_zero
      (fun M => ∀ A : Matrix (Fin m) (Fin n) K, Relation.ReflTransGen ElementaryStep A (M * A))
      M hg (fun D hD A => ?_) (fun t A => ?_) (fun X Y _ _ hX hY A => ?_)
    · rw [det_diagonal, Finset.prod_ne_zero_iff] at hD
      exact reachable_diagonal D (fun i => hD i (Finset.mem_univ i)) A
    · exact .single (.add t.i t.j t.hij t.c)
    · rw [Matrix.mul_assoc]; exact (hY A).trans (hX _)
  · intro h
    induction h with
    | refl => exact .refl A
    | tail _ h ih =>
      refine ih.trans ?_
      cases h with
      | swap i j => exact rowEquivalent_swap _ i j
      | scale i c => exact rowEquivalent_rowScale _ i c
      | add i j h c => exact rowEquivalent_transvection _ i j h c

end Undergrad.RowReduction
