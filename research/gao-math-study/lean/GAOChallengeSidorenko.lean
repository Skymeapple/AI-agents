import Mathlib

/-! Comparator challenge for `GAOStudy.SidorenkoBridge`: statements verbatim, main theorems with `sorry`. -/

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

variable {V W : Type} [Fintype V] [Fintype W] [DecidableEq V] [DecidableEq W]

/-- OpenAI's counterexample refutes Sidorenko's conjecture. The statement is the registry's
`sidorenko_conjecture`, word for word. -/
theorem fc_sidorenko_of_oai (h : OAI.Main) :
    ¬ ∀ {V W : Type} [Fintype V] [Fintype W] [DecidableEq V] [DecidableEq W] [Nonempty W]
      (H : SimpleGraph V) (G : SimpleGraph W)
      [DecidableRel H.Adj] [DecidableRel G.Adj],
      H.IsBipartite →
      FC.homDensity (SimpleGraph.completeGraph (Fin 2)) G ^ H.edgeFinset.card ≤
        FC.homDensity H G := sorry

end GAOStudy.SidorenkoBridge

