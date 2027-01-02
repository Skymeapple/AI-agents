import Undergrad.AlgebraOrthogonal

/-! # Isometries of Euclidean affine spaces: orientation, normal forms in dimensions two and three
(entries 32 and 34) -/

open Module Matrix
open scoped InnerProductSpace Real

namespace Undergrad.Isometries

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
  [NormedAddTorsor V P]

/-! ## Coordinates in an orthonormal frame -/

/-- In the orthonormal frame `(O, b)` the map `f` is given by `x ↦ N x + w`. -/
def IsExpr {n : ℕ} (f : P → P) (O : P) (b : OrthonormalBasis (Fin n) ℝ V)
    (N : Matrix (Fin n) (Fin n) ℝ) (w : Fin n → ℝ) : Prop :=
  ∀ p, WithLp.ofLp (b.repr (f p -ᵥ O)) = N *ᵥ WithLp.ofLp (b.repr (p -ᵥ O)) + w

theorem exists_isExpr {n : ℕ} (f : P ≃ᵃⁱ[ℝ] P) (O : P) (b : OrthonormalBasis (Fin n) ℝ V) :
    ∃ N ∈ orthogonalGroup (Fin n) ℝ, ∃ w, IsExpr f O b N w ∧
      N.det = LinearMap.det (f.linearIsometryEquiv.toLinearEquiv : V →ₗ[ℝ] V) := by
  let L := f.linearIsometryEquiv
  refine ⟨LinearMap.toMatrix b.toBasis b.toBasis (L.toLinearEquiv : V →ₗ[ℝ] V), ?_,
    WithLp.ofLp (b.repr (f O -ᵥ O)), fun p => ?_, LinearMap.det_toMatrix _ _⟩
  · rw [mem_orthogonalGroup_iff']
    ext i j
    have h := b.sum_inner_mul_inner (L (b i)) (L (b j))
    rw [L.inner_map_map, b.inner_eq_ite] at h
    rw [Matrix.mul_apply, Matrix.one_apply, ← h]
    refine Finset.sum_congr rfl fun k _ => ?_
    simp [LinearMap.toMatrix_apply, b.repr_apply_apply, real_inner_comm]
  · have h1 : f p -ᵥ O = L (p -ᵥ O) + (f O -ᵥ O) := by
      rw [show L (p -ᵥ O) = f p -ᵥ f O from f.map_vsub p O, vsub_add_vsub_cancel]
    have h2 := LinearMap.toMatrix_mulVec_repr b.toBasis b.toBasis (L.toLinearEquiv : V →ₗ[ℝ] V)
      (p -ᵥ O)
    have h3 : ∀ v, (b.toBasis.repr v : Fin n → ℝ) = WithLp.ofLp (b.repr v) := fun v => by
      ext i; simp
    rw [h3, h3] at h2
    rw [h1, map_add, WithLp.ofLp_add, h2]
    rfl

theorem IsExpr.move_origin {n : ℕ} {f : P → P} {O : P} {b : OrthonormalBasis (Fin n) ℝ V}
    {N : Matrix (Fin n) (Fin n) ℝ} {w : Fin n → ℝ} (h : IsExpr f O b N w) (c : Fin n → ℝ) :
    ∃ O', IsExpr f O' b N (w + N *ᵥ c - c) := by
  refine ⟨b.repr.symm (WithLp.toLp 2 c) +ᵥ O, fun p => ?_⟩
  have h1 : ∀ q : P, WithLp.ofLp (b.repr (q -ᵥ (b.repr.symm (WithLp.toLp 2 c) +ᵥ O))) =
      WithLp.ofLp (b.repr (q -ᵥ O)) - c := fun q => by
    rw [vsub_vadd_eq_vsub_sub, map_sub, LinearIsometryEquiv.apply_symm_apply]; rfl
  rw [h1, h1, h p, mulVec_sub]
  abel

theorem IsExpr.change_basis {n : ℕ} {f : P → P} {O : P} {b : OrthonormalBasis (Fin n) ℝ V}
    {N : Matrix (Fin n) (Fin n) ℝ} {w : Fin n → ℝ} (h : IsExpr f O b N w)
    {Q : Matrix (Fin n) (Fin n) ℝ} (hQ : Q ∈ orthogonalGroup (Fin n) ℝ) :
    ∃ b', IsExpr f O b' (Qᵀ * N * Q) (Qᵀ *ᵥ w) := by
  let v : Fin n → V := fun j => b.repr.symm (WithLp.toLp 2 (Q.col j))
  have hv : Orthonormal ℝ v := by
    rw [orthonormal_iff_ite]
    intro i j
    have h1 := congrFun (congrFun ((mem_orthogonalGroup_iff' _ _).1 hQ) i) j
    rw [Matrix.mul_apply, Matrix.one_apply] at h1
    rw [← h1, LinearIsometryEquiv.inner_map_map, PiLp.inner_apply]
    simp [mul_comm]
  have hfd : FiniteDimensional ℝ V := b.toBasis.finiteDimensional_of_finite
  have hcard : Fintype.card (Fin n) = finrank ℝ V := (finrank_eq_card_basis b.toBasis).symm
  have hsp : ⊤ ≤ Submodule.span ℝ (Set.range v) :=
    (hv.linearIndependent.span_eq_top_of_card_eq_finrank' hcard).ge
  let b' := OrthonormalBasis.mk hv hsp
  have hb' : ∀ x, WithLp.ofLp (b'.repr x) = Qᵀ *ᵥ WithLp.ofLp (b.repr x) := by
    intro x
    ext j
    rw [b'.repr_apply_apply, OrthonormalBasis.coe_mk, ← b.repr.inner_map_map,
      LinearIsometryEquiv.apply_symm_apply, PiLp.inner_apply]
    simp [Matrix.mulVec, dotProduct, mul_comm]
  have hQ2 := (mem_orthogonalGroup_iff _ _).1 hQ
  refine ⟨b', fun p => ?_⟩
  rw [hb', hb', h p, mulVec_add, mulVec_mulVec, mulVec_mulVec, Matrix.mul_assoc _ Q, hQ2, mul_one]

theorem IsExpr.det_eq {n : ℕ} {f : P ≃ᵃⁱ[ℝ] P} {O : P} {b : OrthonormalBasis (Fin n) ℝ V}
    {N : Matrix (Fin n) (Fin n) ℝ} {w : Fin n → ℝ} (h : IsExpr f O b N w) :
    N.det = LinearMap.det (f.linearIsometryEquiv.toLinearEquiv : V →ₗ[ℝ] V) := by
  obtain ⟨N', -, w', h', hd⟩ := exists_isExpr f O b
  rw [← hd]
  congr 1
  have h1 : ∀ c, N *ᵥ c + w = N' *ᵥ c + w' := fun c => by
    have e : WithLp.ofLp (b.repr ((b.repr.symm (WithLp.toLp 2 c) +ᵥ O) -ᵥ O)) = c := by simp
    have := (h (b.repr.symm (WithLp.toLp 2 c) +ᵥ O)).symm.trans (h' _)
    rwa [e] at this
  have h0 := h1 0
  rw [mulVec_zero, mulVec_zero, zero_add, zero_add] at h0
  subst h0
  ext i j
  have := congrFun (h1 (Pi.single j 1)) i
  simpa using this

/-! ## Isometries and orientation -/

section Orientation

variable [FiniteDimensional ℝ V]

/-- The determinant of the linear part of an isometry. -/
noncomputable def detHom (V P : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
    [NormedAddTorsor V P] : (P ≃ᵃⁱ[ℝ] P) →* ℝ where
  toFun f := LinearMap.det (f.linearIsometryEquiv.toLinearEquiv : V →ₗ[ℝ] V)
  map_one' := LinearMap.det_id
  map_mul' f g := LinearMap.det_comp (f.linearIsometryEquiv.toLinearEquiv : V →ₗ[ℝ] V)
    (g.linearIsometryEquiv.toLinearEquiv : V →ₗ[ℝ] V)

theorem detHom_eq (f : P ≃ᵃⁱ[ℝ] P) : detHom V P f = 1 ∨ detHom V P f = -1 := by
  obtain ⟨O⟩ := (inferInstance : Nonempty P)
  obtain ⟨N, hN, w, -, h⟩ := exists_isExpr f O (stdOrthonormalBasis ℝ V)
  have := OrthogonalGroups.det_eq_or hN
  rwa [h] at this

/-- `f` preserves the orientation `o` of the underlying vector space. -/
def PreservesOrientation {n : ℕ} (o : Orientation ℝ V (Fin n)) (f : P ≃ᵃⁱ[ℝ] P) : Prop :=
  Orientation.map (Fin n) f.linearIsometryEquiv.toLinearEquiv o = o

/-- `f` sends the orientation `o` of the underlying vector space to the opposite one. -/
def ReversesOrientation {n : ℕ} (o : Orientation ℝ V (Fin n)) (f : P ≃ᵃⁱ[ℝ] P) : Prop :=
  Orientation.map (Fin n) f.linearIsometryEquiv.toLinearEquiv o = -o

/-- **Entry 32, direct and opposite isometries.** An isometry of an oriented Euclidean affine space of
dimension `n` preserves the orientation iff its linear part has determinant `1`, reverses it iff this
determinant is `-1`, and exactly one of the two happens. In particular this does not depend on the
chosen orientation. -/
theorem preserves_or_reverses {n : ℕ} (hn : finrank ℝ V = n) (o : Orientation ℝ V (Fin n))
    (f : P ≃ᵃⁱ[ℝ] P) :
    (PreservesOrientation o f ↔ detHom V P f = 1) ∧
    (ReversesOrientation o f ↔ detHom V P f = -1) ∧
    Xor (PreservesOrientation o f) (ReversesOrientation o f) := by
  have hc : Fintype.card (Fin n) = finrank ℝ V := by simp [hn]
  have h1 : PreservesOrientation o f ↔ detHom V P f = 1 := by
    refine (o.map_eq_iff_det_pos _ hc).trans ?_
    change 0 < detHom V P f ↔ _
    rcases detHom_eq f with h | h <;> rw [h] <;> norm_num
  have h2 : ReversesOrientation o f ↔ detHom V P f = -1 := by
    refine (o.map_eq_neg_iff_det_neg _ hc).trans ?_
    change detHom V P f < 0 ↔ _
    rcases detHom_eq f with h | h <;> rw [h] <;> norm_num
  refine ⟨h1, h2, ?_⟩
  rw [h1, h2]
  rcases detHom_eq f with h | h <;> rw [h] <;> norm_num [Xor]

/-- **Entry 32.** The composite of two isometries preserves the orientation iff both preserve it or
both reverse it. -/
theorem preserves_mul_iff {n : ℕ} (hn : finrank ℝ V = n) (o : Orientation ℝ V (Fin n))
    (f g : P ≃ᵃⁱ[ℝ] P) :
    PreservesOrientation o (f * g) ↔ (PreservesOrientation o f ↔ PreservesOrientation o g) := by
  rw [(preserves_or_reverses hn o _).1, (preserves_or_reverses hn o _).1,
    (preserves_or_reverses hn o _).1, map_mul]
  rcases detHom_eq f with h | h <;> rcases detHom_eq g with h' | h' <;> rw [h, h'] <;> norm_num

/-- **Entry 32.** The reflection in an affine hyperplane reverses the orientation. -/
theorem reflection_reverses {n : ℕ} (hn : finrank ℝ V = n) (o : Orientation ℝ V (Fin n))
    (H : AffineSubspace ℝ P) [Nonempty H] (hH : finrank ℝ H.direction + 1 = finrank ℝ V) :
    ReversesOrientation o (EuclideanGeometry.reflection H) := by
  rw [(preserves_or_reverses hn o _).2.1]
  have h1 : (EuclideanGeometry.reflection H).linearIsometryEquiv = H.direction.reflection := by
    ext v
    obtain ⟨x, hx⟩ := (inferInstance : Nonempty H)
    have h := (EuclideanGeometry.reflection H).map_vsub (v +ᵥ x) x
    rw [vadd_vsub, EuclideanGeometry.reflection_apply_of_mem H _ hx,
      EuclideanGeometry.reflection_apply_of_mem H _ hx, vadd_vsub_vadd_cancel_right, vadd_vsub,
      vsub_self, map_zero, sub_zero] at h
    exact h
  change LinearMap.det ((EuclideanGeometry.reflection H).linearIsometryEquiv.toLinearEquiv :
    V →ₗ[ℝ] V) = -1
  rw [h1]
  have h2 := H.direction.det_reflection
  have h3 : finrank ℝ H.directionᗮ = 1 := by
    have := H.direction.finrank_add_finrank_orthogonal
    omega
  rw [h3, pow_one] at h2
  exact h2

/-- **Entry 32.** In positive dimension the direct isometries form a subgroup of index two of the
group of isometries. -/
theorem index_direct (hV : 0 < finrank ℝ V) : (detHom V P).ker.index = 2 := by
  obtain ⟨O⟩ := (inferInstance : Nonempty P)
  have : Nontrivial V := finrank_pos_iff.1 hV
  obtain ⟨v, hv⟩ := exists_ne (0 : V)
  let H : AffineSubspace ℝ P := AffineSubspace.mk' O (ℝ ∙ v)ᗮ
  have : Nonempty H := ⟨⟨O, AffineSubspace.self_mem_mk' _ _⟩⟩
  have hH : finrank ℝ H.direction + 1 = finrank ℝ V := by
    have h1 := (ℝ ∙ v).finrank_add_finrank_orthogonal
    rw [finrank_span_singleton hv] at h1
    rw [AffineSubspace.direction_mk']
    omega
  let s : P ≃ᵃⁱ[ℝ] P := EuclideanGeometry.reflection H
  have hs : detHom V P s = -1 :=
    (preserves_or_reverses rfl (finBasis ℝ V).orientation s).2.1.1 (reflection_reverses rfl _ H hH)
  rw [Subgroup.index_eq_two_iff]
  refine ⟨s, fun f => ?_⟩
  rw [MonoidHom.mem_ker, MonoidHom.mem_ker, map_mul, hs]
  rcases detHom_eq f with h | h <;> rw [h] <;> norm_num [Xor]

end Orientation

/-! ## Normal forms -/

theorem exists_polar (x y : ℝ) : ∃ r φ : ℝ, x = r * Real.cos φ ∧ y = r * Real.sin φ :=
  ⟨‖(⟨x, y⟩ : ℂ)‖, Complex.arg ⟨x, y⟩, (Complex.norm_mul_cos_arg ⟨x, y⟩).symm,
    (Complex.norm_mul_sin_arg ⟨x, y⟩).symm⟩

/-- If `θ` is not a multiple of `2π` then `R_θ - 1` is invertible. -/
theorem solve_rotation {θ : ℝ} (h : Real.cos θ ≠ 1) (x y : ℝ) : ∃ c d : ℝ,
    x + (Real.cos θ * c - Real.sin θ * d) - c = 0 ∧ y + (Real.sin θ * c + Real.cos θ * d) - d = 0 := by
  have hs := Real.sin_sq_add_cos_sq θ
  have hD : 2 - 2 * Real.cos θ ≠ 0 := fun h' => h (by linarith)
  refine ⟨(x * (1 - Real.cos θ) - y * Real.sin θ) / (2 - 2 * Real.cos θ),
    (x * Real.sin θ + y * (1 - Real.cos θ)) / (2 - 2 * Real.cos θ), ?_, ?_⟩
  · field_simp; linear_combination (-x) * hs
  · field_simp; linear_combination (-y) * hs

theorem rot_zero_of_cos {θ : ℝ} (h : Real.cos θ = 1) : Real.sin θ = 0 := by
  have := Real.sin_sq_add_cos_sq θ
  rw [h] at this
  nlinarith

/-- **Entry 34, classification of plane isometries.** Let `f` be an isometry of a Euclidean affine
plane. Then there is an orthonormal frame `(O, b)` in which, writing `(x, y)` for the coordinates of `p`
and `(x', y')` for those of `f p`, one of the following holds:
* `f` is direct and is a translation: `x' = x + t`, `y' = y` (the identity if `t = 0`);
* `f` is direct and is the rotation of centre `O` and angle `θ`;
* `f` is opposite and is a glide reflection with axis the first coordinate axis: `x' = x + t`, `y' = -y`
  (a reflection if `t = 0`).

The degenerate cases overlap: the identity is both a translation and a rotation. -/
theorem classification_dim_two (hV : finrank ℝ V = 2) (f : P ≃ᵃⁱ[ℝ] P) :
    ∃ (O : P) (b : OrthonormalBasis (Fin 2) ℝ V),
      (detHom V P f = 1 ∧ ∃ t : ℝ, ∀ p, b.repr (f p -ᵥ O) 0 = b.repr (p -ᵥ O) 0 + t ∧
        b.repr (f p -ᵥ O) 1 = b.repr (p -ᵥ O) 1) ∨
      (detHom V P f = 1 ∧ ∃ θ : ℝ, ∀ p,
        b.repr (f p -ᵥ O) 0 = Real.cos θ * b.repr (p -ᵥ O) 0 - Real.sin θ * b.repr (p -ᵥ O) 1 ∧
        b.repr (f p -ᵥ O) 1 = Real.sin θ * b.repr (p -ᵥ O) 0 + Real.cos θ * b.repr (p -ᵥ O) 1) ∨
      (detHom V P f = -1 ∧ ∃ t : ℝ, ∀ p, b.repr (f p -ᵥ O) 0 = b.repr (p -ᵥ O) 0 + t ∧
        b.repr (f p -ᵥ O) 1 = -b.repr (p -ᵥ O) 1) := by
  have hfd : FiniteDimensional ℝ V := .of_finrank_pos (by omega)
  obtain ⟨O⟩ := (inferInstance : Nonempty P)
  let b₀ : OrthonormalBasis (Fin 2) ℝ V := (stdOrthonormalBasis ℝ V).reindex (finCongr hV)
  obtain ⟨N, hN, w, h, hd⟩ := exists_isExpr f O b₀
  change N.det = detHom V P f at hd
  have hcl := OrthogonalGroups.classification_O2 N
  rcases OrthogonalGroups.det_eq_or hN with hN1 | hN1
  · obtain ⟨θ, rfl⟩ := hcl.1.1 ⟨hN, hN1⟩
    by_cases hθ : Real.cos θ = 1
    · have hs := rot_zero_of_cos hθ
      obtain ⟨r, φ, h0, h1⟩ := exists_polar (w 0) (w 1)
      have hrot : OrthogonalGroups.rot θ = 1 := by
        ext i j; fin_cases i <;> fin_cases j <;> simp [OrthogonalGroups.rot, hθ, hs]
      have hQ := (OrthogonalGroups.rot_mem φ).1
      obtain ⟨b, hb⟩ := h.change_basis hQ
      rw [hrot, mul_one, (mem_orthogonalGroup_iff' _ _).1 hQ] at hb
      refine ⟨O, b, .inl ⟨hd ▸ hN1, r, fun p => ?_⟩⟩
      have e := Real.sin_sq_add_cos_sq φ
      have e0 := congrFun (hb p) 0
      have e1 := congrFun (hb p) 1
      simp only [Pi.add_apply, Pi.sub_apply, mulVec, dotProduct, Fin.sum_univ_two] at e0 e1
      simp [OrthogonalGroups.rot, h0, h1, Fin.sum_univ_two] at e0 e1
      exact ⟨by rw [e0]; linear_combination r * e, by rw [e1]; ring⟩
    · obtain ⟨c, d, hc, hd'⟩ := solve_rotation hθ (w 0) (w 1)
      obtain ⟨O', hO'⟩ := h.move_origin ![c, d]
      refine ⟨O', b₀, .inr (.inl ⟨hd ▸ hN1, θ, fun p => ?_⟩)⟩
      have e0 := congrFun (hO' p) 0
      have e1 := congrFun (hO' p) 1
      simp only [Pi.add_apply, Pi.sub_apply, mulVec, dotProduct, Fin.sum_univ_two] at e0 e1
      simp [OrthogonalGroups.rot, Fin.sum_univ_two] at e0 e1
      exact ⟨by rw [e0]; linear_combination hc, by rw [e1]; linear_combination hd'⟩
  · obtain ⟨θ, rfl⟩ := hcl.2.1.1 ⟨hN, hN1⟩
    have hQ := (OrthogonalGroups.rot_mem (θ / 2)).1
    obtain ⟨b, hb⟩ := h.change_basis hQ
    have hc : Real.cos θ = Real.cos (θ / 2) ^ 2 - Real.sin (θ / 2) ^ 2 := by
      rw [← Real.cos_two_mul']; congr 1; ring
    have hs : Real.sin θ = 2 * Real.sin (θ / 2) * Real.cos (θ / 2) := by
      rw [← Real.sin_two_mul]; congr 1; ring
    have e := Real.sin_sq_add_cos_sq (θ / 2)
    have hM : (OrthogonalGroups.rot (θ / 2))ᵀ * OrthogonalGroups.refl θ * OrthogonalGroups.rot (θ / 2)
        = !![1, 0; 0, -1] := by
      ext i j
      fin_cases i <;> fin_cases j <;>
        simp [OrthogonalGroups.rot, OrthogonalGroups.refl, Matrix.mul_apply, Fin.sum_univ_two, hc, hs]
      · linear_combination (Real.sin (θ / 2) ^ 2 + Real.cos (θ / 2) ^ 2 + 1) * e
      · ring
      · ring
      · linear_combination (-(Real.sin (θ / 2) ^ 2 + Real.cos (θ / 2) ^ 2 + 1)) * e
    rw [hM] at hb
    set w' := (OrthogonalGroups.rot (θ / 2))ᵀ *ᵥ w
    obtain ⟨O', hO'⟩ := hb.move_origin ![0, w' 1 / 2]
    refine ⟨O', b, .inr (.inr ⟨hd ▸ hN1, w' 0, fun p => ?_⟩)⟩
    have e0 := congrFun (hO' p) 0
    have e1 := congrFun (hO' p) 1
    simp only [Pi.add_apply, Pi.sub_apply, mulVec, dotProduct, Fin.sum_univ_two] at e0 e1
    simp [Fin.sum_univ_two] at e0 e1
    exact ⟨by rw [e0], by rw [e1]; ring⟩

/-- **Entry 34, classification of isometries of space.** Let `f` be an isometry of a three-dimensional
Euclidean affine space. Then there is an orthonormal frame `(O, b)` in which, writing `(x, y, z)` for the
coordinates of `p` and `(x', y', z')` for those of `f p`, one of the following holds:
* `f` is direct and is a screw motion with axis the first coordinate axis: `x' = x + t` and `(y, z)` is
  rotated by an angle `θ` (a rotation if `t = 0`, a translation if `θ = 0`);
* `f` is opposite and is a rotation about the first axis followed by the reflection in the plane `x = 0`:
  `x' = -x` and `(y, z)` is rotated by `θ` (a reflection if `θ = 0`);
* `f` is opposite and is a glide reflection: `x' = -x`, `y' = y + t`, `z' = z`.

The degenerate cases overlap: a reflection is the case `θ = 0` of the second form and the case `t = 0` of
the third. -/
theorem classification_dim_three (hV : finrank ℝ V = 3) (f : P ≃ᵃⁱ[ℝ] P) :
    ∃ (O : P) (b : OrthonormalBasis (Fin 3) ℝ V),
      (detHom V P f = 1 ∧ ∃ t θ : ℝ, ∀ p, b.repr (f p -ᵥ O) 0 = b.repr (p -ᵥ O) 0 + t ∧
        b.repr (f p -ᵥ O) 1 = Real.cos θ * b.repr (p -ᵥ O) 1 - Real.sin θ * b.repr (p -ᵥ O) 2 ∧
        b.repr (f p -ᵥ O) 2 = Real.sin θ * b.repr (p -ᵥ O) 1 + Real.cos θ * b.repr (p -ᵥ O) 2) ∨
      (detHom V P f = -1 ∧ ∃ θ : ℝ, ∀ p, b.repr (f p -ᵥ O) 0 = -b.repr (p -ᵥ O) 0 ∧
        b.repr (f p -ᵥ O) 1 = Real.cos θ * b.repr (p -ᵥ O) 1 - Real.sin θ * b.repr (p -ᵥ O) 2 ∧
        b.repr (f p -ᵥ O) 2 = Real.sin θ * b.repr (p -ᵥ O) 1 + Real.cos θ * b.repr (p -ᵥ O) 2) ∨
      (detHom V P f = -1 ∧ ∃ t : ℝ, ∀ p, b.repr (f p -ᵥ O) 0 = -b.repr (p -ᵥ O) 0 ∧
        b.repr (f p -ᵥ O) 1 = b.repr (p -ᵥ O) 1 + t ∧
        b.repr (f p -ᵥ O) 2 = b.repr (p -ᵥ O) 2) := by
  have hfd : FiniteDimensional ℝ V := .of_finrank_pos (by omega)
  obtain ⟨O⟩ := (inferInstance : Nonempty P)
  let b₀ : OrthonormalBasis (Fin 3) ℝ V := (stdOrthonormalBasis ℝ V).reindex (finCongr hV)
  obtain ⟨N₀, hN, w₀, h₀, hd⟩ := exists_isExpr f O b₀
  change N₀.det = detHom V P f at hd
  obtain ⟨hdet, Q, hQ, θ, hN'⟩ := OrthogonalGroups.classification_O3 hN
  have hQ' := (mem_specialOrthogonalGroup_iff.1 hQ).1
  have hQQ := (mem_orthogonalGroup_iff' _ _).1 hQ'
  obtain ⟨b₁, h₁⟩ := h₀.change_basis hQ'
  have hM : Qᵀ * N₀ * Q = OrthogonalGroups.normalForm N₀.det θ := by
    conv_lhs => rw [hN']
    rw [Matrix.mul_assoc, Matrix.mul_assoc, Matrix.mul_assoc, hQQ, mul_one, ← Matrix.mul_assoc, hQQ,
      one_mul]
  rw [hM] at h₁
  generalize Qᵀ *ᵥ w₀ = w at h₁
  clear hM hN'
  rw [hd] at h₁ hdet
  by_cases hθ : Real.cos θ = 1
  · have hs := rot_zero_of_cos hθ
    rcases hdet with hdet | hdet
    · rw [hdet] at h₁
      have h1 : OrthogonalGroups.normalForm 1 θ = 1 := by
        ext i j; fin_cases i <;> fin_cases j <;> simp [OrthogonalGroups.normalForm, hθ, hs]
      rw [h1] at h₁
      by_cases hw : w = 0
      · refine ⟨O, b₁, .inl ⟨hdet, 0, 0, fun p => ?_⟩⟩
        have e := h₁ p
        rw [hw, one_mulVec, add_zero] at e
        have e0 := congrFun e 0
        have e1 := congrFun e 1
        have e2 := congrFun e 2
        simp [e0, e1, e2]
      · obtain ⟨R, hR, c, hc, hRw⟩ := OrthogonalGroups.exists_orthogonal_first_column hw
        have hRR := (mem_orthogonalGroup_iff' _ _).1 hR
        obtain ⟨b, hb⟩ := h₁.change_basis hR
        rw [mul_one, hRR] at hb
        have hw' : w = c⁻¹ • R.col 0 := by
          ext i; simp [hRw, hc]
        have h2 : Rᵀ *ᵥ w = c⁻¹ • Pi.single 0 1 := by
          rw [hw', mulVec_smul]
          congr 1
          ext i
          have := congrFun (congrFun hRR i) 0
          rw [Matrix.mul_apply, Matrix.one_apply] at this
          rw [Pi.single_apply]
          exact this
        rw [h2] at hb
        refine ⟨O, b, .inl ⟨hdet, c⁻¹, 0, fun p => ?_⟩⟩
        have e0 := congrFun (hb p) 0
        have e1 := congrFun (hb p) 1
        have e2 := congrFun (hb p) 2
        simp at e0 e1 e2
        simp [e0, e1, e2]
    · rw [hdet] at h₁
      obtain ⟨r, φ, h1, h2⟩ := exists_polar (w 1) (w 2)
      have e := Real.sin_sq_add_cos_sq φ
      have hR := (OrthogonalGroups.normalForm_mem (.inl rfl) φ).1
      obtain ⟨b, hb⟩ := h₁.change_basis hR
      have hM : (OrthogonalGroups.normalForm 1 φ)ᵀ * OrthogonalGroups.normalForm (-1) θ *
          OrthogonalGroups.normalForm 1 φ = !![-1, 0, 0; 0, 1, 0; 0, 0, 1] := by
        ext i j
        fin_cases i <;> fin_cases j <;>
          simp [OrthogonalGroups.normalForm, Matrix.mul_apply, Fin.sum_univ_three, hθ, hs]
        · linear_combination e
        · ring
        · ring
        · linear_combination e
      rw [hM] at hb
      obtain ⟨O', hO'⟩ := hb.move_origin ![w 0 / 2, 0, 0]
      refine ⟨O', b, .inr (.inr ⟨hdet, r, fun p => ?_⟩)⟩
      have e0 := congrFun (hO' p) 0
      have e1 := congrFun (hO' p) 1
      have e2 := congrFun (hO' p) 2
      simp only [Pi.add_apply, Pi.sub_apply, mulVec, dotProduct, Fin.sum_univ_three] at e0 e1 e2
      simp [OrthogonalGroups.normalForm, Fin.sum_univ_three, h1, h2] at e0 e1 e2
      exact ⟨by rw [e0]; ring, by rw [e1]; linear_combination r * e, by rw [e2]; ring⟩
  · obtain ⟨c, d, hc, hd'⟩ := solve_rotation hθ (w 1) (w 2)
    rcases hdet with hdet | hdet
    · rw [hdet] at h₁
      obtain ⟨O', hO'⟩ := h₁.move_origin ![0, c, d]
      refine ⟨O', b₁, .inl ⟨hdet, w 0, θ, fun p => ?_⟩⟩
      have e0 := congrFun (hO' p) 0
      have e1 := congrFun (hO' p) 1
      have e2 := congrFun (hO' p) 2
      simp only [Pi.add_apply, Pi.sub_apply, mulVec, dotProduct, Fin.sum_univ_three] at e0 e1 e2
      simp [OrthogonalGroups.normalForm, Fin.sum_univ_three] at e0 e1 e2
      exact ⟨by rw [e0], by rw [e1]; linear_combination hc, by rw [e2]; linear_combination hd'⟩
    · rw [hdet] at h₁
      obtain ⟨O', hO'⟩ := h₁.move_origin ![w 0 / 2, c, d]
      refine ⟨O', b₁, .inr (.inl ⟨hdet, θ, fun p => ?_⟩)⟩
      have e0 := congrFun (hO' p) 0
      have e1 := congrFun (hO' p) 1
      have e2 := congrFun (hO' p) 2
      simp only [Pi.add_apply, Pi.sub_apply, mulVec, dotProduct, Fin.sum_univ_three] at e0 e1 e2
      simp [OrthogonalGroups.normalForm, Fin.sum_univ_three] at e0 e1 e2
      exact ⟨by rw [e0]; ring, by rw [e1]; linear_combination hc, by rw [e2]; linear_combination hd'⟩

end Undergrad.Isometries
