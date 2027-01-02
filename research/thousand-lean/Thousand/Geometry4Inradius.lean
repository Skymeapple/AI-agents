import Thousand.Geometry2Triangle
import Mathlib.Geometry.Euclidean.Volume.Incenter
import Mathlib.Geometry.Euclidean.Volume.Triangle
import Mathlib.Geometry.Euclidean.Circumcenter
import Mathlib.Tactic

/-! # Carnot's theorem on the circumcentre and the equal incircles theorem -/

namespace Thousand.Inradius

open Affine Affine.Simplex EuclideanGeometry RealInnerProductSpace

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

theorem volume_face (t : Triangle ℝ P) : (t.faceOpposite 0).volume = dist (t.points 1) (t.points 2) ∧
    (t.faceOpposite 1).volume = dist (t.points 0) (t.points 2) ∧ (t.faceOpposite 2).volume = dist (t.points 0) (t.points 1) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    rw [Simplex.volume_eq_dist, Simplex.faceOpposite_point_eq_point_succAbove, Simplex.faceOpposite_point_eq_point_succAbove] <;> rfl

theorem two_volume (t : Triangle ℝ P) : 2 * t.volume = t.inradius * (dist (t.points 1) (t.points 2) + dist (t.points 0) (t.points 2) +
    dist (t.points 0) (t.points 1)) := by
  have h := t.volume_eq_inradius_mul
  have s3 : ∀ f : Fin (2 + 1) → ℝ, ∑ x, f x = f 0 + f 1 + f 2 := fun f => Fin.sum_univ_three f
  rw [s3, (volume_face t).1, (volume_face t).2.1, (volume_face t).2.2] at h
  push_cast at h
  rw [h]; ring

/-- Q1141747, **Carnot's theorem (inradius, circumradius)**: the sum of the signed distances of the circumcentre from the three sides of a triangle is the
sum of the circumradius and the inradius. The signed distance from a side is positive on the side of the triangle and negative beyond the side
(Mathlib's `signedInfDist`). -/
theorem carnot (t : Triangle ℝ P) :
    t.signedInfDist 0 t.circumcenter + t.signedInfDist 1 t.circumcenter + t.signedInfDist 2 t.circumcenter = t.circumradius + t.inradius := by
  -- barycentric coordinates of the circumcentre
  obtain ⟨w, hw, hO⟩ := eq_affineCombination_of_mem_affineSpan_of_fintype t.circumcenter_mem_affineSpan
  have sd : ∀ i, t.signedInfDist i t.circumcenter = w i * t.height i := fun i => by
    rw [hO, t.signedInfDist_affineCombination i hw, Simplex.height, dist_eq_norm_vsub V]; rfl
  have s3 : ∀ (f : Fin (2 + 1) → V), ∑ x, f x = f 0 + f 1 + f 2 := fun f => Fin.sum_univ_three f
  have hv : t.circumcenter -ᵥ t.points 0 = w 1 • (t.points 1 -ᵥ t.points 0) + w 2 • (t.points 2 -ᵥ t.points 0) := by
    rw [hO, Finset.affineCombination_eq_weightedVSubOfPoint_vadd_of_sum_eq_one _ _ _ hw (t.points 0), vadd_vsub, Finset.weightedVSubOfPoint_apply, s3,
      vsub_self, smul_zero, zero_add]
  have hw : w 0 + w 1 + w 2 = 1 := by rw [← hw]; exact (Fin.sum_univ_three w).symm
  set u := t.points 1 -ᵥ t.points 0 with hu
  set v := t.points 2 -ᵥ t.points 0 with hv'
  have e0 : t.points 1 -ᵥ t.points 2 = u - v := by rw [hu, hv', vsub_sub_vsub_cancel_right]
  have da : dist (t.points 1) (t.points 2) ^ 2 = ‖u‖ ^ 2 - 2 * ⟪u, v⟫ + ‖v‖ ^ 2 := by rw [dist_eq_norm_vsub V, e0, norm_sub_sq_real]
  have db : dist (t.points 0) (t.points 2) ^ 2 = ‖v‖ ^ 2 := by rw [dist_comm, dist_eq_norm_vsub V]
  have dc : dist (t.points 0) (t.points 1) ^ 2 = ‖u‖ ^ 2 := by rw [dist_comm, dist_eq_norm_vsub V]
  have q : ∀ i, 2 * ⟪t.circumcenter -ᵥ t.points 0, t.points i -ᵥ t.points 0⟫ = ‖t.points i -ᵥ t.points 0‖ ^ 2 := by
    intro i
    have h1 := t.dist_circumcenter_eq_circumradius 0
    have h2 := t.dist_circumcenter_eq_circumradius i
    have h3 : ‖t.circumcenter -ᵥ t.points i‖ ^ 2 = ‖t.circumcenter -ᵥ t.points 0‖ ^ 2 := by
      rw [← dist_eq_norm_vsub V, ← dist_eq_norm_vsub V, dist_comm, h2, dist_comm, h1]
    rw [show t.circumcenter -ᵥ t.points i = (t.circumcenter -ᵥ t.points 0) - (t.points i -ᵥ t.points 0) by rw [vsub_sub_vsub_cancel_right],
      norm_sub_sq_real] at h3
    linarith
  have q1 := q 1; have q2 := q 2
  rw [hv, ← hu] at q1
  rw [hv, ← hv'] at q2
  simp only [inner_add_left, inner_smul_left, RCLike.conj_to_real, real_inner_self_eq_norm_sq, real_inner_comm u v] at q1 q2
  have hh := TriangleCentres.heron t
  have h0 := TriangleCentres.height_mul_side t 0
  have h1 := TriangleCentres.height_mul_side t 1
  have h2 := TriangleCentres.height_mul_side t 2
  have hR := TriangleCentres.volume_mul_circumradius t
  have hr := two_volume t
  have p0 := TriangleCentres.side_pos t 0; have p1 := TriangleCentres.side_pos t 1; have p2 := TriangleCentres.side_pos t 2
  have es0 : TriangleCentres.side t 0 = dist (t.points 1) (t.points 2) := rfl
  have es1 : TriangleCentres.side t 1 = dist (t.points 0) (t.points 2) := rfl
  have es2 : TriangleCentres.side t 2 = dist (t.points 0) (t.points 1) := rfl
  rw [sd, sd, sd]
  rw [es0] at hh h0 p0; rw [es1] at hh h1 p1; rw [es2] at hh h2 p2
  generalize dist (t.points 1) (t.points 2) = a at *
  generalize dist (t.points 0) (t.points 2) = b at *
  generalize dist (t.points 0) (t.points 1) = c at *
  have hK := t.volume_pos
  rw [← db, ← dc] at da
  rw [← dc] at q1
  rw [← db] at q2
  generalize t.volume = K at *
  generalize t.height 0 = k0 at *; generalize t.height 1 = k1 at *; generalize t.height 2 = k2 at *
  generalize t.circumradius = R at *; generalize t.inradius = r at *
  generalize ⟪u, v⟫ = G at *
  have hG : G = (b ^ 2 + c ^ 2 - a ^ 2) / 2 := by linarith
  subst hG
  have w1 : w 1 * (16 * K ^ 2) = b ^ 2 * (a ^ 2 + c ^ 2 - b ^ 2) := by rw [hh]; linear_combination 2 * b ^ 2 * q1 - (b ^ 2 + c ^ 2 - a ^ 2) * q2
  have w2 : w 2 * (16 * K ^ 2) = c ^ 2 * (a ^ 2 + b ^ 2 - c ^ 2) := by rw [hh]; linear_combination 2 * c ^ 2 * q2 - (b ^ 2 + c ^ 2 - a ^ 2) * q1
  have w0 : w 0 * (16 * K ^ 2) = a ^ 2 * (b ^ 2 + c ^ 2 - a ^ 2) := by
    have : w 0 = 1 - w 1 - w 2 := by linarith
    rw [this, sub_mul, sub_mul, w1, w2, hh]; ring
  have t0 : w 0 * k0 * (8 * K) = a * (b ^ 2 + c ^ 2 - a ^ 2) := mul_right_cancel₀ p0.ne' (by linear_combination 8 * K * w 0 * h0 + w0)
  have t1 : w 1 * k1 * (8 * K) = b * (a ^ 2 + c ^ 2 - b ^ 2) := mul_right_cancel₀ p1.ne' (by linear_combination 8 * K * w 1 * h1 + w1)
  have t2 : w 2 * k2 * (8 * K) = c * (a ^ 2 + b ^ 2 - c ^ 2) := mul_right_cancel₀ p2.ne' (by linear_combination 8 * K * w 2 * h2 + w2)
  have t3 : r * (8 * K) = (b + c - a) * (a + c - b) * (a + b - c) := by
    refine mul_right_cancel₀ (show a + b + c ≠ 0 by positivity) ?_
    linear_combination hh - 8 * K * hr
  refine mul_right_cancel₀ (show 8 * K ≠ 0 by positivity) ?_
  linear_combination t0 + t1 + t2 - t3 - 2 * hR

/-- The inradius of a triangle with the base `L v` on a line and the apex at the height `h` above the line; `x` and `y` are the coordinates of the
ends of the base with respect to the foot of the altitude. -/
theorem inradius_ratio {h x y r dx dy : ℝ} (hh : 0 < h) (hxy : x < y) (hx : dx ^ 2 = h ^ 2 + x ^ 2) (hy : dy ^ 2 = h ^ 2 + y ^ 2) (hx0 : 0 ≤ dx)
    (hy0 : 0 ≤ dy) (hr : r * (dx + dy + (y - x)) = (y - x) * h) : 0 < dx + x ∧ 0 < dy + y ∧ (1 - 2 * r / h) * (dy + y) = dx + x := by
  have hpos : ∀ {d z : ℝ}, 0 ≤ d → d ^ 2 = h ^ 2 + z ^ 2 → 0 < d + z := by
    intro d z h0 h1; nlinarith [abs_lt_of_sq_lt_sq (show z ^ 2 < d ^ 2 by nlinarith) h0, neg_abs_le z]
  have h1 := hpos hx0 hx
  have h2 := hpos hy0 hy
  refine ⟨h1, h2, ?_⟩
  have h3 : 0 < dx + dy + (y - x) := by linarith
  refine mul_right_cancel₀ (mul_ne_zero hh.ne' h3.ne') ?_
  have e : (1 - 2 * r / h) * (dy + y) * (h * (dx + dy + (y - x))) = (h * (dx + dy + (y - x)) - 2 * (r * (dx + dy + (y - x)))) * (dy + y) := by
    field_simp
  rw [e, hr]
  linear_combination h * hy - h * hx

open Classical in
/-- The inradius of the triangle with three given vertices (and `0` if they lie on a line). -/
noncomputable def inr (A B C : V) : ℝ := if h : AffineIndependent ℝ ![A, B, C] then (⟨![A, B, C], h⟩ : Triangle ℝ V).inradius else 0

/-- Q5384150, **Equal incircles theorem**: let `X 0, X 1, …, X n` be consecutive points of a line, `X i = A + x i • v` with increasing `x i`, and let `O` be a
point outside the line. If the triangles `O X i X (i + 1)` formed by neighbouring rays from `O` all have equal incircles, then, for every `k`, the
triangles `O X i X (i + k)` have equal incircles too. -/
theorem equal_incircles {O A v : V} {n : ℕ} {x : ℕ → ℝ} (hv : v ≠ 0) (hx : StrictMonoOn x (Set.Icc 0 n)) (hO : O ∉ line[ℝ, A, A + v])
    (heq : ∀ i < n, inr O (A + x i • v) (A + x (i + 1) • v) = inr O (A + x 0 • v) (A + x 1 • v)) (k i j : ℕ) (hi : i + k ≤ n) (hj : j + k ≤ n) :
    inr O (A + x i • v) (A + x (i + k) • v) = inr O (A + x j • v) (A + x (j + k) • v) := by
  -- coordinates: the foot of the perpendicular from `O` and the height
  have hnv : 0 < ‖v‖ := norm_pos_iff.2 hv
  set p : ℝ := ⟪O - A, v⟫ / ‖v‖ ^ 2 with hp
  set q : V := O - A - p • v with hq
  have hqv : ⟪q, v⟫ = 0 := by
    rw [hq, inner_sub_left, inner_smul_left, real_inner_self_eq_norm_sq, hp]; simp; field_simp; ring
  have hq0 : q ≠ 0 := by
    intro h
    apply hO
    rw [mem_affineSpan_pair_iff_exists_lineMap_eq]
    refine ⟨p, ?_⟩
    rw [AffineMap.lineMap_apply, vsub_eq_sub, add_sub_cancel_left, vadd_eq_add, ← sub_eq_zero.1 h, sub_add_cancel]
  have hh : 0 < ‖q‖ := norm_pos_iff.2 hq0
  set h := ‖q‖
  let s : ℕ → ℝ := fun i => (x i - p) * ‖v‖
  have hd : ∀ i, dist O (A + x i • v) ^ 2 = h ^ 2 + s i ^ 2 := by
    intro i
    have : O - (A + x i • v) = q - (x i - p) • v := by rw [hq]; module
    rw [dist_eq_norm, this, norm_sub_sq_real, inner_smul_right, hqv, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
    simp only [s]; ring
  have hXX : ∀ i j, dist (A + x i • v) (A + x j • v) ^ 2 = (s j - s i) ^ 2 := by
    intro i j
    rw [dist_eq_norm, show A + x i • v - (A + x j • v) = (x i - x j) • v by module, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
    simp only [s]; ring
  have hsm : ∀ {i j}, i < j → j ≤ n → s i < s j := fun hij hj =>
    mul_lt_mul_of_pos_right (sub_lt_sub_right (hx ⟨Nat.zero_le _, by omega⟩ ⟨Nat.zero_le _, hj⟩ hij) _) hnv
  -- the quantity that telescopes
  let U : ℕ → ℝ := fun i => dist O (A + x i • v) + s i
  have key : ∀ {i j}, i < j → j ≤ n → 0 < U i ∧ 0 < U j ∧ (1 - 2 * inr O (A + x i • v) (A + x j • v) / h) * U j = U i := by
    intro i j hij hj
    have hs := hsm hij hj
    have hL : dist (A + x i • v) (A + x j • v) = s j - s i := by
      rw [← sq_eq_sq₀ dist_nonneg (by linarith), hXX]
    have hind : AffineIndependent ℝ ![O, A + x i • v, A + x j • v] := by
      have hne : A + x i • v ≠ A + x j • v := by rw [← dist_ne_zero, hL]; linarith
      have hm : ∀ r : ℝ, A + r • v ∈ line[ℝ, A, A + v] := fun r => by
        rw [mem_affineSpan_pair_iff_exists_lineMap_eq]
        exact ⟨r, by rw [AffineMap.lineMap_apply, vsub_eq_sub, add_sub_cancel_left, vadd_eq_add, add_comm]⟩
      exact affineIndependent_of_ne_of_notMem_of_mem_of_mem hne hO (hm _) (hm _)
    have h2 := two_volume (⟨![O, A + x i • v, A + x j • v], hind⟩ : Triangle ℝ V)
    have h3 := TriangleCentres.heron (⟨![O, A + x i • v, A + x j • v], hind⟩ : Triangle ℝ V)
    have h4 := (⟨![O, A + x i • v, A + x j • v], hind⟩ : Triangle ℝ V).volume_pos
    simp only [TriangleCentres.side, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val] at h2 h3
    rw [hL] at h2 h3
    have e := hd i; have e' := hd j
    have hK : 2 * (⟨![O, A + x i • v, A + x j • v], hind⟩ : Triangle ℝ V).volume = (s j - s i) * h := by
      rw [← sq_eq_sq₀ (by positivity) (mul_nonneg (by linarith) hh.le)]
      have : ∀ d d' : ℝ, d ^ 2 = h ^ 2 + s i ^ 2 → d' ^ 2 = h ^ 2 + s j ^ 2 →
          (s j - s i + d' + d) * (d' + d - (s j - s i)) * (s j - s i + d - d') * (s j - s i + d' - d) = 4 * ((s j - s i) * h) ^ 2 := by
        intro d d' e e'
        have : (s j - s i + d' + d) * (d' + d - (s j - s i)) * (s j - s i + d - d') * (s j - s i + d' - d) =
          ((d' ^ 2 + d ^ 2 - (s j - s i) ^ 2) + 2 * (d * d')) * ((s j - s i) ^ 2 - d ^ 2 - d' ^ 2 + 2 * (d * d')) := by ring
        rw [this]
        have h5 : (d * d') ^ 2 = (h ^ 2 + s i ^ 2) * (h ^ 2 + s j ^ 2) := by rw [← e, ← e']; ring
        rw [e, e']; linear_combination 4 * h5
      have h6 := this _ _ e e'
      linear_combination h3 / 4 + h6 / 4
    rw [hK] at h2
    have hinr : inr O (A + x i • v) (A + x j • v) = (⟨![O, A + x i • v, A + x j • v], hind⟩ : Triangle ℝ V).inradius := dif_pos hind
    exact inradius_ratio hh hs e e' dist_nonneg dist_nonneg (by rw [hinr]; linear_combination -h2)
  rcases Nat.eq_zero_or_pos k with rfl | hk
  · have hz : ∀ i, inr O (A + x i • v) (A + x (i + 0) • v) = 0 := by
      intro i
      refine dif_neg fun hc => ?_
      have := hc.injective (show ![O, A + x i • v, A + x (i + 0) • v] 1 = ![O, A + x i • v, A + x (i + 0) • v] 2 from rfl)
      exact absurd this (by decide)
    rw [hz, hz]
  · set ρ := 1 - 2 * inr O (A + x 0 • v) (A + x 1 • v) / h
    have step : ∀ m i, i + m ≤ n → U i = ρ ^ m * U (i + m) := by
      intro m
      induction m with
      | zero => intro i _; simp
      | succ m ih =>
        intro i him
        have h1 := (key (Nat.lt_succ_self (i + m)) him).2.2
        rw [heq _ (by omega)] at h1
        rw [ih i (by omega), pow_succ, mul_assoc]
        congr 1; exact h1.symm
    have fin : ∀ i, i + k ≤ n → inr O (A + x i • v) (A + x (i + k) • v) = (1 - ρ ^ k) * h / 2 := by
      intro i hi
      obtain ⟨-, h1, h2⟩ := key (show i < i + k by omega) hi
      rw [step k i hi] at h2
      have := mul_right_cancel₀ h1.ne' h2
      rw [← this]; field_simp; ring
    rw [fin i hi, fin j hj]

end Thousand.Inradius
