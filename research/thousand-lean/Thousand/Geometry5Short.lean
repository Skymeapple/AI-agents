import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.Normed.Affine.Isometry
import Mathlib.Geometry.Euclidean.Triangle
import Mathlib.Data.Nat.Digits.Lemmas
import Mathlib.Data.Nat.Fib.Basic
import Mathlib.Data.Sym.Sym2
import Mathlib.Tactic

/-! # Descartes' theorem on the total angular defect, the theorems of Euler and Chasles on rigid motions, Lamé's theorem on Euclid's algorithm -/

namespace Thousand.GeometryFive

open Finset Module RealInnerProductSpace

/-! ### The angular defect -/

section Defect

/-- A closed polyhedral surface with triangular faces in space: the corners of the face `f` are the vertices `corner f 0`, `corner f 1`, `corner f 2`, which are not on a line, and every edge belongs to exactly two faces. (A polyhedron with other faces becomes of this form if the faces are divided into triangles by
diagonals; this does not change the sum of the angles at a vertex.) -/
structure Surface (V F : Type*) [Fintype F] [DecidableEq V] where
  /-- The position of a vertex. -/
  pos : V → EuclideanSpace ℝ (Fin 3)
  /-- The corners of a face. -/
  corner : F → Fin 3 → V
  nondegenerate : ∀ f, AffineIndependent ℝ fun i => pos (corner f i)
  closed : ∀ f i, (univ.filter fun x : F × Fin 3 => s(corner x.1 x.2, corner x.1 (x.2 + 1)) = s(corner f i, corner f (i + 1))).card = 2

variable {V F : Type*} [Fintype V] [Fintype F] [DecidableEq V] (S : Surface V F)

/-- The edges of the surface. -/
def Surface.edges : Finset (Sym2 V) := univ.image fun x : F × Fin 3 => s(S.corner x.1 x.2, S.corner x.1 (x.2 + 1))

/-- The angle of the face `f` at its corner `i`. -/
noncomputable def Surface.angle (f : F) (i : Fin 3) : ℝ := EuclideanGeometry.angle (S.pos (S.corner f (i + 1))) (S.pos (S.corner f i)) (S.pos (S.corner f (i + 2)))

/-- The angular defect at a vertex: `2 π` minus the sum of the angles of the faces at this vertex. -/
noncomputable def Surface.defect (v : V) : ℝ := 2 * Real.pi - ∑ x ∈ univ.filter (fun x : F × Fin 3 => S.corner x.1 x.2 = v), S.angle x.1 x.2

theorem Surface.angle_sum (f : F) : ∑ i, S.angle f i = Real.pi := by
  have h := S.nondegenerate f
  have h1 : S.pos (S.corner f 1) ≠ S.pos (S.corner f 0) := h.injective.ne (by decide)
  rw [← EuclideanGeometry.angle_add_angle_add_angle_eq_pi (S.pos (S.corner f 2)) h1, Fin.sum_univ_three]
  simp only [Surface.angle]
  rw [show (0 : Fin 3) + 1 = 1 from rfl, show (0 : Fin 3) + 2 = 2 from rfl, show (1 : Fin 3) + 1 = 2 from rfl, show (1 : Fin 3) + 2 = 0 from rfl, show (2 : Fin 3) + 1 = 0 from rfl,
    show (2 : Fin 3) + 2 = 1 from rfl]
  rw [EuclideanGeometry.angle_comm (S.pos (S.corner f 1)) (S.pos (S.corner f 0)), EuclideanGeometry.angle_comm (S.pos (S.corner f 0)) (S.pos (S.corner f 1)),
    EuclideanGeometry.angle_comm (S.pos (S.corner f 1)) (S.pos (S.corner f 2))]
  ring

theorem Surface.two_mul_edges : 2 * S.edges.card = 3 * Fintype.card F := by
  have h1 : (univ : Finset (F × Fin 3)).card = ∑ e ∈ S.edges, (univ.filter fun x : F × Fin 3 => s(S.corner x.1 x.2, S.corner x.1 (x.2 + 1)) = e).card :=
    card_eq_sum_card_fiberwise fun x _ => mem_image_of_mem _ (mem_univ x)
  rw [sum_congr (g := fun _ => 2) rfl fun e he => by obtain ⟨x, -, rfl⟩ := mem_image.1 he; exact S.closed x.1 x.2] at h1
  rw [card_univ, Fintype.card_prod, Fintype.card_fin, sum_const, smul_eq_mul] at h1
  omega

/-- Q2533936, **Descartes's theorem on total angular defect**: the sum of the angular defects of all the vertices of a closed polyhedral surface is `2 π χ`, where `χ = V - E + F` is the Euler characteristic. So it is `4 π` for a surface like the sphere, in particular for a convex polyhedron (given `V - E + F = 2`). -/
theorem descartes : ∑ v, S.defect v = 2 * Real.pi * ((Fintype.card V : ℝ) - S.edges.card + Fintype.card F) ∧
    ((Fintype.card V : ℤ) - S.edges.card + Fintype.card F = 2 → ∑ v, S.defect v = 4 * Real.pi) := by
  have h1 : ∑ v, S.defect v = 2 * Real.pi * ((Fintype.card V : ℝ) - S.edges.card + Fintype.card F) := by
    have h2 : ∑ v, ∑ x ∈ univ.filter (fun x : F × Fin 3 => S.corner x.1 x.2 = v), S.angle x.1 x.2 = Fintype.card F * Real.pi := by
      rw [sum_fiberwise univ (fun x : F × Fin 3 => S.corner x.1 x.2) fun x => S.angle x.1 x.2, Fintype.sum_prod_type]
      simp_rw [S.angle_sum]; simp
    have h3 : (2 * S.edges.card : ℝ) = 3 * Fintype.card F := by exact_mod_cast S.two_mul_edges
    simp only [Surface.defect]
    rw [sum_sub_distrib, h2]
    simp only [sum_const, card_univ, nsmul_eq_mul]
    linear_combination Real.pi * h3
  refine ⟨h1, fun h => ?_⟩
  have h2 : (Fintype.card V : ℝ) - S.edges.card + Fintype.card F = 2 := by exact_mod_cast h
  rw [h1, h2]; ring

end Defect

/-! ### Rigid motions -/

section Motions

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]

/-- The determinant of an isometry. -/
noncomputable def detIso (L : E ≃ₗᵢ[ℝ] E) : ℝ := LinearMap.det (L.toLinearEquiv : E →ₗ[ℝ] E)

theorem exists_fixed (h3 : finrank ℝ E = 3) {L : E ≃ₗᵢ[ℝ] E} (hL : detIso L = 1) : ∃ u : E, ‖u‖ = 1 ∧ L u = u := by
  let T : E →ₗ[ℝ] E := L.toLinearEquiv
  have h1 : LinearMap.det (T - 1) = 0 := by
    have a1 : LinearMap.adjoint T = (L.symm.toLinearEquiv : E →ₗ[ℝ] E) := by
      symm; rw [LinearMap.eq_adjoint_iff]
      intro x y
      change ⟪L.symm x, y⟫ = ⟪x, L y⟫
      rw [← L.inner_map_map, L.apply_symm_apply]
    have a2 : T - 1 = T ∘ₗ (-(LinearMap.adjoint (T - 1))) := by
      ext x
      rw [map_sub, a1]
      have : LinearMap.adjoint (1 : E →ₗ[ℝ] E) = 1 := by symm; rw [LinearMap.eq_adjoint_iff]; intro x y; rfl
      rw [this]
      change L x - x = L (-(L.symm x - x))
      rw [map_neg, map_sub, L.apply_symm_apply]; abel
    have a3 : LinearMap.det (LinearMap.adjoint (T - 1)) = LinearMap.det (T - 1) := by
      let b := stdOrthonormalBasis ℝ E
      rw [← LinearMap.det_toMatrix b.toBasis, ← LinearMap.det_toMatrix b.toBasis, LinearMap.toMatrix_adjoint, Matrix.det_conjTranspose]; rfl
    have a4 : LinearMap.det (T - 1) = LinearMap.det T * ((-1) ^ 3 * LinearMap.det (T - 1)) := by
      conv_lhs => rw [a2]
      rw [LinearMap.det_comp, show -(LinearMap.adjoint (T - 1)) = (-1 : ℝ) • LinearMap.adjoint (T - 1) by simp, LinearMap.det_smul, h3, a3]
    rw [show LinearMap.det T = 1 from hL] at a4
    linarith
  obtain ⟨v, hv, hv0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot (LinearMap.bot_lt_ker_of_det_eq_zero h1).ne'
  have hv' : L v = v := sub_eq_zero.1 hv
  refine ⟨‖v‖⁻¹ • v, by rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 hv0)], by rw [map_smul, hv']⟩

/-- Q3526990, **Euler's theorem** (the rotation theorem): a motion of space (an isometry with the determinant 1) that fixes a point `O` is a rotation around an axis through `O`: there is a unit vector `u` such that all the points `O + t u` are fixed. -/
theorem euler_rotation (h3 : finrank ℝ E = 3) {f : E ≃ᵃⁱ[ℝ] E} (hf : detIso f.linearIsometryEquiv = 1) {O : E} (hO : f O = O) : ∃ u : E, ‖u‖ = 1 ∧ ∀ t : ℝ, f (O + t • u) = O + t • u := by
  obtain ⟨u, hu, hfu⟩ := exists_fixed h3 hf
  refine ⟨u, hu, fun t => ?_⟩
  have := f.map_vadd O (t • u)
  rw [vadd_eq_add, vadd_eq_add, hO, map_smul, hfu] at this
  rw [add_comm]; exact this

/-- Q3424029, **Chasles's theorem** (of Mozzi and Chasles): every motion of space (isometry with the determinant 1) is a screw motion, that is, a rotation around an axis followed by a translation along the same axis: there are a point `p` and a unit vector `u`, such that every point `p + t u` of the axis goes to
`p + (t + c) u`; the linear part `R` keeps `u`, and `f x = p + R (x - p) + c u`. -/
theorem chasles (h3 : finrank ℝ E = 3) (f : E ≃ᵃⁱ[ℝ] E) (hf : detIso f.linearIsometryEquiv = 1) :
    ∃ (p u : E) (c : ℝ) (R : E ≃ₗᵢ[ℝ] E), ‖u‖ = 1 ∧ R u = u ∧ detIso R = 1 ∧ (∀ x, f x = p + R (x - p) + c • u) ∧ ∀ t : ℝ, f (p + t • u) = p + (t + c) • u := by
  set L := f.linearIsometryEquiv with hLdef
  have hfL : ∀ x, f x = L x + f 0 := fun x => by have := f.map_vadd 0 x; simp only [vadd_eq_add, add_zero] at this; exact this
  suffices h : ∃ (p u : E) (c : ℝ), ‖u‖ = 1 ∧ L u = u ∧ f 0 = p - L p + c • u by
    obtain ⟨p, u, c, hu, hLu, h0⟩ := h
    have e : ∀ x, f x = p + L (x - p) + c • u := fun x => by rw [hfL, h0, map_sub]; abel
    exact ⟨p, u, c, L, hu, hLu, hf, e, fun t => by rw [e, add_sub_cancel_left, map_smul, hLu]; module⟩
  by_cases hL1 : ∀ x, L x = x
  · by_cases h0 : f 0 = 0
    · obtain ⟨u, hu, hLu⟩ := exists_fixed h3 hf
      exact ⟨0, u, 0, hu, hLu, by simp [h0]⟩
    · exact ⟨0, ‖f 0‖⁻¹ • f 0, ‖f 0‖, by rw [norm_smul, norm_inv, norm_norm, inv_mul_cancel₀ (norm_ne_zero_iff.2 h0)], hL1 _, by
        rw [smul_smul, mul_inv_cancel₀ (norm_ne_zero_iff.2 h0), one_smul, L.map_zero, sub_zero, zero_add]⟩
  obtain ⟨u, hu, hLu⟩ := exists_fixed h3 hf
  -- the fixed vectors are the multiples of `u`
  let T : E →ₗ[ℝ] E := LinearMap.id - (L.toLinearEquiv : E →ₗ[ℝ] E)
  have hT : ∀ x, T x = x - L x := fun _ => rfl
  have hu0 : u ≠ 0 := by rintro rfl; simp at hu
  have hker : LinearMap.ker T = ℝ ∙ u := by
    have h1 : ℝ ∙ u ≤ LinearMap.ker T := by
      rw [Submodule.span_singleton_le_iff_mem, LinearMap.mem_ker, hT, hLu, sub_self]
    refine (Submodule.eq_of_le_of_finrank_le h1 ?_).symm
    rw [finrank_span_singleton hu0]
    by_contra h2
    push Not at h2
    have h5 := (LinearMap.ker T).finrank_add_finrank_orthogonal
    have hne : (LinearMap.ker T)ᗮ ≠ ⊥ := fun hb => hL1 fun x => by
      have : x ∈ LinearMap.ker T := by rw [Submodule.orthogonal_eq_bot_iff.1 hb]; trivial
      exact (sub_eq_zero.1 (LinearMap.mem_ker.1 this)).symm
    obtain ⟨v, hv, hv0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot hne
    have hspan : (ℝ ∙ v) = (LinearMap.ker T)ᗮ := by
      refine Submodule.eq_of_le_of_finrank_le ((Submodule.span_singleton_le_iff_mem _ _).2 hv) ?_
      rw [finrank_span_singleton hv0]; omega
    have hker2 : LinearMap.ker T = (ℝ ∙ v)ᗮ := by rw [hspan, Submodule.orthogonal_orthogonal]
    have hLv : L v ∈ (ℝ ∙ v) := by
      rw [hspan, Submodule.mem_orthogonal]
      intro w hw
      have hw' : w = L w := sub_eq_zero.1 (LinearMap.mem_ker.1 hw)
      rw [hw', L.inner_map_map]; exact (Submodule.mem_orthogonal _ _).1 hv w hw
    obtain ⟨a, ha⟩ := Submodule.mem_span_singleton.1 hLv
    have ha1 : |a| = 1 := by
      have := congrArg norm ha
      rw [norm_smul, L.norm_map, Real.norm_eq_abs] at this
      exact mul_right_cancel₀ (norm_ne_zero_iff.2 hv0) (by rw [this, one_mul])
    have hrefl : ∀ b : ℝ, a = b → b = -1 → False := by
      rintro b rfl hb
      have : L = ((ℝ ∙ v)ᗮ).reflection := by
        ext x
        obtain ⟨y, hy, z, hz, rfl⟩ := (ℝ ∙ v).exists_add_mem_mem_orthogonal x
        obtain ⟨s, rfl⟩ := Submodule.mem_span_singleton.1 hy
        rw [map_add, map_add, map_smul, map_smul, Submodule.reflection_mem_subspace_eq_self hz, Submodule.reflection_orthogonalComplement_singleton_eq_neg, ← ha, hb, neg_one_smul]
        congr 1
        have : z ∈ LinearMap.ker T := by rw [hker2]; exact hz
        exact (sub_eq_zero.1 (LinearMap.mem_ker.1 this)).symm
      have hd := ((ℝ ∙ v)ᗮ).det_reflection
      rw [Submodule.orthogonal_orthogonal, finrank_span_singleton hv0, pow_one, ← this] at hd
      have : detIso L = -1 := hd
      rw [hf] at this; norm_num at this
    rcases eq_or_eq_neg_of_abs_eq ha1 with h | h
    · rw [h, one_smul] at ha
      have h6 : v ∈ LinearMap.ker T := by rw [LinearMap.mem_ker, hT, ← ha, sub_self]
      exact hv0 (by simpa using (Submodule.mem_orthogonal _ _).1 hv v h6)
    · exact hrefl a rfl h
  -- the part of the translation that is orthogonal to the axis is absorbed by the choice of the point
  have hrange : LinearMap.range T = (ℝ ∙ u)ᗮ := by
    refine Submodule.eq_of_le_of_finrank_le ?_ ?_
    · rintro _ ⟨x, rfl⟩
      rw [Submodule.mem_orthogonal_singleton_iff_inner_right, hT, inner_sub_right]
      conv_lhs => rw [← L.inner_map_map u x, hLu]
      exact sub_self _
    · have a := T.finrank_range_add_finrank_ker
      have b := (ℝ ∙ u).finrank_add_finrank_orthogonal
      rw [hker] at a; omega
  have hmem : f 0 - ⟪u, f 0⟫ • u ∈ LinearMap.range T := by
    rw [hrange, Submodule.mem_orthogonal_singleton_iff_inner_right, inner_sub_right, inner_smul_right, real_inner_self_eq_norm_sq, hu]; ring
  obtain ⟨p, hp⟩ := hmem
  exact ⟨p, u, ⟪u, f 0⟫, hu, hLu, by rw [hT] at hp; rw [hp]; abel⟩

end Motions

/-! ### The number of steps of Euclid's algorithm -/

section Lame

/-- The number of divisions in Euclid's algorithm for `a` and `b`: as long as `b ≠ 0`, the pair `(a, b)` is replaced by `(b, a % b)`. -/
def steps (a b : ℕ) : ℕ := if h : b = 0 then 0 else steps b (a % b) + 1
termination_by b
decreasing_by exact Nat.mod_lt _ (Nat.pos_of_ne_zero h)

theorem steps_zero (a : ℕ) : steps a 0 = 0 := by rw [steps]; rfl

theorem steps_pos (a : ℕ) {b : ℕ} (h : b ≠ 0) : steps a b = steps b (a % b) + 1 := by rw [steps, dif_neg h]

theorem fib_le (b : ℕ) : ∀ a, b < a → b ≠ 0 → Nat.fib (steps a b + 2) ≤ a ∧ Nat.fib (steps a b + 1) ≤ b := by
  induction b using Nat.strong_induction_on with
  | _ b ih =>
    intro a hab hb
    have hr := Nat.mod_lt a (Nat.pos_of_ne_zero hb)
    have hdiv := Nat.div_add_mod a b
    have hq : 1 ≤ a / b := (Nat.one_le_div_iff (Nat.pos_of_ne_zero hb)).2 hab.le
    have h1 : b + a % b ≤ a := by nlinarith
    rw [steps_pos a hb]
    by_cases h0 : a % b = 0
    · rw [h0, steps_zero]; norm_num [Nat.fib]; omega
    · obtain ⟨h2, h3⟩ := ih _ hr b hr h0
      refine ⟨?_, h2⟩
      rw [show steps b (a % b) + 1 + 2 = (steps b (a % b) + 1) + 2 from rfl, Nat.fib_add_two]
      rw [show steps b (a % b) + 1 + 1 = steps b (a % b) + 2 from rfl]; omega

theorem ten_pow_le_fib (k : ℕ) : 10 ^ k ≤ Nat.fib (5 * k + 2) := by
  induction k with
  | zero => simp
  | succ k ih =>
    have e1 := Nat.fib_add_two (n := 5 * k)
    have e2 := Nat.fib_add_two (n := 5 * k + 1)
    have e3 := Nat.fib_add_two (n := 5 * k + 2)
    have e4 := Nat.fib_add_two (n := 5 * k + 3)
    have e5 := Nat.fib_add_two (n := 5 * k + 4)
    have e6 := Nat.fib_add_two (n := 5 * k + 5)
    rw [show 5 * (k + 1) + 2 = 5 * k + 5 + 2 by ring, pow_succ]
    simp only [add_assoc] at *
    norm_num at *
    have : Nat.fib (5 * k) ≤ Nat.fib (5 * k + 1) := Nat.fib_le_fib_succ
    omega

/-- Q230848, **Lamé's theorem**: for `a ≥ b > 0`, Euclid's algorithm for `a` and `b` needs at most five times as many divisions as the smaller number `b` has decimal digits. If `a > b` and the algorithm needs `n` divisions, then `a ≥ F (n + 2)` and `b ≥ F (n + 1)`, with the Fibonacci numbers `F`. -/
theorem lame {a b : ℕ} (hb : 0 < b) (hab : b ≤ a) :
    steps a b ≤ 5 * (Nat.digits 10 b).length ∧ (b < a → Nat.fib (steps a b + 2) ≤ a ∧ Nat.fib (steps a b + 1) ≤ b) := by
  refine ⟨?_, fun h => fib_le b a h hb.ne'⟩
  have hdig : 1 ≤ (Nat.digits 10 b).length := List.length_pos_iff.2 (Nat.digits_ne_nil_iff_ne_zero.2 hb.ne')
  rcases hab.lt_or_eq with h | rfl
  · by_contra hcon
    push Not at hcon
    have h1 := (fib_le b a h hb.ne').2
    have h2 := Nat.fib_mono (show 5 * (Nat.digits 10 b).length + 2 ≤ steps a b + 1 by omega)
    have h3 := ten_pow_le_fib (Nat.digits 10 b).length
    have h4 : b < 10 ^ (Nat.digits 10 b).length := Nat.lt_base_pow_length_digits (by norm_num)
    omega
  · rw [steps_pos b hb.ne', Nat.mod_self, steps_zero]; omega

end Lame

end Thousand.GeometryFive
