import Thousand.Geometry2PickTriangle
import Mathlib.Analysis.Convex.Join
import Mathlib.Tactic

/-! # The area of a triangle as its Lebesgue measure

The plane is `ℝ × ℝ`; `o a b c` is twice the signed area of the triangle `a b c` in coordinates. -/

namespace Thousand.TriangleArea

open MeasureTheory Set Thousand.Pick

theorem mem_hull {a b c x : ℝ × ℝ} : x ∈ convexHull ℝ {a, b, c} ↔
    ∃ s t : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ s + t ≤ 1 ∧ x = a + lm (b - a) (c - a) (s, t) := by
  rw [convexHull_insert (by simp), convexHull_pair]
  simp only [mem_convexJoin, mem_singleton_iff, exists_eq_left]
  constructor
  · rintro ⟨y, ⟨p, q, hp, hq, hpq, rfl⟩, ⟨r, u, hr, hu, hru, rfl⟩⟩
    refine ⟨u * p, u * q, by positivity, by positivity, by rw [← mul_add, hpq]; linarith, ?_⟩
    obtain rfl : p = 1 - q := by linarith
    obtain rfl : r = 1 - u := by linarith
    ext <;> simp [lm_apply] <;> ring
  · rintro ⟨s, t, hs, ht, hst, rfl⟩
    rcases eq_or_lt_of_le (add_nonneg hs ht) with h | h
    · obtain rfl : s = 0 := by linarith
      obtain rfl : t = 0 := by linarith
      exact ⟨b, left_mem_segment ℝ _ _, by simpa [lm_apply, Prod.mk_zero_zero] using left_mem_segment ℝ a b⟩
    · refine ⟨(s / (s + t)) • b + (t / (s + t)) • c, ⟨_, _, by positivity, by positivity, by field_simp, rfl⟩,
        ⟨1 - (s + t), s + t, by linarith, h.le, by ring, ?_⟩⟩
      ext <;> simp [lm_apply] <;> field_simp <;> ring

theorem volume_stdc : volume {x : ℝ × ℝ | 0 ≤ x.1 ∧ 0 ≤ x.2 ∧ x.1 + x.2 ≤ 1} = ENNReal.ofReal (1 / 2) := by
  have hm : MeasurableSet {x : ℝ × ℝ | 0 ≤ x.1 ∧ 0 ≤ x.2 ∧ x.1 + x.2 ≤ 1} := by
    refine IsClosed.measurableSet ?_
    exact (isClosed_le continuous_const continuous_fst).inter ((isClosed_le continuous_const continuous_snd).inter
      (isClosed_le (continuous_fst.add continuous_snd) continuous_const))
  rw [Measure.volume_eq_prod, Measure.prod_apply hm]
  have h : ∀ x : ℝ, volume (Prod.mk x ⁻¹' {x : ℝ × ℝ | 0 ≤ x.1 ∧ 0 ≤ x.2 ∧ x.1 + x.2 ≤ 1}) =
      (Icc (0 : ℝ) 1).indicator (fun x => ENNReal.ofReal (1 - x)) x := by
    intro x
    by_cases hx : x ∈ Icc (0 : ℝ) 1
    · rw [indicator_of_mem hx]
      have : Prod.mk x ⁻¹' {x : ℝ × ℝ | 0 ≤ x.1 ∧ 0 ≤ x.2 ∧ x.1 + x.2 ≤ 1} = Icc 0 (1 - x) := by
        ext y; simp only [mem_preimage, mem_setOf_eq, mem_Icc]
        exact ⟨fun h => ⟨h.2.1, by linarith [h.2.2]⟩, fun h => ⟨hx.1, h.1, by linarith [h.2]⟩⟩
      rw [this, Real.volume_Icc, sub_zero]
    · rw [indicator_of_notMem hx]
      have : Prod.mk x ⁻¹' {x : ℝ × ℝ | 0 ≤ x.1 ∧ 0 ≤ x.2 ∧ x.1 + x.2 ≤ 1} = ∅ := by
        ext y; simp only [mem_preimage, mem_setOf_eq, mem_empty_iff_false, iff_false]
        exact fun h => hx ⟨h.1, by linarith [h.2.1, h.2.2]⟩
      rw [this, measure_empty]
  simp_rw [h]
  rw [lintegral_indicator measurableSet_Icc, ← ofReal_integral_eq_lintegral_ofReal]
  · rw [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le zero_le_one]
    congr 1
    rw [intervalIntegral.integral_sub (by simp) (by simp)]; simp; norm_num
  · exact (continuous_const.sub continuous_id).continuousOn.integrableOn_Icc
  · filter_upwards [ae_restrict_mem measurableSet_Icc] with x hx
    simpa using hx.2

/-- The area of a triangle is half the absolute value of the determinant. This includes degenerate triangles. -/
theorem volume_hull (a b c : ℝ × ℝ) : volume (convexHull ℝ {a, b, c}) = ENNReal.ofReal (|o a b c| / 2) := by
  have : (volume : Measure (ℝ × ℝ)).IsAddHaarMeasure := by rw [Measure.volume_eq_prod]; infer_instance
  have h : convexHull ℝ {a, b, c} =
      (fun x => a + x) '' (lm (b - a) (c - a) '' {x : ℝ × ℝ | 0 ≤ x.1 ∧ 0 ≤ x.2 ∧ x.1 + x.2 ≤ 1}) := by
    ext x
    rw [mem_hull]
    constructor
    · rintro ⟨s, t, hs, ht, hst, rfl⟩; exact ⟨_, ⟨(s, t), ⟨hs, ht, hst⟩, rfl⟩, rfl⟩
    · rintro ⟨_, ⟨⟨s, t⟩, ⟨hs, ht, hst⟩, rfl⟩, rfl⟩; exact ⟨s, t, hs, ht, hst, rfl⟩
  rw [h, image_add_left, measure_preimage_add, Measure.addHaar_image_linearMap, volume_stdc, ← ENNReal.ofReal_mul (abs_nonneg _)]
  congr 1
  have : LinearMap.det (lm (b - a) (c - a)) = o a b c := by
    rw [lm_det]; unfold o; simp only [Prod.fst_sub, Prod.snd_sub]; ring
  rw [this]; ring

theorem area_hull (a b c : ℝ × ℝ) : (volume (convexHull ℝ {a, b, c})).toReal = |o a b c| / 2 := by
  rw [volume_hull, ENNReal.toReal_ofReal (by positivity)]

/-! ### Anne's theorem -/

/-- `A B C D` is a (strictly) convex quadrilateral with the vertices in this cyclic order: at every vertex the boundary turns to
the same side. -/
def IsConvexQuad (A B C D : ℝ × ℝ) : Prop :=
  (0 < o A B C ∧ 0 < o B C D ∧ 0 < o C D A ∧ 0 < o D A B) ∨ (o A B C < 0 ∧ o B C D < 0 ∧ o C D A < 0 ∧ o D A B < 0)

/-- The Lebesgue area of the triangle `A B C`. -/
noncomputable def area (A B C : ℝ × ℝ) : ℝ := (volume (convexHull ℝ {A, B, C})).toReal

theorem o_combo (P Q X Y : ℝ × ℝ) (a b : ℝ) (h : a + b = 1) : o P Q (a • X + b • Y) = a * o P Q X + b * o P Q Y := by
  obtain rfl : a = 1 - b := by linarith
  simp only [o, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]; ring

theorem convex_side (P Q : ℝ × ℝ) : Convex ℝ {X | 0 ≤ o P Q X} := by
  intro X hX Y hY a b ha hb hab
  rw [mem_setOf_eq, o_combo _ _ _ _ _ _ hab]
  exact add_nonneg (mul_nonneg ha hX) (mul_nonneg hb hY)

theorem side_nonneg {P Q R S L : ℝ × ℝ} (h1 : 0 < o P Q R) (h2 : 0 < o S P Q) (hL : L ∈ convexHull ℝ {P, Q, R, S}) :
    0 ≤ o P Q L := by
  refine convexHull_min ?_ (convex_side P Q) hL
  rintro X (rfl | rfl | rfl | rfl)
  · simp [o]
  · simp [o, mul_comm]
  · exact h1.le
  · refine h2.le.trans_eq ?_; unfold o; ring

theorem anne_ccw {A B C D L : ℝ × ℝ} (h : 0 < o A B C ∧ 0 < o B C D ∧ 0 < o C D A ∧ 0 < o D A B)
    (hL : L ∈ convexHull ℝ {A, B, C, D}) :
    area A B L + area C D L = area B C L + area D A L ↔ o ((1 / 2 : ℝ) • (A + C)) ((1 / 2 : ℝ) • (B + D)) L = 0 := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  have g1 := side_nonneg h1 h4 hL
  have g2 := side_nonneg (L := L) h2 h1 (by convert hL using 2; ext x; simp; tauto)
  have g3 := side_nonneg (L := L) h3 h2 (by convert hL using 2; ext x; simp; tauto)
  have g4 := side_nonneg (L := L) h4 h3 (by convert hL using 2; ext x; simp; tauto)
  have key : 4 * o ((1 / 2 : ℝ) • (A + C)) ((1 / 2 : ℝ) • (B + D)) L = o A B L + o C D L - o B C L - o D A L := by
    simp only [o, Prod.fst_add, Prod.snd_add, Prod.smul_fst, Prod.smul_snd, smul_eq_mul]; ring
  simp only [area, area_hull, abs_of_nonneg g1, abs_of_nonneg g2, abs_of_nonneg g3, abs_of_nonneg g4]
  constructor <;> intro h <;> linarith

theorem mem_line_iff {P Q X : ℝ × ℝ} (h : P ≠ Q) : X ∈ line[ℝ, P, Q] ↔ o P Q X = 0 := by
  rw [mem_affineSpan_pair_iff_exists_lineMap_eq]
  constructor
  · rintro ⟨t, rfl⟩
    simp only [AffineMap.lineMap_apply, vsub_eq_sub, vadd_eq_add, o, Prod.fst_add, Prod.snd_add, Prod.smul_fst,
      Prod.smul_snd, Prod.fst_sub, Prod.snd_sub, smul_eq_mul]
    ring
  · intro h0
    have hd : 0 < (Q.1 - P.1) ^ 2 + (Q.2 - P.2) ^ 2 := by
      by_contra hc
      have h1 : Q.1 - P.1 = 0 := by nlinarith [sq_nonneg (Q.1 - P.1), sq_nonneg (Q.2 - P.2)]
      have h2 : Q.2 - P.2 = 0 := by nlinarith [sq_nonneg (Q.1 - P.1), sq_nonneg (Q.2 - P.2)]
      exact h (Prod.ext (by linarith) (by linarith))
    unfold o at h0
    refine ⟨((X.1 - P.1) * (Q.1 - P.1) + (X.2 - P.2) * (Q.2 - P.2)) / ((Q.1 - P.1) ^ 2 + (Q.2 - P.2) ^ 2), ?_⟩
    ext
    · simp only [AffineMap.lineMap_apply, vsub_eq_sub, vadd_eq_add, Prod.fst_add, Prod.smul_fst, Prod.fst_sub, smul_eq_mul]
      field_simp; linear_combination (Q.2 - P.2) * h0
    · simp only [AffineMap.lineMap_apply, vsub_eq_sub, vadd_eq_add, Prod.snd_add, Prod.smul_snd, Prod.snd_sub, smul_eq_mul]
      field_simp; linear_combination (-(Q.1 - P.1)) * h0

/-- Q15859323, **Anne's theorem**: let `A B C D` be a convex quadrilateral that is not a parallelogram, and `L` a point of it. The
triangles on two opposite sides with the apex `L` have the same total area as the triangles on the other two sides if and only
if `L` lies on the Newton line, the line through the midpoints of the diagonals. (The midpoints are different, so this is a line.)
Areas are Lebesgue measures. -/
theorem anne {A B C D L : ℝ × ℝ} (h : IsConvexQuad A B C D) (hp : B - A ≠ C - D) (hL : L ∈ convexHull ℝ {A, B, C, D}) :
    midpoint ℝ A C ≠ midpoint ℝ B D ∧
    (area A B L + area C D L = area B C L + area D A L ↔ L ∈ line[ℝ, midpoint ℝ A C, midpoint ℝ B D]) := by
  have m : ∀ X Y : ℝ × ℝ, midpoint ℝ X Y = (1 / 2 : ℝ) • (X + Y) := fun X Y => by rw [midpoint_eq_smul_add]; simp
  have hne : midpoint ℝ A C ≠ midpoint ℝ B D := by
    rw [m, m]; intro h0
    refine hp ?_
    have h1 := congrArg ((2 : ℝ) • ·) h0
    simp only [smul_smul] at h1; norm_num at h1
    rw [sub_eq_sub_iff_add_eq_add, ← h1, add_comm]
  refine ⟨hne, ?_⟩
  rw [mem_line_iff hne, m, m]
  rcases h with h | ⟨h1, h2, h3, h4⟩
  · exact anne_ccw h hL
  · have rev : ∀ X Y Z : ℝ × ℝ, o Z Y X = -o X Y Z := fun X Y Z => by unfold o; ring
    have := anne_ccw (A := D) (B := C) (C := B) (D := A) (L := L)
      ⟨by rw [rev]; linarith, by rw [rev]; linarith, by rw [rev]; linarith, by rw [rev]; linarith⟩
      (by convert hL using 2; ext x; simp; tauto)
    have sw : ∀ X Y : ℝ × ℝ, area X Y L = area Y X L := fun X Y => by rw [area, area, insert_comm]
    rw [sw D C, sw B A, sw C B, sw A D, add_comm D B, add_comm C A] at this
    have e : o ((1 / 2 : ℝ) • (B + D)) ((1 / 2 : ℝ) • (A + C)) L = -o ((1 / 2 : ℝ) • (A + C)) ((1 / 2 : ℝ) • (B + D)) L := by
      unfold o; ring
    rw [e, neg_eq_zero, add_comm (area C D L)] at this
    exact this

end Thousand.TriangleArea
