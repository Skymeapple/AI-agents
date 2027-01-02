import Mathlib

/-!
# Submanifolds of `ℝ^n` (entries 87, 88, 89, 90)

`E` is a finite-dimensional real normed space, for instance `EuclideanSpace ℝ (Fin n)`. The regularity
`k` is any `k ≠ 0` in `ℕ ∪ {∞, ω}`.
-/

open Filter Topology Set Module

namespace Undergrad.Submanifold

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [FiniteDimensional ℝ F]
variable {k : WithTop ℕ∞} {p q : ℕ} {M : Set E} {x : E}

/-- `M ⊆ E` is, near `x`, a submanifold of class `C^k`, dimension `p` and codimension `q`: there is a
`C^k` diffeomorphism `Φ` from an open neighbourhood `U` of `x` onto an open subset of `ℝ^p × ℝ^q` with
`Φ (U ∩ M) = Φ U ∩ (ℝ^p × {0})`. -/
def IsSubmanifoldAt (k : WithTop ℕ∞) (p q : ℕ) (M : Set E) (x : E) : Prop :=
  ∃ Φ : OpenPartialHomeomorph E ((Fin p → ℝ) × (Fin q → ℝ)), x ∈ Φ.source ∧
    ContDiffOn ℝ k Φ Φ.source ∧ ContDiffOn ℝ k Φ.symm Φ.target ∧
    ∀ y ∈ Φ.source, y ∈ M ↔ (Φ y).2 = 0

/-- `M` is a submanifold of `E` of class `C^k`, dimension `p` and codimension `q`. -/
def IsSubmanifold (k : WithTop ℕ∞) (p q : ℕ) (M : Set E) : Prop :=
  ∀ x ∈ M, IsSubmanifoldAt k p q M x

/-- Entry 89. `g = 0` is a local equation of `M` near `x`: `g : E → ℝ^q` is `C^k` on an open
neighbourhood `U` of `x`, its differential at `x` is surjective, and `M ∩ U = {y ∈ U | g y = 0}`. -/
def IsLocalEquation (k : WithTop ℕ∞) (g : E → Fin q → ℝ) (M : Set E) (x : E) : Prop :=
  ∃ U, IsOpen U ∧ x ∈ U ∧ ContDiffOn ℝ k g U ∧ Function.Surjective (fderiv ℝ g x) ∧
    ∀ y ∈ U, y ∈ M ↔ g y = 0

/-- Entry 88. `φ : ℝ^p → E` is a local parametrization of `M` at `x = φ a`: it is `C^k` on an open
neighbourhood `W` of `a`, its differential at `a` is injective, and it is a homeomorphism from `W` onto
`M ∩ U`, for some open neighbourhood `U` of `x`. -/
def IsLocalParametrization (k : WithTop ℕ∞) (φ : (Fin p → ℝ) → E) (a : Fin p → ℝ) (M : Set E)
    (x : E) : Prop :=
  ∃ W, IsOpen W ∧ a ∈ W ∧ φ a = x ∧ ContDiffOn ℝ k φ W ∧ Function.Injective (fderiv ℝ φ a) ∧
    ∃ U, IsOpen U ∧ x ∈ U ∧ φ '' W = M ∩ U ∧
      ∃ ψ : E → Fin p → ℝ, ContinuousOn ψ (M ∩ U) ∧ ∀ w ∈ W, ψ (φ w) = w

/-- Entry 87. In the linear coordinates `L = (u, v) : E ≃ ℝ^p × ℝ^q`, `M` is near `x` the graph
`v = h u` of a `C^k` function `h`: there are open sets `A ⊆ ℝ^p`, `B ⊆ ℝ^q` with `L x ∈ A × B`, such that
`h` is `C^k` on `A`, maps `A` to `B` and `M ∩ (A × B) = {(u, h u) | u ∈ A}`. -/
def IsLocalGraph (k : WithTop ℕ∞) (L : E ≃L[ℝ] (Fin p → ℝ) × (Fin q → ℝ))
    (h : (Fin p → ℝ) → Fin q → ℝ) (M : Set E) (x : E) : Prop :=
  ∃ A B, IsOpen A ∧ IsOpen B ∧ (L x).1 ∈ A ∧ (L x).2 ∈ B ∧ ContDiffOn ℝ k h A ∧ MapsTo h A B ∧
    ∀ y, (L y).1 ∈ A → (L y).2 ∈ B → (y ∈ M ↔ (L y).2 = h (L y).1)

/-- Inverse function theorem, in the form of local diffeomorphisms. -/
theorem exists_localDiffeo (hk : k ≠ 0) {f : E → F} {U : Set E} (hU : IsOpen U)
    (hf : ContDiffOn ℝ k f U) (hx : x ∈ U) (hb : Function.Bijective (fderiv ℝ f x)) :
    ∃ Φ : OpenPartialHomeomorph E F, x ∈ Φ.source ∧ Φ.source ⊆ U ∧ ⇑Φ = f ∧
      ContDiffOn ℝ k Φ.symm Φ.target := by
  have := FiniteDimensional.completeSpace ℝ E
  have := FiniteDimensional.completeSpace ℝ F
  let e : E ≃L[ℝ] F := (LinearEquiv.ofBijective (fderiv ℝ f x : E →ₗ[ℝ] F) hb).toContinuousLinearEquiv
  have he : (e : E →L[ℝ] F) = fderiv ℝ f x := by ext v; rfl
  have hfx := hf.contDiffAt (hU.mem_nhds hx)
  have hs : HasStrictFDerivAt f (e : E →L[ℝ] F) x := by
    rw [he]; exact hfx.hasStrictFDerivAt (hfx.differentiableAt hk).hasFDerivAt hk
  have hV : IsOpen (U ∩ fderiv ℝ f ⁻¹' range ((↑) : (E ≃L[ℝ] F) → E →L[ℝ] F)) :=
    (hf.continuousOn_fderiv_of_isOpen hU (ENat.one_le_iff_ne_zero_withTop.2 hk)).isOpen_inter_preimage hU
      ContinuousLinearEquiv.isOpen
  refine ⟨(hs.toOpenPartialHomeomorph f).restrOpen _ hV, ⟨hs.mem_toOpenPartialHomeomorph_source,
    hx, e, he⟩, fun y hy ↦ hy.2.1, rfl, fun y hy ↦ ?_⟩
  set Φ := (hs.toOpenPartialHomeomorph f).restrOpen _ hV
  have h1 : Φ.symm y ∈ Φ.source := Φ.map_target hy
  obtain ⟨-, h2, e', he'⟩ := h1
  have h3 := hf.contDiffAt (hU.mem_nhds h2)
  refine (Φ.contDiffAt_symm (f₀' := e') hy ?_ h3).contDiffWithinAt
  rw [he']
  exact (h3.differentiableAt hk).hasFDerivAt

omit [FiniteDimensional ℝ E] [FiniteDimensional ℝ F] in
/-- The differential of a local diffeomorphism is surjective. -/
theorem surjective_fderiv_of_diffeo (hk : k ≠ 0) (Φ : OpenPartialHomeomorph E F) (hx : x ∈ Φ.source)
    (h1 : ContDiffOn ℝ k Φ Φ.source) (h2 : ContDiffOn ℝ k Φ.symm Φ.target) :
    Function.Surjective (fderiv ℝ Φ x) := by
  have hd1 : HasFDerivAt Φ (fderiv ℝ Φ x) (Φ.symm (Φ x)) := by
    rw [Φ.left_inv hx]
    exact ((h1.contDiffAt (Φ.open_source.mem_nhds hx)).differentiableAt hk).hasFDerivAt
  have hd2 := ((h2.contDiffAt (Φ.open_target.mem_nhds (Φ.map_source hx))).differentiableAt
    hk).hasFDerivAt
  have h3 := (hd1.comp (Φ x) hd2).congr_of_eventuallyEq (f₁ := id)
    (eventually_of_mem (Φ.open_target.mem_nhds (Φ.map_source hx)) fun y hy ↦ (Φ.right_inv hy).symm)
  have h4 := h3.unique (hasFDerivAt_id _)
  intro v
  exact ⟨fderiv ℝ Φ.symm (Φ x) v, by simpa using DFunLike.congr_fun h4 v⟩

omit [FiniteDimensional ℝ E] in
/-- Entry 89. A submanifold has local equations. -/
theorem IsSubmanifoldAt.exists_isLocalEquation (hk : k ≠ 0) (h : IsSubmanifoldAt k p q M x) :
    ∃ g : E → Fin q → ℝ, IsLocalEquation k g M x := by
  obtain ⟨Φ, hx, h1, h2, h3⟩ := h
  refine ⟨fun y ↦ (Φ y).2, Φ.source, Φ.open_source, hx, contDiff_snd.comp_contDiffOn h1, ?_, h3⟩
  have hd := (h1.contDiffAt (Φ.open_source.mem_nhds hx)).differentiableAt hk
  rw [hd.hasFDerivAt.snd.fderiv]
  exact Prod.snd_surjective.comp (surjective_fderiv_of_diffeo hk Φ hx h1 h2)

/-- Entry 87. Implicit function theorem: if `g = 0` is a local equation of `M` at `x` and the partial
differential of `g` with respect to `v` is bijective at `x`, in the linear coordinates
`L = (u, v)`, then `M` is near `x` a graph `v = h u`. -/
theorem IsLocalEquation.exists_isLocalGraph (hk : k ≠ 0) {g : E → Fin q → ℝ}
    (h : IsLocalEquation k g M x) (hxM : x ∈ M) (L : E ≃L[ℝ] (Fin p → ℝ) × (Fin q → ℝ))
    (hL : Function.Bijective fun v : Fin q → ℝ ↦ fderiv ℝ g x (L.symm (0, v))) :
    ∃ h, IsLocalGraph k L h M x := by
  obtain ⟨U, hU, hxU, hg, -, hM⟩ := h
  have hgx : g x = 0 := (hM x hxU).1 hxM
  let Ψ : E → (Fin p → ℝ) × (Fin q → ℝ) := fun y ↦ ((L y).1, g y)
  have hΨ : ContDiffOn ℝ k Ψ U := (contDiff_fst.comp L.contDiff).contDiffOn.prodMk hg
  have hdg := ((hg.contDiffAt (hU.mem_nhds hxU)).differentiableAt hk).hasFDerivAt
  have hdΨ : fderiv ℝ Ψ x = ((ContinuousLinearMap.fst ℝ _ _).comp
      (L : E →L[ℝ] (Fin p → ℝ) × (Fin q → ℝ))).prod (fderiv ℝ g x) :=
    ((((ContinuousLinearMap.fst ℝ (Fin p → ℝ) (Fin q → ℝ)).comp
      (L : E →L[ℝ] (Fin p → ℝ) × (Fin q → ℝ))).hasFDerivAt).prodMk hdg).fderiv
  have hdec : ∀ a b, L.symm (a, b) = L.symm (a, 0) + L.symm (0, b) := fun a b ↦ by
    rw [← map_add]; simp
  have hb : Function.Bijective (fderiv ℝ Ψ x) := by
    rw [hdΨ]
    constructor
    · refine (injective_iff_map_eq_zero _).2 fun v hv ↦ ?_
      have h1 : (L v).1 = 0 := congrArg Prod.fst hv
      have h2 : fderiv ℝ g x v = 0 := congrArg Prod.snd hv
      have h3 : v = L.symm (0, (L v).2) := by rw [← h1]; simp
      have h4 : (L v).2 = 0 := hL.1 (by simp only; rw [← h3, h2, ← Prod.zero_eq_mk]; simp)
      rw [h3, h4, ← Prod.zero_eq_mk, map_zero]
    · rintro ⟨a, b⟩
      obtain ⟨w, hw⟩ := hL.2 (b - fderiv ℝ g x (L.symm (a, 0)))
      refine ⟨L.symm (a, w), Prod.ext (by simp) ?_⟩
      change fderiv ℝ g x (L.symm (a, w)) = b
      simp only at hw
      rw [hdec, map_add, hw]
      abel
  obtain ⟨Φ, hxΦ, hΦU, hΦ, hsymm⟩ := exists_localDiffeo hk hU hΨ hxU hb
  have hΦx : Φ x = ((L x).1, 0) := by rw [hΦ]; simp [Ψ, hgx]
  let φ : (Fin p → ℝ) → Fin q → ℝ := fun u ↦ (L (Φ.symm (u, 0))).2
  let T : Set (Fin p → ℝ) := (fun u ↦ (u, 0)) ⁻¹' Φ.target
  have hT : IsOpen T := Φ.open_target.preimage (by fun_prop)
  have hφ : ContDiffOn ℝ k φ T := (contDiff_snd.comp L.contDiff).comp_contDiffOn
    (hsymm.comp (by fun_prop : ContDiff ℝ k fun u : Fin p → ℝ ↦ (u, (0 : Fin q → ℝ))).contDiffOn
      fun u hu ↦ hu)
  have hS : IsOpen (L.symm ⁻¹' Φ.source) := Φ.open_source.preimage L.symm.continuous
  obtain ⟨A, B, hA, hB, hxA, hxB, hAB⟩ := isOpen_prod_iff.1 hS (L x).1 (L x).2 (by simpa using hxΦ)
  have hxT : (L x).1 ∈ T := by
    change ((L x).1, (0 : Fin q → ℝ)) ∈ Φ.target
    rw [← hΦx]; exact Φ.map_source hxΦ
  have hφx : φ (L x).1 = (L x).2 := by
    simp only [φ]
    rw [← hΦx, Φ.left_inv hxΦ]
  have hkey : ∀ u ∈ T, (L (Φ.symm (u, 0))).1 = u := fun u hu ↦ by
    have := Φ.right_inv hu
    rw [hΦ] at this
    exact congrArg Prod.fst this
  refine ⟨φ, (T ∩ φ ⁻¹' B) ∩ A, B, (hφ.continuousOn.isOpen_inter_preimage hT hB).inter hA, hB,
    ⟨⟨hxT, by rw [mem_preimage, hφx]; exact hxB⟩, hxA⟩, hxB, hφ.mono fun u hu ↦ hu.1.1,
    fun u hu ↦ hu.1.2, fun y hyA hyB ↦ ?_⟩
  have hyS : y ∈ Φ.source := by
    have := hAB (show ((L y).1, (L y).2) ∈ A ×ˢ B from ⟨hyA.2, hyB⟩)
    simpa using this
  rw [hM y (hΦU hyS)]
  constructor
  · intro hgy
    have h1 : Φ y = ((L y).1, 0) := by rw [hΦ]; simp [Ψ, hgy]
    simp only [φ]
    rw [← h1, Φ.left_inv hyS]
  · intro hyφ
    have h1 : L y = L (Φ.symm ((L y).1, 0)) := Prod.ext (hkey _ hyA.1.1).symm hyφ
    have h2 : Φ y = ((L y).1, 0) := by
      conv_lhs => rw [L.injective h1]
      exact Φ.right_inv hyA.1.1
    rw [hΦ] at h2
    exact congrArg Prod.snd h2

omit [FiniteDimensional ℝ E] in
/-- Entry 88. A graph is parametrized by `u ↦ (u, h u)`. -/
theorem IsLocalGraph.isLocalParametrization (hk : k ≠ 0) {L : E ≃L[ℝ] (Fin p → ℝ) × (Fin q → ℝ)}
    {h : (Fin p → ℝ) → Fin q → ℝ} (H : IsLocalGraph k L h M x) (hxM : x ∈ M) :
    IsLocalParametrization k (fun u ↦ L.symm (u, h u)) (L x).1 M x := by
  obtain ⟨A, B, hA, hB, hxA, hxB, hh, hAB, hM⟩ := H
  have hφ : ContDiffOn ℝ k (fun u ↦ L.symm (u, h u)) A :=
    L.symm.contDiff.comp_contDiffOn (contDiffOn_id.prodMk hh)
  refine ⟨A, hA, hxA, ?_, hφ, ?_, L ⁻¹' (A ×ˢ B), (hA.prod hB).preimage L.continuous, ⟨hxA, hxB⟩, ?_,
    fun y ↦ (L y).1, by fun_prop, fun w _ ↦ by simp⟩
  · simp only
    rw [← (hM x hxA hxB).1 hxM]
    simp
  · have hd := ((hφ.contDiffAt (hA.mem_nhds hxA)).differentiableAt hk).hasFDerivAt
    have h1 := (((ContinuousLinearMap.fst ℝ (Fin p → ℝ) (Fin q → ℝ)).comp
      (L : E →L[ℝ] (Fin p → ℝ) × (Fin q → ℝ))).hasFDerivAt.comp _ hd)
    have h2 := (h1.congr_of_eventuallyEq (f₁ := id) (.of_forall fun u ↦ by simp)).unique
      (hasFDerivAt_id _)
    intro v w hvw
    have h3 := DFunLike.congr_fun h2 v
    have h4 := DFunLike.congr_fun h2 w
    simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.id_apply] at h3 h4
    rw [← h3, ← h4, hvw]
  · ext y
    constructor
    · rintro ⟨u, hu, rfl⟩
      have h1 : L (L.symm (u, h u)) = (u, h u) := by simp
      refine ⟨(hM _ (by rw [h1]; exact hu) (by rw [h1]; exact hAB hu)).2 (by rw [h1]), ?_⟩
      rw [mem_preimage, h1]
      exact ⟨hu, hAB hu⟩
    · rintro ⟨hyM, hyA, hyB⟩
      refine ⟨(L y).1, hyA, ?_⟩
      simp only
      rw [← (hM y hyA hyB).1 hyM]
      simp

/-- Entry 88. A set with a local parametrization at `x` is a submanifold near `x`. -/
theorem IsLocalParametrization.isSubmanifoldAt (hk : k ≠ 0) (hE : finrank ℝ E = p + q)
    {φ : (Fin p → ℝ) → E} {a : Fin p → ℝ} (h : IsLocalParametrization k φ a M x) :
    IsSubmanifoldAt k p q M x := by
  obtain ⟨W, hW, haW, hax, hφ, hinj, U, hU, hxU, hWU, ψ, hψ, hψφ⟩ := h
  have hdφ := ((hφ.contDiffAt (hW.mem_nhds haW)).differentiableAt hk).hasFDerivAt
  set D := fderiv ℝ φ a
  obtain ⟨C, hC⟩ := (LinearMap.range (D : (Fin p → ℝ) →ₗ[ℝ] E)).exists_isCompl
  have hCq : finrank ℝ C = finrank ℝ (Fin q → ℝ) := by
    have h1 := Submodule.finrank_add_eq_of_isCompl hC
    have h2 := LinearMap.finrank_range_of_inj (f := (D : (Fin p → ℝ) →ₗ[ℝ] E)) hinj
    simp at h2 ⊢
    omega
  let e : (Fin q → ℝ) ≃ₗ[ℝ] C := (LinearEquiv.ofFinrankEq _ _ hCq).symm
  let j : (Fin q → ℝ) →L[ℝ] E := (C.subtype ∘ₗ (e : (Fin q → ℝ) →ₗ[ℝ] C)).toContinuousLinearMap
  have hj : ∀ v, j v ∈ C := fun v ↦ (e v).2
  have hj0 : ∀ v, j v = 0 → v = 0 := fun v hv ↦ by
    have : e v = 0 := Subtype.ext hv
    simpa using this
  let Ψ : (Fin p → ℝ) × (Fin q → ℝ) → E := fun z ↦ φ z.1 + j z.2
  have hWo : IsOpen (Prod.fst ⁻¹' W : Set ((Fin p → ℝ) × (Fin q → ℝ))) := hW.preimage continuous_fst
  have hΨ : ContDiffOn ℝ k Ψ (Prod.fst ⁻¹' W) :=
    (hφ.comp contDiff_fst.contDiffOn fun z hz ↦ hz).add (j.contDiff.comp contDiff_snd).contDiffOn
  have hdΨ : fderiv ℝ Ψ (a, 0) = D.comp (ContinuousLinearMap.fst ℝ _ _) +
      j.comp (ContinuousLinearMap.snd ℝ _ _) :=
    ((HasFDerivAt.comp (g := φ) (a, (0 : Fin q → ℝ)) hdφ hasFDerivAt_fst).add
      (j.hasFDerivAt.comp (a, (0 : Fin q → ℝ)) hasFDerivAt_snd)).fderiv
  have hinjΨ : Function.Injective (fderiv ℝ Ψ (a, 0)) := by
    rw [hdΨ]
    refine (injective_iff_map_eq_zero _).2 fun z hz ↦ ?_
    have h1 : D z.1 + j z.2 = 0 := hz
    have h2 : D z.1 ∈ LinearMap.range (D : (Fin p → ℝ) →ₗ[ℝ] E) := ⟨z.1, rfl⟩
    have h3 : D z.1 ∈ C := by rw [eq_neg_of_add_eq_zero_left h1]; exact C.neg_mem (hj _)
    have h4 : D z.1 = 0 := (Submodule.disjoint_def.1 hC.disjoint) _ h2 h3
    have h5 : z.1 = 0 := hinj (by rw [h4, map_zero])
    rw [h4, zero_add] at h1
    exact Prod.ext h5 (hj0 _ h1)
  have hb : Function.Bijective (fderiv ℝ Ψ (a, 0)) := ⟨hinjΨ, by
    have hd : finrank ℝ ((Fin p → ℝ) × (Fin q → ℝ)) = finrank ℝ E := by simp [hE]
    exact (LinearMap.injective_iff_surjective_of_finrank_eq_finrank
      (f := (fderiv ℝ Ψ (a, 0) : ((Fin p → ℝ) × (Fin q → ℝ)) →ₗ[ℝ] E)) hd).1 hinjΨ⟩
  obtain ⟨Φ, hxΦ, hΦW, hΦ, hsymm⟩ := exists_localDiffeo hk hWo hΨ (x := (a, 0)) haW hb
  have hΦa : ∀ w, Φ (w, 0) = φ w := fun w ↦ by rw [hΦ]; simp [Ψ]
  have hxM : x ∈ M ∩ U := hWU ▸ ⟨a, haW, hax⟩
  have hψx : ψ x = a := by rw [← hax, hψφ a haW]
  have hev : ∀ᶠ y in 𝓝[M ∩ U] x, (ψ y, (0 : Fin q → ℝ)) ∈ Φ.source := by
    have h1 : ContinuousWithinAt (fun y ↦ (ψ y, (0 : Fin q → ℝ))) (M ∩ U) x :=
      (hψ x hxM).prodMk continuousWithinAt_const
    refine h1.eventually_mem (Φ.open_source.mem_nhds ?_)
    change (ψ x, (0 : Fin q → ℝ)) ∈ Φ.source
    rw [hψx]; exact hxΦ
  obtain ⟨N, hN, hxN, hNs⟩ := mem_nhdsWithin.1 hev
  refine ⟨Φ.symm.restrOpen (N ∩ U) (hN.inter hU), ⟨?_, hxN, hxU⟩, ?_, ?_, ?_⟩
  · rw [← hax, ← hΦa]; exact Φ.map_source hxΦ
  · exact hsymm.mono fun y hy ↦ hy.1
  · refine ContDiffOn.mono (s := Φ.source) ?_ ?_
    · change ContDiffOn ℝ k Φ Φ.source
      rw [hΦ]; exact hΨ.mono hΦW
    · intro z hz; exact hz.1
  · rintro y ⟨hyT, hyN, hyU⟩
    change y ∈ M ↔ (Φ.symm y).2 = 0
    have hyT : y ∈ Φ.target := hyT
    constructor
    · intro hyM
      obtain ⟨w, hw, hwy⟩ := (hWU ▸ (⟨hyM, hyU⟩ : y ∈ M ∩ U) : y ∈ φ '' W)
      have h1 : (ψ y, (0 : Fin q → ℝ)) ∈ Φ.source := hNs ⟨hyN, hyM, hyU⟩
      rw [← hwy, hψφ w hw] at h1
      rw [← hwy, ← hΦa, Φ.left_inv h1]
    · intro h0
      have h1 : (Φ.symm y) ∈ Φ.source := Φ.map_target hyT
      have h2 : Φ.symm y = ((Φ.symm y).1, 0) := Prod.ext rfl h0
      have h3 : y = φ (Φ.symm y).1 := by
        rw [← hΦa, ← h2, Φ.right_inv hyT]
      have h4 : y ∈ φ '' W := ⟨_, hΦW h1, h3.symm⟩
      rw [hWU] at h4
      exact h4.1

/-- A surjective linear map `A : E → ℝ^q` is the second component of linear coordinates. -/
theorem exists_coordinates (hE : finrank ℝ E = p + q) (A : E →L[ℝ] Fin q → ℝ)
    (hA : Function.Surjective A) : ∃ L : E ≃L[ℝ] (Fin p → ℝ) × (Fin q → ℝ),
      Function.Bijective fun v : Fin q → ℝ ↦ A (L.symm (0, v)) := by
  set K := LinearMap.ker (A : E →ₗ[ℝ] Fin q → ℝ)
  obtain ⟨C, hC⟩ := K.exists_isCompl
  have hK : finrank ℝ K = finrank ℝ (Fin p → ℝ) := by
    have h1 : _ + finrank ℝ K = _ := LinearMap.finrank_range_add_finrank_ker (A : E →ₗ[ℝ] Fin q → ℝ)
    rw [LinearMap.range_eq_top.2 hA, finrank_top] at h1
    simp at h1 ⊢
    omega
  let e := LinearEquiv.ofFinrankEq _ _ hK
  let f : E →ₗ[ℝ] (Fin p → ℝ) × (Fin q → ℝ) :=
    ((e : K →ₗ[ℝ] _) ∘ₗ K.projectionOnto C hC).prod (A : E →ₗ[ℝ] Fin q → ℝ)
  have hf : Function.Injective f := by
    refine (injective_iff_map_eq_zero _).2 fun v hv ↦ ?_
    have h1 : e (K.projectionOnto C hC v) = 0 := congrArg Prod.fst hv
    have h2 : v ∈ K := congrArg Prod.snd hv
    have h3 : K.projectionOnto C hC v = 0 := by simpa using h1
    have h4 := Submodule.projectionOnto_apply_left hC ⟨v, h2⟩
    rw [h3] at h4
    exact (congrArg Subtype.val h4).symm
  have hdim : finrank ℝ E = finrank ℝ ((Fin p → ℝ) × (Fin q → ℝ)) := by simp [hE]
  let L := (LinearEquiv.ofInjectiveOfFinrankEq f hf hdim).toContinuousLinearEquiv
  have hAL : ∀ y, A y = (L y).2 := fun y ↦ rfl
  refine ⟨L, ?_⟩
  have : (fun v : Fin q → ℝ ↦ A (L.symm (0, v))) = id := by
    ext1 v; rw [hAL]; simp
  rw [this]
  exact Function.bijective_id

/-- Entries 87, 88, 89. Equivalence of the definitions of a submanifold of dimension `p` of a space of
dimension `p + q`, near a point `x ∈ M`: by a straightening diffeomorphism, by a local equation, as a local
graph, and by a local parametrization. -/
theorem tfae (hk : k ≠ 0) (hE : finrank ℝ E = p + q) (hxM : x ∈ M) :
    List.TFAE [IsSubmanifoldAt k p q M x,
      ∃ g : E → Fin q → ℝ, IsLocalEquation k g M x,
      ∃ (L : E ≃L[ℝ] (Fin p → ℝ) × (Fin q → ℝ)) (h : (Fin p → ℝ) → Fin q → ℝ), IsLocalGraph k L h M x,
      ∃ (φ : (Fin p → ℝ) → E) (a : Fin p → ℝ), IsLocalParametrization k φ a M x] := by
  tfae_have 1 → 2 := IsSubmanifoldAt.exists_isLocalEquation hk
  tfae_have 2 → 3 := by
    rintro ⟨g, hg⟩
    obtain ⟨L, hL⟩ := exists_coordinates hE (fderiv ℝ g x) hg.choose_spec.2.2.2.1
    exact ⟨L, hg.exists_isLocalGraph hk hxM L hL⟩
  tfae_have 3 → 4 := by
    rintro ⟨L, h, H⟩
    exact ⟨_, _, H.isLocalParametrization hk hxM⟩
  tfae_have 4 → 1 := by
    rintro ⟨φ, a, h⟩
    exact h.isSubmanifoldAt hk hE
  tfae_finish

/-- Entry 89. Submanifolds and local equations. -/
theorem isSubmanifoldAt_iff_equation (hk : k ≠ 0) (hE : finrank ℝ E = p + q) (hxM : x ∈ M) :
    IsSubmanifoldAt k p q M x ↔ ∃ g : E → Fin q → ℝ, IsLocalEquation k g M x :=
  (tfae hk hE hxM).out 1 2

/-- Entry 88. Submanifolds and local parametrizations. -/
theorem isSubmanifoldAt_iff_parametrization (hk : k ≠ 0) (hE : finrank ℝ E = p + q) (hxM : x ∈ M) :
    IsSubmanifoldAt k p q M x ↔
      ∃ (φ : (Fin p → ℝ) → E) (a : Fin p → ℝ), IsLocalParametrization k φ a M x :=
  (tfae hk hE hxM).out 1 4

/-- Entry 89. If `g : E → ℝ^q` is `C^k` on the open set `U` and a submersion at every point of
`{y ∈ U | g y = 0}`, this set is a submanifold of codimension `q`. -/
theorem isSubmanifold_of_equation (hk : k ≠ 0) (hE : finrank ℝ E = p + q) {U : Set E} (hU : IsOpen U)
    {g : E → Fin q → ℝ} (hg : ContDiffOn ℝ k g U)
    (hs : ∀ y ∈ U, g y = 0 → Function.Surjective (fderiv ℝ g y)) :
    IsSubmanifold k p q {y ∈ U | g y = 0} := fun x hx ↦
  (isSubmanifoldAt_iff_equation hk hE hx).2 ⟨g, U, hU, hx.1, hg, hs x hx.1 hx.2, fun _ hy ↦ and_iff_right hy⟩

section Coordinates

variable {ι : Type*} [Fintype ι]

/-- Given a splitting `σ` of the coordinates of `ℝ^ι` in two blocks of `p` and `q` coordinates, the
corresponding isomorphism `ℝ^ι ≃ ℝ^p × ℝ^q`, `y ↦ ((y_{σ i})_{i ≤ p}, (y_{σ (p + j)})_{j ≤ q})`. -/
noncomputable def splitCoordinates (σ : Fin p ⊕ Fin q ≃ ι) :
    EuclideanSpace ℝ ι ≃L[ℝ] (Fin p → ℝ) × (Fin q → ℝ) :=
  LinearEquiv.toContinuousLinearEquiv
    { toFun := fun y ↦ (fun i ↦ y (σ (Sum.inl i)), fun j ↦ y (σ (Sum.inr j)))
      invFun := fun z ↦ WithLp.toLp 2 fun i ↦ Sum.elim z.1 z.2 (σ.symm i)
      map_add' := fun _ _ ↦ rfl
      map_smul' := fun _ _ ↦ rfl
      left_inv := fun y ↦ by
        ext i
        obtain ⟨s, rfl⟩ := σ.surjective i
        rcases s with s | s <;> simp
      right_inv := fun z ↦ by ext i <;> simp }

theorem exists_splitCoordinates [DecidableEq ι] (hι : Fintype.card ι = p + q)
    (A : EuclideanSpace ℝ ι →L[ℝ] Fin q → ℝ) (hA : Function.Surjective A) :
    ∃ σ : Fin p ⊕ Fin q ≃ ι,
      Function.Bijective fun v : Fin q → ℝ ↦ A ((splitCoordinates σ).symm (0, v)) := by
  classical
  let b : ι → Fin q → ℝ := fun i ↦ A (EuclideanSpace.single i 1)
  have hrep : ∀ y : EuclideanSpace ℝ ι, A y = ∑ i, y i • b i := fun y ↦ by
    have hy : y = ∑ i, y i • EuclideanSpace.single i (1 : ℝ) := by
      ext j; simp [Finset.sum_apply, Pi.single_apply]
    conv_lhs => rw [hy]
    simp only [map_sum, map_smul, b]
  have hspan : Submodule.span ℝ (range b) = ⊤ := by
    refine eq_top_iff.2 fun v _ ↦ ?_
    obtain ⟨y, rfl⟩ := hA v
    rw [hrep]
    exact Submodule.sum_mem _ fun i _ ↦ Submodule.smul_mem _ _ (Submodule.subset_span ⟨i, rfl⟩)
  obtain ⟨κ, c, hc, hcs, hli⟩ := exists_linearIndependent' ℝ b
  have : Finite κ := Finite.of_injective c hc
  have := Fintype.ofFinite κ
  have hκ : Fintype.card κ = Fintype.card (Fin q) := by
    have B : Basis κ ℝ (Fin q → ℝ) := Basis.mk hli (by rw [hcs, hspan])
    rw [← finrank_eq_card_basis B]; simp
  let e : Fin q ≃ κ := (Fintype.equivOfCardEq hκ).symm
  let τ : Fin q → ι := c ∘ e
  have hτ : Function.Injective τ := hc.comp e.injective
  have hτli : LinearIndependent ℝ (b ∘ τ) := hli.comp e e.injective
  have hcard : Fintype.card (Fin p) = Fintype.card ((range τ)ᶜ : Set ι) := by
    rw [Fintype.card_compl_set, card_range_of_injective hτ, hι]; simp
  let ρ : Fin p ≃ ((range τ)ᶜ : Set ι) := Fintype.equivOfCardEq hcard
  have hσ : Function.Bijective (Sum.elim (fun i ↦ (ρ i : ι)) τ) := by
    constructor
    · refine (Subtype.val_injective.comp ρ.injective).sumElim hτ fun i j h ↦ ?_
      exact (ρ i).2 ⟨j, h.symm⟩
    · intro i
      by_cases hi : i ∈ range τ
      · obtain ⟨j, rfl⟩ := hi; exact ⟨Sum.inr j, rfl⟩
      · exact ⟨Sum.inl (ρ.symm ⟨i, hi⟩), by simp⟩
  refine ⟨Equiv.ofBijective _ hσ, ?_⟩
  set σ := Equiv.ofBijective _ hσ
  have hform : ∀ v : Fin q → ℝ, A ((splitCoordinates σ).symm (0, v)) = ∑ j, v j • b (τ j) := by
    intro v
    rw [hrep, ← σ.sum_comp, Fintype.sum_sum_type]
    have h1 : ∀ s, (splitCoordinates σ).symm (0, v) (σ s) = Sum.elim (0 : Fin p → ℝ) v s := fun s ↦ by
      change Sum.elim (0 : Fin p → ℝ) v (σ.symm (σ s)) = _
      rw [Equiv.symm_apply_apply]
    simp only [h1, Sum.elim_inl, Sum.elim_inr, Pi.zero_apply, zero_smul, Finset.sum_const_zero,
      zero_add]
    rfl
  let B : (Fin q → ℝ) →ₗ[ℝ] (Fin q → ℝ) := Fintype.linearCombination ℝ (b ∘ τ)
  have hB : (fun v : Fin q → ℝ ↦ A ((splitCoordinates σ).symm (0, v))) = B := by
    ext1 v; rw [hform]; rfl
  rw [hB]
  have hBi : Function.Injective B := hτli.fintypeLinearCombination_injective
  exact ⟨hBi, LinearMap.injective_iff_surjective.1 hBi⟩

/-- Entry 87. A submanifold of `ℝ^n` is locally a graph over a coordinate subspace: near `x ∈ M`, after
a choice `σ` of `p` coordinates (the variables `u`) and of the `q = n - p` other ones (the variables `v`),
`M` is the graph `v = h u` of a `C^k` function. Conversely a set with this property is a submanifold
near `x`. -/
theorem isSubmanifoldAt_iff_graph (hk : k ≠ 0) (hι : Fintype.card ι = p + q)
    {M : Set (EuclideanSpace ℝ ι)} {x : EuclideanSpace ℝ ι} (hxM : x ∈ M) :
    IsSubmanifoldAt k p q M x ↔ ∃ (σ : Fin p ⊕ Fin q ≃ ι) (h : (Fin p → ℝ) → Fin q → ℝ),
      IsLocalGraph k (splitCoordinates σ) h M x := by
  classical
  have hE : finrank ℝ (EuclideanSpace ℝ ι) = p + q := by simp [hι]
  constructor
  · intro h
    obtain ⟨g, hg⟩ := h.exists_isLocalEquation hk
    obtain ⟨σ, hσ⟩ := exists_splitCoordinates hι (fderiv ℝ g x) hg.choose_spec.2.2.2.1
    exact ⟨σ, hg.exists_isLocalGraph hk hxM _ hσ⟩
  · rintro ⟨σ, h, H⟩
    exact (isSubmanifoldAt_iff_parametrization hk hE hxM).2 ⟨_, _, H.isLocalParametrization hk hxM⟩

end Coordinates

/-! ### Tangent space -/

/-- Entry 90. The tangent space of `M` at `x`: the set of velocities `γ'(0)` of the `C^1` curves `γ`
drawn on `M` with `γ 0 = x`. -/
def tangentSpace (M : Set E) (x : E) : Set E :=
  {v | ∃ γ : ℝ → E, ContDiffAt ℝ 1 γ 0 ∧ γ 0 = x ∧ (∀ᶠ t in 𝓝 0, γ t ∈ M) ∧ deriv γ 0 = v}

omit [FiniteDimensional ℝ E] in
theorem IsLocalEquation.tangentSpace_subset (hk : k ≠ 0) {g : E → Fin q → ℝ}
    (h : IsLocalEquation k g M x) : tangentSpace M x ⊆ LinearMap.ker (fderiv ℝ g x : E →ₗ[ℝ] Fin q → ℝ) := by
  obtain ⟨U, hU, hxU, hg, -, hM⟩ := h
  rintro v ⟨γ, hγ, hγ0, hγM, rfl⟩
  have hdg := ((hg.contDiffAt (hU.mem_nhds hxU)).differentiableAt hk).hasFDerivAt
  have hdγ := (hγ.differentiableAt one_ne_zero).hasDerivAt
  rw [← hγ0] at hdg
  have h1 := hdg.comp_hasDerivAt (0 : ℝ) hdγ
  have h2 : g ∘ γ =ᶠ[𝓝 0] fun _ ↦ 0 := by
    have hU' : ∀ᶠ t in 𝓝 (0 : ℝ), γ t ∈ U :=
      hγ.continuousAt.eventually_mem (hU.mem_nhds (by rwa [hγ0]))
    filter_upwards [hγM, hU'] with t h3 h4 using (hM _ h4).1 h3
  have h3 := h1.unique ((hasDerivAt_const (0 : ℝ) (0 : Fin q → ℝ)).congr_of_eventuallyEq h2)
  rw [hγ0] at h3
  exact h3

omit [FiniteDimensional ℝ E] in
theorem IsLocalParametrization.subset_tangentSpace (hk : k ≠ 0) {φ : (Fin p → ℝ) → E}
    {a : Fin p → ℝ} (h : IsLocalParametrization k φ a M x) :
    (LinearMap.range (fderiv ℝ φ a : (Fin p → ℝ) →ₗ[ℝ] E) : Set E) ⊆ tangentSpace M x := by
  obtain ⟨W, hW, haW, hax, hφ, -, U, hU, hxU, hWU, -⟩ := h
  rintro _ ⟨w, rfl⟩
  have hc := hφ.contDiffAt (hW.mem_nhds haW)
  have hl : HasDerivAt (fun t : ℝ ↦ a + t • w) w 0 := by
    simpa using ((hasDerivAt_id (0 : ℝ)).smul_const w).const_add a
  have ha0 : a + (0 : ℝ) • w = a := by simp
  have hlc : ContDiffAt ℝ 1 (fun t : ℝ ↦ a + t • w) 0 := by fun_prop
  refine ⟨fun t ↦ φ (a + t • w), ?_, by simp [hax], ?_, ?_⟩
  · refine ContDiffAt.comp (0 : ℝ) (g := φ) ?_ hlc
    rw [ha0]; exact hc.of_le (ENat.one_le_iff_ne_zero_withTop.2 hk)
  · have : ∀ᶠ t in 𝓝 (0 : ℝ), a + t • w ∈ W :=
      hlc.continuousAt.eventually_mem (hW.mem_nhds (by rwa [ha0]))
    filter_upwards [this] with t ht
    exact (hWU ▸ ⟨_, ht, rfl⟩ : φ (a + t • w) ∈ M ∩ U).1
  · have h1 := (hc.differentiableAt hk).hasFDerivAt
    rw [← ha0] at h1
    have h2 := (h1.comp_hasDerivAt (0 : ℝ) hl).deriv
    rw [ha0] at h2
    exact h2

theorem range_eq_ker (hk : k ≠ 0) (hE : finrank ℝ E = p + q) {g : E → Fin q → ℝ}
    (hg : IsLocalEquation k g M x) {φ : (Fin p → ℝ) → E} {a : Fin p → ℝ}
    (hφ : IsLocalParametrization k φ a M x) :
    LinearMap.range (fderiv ℝ φ a : (Fin p → ℝ) →ₗ[ℝ] E) =
      LinearMap.ker (fderiv ℝ g x : E →ₗ[ℝ] Fin q → ℝ) := by
  refine Submodule.eq_of_le_of_finrank_eq
    ((hφ.subset_tangentSpace hk).trans (hg.tangentSpace_subset hk)) ?_
  have h1 := LinearMap.finrank_range_add_finrank_ker (fderiv ℝ g x : E →ₗ[ℝ] Fin q → ℝ)
  rw [LinearMap.range_eq_top.2 hg.choose_spec.2.2.2.1, finrank_top] at h1
  have h2 := LinearMap.finrank_range_of_inj (f := (fderiv ℝ φ a : (Fin p → ℝ) →ₗ[ℝ] E))
    hφ.choose_spec.2.2.2.2.1
  simp at h1 h2 ⊢
  omega

/-- Entry 90. If `g = 0` is a local equation of the submanifold `M` at `x`, then `T_x M = ker dg_x`. -/
theorem IsLocalEquation.tangentSpace_eq_ker (hk : k ≠ 0) (hE : finrank ℝ E = p + q)
    {g : E → Fin q → ℝ} (h : IsLocalEquation k g M x) (hxM : x ∈ M) :
    tangentSpace M x = LinearMap.ker (fderiv ℝ g x : E →ₗ[ℝ] Fin q → ℝ) := by
  obtain ⟨φ, a, hφ⟩ := (isSubmanifoldAt_iff_parametrization hk hE hxM).1
    ((isSubmanifoldAt_iff_equation hk hE hxM).2 ⟨g, h⟩)
  refine (h.tangentSpace_subset hk).antisymm ?_
  rw [← range_eq_ker hk hE h hφ]
  exact hφ.subset_tangentSpace hk

/-- Entry 90. If `φ` is a local parametrization of `M` at `x = φ a`, then `T_x M` is the image of
`dφ_a`. -/
theorem IsLocalParametrization.tangentSpace_eq_range (hk : k ≠ 0) (hE : finrank ℝ E = p + q)
    {φ : (Fin p → ℝ) → E} {a : Fin p → ℝ} (h : IsLocalParametrization k φ a M x) :
    tangentSpace M x = LinearMap.range (fderiv ℝ φ a : (Fin p → ℝ) →ₗ[ℝ] E) := by
  obtain ⟨g, hg⟩ := (h.isSubmanifoldAt hk hE).exists_isLocalEquation hk
  rw [range_eq_ker hk hE hg h]
  refine (hg.tangentSpace_subset hk).antisymm ?_
  rw [← range_eq_ker hk hE hg h]
  exact h.subset_tangentSpace hk

omit [FiniteDimensional ℝ E] in
/-- A graph `v = h u` has the local equation `v - h u = 0`. -/
theorem IsLocalGraph.isLocalEquation (hk : k ≠ 0) {L : E ≃L[ℝ] (Fin p → ℝ) × (Fin q → ℝ)}
    {h : (Fin p → ℝ) → Fin q → ℝ} (H : IsLocalGraph k L h M x) :
    IsLocalEquation k (fun y ↦ (L y).2 - h (L y).1) M x ∧
      ∀ v, fderiv ℝ (fun y ↦ (L y).2 - h (L y).1) x v = (L v).2 - fderiv ℝ h (L x).1 (L v).1 := by
  obtain ⟨A, B, hA, hB, hxA, hxB, hh, hAB, hM⟩ := H
  have hdh := ((hh.contDiffAt (hA.mem_nhds hxA)).differentiableAt hk).hasFDerivAt
  let L' : E →L[ℝ] (Fin p → ℝ) × (Fin q → ℝ) := L
  have hd : ∀ v, fderiv ℝ (fun y ↦ (L y).2 - h (L y).1) x v =
      (L v).2 - fderiv ℝ h (L x).1 (L v).1 := fun v ↦ by
    have h1 := ((ContinuousLinearMap.snd ℝ _ _).comp L').hasFDerivAt (x := x)
    have h2 := HasFDerivAt.comp (g := h) x hdh
      (((ContinuousLinearMap.fst ℝ _ _).comp L').hasFDerivAt (x := x))
    have h3 := (h1.sub h2).fderiv
    exact DFunLike.congr_fun h3 v
  refine ⟨⟨L ⁻¹' (A ×ˢ B), (hA.prod hB).preimage L.continuous, ⟨hxA, hxB⟩, ?_, fun v ↦ ?_, ?_⟩, hd⟩
  · exact (contDiff_snd.comp L.contDiff).contDiffOn.sub
      (hh.comp (contDiff_fst.comp L.contDiff).contDiffOn fun y hy ↦ hy.1)
  · exact ⟨L.symm (0, v), by rw [hd]; simp⟩
  · intro y hy
    rw [hM y hy.1 hy.2, sub_eq_zero]

/-- Entry 90. The tangent space of a graph `v = h u` is the graph of the differential of `h`. -/
theorem IsLocalGraph.tangentSpace_eq (hk : k ≠ 0) {L : E ≃L[ℝ] (Fin p → ℝ) × (Fin q → ℝ)}
    {h : (Fin p → ℝ) → Fin q → ℝ} (H : IsLocalGraph k L h M x) (hxM : x ∈ M) :
    tangentSpace M x = {v | (L v).2 = fderiv ℝ h (L x).1 (L v).1} := by
  have hE : finrank ℝ E = p + q := by rw [L.toLinearEquiv.finrank_eq]; simp
  rw [(H.isLocalEquation hk).1.tangentSpace_eq_ker hk hE hxM]
  ext v
  change fderiv ℝ (fun y ↦ (L y).2 - h (L y).1) x v = 0 ↔ _
  rw [(H.isLocalEquation hk).2, sub_eq_zero]
  rfl

/-- Entry 90. The tangent space at a point of a submanifold of dimension `p` is a linear subspace of
dimension `p`. -/
theorem IsSubmanifoldAt.exists_tangentSpace_eq (hk : k ≠ 0) (hE : finrank ℝ E = p + q)
    (h : IsSubmanifoldAt k p q M x) (hxM : x ∈ M) :
    ∃ T : Submodule ℝ E, tangentSpace M x = T ∧ finrank ℝ T = p := by
  obtain ⟨φ, a, hφ⟩ := (isSubmanifoldAt_iff_parametrization hk hE hxM).1 h
  refine ⟨_, hφ.tangentSpace_eq_range hk hE, ?_⟩
  rw [LinearMap.finrank_range_of_inj (f := (fderiv ℝ φ a : (Fin p → ℝ) →ₗ[ℝ] E))
    hφ.choose_spec.2.2.2.2.1]
  simp

end Undergrad.Submanifold
