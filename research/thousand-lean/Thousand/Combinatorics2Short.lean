import Mathlib.NumberTheory.LegendreSymbol.AddCharacter
import Mathlib.Analysis.Complex.Basic
import Mathlib.NumberTheory.Cyclotomic.Basic
import Mathlib.Analysis.Fourier.ZMod
import Mathlib.LinearAlgebra.Dimension.Finrank
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Data.ZMod.Basic
import Thousand.CombinatoricsOre

/-! # The theorems of Mirsky–Newman, Bondy (induced subsets) and Bondy–Chvátal -/

namespace Thousand.CombShort

open Finset

/-! ### Mirsky–Newman -/

/-- Q2993319, **Mirsky–Newman theorem**: if the integers are partitioned into at least two (finitely many) residue
classes `a i mod n i`, then two of the moduli are equal. -/
theorem mirsky_newman {ι : Type*} [Fintype ι] (hι : 2 ≤ Fintype.card ι) (a : ι → ℤ) (n : ι → ℕ) (hn : ∀ i, 0 < n i)
    (h : ∀ x : ℤ, ∃! i, x ≡ a i [ZMOD n i]) : ∃ i j, i ≠ j ∧ n i = n j := by
  classical
  by_contra hcon
  push Not at hcon
  have hinj : ∀ i j, n i = n j → i = j := fun i j hij => by
    by_contra hne; exact hcon i j hne hij
  have : Nonempty ι := Fintype.card_pos_iff.1 (by omega)
  obtain ⟨m, hm⟩ := Finite.exists_max n
  have hlt : ∀ i, i ≠ m → n i < n m := fun i hi => lt_of_le_of_ne (hm i) fun h' => hi (hinj i m h')
  obtain ⟨i₀, hi₀⟩ := Fintype.exists_ne_of_one_lt_card (by omega) m
  have hN : 1 < n m := lt_of_le_of_lt (hn i₀) (hlt i₀ hi₀)
  have : ∀ i, NeZero (n i) := fun i => ⟨(hn i).ne'⟩
  let L := ∏ i, n i
  have hL : ∀ i, n i ∣ L := fun i => dvd_prod_of_mem n (mem_univ i)
  have : NeZero L := ⟨(prod_pos fun i _ => hn i).ne'⟩
  let c : ∀ i, ZMod L →+* ZMod (n i) := fun i => ZMod.castHom (hL i) _
  let ψ : ZMod L → ℂ := fun x => ZMod.stdAddChar (c m x)
  have hψ : ∀ x y, ψ (x + y) = ψ x * ψ y := fun x y => by simp only [ψ, map_add, AddChar.map_add_eq_mul]
  have hψ1 : ∀ k : ℕ, 0 < k → k < n m → ψ k ≠ 1 := by
    intro k h0 hk h1
    have h2 : (ZMod.stdAddChar (c m k) : ℂ) = ZMod.stdAddChar (0 : ZMod (n m)) := by
      rw [AddChar.map_zero_eq_one]; exact h1
    have h3 := ZMod.injective_stdAddChar h2
    rw [map_natCast, ZMod.natCast_eq_zero_iff] at h3
    exact absurd (Nat.le_of_dvd h0 h3) hk.not_ge
  -- a sum over a set that is invariant under a shift vanishes
  have shift : ∀ (S : Finset (ZMod L)) (k : ℕ), 0 < k → k < n m → (∀ x : ZMod L, x + (k : ZMod L) ∈ S ↔ x ∈ S) → ∑ x ∈ S, ψ x = 0 := by
    intro S k h0 hk hS
    have h1 : ∑ x ∈ S, ψ x = ∑ x ∈ S, ψ (x + k) := by
      refine (sum_bij (fun x _ => x + (k : ZMod L)) (fun x hx => (hS x).2 hx) (fun _ _ _ _ h => add_right_cancel h)
        (fun y hy => ⟨y - k, (hS _).1 (by rwa [sub_add_cancel]), sub_add_cancel _ _⟩) fun _ _ => rfl).symm
    simp only [hψ, ← sum_mul] at h1
    by_contra hne
    exact hψ1 k h0 hk (mul_left_cancel₀ hne (by rw [mul_one]; exact h1.symm))
  have hpart : ∀ x : ZMod L, ∃! i, c i x = a i := by
    intro x
    obtain ⟨z, rfl⟩ := ZMod.intCast_surjective x
    have : ∀ i, c i z = a i ↔ z ≡ a i [ZMOD n i] := fun i => by
      rw [map_intCast, ZMod.intCast_eq_intCast_iff]
    simpa only [this] using h z
  have h1 : ∑ x, ψ x = ∑ i, ∑ x with c i x = a i, ψ x := by
    simp only [sum_filter]
    rw [sum_comm]
    refine sum_congr rfl fun x _ => ?_
    obtain ⟨i, hi, hi'⟩ := hpart x
    rw [sum_eq_single i (fun j _ hj => if_neg fun h' => hj (hi' j h')) (by simp), if_pos hi]
  rw [shift univ 1 one_pos hN (by simp), sum_eq_single m ?_ (by simp)] at h1
  · have h2 : ∑ x with c m x = a m, ψ x = #{x | c m x = a m} • (ZMod.stdAddChar (a m : ZMod (n m)) : ℂ) := by
      rw [← sum_const]
      refine sum_congr rfl fun x hx => ?_
      simp only [ψ, (mem_filter.1 hx).2]
    rw [h2, nsmul_eq_mul, eq_comm, mul_eq_zero] at h1
    rcases h1 with h1 | h1
    · rw [Nat.cast_eq_zero, card_eq_zero] at h1
      have : (a m : ZMod L) ∈ ({x | c m x = a m} : Finset (ZMod L)) := by simp
      rw [h1] at this; simp at this
    · have h3 := congrArg norm h1
      rw [AddChar.norm_apply, norm_zero] at h3
      exact one_ne_zero h3
  · intro i _ hi
    refine shift _ (n i) (hn i) (hlt i hi) fun x => ?_
    simp

/-! ### Bondy's theorem on induced subsets -/

/-- Q3443426, **Bondy's theorem**: if `A i` are `n` (or fewer) different subsets of a set with `n ≥ 1` elements, there is
an element `x` such that the sets `A i \\ {x}` are still different. -/
theorem bondy {X ι : Type*} [Fintype X] [DecidableEq X] [Nonempty X] [Fintype ι] (A : ι → Finset X)
    (hA : Function.Injective A) (hc : Fintype.card ι ≤ Fintype.card X) :
    ∃ x, Function.Injective fun i => (A i).erase x := by
  classical
  by_contra hcon
  push Not at hcon
  rcases isEmpty_or_nonempty ι with hι | ⟨⟨i₀⟩⟩
  · obtain ⟨x⟩ := ‹Nonempty X›
    exact hcon x (Function.injective_of_subsingleton _)
  -- characteristic vectors over the field with two elements
  let v : ι → X → ZMod 2 := fun i y => if y ∈ A i then 1 else 0
  let W : Submodule (ZMod 2) (X → ZMod 2) := Submodule.span _ (Set.range fun i : {i // i ≠ i₀} => v i - v i₀)
  have hW : ∀ i, v i - v i₀ ∈ W := by
    intro i
    by_cases hi : i = i₀
    · rw [hi, sub_self]; exact W.zero_mem
    · exact Submodule.subset_span ⟨⟨i, hi⟩, rfl⟩
  have hbasis : ∀ x, (Pi.single x 1 : X → ZMod 2) ∈ W := by
    intro x
    have h1 := hcon x
    simp only [Function.Injective] at h1
    push Not at h1
    obtain ⟨i, j, hij, hne⟩ := h1
    have h2 : ∀ y, y ≠ x → (y ∈ A i ↔ y ∈ A j) := fun y hy => by
      have := Finset.ext_iff.1 hij y
      simpa [hy] using this
    have h3 : ¬ (x ∈ A i ↔ x ∈ A j) := fun h' => hne (hA (by
      ext y
      by_cases hy : y = x
      · rw [hy]; exact h'
      · exact h2 y hy))
    have h4 : (Pi.single x 1 : X → ZMod 2) = (v i - v i₀) - (v j - v i₀) := by
      rw [sub_sub_sub_cancel_right]
      ext y
      by_cases hy : y = x
      · subst hy
        simp only [v, Pi.single_eq_same, Pi.sub_apply]
        by_cases hi : y ∈ A i <;> by_cases hj : y ∈ A j <;> simp [hi, hj] at h3 ⊢
      · simp [v, Pi.single_eq_of_ne hy, h2 y hy]
    rw [h4]; exact W.sub_mem (hW i) (hW j)
  have htop : W = ⊤ := by
    rw [eq_top_iff]
    intro f _
    rw [show f = ∑ x, f x • (Pi.single x 1 : X → ZMod 2) by
      ext y; simp [Finset.sum_apply, Pi.single_apply]]
    exact W.sum_mem fun x _ => W.smul_mem _ (hbasis x)
  have h5 : Module.finrank (ZMod 2) W ≤ Fintype.card {i // i ≠ i₀} := finrank_range_le_card _
  rw [htop, finrank_top, Module.finrank_fintype_fun_eq_card, Fintype.card_subtype_compl, Fintype.card_subtype_eq] at h5
  have : 0 < Fintype.card X := Fintype.card_pos
  omega

/-! ### Bondy–Chvátal -/

section BondyChvatal

open SimpleGraph Thousand.Ore

variable {V : Type*} [Fintype V]

open Classical in
/-- Q273037, **Bondy–Chvátal theorem**, one step: if `u`, `v` are different nonadjacent vertices of a graph `G` with `n`
vertices and `deg u + deg v ≥ n`, then `G` is Hamiltonian iff `G` with the additional edge `uv` is Hamiltonian. -/
theorem bondy_chvatal_step (G : SimpleGraph V) {u v : V} (huv : u ≠ v) (hadj : ¬ G.Adj u v)
    (hdeg : Fintype.card V ≤ G.degree u + G.degree v) : (G ⊔ edge u v).IsHamiltonian ↔ G.IsHamiltonian := by
  refine ⟨fun h => ?_, fun h => h.mono le_sup_left⟩
  by_contra hG
  have h3 : 3 ≤ Fintype.card V := by
    have h2 : 2 ≤ Fintype.card V := Fintype.one_lt_card_iff.2 ⟨u, v, huv⟩
    have h4 : ∀ {x y : V}, x ≠ y → ¬ G.Adj x y → G.degree x ≤ Fintype.card V - 2 := by
      intro x y hxy hn
      have h5 : G.neighborFinset x ⊆ ({x, y} : Finset V)ᶜ := by
        intro z hz
        rw [mem_neighborFinset] at hz
        simp only [mem_compl, mem_insert, mem_singleton, not_or]
        exact ⟨hz.ne', fun h' => hn (h' ▸ hz)⟩
      have := card_le_card h5
      rwa [card_neighborFinset_eq_degree, card_compl, card_pair hxy] at this
    have h6 := h4 huv hadj
    have h7 := h4 huv.symm fun h' => hadj h'.symm
    omega
  obtain ⟨p, hp⟩ := path_of_cycle h3 (u := u) (v := v) (fun x y hxy => by
    rw [sup_adj, edge_adj] at hxy
    rcases hxy with hxy | ⟨hxy, -⟩
    · exact .inl hxy
    · right; rw [Sym2.eq_iff]; tauto) h hG
  exact hG (isHamiltonian_of_path h3 hp huv hdeg)

open Classical in
/-- `G` is closed: it contains every edge `uv` with `deg u + deg v ≥ n`. -/
def IsClosed (G : SimpleGraph V) : Prop :=
  ∀ u v, u ≠ v → Fintype.card V ≤ G.degree u + G.degree v → G.Adj u v

/-- The closure of `G`: the smallest closed graph that contains `G`. -/
def closure (G : SimpleGraph V) : SimpleGraph V := sInf {H | G ≤ H ∧ IsClosed H}

theorem isClosed_closure (G : SimpleGraph V) : IsClosed (closure G) := by
  classical
  intro u v huv h
  rw [closure, sInf_adj]
  refine ⟨fun H hH => hH.2 u v huv (h.trans ?_), huv⟩
  exact add_le_add (degree_le_of_le (sInf_le hH)) (degree_le_of_le (sInf_le hH))

theorem le_closure (G : SimpleGraph V) : G ≤ closure G := le_sInf fun _ hH => hH.1

open Classical in
/-- The process that defines the closure: add an edge between nonadjacent vertices of degree sum at least `n`. -/
def Step (G H : SimpleGraph V) : Prop :=
  ∃ u v, u ≠ v ∧ ¬ G.Adj u v ∧ Fintype.card V ≤ G.degree u + G.degree v ∧ H = G ⊔ edge u v

/-- The closure is reached by adding edges one after the other, in whatever order. -/
theorem reach_closure (G : SimpleGraph V) : Relation.ReflTransGen Step G (closure G) := by
  classical
  have hle : ∀ H, Relation.ReflTransGen Step G H → H ≤ closure G := by
    intro H hH
    induction hH with
    | refl => exact le_closure G
    | tail _ hst ih =>
      obtain ⟨u, v, huv, -, hdeg, rfl⟩ := hst
      refine sup_le ih ?_
      have h1 := isClosed_closure G u v huv (hdeg.trans (add_le_add (degree_le_of_le ih) (degree_le_of_le ih)))
      intro x y hxy
      rw [edge_adj] at hxy
      rcases hxy.1 with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · exact h1
      · exact h1.symm
  obtain ⟨H, -, hH⟩ := (Set.toFinite {H : SimpleGraph V | Relation.ReflTransGen Step G H}).exists_le_maximal
    (Relation.ReflTransGen.refl : Relation.ReflTransGen Step G G)
  have hGH : G ≤ H := by
    have : ∀ H, Relation.ReflTransGen Step G H → G ≤ H := by
      intro H hH
      induction hH with
      | refl => exact le_rfl
      | tail _ hst ih => obtain ⟨u, v, -, -, -, rfl⟩ := hst; exact ih.trans le_sup_left
    exact this H hH.prop
  have hcl : IsClosed H := by
    intro u v huv hdeg
    by_contra hadj
    have h1 := hH.le_of_ge (y := H ⊔ edge u v) (hH.prop.tail ⟨u, v, huv, hadj, by convert hdeg, rfl⟩) le_sup_left
    exact hadj (h1 (by rw [sup_adj, edge_adj]; exact .inr ⟨.inl ⟨rfl, rfl⟩, huv⟩))
  have : closure G = H := le_antisymm (sInf_le ⟨hGH, hcl⟩) (hle H hH.prop)
  rw [this]; exact hH.prop

open Classical in
/-- Q273037, **Bondy–Chvátal theorem**: a finite graph is Hamiltonian iff its closure is Hamiltonian. -/
theorem bondy_chvatal (G : SimpleGraph V) : (closure G).IsHamiltonian ↔ G.IsHamiltonian := by
  have h := reach_closure G
  generalize closure G = H at h
  induction h with
  | refl => rfl
  | tail _ hst ih =>
    obtain ⟨u, v, huv, hadj, hdeg, rfl⟩ := hst
    exact (bondy_chvatal_step _ huv hadj hdeg).trans ih

end BondyChvatal

end Thousand.CombShort
