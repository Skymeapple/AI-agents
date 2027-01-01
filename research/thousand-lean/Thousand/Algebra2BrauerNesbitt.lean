import Mathlib.RingTheory.SimpleModule.Isotypic
import Mathlib.LinearAlgebra.Charpoly.ToMatrix
import Mathlib.LinearAlgebra.Matrix.Charpoly.Coeff
import Mathlib.LinearAlgebra.Trace
import Mathlib.RepresentationTheory.Semisimple
import Mathlib.RepresentationTheory.Intertwining
import Mathlib.RepresentationTheory.Character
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

end Thousand.Algebra2BrauerNesbitt
