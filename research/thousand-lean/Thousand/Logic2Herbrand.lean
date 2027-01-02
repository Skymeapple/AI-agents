import Thousand.LogicCompleteness
import Mathlib.ModelTheory.Complexity
import Mathlib.ModelTheory.Substructures

/-! # Herbrand's theorem -/

open FirstOrder Language Set
open Thousand.LogicCompleteness

universe u v w

namespace Thousand.Logic2Herbrand

variable {L : Language.{u, v}} {α : Type w}

/-- The instance `φ[t₁, …, tₙ]` of a formula with `n` bound variables in scope. -/
def instances {n : ℕ} (φ : L.BoundedFormula α n) (t : Fin n → L.Term (α ⊕ Fin 0)) : L.Formula α :=
  sub φ 0 (Sum.elim (fun a => .var (.inl a)) t)

theorem realize_instances {n : ℕ} (φ : L.BoundedFormula α n) (t : Fin n → L.Term (α ⊕ Fin 0))
    {M : Type*} [L.Structure M] (v : α → M) (xs : Fin 0 → M) :
    BoundedFormula.Realize (instances φ t) v xs ↔
      φ.Realize v fun i => (t i).realize (Sum.elim v xs) := by
  unfold instances
  rw [realize_sub]; rfl

/-- If `∃ x₁ … xₙ, φ` holds in all structures, then a finite disjunction of instances does. -/
theorem exists_disjunction [Nonempty (L.Term (α ⊕ Fin 0))] {n : ℕ} {φ : L.BoundedFormula α n}
    (hφ : φ.IsQF) (h : Prov ∅ φ.exs) :
    ∃ (k : ℕ) (t : Fin k → Fin n → L.Term (α ⊕ Fin 0)),
      Prov ∅ (BoundedFormula.iSup fun i => instances φ (t i)) := by
  by_contra hno
  push Not at hno
  have hcon : Consistent (range fun t => (instances φ t).imp .falsum) := by
    intro hp
    obtain ⟨Δ, h1, h2, h3⟩ := hp.finite
    obtain ⟨T, -, hT, rfl⟩ := exists_subset_image_finite_and.1
      ⟨Δ, by rw [image_univ]; exact h1, h2, rfl⟩
    have := hT.fintype
    let e := (Fintype.equivFin T).symm
    refine hno (Fintype.card T) (fun i => (e i).1) ((completeness _ _).2 fun M _ _ v _ => ?_)
    by_contra hc
    refine soundness h3 v (default : Fin 0 → M) ?_
    rintro _ ⟨t, ht, rfl⟩ h4
    refine hc (BoundedFormula.realize_iSup.2 ⟨e.symm ⟨t, ht⟩, ?_⟩)
    simpa using h4
  obtain ⟨M, _, _, v, hv⟩ := exists_model hcon
  -- the substructure of the values of terms
  let S : L.Substructure M := Substructure.closure L (range v)
  have hval (t : L.Term (α ⊕ Fin 0)) : t.realize (Sum.elim v default) ∈ S := by
    refine Term.realize_mem _ _ fun x => ?_
    rcases x with a | i
    · exact Substructure.subset_closure ⟨a, rfl⟩
    · exact i.elim0
  have hS : Nonempty S := ⟨⟨_, hval (Classical.arbitrary _)⟩⟩
  have hterm (x : S) : ∃ t : L.Term (α ⊕ Fin 0), t.realize (Sum.elim v default) = (x : M) := by
    obtain ⟨t, ht⟩ := Substructure.mem_closure_iff_exists_term.1 x.2
    choose f hf using fun y : range v => y.2
    refine ⟨t.subst fun y => .var (.inl (f y)), ?_⟩
    rw [Term.realize_subst, ← ht]
    congr 1
    funext y; exact hf y
  let v' : α → S := fun a => ⟨v a, Substructure.subset_closure ⟨a, rfl⟩⟩
  have h1 := soundness (M := S) h v' default (by simp)
  obtain ⟨xs, hxs⟩ := BoundedFormula.realize_exs.1 h1
  choose t ht using fun i => hterm (xs i)
  have h2 := (hφ.realize_embedding S.subtype).2 hxs
  refine hv _ ⟨t, rfl⟩ ((realize_instances φ t v default).2 ?_)
  rw [show (fun i => (t i).realize (Sum.elim v default)) = S.subtype ∘ xs from funext ht]
  exact h2

/-- Q1930577, **Herbrand's theorem**: let `φ(y₁, …, yₙ)` be a quantifier-free formula, which may contain
other free variables. The formula `∃ y₁ … yₙ, φ(y₁, …, yₙ)` is provable if and only if there are finitely
many tuples of terms `t₁, …, tₖ` such that the quantifier-free formula `φ(t₁) ∨ ⋯ ∨ φ(tₖ)` is provable.
(There must be at least one term, that is, a free variable or a constant.) -/
theorem herbrand [Nonempty (L.Term (α ⊕ Fin 0))] {n : ℕ} {φ : L.BoundedFormula α n} (hφ : φ.IsQF) :
    Prov ∅ φ.exs ↔ ∃ (k : ℕ) (t : Fin k → Fin n → L.Term (α ⊕ Fin 0)),
      Prov ∅ (BoundedFormula.iSup fun i => instances φ (t i)) := by
  refine ⟨exists_disjunction hφ, ?_⟩
  rintro ⟨k, t, h⟩
  refine (completeness _ _).2 fun M _ _ v _ => ?_
  obtain ⟨i, hi⟩ := BoundedFormula.realize_iSup.1 (soundness h v (default : Fin 0 → M) (by simp))
  exact BoundedFormula.realize_exs.2 ⟨_, (realize_instances φ (t i) v default).1 hi⟩

/-- **Herbrand's theorem** in semantic form: `∃ y₁ … yₙ, φ` with quantifier-free `φ` holds in all nonempty
structures if and only if a finite disjunction of instances of `φ` does. -/
theorem herbrand_valid [Nonempty (L.Term (α ⊕ Fin 0))] {n : ℕ} {φ : L.BoundedFormula α n}
    (hφ : φ.IsQF) :
    (∀ (M : Type (max u v w)) [L.Structure M] [Nonempty M] (x : α → M), φ.exs.Realize x) ↔
      ∃ (k : ℕ) (t : Fin k → Fin n → L.Term (α ⊕ Fin 0)),
        ∀ (M : Type (max u v w)) [L.Structure M] [Nonempty M] (x : α → M),
          ∃ i, (instances φ (t i)).Realize x := by
  have key (ψ : L.Formula α) : Prov ∅ ψ ↔
      ∀ (M : Type (max u v w)) [L.Structure M] [Nonempty M] (x : α → M), ψ.Realize x := by
    rw [completeness]; simp
  rw [← key, herbrand hφ]
  simp only [key]
  refine exists_congr fun k => exists_congr fun t => forall_congr' fun M => forall_congr' fun _ =>
    forall_congr' fun _ => forall_congr' fun x => ?_
  exact BoundedFormula.realize_iSup

end Thousand.Logic2Herbrand
