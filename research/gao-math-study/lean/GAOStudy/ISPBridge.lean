import Mathlib

/-!
# A formal bridge between Anthropic's ISP statement and OpenAI family 293

Two labs published results on invariant subspaces of operators on Hilbert space:

* Anthropic, `anthropics/formal-math/isp-hilbert-spaces/Statement.lean`: `OnL2`, an operator on
  `ℓ²` with no closed invariant subspace other than `⊥` and `⊤`.
* OpenAI, `openai/math/lean/ComparatorChallenges/HyperinvariantSubspaces.lean`: `FullClaim`, a
  nonzero *quasinilpotent* operator whose commutant is transitive (no nontrivial closed
  hyperinvariant subspace), with commutant `≠ ⊤` and closed in the strong operator topology.

Both statements are copied below word for word (namespaces adjusted), so the theorems here are
about the published statements, not paraphrases. What is proved:

* `commutant_isClosed_sot`: the commutant of *every* operator is SOT-closed, so that conjunct
  of `FullClaim` carries no information.
* `onL2_bridge`: `OnL2` gives an operator on `ℓ²` meeting every conjunct of `FullClaim` except
  quasinilpotence.
* `fullClaim_of_quasinilpotent`: if some operator without nontrivial closed invariant subspaces
  on `ℓ²` is also quasinilpotent, then `FullClaim` holds on `ℓ²`.

So neither published statement implies the other as written: Anthropic's is stronger on the
subspace question, OpenAI's asks in addition for quasinilpotence, which Anthropic's statement does
not assert. Whether Anthropic's operator is quasinilpotent is the one missing piece.

The copied definitions are elaborated against this project's Mathlib (v4.32.0), not against
the Mathlib versions the two labs pinned.
-/

open Filter
open scoped Topology

namespace GAOStudy.ISPBridge

/-! ## Anthropic's statement, verbatim -/

namespace Statement

/-- The Hilbert space of square-summable complex sequences. -/
abbrev L2 : Type := ↥(lp (fun _ : ℕ => ℂ) 2)

/-- Theorem 1.1 of the paper: on `ℓ²(ℕ, ℂ)` there is a bounded operator whose only closed
invariant subspaces are `⊥` and `⊤`. -/
def OnL2 : Prop := ∃ T : L2 →L[ℂ] L2, ∀ M : Submodule ℂ L2,
    IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤

end Statement

/-! ## OpenAI's statement, verbatim -/

namespace Hyperinvariant

universe u

section

variable {H : Type u} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

def commutant (T : H →L[ℂ] H) : Subalgebra ℂ (H →L[ℂ] H) :=
  Subalgebra.centralizer ℂ ({T} : Set (H →L[ℂ] H))

def TransitiveCommutant (T : H →L[ℂ] H) : Prop :=
  ∀ K : Submodule ℂ H, IsClosed (K : Set H) →
    (∀ A : H →L[ℂ] H, A * T = T * A → ∀ x ∈ K, A x ∈ K) →
    K = ⊥ ∨ K = ⊤

@[implicit_reducible] def strongOperatorTopology : TopologicalSpace (H →L[ℂ] H) :=
  TopologicalSpace.induced (fun A : H →L[ℂ] H => (fun x : H => A x)) inferInstance

def FullClaim : Prop :=
  ∃ T : H →L[ℂ] H, T ≠ 0 ∧
    Tendsto (fun n : ℕ => ‖T ^ n‖ ^ (1 / (n : ℝ))) atTop (𝓝 0) ∧
    TransitiveCommutant T ∧ commutant T ≠ ⊤ ∧
    @IsClosed (H →L[ℂ] H) strongOperatorTopology (commutant T : Set (H →L[ℂ] H))

end

end Hyperinvariant

open Statement Hyperinvariant

/-! ## The bridge -/

section General

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

lemma mem_commutant_iff {T A : H →L[ℂ] H} : A ∈ commutant T ↔ A * T = T * A := by
  simp only [commutant, Subalgebra.mem_centralizer_iff, Set.mem_singleton_iff, forall_eq]
  exact eq_comm

/-- The commutant of any operator is closed in the strong operator topology. -/
theorem commutant_isClosed_sot (T : H →L[ℂ] H) :
    @IsClosed (H →L[ℂ] H) strongOperatorTopology (commutant T : Set (H →L[ℂ] H)) := by
  have hset : (commutant T : Set (H →L[ℂ] H)) = ⋂ x : H, {A | A (T x) = T (A x)} := by
    ext A
    simp only [SetLike.mem_coe, mem_commutant_iff, Set.mem_iInter, Set.mem_setOf_eq]
    constructor
    · intro h x
      simpa using congrArg (fun B : H →L[ℂ] H => B x) h
    · intro h
      ext x
      simpa using h x
  rw [hset]
  unfold strongOperatorTopology
  rw [isClosed_induced_iff]
  refine ⟨⋂ x : H, {g : H → H | g (T x) = T (g x)}, ?_, ?_⟩
  · exact isClosed_iInter fun x =>
      isClosed_eq (continuous_apply (T x)) (T.continuous.comp (continuous_apply x))
  · ext A; simp

/-- An operator with no nontrivial closed invariant subspace has a transitive commutant: a
hyperinvariant subspace is invariant under `T` itself. -/
lemma transitiveCommutant_of_noInvariant {T : H →L[ℂ] H}
    (hT : ∀ M : Submodule ℂ H, IsClosed (M : Set H) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤) :
    TransitiveCommutant T :=
  fun K hK hinv => hT K hK (hinv T rfl)

end General

section L2

/-- The first unit vector of `ℓ²`. -/
noncomputable def e (i : ℕ) : L2 := lp.single 2 i (1 : ℂ)

lemma e_apply_self (i : ℕ) : (e i : ℕ → ℂ) i = 1 :=
  lp.single_apply_self (E := fun _ : ℕ => ℂ) 2 i (1 : ℂ)

lemma e_apply_ne {i j : ℕ} (h : j ≠ i) : (e i : ℕ → ℂ) j = 0 :=
  lp.single_apply_ne (E := fun _ : ℕ => ℂ) 2 i (1 : ℂ) h

lemma norm_e (i : ℕ) : ‖e i‖ = 1 := by
  rw [e, lp.norm_single (by norm_num)]
  simp

/-- The line through `e 0`. -/
noncomputable def K0 : Submodule ℂ L2 := ℂ ∙ e 0

lemma K0_closed : IsClosed (K0 : Set L2) := by
  haveI : FiniteDimensional ℂ K0 := by unfold K0; infer_instance
  exact Submodule.closed_of_finiteDimensional K0

lemma K0_ne_bot : K0 ≠ ⊥ := by
  intro h
  have he : e 0 ∈ K0 := Submodule.mem_span_singleton_self _
  rw [h, Submodule.mem_bot] at he
  have := congrArg (fun v : L2 => (v : ℕ → ℂ) 0) he
  simp [e_apply_self] at this

lemma K0_ne_top : K0 ≠ ⊤ := by
  intro h
  have he : e 1 ∈ K0 := by rw [h]; exact Submodule.mem_top
  obtain ⟨c, hc⟩ := Submodule.mem_span_singleton.1 he
  have := congrArg (fun v : L2 => (v : ℕ → ℂ) 1) hc
  simp only [lp.coeFn_smul, Pi.smul_apply, smul_eq_mul] at this
  rw [e_apply_self, e_apply_ne (by norm_num), mul_zero] at this
  exact zero_ne_one this

/-- The rank-one projection onto `K0`. -/
noncomputable def P0 : L2 →L[ℂ] L2 := (innerSL ℂ (e 0)).smulRight (e 0)

lemma P0_apply (x : L2) : P0 x = (inner ℂ (e 0) x) • e 0 := by
  simp [P0]

lemma P0_mem (x : L2) : P0 x ∈ K0 := by
  rw [P0_apply]; exact Submodule.smul_mem _ _ (Submodule.mem_span_singleton_self _)

lemma P0_fix {y : L2} (hy : y ∈ K0) : P0 y = y := by
  obtain ⟨c, rfl⟩ := Submodule.mem_span_singleton.1 hy
  rw [map_smul, P0_apply, inner_self_eq_norm_sq_to_K, norm_e]
  simp

/-- On `ℓ²`, an operator without nontrivial closed invariant subspaces is not `0`. -/
lemma ne_zero_of_noInvariant {T : L2 →L[ℂ] L2}
    (hT : ∀ M : Submodule ℂ L2, IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤) :
    T ≠ 0 := by
  rintro rfl
  rcases hT K0 K0_closed (fun x _ => by simp) with h | h
  · exact K0_ne_bot h
  · exact K0_ne_top h

/-- On `ℓ²`, an operator without nontrivial closed invariant subspaces does not commute with
everything: otherwise it commutes with the projection onto `K0`, which makes `K0` invariant. -/
lemma commutant_ne_top_of_noInvariant {T : L2 →L[ℂ] L2}
    (hT : ∀ M : Submodule ℂ L2, IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤) :
    commutant T ≠ ⊤ := by
  intro htop
  have hP : P0 * T = T * P0 := mem_commutant_iff.1 (by rw [htop]; exact Algebra.mem_top)
  have hinv : ∀ y ∈ K0, T y ∈ K0 := by
    intro y hy
    have h1 : T y = P0 (T y) := by
      conv_lhs => rw [← P0_fix hy]
      exact (congrArg (fun B : L2 →L[ℂ] L2 => B y) hP).symm
    rw [h1]; exact P0_mem _
  rcases hT K0 K0_closed hinv with h | h
  · exact K0_ne_bot h
  · exact K0_ne_top h

/-- **Bridge.** Anthropic's `OnL2` yields an operator on `ℓ²` satisfying every conjunct of
OpenAI's `FullClaim` except quasinilpotence. -/
theorem onL2_bridge (h : OnL2) :
    ∃ T : L2 →L[ℂ] L2, T ≠ 0 ∧ TransitiveCommutant T ∧ commutant T ≠ ⊤ ∧
      @IsClosed (L2 →L[ℂ] L2) strongOperatorTopology (commutant T : Set (L2 →L[ℂ] L2)) := by
  obtain ⟨T, hT⟩ := h
  exact ⟨T, ne_zero_of_noInvariant hT, transitiveCommutant_of_noInvariant hT,
    commutant_ne_top_of_noInvariant hT, commutant_isClosed_sot T⟩

/-- The missing piece, isolated: a *quasinilpotent* operator on `ℓ²` without nontrivial closed
invariant subspaces gives OpenAI's `FullClaim` on `ℓ²`. -/
theorem fullClaim_of_quasinilpotent
    (h : ∃ T : L2 →L[ℂ] L2,
      (∀ M : Submodule ℂ L2, IsClosed (M : Set L2) → (∀ x ∈ M, T x ∈ M) → M = ⊥ ∨ M = ⊤) ∧
      Tendsto (fun n : ℕ => ‖T ^ n‖ ^ (1 / (n : ℝ))) atTop (𝓝 0)) :
    FullClaim (H := L2) := by
  obtain ⟨T, hT, hq⟩ := h
  exact ⟨T, ne_zero_of_noInvariant hT, hq, transitiveCommutant_of_noInvariant hT,
    commutant_ne_top_of_noInvariant hT, commutant_isClosed_sot T⟩

end L2

end GAOStudy.ISPBridge
