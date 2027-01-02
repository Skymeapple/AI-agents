import Undergrad.GeometryPlane

/-! # Groups of isometries stabilizing a figure (entry 36) -/

open Module Complex
open scoped ComplexConjugate Real InnerProductSpace

namespace Undergrad.Symmetry

section General

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
  [NormedAddTorsor V P]

/-- The group of isometries `f` of `P` with `f '' s = s`. -/
def stab (s : Set P) : Subgroup (P ≃ᵃⁱ[ℝ] P) where
  carrier := {f | f '' s = s}
  one_mem' := Set.image_id s
  mul_mem' {f g} hf hg := by
    change (fun x => f (g x)) '' s = s
    rw [← Set.image_image, show g '' s = s from hg, show f '' s = s from hf]
  inv_mem' {f} hf := by
    change f.symm '' s = s
    conv_lhs => rw [← show f '' s = s from hf]
    rw [Set.image_image]; simp

theorem mem_stab {s : Set P} {f : P ≃ᵃⁱ[ℝ] P} : f ∈ stab s ↔ f '' s = s := Iff.rfl

/-- **Entry 36.** Isometric figures have conjugate symmetry groups. -/
theorem stab_image (s : Set P) (g : P ≃ᵃⁱ[ℝ] P) :
    stab (g '' s) = (stab s).map (MulAut.conj g).toMonoidHom := by
  ext f
  rw [Subgroup.mem_map]
  constructor
  · intro hf
    refine ⟨g⁻¹ * f * g, ?_, by simp [mul_assoc]⟩
    rw [mem_stab] at hf ⊢
    change (fun x => g.symm (f (g x))) '' s = s
    rw [← Set.image_image (fun y => g.symm (f y)), ← Set.image_image g.symm f, hf, Set.image_image]
    simp
  · rintro ⟨h, hh, rfl⟩
    rw [mem_stab] at hh ⊢
    change (fun x => g (h (g.symm x))) '' (g '' s) = g '' s
    rw [Set.image_image]
    simp only [AffineIsometryEquiv.symm_apply_apply]
    rw [← Set.image_image g h, hh]

/-- **Entry 36.** The symmetries of a finite set of points fix its centre of gravity. -/
theorem fixes_centroid (s : Finset P) (hs : s.Nonempty) {f : P ≃ᵃⁱ[ℝ] P} (hf : f ∈ stab (s : Set P)) :
    f (s.centroid ℝ id) = s.centroid ℝ id := by
  classical
  have h1 : s.map f.toEquiv.toEmbedding = s := by
    apply Finset.coe_injective
    rw [Finset.coe_map]; exact hf
  have h2 : f (s.centroid ℝ id) = s.centroid ℝ (f ∘ id) :=
    s.map_affineCombination id _ (s.sum_centroidWeights_eq_one_of_nonempty ℝ hs)
      (f.toAffineEquiv.toAffineMap)
  rw [h2]
  conv_rhs => rw [← h1, Finset.centroid_map]
  rfl

/-- The action of the symmetries of `s` on the points of `s`. -/
def toPerm (s : Set P) : stab s →* Equiv.Perm s where
  toFun f := f.1.toEquiv.subtypeEquiv fun x => by
    have hf : f.1 '' s = s := f.2
    constructor
    · intro hx; exact hf.subset (Set.mem_image_of_mem _ hx)
    · intro hx
      obtain ⟨y, hy, hyx⟩ := hf.superset hx
      exact f.1.injective hyx ▸ hy
  map_one' := rfl
  map_mul' _ _ := rfl

theorem toPerm_apply (s : Set P) (f : stab s) (x : s) : (toPerm s f x : P) = f.1 x := rfl

theorem eq_of_eqOn {s : Set P} (hs : affineSpan ℝ s = ⊤) {f g : P ≃ᵃⁱ[ℝ] P} (h : ∀ x ∈ s, f x = g x) :
    f = g := by
  have h1 : (f.toAffineEquiv : P →ᵃ[ℝ] P) = g.toAffineEquiv :=
    AffineMap.ext_on hs (fun x hx => h x hx)
  ext x
  exact congrArg (fun a : P →ᵃ[ℝ] P => a x) h1

/-- **Entry 36.** If `s` spans the space, a symmetry of `s` is determined by the permutation it induces
on `s`; in particular the symmetry group of a finite spanning figure is finite. -/
theorem toPerm_injective {s : Set P} (hs : affineSpan ℝ s = ⊤) :
    Function.Injective (toPerm s) ∧ (s.Finite → Finite (stab s)) := by
  have h : Function.Injective (toPerm s) := by
    intro f g hfg
    refine Subtype.ext (eq_of_eqOn hs fun x hx => ?_)
    exact congrArg (fun σ : Equiv.Perm s => (σ ⟨x, hx⟩ : P)) hfg
  refine ⟨h, fun hfin => ?_⟩
  have := hfin.to_subtype
  exact Finite.of_injective _ h

/-! ### Regular simplices -/

theorem exists_isometry {ι : Type*} [Finite ι] (b b' : AffineBasis ι ℝ P)
    (h : ∀ i j, dist (b i) (b j) = dist (b' i) (b' j)) : ∃ f : P ≃ᵃⁱ[ℝ] P, ∀ i, f (b i) = b' i := by
  classical
  have := Fintype.ofFinite ι
  obtain ⟨i₀⟩ := b.nonempty
  let L : V ≃ₗ[ℝ] V := (b.basisOf i₀).equiv (b'.basisOf i₀) (Equiv.refl _)
  have hL : ∀ j, L (b j -ᵥ b i₀) = b' j -ᵥ b' i₀ := by
    intro j
    by_cases hj : j = i₀
    · subst hj; simp
    · have h1 : b j -ᵥ b i₀ = b.basisOf i₀ ⟨j, hj⟩ := by simp
      rw [h1, Basis.equiv_apply]; simp
  have hin : ∀ (c : AffineBasis ι ℝ P) (i j : ι), ⟪c i -ᵥ c i₀, c j -ᵥ c i₀⟫_ℝ =
      (dist (c i) (c i₀) ^ 2 + dist (c j) (c i₀) ^ 2 - dist (c i) (c j) ^ 2) / 2 := by
    intro c i j
    rw [real_inner_eq_norm_mul_self_add_norm_mul_self_sub_norm_sub_mul_self_div_two,
      vsub_sub_vsub_cancel_right, dist_eq_norm_vsub V, dist_eq_norm_vsub V, dist_eq_norm_vsub V]
    ring
  have hLi : ∀ x y, ⟪L x, L y⟫_ℝ = ⟪x, y⟫_ℝ := by
    have h2 : (innerₛₗ ℝ (E := V)).compl₁₂ L.toLinearMap L.toLinearMap = innerₛₗ ℝ (E := V) := by
      refine LinearMap.ext_basis (b.basisOf i₀) (b.basisOf i₀) fun i j => ?_
      simp only [LinearMap.compl₁₂_apply, AffineBasis.basisOf_apply, LinearEquiv.coe_coe, hL]
      change ⟪b' i -ᵥ b' i₀, b' j -ᵥ b' i₀⟫_ℝ = ⟪b i -ᵥ b i₀, b j -ᵥ b i₀⟫_ℝ
      rw [hin, hin, h, h, h]
    intro x y
    exact congrArg (fun B : V →ₗ[ℝ] V →ₗ[ℝ] ℝ => B x y) h2
  let Li : V ≃ₗᵢ[ℝ] V := L.isometryOfInner hLi
  let f : P ≃ᵃⁱ[ℝ] P := ((AffineIsometryEquiv.vaddConst ℝ (b i₀)).symm.trans
    Li.toAffineIsometryEquiv).trans (AffineIsometryEquiv.vaddConst ℝ (b' i₀))
  refine ⟨f, fun i => ?_⟩
  change L (b i -ᵥ b i₀) +ᵥ b' i₀ = b' i
  rw [hL, vsub_vadd]

/-- **Entry 36, regular simplices.** If all the distances between distinct vertices of a nondegenerate
simplex `b` of the space are equal, every permutation of the vertices is induced by exactly one isometry:
the symmetry group is the full symmetric group. This applies to the equilateral triangle in the plane
(group `S₃`) and to the regular tetrahedron in space (group `S₄`). -/
theorem stab_regular_simplex {ι : Type*} [Finite ι] (b : AffineBasis ι ℝ P) {l : ℝ}
    (hl : ∀ i j, i ≠ j → dist (b i) (b j) = l) :
    Function.Bijective (toPerm (Set.range b)) ∧ Nonempty (stab (Set.range b) ≃* Equiv.Perm ι) := by
  have hinj : Function.Injective b := b.ind.injective
  have hbij : Function.Bijective (toPerm (Set.range b)) := by
    refine ⟨(toPerm_injective b.tot).1, fun σ => ?_⟩
    let τ : Equiv.Perm ι := (Equiv.ofInjective b hinj).symm.permCongr σ
    have hτ : ∀ i, b (τ i) = σ ⟨b i, i, rfl⟩ := fun i => by
      have : Equiv.ofInjective b hinj (τ i) = σ (Equiv.ofInjective b hinj i) := by
        simp [τ, Equiv.permCongr_apply]
      exact congrArg Subtype.val this
    let b' : AffineBasis ι ℝ P := b.reindex τ.symm
    have hb' : ∀ i, b' i = b (τ i) := fun i => by simp [b']
    obtain ⟨f, hf⟩ := exists_isometry b b' (by
      intro i j
      rw [hb', hb']
      by_cases hij : i = j
      · subst hij; simp
      · rw [hl i j hij, hl _ _ (fun h => hij (τ.injective h))])
    have hmem : f ∈ stab (Set.range b) := by
      rw [mem_stab, ← Set.range_comp]
      have : (f ∘ b) = b ∘ τ := by funext i; simp [hf, hb']
      rw [this, τ.surjective.range_comp]
    refine ⟨⟨f, hmem⟩, ?_⟩
    ext ⟨x, i, rfl⟩
    rw [toPerm_apply]
    change f (b i) = _
    rw [hf, hb', hτ]
  let e₁ : stab (Set.range b) ≃* Equiv.Perm (Set.range b) := MulEquiv.ofBijective _ hbij
  let e₂ : Equiv.Perm (Set.range b) ≃* Equiv.Perm ι :=
    { (Equiv.ofInjective b hinj).symm.permCongr with
      map_mul' := fun σ τ => by ext i; simp [Equiv.permCongr_apply] }
  exact ⟨hbij, ⟨e₁.trans e₂⟩⟩

end General

/-! ### Regular polygons -/

variable {n : ℕ} [NeZero n]

/-- The dihedral group acting on `ℂ`: `r i` is the rotation of angle `2 π i / n`, `sr i` is this rotation
followed by the complex conjugation. -/
noncomputable def dihedralRep : DihedralGroup n →* (ℂ ≃ₗᵢ[ℝ] ℂ) where
  toFun
    | .r i => rotation (ZMod.toCircle i)
    | .sr i => conjLIE * rotation (ZMod.toCircle i)
  map_one' := by
    change rotation (ZMod.toCircle 0) = 1
    simp
  map_mul' := by
    have h : ∀ i : ZMod n, (ZMod.toCircle i : ℂ) * conj (ZMod.toCircle i : ℂ) = 1 := fun i => by
      rw [mul_conj']; simp
    rintro (i | i) (j | j)
    · change rotation (ZMod.toCircle (i + j)) = rotation _ * rotation _
      rw [AddChar.map_add_eq_mul, map_mul]
    · change conjLIE * rotation (ZMod.toCircle (j - i)) = rotation _ * (conjLIE * rotation _)
      ext z
      change conj ((ZMod.toCircle (j - i) : ℂ) * z) = ZMod.toCircle i * conj ((ZMod.toCircle j : ℂ) * z)
      rw [sub_eq_add_neg, AddChar.map_add_eq_mul, AddChar.map_neg_eq_inv, Circle.coe_mul,
        Circle.coe_inv_eq_conj]
      simp only [map_mul, conj_conj]; ring
    · change conjLIE * rotation (ZMod.toCircle (i + j)) = (conjLIE * rotation _) * rotation _
      rw [AddChar.map_add_eq_mul, map_mul, mul_assoc]
    · change rotation (ZMod.toCircle (j - i)) = (conjLIE * rotation _) * (conjLIE * rotation _)
      ext z
      change (ZMod.toCircle (j - i) : ℂ) * z =
        conj ((ZMod.toCircle i : ℂ) * conj ((ZMod.toCircle j : ℂ) * z))
      rw [sub_eq_add_neg, AddChar.map_add_eq_mul, AddChar.map_neg_eq_inv, Circle.coe_mul,
        Circle.coe_inv_eq_conj]
      simp only [map_mul, conj_conj]; ring

theorem dihedralRep_injective : Function.Injective (dihedralRep (n := n)) := by
  have hr : ∀ (i : ZMod n) z, dihedralRep (.r i) z = ZMod.toCircle i * z := fun _ _ => rfl
  have hs : ∀ (i : ZMod n) z, dihedralRep (.sr i) z = conj ((ZMod.toCircle i : ℂ) * z) :=
    fun _ _ => rfl
  have hne : ∀ i j : ZMod n, dihedralRep (.r i) ≠ dihedralRep (.sr j) := by
    intro i j h
    have h1 := congrArg (fun L : ℂ ≃ₗᵢ[ℝ] ℂ => L 1) h
    have h2 := congrArg (fun L : ℂ ≃ₗᵢ[ℝ] ℂ => L I) h
    simp only [hr, hs, map_mul, conj_I, map_one, mul_one] at h1 h2
    rw [← h1] at h2
    have h3 : (ZMod.toCircle i : ℂ) * (2 * I) = 0 := by linear_combination h2
    simp at h3
  rintro (i | i) (j | j) h
  · have h1 := congrArg (fun L : ℂ ≃ₗᵢ[ℝ] ℂ => L 1) h
    simp only [hr, mul_one] at h1
    rw [ZMod.injective_toCircle (Circle.coe_injective h1)]
  · exact absurd h (hne i j)
  · exact absurd h.symm (hne j i)
  · have h1 := congrArg (fun L : ℂ ≃ₗᵢ[ℝ] ℂ => L 1) h
    simp only [hs, mul_one] at h1
    rw [ZMod.injective_toCircle (Circle.coe_injective ((starRingEnd ℂ).injective h1))]

theorem exists_toCircle {w : ℂ} (hw : w ^ n = 1) : ∃ i : ZMod n, w = ZMod.toCircle i := by
  obtain ⟨k, -, hk⟩ := (isPrimitiveRoot_exp n (NeZero.ne n)).eq_pow_of_pow_eq_one hw
  refine ⟨((k : ℤ) : ZMod n), ?_⟩
  rw [ZMod.toCircle_intCast, ← hk, ← exp_nat_mul]
  congr 1; push_cast; ring

theorem toCircle_pow (i : ZMod n) : (ZMod.toCircle i : ℂ) ^ n = 1 := by
  rw [← Circle.coe_pow, ← AddChar.map_nsmul_eq_pow]; simp

/-- The vertices of the standard regular `n`-gon of radius `ρ`. -/
def stdPolygon (n : ℕ) (ρ : ℝ) : Set ℂ := (fun w : ℂ => (ρ : ℂ) * w) '' {w | w ^ n = 1}

theorem dihedralRep_mem (ρ : ℝ) (g : DihedralGroup n) :
    (dihedralRep g).toAffineIsometryEquiv ∈ stab (stdPolygon n ρ) := by
  have key : ∀ g : DihedralGroup n, ∀ x ∈ stdPolygon n ρ, dihedralRep g x ∈ stdPolygon n ρ := by
    rintro (i | i) _ ⟨w, hw, rfl⟩
    · refine ⟨ZMod.toCircle i * w, ?_, ?_⟩
      · change (_ * w) ^ n = 1; rw [mul_pow, toCircle_pow, hw, one_mul]
      · change _ = (ZMod.toCircle i : ℂ) * (ρ * w); ring
    · refine ⟨conj (ZMod.toCircle i * w), ?_, ?_⟩
      · change (conj (_ * w)) ^ n = 1
        rw [← map_pow, mul_pow, toCircle_pow, hw, one_mul, map_one]
      · change _ = conj ((ZMod.toCircle i : ℂ) * (ρ * w))
        simp only [map_mul, conj_ofReal]; ring
  rw [mem_stab]
  refine Set.Subset.antisymm ?_ fun x hx => ?_
  · rintro _ ⟨x, hx, rfl⟩; exact key g x hx
  · refine ⟨dihedralRep g⁻¹ x, key _ x hx, ?_⟩
    change (dihedralRep g * dihedralRep g⁻¹) x = x
    rw [← map_mul, mul_inv_cancel, map_one]; rfl

theorem sum_toCircle (hn : 3 ≤ n) : ∑ i : ZMod n, (ZMod.toCircle i : ℂ) = 0 := by
  have h1 : (ZMod.toCircle (1 : ZMod n) : ℂ) * ∑ i : ZMod n, (ZMod.toCircle i : ℂ) =
      ∑ i : ZMod n, (ZMod.toCircle i : ℂ) := by
    rw [Finset.mul_sum]
    refine Fintype.sum_equiv (Equiv.addLeft 1) _ _ fun i => ?_
    rw [Equiv.coe_addLeft, AddChar.map_add_eq_mul, Circle.coe_mul]
  have h2 : (ZMod.toCircle (1 : ZMod n) : ℂ) ≠ 1 := by
    have : Fact (1 < n) := ⟨by omega⟩
    intro h
    have h3 : ZMod.toCircle (1 : ZMod n) = 1 := Circle.coe_eq_one.1 h
    rw [← AddChar.map_zero_eq_one (ZMod.toCircle (N := n))] at h3
    exact one_ne_zero (ZMod.injective_toCircle h3)
  have h3 : ((ZMod.toCircle (1 : ZMod n) : ℂ) - 1) * ∑ i : ZMod n, (ZMod.toCircle i : ℂ) = 0 := by
    rw [sub_mul, h1, one_mul, sub_self]
  exact (mul_eq_zero.1 h3).resolve_left (sub_ne_zero.2 h2)

theorem stab_stdPolygon (hn : 3 ≤ n) {ρ : ℝ} (hρ : ρ ≠ 0) :
    Nonempty (stab (stdPolygon n ρ) ≃* DihedralGroup n) := by
  have hρ' : (ρ : ℂ) ≠ 0 := ofReal_ne_zero.2 hρ
  let φ : DihedralGroup n →* stab (stdPolygon n ρ) :=
    { toFun := fun g => ⟨(dihedralRep g).toAffineIsometryEquiv, dihedralRep_mem ρ g⟩
      map_one' := by rw [Subtype.ext_iff]; simp only [map_one]; rfl
      map_mul' := fun g h => by rw [Subtype.ext_iff]; simp only [map_mul]; rfl }
  have hinj : Function.Injective φ := by
    intro g h hgh
    apply dihedralRep_injective
    ext x
    exact congrArg (fun f : stab (stdPolygon n ρ) => f.1 x) hgh
  refine ⟨(MulEquiv.ofBijective φ ⟨hinj, ?_⟩).symm⟩
  rintro ⟨f, hf⟩
  -- the vertices as a finset, with zero sum
  let F : Finset ℂ := Finset.univ.image fun i : ZMod n => (ρ : ℂ) * ZMod.toCircle i
  have hF : (F : Set ℂ) = stdPolygon n ρ := by
    ext x
    simp only [F, Finset.coe_image, Finset.coe_univ, Set.image_univ, Set.mem_range, stdPolygon,
      Set.mem_image]
    constructor
    · rintro ⟨i, rfl⟩; exact ⟨_, toCircle_pow i, rfl⟩
    · rintro ⟨w, hw, rfl⟩
      obtain ⟨i, rfl⟩ := exists_toCircle hw
      exact ⟨i, rfl⟩
  have hsum : ∑ x ∈ F, x = 0 := by
    rw [Finset.sum_image (fun i _ j _ h => ZMod.injective_toCircle
      (Circle.coe_injective (mul_left_cancel₀ hρ' h))), ← Finset.mul_sum, sum_toCircle hn, mul_zero]
  have hcard : F.Nonempty := Finset.univ_nonempty.image _
  have hfx : ∀ x, f x = f.linearIsometryEquiv x + f 0 := fun x => by
    have := f.map_vadd 0 x
    simpa using this
  have hf0 : f 0 = 0 := by
    have h1 : ∑ x ∈ F, f x = ∑ x ∈ F, x := by
      have h2 : F.map f.toEquiv.toEmbedding = F := by
        apply Finset.coe_injective
        rw [Finset.coe_map, hF]; exact hf
      conv_rhs => rw [← h2, Finset.sum_map]
      rfl
    rw [Finset.sum_congr rfl fun x _ => hfx x, Finset.sum_add_distrib, Finset.sum_const,
      nsmul_eq_mul, ← map_sum, hsum, map_zero, zero_add] at h1
    exact (mul_eq_zero.1 h1).resolve_left (Nat.cast_ne_zero.2 hcard.card_pos.ne')
  have hρmem : f (ρ : ℂ) ∈ stdPolygon n ρ := by
    have : (ρ : ℂ) ∈ stdPolygon n ρ := ⟨1, one_pow n, mul_one _⟩
    rw [mem_stab] at hf
    rw [← hf]; exact Set.mem_image_of_mem f this
  obtain ⟨w, hw, hfw⟩ := hρmem
  simp only at hfw
  have hw' : w ^ n = 1 := hw
  obtain ⟨a, ha | ha⟩ := linear_isometry_complex f.linearIsometryEquiv
  · have h1 : f (ρ : ℂ) = a * ρ := by rw [hfx, hf0, ha, add_zero]; rfl
    have h2 : w = a := by
      refine mul_left_cancel₀ hρ' ?_
      rw [hfw, h1, mul_comm]
    obtain ⟨i, hi⟩ := exists_toCircle hw'
    refine ⟨.r i, Subtype.ext (AffineIsometryEquiv.ext fun x => ?_)⟩
    change (ZMod.toCircle i : ℂ) * x = f x
    rw [hfx, hf0, ha, ← hi, h2, add_zero]; rfl
  · have h1 : f (ρ : ℂ) = a * ρ := by
      rw [hfx, hf0, ha, add_zero]
      change (a : ℂ) * conj (ρ : ℂ) = _
      rw [conj_ofReal]
    have h2 : w = a := by
      refine mul_left_cancel₀ hρ' ?_
      rw [hfw, h1, mul_comm]
    obtain ⟨i, hi⟩ := exists_toCircle (n := n) (w := conj w) (by rw [← map_pow, hw', map_one])
    refine ⟨.sr i, Subtype.ext (AffineIsometryEquiv.ext fun x => ?_)⟩
    change conj ((ZMod.toCircle i : ℂ) * x) = f x
    rw [hfx, hf0, ha, ← hi, map_mul, conj_conj, h2, add_zero]; rfl

/-- **Entry 36, regular polygons.** The group of isometries of the plane preserving the set of vertices
of a regular polygon with `n ≥ 3` vertices is isomorphic to the dihedral group of order `2 n`. -/
theorem stab_regularPolygon (hn : 3 ≤ n) {v : ZMod n → ℂ} (hv : ComplexPlane.IsRegularPolygon v) :
    Nonempty (stab (Set.range v) ≃* DihedralGroup n) := by
  obtain ⟨c, R, ζ, hR, hζ, h⟩ := (ComplexPlane.isRegularPolygon_iff hn v).1 hv
  have hR' : (‖R‖ : ℂ) ≠ 0 := ofReal_ne_zero.2 (norm_ne_zero_iff.2 hR)
  let u : Circle := ⟨R / ‖R‖, by
    simp [Submonoid.unitSphere, hR]⟩
  have hu : (u : ℂ) * ‖R‖ = R := div_mul_cancel₀ _ hR'
  let g : ℂ ≃ᵃⁱ[ℝ] ℂ := (rotation u).toAffineIsometryEquiv.trans (AffineIsometryEquiv.constVAdd ℝ ℂ c)
  have hg : ∀ x, g x = c + u * x := fun x => rfl
  have hrange : Set.range v = g '' stdPolygon n ‖R‖ := by
    ext x
    constructor
    · rintro ⟨i, rfl⟩
      refine ⟨‖R‖ * ζ ^ i.val, ⟨ζ ^ i.val, ?_, rfl⟩, ?_⟩
      · change (ζ ^ i.val) ^ n = 1
        rw [pow_right_comm, hζ.pow_eq_one, one_pow]
      · rw [hg, ← mul_assoc, hu, ← h, ZMod.natCast_zmod_val]
    · rintro ⟨_, ⟨w, hw, rfl⟩, rfl⟩
      obtain ⟨k, -, rfl⟩ := hζ.eq_pow_of_pow_eq_one hw
      exact ⟨k, by rw [h, hg, ← mul_assoc, hu]⟩
  obtain ⟨e⟩ := stab_stdPolygon hn (norm_ne_zero_iff.2 hR)
  rw [hrange, stab_image]
  exact ⟨((stab (stdPolygon n ‖R‖)).equivMapOfInjective _ (MulAut.conj g).injective).symm.trans e⟩

end Undergrad.Symmetry
