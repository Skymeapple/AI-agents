import Thousand.Logic4Grammar
import Mathlib.RingTheory.Unramified.Field
import Mathlib.RingTheory.PowerSeries.Basic
import Mathlib.RingTheory.PowerSeries.NoZeroDivisors
import Mathlib.FieldTheory.IntermediateField.Adjoin.Basic
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.RingTheory.Localization.Integral
import Mathlib.Data.Set.Finite.List
import Mathlib.Tactic

/-! # The enumeration theorem of Chomsky and Schützenberger -/

open Thousand.Logic4Grammar

namespace Thousand.Logic4Enumeration

universe u

variable {T : Type u}

/-- `Left g ρ s w`: the list `ρ` of rules, applied one after the other to the leftmost non-terminal symbol, turns the list `s` of symbols into
the word `w`. -/
inductive Left (g : ContextFreeGrammar T) : List (ContextFreeRule T g.NT) → List (Symbol T g.NT) → List T → Prop
  | nil : Left g [] [] []
  | terminal (c : T) {ρ s w} (h : Left g ρ s w) : Left g ρ (.terminal c :: s) (c :: w)
  | rule (r : ContextFreeRule T g.NT) (hr : r ∈ g.rules) {ρ s w} (h : Left g ρ (r.output ++ s) w) : Left g (r :: ρ) (.nonterminal r.input :: s) w

/-- A grammar is unambiguous if every word has at most one leftmost derivation. -/
def Unambiguous (g : ContextFreeGrammar T) : Prop :=
  ∀ w ρ ρ', Left g ρ [.nonterminal g.initial] w → Left g ρ' [.nonterminal g.initial] w → ρ = ρ'

variable {g : ContextFreeGrammar T}

theorem Left.append {ρ ρ' s t u v} (h : Left g ρ s u) (h' : Left g ρ' t v) : Left g (ρ ++ ρ') (s ++ t) (u ++ v) := by
  induction h with
  | nil => exact h'
  | terminal c _ ih => exact .terminal c ih
  | @rule r hr ρ s w _ ih => exact .rule r hr (by have := ih; rwa [List.append_assoc] at this)

theorem Left.split {ρ s w} (h : Left g ρ s w) : ∀ s₁ s₂, s = s₁ ++ s₂ → ∃ ρ₁ ρ₂ u v, ρ = ρ₁ ++ ρ₂ ∧ w = u ++ v ∧ Left g ρ₁ s₁ u ∧ Left g ρ₂ s₂ v := by
  induction h with
  | nil => intro s₁ s₂ h; obtain ⟨rfl, rfl⟩ := List.append_eq_nil_iff.1 h.symm; exact ⟨[], [], [], [], rfl, rfl, .nil, .nil⟩
  | @terminal c ρ s w h ih =>
    intro s₁ s₂ e
    cases s₁ with
    | nil => obtain rfl : _ = s₂ := e; exact ⟨[], ρ, [], c :: w, rfl, rfl, .nil, .terminal c h⟩
    | cons x s₁ =>
      rw [List.cons_append, List.cons.injEq] at e
      obtain ⟨rfl, e⟩ := e
      obtain ⟨ρ₁, ρ₂, u, v, rfl, rfl, h1, h2⟩ := ih s₁ s₂ e
      exact ⟨ρ₁, ρ₂, c :: u, v, rfl, rfl, .terminal c h1, h2⟩
  | @rule r hr ρ s w h ih =>
    intro s₁ s₂ e
    cases s₁ with
    | nil => obtain rfl : _ = s₂ := e; exact ⟨[], r :: ρ, [], w, rfl, rfl, .nil, .rule r hr h⟩
    | cons x s₁ =>
      rw [List.cons_append, List.cons.injEq] at e
      obtain ⟨rfl, rfl⟩ := e
      obtain ⟨ρ₁, ρ₂, u, v, rfl, rfl, h1, h2⟩ := ih (r.output ++ s₁) s₂ (List.append_assoc _ _ _).symm
      exact ⟨r :: ρ₁, ρ₂, u, v, rfl, rfl, .rule r hr h1, h2⟩

theorem der_iff_left {s : List (Symbol T g.NT)} {w : List T} : Der g s w ↔ ∃ ρ, Left g ρ s w := by
  constructor
  · intro h
    induction h with
    | nil => exact ⟨[], .nil⟩
    | terminal c _ ih => obtain ⟨ρ, h⟩ := ih; exact ⟨ρ, .terminal c h⟩
    | rule r hr _ _ ih₁ ih₂ =>
      obtain ⟨ρ₁, h₁⟩ := ih₁
      obtain ⟨ρ₂, h₂⟩ := ih₂
      exact ⟨r :: (ρ₁ ++ ρ₂), .rule r hr (h₁.append h₂)⟩
  · rintro ⟨ρ, h⟩
    induction h with
    | nil => exact .nil
    | terminal c _ ih => exact .terminal c ih
    | rule r hr _ ih => obtain ⟨u, v, rfl, h1, h2⟩ := ih.split; exact .rule r hr h1 h2

/-- The rules determine the derived word, and no derivation is a proper beginning of another one. -/
theorem Left.det {ρ s w} (h : Left g ρ s w) : ∀ ρ' w' σ σ', Left g ρ' s w' → ρ ++ σ = ρ' ++ σ' → ρ = ρ' ∧ w = w' := by
  induction h with
  | nil => intro ρ' w' σ σ' h _; cases h; exact ⟨rfl, rfl⟩
  | terminal c _ ih => 
    intro ρ' w' σ σ' h e
    cases h with
    | terminal _ h => obtain ⟨h1, h2⟩ := ih _ _ _ _ h e; exact ⟨h1, by rw [h2]⟩
  | rule r hr _ ih =>
    intro ρ' w' σ σ' h e
    generalize hx : Symbol.nonterminal r.input = x at h
    cases h with
    | terminal => cases hx
    | rule r' hr' h =>
      rw [List.cons_append, List.cons_append, List.cons.injEq] at e
      obtain ⟨rfl, e⟩ := e
      obtain ⟨h1, h2⟩ := ih _ _ _ _ h e
      exact ⟨by rw [h1], h2⟩

/-- The list `s` of symbols has at most one derivation for every word. -/
def Uniq (g : ContextFreeGrammar T) (s : List (Symbol T g.NT)) : Prop := ∀ w ρ ρ', Left g ρ s w → Left g ρ' s w → ρ = ρ'

/-- The list `s` of symbols derives a word. -/
def Prod (g : ContextFreeGrammar T) (s : List (Symbol T g.NT)) : Prop := ∃ ρ w, Left g ρ s w

theorem Prod.split {s t} (h : Prod g (s ++ t)) : Prod g s ∧ Prod g t := by
  obtain ⟨ρ, w, h⟩ := h
  obtain ⟨ρ₁, ρ₂, u, v, -, -, h1, h2⟩ := h.split s t rfl
  exact ⟨⟨_, _, h1⟩, _, _, h2⟩

theorem Uniq.left {s t} (h : Uniq g (s ++ t)) (ht : Prod g t) : Uniq g s := by
  obtain ⟨σ, v, hv⟩ := ht
  intro w ρ ρ' h1 h2
  exact List.append_cancel_right (h _ _ _ (h1.append hv) (h2.append hv))

theorem Uniq.right {s t} (h : Uniq g (s ++ t)) (hs : Prod g s) : Uniq g t := by
  obtain ⟨σ, v, hv⟩ := hs
  intro w ρ ρ' h1 h2
  exact List.append_cancel_left (h _ _ _ (hv.append h1) (hv.append h2))

theorem Uniq.words {s t} (h : Uniq g (s ++ t)) {u v u' v' : List T} (h1 : Der g s u) (h2 : Der g t v) (h1' : Der g s u') (h2' : Der g t v')
    (e : u ++ v = u' ++ v') : u = u' ∧ v = v' := by
  obtain ⟨ρ₁, h1⟩ := der_iff_left.1 h1
  obtain ⟨ρ₂, h2⟩ := der_iff_left.1 h2
  obtain ⟨ρ₁', h1'⟩ := der_iff_left.1 h1'
  obtain ⟨ρ₂', h2'⟩ := der_iff_left.1 h2'
  have h3 := h _ _ _ (h1.append h2) (e ▸ h1'.append h2')
  obtain ⟨-, rfl⟩ := h1.det _ _ _ _ h1' h3
  exact ⟨rfl, List.append_cancel_left e⟩

/-! ### Generating functions -/

section gf

/-- The generating function of a language: the coefficient of `X ^ n` is the number of its words of length `n`. -/
noncomputable def gf (L : Set (List T)) : PowerSeries ℚ := PowerSeries.mk fun n => ({w ∈ L | w.length = n}.ncard : ℚ)

variable [Finite T]

theorem finite_words (L : Set (List T)) (n : ℕ) : {w ∈ L | w.length = n}.Finite := (List.finite_length_eq T n).subset fun _ h => h.2

omit [Finite T] in
theorem gf_empty : gf (∅ : Set (List T)) = 0 := by ext n; simp [gf]

omit [Finite T] in
theorem gf_nil : gf ({[]} : Set (List T)) = 1 := by
  ext n
  rw [gf, PowerSeries.coeff_mk, PowerSeries.coeff_one]
  split_ifs with h
  · subst h
    rw [show {w ∈ ({[]} : Set (List T)) | w.length = 0} = {[]} by ext w; simp]; simp
  · rw [show {w ∈ ({[]} : Set (List T)) | w.length = n} = ∅ by
      ext w; simp only [Set.mem_ofPred_eq, Set.mem_singleton_iff, Set.mem_empty_iff_false, iff_false]; rintro ⟨rfl, h'⟩; exact h h'.symm]; simp

omit [Finite T] in
theorem gf_cons (c : T) (L : Set (List T)) : gf {w | ∃ v ∈ L, w = c :: v} = PowerSeries.X * gf L := by
  ext n
  cases n with
  | zero =>
    rw [PowerSeries.coeff_zero_X_mul, gf, PowerSeries.coeff_mk, show {w ∈ {w | ∃ v ∈ L, w = c :: v} | w.length = 0} = ∅ by
      ext w; simp only [Set.mem_ofPred_eq, Set.mem_empty_iff_false, iff_false]; rintro ⟨⟨v, _, rfl⟩, h⟩; simp at h]; simp
  | succ n =>
    rw [PowerSeries.coeff_succ_X_mul, gf, gf, PowerSeries.coeff_mk, PowerSeries.coeff_mk]
    congr 1
    rw [← Set.ncard_image_of_injective {w ∈ L | w.length = n} (List.cons_injective (a := c))]
    congr 1
    ext w
    constructor
    · rintro ⟨⟨v, hv, rfl⟩, h⟩; exact ⟨v, ⟨hv, by simpa using h⟩, rfl⟩
    · rintro ⟨v, ⟨hv, h⟩, rfl⟩; exact ⟨⟨v, hv, rfl⟩, by simpa using h⟩

theorem gf_union {L L' : Set (List T)} (h : Disjoint L L') : gf (L ∪ L') = gf L + gf L' := by
  ext n
  rw [map_add, gf, gf, gf, PowerSeries.coeff_mk, PowerSeries.coeff_mk, PowerSeries.coeff_mk, ← Nat.cast_add,
    ← Set.ncard_union_eq (h.mono (Set.sep_subset _ _) (Set.sep_subset _ _)) (finite_words _ _) (finite_words _ _)]
  congr 2; ext w; simp only [Set.mem_union, Set.mem_ofPred_eq]; tauto

theorem gf_biUnion {ι : Type*} (s : Finset ι) (L : ι → Set (List T)) (h : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → Disjoint (L i) (L j)) :
    gf (⋃ i ∈ s, L i) = ∑ i ∈ s, gf (L i) := by
  classical
  induction s using Finset.induction_on with
  | empty => simp [gf_empty]
  | insert a s ha ih =>
    rw [Finset.set_biUnion_insert, gf_union, ih fun i hi j hj => h i (Finset.mem_insert_of_mem hi) j (Finset.mem_insert_of_mem hj), Finset.sum_insert ha]
    refine Set.disjoint_iUnion₂_right.2 fun i hi => h a (Finset.mem_insert_self _ _) i (Finset.mem_insert_of_mem hi) ?_
    rintro rfl; exact ha hi

theorem gf_mul {L L' : Set (List T)} (h : ∀ u ∈ L, ∀ v ∈ L', ∀ u' ∈ L, ∀ v' ∈ L', u ++ v = u' ++ v' → u = u' ∧ v = v') :
    gf {w | ∃ u ∈ L, ∃ v ∈ L', w = u ++ v} = gf L * gf L' := by
  classical
  ext n
  rw [PowerSeries.coeff_mul]
  simp only [gf, PowerSeries.coeff_mk, ← Nat.cast_mul, ← Nat.cast_sum]
  congr 1
  have h1 : {w ∈ {w | ∃ u ∈ L, ∃ v ∈ L', w = u ++ v} | w.length = n} =
      (fun p : List T × List T => p.1 ++ p.2) '' ⋃ q ∈ Finset.antidiagonal n, ({w ∈ L | w.length = q.1} ×ˢ {w ∈ L' | w.length = q.2}) := by
    ext w
    simp only [Set.mem_ofPred_eq, Set.mem_image, Set.mem_iUnion, Set.mem_prod, Finset.mem_antidiagonal]
    constructor
    · rintro ⟨⟨u, hu, v, hv, rfl⟩, e⟩
      exact ⟨(u, v), ⟨(u.length, v.length), by simpa using e, ⟨hu, rfl⟩, hv, rfl⟩, rfl⟩
    · rintro ⟨⟨u, v⟩, ⟨⟨i, j⟩, hij, ⟨hu, h1⟩, hv, h2⟩, rfl⟩
      simp only at h1 h2 hij
      exact ⟨⟨u, hu, v, hv, rfl⟩, by simp only [List.length_append]; omega⟩
  rw [h1, Set.InjOn.ncard_image]
  · have h2 (s : Finset (ℕ × ℕ)) : (⋃ q ∈ s, ({w ∈ L | w.length = q.1} ×ˢ {w ∈ L' | w.length = q.2})).ncard =
        ∑ q ∈ s, {w ∈ L | w.length = q.1}.ncard * {w ∈ L' | w.length = q.2}.ncard := by
      induction s using Finset.induction_on with
      | empty => simp
      | insert a s ha ih =>
        rw [Finset.set_biUnion_insert, Set.ncard_union_eq ?_ ?_ ?_, ih, Finset.sum_insert ha, Set.ncard_prod]
        rotate_left
        · exact (finite_words _ _).prod (finite_words _ _)
        · exact s.finite_toSet.biUnion fun q _ => (finite_words _ _).prod (finite_words _ _)
        refine Set.disjoint_iUnion₂_right.2 fun q hq => Set.disjoint_left.2 ?_
        rintro ⟨u, v⟩ ⟨⟨_, h1⟩, _, h2⟩ ⟨⟨_, h3⟩, _, h4⟩
        exact ha (by rw [show a = q from Prod.ext (h1.symm.trans h3) (h2.symm.trans h4)]; exact hq)
    exact h2 _
  · rintro ⟨u, v⟩ h1 ⟨u', v'⟩ h2 e
    simp only [Set.mem_iUnion, Set.mem_prod, Set.mem_ofPred_eq] at h1 h2
    obtain ⟨_, _, ⟨hu, _⟩, hv, _⟩ := h1
    obtain ⟨_, _, ⟨hu', _⟩, hv', _⟩ := h2
    obtain ⟨rfl, rfl⟩ := h u hu v hv u' hu' v' hv' e
    rfl

theorem constantCoeff_gf (L : Set (List T)) (h : PowerSeries.constantCoeff (gf L) ≠ 0) : [] ∈ L := by
  by_contra h'
  refine h ?_
  rw [← PowerSeries.coeff_zero_eq_constantCoeff_apply, gf, PowerSeries.coeff_mk, show {w ∈ L | w.length = 0} = ∅ by
    ext w; simp only [Set.mem_ofPred_eq, Set.mem_empty_iff_false, iff_false]; rintro ⟨h1, h2⟩; rw [List.length_eq_zero_iff] at h2; exact h' (h2 ▸ h1)]
  simp

end gf

/-! ### Derivations and algebraic elements -/

theorem algebraic_of_derivation {K L ι : Type} [Field K] [CharZero K] [Field L] [Algebra K L] [Finite ι] (y : ι → L)
    (h : ∀ (E : IntermediateField K L) (M : Type) (_ : AddCommGroup M) (_ : Module K M) (_ : Module E M) (_ : IsScalarTower K E M) (D : Derivation K E M) (y' : ι → E),
      (∀ i, (y' i : L) = y i) → ∀ i, D (y' i) = 0) (i : ι) : IsAlgebraic K (y i) := by
  let E := IntermediateField.adjoin K (Set.range y)
  let y' : ι → E := fun i => ⟨y i, IntermediateField.subset_adjoin _ _ ⟨i, rfl⟩⟩
  let D := KaehlerDifferential.D K E
  have h1 : ∀ i, D (y' i) = 0 := h E _ _ _ _ inferInstance D y' fun _ => rfl
  let F : IntermediateField K E :=
    { carrier := {e | D e = 0}
      mul_mem' := fun {a b} ha hb => by
        have ha : D a = 0 := ha
        have hb : D b = 0 := hb
        change D (a * b) = 0
        rw [D.leibniz, ha, hb, smul_zero, smul_zero, add_zero]
      add_mem' := fun {a b} ha hb => by
        have ha : D a = 0 := ha
        have hb : D b = 0 := hb
        change D (a + b) = 0
        rw [map_add, ha, hb, add_zero]
      algebraMap_mem' := fun r => D.map_algebraMap r
      inv_mem' := fun a ha => by
        have ha : D a = 0 := ha
        change D a⁻¹ = 0
        rw [D.leibniz_inv, ha, smul_zero] }
  have hF : ∀ e : E, e ∈ F := by
    intro e
    have h2 : E ≤ F.map E.val := by
      refine IntermediateField.adjoin_le_iff.2 ?_
      rintro _ ⟨i, rfl⟩
      exact ⟨y' i, h1 i, rfl⟩
    obtain ⟨e', he', h3⟩ := h2 e.2
    have : e' = e := Subtype.ext h3
    exact this ▸ he'
  have h3 : Subsingleton (Ω[E⁄K]) := by
    rw [← Submodule.subsingleton_iff E, ← subsingleton_iff_bot_eq_top, ← KaehlerDifferential.span_range_derivation, eq_comm, Submodule.span_eq_bot]
    rintro _ ⟨e, rfl⟩; exact hF e
  have h4 : Algebra.FormallyUnramified K E := ⟨h3⟩
  have h5 : Algebra.EssFiniteType K E := by
    change Algebra.EssFiniteType K (IntermediateField.adjoin K (Set.range y))
    infer_instance
  have h6 : Algebra.IsSeparable K E := Algebra.FormallyUnramified.isSeparable K E
  have h7 : IsAlgebraic K (y' i) := (Algebra.IsSeparable.isIntegral K (y' i)).isAlgebraic
  exact (isAlgebraic_algebraMap_iff (algebraMap E L).injective).2 h7

/-! ### The system of equations -/

section system

variable {R : Type*} [CommRing R] (x : R) (z : g.NT → R)

/-- The product of the values of the symbols; a terminal symbol has the value `x`. -/
def mono : List (Symbol T g.NT) → R
  | [] => 1
  | .terminal _ :: s => x * mono s
  | .nonterminal B :: s => z B * mono s

open Classical in
/-- The partial derivative of the product with respect to the symbol `B`. -/
noncomputable def dm (B : g.NT) : List (Symbol T g.NT) → R
  | [] => 0
  | .terminal _ :: s => x * dm B s
  | .nonterminal A :: s => (if A = B then mono x z s else 0) + z A * dm B s

theorem map_mono {R' : Type*} [CommRing R'] (φ : R →+* R') (s : List (Symbol T g.NT)) : φ (mono x z s) = mono (φ x) (fun A => φ (z A)) s := by
  induction s with
  | nil => exact map_one φ
  | cons a s ih => cases a <;> simp only [mono, map_mul, ih]

theorem map_dm {R' : Type*} [CommRing R'] (φ : R →+* R') (B) (s : List (Symbol T g.NT)) : φ (dm x z B s) = dm (φ x) (fun A => φ (z A)) B s := by
  induction s with
  | nil => exact map_zero φ
  | cons a s ih =>
    cases a
    · simp only [dm, map_mul, ih]
    · simp only [dm, map_mul, map_add, ih]; split_ifs <;> simp [map_mono]

theorem derivation_mono {K M : Type*} [CommRing K] [Algebra K R] [AddCommGroup M] [Module K M] [Module R M] (D : Derivation K R M)
    (hx : D x = 0) {ι : Type*} [Fintype ι] (e : ι → g.NT) (he : Function.Injective e) (s : List (Symbol T g.NT))
    (hs : ∀ A, .nonterminal A ∈ s → A ∈ Set.range e) : D (mono x z s) = ∑ i, dm x z (e i) s • D (z (e i)) := by
  classical
  induction s with
  | nil => simp [mono, dm]
  | cons a s ih =>
    have ih := ih fun A hA => hs A (List.mem_cons_of_mem _ hA)
    cases a with
    | terminal c =>
      simp only [mono, dm]
      rw [D.leibniz, hx, smul_zero, add_zero, ih, Finset.smul_sum]
      simp only [smul_smul]
    | nonterminal A =>
      obtain ⟨j, rfl⟩ := hs A List.mem_cons_self
      simp only [mono, dm, add_smul, Finset.sum_add_distrib, he.eq_iff, ite_smul, zero_smul]
      rw [D.leibniz, ih, Finset.smul_sum, Finset.sum_ite_eq, if_pos (Finset.mem_univ _), add_comm]
      simp only [smul_smul]

end system

section main

variable (g) in
/-- The non-terminal symbols that derive some word and have unique derivations. -/
def Us : Set g.NT := {A | Uniq g [.nonterminal A] ∧ Prod g [.nonterminal A]}

variable (g) in
theorem finite_Us : (Us g).Finite := by
  refine (g.rules.finite_toSet.image fun r => r.input).subset ?_
  rintro A ⟨-, ρ, w, h⟩
  generalize hs : [Symbol.nonterminal A] = s at h
  cases h with
  | nil => cases hs
  | terminal => cases hs
  | rule r hr h => rw [List.cons.injEq] at hs; exact ⟨r, hr, (Symbol.nonterminal.inj hs.1).symm⟩

theorem mem_Us_of_mem {s : List (Symbol T g.NT)} (h1 : Uniq g s) (h2 : Prod g s) {A} (hA : .nonterminal A ∈ s) : A ∈ Us g := by
  obtain ⟨p, q, rfl⟩ := List.append_of_mem hA
  rw [← List.singleton_append] at h1 h2
  have h3 := h1.right h2.split.1
  exact ⟨h3.left h2.split.2.split.2, h2.split.2.split.1⟩

open Classical in
variable (g) in
/-- The generating functions of the useful symbols. -/
noncomputable def y (A : g.NT) : PowerSeries ℚ := if A ∈ Us g then gf {w | Der g [.nonterminal A] w} else 0

theorem gf_list [Finite T] (s : List (Symbol T g.NT)) (h1 : Uniq g s) (h2 : Prod g s) : gf {w | Der g s w} = mono PowerSeries.X (y g) s := by
  induction s with
  | nil => rw [mono, ← gf_nil (T := T)]; congr 1; ext w; exact ⟨fun h => by cases h; rfl, fun h => by rw [Set.mem_singleton_iff.1 h]; exact .nil⟩
  | cons a s ih =>
    rw [← List.singleton_append] at h1 h2
    have ih := ih (h1.right h2.split.1) h2.split.2
    cases a with
    | terminal c =>
      rw [mono, ← ih, ← gf_cons c]
      congr 1; ext w
      constructor
      · intro h; cases h with | terminal _ h => exact ⟨_, h, rfl⟩
      · rintro ⟨v, hv, rfl⟩; exact .terminal c hv
    | nonterminal A =>
      have hA : A ∈ Us g := mem_Us_of_mem h1 h2 (by simp)
      rw [mono, ← ih, y, if_pos hA, ← gf_mul fun u hu v hv u' hu' v' hv' e => h1.words hu hv hu' hv' e]
      congr 1; ext w
      constructor
      · intro h
        obtain ⟨u, v, rfl, h3, h4⟩ := Der.split (s := [.nonterminal A]) h
        exact ⟨u, h3, v, h4, rfl⟩
      · rintro ⟨u, hu, v, hv, rfl⟩; exact hu.append hv

open Classical in
variable (g) in
/-- The rules for `A` that lead to words. -/
noncomputable def Ru (A : g.NT) : Finset (ContextFreeRule T g.NT) := g.rules.filter fun r => r.input = A ∧ Prod g r.output

theorem Ru_good {A : g.NT} (hA : A ∈ Us g) {r} (hr : r ∈ Ru g A) : Uniq g r.output := by
  classical
  obtain ⟨hr1, rfl, -⟩ := Finset.mem_filter.1 hr
  intro w ρ ρ' h h'
  have := hA.1 w (r :: ρ) (r :: ρ') (.rule r hr1 (by rwa [List.append_nil])) (.rule r hr1 (by rwa [List.append_nil]))
  exact (List.cons.inj this).2

theorem Ru_prod {A : g.NT} {r} (hr : r ∈ Ru g A) : Prod g r.output := by
  classical
  exact (Finset.mem_filter.1 hr).2.2

theorem der_symbol {A : g.NT} {w : List T} : Der g [.nonterminal A] w ↔ ∃ r ∈ Ru g A, Der g r.output w := by
  classical
  constructor
  · intro h
    generalize hs : [Symbol.nonterminal A] = s at h
    cases h with
    | nil => cases hs
    | terminal => cases hs
    | @rule r hr s u v h h' =>
      rw [List.cons.injEq] at hs
      obtain ⟨hs, rfl⟩ := hs
      cases h'
      obtain ⟨ρ, h1⟩ := der_iff_left.1 h
      exact ⟨r, Finset.mem_filter.2 ⟨hr, (Symbol.nonterminal.inj hs).symm, ρ, _, h1⟩, by rwa [List.append_nil]⟩
  · rintro ⟨r, hr, h⟩
    obtain ⟨hr1, rfl, -⟩ := Finset.mem_filter.1 hr
    have := Der.rule r hr1 h .nil
    rwa [List.append_nil] at this

theorem y_eq [Finite T] {A : g.NT} (hA : A ∈ Us g) : y g A = ∑ r ∈ Ru g A, mono PowerSeries.X (y g) r.output := by
  classical
  rw [y, if_pos hA, ← Finset.sum_congr rfl fun r hr => gf_list r.output (Ru_good hA hr) (Ru_prod hr), ← gf_biUnion]
  · congr 1; ext w; simp only [Set.mem_iUnion]; exact der_symbol.trans (by simp)
  · intro r hr r' hr' hne
    refine Set.disjoint_left.2 fun w h h' => hne ?_
    obtain ⟨ρ, h⟩ := der_iff_left.1 h
    obtain ⟨ρ', h'⟩ := der_iff_left.1 h'
    obtain ⟨hr, e, -⟩ := Finset.mem_filter.1 hr
    obtain ⟨hr', e', -⟩ := Finset.mem_filter.1 hr'
    have h1 : Left g (r :: ρ) [.nonterminal A] w := e ▸ Left.rule r hr (by rwa [List.append_nil])
    have h2 : Left g (r' :: ρ') [.nonterminal A] w := e' ▸ Left.rule r' hr' (by rwa [List.append_nil])
    exact (List.cons.inj (hA.1 _ _ _ h1 h2)).1

/-- The Jacobian matrix of the system. -/
noncomputable def J {R : Type*} [CommRing R] (x : R) (z : g.NT → R) (A B : Us g) : R := ∑ r ∈ Ru g A.1, dm x z B.1 r.output

theorem mono_const [Finite T] (s : List (Symbol T g.NT)) (h : PowerSeries.constantCoeff (mono PowerSeries.X (y g) s) ≠ 0) : Der g s [] := by
  classical
  induction s with
  | nil => exact .nil
  | cons a s ih =>
    cases a with
    | terminal c => simp [mono] at h
    | nonterminal A =>
      rw [mono, map_mul] at h
      have h1 : Der g [.nonterminal A] [] := by
        have h2 := left_ne_zero_of_mul h
        rw [y] at h2
        split_ifs at h2 with hA
        · exact constantCoeff_gf _ h2
        · simp at h2
      exact h1.append (ih (right_ne_zero_of_mul h))

theorem dm_const [Finite T] (B) (s : List (Symbol T g.NT)) (h : PowerSeries.constantCoeff (dm PowerSeries.X (y g) B s) ≠ 0) :
    ∃ p q, s = p ++ .nonterminal B :: q ∧ Der g p [] ∧ Der g q [] := by
  classical
  induction s with
  | nil => simp [dm] at h
  | cons a s ih =>
    cases a with
    | terminal c => simp [dm] at h
    | nonterminal A =>
      rw [dm, map_add] at h
      by_cases h1 : PowerSeries.constantCoeff (y g A * dm PowerSeries.X (y g) B s) = 0
      · rw [h1, add_zero] at h
        split_ifs at h with h2
        · subst h2; exact ⟨[], s, rfl, .nil, mono_const s h⟩
        · simp at h
      · rw [map_mul] at h1
        obtain ⟨p, q, rfl, hp, hq⟩ := ih (right_ne_zero_of_mul h1)
        have h3 : Der g [.nonterminal A] [] := by
          have h2 := left_ne_zero_of_mul h1
          rw [y] at h2
          split_ifs at h2 with hA
          · exact constantCoeff_gf _ h2
          · simp at h2
        exact ⟨.nonterminal A :: p, q, rfl, h3.append hp, hq⟩

theorem longer [Finite T] {A B : Us g} (h : Relation.TransGen (fun A B : Us g => PowerSeries.constantCoeff (J PowerSeries.X (y g) A B) ≠ 0) A B) :
    ∀ ρ w, Left g ρ [.nonterminal B.1] w → ∃ ρ', Left g ρ' [.nonterminal A.1] w ∧ ρ.length < ρ'.length := by
  classical
  have step {A B : Us g} (h : PowerSeries.constantCoeff (J PowerSeries.X (y g) A B) ≠ 0) (ρ w) (hw : Left g ρ [.nonterminal B.1] w) :
      ∃ ρ', Left g ρ' [.nonterminal A.1] w ∧ ρ.length < ρ'.length := by
    rw [J, map_sum] at h
    obtain ⟨r, hr, h⟩ := Finset.exists_ne_zero_of_sum_ne_zero h
    obtain ⟨p, q, e, hp, hq⟩ := dm_const _ _ h
    obtain ⟨hr, e', -⟩ := Finset.mem_filter.1 hr
    obtain ⟨ρ₁, h1⟩ := der_iff_left.1 hp
    obtain ⟨ρ₂, h2⟩ := der_iff_left.1 hq
    have h3 := h1.append (hw.append h2)
    rw [List.nil_append, List.append_nil, List.singleton_append, ← e] at h3
    refine ⟨r :: (ρ₁ ++ (ρ ++ ρ₂)), e' ▸ Left.rule r hr (by rwa [List.append_nil]), ?_⟩
    simp only [List.length_cons, List.length_append]; omega
  induction h with
  | single h => exact step h
  | tail _ h ih =>
    intro ρ w hw
    obtain ⟨ρ', h1, h2⟩ := step h ρ w hw
    obtain ⟨ρ'', h3, h4⟩ := ih ρ' w h1
    exact ⟨ρ'', h3, h2.trans h4⟩

theorem det_ne_zero [Finite T] [Fintype (Us g)] [DecidableEq (Us g)] : (1 - Matrix.of (J (PowerSeries.X : PowerSeries ℚ) (y g)) : Matrix (Us g) (Us g) _).det ≠ 0 := by
  intro h0
  let E : Us g → Us g → Prop := fun A B => PowerSeries.constantCoeff (J PowerSeries.X (y g) A B) ≠ 0
  have h1 : ((1 - Matrix.of (J (PowerSeries.X : PowerSeries ℚ) (y g)) : Matrix (Us g) (Us g) _).map (PowerSeries.constantCoeff (R := ℚ))).det = 0 := by
    rw [← map_zero (PowerSeries.constantCoeff (R := ℚ)), ← h0]; exact (RingHom.map_det _ _).symm
  obtain ⟨v, hv, hv'⟩ := Matrix.exists_mulVec_eq_zero_iff.2 h1
  have h2 (A) : v A = ∑ B, PowerSeries.constantCoeff (J PowerSeries.X (y g) A B) * v B := by
    have := congrFun hv' A
    simp only [Matrix.mulVec, dotProduct, Matrix.map_apply, Matrix.sub_apply, map_sub, Matrix.of_apply, sub_mul, Finset.sum_sub_distrib, Pi.zero_apply] at this
    rw [sub_eq_zero] at this
    rw [← this]
    simp [Matrix.one_apply, apply_ite, ite_mul]
  have hirr : ∀ A, ¬ Relation.TransGen E A A := by
    intro A h
    obtain ⟨ρ, w, hw⟩ := A.2.2
    obtain ⟨ρ', h1, h2⟩ := longer h ρ w hw
    rw [A.2.1 _ _ _ hw h1] at h2; exact lt_irrefl _ h2
  have : IsStrictOrder (Us g) (fun A B => Relation.TransGen E B A) := { irrefl := hirr, trans := fun _ _ _ h h' => h'.trans h }
  have hwf := Finite.wellFounded_of_trans_of_irrefl (fun A B : Us g => Relation.TransGen E B A)
  refine hv (funext fun A => ?_)
  induction A using hwf.induction with
  | _ A ih =>
    rw [h2 A]
    refine Finset.sum_eq_zero fun B _ => ?_
    by_cases h : PowerSeries.constantCoeff (J PowerSeries.X (y g) A B) = 0
    · rw [h, zero_mul]
    · rw [ih B (.single h)]; exact mul_zero _

theorem eq_zero_of_det {E M ι : Type*} [Field E] [AddCommGroup M] [Module E M] [Fintype ι] [DecidableEq ι] (N : Matrix ι ι E) (hN : N.det ≠ 0) (v : ι → M)
    (h : ∀ i, ∑ j, N i j • v j = 0) (i : ι) : v i = 0 := by
  have h1 : N⁻¹ * N = 1 := Matrix.nonsing_inv_mul _ (isUnit_iff_ne_zero.2 hN)
  have h2 : ∑ j, (N⁻¹ * N) i j • v j = 0 := by
    simp only [Matrix.mul_apply, Finset.sum_smul, mul_smul]
    rw [Finset.sum_comm]
    simp only [← Finset.smul_sum, h, smul_zero, Finset.sum_const_zero]
  rw [h1] at h2
  simpa [Matrix.one_apply, ite_smul] using h2

theorem algebraic_y [Finite T] (A : Us g) : IsAlgebraic (Polynomial ℚ) (y g A.1) := by
  classical
  have := (finite_Us g).fintype
  let L := FractionRing (PowerSeries ℚ)
  let K := FractionRing (Polynomial ℚ)
  let ψ : PowerSeries ℚ →+* L := algebraMap _ _
  have hψ : Function.Injective ψ := IsFractionRing.injective _ _
  have hinj : Function.Injective (algebraMap (Polynomial ℚ) L) := by
    rw [IsScalarTower.algebraMap_eq (Polynomial ℚ) (PowerSeries ℚ) L]
    refine hψ.comp fun a b h => Polynomial.coe_injective ℚ ?_
    simpa [PowerSeries.algebraMap_apply'] using h
  have : FaithfulSMul (Polynomial ℚ) L := (faithfulSMul_iff_algebraMap_injective _ _).2 hinj
  letI : Algebra K L := FractionRing.liftAlgebra (Polynomial ℚ) L
  have : IsScalarTower (Polynomial ℚ) K L := FractionRing.isScalarTower_liftAlgebra _ _
  have key : ∀ A : Us g, IsAlgebraic K (ψ (y g A.1)) := by
    refine algebraic_of_derivation _ fun E M _ _ _ _ D y' hy' => ?_
    let z : g.NT → E := fun A => if h : A ∈ Us g then y' ⟨A, h⟩ else 0
    have hzy (A : Us g) : z A.1 = y' A := dif_pos A.2
    let x : E := algebraMap K E (algebraMap (Polynomial ℚ) K Polynomial.X)
    have hx : (x : L) = ψ PowerSeries.X := by
      change algebraMap K L (algebraMap (Polynomial ℚ) K Polynomial.X) = _
      rw [← IsScalarTower.algebraMap_apply, IsScalarTower.algebraMap_apply (Polynomial ℚ) (PowerSeries ℚ) L]
      congr 1; exact Polynomial.coe_X
    have hz : (fun A => algebraMap E L (z A)) = fun A => ψ (y g A) := by
      funext A
      by_cases h : A ∈ Us g
      · simp only [z, dif_pos h]; exact hy' ⟨A, h⟩
      · simp only [z, dif_neg h, y, if_neg h, map_zero]
    have hDx : D x = 0 := D.map_algebraMap _
    have heq (A : Us g) : z A.1 = ∑ r ∈ Ru g A.1, mono x z r.output := by
      apply (algebraMap E L).injective
      rw [map_sum, congrFun hz A.1, y_eq A.2, map_sum]
      refine Finset.sum_congr rfl fun r _ => ?_
      rw [map_mono, map_mono, hz]; congr 1; exact hx.symm
    have hJ : ((1 - Matrix.of (J x z) : Matrix (Us g) (Us g) E).map (algebraMap E L)) = (1 - Matrix.of (J (PowerSeries.X : PowerSeries ℚ) (y g)) : Matrix (Us g) (Us g) _).map ψ := by
      refine Matrix.ext fun A B => ?_
      simp only [Matrix.map_apply, Matrix.sub_apply, map_sub, Matrix.of_apply, J, map_sum, map_dm, hz]
      rw [show algebraMap E L x = ψ PowerSeries.X from hx]
      congr 1
      simp only [Matrix.one_apply]; split_ifs <;> simp
    have hdet : (1 - Matrix.of (J x z) : Matrix (Us g) (Us g) E).det ≠ 0 := by
      intro h
      have h1 : algebraMap E L (1 - Matrix.of (J x z) : Matrix (Us g) (Us g) E).det = ψ (1 - Matrix.of (J (PowerSeries.X : PowerSeries ℚ) (y g)) : Matrix (Us g) (Us g) _).det := by
        rw [RingHom.map_det, RingHom.map_det]; exact congrArg Matrix.det hJ
      rw [h, map_zero] at h1
      exact det_ne_zero (hψ (h1.symm.trans (map_zero ψ).symm))
    intro A
    rw [← hzy]
    refine eq_zero_of_det _ hdet (fun A : Us g => D (z A.1)) (fun A => ?_) A
    have h1 : D (z A.1) = ∑ B : Us g, J x z A B • D (z B.1) := by
      rw [heq A, map_sum]
      simp only [J, Finset.sum_smul]
      rw [Finset.sum_comm]
      refine Finset.sum_congr rfl fun r hr => ?_
      refine derivation_mono x z D hDx (fun B : Us g => B.1) Subtype.val_injective _ fun B hB => ?_
      exact ⟨⟨B, mem_Us_of_mem (Ru_good A.2 hr) (Ru_prod hr) hB⟩, rfl⟩
    simp only [Matrix.sub_apply, sub_smul, Finset.sum_sub_distrib, Matrix.of_apply]
    rw [← h1]
    simp [Matrix.one_apply, ite_smul]
  exact (isAlgebraic_algebraMap_iff hψ).1 ((IsFractionRing.isAlgebraic_iff (Polynomial ℚ) K L).2 (key A))

end main

/-- Q19323571, **Chomsky–Schützenberger enumeration theorem**: if `g` is an unambiguous context-free grammar over a finite alphabet and `a n` is the
number of the words of length `n` in the language of `g`, then the power series with the coefficients `a n` is algebraic over `ℚ[X]` (equivalently
over the field `ℚ(X)`). -/
theorem chomsky_schutzenberger_enumeration [Finite T] (g : ContextFreeGrammar T) (hg : Unambiguous g) :
    IsAlgebraic (Polynomial ℚ) (PowerSeries.mk fun n => ({w ∈ g.language | w.length = n}.ncard : ℚ)) := by
  have h1 : g.language = {w | Der g [.nonterminal g.initial] w} := Set.ext fun w => mem_language
  change IsAlgebraic (Polynomial ℚ) (gf g.language)
  rw [h1]
  by_cases h : Prod g [.nonterminal g.initial]
  · have hS : g.initial ∈ Us g := ⟨hg, h⟩
    have := algebraic_y ⟨g.initial, hS⟩
    rwa [y, if_pos hS] at this
  · have h2 : {w | Der g [.nonterminal g.initial] w} = ∅ := by
      ext w
      simp only [Set.mem_ofPred_eq, Set.mem_empty_iff_false, iff_false]
      intro hw
      obtain ⟨ρ, hw⟩ := der_iff_left.1 hw
      exact h ⟨ρ, w, hw⟩
    rw [h2, gf_empty]; exact isAlgebraic_zero

end Thousand.Logic4Enumeration
