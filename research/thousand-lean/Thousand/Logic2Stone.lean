import Mathlib.Order.PrimeSeparator
import Mathlib.Order.PrimeIdeal
import Mathlib.Topology.Sets.Closeds
import Mathlib.Topology.Separation.Hausdorff
import Mathlib.Topology.Connected.TotallyDisconnected
import Mathlib.Topology.Compactness.Compact
import Mathlib.Order.Hom.BoundedLattice
import Mathlib.Tactic

/-! # Stone's representation theorem for Boolean algebras -/

open Set TopologicalSpace

universe u

namespace Thousand.Logic2Stone

variable (B : Type u) [BooleanAlgebra B]

/-- The Stone space of `B`: the homomorphisms from `B` to the Boolean algebra with two elements (that is,
the ultrafilters of `B`), with the topology of pointwise convergence. -/
def StoneSpace : Type u := {f : B → Bool // f ⊤ = true ∧ f ⊥ = false ∧
  (∀ a b, f (a ⊓ b) = (f a && f b)) ∧ ∀ a b, f (a ⊔ b) = (f a || f b)}

instance : TopologicalSpace (StoneSpace B) := instTopologicalSpaceSubtype

instance : T2Space (StoneSpace B) := inferInstanceAs (T2Space (Subtype _))

instance : TotallyDisconnectedSpace (StoneSpace B) :=
  inferInstanceAs (TotallyDisconnectedSpace (Subtype _))

instance : CompactSpace (StoneSpace B) := by
  have h (x : B) : Continuous fun f : B → Bool => f x := continuous_apply x
  have h2 (op : Bool → Bool → Bool) (x y : B) : Continuous fun f : B → Bool => op (f x) (f y) :=
    (continuous_of_discreteTopology (f := fun p : Bool × Bool => op p.1 p.2)).comp
      ((h x).prodMk (h y))
  have e : {f : B → Bool | f ⊤ = true ∧ f ⊥ = false ∧
      (∀ a b, f (a ⊓ b) = (f a && f b)) ∧ ∀ a b, f (a ⊔ b) = (f a || f b)} =
      {f | f ⊤ = true} ∩ ({f | f ⊥ = false} ∩ ((⋂ a, ⋂ b, {f | f (a ⊓ b) = (f a && f b)}) ∩
        ⋂ a, ⋂ b, {f | f (a ⊔ b) = (f a || f b)})) := by
    ext f; simp
  suffices hc : IsClosed {f : B → Bool | f ⊤ = true ∧ f ⊥ = false ∧
      (∀ a b, f (a ⊓ b) = (f a && f b)) ∧ ∀ a b, f (a ⊔ b) = (f a || f b)} from
    isCompact_iff_compactSpace.1 hc.isCompact
  rw [e]
  exact (isClosed_eq (h _) continuous_const).inter ((isClosed_eq (h _) continuous_const).inter
    ((isClosed_iInter fun a => isClosed_iInter fun b => isClosed_eq (h _) (h2 and a b)).inter
      (isClosed_iInter fun a => isClosed_iInter fun b => isClosed_eq (h _) (h2 or a b))))

variable {B}

theorem continuous_eval (b : B) : Continuous fun f : StoneSpace B => f.1 b :=
  (continuous_apply b).comp continuous_subtype_val

theorem map_compl (f : StoneSpace B) (b : B) : f.1 bᶜ = !f.1 b := by
  have h1 := f.2.2.2.1 b bᶜ
  have h2 := f.2.2.2.2 b bᶜ
  rw [inf_compl_eq_bot, f.2.2.1] at h1
  rw [sup_compl_eq_top, f.2.1] at h2
  generalize f.1 b = x at *
  generalize f.1 bᶜ = y at *
  revert x y; decide

/-- The clopen set of the points at which `b` is true. -/
def basic (b : B) : Clopens (StoneSpace B) :=
  ⟨{f | f.1 b = true}, (isClopen_discrete {true}).preimage (continuous_eval b)⟩

theorem mem_basic {b : B} {f : StoneSpace B} : f ∈ basic b ↔ f.1 b = true := Iff.rfl

theorem basic_sup (a b : B) : basic (a ⊔ b) = basic a ⊔ basic b := by
  ext f
  change f.1 (a ⊔ b) = true ↔ f.1 a = true ∨ f.1 b = true
  rw [f.2.2.2.2]; simp

/-- A nonzero element is true at some point (from the prime ideal theorem). -/
theorem exists_point {a : B} (ha : a ≠ ⊥) : ∃ f : StoneSpace B, f.1 a = true := by
  classical
  obtain ⟨J, hJ, -, hdisj⟩ := DistribLattice.prime_ideal_of_disjoint_filter_ideal
    (F := Order.PFilter.principal a) (I := Order.Ideal.principal ⊥) (by
      rw [Set.disjoint_left]
      intro x h1 h2
      exact ha (le_bot_iff.1 ((show a ≤ x from h1).trans h2)))
  have haJ : a ∉ J := fun h => Set.disjoint_left.1 hdisj (show a ∈ Order.PFilter.principal a from
    le_refl a) h
  refine ⟨⟨fun b => decide (b ∉ J), ?_, ?_, fun x y => ?_, fun x y => ?_⟩, by simpa using haJ⟩
  · simpa using fun h => haJ (J.lower le_top h)
  · simp
  · have : x ⊓ y ∈ J ↔ x ∈ J ∨ y ∈ J :=
      ⟨hJ.mem_or_mem, fun h => h.elim (J.lower inf_le_left) (J.lower inf_le_right)⟩
    by_cases h1 : x ∈ J <;> by_cases h2 : y ∈ J <;> simp [this, h1, h2]
  · have : x ⊔ y ∈ J ↔ x ∈ J ∧ y ∈ J := Order.Ideal.sup_mem_iff
    by_cases h1 : x ∈ J <;> by_cases h2 : y ∈ J <;> simp [this, h1, h2]

theorem basic_le_iff {a b : B} : basic a ≤ basic b ↔ a ≤ b := by
  constructor
  · intro h
    by_contra hab
    have h1 : a ⊓ bᶜ ≠ ⊥ := fun h => hab (disjoint_compl_right_iff.1 (disjoint_iff.2 h))
    obtain ⟨f, hf⟩ := exists_point h1
    rw [f.2.2.2.1, map_compl] at hf
    have h2 : f.1 a = true ∧ f.1 b = false := by simpa using hf
    have h3 : f.1 b = true := h (mem_basic.2 h2.1)
    rw [h2.2] at h3; exact Bool.false_ne_true h3
  · intro h f hf
    have h1 := f.2.2.2.1 a b
    rw [inf_eq_left.2 h, mem_basic.1 hf] at h1
    exact mem_basic.2 (by simpa using h1.symm)

/-- The sets `basic b` form a base of the topology. -/
theorem exists_basic {U : Set (StoneSpace B)} (hU : IsOpen U) {f : StoneSpace B} (hf : f ∈ U) :
    ∃ b, f ∈ basic b ∧ (basic b : Set (StoneSpace B)) ⊆ U := by
  classical
  obtain ⟨V, hV, rfl⟩ := isOpen_induced_iff.1 hU
  obtain ⟨F, u, hu, hFV⟩ := isOpen_pi_iff.1 hV f.1 hf
  let c (x : B) : B := if f.1 x = true then x else xᶜ
  have hinf (s : Finset B) (g : StoneSpace B) : g.1 (s.inf c) = true ↔ ∀ x ∈ s, g.1 (c x) = true := by
    induction s using Finset.induction_on with
    | empty => simp [g.2.1]
    | insert x s hx ih => rw [Finset.inf_insert, g.2.2.2.1]; simp [← ih]
  have hc (g : StoneSpace B) (x : B) : g.1 (c x) = true ↔ g.1 x = f.1 x := by
    by_cases h : f.1 x = true
    · simp [c, h]
    · simp [c, h, map_compl]
  refine ⟨F.inf c, (hinf F f).2 fun x _ => (hc f x).2 rfl, fun g hg => hFV fun x hx => ?_⟩
  rw [(hc g x).1 ((hinf F g).1 hg x hx)]
  exact (hu x hx).2

theorem basic_surjective : Function.Surjective (basic (B := B)) := by
  classical
  intro U
  choose! b hb1 hb2 using fun f (hf : f ∈ (U : Set (StoneSpace B))) => exists_basic U.isClopen.isOpen hf
  obtain ⟨t, htU, ht⟩ := U.isClopen.isClosed.isCompact.elim_nhds_subcover (fun f => basic (b f))
    fun f hf => (basic (b f)).isClopen.isOpen.mem_nhds (hb1 f hf)
  have hsup (s : Finset (StoneSpace B)) (g : StoneSpace B) :
      g ∈ basic (s.sup b) ↔ ∃ f ∈ s, g ∈ basic (b f) := by
    induction s using Finset.induction_on with
    | empty => simp [mem_basic, g.2.2.1]
    | insert x s hx ih =>
      rw [Finset.sup_insert, basic_sup]
      change g ∈ basic (b x) ∨ g ∈ basic (s.sup b) ↔ _
      rw [ih]; simp
  refine ⟨t.sup b, ?_⟩
  ext g
  refine (hsup t g).trans ⟨?_, fun hg => ?_⟩
  · rintro ⟨f, hf, hg⟩; exact hb2 f (htU f hf) hg
  · simpa using ht hg

variable (B) in
/-- Q1166774, **Stone's representation theorem for Boolean algebras**: the map that sends `b` to the set of
the points of the Stone space at which `b` is true is an isomorphism of the Boolean algebra `B` with the
algebra of the clopen subsets of its Stone space, which is a compact, Hausdorff and totally disconnected
space (see the instances above). -/
noncomputable def stone : B ≃o Clopens (StoneSpace B) :=
  RelIso.ofSurjective (OrderEmbedding.ofMapLEIff basic fun _ _ => basic_le_iff) basic_surjective

/-- Q1166774, **Stone's representation theorem for Boolean algebras**, in the form of an existence
statement: every Boolean algebra is isomorphic to the algebra of clopen sets of a compact, Hausdorff,
totally disconnected space. -/
theorem exists_stone_space (B : Type u) [BooleanAlgebra B] :
    ∃ (X : Type u) (_ : TopologicalSpace X), CompactSpace X ∧ T2Space X ∧ TotallyDisconnectedSpace X ∧
      Nonempty (B ≃o Clopens X) :=
  ⟨StoneSpace B, inferInstance, inferInstance, inferInstance, inferInstance, ⟨stone B⟩⟩

/-- In particular every Boolean algebra is isomorphic to a field of sets: there is an injective map to
the subsets of some set that respects finite joins, finite meets and complements. -/
theorem exists_field_of_sets (B : Type u) [BooleanAlgebra B] :
    ∃ (X : Type u) (φ : B → Set X), Function.Injective φ ∧ φ ⊤ = univ ∧ φ ⊥ = ∅ ∧
      (∀ a b, φ (a ⊔ b) = φ a ∪ φ b) ∧ (∀ a b, φ (a ⊓ b) = φ a ∩ φ b) ∧ ∀ a, φ aᶜ = (φ a)ᶜ := by
  refine ⟨StoneSpace B, fun b => {f | f.1 b = true}, fun a b h => ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact (stone B).injective (show basic a = basic b from Clopens.ext h)
  · ext f; simp [f.2.1]
  · ext f; simp [f.2.2.1]
  · intro a b; ext f; simp [f.2.2.2.2]
  · intro a b; ext f; simp [f.2.2.2.1]
  · intro a; ext f; simp [map_compl]

end Thousand.Logic2Stone
