import Mathlib

/-! # Affine geometry: equations of subspaces, affine properties, homotheties and translations,
transformations fixing a basis of directions (entries 28-31) -/

open Module
open scoped Affine

namespace Undergrad.AffineGeometry

variable {K V P : Type*} [Field K] [AddCommGroup V] [Module K V] [AddTorsor V P]

/-! ## Equations of affine subspaces -/

/-- The common zero set of a family of affine forms, as an affine subspace. -/
def solutionSet {ι : Type*} (f : ι → P →ᵃ[K] K) : AffineSubspace K P where
  carrier := {p | ∀ i, f i p = 0}
  smul_vsub_vadd_mem' c p₁ p₂ p₃ h₁ h₂ h₃ i := by
    simp [h₁ i, h₂ i, h₃ i]

theorem mem_solutionSet {ι : Type*} (f : ι → P →ᵃ[K] K) (p : P) :
    p ∈ solutionSet f ↔ ∀ i, f i p = 0 := Iff.rfl

theorem exists_linear_equations [FiniteDimensional K V] (W : Submodule K V)
    (r : ℕ) (hr : finrank K W + r = finrank K V) :
    ∃ φ : Fin r → Dual K V, LinearIndependent K φ ∧ ∀ v, v ∈ W ↔ ∀ i, φ i v = 0 := by
  have h1 : finrank K (V ⧸ W) = r := by
    have := W.finrank_quotient_add_finrank
    omega
  let c : Basis (Fin r) K (V ⧸ W) := finBasisOfFinrankEq K _ h1
  refine ⟨fun i => (c.coord i).comp W.mkQ, ?_, fun v => ?_⟩
  · have h2 : LinearIndependent K c.coord := by
      rw [← c.coe_dualBasis]; exact c.dualBasis.linearIndependent
    exact h2.map' W.mkQ.dualMap
      (LinearMap.ker_eq_bot.2 (LinearMap.dualMap_injective_of_surjective W.mkQ_surjective))
  · rw [← Submodule.Quotient.mk_eq_zero, ← c.forall_coord_eq_zero_iff]
    rfl

/-- **Entry 28, equations of an affine subspace.** Let `P` be a finite-dimensional affine space and
`S` a nonempty affine subspace of codimension `r`. Then `S` is the set of common zeros of `r` affine
forms with linearly independent linear parts. -/
theorem exists_equations [FiniteDimensional K V] (S : AffineSubspace K P) (hS : (S : Set P).Nonempty)
    (r : ℕ) (hr : finrank K S.direction + r = finrank K V) :
    ∃ f : Fin r → P →ᵃ[K] K, LinearIndependent K (fun i => (f i).linear) ∧
      ∀ p, p ∈ S ↔ ∀ i, f i p = 0 := by
  obtain ⟨p₀, hp₀⟩ := hS
  obtain ⟨φ, hφ, h⟩ := exists_linear_equations S.direction r hr
  refine ⟨fun i => (φ i).toAffineMap.comp (AffineEquiv.vaddConst K p₀).symm.toAffineMap, ?_,
    fun p => ?_⟩
  · have h3 : (fun i => ((φ i).toAffineMap.comp
        (AffineEquiv.vaddConst K p₀).symm.toAffineMap).linear) = φ := by
      funext i; ext v; simp
    rw [h3]; exact hφ
  · rw [← AffineSubspace.vsub_right_mem_direction_iff_mem hp₀]
    exact h _

/-- **Entry 28, converse.** `r` affine equations whose linear parts are linearly independent are
compatible, and define an affine subspace of codimension `r`. -/
theorem finrank_solutionSet [FiniteDimensional K V] {r : ℕ} (f : Fin r → P →ᵃ[K] K)
    (hf : LinearIndependent K (fun i => (f i).linear)) :
    (solutionSet f : Set P).Nonempty ∧
      finrank K (solutionSet f).direction + r = finrank K V := by
  let L : V →ₗ[K] (Fin r → K) := LinearMap.pi fun i => (f i).linear
  have hk : LinearMap.ker L = (Submodule.span K (Set.range fun i => (f i).linear)).dualCoannihilator := by
    ext x
    rw [Submodule.mem_dualCoannihilator, LinearMap.mem_ker]
    constructor
    · intro h φ hφ
      induction hφ using Submodule.span_induction with
      | mem y hy => obtain ⟨i, rfl⟩ := hy; exact congrFun h i
      | zero => simp
      | add y z _ _ hy hz => simp [hy, hz]
      | smul c y _ hy => simp [hy]
    · intro h; funext i; exact h _ (Submodule.subset_span ⟨i, rfl⟩)
  have h1 : finrank K (LinearMap.ker L) + r = finrank K V := by
    have h2 := Subspace.finrank_add_finrank_dualCoannihilator_eq
      (Submodule.span K (Set.range fun i => (f i).linear))
    rw [← hk, finrank_span_eq_card hf, Fintype.card_fin] at h2
    omega
  have hsurj : Function.Surjective L := by
    rw [← LinearMap.range_eq_top]
    apply Submodule.eq_top_of_finrank_eq
    have := L.finrank_range_add_finrank_ker
    rw [finrank_fin_fun]; omega
  obtain ⟨q⟩ := (inferInstance : Nonempty P)
  obtain ⟨v, hv⟩ := hsurj fun i => -f i q
  have hp : v +ᵥ q ∈ solutionSet f := fun i => by
    rw [AffineMap.map_vadd, show (f i).linear v = -f i q from congrFun hv i]; simp
  refine ⟨⟨_, hp⟩, ?_⟩
  have h3 : (solutionSet f).direction = LinearMap.ker L := by
    ext x
    rw [← AffineSubspace.vadd_mem_iff_mem_direction x hp, mem_solutionSet, LinearMap.mem_ker]
    constructor
    · intro h; funext i
      have := h i
      rwa [AffineMap.map_vadd, hp i, vadd_eq_add, add_zero] at this
    · intro h i
      rw [AffineMap.map_vadd, hp i, show (f i).linear x = 0 from congrFun h i]; simp
  rw [h3, h1]

/-! ## Affine properties -/

/-- A property of figures (families of points indexed by `ι`) is *affine* if it is invariant under all
affine automorphisms of the space. -/
def IsAffineProperty (K : Type*) {V P : Type*} [Field K] [AddCommGroup V] [Module K V]
    [AddTorsor V P] {ι : Type*} (Φ : (ι → P) → Prop) : Prop :=
  ∀ (e : P ≃ᵃ[K] P) (p : ι → P), Φ (fun i => e (p i)) ↔ Φ p

/-- To prove that a property is affine it is enough to prove that it is preserved in one direction. -/
theorem isAffineProperty_of_imp {ι : Type*} {Φ : (ι → P) → Prop}
    (h : ∀ (e : P ≃ᵃ[K] P) (p : ι → P), Φ p → Φ (fun i => e (p i))) : IsAffineProperty K Φ :=
  fun e p => ⟨fun h1 => by simpa using h e.symm _ h1, h e p⟩

/-- Affine maps send collinear points to collinear points. -/
theorem collinear_image {V' P' : Type*} [AddCommGroup V'] [Module K V'] [AddTorsor V' P']
    (f : P →ᵃ[K] P') {s : Set P} (h : Collinear K s) : Collinear K (f '' s) := by
  rcases s.eq_empty_or_nonempty with rfl | ⟨p₀, hp₀⟩
  · simpa using collinear_empty K P'
  · obtain ⟨v, hv⟩ := (collinear_iff_of_mem hp₀).1 h
    refine (collinear_iff_of_mem (Set.mem_image_of_mem f hp₀)).2 ⟨f.linear v, ?_⟩
    rintro _ ⟨p, hp, rfl⟩
    obtain ⟨r, rfl⟩ := hv p hp
    exact ⟨r, by simp⟩

/-- Affine maps send parallel subspaces to parallel subspaces. -/
theorem parallel_map {V' P' : Type*} [AddCommGroup V'] [Module K V'] [AddTorsor V' P']
    (f : P →ᵃ[K] P') {s₁ s₂ : AffineSubspace K P} (h : s₁ ∥ s₂) : s₁.map f ∥ s₂.map f := by
  obtain ⟨v, rfl⟩ := h
  refine ⟨f.linear v, ?_⟩
  rw [AffineSubspace.map_map, AffineSubspace.map_map]
  congr 1
  ext p; simp

/-- **Entry 29, affine properties.** Collinearity of a figure, affine independence, being the
barycentre of given points with given weights, being the midpoint, and parallelism of two lines
`(p 0 p 1)`, `(p 2 p 3)` are affine properties. -/
theorem examples_affine {ι : Type*} :
    IsAffineProperty K (fun p : ι → P => Collinear K (Set.range p)) ∧
    IsAffineProperty K (fun p : ι → P => AffineIndependent K p) ∧
    (∀ (s : Finset ι) (w : ι → K), ∑ i ∈ s, w i = 1 →
      IsAffineProperty K (fun p : Option ι → P =>
        p none = s.affineCombination K (fun i => p (some i)) w)) ∧
    (∀ [Invertible (2 : K)], IsAffineProperty K (fun p : Fin 3 → P => p 2 = midpoint K (p 0) (p 1))) ∧
    IsAffineProperty K (fun p : Fin 4 → P =>
      affineSpan K {p 0, p 1} ∥ affineSpan K {p 2, p 3}) := by
  refine ⟨isAffineProperty_of_imp fun e p h => ?_, isAffineProperty_of_imp fun e p h => ?_,
    fun s w hw => isAffineProperty_of_imp fun e p h => ?_, fun {_} => isAffineProperty_of_imp fun e p h => ?_,
    isAffineProperty_of_imp fun e p h => ?_⟩
  · have := collinear_image e.toAffineMap h
    rwa [← Set.range_comp] at this
  · exact h.map' e.toAffineMap e.injective
  · dsimp only at h ⊢
    rw [h]
    exact s.map_affineCombination _ w hw e.toAffineMap
  · dsimp only at h ⊢
    rw [h]; exact e.toAffineMap.map_midpoint _ _
  · have := parallel_map e.toAffineMap h
    simpa [AffineSubspace.map_span, Set.image_pair] using this

/-- **Entry 29, principle of affine geometry.** If an affine property holds for one affine frame (for
instance one nondegenerate triangle of the plane), it holds for all affine frames. So an affine statement
about a triangle may be proved for a well chosen triangle only. -/
theorem IsAffineProperty.of_affineBasis {ι : Type*} [Finite ι] {Φ : (ι → P) → Prop}
    (hΦ : IsAffineProperty K Φ) (b b' : AffineBasis ι K P) (h : Φ b) : Φ b' := by
  classical
  obtain ⟨i⟩ := b.nonempty
  let L : V ≃ₗ[K] V := (b.basisOf i).equiv (b'.basisOf i) (Equiv.refl _)
  let e : P ≃ᵃ[K] P := ((AffineEquiv.vaddConst K (b i)).symm.trans L.toAffineEquiv).trans
    (AffineEquiv.vaddConst K (b' i))
  have he : ∀ j, e (b j) = b' j := by
    intro j
    change L (b j -ᵥ b i) +ᵥ b' i = b' j
    by_cases hj : j = i
    · subst hj; simp
    · have h1 : b j -ᵥ b i = b.basisOf i ⟨j, hj⟩ := by simp
      rw [h1, Basis.equiv_apply]; simp
  have := (hΦ e b).2 h
  simpa only [he] using this

/-! ## The group generated by homotheties and translations -/

/-- The affine automorphism with linear part `L` fixing the point `O`. -/
def atPoint (O : P) : (V ≃ₗ[K] V) →* (P ≃ᵃ[K] P) where
  toFun L := ((AffineEquiv.vaddConst K O).symm.trans L.toAffineEquiv).trans (AffineEquiv.vaddConst K O)
  map_one' := by ext p; simp
  map_mul' L M := by ext p; simp

@[simp] theorem atPoint_apply (O : P) (L : V ≃ₗ[K] V) (p : P) :
    atPoint O L p = L (p -ᵥ O) +ᵥ O := rfl

/-- Every affine automorphism is a translation after an automorphism fixing a given point. -/
theorem eq_translation_mul (e : P ≃ᵃ[K] P) (O : P) :
    e = AffineEquiv.constVAdd K P (e O -ᵥ O) * atPoint O e.linear := by
  ext p
  change e p = (e O -ᵥ O) +ᵥ (e.linear (p -ᵥ O) +ᵥ O)
  rw [vadd_vadd, add_comm, ← vadd_vadd, vsub_vadd, ← AffineEquiv.map_vadd, vsub_vadd]

/-- The set of homotheties (of nonzero ratio, any centre) and translations. -/
def homothetiesAndTranslations (K P : Type*) {V : Type*} [Field K] [AddCommGroup V] [Module K V]
    [AddTorsor V P] : Set (P ≃ᵃ[K] P) :=
  {e | (∃ (c : P) (t : Kˣ), e = AffineEquiv.homothetyUnitsMulHom c t) ∨
    ∃ v : V, e = AffineEquiv.constVAdd K P v}

/-- **Entry 30, the group generated by homotheties and translations.** An affine automorphism `e`
belongs to the group generated by homotheties and translations iff its linear part is a scalar `t ≠ 0`,
iff it is itself a homothety or a translation. -/
theorem mem_closure_homotheties_translations (e : P ≃ᵃ[K] P) :
    (e ∈ Subgroup.closure (homothetiesAndTranslations K P) ↔
      ∃ t : Kˣ, ∀ v, e.linear v = (t : K) • v) ∧
    (e ∈ Subgroup.closure (homothetiesAndTranslations K P) ↔
      e ∈ homothetiesAndTranslations K P) := by
  have h1 : e ∈ Subgroup.closure (homothetiesAndTranslations K P) →
      ∃ t : Kˣ, ∀ v, e.linear v = (t : K) • v := by
    intro h
    induction h using Subgroup.closure_induction with
    | mem x hx =>
      rcases hx with ⟨c, t, rfl⟩ | ⟨v, rfl⟩
      · refine ⟨t, fun v => ?_⟩
        have h2 := (AffineEquiv.homothetyUnitsMulHom c t).map_vadd c v
        simp only [AffineEquiv.coe_homothetyUnitsMulHom_apply, AffineMap.homothety_apply,
          vadd_vsub, vsub_self, smul_zero, zero_vadd] at h2
        exact (vadd_right_cancel c h2).symm
      · exact ⟨1, fun w => by simp⟩
    | one => exact ⟨1, fun v => by simp; rfl⟩
    | mul x y _ _ hx hy =>
      obtain ⟨s, hs⟩ := hx
      obtain ⟨t, ht⟩ := hy
      refine ⟨s * t, fun v => ?_⟩
      change x.linear (y.linear v) = _
      rw [ht, hs, Units.val_mul, mul_smul]
    | inv x _ hx =>
      obtain ⟨t, ht⟩ := hx
      refine ⟨t⁻¹, fun v => ?_⟩
      change x.linear.symm v = _
      rw [LinearEquiv.symm_apply_eq, ht, smul_smul, Units.mul_inv, one_smul]
  have h2 : (∃ t : Kˣ, ∀ v, e.linear v = (t : K) • v) → e ∈ homothetiesAndTranslations K P := by
    rintro ⟨t, ht⟩
    obtain ⟨O⟩ := (inferInstance : Nonempty P)
    by_cases h1t : t = 1
    · refine .inr ⟨e O -ᵥ O, ?_⟩
      ext p
      have := e.map_vadd O (p -ᵥ O)
      rw [vsub_vadd, ht, h1t, Units.val_one, one_smul] at this
      rw [this, AffineEquiv.constVAdd_apply]
      nth_rw 2 [← vsub_vadd p O]
      rw [vadd_vadd, add_comm, ← vadd_vadd, vsub_vadd]
    · have h0 : (1 - t : K) ≠ 0 := by
        rw [sub_ne_zero]; exact fun h => h1t (Units.ext h.symm)
      refine .inl ⟨(1 - t : K)⁻¹ • (e O -ᵥ O) +ᵥ O, t, ?_⟩
      ext p
      have := e.map_vadd O (p -ᵥ O)
      rw [vsub_vadd, ht] at this
      rw [AffineEquiv.coe_homothetyUnitsMulHom_apply, AffineMap.homothety_apply, this,
        ← vsub_vadd (e O) O, vadd_vadd, vadd_vadd]
      congr 1
      set w := e O -ᵥ O
      have h3 : w = (1 - t : K)⁻¹ • w - (t : K) • (1 - t : K)⁻¹ • w := by
        conv_lhs => rw [← one_smul K w, ← mul_inv_cancel₀ h0, mul_smul, sub_smul, one_smul]
      have h4 : (e O -ᵥ O) +ᵥ O = w +ᵥ O := rfl
      rw [vsub_vadd_eq_vsub_sub, smul_sub]
      simp only [h4, vadd_vsub]
      conv_lhs => rw [h3]
      abel
  exact ⟨⟨h1, fun h => Subgroup.subset_closure (h2 h)⟩,
    ⟨fun h => h2 (h1 h), fun h => Subgroup.subset_closure h⟩⟩

/-! ## Transformations fixing a basis of directions -/

variable {ι : Type*} [Fintype ι] [DecidableEq ι] (b : Basis ι K V)

/-- The linear automorphism with diagonal matrix `a` in the basis `b`. -/
noncomputable def diagLin : (ι → Kˣ) →* (V ≃ₗ[K] V) where
  toFun a := b.equiv (b.unitsSMul a) (Equiv.refl _)
  map_one' := by
    apply LinearEquiv.toLinearMap_injective
    refine b.ext fun i => ?_
    simp [Basis.unitsSMul_apply]
  map_mul' a a' := by
    apply LinearEquiv.toLinearMap_injective
    refine b.ext fun i => ?_
    simp [Basis.unitsSMul_apply, mul_smul, Units.smul_def, smul_comm (a i : K)]

theorem diagLin_basis (a : ι → Kˣ) (i : ι) : diagLin b a (b i) = (a i : K) • b i := by
  simp [diagLin, Basis.unitsSMul_apply, Units.smul_def]

theorem diagLin_repr (a : ι → Kˣ) (v : V) (i : ι) :
    b.repr (diagLin b a v) i = a i * b.repr v i := by
  conv_lhs => rw [← b.sum_repr v]
  simp only [map_sum, map_smul, diagLin_basis, Finsupp.coe_finsetSum, Finset.sum_apply,
    Finsupp.smul_apply, b.repr_self, smul_eq_mul]
  rw [Finset.sum_eq_single i]
  · simp [mul_comm]
  · intro j _ hj; simp [Finsupp.single_eq_of_ne' hj]
  · simp

/-- The *affinity* of direction `b i` and ratio `k` whose axis is the hyperplane through `O` spanned
by the other basis vectors; see `affinity_apply`. -/
noncomputable def affinity (O : P) (i : ι) (k : Kˣ) : P ≃ᵃ[K] P :=
  atPoint O (diagLin b (Pi.mulSingle i k))

/-- The affinity multiplies the `i`-th coordinate in the frame `(O, b)` by `k` and keeps the others. -/
theorem affinity_apply (O : P) (i : ι) (k : Kˣ) (p : P) (j : ι) :
    b.repr (affinity b O i k p -ᵥ O) j =
      if j = i then k * b.repr (p -ᵥ O) j else b.repr (p -ᵥ O) j := by
  rw [affinity, atPoint_apply, vadd_vsub, diagLin_repr]
  by_cases h : j = i
  · subst h; simp
  · simp [h]

/-- **Entry 31, transformations fixing a basis of directions.** Let `b` be a basis of the direction of
the affine space `P`, `O` a point, `e` an affine automorphism. The following are equivalent:
1. `e` maps every line directed by a basis vector to a parallel line;
2. every basis vector is an eigenvector of the linear part;
3. in the frame `(O, b)`, `e` has the form `x_i ↦ a_i x_i + t_i` with all `a_i ≠ 0`;
4. `e` is in the group generated by translations and affinities in the directions `b i`. -/
theorem fixes_directions_tfae (O : P) (e : P ≃ᵃ[K] P) :
    List.TFAE [
      ∀ i p, (AffineSubspace.mk' p (K ∙ b i)).map e.toAffineMap ∥ AffineSubspace.mk' p (K ∙ b i),
      ∃ a : ι → Kˣ, ∀ i, e.linear (b i) = (a i : K) • b i,
      ∃ (a : ι → Kˣ) (t : ι → K), ∀ p i, b.repr (e p -ᵥ O) i = a i * b.repr (p -ᵥ O) i + t i,
      e ∈ Subgroup.closure ({g | ∃ v : V, g = AffineEquiv.constVAdd K P v} ∪
        {g | ∃ i k, g = affinity b O i k})] := by
  have hpar : ∀ i p, (AffineSubspace.mk' p (K ∙ b i)).map e.toAffineMap ∥
      AffineSubspace.mk' p (K ∙ b i) ↔ (K ∙ e.linear (b i)) = K ∙ b i := by
    intro i p
    have h0 : (e.toAffineMap.linear) (b i) = e.linear (b i) := rfl
    rw [AffineSubspace.parallel_iff_direction_eq_and_eq_bot_iff_eq_bot, AffineSubspace.map_direction,
      AffineSubspace.direction_mk', Submodule.map_span, Set.image_singleton, h0]
    refine and_iff_left ?_
    have h1 : AffineSubspace.mk' p (K ∙ b i) ≠ ⊥ := by
      rw [← AffineSubspace.nonempty_iff_ne_bot]; exact AffineSubspace.mk'_nonempty _ _
    rw [AffineSubspace.map_eq_bot_iff]
  tfae_have 1 → 2 := by
    intro h
    have h1 : ∀ i, ∃ a : Kˣ, e.linear (b i) = (a : K) • b i := by
      intro i
      have h2 := (hpar i O).1 (h i O)
      have h3 : e.linear (b i) ∈ K ∙ b i := h2 ▸ Submodule.mem_span_singleton_self _
      obtain ⟨c, hc⟩ := Submodule.mem_span_singleton.1 h3
      refine ⟨Units.mk0 c ?_, hc.symm⟩
      rintro rfl
      rw [zero_smul] at hc
      exact b.ne_zero i (e.linear.map_eq_zero_iff.1 hc.symm)
    choose a ha using h1
    exact ⟨a, ha⟩
  tfae_have 2 → 1 := by
    rintro ⟨a, ha⟩ i p
    rw [hpar, ha]
    exact Submodule.span_singleton_smul_eq (a i).isUnit _
  have hlin : ∀ a : ι → Kˣ, (∀ i, e.linear (b i) = (a i : K) • b i) → e.linear = diagLin b a := by
    intro a ha
    apply LinearEquiv.toLinearMap_injective
    exact b.ext fun i => by simp [ha, diagLin_basis]
  tfae_have 2 → 3 := by
    rintro ⟨a, ha⟩
    refine ⟨a, fun i => b.repr (e O -ᵥ O) i, fun p i => ?_⟩
    have h1 : e p -ᵥ O = e.linear (p -ᵥ O) + (e O -ᵥ O) := by
      rw [← vsub_add_vsub_cancel (e p) (e O) O]
      congr 1
      exact (e.toAffineMap.linearMap_vsub p O).symm
    rw [h1, map_add, Finsupp.add_apply, hlin a ha, diagLin_repr]
  tfae_have 3 → 2 := by
    rintro ⟨a, t, h⟩
    refine ⟨a, fun i => b.repr.injective (Finsupp.ext fun j => ?_)⟩
    have h1 : e.linear (b i) = (e (b i +ᵥ O) -ᵥ O) - (e O -ᵥ O) := by
      rw [vsub_sub_vsub_cancel_right, AffineEquiv.map_vadd, vadd_vsub]
    rw [h1, map_sub, Finsupp.sub_apply, h, h, vadd_vsub, vsub_self, map_zero, map_smul,
      Finsupp.smul_apply, b.repr_self]
    by_cases hij : i = j
    · subst hij; simp
    · simp [Finsupp.single_eq_of_ne' hij]
  tfae_have 2 → 4 := by
    rintro ⟨a, ha⟩
    rw [eq_translation_mul e O, hlin a ha]
    refine mul_mem (Subgroup.subset_closure (.inl ⟨_, rfl⟩)) ?_
    set G := Subgroup.closure ({g : P ≃ᵃ[K] P | ∃ v : V, g = AffineEquiv.constVAdd K P v} ∪
        {g | ∃ i k, g = affinity b O i k})
    have h1 : a ∈ G.comap ((atPoint O).comp (diagLin b)) := by
      rw [← Finset.univ_prod_mulSingle a]
      refine Subgroup.prod_mem _ fun i _ => ?_
      exact Subgroup.subset_closure (.inr ⟨i, a i, rfl⟩)
    exact h1
  tfae_have 4 → 2 := by
    intro h
    clear * - h b O
    induction h using Subgroup.closure_induction with
    | mem x hx =>
      rcases hx with ⟨v, rfl⟩ | ⟨i, k, rfl⟩
      · exact ⟨1, fun i => by simp⟩
      · exact ⟨Pi.mulSingle i k, fun j => diagLin_basis b _ j⟩
    | one => exact ⟨1, fun i => by simp; rfl⟩
    | mul x y _ _ hx hy =>
      obtain ⟨s, hs⟩ := hx
      obtain ⟨t, ht⟩ := hy
      refine ⟨s * t, fun i => ?_⟩
      change x.linear (y.linear (b i)) = _
      rw [ht, map_smul, hs, smul_smul, Pi.mul_apply, Units.val_mul, mul_comm]
    | inv x _ hx =>
      obtain ⟨t, ht⟩ := hx
      refine ⟨t⁻¹, fun i => ?_⟩
      change x.linear.symm (b i) = _
      rw [LinearEquiv.symm_apply_eq, map_smul, ht, smul_smul, Pi.inv_apply, Units.inv_mul, one_smul]
  tfae_finish

end Undergrad.AffineGeometry
