import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Coloring.VertexColoring
import Mathlib.Tactic

/-! # Mycielski's theorem -/

namespace Thousand.Mycielski

open SimpleGraph

variable {V : Type*}

/-- The Mycielski graph of `G`: the vertices are those of `G`, a copy `v'` of each vertex `v`, and a vertex `z`; the
edges are `v w` and `v w'` for each edge `v w` of `G`, and `v' z` for all `v`. Here `v = some (inl v)`,
`v' = some (inr v)`, `z = none`. -/
def mycielskian (G : SimpleGraph V) : SimpleGraph (Option (V ⊕ V)) where
  Adj
    | some (.inl v), some (.inl w) => G.Adj v w
    | some (.inl v), some (.inr w) => G.Adj v w
    | some (.inr v), some (.inl w) => G.Adj v w
    | some (.inr _), none => True
    | none, some (.inr _) => True
    | _, _ => False
  symm := ⟨by rintro (_ | v | v) (_ | w | w) h <;> simp_all [G.adj_comm]⟩
  loopless := ⟨by rintro (_ | v | v) h <;> simp_all⟩

theorem triangle_free {G : SimpleGraph V} (h : G.CliqueFree 3) : (mycielskian G).CliqueFree 3 := by
  classical
  have key : ∀ a b c, G.Adj a b → G.Adj a c → G.Adj b c → False := fun a b c h1 h2 h3 =>
    h {a, b, c} (is3Clique_iff.2 ⟨a, b, c, h1, h2, h3, rfl⟩)
  intro s hs
  obtain ⟨a, b, c, h1, h2, h3, -⟩ := is3Clique_iff.1 hs
  rcases a with _ | a | a <;> rcases b with _ | b | b <;> rcases c with _ | c | c <;>
    simp only [mycielskian] at h1 h2 h3 <;> exact key _ _ _ h1 h2 h3

theorem colorable_succ_iff (G : SimpleGraph V) (k : ℕ) : (mycielskian G).Colorable (k + 1) ↔ G.Colorable k := by
  constructor
  · rintro ⟨C⟩
    have val : ∀ {a b}, (mycielskian G).Adj a b → C a ≠ C b := fun h => C.valid h
    let c : V → {x : Fin (k + 1) // x ≠ C none} := fun v =>
      if h : C (some (.inl v)) = C none then ⟨C (some (.inr v)), val (a := some (.inr v)) (b := none) trivial⟩
      else ⟨C (some (.inl v)), h⟩
    have hc : ∀ {v w}, G.Adj v w → c v ≠ c w := by
      intro v w hvw heq
      have heq := congrArg Subtype.val heq
      simp only [c] at heq
      have h1 : C (some (.inl v)) ≠ C (some (.inl w)) := val hvw
      have h2 : C (some (.inr v)) ≠ C (some (.inl w)) := val hvw
      have h3 : C (some (.inl v)) ≠ C (some (.inr w)) := val hvw
      split_ifs at heq with e1 e2 e2
      · exact h1 (e1.trans e2.symm)
      · exact h2 heq
      · exact h3 heq
      · exact h1 heq
    have := (Coloring.mk c hc).colorable
    simpa [Fintype.card_subtype_compl] using this
  · rintro ⟨C⟩
    let c : Option (V ⊕ V) → Fin (k + 1)
      | some (.inl v) => (C v).castSucc
      | some (.inr v) => (C v).castSucc
      | none => Fin.last k
    refine ⟨Coloring.mk c ?_⟩
    rintro (_ | v | v) (_ | w | w) h <;> simp only [mycielskian] at h <;> simp only [c, ne_eq]
    · exact (Fin.castSucc_lt_last _).ne'
    · rw [Fin.castSucc_inj]; exact C.valid h
    · rw [Fin.castSucc_inj]; exact C.valid h
    · exact (Fin.castSucc_lt_last _).ne
    · rw [Fin.castSucc_inj]; exact C.valid h

/-- The Mycielski graph has chromatic number one more than `G`. -/
theorem chromaticNumber_mycielskian (G : SimpleGraph V) :
    (mycielskian G).chromaticNumber = G.chromaticNumber + 1 := by
  refine eq_of_forall_ge_iff fun c => ?_
  induction c using ENat.recTopCoe with
  | top => simp
  | coe n =>
    rw [chromaticNumber_le_iff_colorable]
    cases n with
    | zero =>
      refine ⟨fun ⟨C⟩ => (C none).elim0, fun h => ?_⟩
      simp at h
    | succ k =>
      rw [colorable_succ_iff, ← chromaticNumber_le_iff_colorable, Nat.cast_succ]
      exact (ENat.add_le_add_iff_right ENat.one_ne_top).symm

/-- Q504843, **Mycielski's theorem**: for every `k` there is a finite graph without triangles whose chromatic number
is `k`. -/
theorem mycielski (k : ℕ) : ∃ (V : Type) (_ : Fintype V) (G : SimpleGraph V), G.CliqueFree 3 ∧ G.chromaticNumber = k := by
  induction k with
  | zero =>
    refine ⟨Empty, inferInstance, ⊥, fun s hs => ?_, ?_⟩
    · have := hs.card_eq; rw [Finset.eq_empty_of_isEmpty s] at this; simp at this
    · exact le_antisymm (chromaticNumber_le_iff_colorable.2 ⟨Coloring.mk isEmptyElim fun {v} => v.elim⟩) (zero_le)
  | succ k ih =>
    obtain ⟨V, _, G, h1, h2⟩ := ih
    exact ⟨_, inferInstance, mycielskian G, triangle_free h1, by rw [chromaticNumber_mycielskian, h2]; push_cast; rfl⟩

end Thousand.Mycielski
