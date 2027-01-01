import Mathlib

/-! # Representations of finite abelian groups (entry 11) -/

open Module

namespace Undergrad.AbelianRepresentations

variable {G : Type*} [CommGroup G] [Finite G] {V : Type*} [AddCommGroup V] [Module ℂ V]

/-- Every vector is a sum of common eigenvectors. -/
theorem span_eigenvectors (ρ : Representation ℂ G V) :
    Submodule.span ℂ {v : V | ∃ χ : G →* ℂ, ∀ g, ρ g v = χ g • v} = ⊤ := by
  classical
  have := Fintype.ofFinite G
  rw [eq_top_iff]
  rintro v -
  let p : AddChar (Additive G) ℂ → V := fun χ => ∑ g : G, χ (Additive.ofMul g⁻¹) • ρ g v
  have hp : ∀ χ h, ρ h (p χ) = χ (Additive.ofMul h) • p χ := by
    intro χ h
    simp only [p, map_sum, map_smul, Finset.smul_sum, smul_smul]
    refine Fintype.sum_equiv (Equiv.mulLeft h) _ _ fun g => ?_
    rw [Equiv.coe_mulLeft, map_mul, ← AddChar.map_add_eq_mul, ← ofMul_mul]
    congr 3
    rw [mul_inv_rev, mul_comm g⁻¹, mul_inv_cancel_left]
  have hsum : ∑ χ, p χ = (Fintype.card G : ℂ) • v := by
    simp only [p]
    rw [Finset.sum_comm]
    simp only [← Finset.sum_smul, AddChar.sum_apply_eq_ite]
    rw [Finset.sum_eq_single 1]
    · simp
    · intro g _ hg
      rw [ite_eq_right (by simpa using hg), zero_smul]
    · simp
  have hv : v = (Fintype.card G : ℂ)⁻¹ • ∑ χ, p χ := by
    rw [hsum, smul_smul, inv_mul_cancel₀ (Nat.cast_ne_zero.2 Fintype.card_ne_zero), one_smul]
  rw [hv]
  refine Submodule.smul_mem _ _ (Submodule.sum_mem _ fun χ _ => Submodule.subset_span ?_)
  exact ⟨χ.toMonoidHom.comp
    { toFun := fun g => Multiplicative.ofAdd (Additive.ofMul g), map_one' := rfl, map_mul' := fun _ _ => rfl },
    fun g => hp χ g⟩

/-- **Entry 11, representations of a finite abelian group.** Every finite-dimensional complex
representation `ρ` of a finite abelian group has a basis of common eigenvectors: in this basis each `ρ g` is
diagonal, with entries `χ i g` for some characters `χ i` of the group. In other words `ρ` is a direct sum of
one-dimensional representations. -/
theorem exists_basis_eigenvectors [FiniteDimensional ℂ V] (ρ : Representation ℂ G V) :
    ∃ (b : Basis (Fin (finrank ℂ V)) ℂ V) (χ : Fin (finrank ℂ V) → G →* ℂ),
      ∀ g i, ρ g (b i) = χ i g • b i := by
  let b₀ := Basis.ofSpan (span_eigenvectors ρ).ge
  have := Module.Finite.finite_basis b₀
  have := Fintype.ofFinite ((linearIndepOn_empty ℂ id).extend (Set.empty_subset
    {v : V | ∃ χ : G →* ℂ, ∀ g, ρ g v = χ g • v}))
  let b := b₀.reindex (Fintype.equivFinOfCardEq (finrank_eq_card_basis b₀).symm)
  have h : ∀ i, ∃ χ : G →* ℂ, ∀ g, ρ g (b i) = χ g • b i := fun i => by
    rw [Basis.reindex_apply]
    exact Basis.ofSpan_subset (span_eigenvectors ρ).ge ⟨_, rfl⟩
  choose χ hχ using h
  exact ⟨b, χ, fun g i => hχ i g⟩

end Undergrad.AbelianRepresentations
