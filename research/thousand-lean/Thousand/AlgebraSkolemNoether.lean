import Mathlib.Algebra.Central.Defs
import Mathlib.Algebra.Central.Basic
import Mathlib.RingTheory.SimpleModule.Isotypic
import Mathlib.RingTheory.SimpleModule.WedderburnArtin
import Mathlib.RingTheory.SimpleRing.Basic
import Mathlib.LinearAlgebra.TensorProduct.Basis
import Mathlib.RingTheory.TensorProduct.Maps
import Mathlib.RingTheory.TensorProduct.Finite
import Mathlib.LinearAlgebra.FiniteDimensional.Basic
import Mathlib.Tactic

/-! # The Skolem-Noether theorem -/

open TensorProduct Module MulOpposite

namespace Thousand.AlgebraSkolemNoether

section Tensor

variable {k A B : Type*} [Field k] [Ring A] [Algebra k A] [Ring B] [Algebra k B]
  {ι : Type*} [DecidableEq ι] (e : Basis ι k A)

/-- The coefficients in `B` of an element of `A ⊗ B` with respect to a basis of `A`. -/
noncomputable def coeffs : A ⊗[k] B ≃ₗ[k] ι →₀ B := TensorProduct.equivFinsuppOfBasisLeft e

theorem coeffs_tmul (a : A) (b : B) (i : ι) : coeffs e (a ⊗ₜ[k] b) i = e.repr a i • b := by
  simp [coeffs, TensorProduct.equivFinsuppOfBasisLeft_apply_tmul]

theorem coeffs_mul_left (b : B) (x : A ⊗[k] B) (i : ι) :
    coeffs e ((1 ⊗ₜ[k] b) * x) i = b * coeffs e x i := by
  induction x with
  | tmul a c => rw [Algebra.TensorProduct.tmul_mul_tmul, one_mul, coeffs_tmul, coeffs_tmul, mul_smul_comm]
  | add x y hx hy => rw [mul_add, map_add, map_add, Finsupp.add_apply, Finsupp.add_apply, hx, hy, mul_add]

theorem coeffs_mul_right (b : B) (x : A ⊗[k] B) (i : ι) :
    coeffs e (x * (1 ⊗ₜ[k] b)) i = coeffs e x i * b := by
  induction x with
  | tmul a c => rw [Algebra.TensorProduct.tmul_mul_tmul, mul_one, coeffs_tmul, coeffs_tmul, smul_mul_assoc]
  | add x y hx hy => rw [add_mul, map_add, map_add, Finsupp.add_apply, Finsupp.add_apply, hx, hy, add_mul]

/-- The tensor product of a simple algebra and a central simple algebra is simple. -/
theorem isSimpleRing_tensor [IsSimpleRing A] [Algebra.IsCentral k B] [IsSimpleRing B] :
    IsSimpleRing (A ⊗[k] B) := by
  classical
  let e := Basis.ofVectorSpace k A
  have hnt : Nontrivial (A ⊗[k] B) := by
    obtain ⟨i⟩ := e.index_nonempty
    refine ⟨⟨e i ⊗ₜ 1, 0, fun h => one_ne_zero (α := B) ?_⟩⟩
    have := congrArg (fun y => coeffs e y i) h
    simpa [coeffs_tmul] using this
  refine ⟨⟨fun I => ?_⟩⟩
  rw [or_iff_not_imp_left]
  intro hI
  rw [← TwoSidedIdeal.one_mem_iff]
  obtain ⟨x₀, hx₀, hx₀0⟩ : ∃ x ∈ I, x ≠ 0 := by
    by_contra h
    push Not at h
    refine hI (le_antisymm (fun x hx => ?_) bot_le)
    rw [h x hx]; exact zero_mem _
  have hex : ∃ n, ∃ x ∈ I, x ≠ 0 ∧ (coeffs e x).support.card = n := ⟨_, x₀, hx₀, hx₀0, rfl⟩
  obtain ⟨x, hxI, hx0, hxn⟩ := Nat.find_spec hex
  have hmin (y : A ⊗[k] B) (hy : y ∈ I) (hlt : (coeffs e y).support.card < (coeffs e x).support.card) :
      y = 0 := by
    by_contra h
    exact Nat.find_min hex (hxn ▸ hlt) ⟨y, hy, h, rfl⟩
  have hc0 : coeffs e x ≠ 0 := by rwa [Ne, LinearEquiv.map_eq_zero_iff]
  obtain ⟨i₀, hi₀⟩ := Finsupp.support_nonempty_iff.2 hc0
  -- the coefficients at `i₀` of the elements of `I` supported in the support of `x`
  let J : TwoSidedIdeal B := TwoSidedIdeal.mk'
    {b | ∃ y ∈ I, (∀ i, coeffs e x i = 0 → coeffs e y i = 0) ∧ coeffs e y i₀ = b}
    ⟨0, zero_mem _, by simp, by simp⟩
    (by
      rintro _ _ ⟨y, hy, h1, rfl⟩ ⟨z, hz, h2, rfl⟩
      exact ⟨y + z, add_mem hy hz, fun i hi => by simp [h1 i hi, h2 i hi], by simp⟩)
    (by
      rintro _ ⟨y, hy, h1, rfl⟩
      exact ⟨-y, neg_mem hy, fun i hi => by simp [h1 i hi], by simp⟩)
    (by
      rintro b _ ⟨y, hy, h1, rfl⟩
      exact ⟨(1 ⊗ₜ b) * y, I.mul_mem_left _ _ hy, fun i hi => by rw [coeffs_mul_left, h1 i hi, mul_zero],
        coeffs_mul_left e _ _ _⟩)
    (by
      rintro _ b ⟨y, hy, h1, rfl⟩
      exact ⟨y * (1 ⊗ₜ b), I.mul_mem_right _ _ hy,
        fun i hi => by rw [coeffs_mul_right, h1 i hi, zero_mul], coeffs_mul_right e _ _ _⟩)
  have hJ : (1 : B) ∈ J := IsSimpleRing.one_mem_of_ne_zero_mem J (x := coeffs e x i₀)
    (Finsupp.mem_support_iff.1 hi₀) ((TwoSidedIdeal.mem_mk' _ _ _ _ _ _ _).2 ⟨x, hxI, fun _ h => h, rfl⟩)
  obtain ⟨y, hyI, hys, hy1⟩ := (TwoSidedIdeal.mem_mk' _ _ _ _ _ _ _).1 hJ
  -- the coefficients of `y` are central
  have hcen (i) (b : B) : b * coeffs e y i = coeffs e y i * b := by
    have h1 : (1 ⊗ₜ b) * y - y * (1 ⊗ₜ b) = 0 := by
      refine hmin _ (sub_mem (I.mul_mem_left _ _ hyI) (I.mul_mem_right _ _ hyI)) ?_
      have hco (i) : coeffs e ((1 ⊗ₜ b) * y - y * (1 ⊗ₜ b)) i =
          b * coeffs e y i - coeffs e y i * b := by
        rw [map_sub, Finsupp.sub_apply, coeffs_mul_left, coeffs_mul_right]
      refine Finset.card_lt_card ((Finset.ssubset_iff_of_subset fun i hi => ?_).2 ⟨i₀, hi₀, ?_⟩)
      · rw [Finsupp.mem_support_iff, hco] at hi
        rw [Finsupp.mem_support_iff]
        intro h
        exact hi (by rw [hys i h, mul_zero, zero_mul, sub_zero])
      · rw [Finsupp.mem_support_iff, hco, hy1]; simp
    have h2 := congrArg (fun z => coeffs e z i) h1
    simp only [map_sub, map_zero, Finsupp.sub_apply, coeffs_mul_left, coeffs_mul_right,
      Finsupp.zero_apply] at h2
    exact sub_eq_zero.1 h2
  have hk (i) : ∃ c : k, algebraMap k B c = coeffs e y i := by
    have h1 : coeffs e y i ∈ Subalgebra.center k B :=
      Subalgebra.mem_center_iff.2 fun b => hcen i b
    exact Algebra.mem_bot.1 (Algebra.IsCentral.out h1)
  choose c hc using hk
  have hc0' (i) (hi : coeffs e y i = 0) : c i = 0 := by
    have := hc i
    rw [hi] at this
    exact (map_eq_zero _).1 this
  let cf : _ →₀ k := Finsupp.onFinset (coeffs e y).support c fun i hi =>
    Finsupp.mem_support_iff.2 fun h => hi (hc0' i h)
  set a : A := e.repr.symm cf with ha
  have hya : y = a ⊗ₜ 1 := by
    apply (coeffs e).injective
    ext i
    rw [coeffs_tmul, ha, LinearEquiv.apply_symm_apply, ← hc, Algebra.algebraMap_eq_smul_one]
    rfl
  have ha0 : a ≠ 0 := by
    intro h
    rw [hya, h, zero_tmul, map_zero] at hy1
    exact zero_ne_one (α := B) hy1
  let L : TwoSidedIdeal A := I.comap (Algebra.TensorProduct.includeLeftRingHom : A →+* A ⊗[k] B)
  have hL : (1 : A) ∈ L := IsSimpleRing.one_mem_of_ne_zero_mem L ha0
    (TwoSidedIdeal.mem_comap _ |>.2 (by rw [hya] at hyI; exact hyI))
  have := (TwoSidedIdeal.mem_comap _).1 hL
  rwa [map_one] at this

end Tensor

section Modules

/-- Over a simple algebra of finite dimension over a field, two modules of the same finite dimension are
isomorphic. -/
theorem linearEquiv_of_finrank_eq {k R M N : Type*} [Field k] [Ring R] [Algebra k R]
    [FiniteDimensional k R] [IsSimpleRing R] [AddCommGroup M] [Module k M] [Module R M]
    [IsScalarTower k R M] [FiniteDimensional k M] [AddCommGroup N] [Module k N] [Module R N]
    [IsScalarTower k R N] [FiniteDimensional k N] (h : finrank k M = finrank k N) :
    Nonempty (M ≃ₗ[R] N) := by
  have hart : IsArtinianRing R := IsArtinianRing.of_finite k R
  obtain ⟨hss, hiso, -⟩ := isSimpleRing_isArtinianRing_iff.1 ⟨‹IsSimpleRing R›, hart⟩
  obtain ⟨S, hS⟩ := IsAtomic.exists_atom (Ideal R)
  have hS' : IsSimpleModule R S := isSimpleModule_iff_isAtom.2 hS
  have : Module.Finite R M := Module.Finite.of_restrictScalars_finite k R M
  have : Module.Finite R N := Module.Finite.of_restrictScalars_finite k R N
  obtain ⟨m, ⟨e⟩⟩ := (hiso.isIsotypicOfType M S).linearEquiv_fun
  obtain ⟨n, ⟨f⟩⟩ := (hiso.isIsotypicOfType N S).linearEquiv_fun
  have hSf : FiniteDimensional k S :=
    FiniteDimensional.of_injective (S.subtype.restrictScalars k) S.subtype_injective
  have hSn : Nontrivial S := IsSimpleModule.nontrivial R S
  have hpos : 0 < finrank k S := finrank_pos
  have h1 : finrank k M = m * finrank k S := by
    rw [(e.restrictScalars k).finrank_eq, finrank_pi_fintype]; simp
  have h2 : finrank k N = n * finrank k S := by
    rw [(f.restrictScalars k).finrank_eq, finrank_pi_fintype]; simp
  obtain rfl : m = n := Nat.eq_of_mul_eq_mul_right hpos (by rw [← h1, ← h2, h])
  exact ⟨e.trans f.symm⟩

/-- A `k`-vector space on which the algebra `R` acts through `ρ`. -/
def Act {k R V : Type*} [Field k] [Ring R] [Algebra k R] [AddCommGroup V] [Module k V]
    (_ : R →ₐ[k] Module.End k V) : Type _ := V

section Act

variable {k R V : Type*} [Field k] [Ring R] [Algebra k R] [AddCommGroup V] [Module k V]
  (ρ : R →ₐ[k] Module.End k V)

instance : AddCommGroup (Act ρ) := inferInstanceAs (AddCommGroup V)
instance : Module k (Act ρ) := inferInstanceAs (Module k V)
instance [FiniteDimensional k V] : FiniteDimensional k (Act ρ) :=
  inferInstanceAs (FiniteDimensional k V)
instance : Module R (Act ρ) := Module.compHom V ρ.toRingHom
theorem act_smul (r : R) (x : Act ρ) : r • x = ρ r x := rfl
instance : IsScalarTower k R (Act ρ) := ⟨fun c r x => by
  rw [act_smul, act_smul, map_smul]; rfl⟩

/-- Two representations of a finite-dimensional simple algebra on the same finite-dimensional space are
isomorphic. -/
theorem exists_intertwiner [FiniteDimensional k R] [IsSimpleRing R] [FiniteDimensional k V]
    (σ : R →ₐ[k] Module.End k V) :
    ∃ φ : V ≃ V, ∀ r x, φ (ρ r x) = σ r (φ x) := by
  have h : finrank k (Act ρ) = finrank k (Act σ) := rfl
  have h1 : IsScalarTower k R (Act ρ) := inferInstance
  have h2 : IsScalarTower k R (Act σ) := inferInstance
  obtain ⟨φ⟩ := linearEquiv_of_finrank_eq (R := R) h
  exact ⟨φ.toEquiv, fun r x => φ.map_smul r x⟩

end Act

end Modules

section Main

variable {k A B : Type*} [Field k] [Ring A] [Algebra k A] [Ring B] [Algebra k B]

variable (f : A →ₐ[k] B)

/-- The action of `Aᵐᵒᵖ ⊗ B` on `B`. -/
noncomputable def action : Aᵐᵒᵖ ⊗[k] B →ₐ[k] Module.End k B :=
  Algebra.TensorProduct.lift ((Algebra.lsmul k k B : Bᵐᵒᵖ →ₐ[k] _).comp (AlgHom.op f))
    (Algebra.lmul k B) fun a b => by
      ext x
      change b * x * f a.unop = b * (x * f a.unop)
      rw [mul_assoc]

theorem action_tmul (a : A) (b x : B) : action f (op a ⊗ₜ b) x = b * x * f a := rfl

/-- Q3001796, **Skolem-Noether theorem**: let `B` be a finite-dimensional central simple algebra over a
field `k` and `A` a simple `k`-algebra. Then any two `k`-algebra homomorphisms `f, g : A → B` are
conjugate: there is a unit `b` of `B` with `g a = b * f a * b⁻¹` for all `a`. -/
theorem skolem_noether [IsSimpleRing A] [Algebra.IsCentral k B] [IsSimpleRing B]
    [FiniteDimensional k B] (f g : A →ₐ[k] B) :
    ∃ b : Bˣ, ∀ a, g a = b * f a * (b⁻¹ : Bˣ) := by
  have hA : FiniteDimensional k A :=
    FiniteDimensional.of_injective f.toLinearMap f.toRingHom.injective
  have hsim : IsSimpleRing (Aᵐᵒᵖ ⊗[k] B) := by
    classical exact isSimpleRing_tensor
  have hAo : FiniteDimensional k Aᵐᵒᵖ := Module.Finite.equiv (opLinearEquiv k : A ≃ₗ[k] Aᵐᵒᵖ)
  have hfd : FiniteDimensional k (Aᵐᵒᵖ ⊗[k] B) := inferInstance
  obtain ⟨ψ, hψ⟩ := exists_intertwiner (action f) (action g)
  have hφ (a : A) (b x : B) : ψ (b * x * f a) = b * ψ x * g a := hψ (op a ⊗ₜ b) x
  have hl (b x : B) : ψ (b * x) = b * ψ x := by simpa using hφ 1 b x
  have hr (a : A) (x : B) : ψ (x * f a) = ψ x * g a := by simpa using hφ a 1 x
  have hcb : ψ.symm 1 * ψ 1 = 1 := by
    rw [← hl, mul_one]; exact ψ.apply_symm_apply _
  have hbc : ψ 1 * ψ.symm 1 = 1 := by
    have h1 : ψ (ψ 1 * ψ.symm 1) = ψ 1 := by
      rw [← mul_one (ψ 1 * ψ.symm 1), hl, mul_assoc, hcb, mul_one]
    exact ψ.injective h1
  refine ⟨⟨ψ.symm 1, ψ 1, hcb, hbc⟩, fun a => ?_⟩
  have h1 : f a * ψ 1 = ψ 1 * g a := by
    rw [← hl, mul_one, ← hr, one_mul]
  change g a = ψ.symm 1 * f a * ψ 1
  rw [mul_assoc, h1, ← mul_assoc, hcb, one_mul]

/-- Q3001796, **Skolem-Noether theorem**, special case: every automorphism of a finite-dimensional central
simple algebra is inner. -/
theorem automorphism_inner [Algebra.IsCentral k B] [IsSimpleRing B] [FiniteDimensional k B]
    (σ : B ≃ₐ[k] B) : ∃ b : Bˣ, ∀ x, σ x = b * x * (b⁻¹ : Bˣ) := by
  simpa using skolem_noether (AlgHom.id k B) σ.toAlgHom

end Main

end Thousand.AlgebraSkolemNoether
