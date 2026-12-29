import Mathlib

/-!
# Sidorenko's conjecture: OpenAI's counterexample refutes the registry's statement

OpenAI, `openai/math/lean/ComparatorChallenges/SidorenkoCounterexample.lean`, `main`: a finite
host graph `G` with an edge and `t(H, G) < t(K₂, G)^66`. Here `H` is the incidence graph of 22
triples on 13 points (35 vertices, 66 edges).

formal-conjectures, `Wikipedia/SidorenkoConjecture.lean` (commit `017f9f7`, marked solved citing
OpenAI): `sidorenko_conjecture`, the negation of `t(K₂, G)^{e(H)} ≤ t(H, G)` for all finite
bipartite `H` and finite nonempty `G`. Densities use the registry's `homCount`/`homDensity`
(`FormalConjecturesForMathlib/Combinatorics/SimpleGraph/HomDensity.lean`).

The bridge checks four things:
* `H` is bipartite: points and faces form the two sides.
* `H` has exactly 66 edges.
* the two `homDensity` definitions agree.
* `t(K₂, G)` equals OpenAI's `edgeDensity G`: homomorphisms `K₂ → G` are the darts of `G`.
-/

namespace GAOStudy.SidorenkoBridge

/- OpenAI, verbatim. -/
namespace OAI

def faces : Fin 22 → Finset (Fin 13) := ![
  {0,1,3}, {0,1,9}, {0,2,3}, {0,2,9}, {1,3,10}, {1,7,10},
  {1,7,12}, {1,9,12}, {2,3,4}, {2,4,9}, {3,4,11}, {3,10,11},
  {4,8,9}, {4,8,11}, {5,6,7}, {5,6,11}, {5,7,10}, {5,10,11},
  {6,7,12}, {6,8,11}, {6,8,12}, {8,9,12}]

abbrev PatternVertex := Fin 13 ⊕ Fin 22

def incidence : PatternVertex → PatternVertex → Prop
  | .inl point, .inr face => point ∈ faces face
  | .inr face, .inl point => point ∈ faces face
  | _, _ => False

def H : SimpleGraph PatternVertex where
  Adj := incidence
  symm.symm := by intro left right; cases left <;> cases right <;> simp [incidence]
  loopless.irrefl := by intro vertex; cases vertex <;> simp [incidence]

noncomputable def homCount {V W : Type*} (F : SimpleGraph V) (G : SimpleGraph W) : ℕ :=
  Nat.card {hom : V → W // ∀ left right, F.Adj left right → G.Adj (hom left) (hom right)}

noncomputable def homDensity {V W : Type*} (F : SimpleGraph V) (G : SimpleGraph W) : ℝ :=
  (homCount F G : ℝ) / (Nat.card W : ℝ) ^ Nat.card V

noncomputable def edgeDensity {W : Type*} (G : SimpleGraph W) : ℝ :=
  2 * (Nat.card G.edgeSet : ℝ) / (Nat.card W : ℝ) ^ 2

def Main : Prop := ∃ size : ℕ, 0 < size ∧ ∃ host : SimpleGraph (Fin size),
    (∃ left right, host.Adj left right) ∧ homDensity H host < (edgeDensity host) ^ 66

end OAI

/- formal-conjectures, verbatim. -/
namespace FC

variable {V W : Type*}

noncomputable def homCount [Fintype V] [Fintype W] [DecidableEq V] [DecidableEq W]
    (H : SimpleGraph V) (G : SimpleGraph W) [DecidableRel H.Adj] [DecidableRel G.Adj] : ℕ :=
  Fintype.card (H →g G)

noncomputable def homDensity [Fintype V] [Fintype W] [DecidableEq V] [DecidableEq W]
    (H : SimpleGraph V) (G : SimpleGraph W) [DecidableRel H.Adj] [DecidableRel G.Adj] : ℝ :=
  (homCount H G : ℝ) / (Fintype.card W : ℝ) ^ (Fintype.card V)

end FC

instance : DecidableRel OAI.H.Adj := fun a b => by
  cases a <;> cases b <;> simp only [OAI.H, OAI.incidence] <;> infer_instance

theorem H_isBipartite : OAI.H.IsBipartite :=
  ⟨SimpleGraph.Coloring.mk (fun v => Sum.elim (fun _ => (0 : Fin 2)) (fun _ => 1) v) (by
    rintro (a | a) (b | b) h <;> simp_all [OAI.H, OAI.incidence])⟩

theorem H_edges : OAI.H.edgeFinset.card = 66 := by
  have := OAI.H.sum_degrees_eq_twice_card_edges
  have hsum : ∑ v, OAI.H.degree v = 132 := by decide
  omega

variable {V W : Type} [Fintype V] [Fintype W] [DecidableEq V] [DecidableEq W]

theorem homCount_eq (F : SimpleGraph V) (G : SimpleGraph W) [DecidableRel F.Adj]
    [DecidableRel G.Adj] : FC.homCount F G = OAI.homCount F G := by
  unfold FC.homCount OAI.homCount
  rw [← Nat.card_eq_fintype_card]
  exact Nat.card_congr
    { toFun := fun f => ⟨f, fun _ _ h => f.map_rel h⟩
      invFun := fun f => ⟨f.1, fun h => f.2 _ _ h⟩
      left_inv := fun _ => rfl
      right_inv := fun _ => rfl }

theorem homDensity_eq (F : SimpleGraph V) (G : SimpleGraph W) [DecidableRel F.Adj]
    [DecidableRel G.Adj] : FC.homDensity F G = OAI.homDensity F G := by
  unfold FC.homDensity OAI.homDensity
  rw [homCount_eq, Nat.card_eq_fintype_card, Nat.card_eq_fintype_card]

/-- Homomorphisms from `K₂` are darts. -/
def homK2Equiv (G : SimpleGraph W) : (SimpleGraph.completeGraph (Fin 2) →g G) ≃ G.Dart where
  toFun f := ⟨(f 0, f 1), f.map_rel (by simp)⟩
  invFun d := ⟨![d.fst, d.snd], fun {i j} hij => by
    fin_cases i <;> fin_cases j <;> simp_all [d.adj, d.adj.symm]⟩
  left_inv f := by
    ext i
    fin_cases i <;> rfl
  right_inv d := rfl

theorem homDensity_K2 (G : SimpleGraph W) [DecidableRel G.Adj] :
    FC.homDensity (SimpleGraph.completeGraph (Fin 2)) G = OAI.edgeDensity G := by
  unfold FC.homDensity FC.homCount OAI.edgeDensity
  rw [Fintype.card_congr (homK2Equiv G), G.dart_card_eq_twice_card_edges, Fintype.card_fin,
    Nat.card_eq_fintype_card, ← SimpleGraph.edgeFinset_card, Nat.card_eq_fintype_card]
  push_cast
  ring

/-- OpenAI's counterexample refutes Sidorenko's conjecture. The statement is the registry's
`sidorenko_conjecture`, word for word. -/
theorem fc_sidorenko_of_oai (h : OAI.Main) :
    ¬ ∀ {V W : Type} [Fintype V] [Fintype W] [DecidableEq V] [DecidableEq W] [Nonempty W]
      (H : SimpleGraph V) (G : SimpleGraph W)
      [DecidableRel H.Adj] [DecidableRel G.Adj],
      H.IsBipartite →
      FC.homDensity (SimpleGraph.completeGraph (Fin 2)) G ^ H.edgeFinset.card ≤
        FC.homDensity H G := by
  intro hall
  obtain ⟨size, hsize, host, -, hlt⟩ := h
  classical
  haveI : Nonempty (Fin size) := ⟨⟨0, hsize⟩⟩
  have := hall OAI.H host H_isBipartite
  rw [H_edges, homDensity_K2, homDensity_eq] at this
  linarith

end GAOStudy.SidorenkoBridge
