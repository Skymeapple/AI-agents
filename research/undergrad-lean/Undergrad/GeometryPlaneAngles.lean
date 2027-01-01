import Mathlib

/-! # Angles between planes of three-dimensional Euclidean space (entry 35) -/

open Module
open scoped InnerProductSpace Real Affine

namespace Undergrad.PlaneAngles

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
  [NormedAddTorsor V P]

/-- The (unoriented, acute or right) angle between the lines directed by `u` and `v`. -/
noncomputable def lineAngle (u v : V) : ℝ := Real.arccos (|⟪u, v⟫_ℝ| / (‖u‖ * ‖v‖))

/-- `H` is a plane. -/
def IsPlane (H : AffineSubspace ℝ P) : Prop := (H : Set P).Nonempty ∧ finrank ℝ H.direction = 2

/-- `n` is a normal vector of `H`. -/
def IsNormal (H : AffineSubspace ℝ P) (n : V) : Prop := n ≠ 0 ∧ n ∈ H.directionᗮ

open Classical in
/-- The angle between two planes of space: the angle between the lines directed by normal vectors. It does
not depend on the normal vectors by `planeAngle_eq`. -/
noncomputable def planeAngle (H K : AffineSubspace ℝ P) : ℝ :=
  if h : (∃ n, IsNormal H n) ∧ ∃ m, IsNormal K m then lineAngle h.1.choose h.2.choose else 0

theorem lineAngle_smul {a b : ℝ} (ha : a ≠ 0) (hb : b ≠ 0) (u v : V) :
    lineAngle (a • u) (b • v) = lineAngle u v := by
  unfold lineAngle
  congr 1
  rw [inner_smul_left, inner_smul_right, norm_smul, norm_smul, abs_mul, abs_mul, Real.norm_eq_abs,
    Real.norm_eq_abs, show |a| * ‖u‖ * (|b| * ‖v‖) = (|a| * |b|) * (‖u‖ * ‖v‖) by ring, ← mul_assoc]
  exact mul_div_mul_left _ _ (mul_ne_zero (abs_ne_zero.2 ha) (abs_ne_zero.2 hb))

section

variable (hV : finrank ℝ V = 3)
include hV

theorem finrank_normal {H : AffineSubspace ℝ P} (hH : IsPlane H) : finrank ℝ H.directionᗮ = 1 := by
  have : FiniteDimensional ℝ V := .of_finrank_pos (by omega)
  have h1 := H.direction.finrank_add_finrank_orthogonal
  have h2 := hH.2
  omega

theorem exists_normal {H : AffineSubspace ℝ P} (hH : IsPlane H) : ∃ n, IsNormal H n := by
  have h := finrank_normal hV hH
  have : Nontrivial H.directionᗮ := nontrivial_of_finrank_pos (R := ℝ) (by rw [h]; norm_num)
  obtain ⟨n, hn⟩ := exists_ne (0 : H.directionᗮ)
  exact ⟨n, fun h => hn (Subtype.ext h), n.2⟩

theorem normal_eq_smul {H : AffineSubspace ℝ P} (hH : IsPlane H) {n n' : V} (hn : IsNormal H n)
    (hn' : IsNormal H n') : ∃ c : ℝ, c ≠ 0 ∧ n' = c • n := by
  have h := (finrank_eq_one_iff_of_nonzero' (⟨n, hn.2⟩ : H.directionᗮ)
    (fun h => hn.1 (congrArg Subtype.val h))).1 (finrank_normal hV hH) ⟨n', hn'.2⟩
  obtain ⟨c, hc⟩ := h
  have hc' : c • n = n' := congrArg Subtype.val hc
  refine ⟨c, ?_, hc'.symm⟩
  rintro rfl
  exact hn'.1 (by rw [← hc', zero_smul])

/-- **Entry 35, angle between planes.** In a three-dimensional Euclidean space, the angle between the
planes `H` and `K` is `arccos (|⟪n, m⟫| / (‖n‖ ‖m‖))` for any choice of normal vectors `n` of `H` and `m`
of `K`. -/
theorem planeAngle_eq {H K : AffineSubspace ℝ P} (hH : IsPlane H) (hK : IsPlane K) {n m : V}
    (hn : IsNormal H n) (hm : IsNormal K m) :
    planeAngle H K = Real.arccos (|⟪n, m⟫_ℝ| / (‖n‖ * ‖m‖)) := by
  have h : (∃ n, IsNormal H n) ∧ ∃ m, IsNormal K m := ⟨⟨n, hn⟩, ⟨m, hm⟩⟩
  obtain ⟨a, ha, ha'⟩ := normal_eq_smul hV hH hn h.1.choose_spec
  obtain ⟨b, hb, hb'⟩ := normal_eq_smul hV hK hm h.2.choose_spec
  rw [planeAngle, dite_eq_left h, ha', hb', lineAngle_smul ha hb]
  rfl

/-- **Entry 35.** The angle between planes is symmetric and lies in `[0, π/2]`; it is `0` iff the planes
are parallel, and `π/2` iff they are perpendicular, i.e. iff each of them contains the normal direction of
the other. -/
theorem planeAngle_properties {H K : AffineSubspace ℝ P} (hH : IsPlane H) (hK : IsPlane K) :
    planeAngle H K = planeAngle K H ∧ 0 ≤ planeAngle H K ∧ planeAngle H K ≤ π / 2 ∧
    (planeAngle H K = 0 ↔ H ∥ K) ∧ (planeAngle H K = π / 2 ↔ H.directionᗮ ≤ K.direction) := by
  have : FiniteDimensional ℝ V := .of_finrank_pos (by omega)
  obtain ⟨n, hn⟩ := exists_normal hV hH
  obtain ⟨m, hm⟩ := exists_normal hV hK
  have hnm : 0 < ‖n‖ * ‖m‖ := mul_pos (norm_pos_iff.2 hn.1) (norm_pos_iff.2 hm.1)
  rw [planeAngle_eq hV hH hK hn hm, planeAngle_eq hV hK hH hm hn]
  refine ⟨by rw [real_inner_comm, mul_comm ‖n‖], Real.arccos_nonneg _,
    Real.arccos_le_pi_div_two.2 (by positivity), ?_, ?_⟩
  · rw [Real.arccos_eq_zero, one_le_div hnm]
    have h1 : ‖n‖ * ‖m‖ ≤ |⟪n, m⟫_ℝ| ↔ ∃ r : ℝ, r ≠ 0 ∧ m = r • n := by
      rw [← abs_real_inner_div_norm_mul_norm_eq_one_iff n m |>.trans (and_iff_right hn.1), abs_div,
        abs_of_pos hnm, div_eq_one_iff_eq hnm.ne']
      exact ⟨fun h => le_antisymm (abs_real_inner_le_norm n m) h, fun h => h.ge⟩
    rw [h1, AffineSubspace.parallel_iff_direction_eq_and_eq_bot_iff_eq_bot,
      and_iff_left (iff_of_false ((AffineSubspace.nonempty_iff_ne_bot _).1 hH.1)
        ((AffineSubspace.nonempty_iff_ne_bot _).1 hK.1))]
    constructor
    · rintro ⟨r, hr, rfl⟩
      have h2 : K.directionᗮ = H.directionᗮ := by
        refine le_antisymm (fun x hx => ?_) fun x hx => ?_
        · by_cases h0 : x = 0
          · rw [h0]; exact zero_mem _
          · obtain ⟨c, -, rfl⟩ := normal_eq_smul hV hK hm ⟨h0, hx⟩
            exact Submodule.smul_mem _ _ (Submodule.smul_mem _ _ hn.2)
        · by_cases h0 : x = 0
          · rw [h0]; exact zero_mem _
          · obtain ⟨c, -, rfl⟩ := normal_eq_smul hV hH hn ⟨h0, hx⟩
            have := Submodule.smul_mem _ (c * r⁻¹) hm.2
            rwa [smul_smul, mul_assoc, inv_mul_cancel₀ hr, mul_one] at this
      rw [← H.direction.orthogonal_orthogonal, ← h2, K.direction.orthogonal_orthogonal]
    · intro h
      obtain ⟨r, hr, h⟩ := normal_eq_smul hV hH hn (n' := m) ⟨hm.1, by rw [h]; exact hm.2⟩
      exact ⟨r, hr, h⟩
  · rw [Real.arccos_eq_pi_div_two, div_eq_zero_iff, or_iff_left hnm.ne', abs_eq_zero]
    rw [← K.direction.orthogonal_orthogonal]
    constructor
    · intro h x hx
      by_cases h0 : x = 0
      · rw [h0]; exact zero_mem _
      obtain ⟨c, -, rfl⟩ := normal_eq_smul hV hH hn ⟨h0, hx⟩
      intro y hy
      by_cases h0 : y = 0
      · rw [h0, inner_zero_left]
      obtain ⟨c', -, rfl⟩ := normal_eq_smul hV hK hm ⟨h0, hy⟩
      rw [inner_smul_left, inner_smul_right, real_inner_comm, h]; simp
    · intro h
      rw [real_inner_comm]
      exact h hn.2 m hm.2

/-- Three nonzero pairwise orthogonal vectors form an orthogonal basis of space. -/
theorem inner_eq_sum {d n u : V} (hd : d ≠ 0) (hn : n ≠ 0) (hu : u ≠ 0) (hdn : ⟪d, n⟫_ℝ = 0)
    (hdu : ⟪d, u⟫_ℝ = 0) (hnu : ⟪n, u⟫_ℝ = 0) (x y : V) :
    ⟪x, y⟫_ℝ = ⟪x, d⟫_ℝ * ⟪d, y⟫_ℝ / ‖d‖ ^ 2 + ⟪x, n⟫_ℝ * ⟪n, y⟫_ℝ / ‖n‖ ^ 2 +
      ⟪x, u⟫_ℝ * ⟪u, y⟫_ℝ / ‖u‖ ^ 2 := by
  have : FiniteDimensional ℝ V := .of_finrank_pos (by omega)
  let w : Fin 3 → V := ![‖d‖⁻¹ • d, ‖n‖⁻¹ • n, ‖u‖⁻¹ • u]
  have hd' := norm_ne_zero_iff.2 hd
  have hn' := norm_ne_zero_iff.2 hn
  have hu' := norm_ne_zero_iff.2 hu
  have hw : Orthonormal ℝ w := by
    constructor
    · intro i; fin_cases i <;> simp [w, norm_smul, hd', hn', hu']
    · intro i j hij
      fin_cases i <;> fin_cases j <;> first
        | exact absurd rfl hij
        | simp [w, inner_smul_left, inner_smul_right, hdn, hdu, hnu, real_inner_comm d n,
            real_inner_comm d u, real_inner_comm n u]
  have hsp : ⊤ ≤ Submodule.span ℝ (Set.range w) :=
    (hw.linearIndependent.span_eq_top_of_card_eq_finrank' (by simp [hV])).ge
  rw [← (OrthonormalBasis.mk hw hsp).sum_inner_mul_inner x y, OrthonormalBasis.coe_mk,
    Fin.sum_univ_three]
  simp only [w, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, inner_smul_left,
    inner_smul_right, conj_trivial]
  field_simp

/-- **Entry 35, angle read on perpendiculars to the common line.** Let `d ≠ 0` direct the intersection of
two planes `H` and `K`, and let `u`, `v` be nonzero vectors of `H`, `K` orthogonal to `d`. Then the
angle between `H` and `K` is the angle between the lines directed by `u` and `v`. -/
theorem planeAngle_eq_lineAngle {H K : AffineSubspace ℝ P} (hH : IsPlane H) (hK : IsPlane K)
    {d u v : V} (hd : d ≠ 0) (hdH : d ∈ H.direction) (hdK : d ∈ K.direction)
    (hu : u ≠ 0) (huH : u ∈ H.direction) (hdu : ⟪d, u⟫_ℝ = 0)
    (hv : v ≠ 0) (hvK : v ∈ K.direction) (hdv : ⟪d, v⟫_ℝ = 0) :
    planeAngle H K = lineAngle u v := by
  obtain ⟨n, hn⟩ := exists_normal hV hH
  obtain ⟨m, hm⟩ := exists_normal hV hK
  rw [planeAngle_eq hV hH hK hn hm, lineAngle]
  congr 1
  have hdn : ⟪d, n⟫_ℝ = 0 := hn.2 d hdH
  have hnu : ⟪n, u⟫_ℝ = 0 := by rw [real_inner_comm]; exact hn.2 u huH
  have hdm : ⟪d, m⟫_ℝ = 0 := hm.2 d hdK
  have hvm : ⟪m, v⟫_ℝ = 0 := by rw [real_inner_comm]; exact hm.2 v hvK
  have key := inner_eq_sum hV hd hn.1 hu hdn hdu hnu
  have e1 := key m m
  have e2 := key v v
  have e3 := key m v
  rw [real_inner_self_eq_norm_sq] at e1 e2
  rw [real_inner_comm d m, hdm] at e1 e3
  rw [real_inner_comm d v, hdv] at e2
  rw [hvm] at e3
  rw [real_inner_comm n m, real_inner_comm u m] at e1 e3
  rw [real_inner_comm n v, real_inner_comm u v] at e2
  have hN := norm_pos_iff.2 hn.1
  have hU := norm_pos_iff.2 hu
  have hM := norm_pos_iff.2 hm.1
  have hW := norm_pos_iff.2 hv
  generalize ⟪n, m⟫_ℝ = a at *
  generalize ⟪u, m⟫_ℝ = b at *
  generalize ⟪n, v⟫_ℝ = c at *
  generalize ⟪u, v⟫_ℝ = e at *
  generalize ‖n‖ = N at *
  generalize ‖u‖ = U at *
  generalize ‖m‖ = M at *
  generalize ‖v‖ = W at *
  have f1 : M ^ 2 * N ^ 2 * U ^ 2 = a ^ 2 * U ^ 2 + b ^ 2 * N ^ 2 := by
    rw [e1]; field_simp; ring
  have f2 : W ^ 2 * N ^ 2 * U ^ 2 = c ^ 2 * U ^ 2 + e ^ 2 * N ^ 2 := by
    rw [e2]; field_simp; ring
  have f3 : a * c * U ^ 2 + b * e * N ^ 2 = 0 := by
    have h1 : a * c * U ^ 2 + b * e * N ^ 2 =
        (0 * ⟪d, v⟫_ℝ / ‖d‖ ^ 2 + a * c / N ^ 2 + b * e / U ^ 2) * (N ^ 2 * U ^ 2) := by
      field_simp; ring
    rw [h1, ← e3, zero_mul]
  have f4 : (a * (U * W)) ^ 2 = (e * (N * M)) ^ 2 := by
    have h1 : N ^ 2 * U ^ 2 ≠ 0 := by positivity
    refine mul_left_cancel₀ h1 ?_
    linear_combination (a ^ 2 * U ^ 2) * f2 - (e ^ 2 * N ^ 2) * f1 +
      (a * c * U ^ 2 - b * e * N ^ 2) * f3
  have f5 := (sq_eq_sq_iff_abs_eq_abs _ _).1 f4
  rw [abs_mul a, abs_mul e, abs_of_pos (mul_pos hU hW), abs_of_pos (mul_pos hN hM)] at f5
  rw [div_eq_div_iff (by positivity) (by positivity)]
  exact f5

end

end Undergrad.PlaneAngles
