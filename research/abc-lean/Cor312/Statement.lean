import Mathlib

/-!
# IUT III, Corollary 3.12 and the Scholze–Stix objection: the real-number skeleton

**Scope.** This is *not* a formalisation of Corollary 3.12. Its objects
(Hodge theatres, Θ-links, multiradial representations, the indeterminacies
(Ind1)–(Ind3), holomorphic hulls) are not in Mathlib. What is formalised is the
layer at which both Corollary 3.12 and the Scholze–Stix objection become
statements about real numbers and about identifications between copies of ℝ:

* the inequality `−|log(q)| ≤ −|log(Θ)|` of Corollary 3.12 (Scholze–Stix (1.4));
* the approximation of `−|log(Θ)|` with the factors `j²` (Scholze–Stix (1.5))
  and without them (Scholze–Stix (1.6));
* the identifications of ordered one-dimensional ℝ-vector spaces in Scholze–Stix
  §2.1.8–§2.2 ("Figure 7"), modelled as positive scalings.

Sources:
* S. Mochizuki, *Inter-universal Teichmüller theory III*, Publ. RIMS 57 (2021),
  Corollary 3.12.
* P. Scholze, J. Stix, *Why abc is still a conjecture* (2018), §1 (1.4)–(1.6), §2.2.

Notation (Scholze–Stix §1):
* `ls` is `ℓ⋆ = (ℓ − 1)/2`, so `ℓ = 2 ls + 1`;
* `D` is `deg(q_E)`, and `|log(q)| = deg(q_E) / (2ℓ)`;
* `d` is `d(P)`, the log root discriminant term summed over places
  (formula (1.5) is linear in the per-place terms, so summing first changes nothing);
* `C` is an additive error term. Scholze–Stix write `≈` and note that the
  error "is taken care of with a linear term in ℓ", so it is kept explicit.
-/

namespace Cor312

/-- `ℓ = 2ℓ⋆ + 1`. -/
def ell (ls : ℕ) : ℝ := 2 * ls + 1

/-- `|log(q)| = deg(q_E) / (2ℓ)`. -/
noncomputable def qDeg (ls : ℕ) (D : ℝ) : ℝ := D / (2 * ell ls)

/-- `−|log(q)|`, the left side of Corollary 3.12 (Scholze–Stix (1.4)). -/
noncomputable def logQ (ls : ℕ) (D : ℝ) : ℝ := -qDeg ls D

/-- The approximation of `−|log(Θ)|` with weights `w j` on the `q`-term:
`(1/ℓ⋆) Σ_{j=1}^{ℓ⋆} (j · d(P) − w j · deg(q_E)/(2ℓ))`.
With `w j = j²` this is Scholze–Stix (1.5); with `w j = 1`, (1.6). -/
noncomputable def logTheta (w : ℕ → ℝ) (ls : ℕ) (d D : ℝ) : ℝ :=
  (1 / (ls : ℝ)) * ∑ j ∈ Finset.Icc 1 ls, ((j : ℝ) * d - w j * qDeg ls D)

/-- Weights `j²`: the `j`-th Θ-pilot is `q^(j²)`, of degree `j² · |log(q)|`. -/
def sq : ℕ → ℝ := fun j => (j : ℝ) ^ 2

/-- Weights `1`: the factors `j²` omitted, as Scholze–Stix argue consistent
identifications force. -/
def one : ℕ → ℝ := fun _ => 1

/-- The inequality of Corollary 3.12, `−|log(q)| ≤ −|log(Θ)|`, with `−|log(Θ)|`
computed by weights `w` and error `C`. -/
def Ineq (w : ℕ → ℝ) (ls : ℕ) (C d D : ℝ) : Prop := logQ ls D ≤ logTheta w ls d D + C

/-- The height bound that Corollary 3.12 is meant to yield (Scholze–Stix, after (1.5)):
`(1/6) deg(q_E) ≤ (1 − 12/(ℓ(ℓ+1)))⁻¹ · d(P)`, here multiplied out and with
the error term. -/
def HeightBound (ls : ℕ) (C d D : ℝ) : Prop :=
  D / 6 * (1 - 12 / (ell ls * (ell ls + 1))) ≤ d + 2 * C / (ls + 1)

/-! ## Identifications of copies of ℝ (Scholze–Stix §2.1.8–§2.2)

Scholze–Stix model every copy of the real numbers in play as an ordered
one-dimensional ℝ-vector space and every identification as an isomorphism of
those. On `ℝ` itself, these are exactly the maps `x ↦ c x` with `c > 0`
(`Cor312.strictMono_linear_eq_posScaling`). -/

/-- An isomorphism of ordered one-dimensional ℝ-vector spaces `ℝ ≃ ℝ`: `x ↦ c x`, `c > 0`. -/
structure PosScaling where
  c : ℝ
  pos : 0 < c

instance : CoeFun PosScaling (fun _ => ℝ → ℝ) := ⟨fun ι x => ι.c * x⟩

/-- The `j`-th Θ-pilot degrees read off through identifications `ι j` from the
abstract pilot `γ`, put into the formula for `−|log(Θ)|`. -/
noncomputable def logThetaOf (ι : ℕ → PosScaling) (γ : ℝ) (ls : ℕ) (d : ℝ) : ℝ :=
  (1 / (ls : ℝ)) * ∑ j ∈ Finset.Icc 1 ls, ((j : ℝ) * d - ι j γ)

/-- **Consistent identification**: every `j`-th Θ-side copy of ℝ is identified with
the `q`-side copy by the same map `ιq`. Scholze–Stix argue this is forced
(the copies are canonically isomorphic); Mochizuki rejects it (the copies must
be kept distinct). This is the disputed hypothesis. -/
def Consistent (ι : ℕ → PosScaling) (ιq : PosScaling) (ls : ℕ) : Prop :=
  ∀ j ∈ Finset.Icc 1 ls, ι j = ιq

/-- **Θ-degree reading**: through `ι j`, the abstract pilot `γ` (Θ-pilot of one
Hodge theatre, identified with the `q`-pilot of the next by the Θ-link) has
the degree of the concrete `j`-th Θ-pilot `q^(j²)`, namely `j² · deg(q)`. -/
def ReadsThetaDegree (ι : ℕ → PosScaling) (ιq : PosScaling) (γ : ℝ) (ls : ℕ) : Prop :=
  ∀ j ∈ Finset.Icc 1 ls, ι j γ = (j : ℝ) ^ 2 * ιq γ

/-- **Multiradial comparison** (Mochizuki's route, in the form used by the
proof, cf. IUT III Step (xi) and LANA report (9-1)): there is a set `S` of
admissible values (possible images under (Ind1)–(Ind3)) that contains
`−|log(q)|` and whose every element is bounded by the `j²` formula plus `C`.
That the `q`-pilot lies in `S` is the step whose justification is disputed. -/
def MultiradialComparison (ls : ℕ) (C d D : ℝ) : Prop :=
  ∃ S : Set ℝ, logQ ls D ∈ S ∧ ∀ x ∈ S, x ≤ logTheta sq ls d D + C

/-! ## The multiradial container (IUT III, proof of Corollary 3.12, Step (xi))

A finer model of `MultiradialComparison`, still far from IUT itself:

* the container is a product of one-dimensional log-shells indexed by the labels
  `j = 1, …, ℓ⋆`, modelled as `ℕ → ℝ` (only labels in `Icc 1 ℓ⋆` matter);
* a region is a box `{x | |x j| ≤ exp (ρ j)}` given by log-radii `ρ`;
* its procession-normalised log-volume is the average `(1/ℓ⋆) Σ_j ρ j`;
* (Ind1), (Ind2) act by label-wise multiplication by units `|u j| = 1`;
* (Ind3) allows any region inside the box enlarged by `c j ≥ 0` in log-radius;
* the Θ-pilot region at label `j` has log-radius `j·d − j²·|log q|` (the terms of
  Scholze–Stix (1.5)), the `q`-pilot region `−|log q|` at every label;
* moving regions from one Hodge theatre's container to the other's is modelled
  as a label-wise rescaling by `exp (s j)`, i.e. adding `s j` to log-radii.
  It preserves log-volume iff `Σ_j s j = 0`, and `s = 0` is the consistent
  identification.

What the model omits: how the multiradial algorithm produces the transport (the
anabelian and Kummer-theoretic reconstruction). Mochizuki locates the content
there; this model can only say what the transport must satisfy. -/

/-- The labels `1, …, ℓ⋆`. -/
def labels (ls : ℕ) : Finset ℕ := Finset.Icc 1 ls

/-- The box with log-radii `ρ`. -/
def box (ls : ℕ) (ρ : ℕ → ℝ) : Set (ℕ → ℝ) :=
  {x | ∀ j ∈ labels ls, |x j| ≤ Real.exp (ρ j)}

/-- Procession-normalised log-volume of the box with log-radii `ρ`. -/
noncomputable def logVol (ls : ℕ) (ρ : ℕ → ℝ) : ℝ := (1 / (ls : ℝ)) * ∑ j ∈ labels ls, ρ j

/-- An (Ind1)/(Ind2) automorphism: label-wise multiplication by units. -/
def unitAct (u : ℕ → ℝ) (x : ℕ → ℝ) : ℕ → ℝ := fun j => u j * x j

/-- Log-radii of the Θ-pilot region: `j·d − j²·|log q|` at label `j`. -/
noncomputable def rhoTheta (ls : ℕ) (d D : ℝ) : ℕ → ℝ := fun j => (j : ℝ) * d - (j : ℝ) ^ 2 * qDeg ls D

/-- Log-radii of the `q`-pilot region: `−|log q|` at every label. -/
noncomputable def rhoQ (ls : ℕ) (D : ℝ) : ℕ → ℝ := fun _ => -qDeg ls D

/-- The possible images of the Θ-pilot under (Ind3) with enlargement `c`, after
transport `s`: every box whose log-radii are at most `ρΘ + c + s`. -/
def possibleImages (ls : ℕ) (c s : ℕ → ℝ) (d D : ℝ) : Set (Set (ℕ → ℝ)) :=
  {R | ∃ ρ : ℕ → ℝ, R = box ls ρ ∧ ∀ j ∈ labels ls, ρ j ≤ rhoTheta ls d D j + c j + s j}

/-- The transport `s` preserves log-volume. -/
def VolPreserving (ls : ℕ) (s : ℕ → ℝ) : Prop := ∑ j ∈ labels ls, s j = 0

/-- **The disputed step, in the container model**: after transport `s`, the
`q`-pilot region lies in the holomorphic hull of the possible images of the
Θ-pilot (so it is one of them, by (Ind3)). -/
def QPilotInHull (ls : ℕ) (c s : ℕ → ℝ) (d D : ℝ) : Prop :=
  box ls (rhoQ ls D) ⊆ box ls (fun j => rhoTheta ls d D j + c j + s j)

/-! ## Reconstruction from coric data (the interface of the anabelian step)

Mochizuki's multiradial algorithm reconstructs objects from data that the Θ-link
shares between the two Hodge theatres: the `F^{⊩×μ}`-prime strips
`G_v ⟲ O^{×μ}`, which Scholze–Stix (§2.1.9) note are "canonically the same on both
sides". The Θ-link identifies the abstract pilot monoids and forgets the concrete
embeddings `q ↦ o_{k̄_v}`, `Θ ↦ (q^(j²))_j`.

The content of the anabelian reconstruction is not formalised. What is formalised
is the property the rest of the argument uses: a reconstruction *algorithm*
produces its output from the isomorphism class of the coric data. The coric data
are modelled by an arbitrary type `K` with a setoid of isomorphisms. -/

/-- One Hodge theatre as seen by the Θ-link: its coric data and the concrete degree
of its pilot (`j²·|log q|` on the Θ-side, `|log q|` on the `q`-side). The Θ-link
does not see `concreteDeg`. -/
structure Side (K : Type*) where
  coric : K
  concreteDeg : ℝ

/-- The Θ-link: an isomorphism of coric data. Concrete degrees are forgotten. -/
def ThetaLink {K : Type*} (iso : Setoid K) (h₁ h₂ : Side K) : Prop := iso.r h₁.coric h₂.coric

/-- A reconstruction algorithm: a construction from coric data that gives the
same output on isomorphic inputs. -/
def IsAlgorithm {K α : Type*} (iso : Setoid K) (R : K → α) : Prop :=
  ∀ a b, iso.r a b → R a = R b

end Cor312
