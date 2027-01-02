import Undergrad.GeometrySymmetry
import Undergrad.GeometryIsometries

/-! # The symmetry group of the cube (complement to entry 36) -/

open Module

namespace Undergrad.Cube

/-- Three-dimensional Euclidean space. -/
abbrev E3 := EuclideanSpace ℝ (Fin 3)

/-- The eight vertices `(±1, ±1, ±1)` of the cube. -/
def cube : Set E3 := {x | ∀ k, x k = 1 ∨ x k = -1}

/-- Four vertices, one on each long diagonal. -/
def D : Matrix (Fin 4) (Fin 3) ℝ := !![1, 1, 1; 1, -1, -1; -1, 1, -1; -1, -1, 1]

/-- The vertex `i` of the inscribed regular tetrahedron. -/
noncomputable def d (i : Fin 4) : E3 := WithLp.toLp 2 (D i)

/-- The coordinates along the four diagonals. -/
def c (x : E3) (j : Fin 4) : ℝ := ∑ k, D j k * x k

/-- The point with given coordinates along the four diagonals. -/
noncomputable def R (u : Fin 4 → ℝ) : E3 := WithLp.toLp 2 fun k => (∑ j, u j * D j k) / 4

theorem R_c (x : E3) : R (c x) = x := by
  ext k
  fin_cases k <;> simp [R, c, D, Fin.sum_univ_succ] <;> ring

theorem sum_c (x : E3) : ∑ j, c x j = 0 := by
  simp [c, D, Fin.sum_univ_succ]; ring

theorem c_R {u : Fin 4 → ℝ} (hu : ∑ j, u j = 0) : c (R u) = u := by
  rw [Fin.sum_univ_four] at hu
  funext j
  fin_cases j <;> simp [R, c, D, Fin.sum_univ_succ] <;> linarith

theorem c_injective : Function.Injective c := fun x y h => by rw [← R_c x, h, R_c]

theorem c_add (x y : E3) : c (x + y) = c x + c y := by
  funext j; simp [c, mul_add, Finset.sum_add_distrib]

theorem c_smul (r : ℝ) (x : E3) : c (r • x) = r • c x := by
  funext j; simp only [c, PiLp.smul_apply, smul_eq_mul, Pi.smul_apply, Finset.mul_sum]
  exact Finset.sum_congr rfl fun _ _ => by ring

theorem norm_sq (x : E3) : ‖x‖ ^ 2 = (∑ j, c x j ^ 2) / 4 := by
  rw [EuclideanSpace.norm_sq_eq]
  simp [c, D, Fin.sum_univ_succ]; ring

theorem c_d (i j : Fin 4) : c (d i) j = if i = j then 3 else -1 := by
  fin_cases i <;> fin_cases j <;> simp [c, d, D, Fin.sum_univ_succ] <;> norm_num

theorem mem_cube_iff {x : E3} : x ∈ cube ↔ ∃ (ε : ℤˣ) (i : Fin 4), x = ((ε : ℤ) : ℝ) • d i := by
  constructor
  · intro h
    have e : x = WithLp.toLp 2 ![x 0, x 1, x 2] := by ext k; fin_cases k <;> rfl
    rw [e]
    rcases h 0 with h0 | h0 <;> rcases h 1 with h1 | h1 <;> rcases h 2 with h2 | h2 <;>
      rw [h0, h1, h2]
    · exact ⟨1, 0, by ext k; fin_cases k <;> simp [d, D]⟩
    · exact ⟨-1, 3, by ext k; fin_cases k <;> simp [d, D]⟩
    · exact ⟨-1, 2, by ext k; fin_cases k <;> simp [d, D]⟩
    · exact ⟨1, 1, by ext k; fin_cases k <;> simp [d, D]⟩
    · exact ⟨-1, 1, by ext k; fin_cases k <;> simp [d, D]⟩
    · exact ⟨1, 2, by ext k; fin_cases k <;> simp [d, D]⟩
    · exact ⟨1, 3, by ext k; fin_cases k <;> simp [d, D]⟩
    · exact ⟨-1, 0, by ext k; fin_cases k <;> simp [d, D]⟩
  · rintro ⟨ε, i, rfl⟩ k
    rcases Int.units_eq_one_or ε with rfl | rfl <;> fin_cases i <;> fin_cases k <;> simp [d, D]

theorem sum_perm (σ : Equiv.Perm (Fin 4)) (x : E3) : ∑ j, (c x ∘ σ.symm) j = 0 := by
  rw [← sum_c x]; exact Equiv.sum_comp σ.symm (c x)

theorem sign_sq (ε : ℤˣ) : ((ε : ℤ) : ℝ) * ((ε : ℤ) : ℝ) = 1 := by
  rcases Int.units_eq_one_or ε with rfl | rfl <;> norm_num

/-- The isometry permuting the diagonals by `σ`, composed with `ε = ±1`. -/
noncomputable def act (g : Equiv.Perm (Fin 4) × ℤˣ) (x : E3) : E3 :=
  ((g.2 : ℤ) : ℝ) • R (c x ∘ g.1.symm)

theorem c_act (g : Equiv.Perm (Fin 4) × ℤˣ) (x : E3) (j : Fin 4) :
    c (act g x) j = ((g.2 : ℤ) : ℝ) * c x (g.1.symm j) := by
  rw [act, c_smul, c_R (sum_perm _ _)]; rfl

theorem act_mul (g h : Equiv.Perm (Fin 4) × ℤˣ) (x : E3) : act (g * h) x = act g (act h x) := by
  apply c_injective
  funext j
  rw [c_act, c_act, c_act, ← mul_assoc]
  congr 1
  push_cast [Prod.snd_mul, Units.val_mul]; rfl

theorem act_one (x : E3) : act 1 x = x := by
  apply c_injective
  funext j
  rw [c_act, Prod.snd_one, Prod.fst_one, Units.val_one, Int.cast_one, one_mul]; rfl

/-- `act g` as a linear isometry. -/
noncomputable def Φ (g : Equiv.Perm (Fin 4) × ℤˣ) : E3 ≃ₗᵢ[ℝ] E3 where
  toFun := act g
  invFun := act g⁻¹
  left_inv x := by rw [← act_mul, inv_mul_cancel, act_one]
  right_inv x := by rw [← act_mul, mul_inv_cancel, act_one]
  map_add' x y := by
    apply c_injective; funext j
    rw [c_add, Pi.add_apply, c_act, c_act, c_act, c_add, Pi.add_apply, mul_add]
  map_smul' r x := by
    apply c_injective; funext j
    rw [c_act, c_smul, RingHom.id_apply, c_smul, Pi.smul_apply, Pi.smul_apply, c_act, smul_eq_mul,
      smul_eq_mul]; ring
  norm_map' x := by
    change ‖act g x‖ = ‖x‖
    rw [← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _), norm_sq, norm_sq]
    congr 1
    rw [← Equiv.sum_comp g.1.symm fun j => c x j ^ 2]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [c_act, mul_pow, sq ((g.2 : ℤ) : ℝ), sign_sq, one_mul]

theorem act_d (g : Equiv.Perm (Fin 4) × ℤˣ) (i : Fin 4) :
    act g (d i) = ((g.2 : ℤ) : ℝ) • d (g.1 i) := by
  apply c_injective; funext j
  rw [c_act, c_smul, Pi.smul_apply, smul_eq_mul, c_d, c_d]
  simp only [Equiv.eq_symm_apply]

theorem act_mem (g : Equiv.Perm (Fin 4) × ℤˣ) {x : E3} (hx : x ∈ cube) : act g x ∈ cube := by
  obtain ⟨ε, i, rfl⟩ := mem_cube_iff.1 hx
  refine mem_cube_iff.2 ⟨ε * g.2, g.1 i, ?_⟩
  change Φ g _ = _
  rw [map_smul]
  change _ • act g (d i) = _
  rw [act_d, smul_smul]; push_cast; rfl

open Undergrad.Symmetry Undergrad.Isometries

/-- The symmetries of the cube obtained from the permutations of the diagonals and the sign. -/
noncomputable def Ψ : Equiv.Perm (Fin 4) × ℤˣ →* stab cube where
  toFun g := ⟨(Φ g).toAffineIsometryEquiv, by
    rw [mem_stab]
    change act g '' cube = cube
    refine Set.Subset.antisymm (Set.image_subset_iff.2 fun x hx => act_mem g hx) fun x hx =>
      ⟨act g⁻¹ x, act_mem _ hx, ?_⟩
    rw [← act_mul, mul_inv_cancel, act_one]⟩
  map_one' := by ext x : 2; exact act_one x
  map_mul' g h := by ext x : 2; exact act_mul g h x

theorem Ψ_apply (g : Equiv.Perm (Fin 4) × ℤˣ) (x : E3) : (Ψ g).1 x = act g x := rfl

theorem sign_smul_d {ε ε' : ℤˣ} {i j : Fin 4} (h : ((ε : ℤ) : ℝ) • d i = ((ε' : ℤ) : ℝ) • d j) :
    ε = ε' ∧ i = j := by
  have h1 := fun k => congrFun (congrArg c h) k
  simp only [c_smul, Pi.smul_apply, smul_eq_mul, c_d] at h1
  have hi := h1 i
  have hj := h1 j
  have hc : j = i ↔ i = j := eq_comm
  rcases Int.units_eq_one_or ε with rfl | rfl <;> rcases Int.units_eq_one_or ε' with rfl | rfl <;>
    by_cases hij : i = j <;> simp only [hc, hij, if_true, if_false] at hi hj ⊢ <;>
    first | (norm_num at hi; done) | (norm_num at hj; done) | simp

theorem Ψ_injective : Function.Injective Ψ := by
  intro g h hgh
  have h1 : ∀ x, act g x = act h x := fun x => by rw [← Ψ_apply, hgh, Ψ_apply]
  have h2 : ∀ i, g.2 = h.2 ∧ g.1 i = h.1 i := fun i =>
    sign_smul_d (by rw [← act_d, h1, act_d])
  exact Prod.ext (Equiv.ext fun i => (h2 i).2) (h2 0).1

theorem eq_sum (x : E3) : x = ∑ j, (c x j / 4) • d j := by
  apply c_injective
  have h := sum_c x
  rw [Fin.sum_univ_four] at h
  rw [Fin.sum_univ_four]
  funext k
  simp only [c_add, c_smul, Pi.add_apply, Pi.smul_apply, smul_eq_mul, c_d]
  fin_cases k <;> simp <;> linarith

theorem antipode {u v : E3} (hu : u ∈ cube) (hv : v ∈ cube) (h : dist u v ^ 2 = 12) : v = -u := by
  rw [dist_eq_norm, EuclideanSpace.norm_sq_eq, Fin.sum_univ_three] at h
  simp only [PiLp.sub_apply, Real.norm_eq_abs, sq_abs] at h
  ext k
  rw [PiLp.neg_apply]
  rcases hu 0 with h0 | h0 <;> rcases hu 1 with h1 | h1 <;> rcases hu 2 with h2 | h2 <;>
  rcases hv 0 with g0 | g0 <;> rcases hv 1 with g1 | g1 <;> rcases hv 2 with g2 | g2 <;>
  rw [h0, h1, h2, g0, g1, g2] at h <;> norm_num at h <;>
  fin_cases k <;> simp [h0, h1, h2, g0, g1, g2]

theorem map_zero_of_mem {f : E3 ≃ᵃⁱ[ℝ] E3} (hf : f ∈ stab cube) : f 0 = 0 := by
  have hm : ∀ x ∈ cube, f x ∈ cube := fun x hx => (mem_stab.1 hf).subset ⟨x, hx, rfl⟩
  have h0 : d 0 ∈ cube := mem_cube_iff.2 ⟨1, 0, by simp⟩
  have h1 : -d 0 ∈ cube := mem_cube_iff.2 ⟨-1, 0, by simp⟩
  have h2 : f (-d 0) = -f (d 0) := by
    refine antipode (hm _ h0) (hm _ h1) ?_
    rw [f.dist_map, dist_eq_norm, EuclideanSpace.norm_sq_eq]
    simp [d, D, Fin.sum_univ_three]; norm_num
  have h3 : f (midpoint ℝ (d 0) (-d 0)) = midpoint ℝ (f (d 0)) (f (-d 0)) :=
    f.toAffineEquiv.map_midpoint _ _
  rwa [h2, midpoint_self_neg, midpoint_self_neg] at h3

theorem Ψ_surjective : Function.Surjective Ψ := by
  rintro ⟨f, hf⟩
  have hm : ∀ x ∈ cube, f x ∈ cube := fun x hx => (mem_stab.1 hf).subset ⟨x, hx, rfl⟩
  have h0 := map_zero_of_mem hf
  let L := f.linearIsometryEquiv
  have hL : ∀ x, f x = L x := fun x => by
    have := f.map_vadd 0 x
    simpa [h0] using this
  have hd : ∀ i, ∃ p : ℤˣ × Fin 4, L (d i) = ((p.1 : ℤ) : ℝ) • d p.2 := fun i => by
    obtain ⟨ε, j, h⟩ := mem_cube_iff.1 (hm (d i) (mem_cube_iff.2 ⟨1, i, by simp⟩))
    exact ⟨(ε, j), by rw [← hL, h]⟩
  choose p hp using hd
  have hin : ∀ x i, inner ℝ (d i) x = c x i := fun x i => by
    simp [d, c, PiLp.inner_apply, mul_comm]
  have key : ∀ i j, i ≠ j → (p i).2 ≠ (p j).2 ∧ (p i).1 = (p j).1 := fun i j hij => by
    have h1 : inner ℝ (L (d i)) (L (d j)) = inner ℝ (d i) (d j) := L.inner_map_map _ _
    rw [hp, hp, real_inner_smul_left, real_inner_smul_right, hin, hin, c_d, c_d,
      ite_eq_right (Ne.symm hij)] at h1
    have hc : (p i).2 = (p j).2 ↔ (p j).2 = (p i).2 := eq_comm
    rcases Int.units_eq_one_or (p i).1 with e | e <;> rcases Int.units_eq_one_or (p j).1 with e' | e' <;>
      by_cases hij' : (p j).2 = (p i).2 <;> simp only [e, e', hc, ne_eq, hij', if_true, if_false] at h1 ⊢ <;>
      first | (norm_num at h1; done) | simp
  have hinj : Function.Injective fun i => (p i).2 := fun i j h => by
    by_contra hij; exact (key i j hij).1 h
  have hε : ∀ i, (p i).1 = (p 0).1 := fun i => by
    by_cases h : i = 0
    · rw [h]
    · exact (key i 0 h).2
  let σ : Equiv.Perm (Fin 4) := Equiv.ofBijective _ (Finite.injective_iff_bijective.1 hinj)
  refine ⟨(σ, (p 0).1), ?_⟩
  ext x : 2
  change Φ _ x = f x
  rw [hL, eq_sum x, map_sum, map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [map_smul, map_smul, hp, hε i]
  congr 1
  exact act_d _ _

/-- The determinant of the symmetry attached to a permutation of the diagonals is its signature. -/
theorem det_perm (σ : Equiv.Perm (Fin 4)) :
    detHom E3 E3 (Ψ (σ, 1)).1 = ((Equiv.Perm.sign σ : ℤ) : ℝ) := by
  let δ : Equiv.Perm (Fin 4) →* ℝ :=
    ((detHom E3 E3).comp ((stab cube).subtype.comp Ψ)).comp (MonoidHom.inl _ _)
  change δ σ = _
  have h23 : δ (Equiv.swap 2 3) = -1 := by
    change LinearMap.det ((Ψ (Equiv.swap 2 3, 1)).1.linearIsometryEquiv.toLinearEquiv : E3 →ₗ[ℝ] E3) = _
    rw [← LinearMap.det_toMatrix (EuclideanSpace.basisFun (Fin 3) ℝ).toBasis]
    have : LinearMap.toMatrix (EuclideanSpace.basisFun (Fin 3) ℝ).toBasis
        (EuclideanSpace.basisFun (Fin 3) ℝ).toBasis
        ((Ψ (Equiv.swap 2 3, 1)).1.linearIsometryEquiv.toLinearEquiv : E3 →ₗ[ℝ] E3) =
        !![1, 0, 0; 0, 0, 1; 0, 1, 0] := by
      ext i j
      rw [LinearMap.toMatrix_apply]
      change act (Equiv.swap 2 3, 1) _ i = _
      have e2 : (Equiv.swap (2 : Fin 4) 3) 0 = 0 := by decide
      have e3 : (Equiv.swap (2 : Fin 4) 3) 1 = 1 := by decide
      have e4 : (Equiv.swap (2 : Fin 4) 3) 2 = 3 := by decide
      have e5 : (Equiv.swap (2 : Fin 4) 3) 3 = 2 := by decide
      fin_cases i <;> fin_cases j <;>
        simp [act, R, c, Fin.sum_univ_three, Fin.sum_univ_four, e2, e3, e4, e5] <;> simp [D] <;> norm_num
    rw [this, Matrix.det_fin_three]; simp
  have hsw : ∀ x y : Fin 4, x ≠ y → δ (Equiv.swap x y) = -1 := fun x y hxy => by
    have h1 := δ.map_isConj (Equiv.Perm.isConj_swap hxy (show (2 : Fin 4) ≠ 3 by decide))
    rw [isConj_iff_eq.1 h1, h23]
  induction σ using Equiv.Perm.swap_induction_on with
  | one => simp
  | swap_mul f x y hxy ih =>
    rw [map_mul, ih, hsw x y hxy, Equiv.Perm.sign_mul, Equiv.Perm.sign_swap hxy]
    push_cast; ring

theorem det_Ψ (g : Equiv.Perm (Fin 4) × ℤˣ) :
    detHom E3 E3 (Ψ g).1 = ((g.2 : ℤ) : ℝ) * ((Equiv.Perm.sign g.1 : ℤ) : ℝ) := by
  have h1 : detHom E3 E3 (Ψ (1, g.2)).1 = ((g.2 : ℤ) : ℝ) := by
    change LinearMap.det ((Ψ (1, g.2)).1.linearIsometryEquiv.toLinearEquiv : E3 →ₗ[ℝ] E3) = _
    have : ((Ψ (1, g.2)).1.linearIsometryEquiv.toLinearEquiv : E3 →ₗ[ℝ] E3) =
        ((g.2 : ℤ) : ℝ) • LinearMap.id := by
      ext x : 1
      change act (1, g.2) x = ((g.2 : ℤ) : ℝ) • x
      rw [act]; congr 1; exact R_c x
    rw [this, LinearMap.det_smul, LinearMap.det_id, finrank_euclideanSpace_fin]
    rcases Int.units_eq_one_or g.2 with e | e <;> rw [e] <;> norm_num
  have h2 : g = (1, g.2) * (g.1, 1) := by simp
  conv_lhs => rw [h2, map_mul]
  rw [Subgroup.coe_mul, map_mul, h1, det_perm]

/-- The rotations of the cube: its symmetries of determinant `1`. -/
noncomputable def rotations : Subgroup (E3 ≃ᵃⁱ[ℝ] E3) := stab cube ⊓ (detHom E3 E3).ker

/-- The symmetry group of the cube is `S₄ × {±1}`: a symmetry is determined by the permutation of the four
long diagonals it induces, and a sign. -/
noncomputable def symmetryEquiv : Equiv.Perm (Fin 4) × ℤˣ ≃* stab cube :=
  MulEquiv.ofBijective Ψ ⟨Ψ_injective, Ψ_surjective⟩

/-- The group of rotations of the cube is `S₄`. -/
noncomputable def rotationEquiv : Equiv.Perm (Fin 4) ≃* rotations :=
  MulEquiv.ofBijective
    (MonoidHom.codRestrict
      (((stab cube).subtype.comp Ψ).comp ((MonoidHom.id _).prod Equiv.Perm.sign)) rotations fun σ => by
        refine ⟨(Ψ (σ, Equiv.Perm.sign σ)).2, ?_⟩
        change detHom E3 E3 (Ψ (σ, Equiv.Perm.sign σ)).1 = 1
        rw [det_Ψ, sign_sq])
    (by
      constructor
      · intro σ τ h
        have h1 : Ψ (σ, Equiv.Perm.sign σ) = Ψ (τ, Equiv.Perm.sign τ) :=
          Subtype.ext (congrArg (fun r : rotations => r.1) h)
        exact congrArg Prod.fst (Ψ_injective h1)
      · rintro ⟨f, hf, hd⟩
        obtain ⟨⟨σ, ε⟩, hg⟩ := Ψ_surjective ⟨f, hf⟩
        have h1 : detHom E3 E3 f = 1 := hd
        have h2 := det_Ψ (σ, ε)
        rw [hg, h1] at h2
        have h3 : Equiv.Perm.sign σ = ε := by
          rcases Int.units_eq_one_or ε with e | e <;>
            rcases Int.units_eq_one_or (Equiv.Perm.sign σ) with e' | e' <;>
            simp only [e, e'] at h2 ⊢ <;> norm_num at h2
        refine ⟨σ, Subtype.ext ?_⟩
        change (Ψ (σ, Equiv.Perm.sign σ)).1 = f
        rw [h3, hg])

/-- **Entry 36, the cube.** Let `cube` be the set of the eight points `(±1, ±1, ±1)` of Euclidean space.
The group of all the isometries of space preserving this set has order `48` and is isomorphic to
`S₄ × ℤ/2`; its rotations (the elements of determinant `1`) form a group of order `24` isomorphic
to `S₄`. -/
theorem cube_symmetry_group :
    Nat.card (stab cube) = 48 ∧
    Nonempty (stab cube ≃* Equiv.Perm (Fin 4) × Multiplicative (ZMod 2)) ∧
    Nat.card rotations = 24 ∧ Nonempty (rotations ≃* Equiv.Perm (Fin 4)) := by
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have h2 : ℤˣ ≃* Multiplicative (ZMod 2) := mulEquivOfPrimeCardEq (p := 2)
    (by rw [Nat.card_eq_fintype_card]; rfl) (by rw [Nat.card_eq_fintype_card]; rfl)
  refine ⟨?_, ⟨symmetryEquiv.symm.trans ((MulEquiv.refl _).prodCongr h2)⟩, ?_, ⟨rotationEquiv.symm⟩⟩
  · rw [← Nat.card_congr symmetryEquiv.toEquiv, Nat.card_eq_fintype_card]; decide
  · rw [← Nat.card_congr rotationEquiv.toEquiv, Nat.card_eq_fintype_card]; decide

end Undergrad.Cube
