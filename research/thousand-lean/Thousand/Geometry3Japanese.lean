import Thousand.Geometry2Triangle
import Mathlib.Geometry.Euclidean.Volume.Incenter
import Mathlib.Analysis.SpecialFunctions.Complex.Circle
import Mathlib.Tactic

/-! # The Japanese theorems for concyclic quadrilaterals and polygons

The points of a circle are written as `o + R * exp (i θ)`. In half-angle exponentials the incentre of an inscribed triangle is a polynomial. -/

namespace Thousand.Japanese

open Complex Affine EuclideanGeometry

/-- The point of the circle with centre `o` and radius `R` at the angle `θ`. -/
noncomputable def pt (o : ℂ) (R θ : ℝ) : ℂ := o + R * exp (θ * I)

/-- The exponential of half the angle. -/
noncomputable def hf (θ : ℝ) : ℂ := exp ((θ / 2 : ℝ) * I)

theorem hf_ne (θ : ℝ) : hf θ ≠ 0 := exp_ne_zero _

theorem pt_eq (o : ℂ) (R θ : ℝ) : pt o R θ = o + R * hf θ ^ 2 := by
  rw [pt, hf, ← Complex.exp_nat_mul]; congr 3; push_cast; ring

theorem conj_hf (θ : ℝ) : (starRingEnd ℂ) (hf θ) = (hf θ)⁻¹ := by
  rw [hf, ← Complex.exp_conj, ← Complex.exp_neg]; congr 1
  rw [map_mul, conj_ofReal, conj_I, mul_neg]

theorem hf_div (a b : ℝ) : hf b / hf a = exp (((b - a) / 2 : ℝ) * I) := by
  rw [hf, hf, ← Complex.exp_sub]; congr 1; push_cast; ring

/-- The chord between two points of the circle. -/
theorem dist_pt {o : ℂ} {R a b : ℝ} (hR : 0 < R) (hab : a < b) (hb : b < a + 2 * Real.pi) :
    (dist (pt o R a) (pt o R b) : ℂ) * I = R * (hf b / hf a - hf a / hf b) := by
  have h0 : 0 < Real.sin ((b - a) / 2) := Real.sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  have e : hf b / hf a - hf a / hf b = ((2 * Real.sin ((b - a) / 2) : ℝ) : ℂ) * I := by
    rw [hf_div, hf_div, show ((a - b) / 2 : ℝ) = -((b - a) / 2) by ring]
    rw [exp_mul_I, exp_mul_I, ← ofReal_cos, ← ofReal_sin, ← ofReal_cos, ← ofReal_sin, Real.cos_neg, Real.sin_neg]
    push_cast; ring
  have h1 : pt o R a - pt o R b = -((R * (2 * Real.sin ((b - a) / 2)) : ℝ) : ℂ) * I * (hf a * hf b) := by
    have h2 : hf b ^ 2 - hf a ^ 2 = (hf b / hf a - hf a / hf b) * (hf a * hf b) := by
      have := hf_ne a; have := hf_ne b; field_simp
    rw [e] at h2
    rw [pt_eq, pt_eq]; push_cast at h2 ⊢; linear_combination -(R : ℂ) * h2
  have n1 : ∀ θ, ‖hf θ‖ = 1 := fun θ => norm_exp_ofReal_mul_I _
  rw [e, dist_eq_norm, h1, norm_mul, norm_mul, norm_mul, n1, n1, norm_neg, norm_real, norm_I, Real.norm_of_nonneg (by positivity)]
  push_cast; ring

theorem pt_ne {o : ℂ} {R a b : ℝ} (hR : 0 < R) (hab : a < b) (hb : b < a + 2 * Real.pi) : pt o R a ≠ pt o R b := by
  intro h
  have h1 := dist_pt (o := o) hR hab hb
  rw [h, dist_self, ofReal_zero, zero_mul, hf_div, hf_div, show ((a - b) / 2 : ℝ) = -((b - a) / 2) by ring, exp_mul_I, exp_mul_I, ← ofReal_cos,
    ← ofReal_sin, ← ofReal_cos, ← ofReal_sin, Real.cos_neg, Real.sin_neg] at h1
  have h0 : 0 < Real.sin ((b - a) / 2) := Real.sin_pos_of_pos_of_lt_pi (by linarith) (by linarith)
  have h2 : ((R * (2 * Real.sin ((b - a) / 2)) : ℝ) : ℂ) * I = 0 := by push_cast at h1 ⊢; linear_combination -h1
  rcases mul_eq_zero.1 h2 with h2 | h2
  · have h3 := ofReal_eq_zero.1 h2
    exact (by positivity : R * (2 * Real.sin ((b - a) / 2)) ≠ 0) h3
  · exact I_ne_zero h2

theorem affineIndependent {o : ℂ} {R a b c : ℝ} (hR : 0 < R) (hab : a < b) (hbc : b < c) (hc : c < a + 2 * Real.pi) :
    AffineIndependent ℝ ![pt o R a, pt o R b, pt o R c] := by
  refine Cospherical.affineIndependent_of_ne ⟨o, R, ?_⟩ (pt_ne hR hab (by linarith)) (pt_ne hR (hab.trans hbc) hc) (pt_ne hR hbc (by linarith))
  have : ∀ θ, dist (pt o R θ) o = R := fun θ => by
    rw [dist_eq_norm, pt, add_sub_cancel_left, norm_mul, norm_exp_ofReal_mul_I, norm_real, Real.norm_of_nonneg hR.le, mul_one]
  rintro p (rfl | rfl | rfl) <;> exact this _

/-- The incentre as the mean of the vertices with the sides as weights. -/
theorem incenter_eq {t : Triangle ℝ ℂ} {J : ℂ}
    (h : ((dist (t.points 1) (t.points 2) + dist (t.points 0) (t.points 2) + dist (t.points 0) (t.points 1) : ℝ) : ℂ) * J =
      dist (t.points 1) (t.points 2) * t.points 0 + dist (t.points 0) (t.points 2) * t.points 1 + dist (t.points 0) (t.points 1) * t.points 2) :
    t.incenter = J := by
  have hv : ∀ i, (t.faceOpposite i).volume = ![dist (t.points 1) (t.points 2), dist (t.points 0) (t.points 2), dist (t.points 0) (t.points 1)] i := by
    intro i
    rw [Simplex.volume_eq_dist, Simplex.faceOpposite_point_eq_point_succAbove, Simplex.faceOpposite_point_eq_point_succAbove]
    fin_cases i <;> rfl
  have hpos : 0 < dist (t.points 1) (t.points 2) + dist (t.points 0) (t.points 2) + dist (t.points 0) (t.points 1) := by
    have := dist_pos.2 (t.independent.injective.ne (show (0 : Fin 3) ≠ 1 by decide))
    positivity
  have hne : ((dist (t.points 1) (t.points 2) + dist (t.points 0) (t.points 2) + dist (t.points 0) (t.points 1) : ℝ) : ℂ) ≠ 0 := by
    exact_mod_cast hpos.ne'
  classical
  rw [t.incenter_eq_affineCombination, Finset.affineCombination_eq_linear_combination _ _ _ (by
    rw [Simplex.sum_excenterWeights, if_pos t.excenterExists_empty])]
  refine mul_left_cancel₀ hne (Eq.trans ?_ h.symm)
  simp only [Simplex.excenterWeights_eq_excenterWeightsFace_div, Simplex.excenterWeightsFace_empty, hv, real_smul]
  have s3 : ∀ {M : Type} [AddCommMonoid M] (f : Fin (2 + 1) → M), ∑ x, f x = f 0 + f 1 + f 2 := fun f => Fin.sum_univ_three f
  simp only [s3, show (![dist (t.points 1) (t.points 2), dist (t.points 0) (t.points 2), dist (t.points 0) (t.points 1)] : Fin (2 + 1) → ℝ) 0 =
    dist (t.points 1) (t.points 2) from rfl, show (![dist (t.points 1) (t.points 2), dist (t.points 0) (t.points 2), dist (t.points 0) (t.points 1)] :
    Fin (2 + 1) → ℝ) 1 = dist (t.points 0) (t.points 2) from rfl, show (![dist (t.points 1) (t.points 2), dist (t.points 0) (t.points 2),
    dist (t.points 0) (t.points 1)] : Fin (2 + 1) → ℝ) 2 = dist (t.points 0) (t.points 1) from rfl]
  push_cast at hne ⊢
  field_simp

/-- The incentre of an inscribed triangle. -/
theorem incenter_pt {o : ℂ} {R a b c : ℝ} (hR : 0 < R) (hab : a < b) (hbc : b < c) (hc : c < a + 2 * Real.pi) {t : Triangle ℝ ℂ}
    (ht : t.points = ![pt o R a, pt o R b, pt o R c]) : t.incenter = o + R * (hf a * hf b + hf b * hf c - hf a * hf c) := by
  apply incenter_eq
  have h0 : t.points 0 = pt o R a := by rw [ht]; rfl
  have h1 : t.points 1 = pt o R b := by rw [ht]; rfl
  have h2 : t.points 2 = pt o R c := by rw [ht]; rfl
  rw [h0, h1, h2]
  have d1 := dist_pt (o := o) hR hab (by linarith)
  have d2 := dist_pt (o := o) hR hbc (by linarith)
  have d3 := dist_pt (o := o) hR (hab.trans hbc) hc
  refine mul_right_cancel₀ I_ne_zero ?_
  have ha := hf_ne a; have hb := hf_ne b; have hc := hf_ne c
  have key : (R * (hf b / hf a - hf a / hf b) + R * (hf c / hf b - hf b / hf c) + R * (hf c / hf a - hf a / hf c)) *
      (o + R * (hf a * hf b + hf b * hf c - hf a * hf c)) = R * (hf c / hf b - hf b / hf c) * (o + R * hf a ^ 2) +
      R * (hf c / hf a - hf a / hf c) * (o + R * hf b ^ 2) + R * (hf b / hf a - hf a / hf b) * (o + R * hf c ^ 2) := by
    field_simp; ring
  rw [← d1, ← d2, ← d3, ← pt_eq, ← pt_eq, ← pt_eq] at key
  push_cast
  linear_combination key

/-- The inradius of an inscribed triangle (Carnot's formula). -/
theorem inradius_pt {o : ℂ} {R a b c : ℝ} (hR : 0 < R) (hab : a < b) (hbc : b < c) (hc : c < a + 2 * Real.pi) {t : Triangle ℝ ℂ}
    (ht : t.points = ![pt o R a, pt o R b, pt o R c]) :
    t.inradius = R * (Real.cos ((b - a) / 2) + Real.cos ((c - b) / 2) - Real.cos ((c - a) / 2) - 1) := by
  have hd : ∀ i, dist (t.points i) o = R := by
    have : ∀ θ, dist (pt o R θ) o = R := fun θ => by
      rw [dist_eq_norm, pt, add_sub_cancel_left, norm_mul, norm_exp_ofReal_mul_I, norm_real, Real.norm_of_nonneg hR.le, mul_one]
    intro i; rw [ht]; fin_cases i <;> exact this _
  have hmem : o ∈ affineSpan ℝ (Set.range t.points) := by
    rw [t.independent.affineSpan_eq_top_iff_card_eq_finrank_add_one.2 (by simp [finrank_real_complex])]; trivial
  have h1 := Thousand.TriangleCentres.euler t
  rw [← t.eq_circumcenter_of_dist_eq hmem hd, ← t.eq_circumradius_of_dist_eq hmem hd, incenter_pt hR hab hbc hc ht, dist_eq_norm,
    ← normSq_eq_norm_sq] at h1
  have h2 : ∀ x y : ℝ, hf y / hf x + hf x / hf y = ((2 * Real.cos ((y - x) / 2) : ℝ) : ℂ) := by
    intro x y
    rw [hf_div, hf_div, show ((x - y) / 2 : ℝ) = -((y - x) / 2) by ring, exp_mul_I, exp_mul_I, ← ofReal_cos, ← ofReal_sin, ← ofReal_cos,
      ← ofReal_sin, Real.cos_neg, Real.sin_neg]
    push_cast; ring
  have h3 : ((normSq (o - (o + R * (hf a * hf b + hf b * hf c - hf a * hf c))) : ℝ) : ℂ) =
      ((R ^ 2 * (3 + 2 * Real.cos ((c - a) / 2) - 2 * Real.cos ((c - b) / 2) - 2 * Real.cos ((b - a) / 2)) : ℝ) : ℂ) := by
    rw [← mul_conj]
    have e1 := h2 a b; have e2 := h2 b c; have e3 := h2 a c
    have ha := hf_ne a; have hb := hf_ne b; have hc := hf_ne c
    simp only [map_sub, map_add, map_mul, conj_hf, conj_ofReal]
    push_cast at e1 e2 e3 ⊢
    have : (o - (o + R * (hf a * hf b + hf b * hf c - hf a * hf c))) * ((starRingEnd ℂ) o - ((starRingEnd ℂ) o + R * ((hf a)⁻¹ * (hf b)⁻¹ +
        (hf b)⁻¹ * (hf c)⁻¹ - (hf a)⁻¹ * (hf c)⁻¹))) = (R : ℂ) ^ 2 * (3 + (hf c / hf a + hf a / hf c) - (hf c / hf b + hf b / hf c) -
        (hf b / hf a + hf a / hf b)) := by field_simp; ring
    rw [this, e1, e2, e3]
  have h4 := ofReal_injective h3
  rw [h4] at h1
  have h5 : R * (2 * t.inradius) = R * (2 * (R * (Real.cos ((b - a) / 2) + Real.cos ((c - b) / 2) - Real.cos ((c - a) / 2) - 1))) := by
    linear_combination h1
  have := mul_left_cancel₀ hR.ne' h5
  linarith

/-- Q1683356, **Japanese theorem for concyclic quadrilaterals**: let `A B C D` be a convex quadrilateral inscribed in a circle; its vertices
have the angles `a < b < c < d < a + 2π` on the circle. The incentres `M₁`, `M₂`, `M₃`, `M₄` of the triangles `ABC`, `BCD`, `CDA`, `DAB` are, in
this order, the vertices of a rectangle: a parallelogram with a right angle and with different neighbouring vertices. -/
theorem japanese_quadrilateral {o : ℂ} {R a b c d : ℝ} (hR : 0 < R) (hab : a < b) (hbc : b < c) (hcd : c < d) (hda : d < a + 2 * Real.pi)
    {t₁ t₂ t₃ t₄ : Triangle ℝ ℂ} (h₁ : t₁.points = ![pt o R a, pt o R b, pt o R c]) (h₂ : t₂.points = ![pt o R b, pt o R c, pt o R d])
    (h₃ : t₃.points = ![pt o R a, pt o R c, pt o R d]) (h₄ : t₄.points = ![pt o R a, pt o R b, pt o R d]) :
    t₁.incenter -ᵥ t₂.incenter = t₄.incenter -ᵥ t₃.incenter ∧
      inner ℝ (t₁.incenter -ᵥ t₂.incenter) (t₁.incenter -ᵥ t₄.incenter) = 0 ∧ t₁.incenter ≠ t₂.incenter ∧ t₁.incenter ≠ t₄.incenter := by
  rw [incenter_pt hR hab hbc (by linarith) h₁, incenter_pt hR hbc hcd (by linarith) h₂, incenter_pt hR (hab.trans hbc) hcd hda h₃,
    incenter_pt hR hab (hbc.trans hcd) hda h₄]
  simp only [vsub_eq_sub]
  have ha := hf_ne a; have hb := hf_ne b; have hc := hf_ne c; have hd := hf_ne d
  have hR' : (R : ℂ) ≠ 0 := by exact_mod_cast hR.ne'
  have e1 : o + R * (hf a * hf b + hf b * hf c - hf a * hf c) - (o + R * (hf b * hf c + hf c * hf d - hf b * hf d)) =
      R * ((hf a + hf d) * (hf b - hf c)) := by ring
  have e2 : o + R * (hf a * hf b + hf b * hf c - hf a * hf c) - (o + R * (hf a * hf b + hf b * hf d - hf a * hf d)) =
      R * ((hf b - hf a) * (hf c - hf d)) := by ring
  -- different angles give different half-angle exponentials
  have hne : ∀ {x y : ℝ}, x < y → y < x + 2 * Real.pi → hf y - hf x ≠ 0 ∧ hf x + hf y ≠ 0 := by
    intro x y hxy hy
    have h0 := pt_ne (o := 0) (R := 1) one_pos hxy hy
    rw [pt_eq, pt_eq] at h0
    constructor
    · intro h; exact h0 (by rw [sub_eq_zero.1 h])
    · intro h; exact h0 (by rw [eq_neg_of_add_eq_zero_left h]; ring)
  refine ⟨by ring, ?_, ?_, ?_⟩
  · rw [e1, e2, Complex.inner]
    have : (starRingEnd ℂ) (R * ((hf a + hf d) * (hf b - hf c))) * (R * ((hf b - hf a) * (hf c - hf d))) +
        (starRingEnd ℂ) ((starRingEnd ℂ) (R * ((hf a + hf d) * (hf b - hf c))) * (R * ((hf b - hf a) * (hf c - hf d)))) = 0 := by
      simp only [map_sub, map_add, map_mul, conj_hf, conj_ofReal, map_inv₀, inv_inv]
      field_simp; ring
    rw [add_conj] at this
    have h := ofReal_eq_zero.1 this
    first | linarith | (rw [mul_comm]; linarith)
  · rw [← sub_ne_zero, e1]
    exact mul_ne_zero hR' (mul_ne_zero (hne ((hab.trans hbc).trans hcd) hda).2 (by rw [← neg_ne_zero, neg_sub]; exact (hne hbc (by linarith)).1))
  · rw [← sub_ne_zero, e2]
    exact mul_ne_zero hR' (mul_ne_zero (hne hab (by linarith)).1 (by rw [← neg_ne_zero, neg_sub]; exact (hne hcd (by linarith)).1))

/-! ### Polygons -/

/-- Triangulations of the convex polygon with the vertices `i, i + 1, …, j` by diagonals. A polygon with two vertices is a single edge and
needs no triangle. Otherwise the edge between `i` and `j` belongs to exactly one triangle `i, k, j`, and the rest consists of triangulations
of the polygons `i, …, k` and `k, …, j`. -/
inductive Triangulation : ℕ → ℕ → Type
  | edge (i : ℕ) : Triangulation i (i + 1)
  | glue {i k j : ℕ} : Triangulation i k → Triangulation k j → Triangulation i j

/-- The triangles of a triangulation, as triples of vertices. -/
def Triangulation.triangles : {i j : ℕ} → Triangulation i j → List (ℕ × ℕ × ℕ)
  | _, _, .edge _ => []
  | _, _, .glue (i := i) (k := k) (j := j) s t => (i, k, j) :: (s.triangles ++ t.triangles)

open Classical in
/-- The inradius of the triangle with three given vertices (and `0` if they lie on a line). -/
noncomputable def inr (A B C : ℂ) : ℝ := if h : AffineIndependent ℝ ![A, B, C] then (⟨![A, B, C], h⟩ : Triangle ℝ ℂ).inradius else 0

theorem Triangulation.lt {i j : ℕ} (t : Triangulation i j) : i < j := by
  induction t with
  | edge i => omega
  | glue _ _ h1 h2 => omega

theorem sum_inradii {o : ℂ} {R : ℝ} (hR : 0 < R) {θ : ℕ → ℝ} {i j : ℕ} (T : Triangulation i j) (hθ : StrictMonoOn θ (Set.Icc i j))
    (hlt : θ j < θ i + 2 * Real.pi) :
    (T.triangles.map fun p => inr (pt o R (θ p.1)) (pt o R (θ p.2.1)) (pt o R (θ p.2.2))).sum =
      R * ((∑ l ∈ Finset.Ico i j, (Real.cos ((θ (l + 1) - θ l) / 2) - 1)) - (Real.cos ((θ j - θ i) / 2) - 1)) := by
  induction T with
  | edge i => simp [Triangulation.triangles]
  | @glue i k j s t h1 h2 =>
    have hik := s.lt
    have hkj := t.lt
    have a1 : θ i < θ k := hθ ⟨le_rfl, by omega⟩ ⟨by omega, by omega⟩ hik
    have a2 : θ k < θ j := hθ ⟨by omega, by omega⟩ ⟨by omega, le_rfl⟩ hkj
    rw [Triangulation.triangles, List.map_cons, List.sum_cons, List.map_append, List.sum_append,
      h1 (hθ.mono (Set.Icc_subset_Icc le_rfl hkj.le)) (by linarith), h2 (hθ.mono (Set.Icc_subset_Icc hik.le le_rfl)) (by linarith),
      ← Finset.sum_Ico_consecutive _ hik.le hkj.le, inr, dif_pos (affineIndependent hR a1 a2 hlt), inradius_pt hR a1 a2 hlt rfl]
    ring

/-- Q1317367, **Japanese theorem for concyclic polygons**: let a convex polygon with the vertices `0, 1, …, n + 1` be inscribed in a circle; the
vertices have increasing angles `θ 0 < θ 1 < … < θ (n + 1) < θ 0 + 2π`. The sum of the inradii of the triangles of a triangulation by diagonals
does not depend on the triangulation. -/
theorem japanese_polygon {o : ℂ} {R : ℝ} (hR : 0 < R) {n : ℕ} {θ : ℕ → ℝ} (hθ : StrictMonoOn θ (Set.Icc 0 (n + 1)))
    (hlt : θ (n + 1) < θ 0 + 2 * Real.pi) (T T' : Triangulation 0 (n + 1)) :
    (T.triangles.map fun p => inr (pt o R (θ p.1)) (pt o R (θ p.2.1)) (pt o R (θ p.2.2))).sum =
      (T'.triangles.map fun p => inr (pt o R (θ p.1)) (pt o R (θ p.2.1)) (pt o R (θ p.2.2))).sum := by
  rw [sum_inradii hR T hθ hlt, sum_inradii hR T' hθ hlt]

end Thousand.Japanese
