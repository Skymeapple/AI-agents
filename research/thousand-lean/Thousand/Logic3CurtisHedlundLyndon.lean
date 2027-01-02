import Mathlib.Topology.Constructions
import Mathlib.Topology.Compactness.Compact
import Mathlib.Topology.Separation.Basic
import Mathlib.Tactic

/-! # The Curtis–Hedlund–Lyndon theorem -/

namespace Thousand.Logic3CurtisHedlundLyndon

/-- The translation of a configuration. -/
def shift {G A : Type*} [AddMonoid G] (g : G) (x : G → A) : G → A := fun h => x (g + h)

/-- `X` is a shift space: a closed set of configurations that is stable under translations. -/
structure IsShiftSpace {G A : Type*} [AddMonoid G] [TopologicalSpace A] (X : Set (G → A)) : Prop where
  closed : IsClosed X
  shift_mem : ∀ g, ∀ x ∈ X, shift g x ∈ X

section

variable {G A B : Type*} [TopologicalSpace A] [DiscreteTopology A] [TopologicalSpace B] [DiscreteTopology B]

theorem cylinder_mem_nhds (x : G → A) (S : Finset G) : {y : G → A | ∀ s ∈ S, y s = x s} ∈ nhds x := by
  have : {y : G → A | ∀ s ∈ S, y s = x s} = (↑S : Set G).pi fun s => {x s} := by ext y; simp [Set.mem_pi]
  rw [this]
  exact set_pi_mem_nhds S.finite_toSet fun s _ => by simp

theorem exists_cylinder {x : G → A} {U : Set (G → A)} (hU : U ∈ nhds x) :
    ∃ S : Finset G, {y : G → A | ∀ s ∈ S, y s = x s} ⊆ U := by
  rw [nhds_pi, Filter.mem_pi] at hU
  obtain ⟨I, hI, t, ht, h⟩ := hU
  refine ⟨hI.toFinset, fun y hy => h fun s hs => ?_⟩
  have : y s = x s := hy s (hI.mem_toFinset.2 hs)
  rw [this]; exact mem_of_mem_nhds (ht s)

/-- A continuous function on a compact set of configurations with discrete values depends on finitely many
coordinates. -/
theorem exists_window {X : Set (G → A)} (hX : IsCompact X) {f : X → B} (hf : Continuous f) :
    ∃ S : Finset G, ∀ x y : X, (∀ s ∈ S, (x : G → A) s = (y : G → A) s) → f x = f y := by
  classical
  have h1 (x : X) : ∃ S : Finset G, ∀ y : X, (∀ s ∈ S, (y : G → A) s = (x : G → A) s) → f y = f x := by
    have h2 : f ⁻¹' {f x} ∈ nhds x := hf.continuousAt.preimage_mem_nhds (by simp)
    rw [nhds_subtype_eq_comap, Filter.mem_comap] at h2
    obtain ⟨U, hU, h3⟩ := h2
    obtain ⟨S, hS⟩ := exists_cylinder hU
    exact ⟨S, fun y hy => h3 (hS hy)⟩
  choose S hS using h1
  obtain ⟨t, ht⟩ := hX.elim_nhds_subcover' (fun x hx => {y | ∀ s ∈ S ⟨x, hx⟩, y s = x s})
    fun x hx => cylinder_mem_nhds x _
  refine ⟨t.biUnion S, fun x y hxy => ?_⟩
  obtain ⟨z, hz, h⟩ := Set.mem_iUnion₂.1 (ht y.2)
  rw [hS z y h, hS z x fun s hs => ?_]
  rw [hxy s (Finset.mem_biUnion.2 ⟨z, hz, hs⟩)]
  exact h s hs

end

/-- A map between shift spaces is a cellular automaton (a sliding block code) if there are a finite window `S`
and a local rule `φ` such that the value of `F x` at the place `g` is the value of `φ` at the pattern of `x` in
the window that is moved to `g`. -/
def IsCellularAutomaton {G A B : Type*} [AddMonoid G] {X : Set (G → A)} (F : X → G → B) : Prop :=
  ∃ (S : Finset G) (φ : (S → A) → B), ∀ (x : X) (g : G), F x g = φ fun s => (x : G → A) (g + s)

/-- Q5195996, **Curtis–Hedlund–Lyndon theorem**, for shift spaces over an arbitrary monoid `G` with a finite
alphabet `A` with the discrete topology: a map `F` from a shift space `X` to the configurations over a discrete
alphabet `B` is a cellular automaton if and only if it is continuous for the product topologies and commutes
with all translations. -/
theorem curtis_hedlund_lyndon {G A B : Type*} [AddMonoid G] [Finite A] [Nonempty B] [TopologicalSpace A]
    [DiscreteTopology A] [TopologicalSpace B] [DiscreteTopology B] {X : Set (G → A)} (hX : IsShiftSpace X)
    (F : X → G → B) :
    IsCellularAutomaton F ↔
      Continuous F ∧ ∀ (g : G) (x : X), F ⟨shift g x, hX.shift_mem g x x.2⟩ = shift g (F x) := by
  classical
  constructor
  · rintro ⟨S, φ, h⟩
    refine ⟨continuous_pi fun g => ?_, fun g x => funext fun k => ?_⟩
    · have h1 : (fun x : X => F x g) = φ ∘ fun (x : X) (s : S) => (x : G → A) (g + s) := funext fun x => h x g
      rw [h1]
      exact continuous_of_discreteTopology.comp (continuous_pi fun s => (continuous_apply _).comp continuous_subtype_val)
    · rw [h]
      change _ = F x (g + k)
      rw [h]
      congr 1
      funext s
      change (x : G → A) (g + (k + s)) = (x : G → A) (g + k + s)
      rw [add_assoc]
  · rintro ⟨hc, hs⟩
    obtain ⟨S, hS⟩ := exists_window hX.closed.isCompact (f := fun x => F x 0) ((continuous_apply 0).comp hc)
    refine ⟨S, fun p => if h : ∃ y : X, ∀ s : S, (y : G → A) s = p s then F h.choose 0 else Classical.arbitrary B,
      fun x g => ?_⟩
    have hex : ∃ y : X, ∀ s : S, (y : G → A) s = (x : G → A) (g + s) :=
      ⟨⟨shift g x, hX.shift_mem g x x.2⟩, fun s => rfl⟩
    refine Eq.trans ?_ (dif_pos hex).symm
    have h1 : F x g = F ⟨shift g x, hX.shift_mem g x x.2⟩ 0 := by
      rw [hs]; change _ = F x (g + 0); rw [add_zero]
    rw [h1]
    exact hS _ _ fun s hs => (hex.choose_spec ⟨s, hs⟩).symm

/-- The theorem in its classical form: a map from the bi-infinite sequences over a finite alphabet to
themselves has the form `F x i = φ (x (i - r), …, x (i + r))` if and only if it is continuous and commutes with
the shift `x ↦ (i ↦ x (i + 1))`. -/
theorem curtis_hedlund_lyndon_int {A : Type*} [Finite A] [Nonempty A] [TopologicalSpace A] [DiscreteTopology A]
    (F : (ℤ → A) → ℤ → A) :
    (∃ (r : ℕ) (φ : (Finset.Icc (-(r : ℤ)) r → A) → A), ∀ x i, F x i = φ fun s => x (i + s)) ↔
      Continuous F ∧ ∀ x, F (fun i => x (i + 1)) = fun i => F x (i + 1) := by
  have hX : IsShiftSpace (Set.univ : Set (ℤ → A)) := ⟨isClosed_univ, fun _ _ _ => trivial⟩
  have key := curtis_hedlund_lyndon hX fun x => F x
  have hcont : (Continuous fun x : (Set.univ : Set (ℤ → A)) => F x) ↔ Continuous F :=
    ⟨fun h => h.comp (f := fun x : ℤ → A => (⟨x, trivial⟩ : (Set.univ : Set (ℤ → A)))) (by fun_prop),
      fun h => h.comp continuous_subtype_val⟩
  constructor
  · rintro ⟨r, φ, h⟩
    obtain ⟨h1, h2⟩ := key.1 ⟨_, φ, fun x g => h x g⟩
    refine ⟨hcont.1 h1, fun x => ?_⟩
    have h3 := h2 1 ⟨x, trivial⟩
    have e (y : ℤ → A) : shift 1 y = fun i => y (i + 1) := funext fun i => congrArg y (add_comm 1 i)
    exact (congrArg F (e x).symm).trans (h3.trans (e _))
  · rintro ⟨h1, h2⟩
    have e1 (y : ℤ → A) (n : ℕ) : F (fun i => y (i + n)) = fun i => F y (i + n) := by
      induction n with
      | zero => simp
      | succ n ih =>
        have h3 := h2 fun i => y (i + n)
        rw [ih] at h3
        have e3 : (fun i : ℤ => y (i + ((n + 1 : ℕ) : ℤ))) = fun i => y (i + 1 + n) := by
          funext i; exact congrArg y (by push_cast; ring)
        rw [e3, h3]
        funext i; exact congrArg (F y) (by push_cast; ring)
    have e2 (y : ℤ → A) (g : ℤ) : F (fun i => y (i + g)) = fun i => F y (i + g) := by
      obtain ⟨n, rfl | rfl⟩ := g.eq_nat_or_neg
      · exact e1 y n
      · have h3 := e1 (fun i => y (i + -(n : ℤ))) n
        have e3 : (fun i : ℤ => y (i + n + -(n : ℤ))) = y := by funext i; exact congrArg y (by ring)
        rw [e3] at h3
        funext i
        rw [h3]; exact congrArg _ (by ring)
    obtain ⟨S, φ, h⟩ := key.2 ⟨hcont.2 h1, fun g x => by
      have h3 := e2 x g
      have e4 (y : ℤ → A) : shift g y = fun i => y (i + g) := funext fun i => congrArg y (add_comm g i)
      rw [e4 (F x), ← h3]
      exact congrArg F (e4 x)⟩
    let r : ℕ := S.sup Int.natAbs
    have hr (s : S) : (s : ℤ) ∈ Finset.Icc (-(r : ℤ)) r := by
      have : (s : ℤ).natAbs ≤ r := Finset.le_sup (f := Int.natAbs) s.2
      rw [Finset.mem_Icc]; omega
    exact ⟨r, fun p => φ fun s => p ⟨s, hr s⟩, fun x i => h ⟨x, trivial⟩ i⟩

end Thousand.Logic3CurtisHedlundLyndon
