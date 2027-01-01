import Mathlib.GroupTheory.Perm.Cycle.Basic
import Mathlib.Combinatorics.SimpleGraph.Acyclic
import Mathlib.Combinatorics.SimpleGraph.DegreeSum
import Mathlib.Tactic

/-! # Grinberg's theorem

Plane graphs are given as combinatorial maps: a finite set `D` of darts (edges with a direction), the involution `α` that
reverses a dart, and the permutation `σ` that turns a dart around its starting vertex to the next dart. The vertices,
edges and faces are the orbits of `σ`, `α` and `σ ∘ α`. Loops and multiple edges are allowed. -/

namespace Thousand.Grinberg

open Finset Equiv

/-- A connected plane (multi)graph with the set of darts `D`, where planarity is Euler's formula. -/
structure PlaneMap (D : Type) [Fintype D] where
  σ : Perm D
  α : Perm D
  invol : ∀ d, α (α d) = d
  noFix : ∀ d, α d ≠ d
  connected : ∀ d e, ∃ g ∈ Subgroup.closure {σ, α}, g d = e
  euler : (Nat.card (Quotient (Perm.SameCycle.setoid σ)) : ℤ) - Nat.card (Quotient (Perm.SameCycle.setoid α)) +
    Nat.card (Quotient (Perm.SameCycle.setoid (σ * α))) = 2

variable {D : Type} [Fintype D]

namespace PlaneMap

variable (M : PlaneMap D)

/-- The vertices. -/
abbrev Vertex : Type := Quotient (Perm.SameCycle.setoid M.σ)

/-- The faces. -/
abbrev Face : Type := Quotient (Perm.SameCycle.setoid (M.σ * M.α))

/-- The vertex where a dart starts. -/
def vertex (d : D) : M.Vertex := Quotient.mk _ d

/-- The face on a fixed side (say, the left) of a dart; the face on the other side of the edge is `face (α d)`. -/
def face (d : D) : M.Face := Quotient.mk _ d

open Classical in
/-- The number of sides of a face (an edge with the face on both sides counts twice). -/
noncomputable def sides (f : M.Face) : ℕ := #{d | M.face d = f}

/-- A Hamiltonian cycle with `n` vertices: darts `c 0, …, c (n-1)` such that `c i` ends where `c (i+1)` starts (indices
modulo `n`), which start at every vertex exactly once and belong to different edges. -/
structure HamiltonianCycle (n : ℕ) [NeZero n] where
  c : Fin n → D
  next : ∀ i, M.vertex (M.α (c i)) = M.vertex (c (i + 1))
  visits : Function.Bijective fun i => M.vertex (c i)
  edges : ∀ i j, M.α (c i) ≠ c j

variable {M} {n : ℕ} [NeZero n] (C : M.HamiltonianCycle n)

/-- The edge of the dart `d` belongs to the cycle. -/
def HamiltonianCycle.On (d : D) : Prop := ∃ i, d = C.c i ∨ d = M.α (C.c i)

/-- Two faces are on the same side of the cycle: one can go from one to the other across edges that are not in the
cycle. -/
def HamiltonianCycle.SameSide : M.Face → M.Face → Prop :=
  Relation.EqvGen fun f g => ∃ d, ¬ C.On d ∧ M.face d = f ∧ M.face (M.α d) = g

/-! ### The proof -/

theorem face_turn (d : D) : M.face (M.σ d) = M.face (M.α d) := by
  refine (Quotient.sound (?_ : Perm.SameCycle (M.σ * M.α) (M.α d) (M.σ d))).symm
  exact ⟨1, by simp [M.invol]⟩

theorem C_on_alpha {d : D} (h : C.On (M.α d)) : C.On d := by
  obtain ⟨i, h | h⟩ := h
  · exact ⟨i, .inr (by rw [← h, M.invol])⟩
  · exact ⟨i, .inl (M.α.injective h)⟩

theorem sameSide_turn {d : D} (h : ¬ C.On d) : C.SameSide (M.face d) (M.face (M.σ d)) := by
  rw [face_turn]; exact .rel _ _ ⟨d, h, rfl, rfl⟩

theorem sameSide_pow {d : D} (k : ℕ) (h : ∀ j < k, ¬ C.On ((M.σ ^ j) d)) :
    C.SameSide (M.face d) (M.face ((M.σ ^ k) d)) := by
  induction k with
  | zero => exact .refl _
  | succ k ih =>
    refine .trans _ _ _ (ih fun j hj => h j (by omega)) ?_
    rw [pow_succ', Perm.mul_apply]
    exact sameSide_turn C (h k (by omega))

theorem on_at {y : D} (hy : C.On y) {i : Fin n} (h : M.vertex y = M.vertex (C.c (i + 1))) :
    y = C.c (i + 1) ∨ y = M.α (C.c i) := by
  obtain ⟨j, rfl | rfl⟩ := hy
  · left; rw [C.visits.1 h]
  · right; rw [C.next j] at h
    rw [add_right_cancel (C.visits.1 h)]

theorem vertex_pow (k : ℕ) (d : D) : M.vertex ((M.σ ^ k) d) = M.vertex d :=
  (Quotient.sound (⟨k, by simp⟩ : Perm.SameCycle M.σ d ((M.σ ^ k) d))).symm

theorem exists_pow {d e : D} (h : M.vertex d = M.vertex e) : ∃ k : ℕ, (M.σ ^ k) d = e := by
  obtain ⟨k, -, hk⟩ := (Quotient.exact h : Perm.SameCycle M.σ d e).exists_pow_eq'
  exact ⟨k, hk⟩

/-- Turning from one cycle dart at a vertex to the other one. -/
theorem sameSide_between {x y : D} (hxy : M.vertex x = M.vertex y)
    (hon : ∀ z, C.On z → M.vertex z = M.vertex y → z = y ∨ z = x) :
    C.SameSide (M.face (M.σ x)) (M.face y) := by
  classical
  have hv : M.vertex (M.σ x) = M.vertex x := by simpa using vertex_pow (M := M) 1 x
  have hex := exists_pow (hv.trans hxy)
  have hk := Nat.find_spec hex
  have hmin := fun m (h : m < Nat.find hex) => Nat.find_min hex h
  rw [← hk]
  refine sameSide_pow C _ fun j hj hcon => ?_
  have h1 := hon _ hcon (by rw [vertex_pow, hv, hxy])
  rcases h1 with h1 | h1
  · exact hmin j hj h1
  · have h2 : (M.σ ^ (j + 1)) (M.σ x) = M.σ x := by rw [pow_succ', Perm.mul_apply, h1]
    refine hmin (Nat.find hex - (j + 1)) (by omega) ?_
    refine Eq.trans ?_ hk
    conv_rhs => rw [show Nat.find hex = (Nat.find hex - (j + 1)) + (j + 1) by omega, pow_add, Perm.mul_apply, h2]

theorem left_step (i : Fin n) : C.SameSide (M.face (C.c i)) (M.face (C.c (i + 1))) := by
  have := sameSide_between C (C.next i) fun z hz h => on_at C hz h
  rwa [face_turn, M.invol] at this

theorem right_step (i : Fin n) : C.SameSide (M.face (M.α (C.c (i + 1)))) (M.face (M.α (C.c i))) := by
  have := sameSide_between C (C.next i).symm fun z hz h => (on_at C hz (h.trans (C.next i))).symm
  rwa [face_turn] at this

theorem left_all (i : Fin n) : C.SameSide (M.face (C.c 0)) (M.face (C.c i)) := by
  have : ∀ k : ℕ, C.SameSide (M.face (C.c 0)) (M.face (C.c (Fin.ofNat n k))) := by
    intro k
    induction k with
    | zero => exact .refl _
    | succ k ih =>
      have e : Fin.ofNat n (k + 1) = Fin.ofNat n k + 1 := by ext; simp [Fin.add_def]
      rw [e]; exact ih.trans _ _ _ (left_step C _)
  simpa using this i

theorem right_all (i : Fin n) : C.SameSide (M.face (M.α (C.c 0))) (M.face (M.α (C.c i))) := by
  have : ∀ k : ℕ, C.SameSide (M.face (M.α (C.c 0))) (M.face (M.α (C.c (Fin.ofNat n k)))) := by
    intro k
    induction k with
    | zero => exact .refl _
    | succ k ih =>
      have e : Fin.ofNat n (k + 1) = Fin.ofNat n k + 1 := by ext; simp [Fin.add_def]
      rw [e]; exact ih.trans _ _ _ (right_step C _).symm
  simpa using this i

theorem every_face (f : M.Face) : C.SameSide (M.face (C.c 0)) f ∨ C.SameSide (M.face (M.α (C.c 0))) f := by
  classical
  obtain ⟨d, rfl⟩ := Quotient.exists_rep f
  obtain ⟨i, hi⟩ := C.visits.2 (M.vertex d)
  have hex : ∃ k : ℕ, C.On ((M.σ ^ k) d) := by
    obtain ⟨k, hk⟩ := exists_pow hi.symm
    exact ⟨k, i, .inl hk⟩
  have h1 := sameSide_pow C _ fun j hj => Nat.find_min hex hj
  obtain ⟨j, h | h⟩ := Nat.find_spec hex
  · rw [h] at h1; exact .inl ((left_all C j).trans _ _ _ h1.symm)
  · rw [h] at h1; exact .inr ((right_all C j).trans _ _ _ h1.symm)

/-! ### Counting -/

/-- Faces joined by an edge that is not in the cycle. -/
def dual : SimpleGraph M.Face := SimpleGraph.fromRel fun f g => ∃ d, ¬ C.On d ∧ M.face d = f ∧ M.face (M.α d) = g

theorem dual_adj {f g : M.Face} : (dual C).Adj f g ↔ f ≠ g ∧ ∃ d, ¬ C.On d ∧ M.face d = f ∧ M.face (M.α d) = g := by
  rw [dual, SimpleGraph.fromRel_adj]
  refine and_congr_right fun _ => ⟨?_, .inl⟩
  rintro (h | ⟨d, h1, h2, h3⟩)
  · exact h
  · exact ⟨M.α d, fun h => h1 (C_on_alpha C h), h3, by rw [M.invol]; exact h2⟩

theorem sameSide_iff {f g : M.Face} : C.SameSide f g ↔ (dual C).Reachable f g := by
  constructor
  · intro h
    induction h with
    | rel f g h =>
      by_cases hfg : f = g
      · rw [hfg]
      · exact ((dual_adj C).2 ⟨hfg, h⟩).reachable
    | refl => exact .rfl
    | symm _ _ _ ih => exact ih.symm
    | trans _ _ _ _ _ ih1 ih2 => exact ih1.trans ih2
  · rintro ⟨p⟩
    induction p with
    | nil => exact .refl _
    | cons h p ih => exact .trans _ _ _ (.rel _ _ ((dual_adj C).1 h).2) ih

open Classical in
/-- In a component with `k` faces there are at least `2 (k - 1)` darts outside the cycle. -/
theorem component_le (f : M.Face) :
    2 * #{g | C.SameSide f g} ≤ #{d | ¬ C.On d ∧ C.SameSide f (M.face d)} + 2 := by
  let K := (dual C).connectedComponentMk f
  have hK : ∀ g, g ∈ K.supp ↔ C.SameSide f g := fun g => by
    rw [SimpleGraph.ConnectedComponent.mem_supp_iff, SimpleGraph.ConnectedComponent.eq, sameSide_iff]
    exact ⟨fun h => h.symm, fun h => h.symm⟩
  have h1 := K.connected_toSimpleGraph.card_vert_le_card_edgeSet_add_one
  have h2 := K.toSimpleGraph.sum_degrees_eq_twice_card_edges
  rw [← SimpleGraph.dart_card_eq_sum_degrees] at h2
  have h3 : Nat.card K = #{g | C.SameSide f g} := by
    rw [← Fintype.card_subtype, ← Nat.card_eq_fintype_card]
    exact Nat.card_congr (Equiv.subtypeEquivRight hK)
  have h4 : Fintype.card K.toSimpleGraph.Dart ≤ #{d | ¬ C.On d ∧ C.SameSide f (M.face d)} := by
    have hd : ∀ x : K.toSimpleGraph.Dart, ∃ d, ¬ C.On d ∧ M.face d = x.fst.1 ∧ M.face (M.α d) = x.snd.1 := fun x =>
      ((dual_adj C).1 x.adj).2
    choose g hg1 hg2 hg3 using hd
    rw [← card_univ]
    refine card_le_card_of_injOn g (fun x _ => ?_) fun x _ y _ hxy => ?_
    · simp only [coe_filter, mem_univ, true_and, Set.mem_setOf_eq]
      exact ⟨hg1 x, by rw [hg2]; exact (hK _).1 x.fst.2⟩
    · apply SimpleGraph.Dart.ext
      refine Prod.ext (Subtype.ext ?_) (Subtype.ext ?_)
      · exact (hg2 x).symm.trans ((congrArg M.face hxy).trans (hg2 y))
      · exact (hg3 x).symm.trans ((congrArg (fun d => M.face (M.α d)) hxy).trans (hg3 y))
  have h5 : Nat.card K.toSimpleGraph.edgeSet = #K.toSimpleGraph.edgeFinset := by
    rw [Nat.card_eq_fintype_card, SimpleGraph.edgeFinset_card]
  rw [h3, h5] at h1
  omega

open Classical in
theorem card_darts : Fintype.card D = 2 * Nat.card (Quotient (Perm.SameCycle.setoid M.α)) := by
  have h : ∀ q : Quotient (Perm.SameCycle.setoid M.α), #{d : D | (Quotient.mk _ d : Quotient (Perm.SameCycle.setoid M.α)) = q} = 2 := by
    intro q
    obtain ⟨d, rfl⟩ := Quotient.exists_rep q
    rw [card_eq_two]
    refine ⟨d, M.α d, (M.noFix d).symm, ?_⟩
    ext e
    simp only [mem_filter, mem_univ, true_and, mem_insert, mem_singleton]
    constructor
    · intro h
      obtain ⟨k, hk⟩ : Perm.SameCycle M.α d e := (Quotient.exact h : Perm.SameCycle M.α e d).symm
      have h2 : M.α ^ (2 : ℤ) = 1 := by ext d; simp [zpow_ofNat, pow_two, M.invol]
      rcases Int.even_or_odd' k with ⟨m, rfl | rfl⟩
      · rw [zpow_mul, h2, one_zpow] at hk; exact .inl hk.symm
      · rw [zpow_add, zpow_mul, h2, one_zpow, one_mul, zpow_one] at hk; exact .inr hk.symm
    · rintro (rfl | rfl)
      · rfl
      · exact Quotient.sound (⟨1, by simp [M.invol]⟩ : Perm.SameCycle M.α (M.α d) d)
  rw [← card_univ, card_eq_sum_card_fiberwise (f := fun d => (Quotient.mk _ d : Quotient (Perm.SameCycle.setoid M.α)))
    (t := univ) (fun _ _ => mem_univ _), sum_congr rfl fun q _ => h q, sum_const, card_univ, Nat.card_eq_fintype_card,
    smul_eq_mul, mul_comm]

open Classical in
theorem card_on (P : D → Prop) : #{d | C.On d ∧ P d} = #{i | P (C.c i)} + #{i | P (M.α (C.c i))} := by
  have hinj : Function.Injective C.c := fun i j h => C.visits.1 (by simp only [h])
  have : ({d | C.On d ∧ P d} : Finset D) = ({i | P (C.c i)} : Finset (Fin n)).image C.c ∪
      ({i | P (M.α (C.c i))} : Finset (Fin n)).image fun i => M.α (C.c i) := by
    ext d
    simp only [mem_filter, mem_univ, true_and, mem_union, mem_image]
    constructor
    · rintro ⟨⟨i, rfl | rfl⟩, h⟩
      · exact .inl ⟨i, h, rfl⟩
      · exact .inr ⟨i, h, rfl⟩
    · rintro (⟨i, h, rfl⟩ | ⟨i, h, rfl⟩)
      · exact ⟨⟨i, .inl rfl⟩, h⟩
      · exact ⟨⟨i, .inr rfl⟩, h⟩
  rw [this, card_union_of_disjoint, card_image_of_injective _ hinj, card_image_of_injective _ (show Function.Injective fun i => M.α (C.c i) from M.α.injective.comp hinj)]
  rw [disjoint_left]
  rintro _ h h'
  obtain ⟨i, -, rfl⟩ := mem_image.1 h
  obtain ⟨j, -, h⟩ := mem_image.1 h'
  exact C.edges j i h

open Classical in
/-- Q5609384, **Grinberg's theorem**: a Hamiltonian cycle `C` with `n` vertices in a connected plane graph divides the faces
into two classes (`inside` and its complement): faces are in the same class iff they are on the same side of the cycle, and
each edge of the cycle has one face of each class at its sides. In each class the sum of `k - 2` over the faces, `k` the
number of sides, is `n - 2`; so if `f k` and `g k` are the numbers of faces with `k` sides in the two classes then
`∑ k, (k - 2) (f k - g k) = 0`. -/
theorem grinberg (M : PlaneMap D) {n : ℕ} [NeZero n] (C : M.HamiltonianCycle n) :
    ∃ inside : Finset M.Face, (∀ f g, C.SameSide f g ↔ (f ∈ inside ↔ g ∈ inside)) ∧
      (∀ i, M.face (C.c i) ∈ inside ∧ M.face (M.α (C.c i)) ∉ inside) ∧
      ∑ f ∈ inside, ((M.sides f : ℤ) - 2) = n - 2 ∧ ∑ f ∈ insideᶜ, ((M.sides f : ℤ) - 2) = n - 2 ∧
      ∑ k ∈ range (Fintype.card D + 1),
        ((k : ℤ) - 2) * (#{f ∈ inside | M.sides f = k} - #{f ∈ insideᶜ | M.sides f = k}) = 0 := by
  let L : Finset M.Face := {g | C.SameSide (M.face (C.c 0)) g}
  let R : Finset M.Face := {g | C.SameSide (M.face (M.α (C.c 0))) g}
  have memL : ∀ g, g ∈ L ↔ C.SameSide (M.face (C.c 0)) g := fun g => by simp [L]
  have memR : ∀ g, g ∈ R ↔ C.SameSide (M.face (M.α (C.c 0))) g := fun g => by simp [R]
  have hV : Nat.card M.Vertex = n := by
    rw [← Nat.card_congr (Equiv.ofBijective _ C.visits)]; simp
  have heuler := M.euler
  have hdarts := M.card_darts
  have hV' : (Nat.card (Quotient (Perm.SameCycle.setoid M.σ)) : ℤ) = n := by exact_mod_cast hV
  rw [hV'] at heuler
  have hF : Nat.card (Quotient (Perm.SameCycle.setoid (M.σ * M.α))) = #(univ : Finset M.Face) := by
    rw [Nat.card_eq_fintype_card, card_univ]
  rw [hF] at heuler
  have hcov : L ∪ R = univ := by
    ext f; simp only [mem_union, mem_univ, iff_true, memL, memR]; exact every_face C f
  -- darts outside the cycle
  have hoff : #{d | ¬ C.On d} + 2 * n = Fintype.card D := by
    have h1 := card_on C fun _ => True
    simp only [and_true, filter_true, card_univ, Fintype.card_fin] at h1
    have h2 := card_filter_add_card_filter_not (s := (univ : Finset D)) fun d => C.On d
    rw [card_univ] at h2
    omega
  have hL := component_le C (M.face (C.c 0))
  have hR := component_le C (M.face (M.α (C.c 0)))
  change 2 * #L ≤ _ at hL
  change 2 * #R ≤ _ at hR
  have hne : ¬ C.SameSide (M.face (C.c 0)) (M.face (M.α (C.c 0))) := by
    intro h
    have : L = univ := by
      ext f; simp only [mem_univ, iff_true, memL]
      rcases every_face C f with h' | h'
      · exact h'
      · exact h.trans _ _ _ h'
    rw [this] at hL
    have : #{d | ¬ C.On d ∧ C.SameSide (M.face (C.c 0)) (M.face d)} ≤ #{d | ¬ C.On d} :=
      card_le_card fun d hd => by simp only [mem_filter] at hd ⊢; exact ⟨hd.1, hd.2.1⟩
    omega
  have hRL : R = Lᶜ := by
    ext f
    rw [mem_compl, memL, memR]
    constructor
    · intro h h'; exact hne (h'.trans _ _ _ h.symm)
    · intro h; exact (every_face C f).resolve_left h
  have hcard : #L + #R = #(univ : Finset M.Face) := by rw [hRL]; exact card_add_card_compl L
  have hsplit : #{d | ¬ C.On d ∧ C.SameSide (M.face (C.c 0)) (M.face d)} +
      #{d | ¬ C.On d ∧ C.SameSide (M.face (M.α (C.c 0))) (M.face d)} = #{d | ¬ C.On d} := by
    rw [← card_union_of_disjoint]
    · congr 1; ext d
      simp only [mem_union, mem_filter, mem_univ, true_and]
      have := every_face C (M.face d); tauto
    · rw [disjoint_filter]; rintro d - ⟨-, h⟩ ⟨-, h'⟩; exact hne (h.trans _ _ _ h'.symm)
  have hsum : ∀ (S : Finset M.Face) (f : M.Face), (∀ g, g ∈ S ↔ C.SameSide f g) →
      2 * #S = #{d | ¬ C.On d ∧ C.SameSide f (M.face d)} + 2 →
      #{i | C.SameSide f (M.face (C.c i))} + #{i | C.SameSide f (M.face (M.α (C.c i)))} = n →
      ∑ g ∈ S, ((M.sides g : ℤ) - 2) = n - 2 := by
    intro S f hS h1 h2
    have h3 : ∑ g ∈ S, M.sides g = #{d | C.SameSide f (M.face d)} := by
      rw [card_eq_sum_card_fiberwise (f := M.face) (t := S) (fun d hd => (hS _).2 (by simpa using hd))]
      refine sum_congr rfl fun g hg => ?_
      rw [sides, filter_filter]; congr 1; ext d
      simp only [mem_filter, mem_univ, true_and]
      exact ⟨fun h => ⟨h ▸ (hS g).1 hg, h⟩, fun h => h.2⟩
    have h4 := card_on C fun d => C.SameSide f (M.face d)
    have h5 := card_filter_add_card_filter_not (s := ({d | C.SameSide f (M.face d)} : Finset D)) fun d => C.On d
    rw [filter_filter, filter_filter] at h5
    simp only [and_comm] at h5 h4 h1
    rw [sum_sub_distrib, ← Nat.cast_sum, h3, sum_const, nsmul_eq_mul]
    omega
  have hL' : ∑ g ∈ L, ((M.sides g : ℤ) - 2) = n - 2 := by
    refine hsum L _ memL (by omega) ?_
    rw [filter_true_of_mem fun i _ => left_all C i, filter_false_of_mem fun i _ h => hne (h.trans _ _ _ (right_all C i).symm)]
    simp
  have hR' : ∑ g ∈ Lᶜ, ((M.sides g : ℤ) - 2) = n - 2 := by
    rw [← hRL]
    refine hsum R _ memR (by omega) ?_
    rw [filter_true_of_mem fun i _ => right_all C i, filter_false_of_mem fun i _ h => hne ((left_all C i).trans _ _ _ h.symm)]
    simp
  refine ⟨L, fun f g => ?_, fun i => ⟨(memL _).2 (left_all C i), fun h => ?_⟩, hL', hR', ?_⟩
  · rw [memL, memL]
    constructor
    · intro h; exact ⟨fun h' => h'.trans _ _ _ h, fun h' => h'.trans _ _ _ h.symm⟩
    · intro h
      by_cases hf : C.SameSide (M.face (C.c 0)) f
      · exact hf.symm.trans _ _ _ (h.1 hf)
      · exact ((every_face C f).resolve_left hf).symm.trans _ _ _ ((every_face C g).resolve_left fun h' => hf (h.2 h'))
  · exact hne (((memL _).1 h).trans _ _ _ (right_all C i).symm)
  · have key : ∀ S : Finset M.Face, ∑ k ∈ range (Fintype.card D + 1), ((k : ℤ) - 2) * #{f ∈ S | M.sides f = k} =
        ∑ f ∈ S, ((M.sides f : ℤ) - 2) := by
      intro S
      rw [← sum_fiberwise_of_maps_to (s := S) (t := range (Fintype.card D + 1)) (g := M.sides)
        (fun f _ => mem_range.2 (Nat.lt_succ_of_le (card_le_univ _)))]
      refine sum_congr rfl fun k _ => ?_
      rw [sum_congr rfl fun f hf => by rw [(mem_filter.1 hf).2], sum_const, nsmul_eq_mul, mul_comm]
    simp only [mul_sub, sum_sub_distrib]
    have h1 := key L
    have h2 := key Lᶜ
    simp only [sub_mul, sum_sub_distrib] at h1 h2 hL' hR' ⊢
    linarith

end PlaneMap

instance (s : Perm (Fin 6)) : DecidableRel ((Perm.SameCycle.setoid s).r) :=
  fun a b => inferInstanceAs (Decidable (s.SameCycle a b))

instance (s : Perm (Fin 6)) : Fintype (Quotient (Perm.SameCycle.setoid s)) :=
  @Quotient.fintype _ _ _ (inferInstanceAs (DecidableRel ((Perm.SameCycle.setoid s).r)))

/-- The triangle, with the darts `0 → 1 → 2 → 0` (numbers 0, 1, 2) and their reverses (3, 4, 5). -/
def triangle : PlaneMap (Fin 6) where
  σ := swap 0 5 * swap 1 3 * swap 2 4
  α := swap 0 3 * swap 1 4 * swap 2 5
  invol := by decide
  noFix := by decide
  connected := by
    intro d e
    let G : Subgroup (Perm (Fin 6)) := Subgroup.closure {swap 0 5 * swap 1 3 * swap 2 4, swap 0 3 * swap 1 4 * swap 2 5}
    have h1 : (swap 0 5 * swap 1 3 * swap 2 4 : Perm (Fin 6)) ∈ G := Subgroup.subset_closure (by simp)
    have h2 : (swap 0 3 * swap 1 4 * swap 2 5 : Perm (Fin 6)) ∈ G := Subgroup.subset_closure (by simp)
    have h3 : ∀ d : Fin 6, ∃ g ∈ G, g 0 = d := by
      have h4 := mul_mem h1 h2
      intro d
      fin_cases d
      · exact ⟨1, one_mem _, rfl⟩
      · exact ⟨_, h4, by decide⟩
      · exact ⟨_, mul_mem h4 h4, by decide⟩
      · exact ⟨_, h2, by decide⟩
      · exact ⟨_, mul_mem h2 h4, by decide⟩
      · exact ⟨_, h1, by decide⟩
    obtain ⟨g, hg, rfl⟩ := h3 d
    obtain ⟨g', hg', rfl⟩ := h3 e
    exact ⟨g' * g⁻¹, mul_mem hg' (inv_mem hg), by simp⟩
  euler := by
    rw [Nat.card_eq_fintype_card, Nat.card_eq_fintype_card, Nat.card_eq_fintype_card]
    decide +kernel

/-- The cycle of length 3 in the triangle. -/
def triangleCycle : triangle.HamiltonianCycle 3 where
  c := ![0, 1, 2]
  next := by intro i; refine Quotient.sound (⟨1, ?_⟩ : Perm.SameCycle triangle.σ _ _); revert i; decide
  visits := by
    have h : Function.Injective fun i : Fin 3 => triangle.vertex (![0, 1, 2] i) := by
      intro i j h
      have h' : Perm.SameCycle triangle.σ (![0, 1, 2] i) (![0, 1, 2] j) := Quotient.exact h
      revert i j; unfold triangle; decide +kernel
    exact ⟨h, by
      intro v
      obtain ⟨d, rfl⟩ := Quotient.exists_rep v
      have : ∃ i, Perm.SameCycle triangle.σ (![0, 1, 2] i) d := by revert d; unfold triangle; decide +kernel
      obtain ⟨i, hi⟩ := this
      exact ⟨i, Quotient.sound hi⟩⟩
  edges := by decide

end Thousand.Grinberg
