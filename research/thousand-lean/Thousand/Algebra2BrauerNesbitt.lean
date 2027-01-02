import Mathlib.RingTheory.SimpleModule.Isotypic
import Mathlib.LinearAlgebra.Charpoly.ToMatrix
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Trace
import Mathlib.RepresentationTheory.Semisimple
import Mathlib.RepresentationTheory.Intertwining
import Mathlib.RepresentationTheory.Character
import Mathlib.RepresentationTheory.AlgebraRepresentation.Basic
import Mathlib.LinearAlgebra.Charpoly.BaseChange
import Mathlib.FieldTheory.IsAlgClosed.AlgebraicClosure
import Mathlib.Tactic

/-! # The Brauer–Nesbitt theorem -/

open Module Polynomial

universe u

namespace Thousand.Algebra2BrauerNesbitt

section semisimple

variable {A : Type*} [Ring A]

theorem isSemisimpleModule_prod (V W : Type*) [AddCommGroup V] [Module A V] [AddCommGroup W] [Module A W]
    [IsSemisimpleModule A V] [IsSemisimpleModule A W] : IsSemisimpleModule A (V × W) := by
  have h1 : IsSemisimpleModule A (LinearMap.range (LinearMap.inl A V W)) :=
    .of_surjective _ (LinearMap.surjective_rangeRestrict _)
  have h2 : IsSemisimpleModule A (LinearMap.range (LinearMap.inr A V W)) :=
    .of_surjective _ (LinearMap.surjective_rangeRestrict _)
  have h3 := IsSemisimpleModule.sup h1 h2
  rw [LinearMap.sup_range_inl_inr] at h3
  exact IsSemisimpleModule.congr (Submodule.topEquiv).symm

/-- The projection onto an isotypic component commutes with all endomorphisms. -/
theorem projection_comm {M : Type*} [AddCommGroup M] [Module A M] [IsSemisimpleModule A M] (S : Type*)
    [AddCommGroup S] [Module A S] [IsSimpleModule A S] {D : Submodule A M}
    (h : IsCompl (isotypicComponent A M S) D) (g : Module.End A M) (x : M) :
    (isotypicComponent A M S).projection D h (g x) = g ((isotypicComponent A M S).projection D h x) := by
  have hD : ∀ y ∈ D, g y ∈ D := by
    let f : D →ₗ[A] isotypicComponent A M S := (Submodule.projectionOnto _ D h) ∘ₗ g ∘ₗ D.subtype
    suffices hf : f = 0 by
      intro y hy
      have := LinearMap.congr_fun hf ⟨y, hy⟩
      exact (Submodule.projectionOnto_apply_eq_zero_iff h).1 this
    by_contra hf
    -- a simple submodule of the range of `f` is isomorphic to `S` and to a submodule of `D`
    obtain h0 | ⟨T, hT, hTs⟩ := IsSemisimpleModule.eq_bot_or_exists_simple_le (LinearMap.range f)
    · exact hf (LinearMap.range_eq_bot.1 h0)
    obtain ⟨e⟩ := IsIsotypicOfType.isotypicComponent A M S T
    let f' : T.comap f →ₗ[A] T := f.restrict fun _ hx => hx
    have hf' : f' ≠ 0 := by
      intro h0
      obtain ⟨t, ht⟩ := (Submodule.nontrivial_iff_ne_bot.1 (IsSimpleModule.nontrivial A T)
        |> Submodule.exists_mem_ne_zero_of_ne_bot)
      obtain ⟨d, hd⟩ := hT ht.1
      have := congrArg Subtype.val (LinearMap.congr_fun h0 ⟨d, by rw [Submodule.mem_comap, hd]; exact ht.1⟩)
      exact ht.2 (hd ▸ this)
    obtain ⟨U, ⟨eU⟩⟩ := LinearMap.linearEquiv_of_ne_zero hf'
    let i : U →ₗ[A] M := D.subtype ∘ₗ (T.comap f).subtype ∘ₗ U.subtype
    have hi : Function.Injective i :=
      D.subtype_injective.comp ((T.comap f).subtype_injective.comp U.subtype_injective)
    have h1 : LinearMap.range i ≤ isotypicComponent A M S :=
      le_sSup ⟨(LinearEquiv.ofInjective i hi).symm.trans (eU.symm.trans e)⟩
    have h2 : LinearMap.range i ≤ D := by rintro _ ⟨u, rfl⟩; exact u.1.1.2
    have h3 : LinearMap.range i = ⊥ := le_bot_iff.1 (h.disjoint h1 h2)
    have h4 : i = 0 := LinearMap.range_eq_bot.1 h3
    have : Nontrivial U := eU.symm.toEquiv.nontrivial_congr.2 (IsSimpleModule.nontrivial A T) 
    obtain ⟨u, hu⟩ := exists_ne (0 : U)
    exact hu (hi (by rw [h4]; rfl))
  have hx := Submodule.projection_add_projection_eq_self h x
  have h1 : g ((isotypicComponent A M S).projection D h x) ∈ isotypicComponent A M S :=
    LinearMap.le_comap_isotypicComponent S g (Submodule.projection_apply_mem h x)
  have h2 : g (D.projection _ h.symm x) ∈ D := hD _ (Submodule.projection_apply_mem h.symm x)
  conv_lhs => rw [← hx]
  rw [map_add, map_add, Submodule.projection_apply_of_mem_left h h1,
    (Submodule.projection_apply_eq_zero_iff h).2 h2, add_zero]

/-- In a semisimple module of finite length over a subfield of the center, some ring element acts as the
projection onto the isotypic component of `S`. -/
theorem exists_projection (k : Type*) [Field k] [Algebra k A] {M : Type*} [AddCommGroup M] [Module A M]
    [Module k M] [IsScalarTower k A M] [Module.Finite k M] [IsSemisimpleModule A M] (S : Type*)
    [AddCommGroup S] [Module A S] [IsSimpleModule A S] :
    ∃ a : A, (∀ x : M, a • x ∈ isotypicComponent A M S) ∧ ∀ x ∈ isotypicComponent A M S, a • x = x := by
  obtain ⟨D, h⟩ := exists_isCompl (isotypicComponent A M S)
  let f : Module.End (Module.End A M) M :=
    { toFun := (isotypicComponent A M S).projection D h
      map_add' := map_add _
      map_smul' := fun g x => projection_comm S h g x }
  obtain ⟨s, hs⟩ := Module.Finite.fg_top (R := k) (M := M)
  obtain ⟨a, ha⟩ := jacobson_density f s
  have key : Algebra.lsmul k k M a = ((isotypicComponent A M S).projection D h).restrictScalars k :=
    LinearMap.ext_on hs fun x hx => by exact (ha x hx).symm
  have key' (x : M) : a • x = (isotypicComponent A M S).projection D h x := LinearMap.congr_fun key x
  exact ⟨a, fun x => by rw [key']; exact Submodule.projection_apply_mem h x,
    fun x hx => by rw [key']; exact Submodule.projection_apply_of_mem_left h hx⟩

/-- If no submodule of `W` is isomorphic to the simple submodule `S` of `V`, then some ring element acts on
`V` as a nonzero idempotent and on `W` as zero. -/
theorem exists_separating (k : Type*) [Field k] [Algebra k A] {V W : Type*} [AddCommGroup V] [Module A V]
    [Module k V] [IsScalarTower k A V] [Module.Finite k V] [IsSemisimpleModule A V]
    [AddCommGroup W] [Module A W] [Module k W] [IsScalarTower k A W] [Module.Finite k W]
    [IsSemisimpleModule A W] (S : Submodule A V) [IsSimpleModule A S]
    (hS : ∀ T : Submodule A W, IsEmpty (T ≃ₗ[A] S)) :
    ∃ a : A, (∀ x : V, a • a • x = a • x) ∧ (∃ x : V, a • x ≠ 0) ∧ ∀ y : W, a • y = 0 := by
  have := isSemisimpleModule_prod (A := A) V W
  obtain ⟨a, h1, h2⟩ := exists_projection (A := A) k (M := V × W) S
  refine ⟨a, fun x => ?_, ?_, fun y => ?_⟩
  · exact congrArg Prod.fst (h2 _ (h1 (x, 0)))
  · have := IsSimpleModule.nontrivial A S
    obtain ⟨x, hx⟩ := exists_ne (0 : S)
    refine ⟨x, ?_⟩
    have h3 : LinearMap.inl A V W x ∈ isotypicComponent A (V × W) S :=
      LinearMap.le_comap_isotypicComponent S (LinearMap.inl A V W) (S.le_isotypicComponent x.2)
    have h4 : a • (x : V) = x := congrArg Prod.fst (h2 _ h3)
    rw [h4]
    simpa using hx
  · have h3 := LinearMap.le_comap_isotypicComponent S (LinearMap.snd A V W) (h1 (0, y))
    have h4 : isotypicComponent A W S = ⊥ :=
      sSup_eq_bot.2 fun T ⟨e⟩ => ((hS T).false e).elim
    rw [h4] at h3
    simpa using h3

end semisimple

section algebra

variable {k : Type*} [Field k] {A : Type*} [Ring A] [Algebra k A]

/-- The characteristic polynomial of the action of `a`. -/
noncomputable def cp (k : Type*) [Field k] {A : Type*} [Ring A] [Algebra k A] (V : Type*) [AddCommGroup V]
    [Module k V] [Module A V] [IsScalarTower k A V] [Module.Finite k V] (a : A) : k[X] :=
  (Algebra.lsmul k k V a).charpoly

theorem cp_monic (V : Type*) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] (a : A) : (cp k V a).Monic := LinearMap.charpoly_monic _

theorem cp_congr {V W : Type*} [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] [AddCommGroup W] [Module k W] [Module A W] [IsScalarTower k A W]
    [Module.Finite k W] (e : V ≃ₗ[A] W) (a : A) : cp k V a = cp k W a := by
  rw [cp, cp, ← LinearEquiv.charpoly_conj (e.restrictScalars k)]
  congr 1
  ext x
  change e (a • e.symm x) = a • x
  rw [map_smul, LinearEquiv.apply_symm_apply]

theorem cp_prod (V W : Type*) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] [AddCommGroup W] [Module k W] [Module A W] [IsScalarTower k A W]
    [Module.Finite k W] (a : A) : cp k (V × W) a = cp k V a * cp k W a := by
  rw [cp, cp, cp, ← LinearMap.charpoly_prodMap]; rfl

/-- The common part of the two versions below. `τ` is either the identity or the trace, as a function of the
characteristic polynomial. -/
theorem iso_of_invariant {G : Type*} (τ : k[X] → G) (N : ℕ)
    (hcancel : ∀ p q r : k[X], p.Monic → q.Monic → r.Monic → τ (p * q) = τ (p * r) → τ q = τ r)
    (hidem : ∀ d m, 0 < d → d + m ≤ N → ∀ n, τ ((X - 1) ^ d * X ^ m) ≠ τ (X ^ n)) (n : ℕ) :
    ∀ (V W : Type u) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
      [Module.Finite k V] [IsSemisimpleModule A V] [AddCommGroup W] [Module k W] [Module A W]
      [IsScalarTower k A W] [Module.Finite k W] [IsSemisimpleModule A W],
      finrank k V ≤ n → finrank k V ≤ N → finrank k W ≤ N → (∀ a : A, τ (cp k V a) = τ (cp k W a)) →
      Nonempty (V ≃ₗ[A] W) := by
  -- a simple submodule of one of the modules also occurs in the other one
  have occurs : ∀ (V W : Type u) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
      [Module.Finite k V] [IsSemisimpleModule A V] [AddCommGroup W] [Module k W] [Module A W]
      [IsScalarTower k A W] [Module.Finite k W] [IsSemisimpleModule A W],
      finrank k V ≤ N → (∀ a : A, τ (cp k V a) = τ (cp k W a)) →
      ∀ S : Submodule A V, IsSimpleModule A S → ∃ T : Submodule A W, Nonempty (T ≃ₗ[A] S) := by
    intro V W _ _ _ _ _ _ _ _ _ _ _ _ hN h S hS
    by_contra! hno
    obtain ⟨a, h1, ⟨x, hx⟩, h3⟩ := exists_separating k S hno
    have hW : cp k W a = X ^ finrank k W := by
      have : Algebra.lsmul k k W a = 0 := LinearMap.ext h3
      rw [cp, this, LinearMap.charpoly_zero]
    set f := Algebra.lsmul k k V a with hf
    have hid : IsIdempotentElem f := LinearMap.ext h1
    have hV : cp k V a = (X - 1) ^ finrank k (LinearMap.range f) * X ^ finrank k (LinearMap.ker f) := by
      have hc := LinearMap.IsIdempotentElem.isCompl hid
      have hp : LinearMap.range f ∈ Module.End.invtSubmodule f := by rintro _ ⟨y, rfl⟩; exact ⟨f y, rfl⟩
      have hq : LinearMap.ker f ∈ Module.End.invtSubmodule f := by
        intro y hy
        change f (f y) = 0
        rw [LinearMap.mem_ker.1 hy, map_zero]
      have e1 : LinearMap.restrict (p := LinearMap.range f) (q := LinearMap.range f) f hp = 1 := by
        ext ⟨_, y, rfl⟩
        exact h1 y
      have e2 : LinearMap.restrict (p := LinearMap.ker f) (q := LinearMap.ker f) f hq = 0 := by
        ext ⟨y, hy⟩
        exact hy
      rw [cp, ← hf, LinearMap.charpoly_eq_charpoly_restrict_mul_of_isCompl hc hp hq, e1, e2,
        LinearMap.charpoly_one, LinearMap.charpoly_zero]
    have hpos : 0 < finrank k (LinearMap.range f) := by
      have : Nontrivial (LinearMap.range f) := ⟨⟨⟨f x, x, rfl⟩, 0, fun h => hx (congrArg Subtype.val h)⟩⟩
      exact Module.finrank_pos
    have h4 := h a
    rw [hV, hW] at h4
    exact hidem _ _ hpos ((LinearMap.finrank_range_add_finrank_ker f).trans_le hN) _ h4
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro V W _ _ _ _ _ _ _ _ _ _ _ _ hn hVN hWN h
  have sym := fun a => (h a).symm
  rcases subsingleton_or_nontrivial V with hV | hV
  · have hW : Subsingleton W := by
      by_contra hW
      rw [not_subsingleton_iff_nontrivial] at hW
      obtain ⟨T, hT⟩ := IsSemisimpleModule.exists_simple_submodule A W
      obtain ⟨S, ⟨e⟩⟩ := occurs W V hWN sym T hT
      have := IsSimpleModule.nontrivial A T
      have : Subsingleton T := e.symm.toEquiv.subsingleton
      exact not_subsingleton T this
    exact ⟨⟨0, 0, fun _ => Subsingleton.elim _ _, fun _ => Subsingleton.elim _ _⟩⟩
  · obtain ⟨S, hS⟩ := IsSemisimpleModule.exists_simple_submodule A V
    obtain ⟨T, ⟨e⟩⟩ := occurs V W hVN h S hS
    obtain ⟨V', hV'⟩ := exists_isCompl S
    obtain ⟨W', hW'⟩ := exists_isCompl T
    have fV (U : Submodule A V) : Module.Finite k U :=
      Module.Finite.of_injective (U.subtype.restrictScalars k) U.subtype_injective
    have fW (U : Submodule A W) : Module.Finite k U :=
      Module.Finite.of_injective (U.subtype.restrictScalars k) U.subtype_injective
    have eV := Submodule.prodEquivOfIsCompl S V' hV'
    have eW := Submodule.prodEquivOfIsCompl T W' hW'
    have dV := (eV.restrictScalars k).finrank_eq
    have dW := (eW.restrictScalars k).finrank_eq
    rw [Module.finrank_prod] at dV dW
    have := IsSimpleModule.nontrivial A S
    have hpos : 0 < finrank k S := Module.finrank_pos
    obtain ⟨e'⟩ := ih (finrank k V') (by omega) V' W' le_rfl (by omega) (by omega) fun a => by
      refine hcancel (cp k S a) _ _ (cp_monic _ _) (cp_monic _ _) (cp_monic _ _) ?_
      rw [← cp_prod, cp_congr eV, h a, ← cp_congr eW, cp_prod, cp_congr e]
    exact ⟨eV.symm.trans ((e.symm.prodCongr e').trans eW)⟩

/-- Q4958227, **Brauer–Nesbitt theorem** in terms of characteristic polynomials: let `A` be an algebra over
a field `k` of any characteristic, and let `V` and `W` be semisimple `A`-modules of finite dimension over
`k`. If every `a : A` has the same characteristic polynomial on `V` and on `W`, then `V ≅ W`. -/
theorem brauer_nesbitt_charpoly (V W : Type u) [AddCommGroup V] [Module k V] [Module A V]
    [IsScalarTower k A V] [Module.Finite k V] [IsSemisimpleModule A V] [AddCommGroup W] [Module k W]
    [Module A W] [IsScalarTower k A W] [Module.Finite k W] [IsSemisimpleModule A W]
    (h : ∀ a : A, (Algebra.lsmul k k V a).charpoly = (Algebra.lsmul k k W a).charpoly) :
    Nonempty (V ≃ₗ[A] W) := by
  refine iso_of_invariant (k := k) id (max (finrank k V) (finrank k W)) ?_ ?_ _ V W le_rfl
    (le_max_left _ _) (le_max_right _ _) h
  · intro p q r hp _ _ h
    exact mul_left_cancel₀ hp.ne_zero h
  · intro d m hd _ n h
    have := congrArg (eval 1) h
    simp [hd.ne'] at this

theorem trace_eq (V : Type*) [AddCommGroup V] [Module k V] [Module.Finite k V] (f : V →ₗ[k] V) :
    LinearMap.trace k V f = -f.charpoly.nextCoeff := by
  classical
  let b := Module.finBasis k V
  rw [← LinearMap.charpoly_toMatrix f b, ← Matrix.trace_eq_neg_charpoly_nextCoeff,
    LinearMap.trace_eq_matrix_trace k b]

/-- Q4958227, **Brauer–Nesbitt theorem** in terms of traces: let `A` be an algebra over a field `k`, and let
`V` and `W` be semisimple `A`-modules of finite dimension over `k`. Suppose that the characteristic of `k`
is zero or larger than both dimensions. If `Tr_V a = Tr_W a` for all `a : A`, then `V ≅ W`. -/
theorem brauer_nesbitt (V W : Type u) [AddCommGroup V] [Module k V] [Module A V]
    [IsScalarTower k A V] [Module.Finite k V] [IsSemisimpleModule A V] [AddCommGroup W] [Module k W]
    [Module A W] [IsScalarTower k A W] [Module.Finite k W] [IsSemisimpleModule A W]
    (hchar : ringChar k = 0 ∨ finrank k V < ringChar k ∧ finrank k W < ringChar k)
    (h : ∀ a : A, LinearMap.trace k V (Algebra.lsmul k k V a) =
      LinearMap.trace k W (Algebra.lsmul k k W a)) :
    Nonempty (V ≃ₗ[A] W) := by
  refine iso_of_invariant (k := k) Polynomial.nextCoeff (max (finrank k V) (finrank k W)) ?_ ?_ _ V W
    le_rfl (le_max_left _ _) (le_max_right _ _) fun a => ?_
  · intro p q r hp hq hr h
    rw [hp.nextCoeff_mul hq, hp.nextCoeff_mul hr] at h
    exact add_left_cancel h
  · intro d m hd hN n h
    have h1 : (X - 1 : k[X]).Monic := monic_X_sub_C (1 : k)
    have h2 : (X - 1 : k[X]).nextCoeff = -1 := nextCoeff_X_sub_C (1 : k)
    have h3 : (X : k[X]).nextCoeff = 0 := by simpa using nextCoeff_X_sub_C (0 : k)
    rw [(h1.pow d).nextCoeff_mul (monic_X.pow m), h1.nextCoeff_pow, monic_X.nextCoeff_pow,
      monic_X.nextCoeff_pow, h2, h3] at h
    have h4 : (d : k) = 0 := by simpa using h
    have h5 := (ringChar.spec k d).1 h4
    rcases hchar with h0 | h0
    · rw [h0] at h5; exact hd.ne' (Nat.eq_zero_of_zero_dvd h5)
    · have := Nat.le_of_dvd hd h5; omega
  · have := h a
    rw [trace_eq, trace_eq] at this
    exact neg_injective this

end algebra

/-- Q4958227, **Brauer–Nesbitt theorem** for groups: let `ρ` and `σ` be semisimple finite-dimensional
representations of a group `G` over a field whose characteristic is zero or larger than both dimensions. If
`ρ` and `σ` have the same character, then they are equivalent. -/
theorem brauer_nesbitt_group {k G : Type*} [Field k] [Group G] {V W : Type u} [AddCommGroup V] [Module k V]
    [Module.Finite k V] [AddCommGroup W] [Module k W] [Module.Finite k W] (ρ : Representation k G V)
    (σ : Representation k G W) [ρ.IsSemisimpleRepresentation] [σ.IsSemisimpleRepresentation]
    (hchar : ringChar k = 0 ∨ finrank k V < ringChar k ∧ finrank k W < ringChar k)
    (h : ∀ g, LinearMap.trace k V (ρ g) = LinearMap.trace k W (σ g)) :
    ∃ e : V ≃ₗ[k] W, ∀ g v, e (ρ g v) = σ g (e v) := by
  letI mV : Module (MonoidAlgebra k G) V := inferInstanceAs (Module (MonoidAlgebra k G) ρ.asModule)
  letI mW : Module (MonoidAlgebra k G) W := inferInstanceAs (Module (MonoidAlgebra k G) σ.asModule)
  have h1 : IsSemisimpleModule (MonoidAlgebra k G) V :=
    (Representation.isSemisimpleRepresentation_iff_isSemisimpleModule_asModule ρ).1 inferInstance
  have h2 : IsSemisimpleModule (MonoidAlgebra k G) W :=
    (Representation.isSemisimpleRepresentation_iff_isSemisimpleModule_asModule σ).1 inferInstance
  have t1 : IsScalarTower k (MonoidAlgebra k G) V := ⟨fun c a x => by
    change ρ.asAlgebraHom (c • a) x = c • ρ.asAlgebraHom a x
    rw [map_smul]; rfl⟩
  have t2 : IsScalarTower k (MonoidAlgebra k G) W := ⟨fun c a x => by
    change σ.asAlgebraHom (c • a) x = c • σ.asAlgebraHom a x
    rw [map_smul]; rfl⟩
  obtain ⟨e⟩ := brauer_nesbitt (k := k) (A := MonoidAlgebra k G) V W hchar fun a => by
    have key : LinearMap.trace k V ∘ₗ ρ.asAlgebraHom.toLinearMap =
        LinearMap.trace k W ∘ₗ σ.asAlgebraHom.toLinearMap := by
      ext g
      simpa using h g
    exact LinearMap.congr_fun key a
  refine ⟨e.restrictScalars k, fun g v => ?_⟩
  have h3 := e.map_smul (MonoidAlgebra.of k G g) v
  have h4 : ρ.asAlgebraHom (MonoidAlgebra.of k G g) = ρ g := by simp
  have h5 : σ.asAlgebraHom (MonoidAlgebra.of k G g) = σ g := by simp
  change e (ρ.asAlgebraHom (MonoidAlgebra.of k G g) v) = σ.asAlgebraHom (MonoidAlgebra.of k G g) (e v) at h3
  rwa [h4, h5] at h3

/-! ## The version with characteristic polynomials of group elements -/

section powers

variable {k : Type*} [Field k] {A : Type*} [Ring A] [Algebra k A]

theorem cp_pi (V : Type*) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] (a : A) (n : ℕ) : cp k (Fin n → V) a = cp k V a ^ n := by
  induction n with
  | zero =>
    rw [pow_zero]
    refine (cp_monic _ a).natDegree_eq_zero.1 ?_
    rw [cp, LinearMap.charpoly_natDegree, Module.finrank_zero_of_subsingleton]
  | succ n ih =>
    rw [← cp_congr (Fin.consLinearEquiv A fun _ : Fin (n + 1) => V) a, cp_prod, ih, pow_succ']

theorem cp_quotient (V : Type*) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] (U : Submodule A V) [Module.Finite k U] [Module.Finite k (V ⧸ U)] (a : A) :
    cp k V a = cp k U a * cp k (V ⧸ U) a := by
  classical
  let W : Submodule k V := U.restrictScalars k
  let bW := Module.finBasis k W
  let bQ := Module.finBasis k (V ⧸ W)
  let b := Module.Basis.sumQuot bW bQ
  let e : V →ₗ[k] V := Algebra.lsmul k k V a
  have he : W ≤ W.comap e := fun x hx => U.smul_mem a hx
  have h1 : LinearMap.toMatrix b b e = Matrix.fromBlocks (LinearMap.toMatrix bW bW (e.restrict he))
      (Matrix.of fun i l => (b.repr (e (b (Sum.inr l)))) (Sum.inl i)) 0
      (LinearMap.toMatrix bQ bQ (W.mapQ W e he)) := by
    ext u v
    cases u with
    | inl i =>
      cases v with
      | inl j =>
        simp only [b, Module.Basis.sumQuot_inl, Matrix.fromBlocks_apply₁₁, LinearMap.toMatrix_apply]
        apply Module.Basis.sumQuot_repr_inl_of_mem
      | inr l => simp [b, LinearMap.toMatrix_apply, Matrix.fromBlocks_apply₁₂]
    | inr j =>
      cases v with
      | inl l =>
        suffices W.mkQ (e (bW l)) = 0 by simp [LinearMap.toMatrix_apply, b, this]
        rw [← LinearMap.mem_ker, Submodule.ker_mkQ]
        exact he (Submodule.coe_mem (bW l))
      | inr l =>
        simp only [LinearMap.toMatrix_apply, Module.Basis.sumQuot_repr_inr, Matrix.fromBlocks_apply₂₂, b]
        rw [← Module.Basis.sumQuot_inr bW bQ l, W.mapQ_apply]
        simp
  rw [cp, ← LinearMap.charpoly_toMatrix (Algebra.lsmul k k V a) b]
  change (LinearMap.toMatrix b b e).charpoly = _
  rw [h1, Matrix.charpoly_fromBlocks_zero₂₁, LinearMap.charpoly_toMatrix, LinearMap.charpoly_toMatrix]
  rfl

theorem semisimple_of_subsingleton (V : Type*) [AddCommGroup V] [Module A V] [Subsingleton V] :
    IsSemisimpleModule A V :=
  (isSemisimpleModule_iff A V).2 ⟨fun U => ⟨U, by
    rw [Subsingleton.elim U ⊥, isCompl_iff, disjoint_iff, codisjoint_iff]
    exact ⟨by simp, Subsingleton.elim _ _⟩⟩⟩

/-- Every module of finite dimension has the same characteristic polynomials as a semisimple one. -/
theorem exists_semisimple (n : ℕ) : ∀ (V : Type u) [AddCommGroup V] [Module k V] [Module A V]
    [IsScalarTower k A V] [Module.Finite k V], finrank k V ≤ n →
    ∃ (V' : Type u) (_ : AddCommGroup V') (_ : Module k V') (_ : Module A V') (_ : IsScalarTower k A V')
      (_ : Module.Finite k V') (_ : IsSemisimpleModule A V'), ∀ a : A, cp k V a = cp k V' a := by
  induction n with
  | zero =>
    intro V _ _ _ _ _ h
    have : Subsingleton V := Module.finrank_zero_iff.1 (Nat.le_zero.1 h)
    exact ⟨V, _, _, _, ‹_›, ‹_›, semisimple_of_subsingleton V, fun _ => rfl⟩
  | succ n ih =>
    intro V _ _ _ _ _ h
    by_cases hs : IsSemisimpleModule A V
    · exact ⟨V, _, _, _, ‹_›, ‹_›, hs, fun _ => rfl⟩
    have hns : ¬ IsSimpleModule A V := fun h => hs inferInstance
    have hnt : Nontrivial V := by
      by_contra h
      rw [not_nontrivial_iff_subsingleton] at h
      exact hs (semisimple_of_subsingleton V)
    obtain ⟨U, h0, h1⟩ : ∃ U : Submodule A V, U ≠ ⊥ ∧ U ≠ ⊤ := by
      by_contra! hU
      exact hns ((isSimpleModule_iff A V).2 { eq_bot_or_eq_top := fun U => or_iff_not_imp_left.2 (hU U) })
    have f1 : Module.Finite k U :=
      Module.Finite.of_injective (U.subtype.restrictScalars k) U.subtype_injective
    have f2 : Module.Finite k (V ⧸ U) :=
      Module.Finite.of_surjective (U.mkQ.restrictScalars k) U.mkQ_surjective
    have d : finrank k (V ⧸ U) + finrank k U = finrank k V :=
      Submodule.finrank_quotient_add_finrank (U.restrictScalars k)
    have : Nontrivial U := (Submodule.nontrivial_iff_ne_bot).2 h0
    have : Nontrivial (V ⧸ U) := Submodule.Quotient.nontrivial_iff.2 h1
    have p1 : 0 < finrank k U := Module.finrank_pos
    have p2 : 0 < finrank k (V ⧸ U) := Module.finrank_pos
    obtain ⟨X, _, _, _, _, _, _, hX⟩ := ih U (by omega)
    obtain ⟨Y, _, _, _, _, _, _, hY⟩ := ih (V ⧸ U) (by omega)
    exact ⟨X × Y, inferInstance, inferInstance, inferInstance, inferInstance, inferInstance,
      isSemisimpleModule_prod X Y, fun a => by rw [cp_quotient V U, hX, hY, cp_prod]⟩

/-- The trace of the action of `a`. -/
noncomputable def tr (k : Type*) [Field k] {A : Type*} [Ring A] [Algebra k A] (V : Type*) [AddCommGroup V]
    [Module k V] [Module A V] [IsScalarTower k A V] (a : A) : k := LinearMap.trace k V (Algebra.lsmul k k V a)

theorem tr_eq (V : Type*) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] (a : A) : tr k V a = -(cp k V a).nextCoeff := trace_eq V _

theorem tr_prod (V W : Type*) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] [AddCommGroup W] [Module k W] [Module A W] [IsScalarTower k A W]
    [Module.Finite k W] (a : A) : tr k (V × W) a = tr k V a + tr k W a := by
  rw [tr_eq, tr_eq, tr_eq, cp_prod, (cp_monic V a).nextCoeff_mul (cp_monic W a), neg_add]

theorem tr_congr {V W : Type*} [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] [AddCommGroup W] [Module k W] [Module A W] [IsScalarTower k A W]
    [Module.Finite k W] (e : V ≃ₗ[A] W) (a : A) : tr k V a = tr k W a := by
  rw [tr_eq, tr_eq, cp_congr e]

theorem tr_pi (V : Type*) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
    [Module.Finite k V] (a : A) (n : ℕ) : tr k (Fin n → V) a = n * tr k V a := by
  rw [tr_eq, tr_eq, cp_pi, (cp_monic V a).nextCoeff_pow, nsmul_eq_mul, mul_neg]

/-- Over an algebraically closed field of characteristic `p`, a semisimple module on which all traces vanish
is a `p`-th power. (For `p = 0` this means that it is zero.) -/
theorem exists_root [IsAlgClosed k] (p : ℕ) [CharP k p] (n : ℕ) : ∀ (V : Type u) [AddCommGroup V] [Module k V]
    [Module A V] [IsScalarTower k A V] [Module.Finite k V] [IsSemisimpleModule A V], finrank k V ≤ n →
    (∀ a : A, tr k V a = 0) →
    ∃ (V' : Type u) (_ : AddCommGroup V') (_ : Module k V') (_ : Module A V') (_ : IsScalarTower k A V')
      (_ : Module.Finite k V') (_ : IsSemisimpleModule A V'), Nonempty (V ≃ₗ[A] (Fin p → V')) := by
  induction n with
  | zero =>
    intro V _ _ _ _ _ _ h _
    have : Subsingleton V := Module.finrank_zero_iff.1 (Nat.le_zero.1 h)
    exact ⟨V, _, _, _, ‹_›, ‹_›, ‹_›, ⟨⟨0, 0, fun _ => Subsingleton.elim _ _, fun _ => Subsingleton.elim _ _⟩⟩⟩
  | succ n ih =>
    intro V _ _ _ _ _ _ hn h
    rcases subsingleton_or_nontrivial V with hV | hV
    · exact ⟨V, _, _, _, ‹_›, ‹_›, ‹_›,
        ⟨⟨0, 0, fun _ => Subsingleton.elim _ _, fun _ => Subsingleton.elim _ _⟩⟩⟩
    obtain ⟨S, hS⟩ := IsSemisimpleModule.exists_simple_submodule A V
    have fV (U : Submodule A V) : Module.Finite k U :=
      Module.Finite.of_injective (U.subtype.restrictScalars k) U.subtype_injective
    obtain ⟨c, hc1, hc2⟩ := exists_projection (A := A) k (M := V) S
    set C := isotypicComponent A V S with hC
    obtain ⟨D, hD⟩ := exists_isCompl C
    have eV := Submodule.prodEquivOfIsCompl C D hD
    have hcD (x : D) : c • x = 0 := by
      refine Subtype.ext ?_
      exact Submodule.disjoint_def.1 hD.disjoint _ (hc1 x) (D.smul_mem c x.2)
    have hsum (a : A) : tr k C a + tr k D a = 0 := by rw [← tr_prod, tr_congr eV, h]
    have hCa (a : A) : tr k C a = 0 := by
      have h1 := hsum (a * c)
      have h2 : tr k C (a * c) = tr k C a := by
        refine congrArg (LinearMap.trace k C) (LinearMap.ext fun x => ?_)
        change (a * c) • x = a • x
        rw [mul_smul, show c • x = x from Subtype.ext (hc2 x x.2)]
      have h3 : tr k D (a * c) = 0 := by
        refine (congrArg (LinearMap.trace k D) (LinearMap.ext fun x => ?_)).trans (map_zero _)
        change (a * c) • x = 0
        rw [mul_smul, hcD, smul_zero]
      rwa [h2, h3, add_zero] at h1
    have hDa (a : A) : tr k D a = 0 := by have := hsum a; rwa [hCa, zero_add] at this
    have : Module.Finite A C := Module.Finite.of_restrictScalars_finite k A C
    obtain ⟨m, ⟨eC⟩⟩ := (IsIsotypicOfType.isotypicComponent A V S).linearEquiv_fun
    have hpm : p ∣ m := by
      refine (CharP.cast_eq_zero_iff k p m).1 ?_
      have := IsSimpleModule.nontrivial A S
      obtain ⟨f, hf⟩ : ∃ f : Module.End k S, LinearMap.trace k S f ≠ 0 := by
        obtain ⟨x, hx⟩ := exists_ne (0 : S)
        obtain ⟨φ, hφ⟩ := Module.Projective.exists_dual_ne_zero k hx
        refine ⟨φ.smulRight x, ?_⟩
        rwa [LinearMap.trace_smulRight]
      obtain ⟨a, ha⟩ := IsSimpleModule.lsmul_surjective_of_isAlgClosed (k := k) (A := A) (V := S) f
      have h1 : tr k S a ≠ 0 := by rw [tr, ha]; exact hf
      have h2 := hCa a
      rw [tr_congr eC, tr_pi] at h2
      exact (mul_eq_zero.1 h2).resolve_right h1
    obtain ⟨q, rfl⟩ := hpm
    have hlt : finrank k D ≤ n := by
      have d := (eV.restrictScalars k).finrank_eq
      rw [Module.finrank_prod] at d
      have h1 : S ≤ C := S.le_isotypicComponent
      have := IsSimpleModule.nontrivial A S
      have : Nontrivial C := (Submodule.inclusion_injective h1).nontrivial
      have : 0 < finrank k C := Module.finrank_pos
      omega
    obtain ⟨D', _, _, _, _, _, _, ⟨eD⟩⟩ := ih D hlt hDa
    refine ⟨(Fin q → S) × D', inferInstance, inferInstance, inferInstance, inferInstance, inferInstance,
      isSemisimpleModule_prod _ _, ⟨?_⟩⟩
    let e1 : (Fin (p * q) → S) ≃ₗ[A] (Fin p → Fin q → S) :=
      (LinearEquiv.funCongrLeft A S finProdFinEquiv).trans (LinearEquiv.curry A S (Fin p) (Fin q))
    let e2 : ((Fin p → Fin q → S) × (Fin p → D')) ≃ₗ[A] (Fin p → (Fin q → S) × D') :=
      { toFun := fun x i => (x.1 i, x.2 i)
        invFun := fun y => (fun i => (y i).1, fun i => (y i).2)
        map_add' := fun _ _ => rfl
        map_smul' := fun _ _ => rfl
        left_inv := fun _ => rfl
        right_inv := fun _ => rfl }
    exact eV.symm.trans (((eC.trans e1).prodCongr eD).trans e2)

/-- If no simple submodule of `V` occurs in `W`, all homomorphisms from `V` to `W` vanish. -/
theorem hom_eq_zero {V W : Type*} [AddCommGroup V] [Module A V] [IsSemisimpleModule A V] [AddCommGroup W]
    [Module A W] (h : ∀ S : Submodule A V, IsSimpleModule A S → ∀ T : Submodule A W, IsEmpty (T ≃ₗ[A] S))
    (f : V →ₗ[A] W) : f = 0 := by
  obtain ⟨C, hC⟩ := exists_isCompl (LinearMap.ker f)
  rcases IsSemisimpleModule.eq_bot_or_exists_simple_le C with h0 | ⟨S, hSC, hS⟩
  · rw [h0] at hC
    exact LinearMap.ker_eq_top.1 (by simpa using hC.sup_eq_top)
  · exfalso
    have hinj : Function.Injective (f.domRestrict S) := by
      rw [injective_iff_map_eq_zero]
      intro x hx
      exact Subtype.ext (Submodule.disjoint_def.1 hC.disjoint _ hx (hSC x.2))
    exact (h S hS _).false (LinearEquiv.ofInjective _ hinj).symm

/-- If `V` and `W` have no common simple submodule, some ring element acts as `1` on `V` and as `0` on `W`. -/
theorem exists_one_zero (k : Type*) [Field k] [Algebra k A] {V W : Type*} [AddCommGroup V] [Module A V]
    [Module k V] [IsScalarTower k A V] [Module.Finite k V] [IsSemisimpleModule A V]
    [AddCommGroup W] [Module A W] [Module k W] [IsScalarTower k A W] [Module.Finite k W]
    [IsSemisimpleModule A W]
    (h : ∀ S : Submodule A V, IsSimpleModule A S → ∀ T : Submodule A W, IsEmpty (T ≃ₗ[A] S)) :
    ∃ a : A, (∀ x : V, a • x = x) ∧ ∀ y : W, a • y = 0 := by
  have := isSemisimpleModule_prod (A := A) V W
  have h' : ∀ T : Submodule A W, IsSimpleModule A T → ∀ S : Submodule A V, IsEmpty (S ≃ₗ[A] T) :=
    fun T hT S => ⟨fun e => (h S (IsSimpleModule.congr e) T).false e.symm⟩
  let f : Module.End (Module.End A (V × W)) (V × W) :=
    { toFun := fun x => (x.1, 0)
      map_add' := fun x y => by simp
      map_smul' := fun g x => by
        have h1 := LinearMap.congr_fun (hom_eq_zero h (LinearMap.snd A V W ∘ₗ g ∘ₗ LinearMap.inl A V W)) x.1
        have h2 := LinearMap.congr_fun (hom_eq_zero h' (LinearMap.fst A V W ∘ₗ g ∘ₗ LinearMap.inr A V W)) x.2
        have h3 : g x = g (x.1, 0) + g (0, x.2) := by rw [← map_add]; simp
        change ((g x).1, (0 : W)) = g (x.1, 0)
        refine Prod.ext ?_ h1.symm
        have h2' : (g (0, x.2)).1 = 0 := h2
        rw [h3, Prod.fst_add, h2', add_zero] }
  obtain ⟨s, hs⟩ := Module.Finite.fg_top (R := k) (M := V × W)
  obtain ⟨a, ha⟩ := jacobson_density f s
  have key : Algebra.lsmul k k (V × W) a = (LinearMap.inl k V W) ∘ₗ (LinearMap.fst k V W) :=
    LinearMap.ext_on hs fun x hx => by exact (ha x hx).symm
  exact ⟨a, fun x => congrArg Prod.fst (LinearMap.congr_fun key (x, 0)),
    fun y => congrArg Prod.snd (LinearMap.congr_fun key (0, y))⟩

/-- The theorem over an algebraically closed field, for the elements of a set that spans the algebra. -/
theorem iso_of_span [IsAlgClosed k] {B : Set A} (hB : Submodule.span k B = ⊤) (h1B : 1 ∈ B) (n : ℕ) :
    ∀ (V W : Type u) [AddCommGroup V] [Module k V] [Module A V] [IsScalarTower k A V]
      [Module.Finite k V] [IsSemisimpleModule A V] [AddCommGroup W] [Module k W] [Module A W]
      [IsScalarTower k A W] [Module.Finite k W] [IsSemisimpleModule A W],
      finrank k V ≤ n → (∀ b ∈ B, cp k V b = cp k W b) → Nonempty (V ≃ₗ[A] W) := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro V W _ _ _ _ _ _ _ _ _ _ _ _ hn h
  have hdim : finrank k V = finrank k W := by
    have := congrArg natDegree (h 1 h1B)
    rwa [cp, cp, LinearMap.charpoly_natDegree, LinearMap.charpoly_natDegree] at this
  rcases subsingleton_or_nontrivial V with hV | hV
  · rw [Module.finrank_zero_of_subsingleton] at hdim
    have hW : Subsingleton W := Module.finrank_zero_iff.1 hdim.symm
    exact ⟨⟨0, 0, fun _ => Subsingleton.elim _ _, fun _ => Subsingleton.elim _ _⟩⟩
  have htr (a : A) : tr k V a = tr k W a := by
    have key : LinearMap.trace k V ∘ₗ (Algebra.lsmul k k V : A →ₐ[k] _).toLinearMap =
        LinearMap.trace k W ∘ₗ (Algebra.lsmul k k W : A →ₐ[k] _).toLinearMap := by
      refine LinearMap.ext_on hB fun b hb => ?_
      change tr k V b = tr k W b
      rw [tr_eq, tr_eq, h b hb]
    exact LinearMap.congr_fun key a
  by_cases hco : ∃ S : Submodule A V, IsSimpleModule A S ∧ ∃ T : Submodule A W, Nonempty (T ≃ₗ[A] S)
  · -- cancel a common factor
    obtain ⟨S, hS, T, ⟨e⟩⟩ := hco
    obtain ⟨V', hV'⟩ := exists_isCompl S
    obtain ⟨W', hW'⟩ := exists_isCompl T
    have fV (U : Submodule A V) : Module.Finite k U :=
      Module.Finite.of_injective (U.subtype.restrictScalars k) U.subtype_injective
    have fW (U : Submodule A W) : Module.Finite k U :=
      Module.Finite.of_injective (U.subtype.restrictScalars k) U.subtype_injective
    have eV := Submodule.prodEquivOfIsCompl S V' hV'
    have eW := Submodule.prodEquivOfIsCompl T W' hW'
    have dV := (eV.restrictScalars k).finrank_eq
    rw [Module.finrank_prod] at dV
    have := IsSimpleModule.nontrivial A S
    have hpos : 0 < finrank k S := Module.finrank_pos
    obtain ⟨e'⟩ := ih (finrank k V') (by omega) V' W' le_rfl fun b hb => by
      refine mul_left_cancel₀ (cp_monic (k := k) S b).ne_zero ?_
      rw [← cp_prod, cp_congr eV, h b hb, ← cp_congr eW, cp_prod, cp_congr e]
    exact ⟨eV.symm.trans ((e.symm.prodCongr e').trans eW)⟩
  · -- without common factors both modules are `p`-th powers
    push Not at hco
    have hco' : ∀ S : Submodule A V, IsSimpleModule A S → ∀ T : Submodule A W, IsEmpty (T ≃ₗ[A] S) :=
      fun S hS T => by simpa using hco S hS T
    obtain ⟨e, he1, he2⟩ := exists_one_zero k hco'
    have hV0 (a : A) : tr k V a = 0 := by
      have h1 : tr k V (a * e) = tr k V a := by
        refine congrArg (LinearMap.trace k V) (LinearMap.ext fun x => ?_)
        change (a * e) • x = a • x
        rw [mul_smul, he1]
      have h2 : tr k W (a * e) = 0 := by
        refine (congrArg (LinearMap.trace k W) (LinearMap.ext fun x => ?_)).trans (map_zero _)
        change (a * e) • x = 0
        rw [mul_smul, he2, smul_zero]
      rw [← h1, htr, h2]
    obtain ⟨p, hp⟩ := CharP.exists k
    obtain ⟨V', _, _, _, _, _, _, ⟨eV⟩⟩ := exists_root (k := k) (A := A) p _ V le_rfl hV0
    obtain ⟨W', _, _, _, _, _, _, ⟨eW⟩⟩ := exists_root (k := k) (A := A) p _ W le_rfl fun a => by
      rw [← htr, hV0]
    have hdV : finrank k V = p * finrank k V' := by
      rw [(eV.restrictScalars k).finrank_eq, Module.finrank_pi_fintype, Finset.sum_const, Finset.card_univ,
        Fintype.card_fin, smul_eq_mul]
    have hVpos : 0 < finrank k V := Module.finrank_pos
    rcases CharP.char_is_prime_or_zero k p with hp' | hp'
    · have := Fact.mk hp'
      have h2 := hp'.two_le
      have hlt : finrank k V' < n := by
        have : 0 < finrank k V' := by
          rcases Nat.eq_zero_or_pos (finrank k V') with h0 | h0
          · rw [h0] at hdV; omega
          · exact h0
        nlinarith
      obtain ⟨e'⟩ := ih (finrank k V') hlt V' W' le_rfl fun b hb => by
        have h3 := h b hb
        rw [cp_congr eV, cp_congr eW, cp_pi, cp_pi] at h3
        exact frobenius_inj k[X] p h3
      exact ⟨eV.trans ((LinearEquiv.piCongrRight fun _ => e').trans eW.symm)⟩
    · rw [hp', zero_mul] at hdV; omega

end powers

section basechange

open scoped TensorProduct

variable {k : Type*} [Field k] {A : Type*} [Ring A] [Algebra k A]

/-- The action of `K ⊗ A` on `K ⊗ V`. -/
noncomputable def act (K : Type*) [Field K] [Algebra k K] (V : Type*) [AddCommGroup V] [Module k V] [Module A V]
    [IsScalarTower k A V] : K ⊗[k] A →ₐ[K] Module.End K (K ⊗[k] V) :=
  Algebra.TensorProduct.lift (Algebra.ofId K _) ((Module.End.baseChangeHom k K V).comp (Algebra.lsmul k k V))
    fun c _ => Algebra.commutes c _

theorem act_tmul (K : Type*) [Field K] [Algebra k K] (V : Type*) [AddCommGroup V] [Module k V] [Module A V]
    [IsScalarTower k A V] (a : A) : act K V ((1 : K) ⊗ₜ[k] a) = (Algebra.lsmul k k V a).baseChange K := by
  refine (Algebra.TensorProduct.lift_tmul _ _ _ _ _).trans ?_
  rw [map_one, one_mul]; rfl

/-- Equal characteristic polynomials on a spanning set that contains `1` give equal characteristic polynomials
for all elements. -/
theorem cp_eq_of_span {B : Set A} (hB : Submodule.span k B = ⊤) (h1B : 1 ∈ B) (V W : Type u) [AddCommGroup V]
    [Module k V] [Module A V] [IsScalarTower k A V] [Module.Finite k V] [AddCommGroup W] [Module k W]
    [Module A W] [IsScalarTower k A W] [Module.Finite k W] (h : ∀ b ∈ B, cp k V b = cp k W b) (a : A) :
    cp k V a = cp k W a := by
  let K := AlgebraicClosure k
  letI mV : Module (K ⊗[k] A) (K ⊗[k] V) := Module.compHom _ (act K V).toRingHom
  letI mW : Module (K ⊗[k] A) (K ⊗[k] W) := Module.compHom _ (act K W).toRingHom
  have t1 : IsScalarTower K (K ⊗[k] A) (K ⊗[k] V) := ⟨fun c a x => by
    change act K V (c • a) x = c • act K V a x
    rw [map_smul]; rfl⟩
  have t2 : IsScalarTower K (K ⊗[k] A) (K ⊗[k] W) := ⟨fun c a x => by
    change act K W (c • a) x = c • act K W a x
    rw [map_smul]; rfl⟩
  have hV (a : A) : cp K (K ⊗[k] V) ((1 : K) ⊗ₜ[k] a) = (cp k V a).map (algebraMap k K) := by
    rw [cp, cp, ← LinearMap.charpoly_baseChange, ← act_tmul]; rfl
  have hW (a : A) : cp K (K ⊗[k] W) ((1 : K) ⊗ₜ[k] a) = (cp k W a).map (algebraMap k K) := by
    rw [cp, cp, ← LinearMap.charpoly_baseChange, ← act_tmul]; rfl
  obtain ⟨V', _, _, _, _, _, _, h1⟩ := exists_semisimple (k := K) (A := K ⊗[k] A) _ (K ⊗[k] V) le_rfl
  obtain ⟨W', _, _, _, _, _, _, h2⟩ := exists_semisimple (k := K) (A := K ⊗[k] A) _ (K ⊗[k] W) le_rfl
  have hspan : Submodule.span K ((fun a : A => (1 : K) ⊗ₜ[k] a) '' B) = ⊤ := by
    have := Submodule.baseChange_span (R := k) (A := K) B
    rw [hB, Submodule.baseChange_top] at this
    exact this.symm
  obtain ⟨e⟩ := iso_of_span hspan ⟨1, h1B, rfl⟩ _ V' W' le_rfl (by
    rintro _ ⟨b, hb, rfl⟩
    rw [← h1, ← h2, hV, hW, h b hb])
  refine Polynomial.map_injective _ (algebraMap k K).injective ?_
  rw [← hV, ← hW, h1, h2, cp_congr e]

end basechange

/-- Q4958227, **Brauer–Nesbitt theorem**: let `ρ` and `σ` be semisimple finite-dimensional representations of
a group `G` over an arbitrary field. If `ρ g` and `σ g` have the same characteristic polynomial for all `g` in
`G`, then `ρ` and `σ` are equivalent. -/
theorem brauer_nesbitt_group_charpoly {k G : Type*} [Field k] [Group G] {V W : Type u} [AddCommGroup V]
    [Module k V] [Module.Finite k V] [AddCommGroup W] [Module k W] [Module.Finite k W]
    (ρ : Representation k G V) (σ : Representation k G W) [ρ.IsSemisimpleRepresentation]
    [σ.IsSemisimpleRepresentation] (h : ∀ g, (ρ g).charpoly = (σ g).charpoly) :
    ∃ e : V ≃ₗ[k] W, ∀ g v, e (ρ g v) = σ g (e v) := by
  letI mV : Module (MonoidAlgebra k G) V := inferInstanceAs (Module (MonoidAlgebra k G) ρ.asModule)
  letI mW : Module (MonoidAlgebra k G) W := inferInstanceAs (Module (MonoidAlgebra k G) σ.asModule)
  have h1 : IsSemisimpleModule (MonoidAlgebra k G) V :=
    (Representation.isSemisimpleRepresentation_iff_isSemisimpleModule_asModule ρ).1 inferInstance
  have h2 : IsSemisimpleModule (MonoidAlgebra k G) W :=
    (Representation.isSemisimpleRepresentation_iff_isSemisimpleModule_asModule σ).1 inferInstance
  have t1 : IsScalarTower k (MonoidAlgebra k G) V := ⟨fun c a x => by
    change ρ.asAlgebraHom (c • a) x = c • ρ.asAlgebraHom a x
    rw [map_smul]; rfl⟩
  have t2 : IsScalarTower k (MonoidAlgebra k G) W := ⟨fun c a x => by
    change σ.asAlgebraHom (c • a) x = c • σ.asAlgebraHom a x
    rw [map_smul]; rfl⟩
  have h4 (g : G) : ρ.asAlgebraHom (MonoidAlgebra.of k G g) = ρ g := by simp
  have h5 (g : G) : σ.asAlgebraHom (MonoidAlgebra.of k G g) = σ g := by simp
  have hB : Submodule.span k (Set.range (MonoidAlgebra.of k G)) = ⊤ := by
    refine eq_top_iff.2 fun a _ => ?_
    induction a using MonoidAlgebra.induction_linear with
    | zero => exact zero_mem _
    | add a b ha hb => exact add_mem (ha trivial) (hb trivial)
    | single g c =>
      have : MonoidAlgebra.single g c = c • MonoidAlgebra.of k G g := by simp
      rw [this]; exact Submodule.smul_mem _ _ (Submodule.subset_span ⟨g, rfl⟩)
  obtain ⟨e⟩ := brauer_nesbitt_charpoly (k := k) (A := MonoidAlgebra k G) V W
    (cp_eq_of_span hB ⟨1, map_one _⟩ V W (by
      rintro _ ⟨g, rfl⟩
      change (ρ.asAlgebraHom (MonoidAlgebra.of k G g)).charpoly = (σ.asAlgebraHom (MonoidAlgebra.of k G g)).charpoly
      rw [h4, h5, h]))
  refine ⟨e.restrictScalars k, fun g v => ?_⟩
  have h3 := e.map_smul (MonoidAlgebra.of k G g) v
  change e (ρ.asAlgebraHom (MonoidAlgebra.of k G g) v) = σ.asAlgebraHom (MonoidAlgebra.of k G g) (e v) at h3
  rwa [h4, h5] at h3

end Thousand.Algebra2BrauerNesbitt
