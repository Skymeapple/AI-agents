import Mathlib
import Undergrad.AlgebraJordan

/-! # Representations of finite groups (entries 13, 14, 15, 16) -/

open Module Representation

namespace Undergrad.Convolution

variable {G k : Type*} [Group G] [Fintype G] [CommRing k]

/-- **Entry 14.** The convolution of two functions on a finite group:
`(f * g)(x) = ∑ y, f y * g (y⁻¹ x)`. -/
def conv (f g : G → k) (x : G) : k := ∑ y, f y * g (y⁻¹ * x)

/-- **Entry 14.** `(f * g)(x)` is the sum of `f a * g b` over all factorizations `x = a b`. -/
theorem conv_eq_sum_factorizations [DecidableEq G] (f g : G → k) (x : G) :
    conv f g x = ∑ p : G × G with p.1 * p.2 = x, f p.1 * g p.2 := by
  refine Finset.sum_bij (fun y _ => (y, y⁻¹ * x)) (by simp) (by simp) ?_ (by simp)
  rintro ⟨a, b⟩ h
  simp only [Finset.mem_filter, Finset.mem_univ, true_and] at h
  exact ⟨a, Finset.mem_univ _, by simp [← h]⟩

/-- **Entry 14.** Convolution is the multiplication of the group algebra. -/
theorem coeff_mul_eq_conv (a b : MonoidAlgebra k G) (x : G) :
    (a * b).coeff x = conv a.coeff b.coeff x := by
  classical
  rw [conv_eq_sum_factorizations, MonoidAlgebra.coeff_mul_antidiag a b x
    (Finset.univ.filter fun p : G × G => p.1 * p.2 = x) (by simp)]

/-- **Entry 14.** Convolution is associative. -/
theorem conv_assoc (f g h : G → k) : conv (conv f g) h = conv f (conv g h) := by
  ext x
  simp only [conv, Finset.sum_mul, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun y _ => ?_
  rw [← Equiv.sum_comp (Equiv.mulLeft y)]
  refine Finset.sum_congr rfl fun z _ => ?_
  simp [mul_assoc]

/-- **Entry 14.** Convolution is commutative on an abelian group. -/
theorem conv_comm {G : Type*} [CommGroup G] [Fintype G] (f g : G → k) : conv f g = conv g f := by
  ext x
  rw [conv, ← Equiv.sum_comp (Equiv.divLeft x)]
  refine Finset.sum_congr rfl fun y _ => ?_
  simp [div_eq_mul_inv, mul_comm]

/-- The Fourier transform of `f : G → k` at a representation `ρ`: `f̂(ρ) = ∑ a, f a • ρ a`. -/
noncomputable def fourierAt {V : Type*} [AddCommGroup V] [Module k V] (ρ : Representation k G V)
    (f : G → k) : End k V := ∑ a, f a • ρ a

/-- **Entry 14, transform of a convolution.** For every representation `ρ` of a finite group,
`(f * g)^(ρ) = f̂(ρ) ∘ ĝ(ρ)`. -/
theorem fourierAt_conv {V : Type*} [AddCommGroup V] [Module k V] (ρ : Representation k G V)
    (f g : G → k) : fourierAt ρ (conv f g) = fourierAt ρ f * fourierAt ρ g := by
  simp only [fourierAt, conv, Finset.sum_mul_sum, Finset.sum_smul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun y _ => ?_
  rw [← Equiv.sum_comp (Equiv.mulLeft y)]
  refine Finset.sum_congr rfl fun z _ => ?_
  simp [smul_smul, mul_comm]

end Undergrad.Convolution

namespace Undergrad.FiniteFourier

open scoped ComplexConjugate

variable {G : Type*} [AddCommGroup G] [Fintype G]

/-- **Entry 13.** The Fourier transform of a function `f` on a finite abelian group `G`, a function
on the dual group: `f̂(χ) = ∑ a, f a * conj (χ a)`. -/
noncomputable def fourier (f : G → ℂ) (χ : AddChar G ℂ) : ℂ := ∑ a, f a * conj (χ a)

/-- **Entry 13, Fourier inversion.** `f a = |G|⁻¹ ∑ χ, f̂(χ) χ(a)`. -/
theorem fourier_inversion (f : G → ℂ) (a : G) :
    f a = (Fintype.card G : ℂ)⁻¹ * ∑ χ, fourier f χ * χ a := by
  classical
  have h1 : ∀ b : G, ∑ χ : AddChar G ℂ, conj (χ b) * χ a = if b = a then (Fintype.card G : ℂ) else 0 := by
    intro b
    have := AddChar.sum_apply_eq_ite (a - b)
    simp only [AddChar.map_sub_eq_div, sub_eq_zero] at this
    simp_rw [eq_comm (a := b), ← this]
    refine Finset.sum_congr rfl fun χ _ => ?_
    rw [← AddChar.map_neg_eq_conj, AddChar.map_neg_eq_inv, div_eq_mul_inv, mul_comm]
  have h2 : ∑ χ, fourier f χ * χ a = f a * Fintype.card G := by
    simp only [fourier, Finset.sum_mul, mul_assoc]
    rw [Finset.sum_comm]
    simp only [← Finset.mul_sum, h1]
    simp
  rw [h2]
  have : (Fintype.card G : ℂ) ≠ 0 := by simp
  field_simp

/-- The Fourier transform as a linear map. -/
noncomputable def fourierLM : (G → ℂ) →ₗ[ℂ] (AddChar G ℂ → ℂ) where
  toFun := fourier
  map_add' f g := by
    ext χ; simp only [fourier, Pi.add_apply, add_mul, Finset.sum_add_distrib]
  map_smul' c f := by
    ext χ; simp only [fourier, Pi.smul_apply, smul_eq_mul, Finset.mul_sum, mul_assoc,
      RingHom.id_apply]

theorem fourierLM_bijective :
    Function.Bijective (fourierLM : (G → ℂ) →ₗ[ℂ] (AddChar G ℂ → ℂ)) := by
  have hinj : Function.Injective (fourierLM : (G → ℂ) →ₗ[ℂ] (AddChar G ℂ → ℂ)) := fun f g h => by
    have h' : fourier f = fourier g := h
    ext a; rw [fourier_inversion f, fourier_inversion g, h']
  have hd : finrank ℂ (G → ℂ) = finrank ℂ (AddChar G ℂ → ℂ) := by
    rw [finrank_fintype_fun_eq_card, finrank_fintype_fun_eq_card, AddChar.card_eq]
  exact ⟨hinj, (LinearMap.injective_iff_surjective_of_finrank_eq_finrank hd).1 hinj⟩

/-- **Entry 13.** The Fourier transform is a linear isomorphism from functions on `G` to functions
on the dual group. -/
noncomputable def fourierEquiv : (G → ℂ) ≃ₗ[ℂ] (AddChar G ℂ → ℂ) :=
  LinearEquiv.ofBijective fourierLM fourierLM_bijective

theorem fourierEquiv_apply (f : G → ℂ) : fourierEquiv f = fourier f := rfl

/-- **Entry 13, Plancherel/Parseval.** `∑ χ, f̂(χ) conj(ĝ(χ)) = |G| ∑ a, f a conj(g a)`. -/
theorem parseval (f g : G → ℂ) :
    ∑ χ, fourier f χ * conj (fourier g χ) = Fintype.card G * ∑ a, f a * conj (g a) := by
  have h : ∀ a, conj (g a) = (Fintype.card G : ℂ)⁻¹ * ∑ χ, conj (fourier g χ) * conj (χ a) := by
    intro a
    conv_lhs => rw [fourier_inversion g a]
    simp
  have h0 : (Fintype.card G : ℂ) ≠ 0 := by simp
  simp_rw [h, mul_left_comm (f _), ← Finset.mul_sum, mul_inv_cancel_left₀ h0, Finset.mul_sum]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun χ _ => ?_
  conv_lhs => rw [fourier, Finset.sum_mul]
  exact Finset.sum_congr rfl fun a _ => by ring

/-- **Entry 13.** The Fourier transform turns convolution `∑ b, f b * g (a - b)` into the pointwise
product. -/
theorem fourier_conv (f g : G → ℂ) (χ : AddChar G ℂ) :
    fourier (fun a => ∑ b, f b * g (a - b)) χ = fourier f χ * fourier g χ := by
  simp only [fourier, Finset.sum_mul]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun b _ => ?_
  rw [Finset.mul_sum]
  refine Fintype.sum_equiv (Equiv.subRight b) _ _ fun a => ?_
  have h : χ a = χ (a - b) * χ b := by rw [← AddChar.map_add_eq_mul, sub_add_cancel]
  rw [h, _root_.map_mul (starRingEnd ℂ), Equiv.subRight_apply]; ring

end Undergrad.FiniteFourier

namespace Undergrad.ClassFunctions

variable (G k : Type*) [Group G] [Field k]

/-- **Entry 15.** Class functions on a group `G`: functions constant on conjugacy classes, as a
subspace of all functions `G → k`. -/
def classFunction : Submodule k (G → k) where
  carrier := {f | ∀ g h, f (h * g * h⁻¹) = f g}
  zero_mem' := by simp
  add_mem' := by intro a b ha hb g h; simp [ha g h, hb g h]
  smul_mem' := by intro c a ha g h; simp [ha g h]

variable {G k}

/-- **Entry 15.** A function is a class function iff `f (a b) = f (b a)` for all `a, b`. -/
theorem mem_classFunction_iff {f : G → k} : f ∈ classFunction G k ↔ ∀ a b, f (a * b) = f (b * a) := by
  constructor
  · intro h a b
    have := h (a * b) b
    rwa [← mul_assoc, mul_inv_cancel_right, eq_comm] at this
  · intro h a b
    rw [h, inv_mul_cancel_left]

/-- **Entry 15.** Characters are class functions. -/
theorem character_mem {V : Type*} [AddCommGroup V] [Module k V]
    (ρ : Representation k G V) : ρ.character ∈ classFunction G k := fun g h => ρ.char_conj g h

/-- **Entry 15.** Class functions are the functions on the set of conjugacy classes. -/
def classFunctionEquiv : classFunction G k ≃ₗ[k] (ConjClasses G → k) where
  toFun f := Quotient.lift f.1 (fun a b h => by
    obtain ⟨c, hc⟩ := isConj_iff.1 h
    rw [← hc, f.2])
  invFun F := ⟨fun g => F (ConjClasses.mk g), fun g h => by
    exact congrArg F (ConjClasses.mk_eq_mk_iff_isConj.2 (isConj_iff.2 ⟨h⁻¹, by simp [mul_assoc]⟩))⟩
  map_add' f g := by ext x; obtain ⟨x, rfl⟩ := ConjClasses.exists_rep x; rfl
  map_smul' c f := by ext x; obtain ⟨x, rfl⟩ := ConjClasses.exists_rep x; rfl
  left_inv f := rfl
  right_inv F := by ext x; obtain ⟨x, rfl⟩ := ConjClasses.exists_rep x; rfl

/-- **Entry 15.** For a finite group the dimension of the space of class functions is the number of
conjugacy classes. -/
theorem finrank_classFunction [Finite G] :
    finrank k (classFunction G k) = Nat.card (ConjClasses G) := by
  have := Fintype.ofFinite (ConjClasses G)
  rw [classFunctionEquiv.finrank_eq, finrank_fintype_fun_eq_card, Nat.card_eq_fintype_card]

end Undergrad.ClassFunctions

namespace Undergrad.Characters

open Undergrad.ClassFunctions
open scoped ComplexConjugate

variable {G : Type*} [Group G]

/-- `χ` is the character of an irreducible finite-dimensional complex representation of `G`. (Every
`d`-dimensional representation is isomorphic to one on `Fin d → ℂ`, see
`isIrrChar_character`.) -/
def IsIrrChar (χ : G → ℂ) : Prop :=
  ∃ (d : ℕ) (ρ : Representation ℂ G (Fin d → ℂ)), ρ.IsIrreducible ∧ ρ.character = χ

/-- The Hermitian inner product `⟨f, g⟩ = |G|⁻¹ ∑ x, conj (f x) * g x`. -/
noncomputable def charInner [Fintype G] (f g : G → ℂ) : ℂ :=
  (Fintype.card G : ℂ)⁻¹ * ∑ x, conj (f x) * g x

variable {V : Type*} [AddCommGroup V] [Module ℂ V] [FiniteDimensional ℂ V]

/-- `χ(g⁻¹)` is the complex conjugate of `χ(g)`. -/
theorem character_inv [Finite G] (ρ : Representation ℂ G V) (g : G) :
    ρ.character g⁻¹ = conj (ρ.character g) := by
  have hN : 0 < orderOf g := orderOf_pos g
  have h5 : ∃ p : Polynomial ℂ, p.Splits ∧ p.Separable ∧ Polynomial.aeval (ρ g) p = 0 := by
    refine ⟨Polynomial.X ^ orderOf g - Polynomial.C 1, IsAlgClosed.splits _,
      Polynomial.separable_X_pow_sub_C 1 (by exact_mod_cast hN.ne') one_ne_zero, ?_⟩
    rw [map_sub, map_pow, Polynomial.aeval_X, ← map_pow, pow_orderOf_eq_one]; simp
  obtain ⟨b, hb⟩ := ((Reduction.isDiagonalizable_tfae (ρ g)).out 5 2).1 h5
  choose μ hμ using hb
  have h1 : ∀ i, μ i ^ orderOf g = 1 := fun i => by
    have h := (hμ i).pow_apply (orderOf g)
    rw [← map_pow, pow_orderOf_eq_one, map_one, one_apply_eq_self] at h
    by_contra h2
    have h3 : (1 - μ i ^ orderOf g) • b i = 0 := by rw [sub_smul, ← h, one_smul, sub_self]
    rcases smul_eq_zero.1 h3 with h4 | h4
    · exact h2 (sub_eq_zero.1 h4).symm
    · exact b.ne_zero i h4
  have h2 : ∀ i, conj (μ i) * μ i = 1 := fun i => by
    rw [← Complex.normSq_eq_conj_mul_self, Complex.normSq_eq_norm_sq,
      Complex.norm_eq_one_of_pow_eq_one (h1 i) hN.ne']
    simp
  have h3 : ∀ i, ρ g⁻¹ (b i) = conj (μ i) • b i := fun i => by
    have h4 : ρ g⁻¹ (ρ g (b i)) = b i := by
      rw [← mul_apply_eq_comp, ← map_mul, inv_mul_cancel, map_one, one_apply_eq_self]
    rw [(hμ i).apply_eq_smul, map_smul] at h4
    conv_rhs => rw [← h4, smul_smul, h2, one_smul]
  simp only [character, LinearMap.trace_eq_matrix_trace ℂ b, Matrix.trace, Matrix.diag_apply,
    LinearMap.toMatrix_apply, h3, (hμ _).apply_eq_smul, map_sum]
  simp

/-- A finite-dimensional complex representation is irreducible iff the norm of its character is `1`,
i.e. `∑ g, χ(g) χ(g⁻¹) = |G|`. -/
theorem irreducible_iff_norm [Fintype G] (ρ : Representation ℂ G V) :
    ρ.IsIrreducible ↔ ∑ g, ρ.character g * ρ.character g⁻¹ = Fintype.card G := by
  have h0 : (Nat.card G : ℂ) ≠ 0 := by simp
  have : Invertible (Nat.card G : ℂ) := invertibleOfNonzero h0
  have key := card_inv_mul_sum_char_mul_char_eq_finrank ρ ρ
  rw [← Nat.card_eq_fintype_card]
  constructor
  · intro h
    rw [IsIrreducible.finrank_intertwiningMap_self, Nat.cast_one] at key
    field_simp at key
    exact key
  · intro h
    rw [h, inv_mul_cancel₀ h0] at key
    have h1 : finrank ℂ (Module.End (MonoidAlgebra ℂ G) ρ.asModule) = 1 := by
      rw [← (IntertwiningMap.equivAlgEnd (ρ := ρ)).toLinearEquiv.finrank_eq]
      exact_mod_cast key.symm
    rw [irreducible_iff_isSimpleModule_asModule, isSimpleModule_iff]
    have hnt : Nontrivial (Module.End (MonoidAlgebra ℂ G) ρ.asModule) :=
      nontrivial_of_finrank_pos (R := ℂ) (by omega)
    have hnt' : Nontrivial ρ.asModule := by
      by_contra h2
      rw [not_nontrivial_iff_subsingleton] at h2
      exact not_subsingleton _ (inferInstance : Subsingleton
        (Module.End (MonoidAlgebra ℂ G) ρ.asModule))
    refine { eq_bot_or_eq_top := fun W => ?_ }
    obtain ⟨W', hW⟩ := exists_isCompl W
    let P : Module.End (MonoidAlgebra ℂ G) ρ.asModule := W.projection W' hW
    obtain ⟨c, hc⟩ := (finrank_eq_one_iff_of_nonzero' (1 : Module.End (MonoidAlgebra ℂ G) ρ.asModule)
      one_ne_zero).1 h1 P
    by_cases hc0 : c = 0
    · left
      rw [eq_bot_iff]
      intro x hx
      have h3 : P x = x := Submodule.projection_apply_left hW ⟨x, hx⟩
      rw [← hc, hc0, zero_smul] at h3
      exact h3.symm
    · right
      rw [eq_top_iff]
      intro x _
      have h3 : P (c⁻¹ • x) = x := by
        rw [← hc]
        simp [smul_smul, hc0]
      rw [← h3]
      exact Submodule.projection_apply_mem hW _

/-- The character of any irreducible finite-dimensional complex representation is one of the
`IsIrrChar`. -/
theorem isIrrChar_character [Fintype G] (ρ : Representation ℂ G V) (h : ρ.IsIrreducible) :
    IsIrrChar ρ.character := by
  let b := finBasis ℂ V
  let e : V ≃ₗ[ℂ] (Fin (finrank ℂ V) → ℂ) := b.equivFun
  let σ : Representation ℂ G (Fin (finrank ℂ V) → ℂ) :=
    (e.conjAlgEquiv ℂ : End ℂ V →* End ℂ (Fin (finrank ℂ V) → ℂ)).comp ρ
  have hσ : σ.character = ρ.character := by
    ext g
    exact LinearMap.trace_conj' (ρ g) e
  refine ⟨_, σ, ?_, hσ⟩
  rw [irreducible_iff_norm, hσ]
  exact (irreducible_iff_norm ρ).1 h

/-- **Entry 16, orthonormality.** The irreducible characters are orthonormal. -/
theorem charInner_irr [Fintype G] {χ ψ : G → ℂ} (hχ : IsIrrChar χ) (hψ : IsIrrChar ψ) :
    charInner χ ψ = open scoped Classical in if χ = ψ then 1 else 0 := by
  classical
  obtain ⟨d, ρ, hρ, rfl⟩ := hχ
  obtain ⟨d', σ, hσ, rfl⟩ := hψ
  have h0 : (Nat.card G : ℂ) ≠ 0 := by simp
  have : Invertible (Nat.card G : ℂ) := invertibleOfNonzero h0
  have h1 : charInner ρ.character σ.character =
      (Nat.card G : ℂ)⁻¹ * ∑ g, σ.character g * ρ.character g⁻¹ := by
    rw [charInner, Nat.card_eq_fintype_card]
    congr 1
    exact Finset.sum_congr rfl fun g _ => by rw [character_inv, mul_comm]
  rw [h1]
  split_ifs with h
  · rw [← h, (irreducible_iff_norm ρ).1 hρ, ← Nat.card_eq_fintype_card, inv_mul_cancel₀ h0]
  · rw [char_orthonormal σ ρ, ite_eq_right]
    rintro ⟨e⟩
    exact h (char_iso e)

/-- Key step: a central element `a = ∑ f(g⁻¹) g` with `f` orthogonal to all irreducible characters
kills every simple module. -/
theorem smul_eq_zero_of_simple [Fintype G] {f : G → ℂ}
    (h : ∀ χ, IsIrrChar χ → charInner χ f = 0) (a : MonoidAlgebra ℂ G)
    (ha : a = ∑ g, MonoidAlgebra.single g (f g⁻¹)) (hcomm : ∀ x : MonoidAlgebra ℂ G, x * a = a * x)
    (M : Type*) [AddCommGroup M] [Module (MonoidAlgebra ℂ G) M]
    [hM : IsSimpleModule (MonoidAlgebra ℂ G) M] (m : M) : a • m = 0 := by
  let _ : Module ℂ M := Module.compHom M (algebraMap ℂ (MonoidAlgebra ℂ G))
  have : IsScalarTower ℂ (MonoidAlgebra ℂ G) M := IsScalarTower.of_algebraMap_smul fun _ _ => rfl
  let ρ : Representation ℂ G M := ofModule' M
  have hact : ∀ (r : MonoidAlgebra ℂ G) (m : M), ρ.asAlgebraHom r m = r • m := fun r m => by
    have h1 : ρ.asAlgebraHom = Algebra.lsmul ℂ ℂ M :=
      (MonoidAlgebra.lift ℂ (End ℂ M) G).apply_symm_apply _
    rw [h1]; rfl
  let e : ρ.asModule ≃ₗ[MonoidAlgebra ℂ G] M :=
    { ρ.asModuleEquiv with
      map_smul' := fun r x => (ρ.asModuleEquiv_map_smul r x).trans (hact r _) }
  have hρ : ρ.IsIrreducible := by
    rw [irreducible_iff_isSimpleModule_asModule]
    exact IsSimpleModule.congr e
  have hfin : FiniteDimensional ℂ M := Module.Finite.trans (MonoidAlgebra ℂ G) M
  have hnt : Nontrivial M := IsSimpleModule.nontrivial (MonoidAlgebra ℂ G) M
  let T : IntertwiningMap ρ ρ := ⟨ρ.asAlgebraHom a, fun g => by
    have h3 := congrArg ρ.asAlgebraHom (hcomm (MonoidAlgebra.single g 1))
    rw [map_mul, map_mul, asAlgebraHom_single_one] at h3
    exact h3.symm⟩
  obtain ⟨c, hc⟩ := (IsIrreducible.algebraMap_intertwiningMap_bijective_of_isAlgClosed
    (ρ := ρ)).2 T
  have hT : ρ.asAlgebraHom a = c • (1 : End ℂ _) := by
    ext v
    exact (congrArg (fun S : IntertwiningMap ρ ρ => S v) hc).symm
  have htr : LinearMap.trace ℂ _ (ρ.asAlgebraHom a) = 0 := by
    have h4 := h _ (isIrrChar_character ρ hρ)
    have h0 : (Fintype.card G : ℂ) ≠ 0 := by simp
    rw [charInner, mul_eq_zero, or_iff_right (inv_ne_zero h0)] at h4
    rw [ha, map_sum, map_sum, ← h4, ← Equiv.sum_comp (Equiv.inv G)]
    refine Finset.sum_congr rfl fun g _ => ?_
    rw [asAlgebraHom_single, map_smul, smul_eq_mul, Equiv.inv_apply, inv_inv, ← character_inv,
      mul_comm]
    rfl
  rw [hT, map_smul, LinearMap.trace_one, smul_eq_mul, mul_eq_zero] at htr
  have hc0 : c = 0 := htr.resolve_right (by
    exact_mod_cast (finrank_pos (R := ℂ) (M := M)).ne')
  rw [← hact, hT, hc0, zero_smul, LinearMap.zero_apply]

/-- A class function orthogonal to all irreducible characters vanishes. -/
theorem eq_zero_of_orthogonal [Fintype G] {f : G → ℂ} (hf : f ∈ classFunction G ℂ)
    (h : ∀ χ, IsIrrChar χ → charInner χ f = 0) : f = 0 := by
  let a : MonoidAlgebra ℂ G := ∑ g, MonoidAlgebra.single g (f g⁻¹)
  have hcoeff : ∀ g, a.coeff g = f g⁻¹ := fun g => by
    classical
    simp [a, Finsupp.single_apply]
  have hcomm : ∀ x : MonoidAlgebra ℂ G, x * a = a * x := by
    classical
    intro x
    induction x using MonoidAlgebra.induction_linear with
    | zero => simp
    | add x y hx hy => rw [add_mul, mul_add, hx, hy]
    | single h r =>
      ext g
      rw [MonoidAlgebra.coeff_single_mul_eq_mul_coeff (h⁻¹ * g) (by simp [eq_inv_mul_iff_mul_eq]),
        MonoidAlgebra.coeff_mul_single_eq_coeff_mul (g * h⁻¹) (by simp [eq_mul_inv_iff_mul_eq]), hcoeff, hcoeff, mul_comm]
      congr 1
      simpa using mem_classFunction_iff.1 hf g⁻¹ h
  have ha : a = 0 := by
    have h1 : a ∈ Ring.jacobson (MonoidAlgebra ℂ G) := by
      rw [Ring.jacobson_eq_sInf_isMaximal, Ideal.mem_sInf]
      intro I hI
      have hI' : I.IsMaximal := hI
      have hM : IsSimpleModule (MonoidAlgebra ℂ G) (MonoidAlgebra ℂ G ⧸ I) :=
        isSimpleModule_iff_isCoatom.2 hI'.out
      have h2 := smul_eq_zero_of_simple h a rfl hcomm (MonoidAlgebra ℂ G ⧸ I)
        (Submodule.Quotient.mk 1)
      rwa [← Submodule.Quotient.mk_smul, smul_eq_mul, mul_one, Submodule.Quotient.mk_eq_zero] at h2
    rw [IsSemisimpleRing.jacobson_eq_bot] at h1
    exact h1
  ext g
  have := hcoeff g⁻¹
  rw [ha, inv_inv] at this
  exact this.symm

/-- **Entry 16, orthonormal basis of irreducible characters.** For a finite group `G` the irreducible
complex characters are orthonormal for `⟨f, g⟩ = |G|⁻¹ ∑ x, conj (f x) * g x`, linearly independent,
and span the space of class functions. -/
theorem irreducible_characters_orthonormal_basis [Fintype G] :
    (∀ χ ψ : {χ : G → ℂ // IsIrrChar χ}, charInner χ.1 ψ.1 =
      open scoped Classical in if χ = ψ then 1 else 0) ∧
    LinearIndependent ℂ (Subtype.val : {χ : G → ℂ // IsIrrChar χ} → G → ℂ) ∧
    Submodule.span ℂ {χ : G → ℂ | IsIrrChar χ} = classFunction G ℂ := by
  classical
  have h1 : ∀ χ ψ : {χ : G → ℂ // IsIrrChar χ}, charInner χ.1 ψ.1 = if χ = ψ then 1 else 0 :=
    fun χ ψ => by rw [charInner_irr χ.2 ψ.2]; simp [Subtype.ext_iff]
  let L : (G → ℂ) → (G → ℂ) →ₗ[ℂ] ℂ := fun f =>
    { toFun := charInner f
      map_add' := fun g h => by
        simp only [charInner, Pi.add_apply, mul_add, Finset.sum_add_distrib]
      map_smul' := fun c g => by
        simp only [charInner, Pi.smul_apply, smul_eq_mul, Finset.mul_sum, RingHom.id_apply]
        exact Finset.sum_congr rfl fun x _ => by ring }
  have hL : ∀ f g, charInner f g = L f g := fun _ _ => rfl
  have hli : LinearIndependent ℂ (Subtype.val : {χ : G → ℂ // IsIrrChar χ} → G → ℂ) := by
    rw [linearIndependent_iff']
    intro s c hc ψ hψ
    have h2 := congrArg (L ψ.1) hc
    rw [map_sum, map_zero] at h2
    simp only [map_smul] at h2
    simp only [← hL, h1, smul_eq_mul] at h2
    simpa [hψ] using h2
  refine ⟨fun χ ψ => by rw [h1], hli, le_antisymm (Submodule.span_le.2 ?_) ?_⟩
  · rintro _ ⟨d, ρ, -, rfl⟩
    exact character_mem ρ
  · intro f hf
    have : Finite {χ : G → ℂ // IsIrrChar χ} := hli.finite
    have := Fintype.ofFinite {χ : G → ℂ // IsIrrChar χ}
    let p : G → ℂ := ∑ χ : {χ : G → ℂ // IsIrrChar χ}, charInner χ.1 f • χ.1
    have hp : p ∈ Submodule.span ℂ {χ : G → ℂ | IsIrrChar χ} :=
      Submodule.sum_mem _ fun χ _ => Submodule.smul_mem _ _ (Submodule.subset_span χ.2)
    have hpc : p ∈ classFunction G ℂ := Submodule.sum_mem _ fun χ _ =>
      Submodule.smul_mem _ _ (by obtain ⟨_, d, ρ, -, rfl⟩ := χ; exact character_mem ρ)
    have h3 : f - p = 0 := eq_zero_of_orthogonal (Submodule.sub_mem _ hf hpc) fun χ hχ => by
      rw [hL, map_sub, map_sum]
      simp only [map_smul]
      simp only [← hL, smul_eq_mul]
      have h4 := fun ψ => h1 ⟨χ, hχ⟩ ψ
      simp only at h4
      simp [h4]
    rw [sub_eq_zero.1 h3]
    exact hp

/-- **Entry 16.** The number of irreducible characters is the number of conjugacy classes. -/
theorem card_irreducible_characters [Finite G] :
    Nat.card {χ : G → ℂ // IsIrrChar χ} = Nat.card (ConjClasses G) := by
  have := Fintype.ofFinite G
  obtain ⟨-, hli, hsp⟩ := irreducible_characters_orthonormal_basis (G := G)
  have : Finite {χ : G → ℂ // IsIrrChar χ} := hli.finite
  have := Fintype.ofFinite {χ : G → ℂ // IsIrrChar χ}
  have h := finrank_span_eq_card hli
  rw [Subtype.range_coe_subtype] at h
  rw [← finrank_classFunction (k := ℂ), ← hsp, Nat.card_eq_fintype_card, ← h]

end Undergrad.Characters
