import Mathlib.SetTheory.Cardinal.Pigeonhole
import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Tactic

/-! # The Erdős–Dushnik–Miller theorem -/

open Cardinal Set

universe u

namespace Thousand.Logic3ErdosDushnikMiller

variable {V : Type u} (G : SimpleGraph V)

/-- If there is no infinite clique, every set of `κ` vertices has a subset of `κ` vertices in which all degrees are
smaller than `κ`. -/
theorem exists_small_degree (hG : ¬∃ S, G.IsClique S ∧ S.Infinite) {κ : Cardinal.{u}} (X : Set V)
    (hX : #X = κ) : ∃ Y ⊆ X, #Y = κ ∧ ∀ y ∈ Y, #(G.neighborSet y ∩ Y : Set V) < κ := by
  classical
  by_contra! hno
  have hstep (Y : {Y : Set V // Y ⊆ X ∧ #Y = κ}) : ∃ y ∈ Y.1, κ ≤ #(G.neighborSet y ∩ Y.1 : Set V) :=
    hno Y.1 Y.2.1 Y.2.2
  choose p hp hpκ using hstep
  let next : {Y : Set V // Y ⊆ X ∧ #Y = κ} → {Y : Set V // Y ⊆ X ∧ #Y = κ} := fun Y =>
    ⟨G.neighborSet (p Y) ∩ Y.1, inter_subset_right.trans Y.2.1,
      ((mk_le_mk_of_subset inter_subset_right).trans_eq Y.2.2).antisymm (hpκ Y)⟩
  let Y : ℕ → {Y : Set V // Y ⊆ X ∧ #Y = κ} := fun n => next^[n] ⟨X, Subset.rfl, hX⟩
  have hY (n) : Y (n + 1) = next (Y n) := Function.iterate_succ_apply' _ _ _
  have hanti (m k) : (Y (m + 1 + k)).1 ⊆ (Y (m + 1)).1 := by
    induction k with
    | zero => exact Subset.rfl
    | succ k ih => rw [← add_assoc, hY]; exact inter_subset_right.trans ih
  have hadj (m n) (h : m < n) : G.Adj (p (Y m)) (p (Y n)) := by
    obtain ⟨k, rfl⟩ := Nat.exists_eq_add_of_le h
    have h1 := hanti m k (hp _)
    rw [hY] at h1
    exact h1.1
  have hadj' (m n) (h : m ≠ n) : G.Adj (p (Y m)) (p (Y n)) := by
    rcases lt_or_gt_of_ne h with h | h
    · exact hadj m n h
    · exact (hadj n m h).symm
  refine hG ⟨range fun n => p (Y n), ?_, infinite_range_of_injective fun m n h => ?_⟩
  · rintro _ ⟨m, rfl⟩ _ ⟨n, rfl⟩ hmn
    exact hadj' m n fun h => hmn (h ▸ rfl)
  · by_contra hne
    exact (hadj' m n hne).ne h

/-- The theorem for regular cardinals. -/
theorem regular (hG : ¬∃ S, G.IsClique S ∧ S.Infinite) {κ : Cardinal.{u}} (hκ : κ.IsRegular) (X : Set V)
    (hX : #X = κ) : ∃ I ⊆ X, G.IsIndepSet I ∧ #I = κ := by
  obtain ⟨Y, hYX, hY, hdeg⟩ := exists_small_degree G hG X hX
  obtain ⟨I, hI⟩ := zorn_subset {I : Set V | I ⊆ Y ∧ G.IsIndepSet I} (by
    intro c hc hchain
    refine ⟨⋃₀ c, ⟨sUnion_subset fun s hs => (hc hs).1, ?_⟩, fun s hs => subset_sUnion_of_mem hs⟩
    rintro x ⟨s, hs, hx⟩ y ⟨t, ht, hy⟩ hxy
    rcases hchain.total hs ht with h | h
    · exact (hc ht).2 (h hx) hy hxy
    · exact (hc hs).2 hx (h hy) hxy)
  refine ⟨I, hI.prop.1.trans hYX, hI.prop.2, le_antisymm ((mk_le_mk_of_subset hI.prop.1).trans_eq hY) ?_⟩
  by_contra! hlt
  have hcov : Y ⊆ I ∪ ⋃ x ∈ I, (G.neighborSet x ∩ Y) := by
    intro y hy
    by_contra hno
    rw [mem_union, not_or, mem_iUnion₂] at hno
    push Not at hno
    have h1 : insert y I ∈ {I : Set V | I ⊆ Y ∧ G.IsIndepSet I} := by
      refine ⟨insert_subset hy hI.prop.1, ?_⟩
      intro a ha b hb hab
      rcases mem_insert_iff.1 ha with rfl | ha' <;> rcases mem_insert_iff.1 hb with rfl | hb'
      · exact absurd rfl hab
      · exact fun h => hno.2 b hb' ⟨h.symm, hy⟩
      · exact fun h => hno.2 a ha' ⟨h, hy⟩
      · exact hI.prop.2 ha' hb' hab
    exact hno.1 (hI.le_of_ge h1 (subset_insert _ _) (mem_insert _ _))
  have h2 : #(⋃ x ∈ I, (G.neighborSet x ∩ Y) : Set V) < κ :=
    (card_biUnion_lt_iff_forall_of_isRegular hκ hlt).2 fun a ha => hdeg a (hI.prop.1 ha)
  exact absurd hY (ne_of_lt (((mk_le_mk_of_subset hcov).trans (mk_union_le _ _)).trans_lt
    (add_lt_of_lt hκ.aleph0_le hlt h2)))

/-- A cofinal family of cardinals below a singular cardinal. -/
theorem exists_cofinal {κ : Cardinal.{u}} (hκ : κ.IsSingular) : ∃ (ι : Type u) (_ : LinearOrder ι)
    (_ : WellFoundedLT ι) (c : ι → Cardinal.{u}), #ι = κ.ord.cof ∧ (∀ i : ι, #(Iio i) < κ.ord.cof) ∧ (∀ i, c i < κ) ∧
      ∀ l < κ, ∃ i, l ≤ c i := by
  obtain ⟨s, hs, hs'⟩ := Ordinal.exists_ord_cof_eq κ.ord.ToType
  have hcard : #s = κ.ord.cof := by
    have := congrArg Ordinal.card hs'
    rwa [Ordinal.card_type, card_ord, Ordinal.cof_toType] at this
  have hlt (a : κ.ord.ToType) : #(Iio a) < κ := by
    have := mk_Iio_lt a (by rw [mk_ord_toType, Ordinal.type_toType])
    rwa [mk_ord_toType] at this
  refine ⟨s, inferInstance, inferInstance, fun i => #(Iio i.1), hcard, fun i => ?_, fun i => hlt _, fun l hl => ?_⟩
  · have := mk_Iio_lt i (by rw [hs', hcard, Ordinal.cof_toType])
    rwa [hcard] at this
  · by_contra! hno
    have h1 : κ ≤ max l κ.ord.cof * l := by
      have hcov : (univ : Set κ.ord.ToType) ⊆ s ∪ ⋃ i : s, Iio i.1 := by
        intro a _
        obtain ⟨b, hb, hab⟩ := hs a
        rcases hab.eq_or_lt with rfl | h
        · exact Or.inl hb
        · exact Or.inr (mem_iUnion.2 ⟨⟨b, hb⟩, h⟩)
      have h2 := (mk_le_mk_of_subset hcov).trans (mk_union_le _ _)
      rw [mk_univ, mk_ord_toType] at h2
      have h3 : #(⋃ i : s, Iio i.1 : Set κ.ord.ToType) ≤ κ.ord.cof * l := by
        refine (mk_iUnion_le _).trans ?_
        rw [hcard]
        exact mul_le_mul' le_rfl (ciSup_le' fun i => (hno i).le)
      have h4 := add_lt_of_lt hκ.aleph0_le (hcard.trans_lt hκ.cof_ord_lt)
        (h3.trans_lt (mul_lt_of_lt hκ.aleph0_le hκ.cof_ord_lt hl))
      exact absurd h2 (not_le.2 h4)
    exact absurd h1 (not_le.2 (mul_lt_of_lt hκ.aleph0_le (max_lt hl hκ.cof_ord_lt) hl))

/-- The theorem for singular cardinals. -/
theorem singular (hG : ¬∃ S, G.IsClique S ∧ S.Infinite) {κ : Cardinal.{u}} (hκ : κ.IsSingular) (X : Set V)
    (hX : #X = κ) : ∃ I ⊆ X, G.IsIndepSet I ∧ #I = κ := by
  classical
  have hκ0 := hκ.aleph0_le
  obtain ⟨Y, hYX, hY, hdeg⟩ := exists_small_degree G hG X hX
  obtain ⟨ι, _, _, c, hι, hIio, hc, hcof⟩ := exists_cofinal hκ
  let N : Set V → Set V := fun Z => ⋃ x ∈ Z, (G.neighborSet x ∩ Y)
  -- large independent sets with small neighbourhoods
  have key (B : Set V) (hB : #B < κ) (l : Cardinal) (hl : l < κ) :
      ∃ Z ⊆ Y \ B, G.IsIndepSet Z ∧ l ≤ #Z ∧ #(N Z) < κ := by
    set ρ := Order.succ (max (max l (#B)) (max κ.ord.cof ℵ₀)) with hρ
    have hcofinf : ℵ₀ < κ := hκ0.lt_of_ne (fun h => by rw [← h] at hκ; exact not_isSingular_aleph0 hκ)
    have hρκ : ρ < κ := hκ.isSuccLimit.succ_lt (max_lt (max_lt hl hB) (max_lt hκ.cof_ord_lt hcofinf))
    have hρreg : ρ.IsRegular := isRegular_succ ((le_max_right _ _).trans (le_max_right _ _))
    have hdiff : ρ ≤ #(Y \ B : Set V) := by
      by_contra! h
      have h1 : Y ⊆ (Y \ B) ∪ B := fun y hy => by by_cases hb : y ∈ B; exacts [Or.inr hb, Or.inl ⟨hy, hb⟩]
      exact absurd hY (ne_of_lt (((mk_le_mk_of_subset h1).trans (mk_union_le _ _)).trans_lt
        (add_lt_of_lt hκ0 (h.trans hρκ) hB)))
    obtain ⟨W, hW, hWρ⟩ := le_mk_iff_exists_subset.1 hdiff
    obtain ⟨K, hKW, hK, hKρ⟩ := regular G hG hρreg W hWρ
    have h1 (x : K) : ∃ i, #(G.neighborSet x.1 ∩ Y : Set V) ≤ c i := hcof _ (hdeg _ (hW (hKW x.2)).1)
    choose g hg using h1
    obtain ⟨i, Z, hZK, hZ, hZi⟩ := infinite_pigeonhole_set g ρ hKρ.ge hρreg.aleph0_le (by
      rw [hρreg.cof_ord, hι]
      exact Order.lt_succ_of_le ((le_max_left _ _).trans (le_max_right _ _)))
    have hZρ : #Z ≤ ρ := (mk_le_mk_of_subset hZK).trans_eq hKρ
    refine ⟨Z, hZK.trans (hKW.trans hW), hK.mono hZK,
      (((le_max_left _ _).trans (le_max_left _ _)).trans (Order.le_succ _)).trans hZ, ?_⟩
    refine (mk_biUnion_le _ _).trans_lt (mul_lt_of_lt hκ0 (hZρ.trans_lt hρκ) ((ciSup_le' ?_).trans_lt (hc i)))
    intro x
    have h2 := hg ⟨x.1, hZK x.2⟩
    rwa [hZi x.2] at h2
  choose! Z hZY hZ hZl hZN using key
  -- the recursion
  let F : ι → Set V := wellFounded_lt.fix fun i f => Z (⋃ j : Iio i, N (f j.1 j.2)) (c i)
  have hF (i) : F i = Z (⋃ j : Iio i, N (F j.1)) (c i) := wellFounded_lt.fix_eq _ i
  have hU (i) : (∀ j < i, #(N (F j)) < κ) → #(⋃ j : Iio i, N (F j.1) : Set V) < κ := fun h =>
    (mk_iUnion_le _).trans_lt (mul_lt_of_lt hκ0 ((hIio i).trans hκ.cof_ord_lt)
      (iSup_lt_of_lt_cof_ord (hIio i) fun j => h j.1 j.2))
  have hsmall (i) : #(N (F i)) < κ := by
    refine WellFoundedLT.induction (motive := fun i => #(N (F i)) < κ) i fun i ih => ?_
    change #(N (F i)) < κ
    rw [hF i]; exact hZN _ (hU i ih) _ (hc i)
  have hB (i) := hU i fun j _ => hsmall j
  have hFY (i) : F i ⊆ Y := by rw [hF i]; exact (hZY _ (hB i) _ (hc i)).trans diff_subset
  have hcross (i j) (hij : j < i) (x) (hx : x ∈ F j) (y) (hy : y ∈ F i) : ¬G.Adj x y := by
    intro h
    have h1 := hy
    rw [hF i] at h1
    exact (hZY _ (hB i) _ (hc i) h1).2
      (mem_iUnion.2 ⟨⟨j, hij⟩, mem_iUnion₂.2 ⟨x, hx, h, hFY i hy⟩⟩)
  have hsub : (⋃ i, F i) ⊆ Y := iUnion_subset hFY
  refine ⟨⋃ i, F i, hsub.trans hYX, ?_, le_antisymm ((mk_le_mk_of_subset hsub).trans_eq hY) ?_⟩
  · intro x hx y hy hxy
    obtain ⟨i, hx⟩ := mem_iUnion.1 hx
    obtain ⟨j, hy⟩ := mem_iUnion.1 hy
    rcases lt_trichotomy i j with h | rfl | h
    · exact hcross j i h x hx y hy
    · rw [hF i] at hx hy
      exact hZ _ (hB i) _ (hc i) hx hy hxy
    · exact fun h' => hcross i j h y hy x hx h'.symm
  · by_contra! hlt
    obtain ⟨i, hi⟩ := hcof _ (hκ.isSuccLimit.succ_lt hlt)
    have h1 : c i ≤ #(⋃ i, F i : Set V) := by
      refine le_trans ?_ (mk_le_mk_of_subset (subset_iUnion F i))
      rw [hF i]; exact hZl _ (hB i) _ (hc i)
    exact absurd (Order.lt_succ _) (not_lt.2 (hi.trans h1))

/-- Q96377355, **Erdős–Dushnik–Miller theorem**: every infinite graph contains an infinite clique or an
independent set that has the same cardinality as the set of all vertices. In the arrow notation: `κ → (κ, ℵ₀)²`
for every infinite cardinal `κ`. -/
theorem erdos_dushnik_miller [Infinite V] :
    (∃ S, G.IsClique S ∧ S.Infinite) ∨ ∃ I, G.IsIndepSet I ∧ #I = #V := by
  by_cases hG : ∃ S, G.IsClique S ∧ S.Infinite
  · exact Or.inl hG
  · refine Or.inr ?_
    rcases isRegular_or_isSingular (aleph0_le_mk V) with h | h
    · obtain ⟨I, -, h1, h2⟩ := regular G hG h univ mk_univ
      exact ⟨I, h1, h2⟩
    · obtain ⟨I, -, h1, h2⟩ := singular G hG h univ mk_univ
      exact ⟨I, h1, h2⟩

end Thousand.Logic3ErdosDushnikMiller
