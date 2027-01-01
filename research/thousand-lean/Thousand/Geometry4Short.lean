import Thousand.Geometry2PickTriangle
import Mathlib.Geometry.Euclidean.Sphere.SecondInter
import Mathlib.Geometry.Euclidean.Angle.Unoriented.Basic
import Mathlib.LinearAlgebra.AffineSpace.Ceva
import Mathlib.Analysis.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Sinc
import Mathlib.LinearAlgebra.AffineSpace.AffineSubspace.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Tactic

/-! # Short theorems of plane geometry

Gnomon, Pappus's area theorem, Hjelmslev, constant chords, Reuschle, Lami and Dinostratus. -/

namespace Thousand.ShortPlane

open MeasureTheory Set RealInnerProductSpace
open scoped Affine

/-! ### Parallelograms -/

/-- The closed parallelogram with the vertex `a` and the edge vectors `u` and `v` at this vertex. -/
def para (a u v : ℝ × ℝ) : Set (ℝ × ℝ) := {x | ∃ s ∈ Icc (0 : ℝ) 1, ∃ r ∈ Icc (0 : ℝ) 1, x = a + s • u + r • v}

/-- The determinant of two vectors. -/
def det (u v : ℝ × ℝ) : ℝ := u.1 * v.2 - u.2 * v.1

theorem volume_para (a u v : ℝ × ℝ) : volume (para a u v) = ENNReal.ofReal |det u v| := by
  have : (volume : Measure (ℝ × ℝ)).IsAddHaarMeasure := by rw [Measure.volume_eq_prod]; infer_instance
  have h : para a u v = (fun x => a + x) '' (Thousand.Pick.lm u v '' (Icc (0 : ℝ) 1 ×ˢ Icc (0 : ℝ) 1)) := by
    ext x
    simp only [para, mem_setOf_eq, mem_image, exists_exists_and_eq_and, Thousand.Pick.lm_apply, mem_prod]
    constructor
    · rintro ⟨s, hs, r, hr, rfl⟩
      exact ⟨(s, r), ⟨hs, hr⟩, by ext <;> simp <;> ring⟩
    · rintro ⟨⟨s, r⟩, ⟨hs, hr⟩, rfl⟩
      exact ⟨s, hs, r, hr, by ext <;> simp <;> ring⟩
  rw [h, image_add_left, measure_preimage_add, Measure.addHaar_image_linearMap, Thousand.Pick.lm_det, Measure.volume_eq_prod,
    Measure.prod_prod, Real.volume_Icc]
  simp [det]
  congr 2; ring

/-- Q61163749, **Theorem of the gnomon**: let `A B C D` be a parallelogram and `P` a point of the diagonal `AC`. The parallels to the sides through
`P` meet `AB`, `BC`, `CD`, `DA` in `H`, `F`, `G`, `I`. The two parallelograms `HBFP` and `IPGD`, which the diagonal does not meet in the interior,
have the same area. (`H` is the vertex `H` with the edges to `B` and `P`, and so on; the first part says that these are the parallelograms
with the named vertices.) -/
theorem gnomon {A B C D P H F G I : ℝ × ℝ} (hpar : B - A = C - D) (hnd : det (B - A) (D - A) ≠ 0) (hP : P ∈ segment ℝ A C)
    (hH : ∃ s : ℝ, H = A + s • (B - A)) (hF : ∃ s : ℝ, F = B + s • (C - B)) (hG : ∃ s : ℝ, G = D + s • (C - D)) (hI : ∃ s : ℝ, I = A + s • (D - A))
    (h₁ : det (G - H) (D - A) = 0) (h₁' : det (P - H) (D - A) = 0) (h₂ : det (F - I) (B - A) = 0) (h₂' : det (P - I) (B - A) = 0) :
    (F - B = P - H ∧ G - D = P - I) ∧ volume (para H (B - H) (P - H)) = volume (para I (P - I) (D - I)) := by
  rw [segment_eq_image'] at hP
  obtain ⟨t, -, rfl⟩ := hP
  obtain ⟨a, rfl⟩ := hH; obtain ⟨b, rfl⟩ := hF; obtain ⟨c, rfl⟩ := hG; obtain ⟨d, rfl⟩ := hI
  obtain ⟨A1, A2⟩ := A; obtain ⟨B1, B2⟩ := B; obtain ⟨C1, C2⟩ := C; obtain ⟨D1, D2⟩ := D
  have e1 : C1 = B1 - A1 + D1 := by have := congrArg Prod.fst hpar; simp at this; linarith
  have e2 : C2 = B2 - A2 + D2 := by have := congrArg Prod.snd hpar; simp at this; linarith
  subst e1 e2
  simp only [det, Prod.fst_add, Prod.snd_add, Prod.fst_sub, Prod.snd_sub, Prod.smul_fst, Prod.smul_snd, smul_eq_mul] at hnd h₁ h₁' h₂ h₂'
  have ha : a = t := mul_right_cancel₀ hnd (by linear_combination -h₁')
  have hc : c = t := mul_right_cancel₀ hnd (by linear_combination h₁ + ha * ((B1 - A1) * (D2 - A2) - (B2 - A2) * (D1 - A1)))
  have hd : d = t := mul_right_cancel₀ hnd (by linear_combination h₂')
  have hb : b = t := mul_right_cancel₀ hnd (by linear_combination -h₂ + hd * ((B1 - A1) * (D2 - A2) - (B2 - A2) * (D1 - A1)))
  subst ha hc hb hd
  refine ⟨⟨by ext <;> simp <;> ring, by ext <;> simp <;> ring⟩, ?_⟩
  rw [volume_para, volume_para]
  congr 2
  simp [det]; ring

/-- Q3527044, **Pappus's area theorem**: on two sides `AB` and `AC` of a triangle arbitrary parallelograms are erected to the outside, with the edge
vectors `p` and `q` at `A`. Their outer sides, extended, meet in `H`. The parallelogram on the third side `BC` whose other edges are
parallel and equal to `HA` has the sum of the two areas as its area. -/
theorem pappus_area {A B C p q H : ℝ × ℝ} (hp : det (B - A) p * det (B - A) (C - A) < 0) (hq : det (C - A) q * det (C - A) (B - A) < 0)
    (h₁ : ∃ s : ℝ, H = A + p + s • (B - A)) (h₂ : ∃ s : ℝ, H = A + q + s • (C - A)) :
    volume (para B (C - B) (A - H)) = volume (para A (B - A) p) + volume (para A (C - A) q) := by
  rw [volume_para, volume_para, volume_para, ← ENNReal.ofReal_add (abs_nonneg _) (abs_nonneg _)]
  congr 1
  obtain ⟨s, hs⟩ := h₁; obtain ⟨t, ht⟩ := h₂
  have e1 : det (B - A) (H - A) = det (B - A) p := by rw [hs]; simp [det]; ring
  have e2 : det (C - A) (H - A) = det (C - A) q := by rw [ht]; simp [det]; ring
  have e3 : det (C - B) (A - H) = det (B - A) p - det (C - A) q := by rw [← e1, ← e2]; simp [det]; ring
  have e4 : det (C - A) (B - A) = -det (B - A) (C - A) := by simp [det]; ring
  rw [e3]
  rw [e4] at hq
  rcases lt_trichotomy (det (B - A) (C - A)) 0 with h | h | h
  · have a1 : 0 < det (B - A) p := by nlinarith
    have a2 : det (C - A) q < 0 := by nlinarith
    rw [abs_of_pos a1, abs_of_neg a2, abs_of_pos (by linarith)]; ring
  · simp [h] at hp
  · have a1 : det (B - A) p < 0 := by nlinarith
    have a2 : 0 < det (C - A) q := by nlinarith
    rw [abs_of_neg a1, abs_of_pos a2, abs_of_neg (by linarith)]; ring

/-! ### Hjelmslev's theorem -/

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

/-- Q1720410, **Hjelmslev's theorem**: let `f` map the points of a set `S` of a line isometrically to points of a line (the same or another one). Then the
midpoints of the points `x ∈ S` and their images lie on a line (they may all coincide). -/
theorem hjelmslev {S : Set V} {f : V → V} (hS : Collinear ℝ S) (hfS : Collinear ℝ (f '' S)) (hf : ∀ x ∈ S, ∀ y ∈ S, dist (f x) (f y) = dist x y) :
    Collinear ℝ ((fun x => midpoint ℝ x (f x)) '' S) := by
  rcases S.subsingleton_or_nontrivial with h | ⟨a, ha, b, hb, hab⟩
  · rcases (h.image fun x => midpoint ℝ x (f x)).eq_empty_or_singleton with h | ⟨p, h⟩
    · rw [h]; exact collinear_empty ℝ V
    · rw [h]; exact collinear_singleton ℝ p
  obtain ⟨v, hv⟩ := (collinear_iff_of_mem ha).1 hS
  obtain ⟨w, hw⟩ := (collinear_iff_of_mem (mem_image_of_mem f ha)).1 hfS
  choose! r hr using hv
  have hw' : ∀ x ∈ S, ∃ g : ℝ, f x = g • w + f a := fun x hx => hw _ (mem_image_of_mem f hx)
  choose! g hg using hw'
  have d : ∀ x ∈ S, ∀ y ∈ S, (g x - g y) ^ 2 * ‖w‖ ^ 2 = (r x - r y) ^ 2 * ‖v‖ ^ 2 := by
    intro x hx y hy
    have h1 := congrArg (· ^ 2) (hf x hx y hy)
    simp only [dist_eq_norm] at h1
    rw [show f x - f y = (g x - g y) • w by rw [hg x hx, hg y hy]; module, show x - y = (r x - r y) • v by
      nth_rw 1 [hr x hx]; nth_rw 1 [hr y hy]; simp only [vadd_eq_add]; module, norm_smul, norm_smul, mul_pow, mul_pow, Real.norm_eq_abs,
      Real.norm_eq_abs, sq_abs, sq_abs] at h1
    exact h1
  have hv0 : v ≠ 0 := by
    rintro rfl; apply hab; have := hr b hb; simpa using this.symm
  have hw0 : w ≠ 0 := by
    rintro rfl
    have h1 := hf a ha b hb
    rw [hg b hb, smul_zero, zero_add, dist_self] at h1
    exact hab (dist_eq_zero.1 h1.symm)
  have hra : r a = 0 := by
    have h1 := hr a ha
    have : r a • v = 0 := by simpa using h1.symm
    exact (smul_eq_zero.1 this).resolve_right hv0
  have hga : g a = 0 := by
    have h1 := hg a ha
    have : g a • w = 0 := by simpa using h1.symm
    exact (smul_eq_zero.1 this).resolve_right hw0
  have hn : 0 < ‖w‖ ^ 2 := by positivity
  have hm : 0 < ‖v‖ ^ 2 := by positivity
  have hrb : r b ≠ 0 := by
    intro h0; apply hab; have := hr b hb; rw [h0] at this; simpa using this.symm
  -- the map is linear in the parameter
  have key : ∀ x ∈ S, g x * r b = g b * r x := by
    intro x hx
    have h1 := d x hx a ha
    have h2 := d b hb a ha
    have h3 := d x hx b hb
    rw [hra, hga, sub_zero, sub_zero] at h1 h2
    have h4 : g x * g b * ‖w‖ ^ 2 = r x * r b * ‖v‖ ^ 2 := by linear_combination (h1 + h2 - h3) / 2
    have h5 : (g x * r b - g b * r x) ^ 2 * ‖w‖ ^ 2 = 0 := by linear_combination r b ^ 2 * h1 + r x ^ 2 * h2 - 2 * r x * r b * h4
    have h6 := (mul_eq_zero.1 h5).resolve_right hn.ne'
    exact sub_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 h6)
  rw [collinear_iff_exists_forall_eq_smul_vadd]
  refine ⟨midpoint ℝ a (f a), (1 / 2 : ℝ) • v + (g b / r b / 2) • w, ?_⟩
  rintro _ ⟨x, hx, rfl⟩
  refine ⟨r x, ?_⟩
  have h1 : g x = r x * (g b / r b) := by field_simp; linear_combination key x hx
  simp only [midpoint_eq_smul_add, vadd_eq_add]
  nth_rw 1 [hr x hx]
  rw [hg x hx, h1, vadd_eq_add, invOf_eq_inv]
  module

/-! ### Constant chords -/

/-- Q60681777, **Constant chord theorem**: two circles `k₁` and `k₂` in the plane meet in `P` and `Q`. For a point `Z` of `k₁`, different from `P` and `Q`,
the lines `ZP` and `ZQ` meet `k₂` a second time in `P₁` and `Q₁` (where `P₁ = P` if `ZP` is a tangent of `k₂`). The length of the chord `P₁Q₁` does not
depend on `Z`; it is the product of `PQ` and the distance of the centres divided by the radius of `k₁`. -/
theorem constant_chord {k₁ k₂ : EuclideanGeometry.Sphere ℂ} {P Q Z : ℂ} (hPQ : P ≠ Q) (hP₁ : P ∈ k₁) (hQ₁ : Q ∈ k₁) (hP₂ : P ∈ k₂) (hQ₂ : Q ∈ k₂)
    (hZ : Z ∈ k₁) (hZP : Z ≠ P) (hZQ : Z ≠ Q) :
    dist (k₂.secondInter P (Z - P)) (k₂.secondInter Q (Z - Q)) = dist P Q * dist k₁.center k₂.center / k₁.radius := by
  obtain ⟨c, r⟩ := k₁
  obtain ⟨d, r'⟩ := k₂
  simp only [EuclideanGeometry.mem_sphere] at *
  have hr : 0 < r := by
    rcases (dist_nonneg.trans_eq hP₁).eq_or_lt with h | h
    · exact absurd ((dist_eq_zero.1 (hP₁.trans h.symm)).trans (dist_eq_zero.1 (hQ₁.trans h.symm)).symm) hPQ
    · exact h
  have sq : ∀ x y : ℂ, dist x y ^ 2 = (x.re - y.re) ^ 2 + (x.im - y.im) ^ 2 := fun x y => by
    rw [dist_eq_norm, ← Complex.normSq_eq_norm_sq, Complex.normSq_apply, Complex.sub_re, Complex.sub_im]; ring
  have pos : ∀ {x y : ℂ}, x ≠ y → (x.re - y.re) ^ 2 + (x.im - y.im) ^ 2 ≠ 0 := fun h => by rw [← sq]; exact pow_ne_zero 2 (dist_ne_zero.2 h)
  have i₁ := congrArg (· ^ 2) hP₁; have i₂ := congrArg (· ^ 2) hQ₁; have i₃ := congrArg (· ^ 2) hZ
  have j₁ := congrArg (· ^ 2) hP₂; have j₂ := congrArg (· ^ 2) hQ₂
  simp only [sq] at i₁ i₂ i₃ j₁ j₂
  have nP := pos hZP; have nQ := pos hZQ; have nPQ := pos hPQ
  rw [eq_div_iff hr.ne', ← sq_eq_sq₀ (by positivity) (by positivity), mul_pow, mul_pow, sq, sq, sq]
  have e : ∀ X : ℂ, ((⟨d, r'⟩ : EuclideanGeometry.Sphere ℂ).secondInter X (Z - X)) =
      X + ((-2 * ((Z.re - X.re) * (X.re - d.re) + (Z.im - X.im) * (X.im - d.im)) / ((Z.re - X.re) ^ 2 + (Z.im - X.im) ^ 2) : ℝ) : ℂ) * (Z - X) := by
    intro X
    rw [EuclideanGeometry.Sphere.secondInter, vadd_eq_add, Complex.real_smul, add_comm, Complex.inner, Complex.inner]
    congr 4
    · simp; ring
    · simp; ring
  rw [e, e]
  simp only [Complex.add_re, Complex.add_im, Complex.re_ofReal_mul, Complex.im_ofReal_mul, Complex.sub_re, Complex.sub_im]
  generalize Z.re = z1 at *; generalize Z.im = z2 at *; generalize P.re = p1 at *; generalize P.im = p2 at *
  generalize Q.re = q1 at *; generalize Q.im = q2 at *; generalize c.re = c1 at *; generalize c.im = c2 at *
  generalize d.re = d1 at *; generalize d.im = d2 at *
  -- the vectors from `Z`, and the power of `Z` with respect to the second circle
  obtain ⟨a1, rfl⟩ : ∃ a1, p1 = z1 + a1 := ⟨p1 - z1, by ring⟩
  obtain ⟨a2, rfl⟩ : ∃ a2, p2 = z2 + a2 := ⟨p2 - z2, by ring⟩
  obtain ⟨b1, rfl⟩ : ∃ b1, q1 = z1 + b1 := ⟨q1 - z1, by ring⟩
  obtain ⟨b2, rfl⟩ : ∃ b2, q2 = z2 + b2 := ⟨q2 - z2, by ring⟩
  obtain ⟨w1, rfl⟩ : ∃ w1, z1 = c1 + w1 := ⟨z1 - c1, by ring⟩
  obtain ⟨w2, rfl⟩ : ∃ w2, z2 = c2 + w2 := ⟨z2 - c2, by ring⟩
  obtain ⟨v1, rfl⟩ : ∃ v1, d1 = c1 + v1 := ⟨d1 - c1, by ring⟩
  obtain ⟨v2, rfl⟩ : ∃ v2, d2 = c2 + v2 := ⟨d2 - c2, by ring⟩
  have nA : a1 ^ 2 + a2 ^ 2 ≠ 0 := fun h => nP (by linear_combination h)
  have nB : b1 ^ 2 + b2 ^ 2 ≠ 0 := fun h => nQ (by linear_combination h)
  have nE : (a1 - b1) ^ 2 + (a2 - b2) ^ 2 ≠ 0 := fun h => nPQ (by linear_combination h)
  have h1 : 2 * (w1 * a1 + w2 * a2) = -(a1 ^ 2 + a2 ^ 2) := by linear_combination i₁ - i₃
  have h2 : 2 * (w1 * b1 + w2 * b2) = -(b1 ^ 2 + b2 ^ 2) := by linear_combination i₂ - i₃
  have hr2 : r ^ 2 = w1 ^ 2 + w2 ^ 2 := by linear_combination -i₃
  have h3 : v1 * (a1 - b1) + v2 * (a2 - b2) = 0 := by linear_combination (i₁ - i₂ - j₁ + j₂) / 2
  set X := a1 * b2 - a2 * b1 with hX
  have h4 : 4 * X ^ 2 * (w1 ^ 2 + w2 ^ 2) = (a1 ^ 2 + a2 ^ 2) * (b1 ^ 2 + b2 ^ 2) * ((a1 - b1) ^ 2 + (a2 - b2) ^ 2) := by
    have x1 : 2 * X * w1 = -(a1 ^ 2 + a2 ^ 2) * b2 + (b1 ^ 2 + b2 ^ 2) * a2 := by linear_combination b2 * h1 - a2 * h2
    have x2 : 2 * X * w2 = (a1 ^ 2 + a2 ^ 2) * b1 - (b1 ^ 2 + b2 ^ 2) * a1 := by linear_combination a1 * h2 - b1 * h1
    calc 4 * X ^ 2 * (w1 ^ 2 + w2 ^ 2) = (2 * X * w1) ^ 2 + (2 * X * w2) ^ 2 := by ring
      _ = _ := by rw [x1, x2]; ring
  have h5 : (a1 * v1 + a2 * v2) ^ 2 * ((a1 - b1) ^ 2 + (a2 - b2) ^ 2) = X ^ 2 * (v1 ^ 2 + v2 ^ 2) := by
    refine mul_right_cancel₀ nE ?_
    have y1 : (a1 * v1 + a2 * v2) * ((a1 - b1) ^ 2 + (a2 - b2) ^ 2) = -X * (v1 * (a2 - b2) - v2 * (a1 - b1)) := by
      linear_combination (a1 * (a1 - b1) + a2 * (a2 - b2)) * h3
    have y2 : (v1 ^ 2 + v2 ^ 2) * ((a1 - b1) ^ 2 + (a2 - b2) ^ 2) = (v1 * (a2 - b2) - v2 * (a1 - b1)) ^ 2 := by
      linear_combination (v1 * (a1 - b1) + v2 * (a2 - b2)) * h3
    calc _ = ((a1 * v1 + a2 * v2) * ((a1 - b1) ^ 2 + (a2 - b2) ^ 2)) ^ 2 := by ring
      _ = X ^ 2 * (v1 * (a2 - b2) - v2 * (a1 - b1)) ^ 2 := by rw [y1]; ring
      _ = _ := by rw [← y2]; ring
  have h6 : 4 * (a1 * v1 + a2 * v2) ^ 2 * (w1 ^ 2 + w2 ^ 2) = (a1 ^ 2 + a2 ^ 2) * (b1 ^ 2 + b2 ^ 2) * (v1 ^ 2 + v2 ^ 2) := by
    refine mul_right_cancel₀ nE ?_
    linear_combination 4 * (w1 ^ 2 + w2 ^ 2) * h5 + (v1 ^ 2 + v2 ^ 2) * h4
  have kb : a1 * v1 + a2 * v2 = b1 * v1 + b2 * v2 := by linear_combination h3
  have la : 2 * ((w1 + a1 - v1) * a1 + (w2 + a2 - v2) * a2) = (a1 ^ 2 + a2 ^ 2) - 2 * (a1 * v1 + a2 * v2) := by linear_combination h1
  have lb : 2 * ((w1 + b1 - v1) * b1 + (w2 + b2 - v2) * b2) = (b1 ^ 2 + b2 ^ 2) - 2 * (a1 * v1 + a2 * v2) := by rw [kb]; linear_combination h2
  have ma : -2 * ((c1 + w1 - (c1 + w1 + a1)) * (c1 + w1 + a1 - (c1 + v1)) + (c2 + w2 - (c2 + w2 + a2)) * (c2 + w2 + a2 - (c2 + v2))) /
      ((c1 + w1 - (c1 + w1 + a1)) ^ 2 + (c2 + w2 - (c2 + w2 + a2)) ^ 2) = 1 - 2 * (a1 * v1 + a2 * v2) / (a1 ^ 2 + a2 ^ 2) := by
    rw [show (c1 + w1 - (c1 + w1 + a1)) ^ 2 + (c2 + w2 - (c2 + w2 + a2)) ^ 2 = a1 ^ 2 + a2 ^ 2 by ring]
    field_simp; linear_combination la
  have mb : -2 * ((c1 + w1 - (c1 + w1 + b1)) * (c1 + w1 + b1 - (c1 + v1)) + (c2 + w2 - (c2 + w2 + b2)) * (c2 + w2 + b2 - (c2 + v2))) /
      ((c1 + w1 - (c1 + w1 + b1)) ^ 2 + (c2 + w2 - (c2 + w2 + b2)) ^ 2) = 1 - 2 * (a1 * v1 + a2 * v2) / (b1 ^ 2 + b2 ^ 2) := by
    rw [show (c1 + w1 - (c1 + w1 + b1)) ^ 2 + (c2 + w2 - (c2 + w2 + b2)) ^ 2 = b1 ^ 2 + b2 ^ 2 by ring]
    field_simp; linear_combination lb
  rw [ma, mb, hr2]
  generalize a1 * v1 + a2 * v2 = k at *
  have h7 : ∀ A B : ℝ, A = a1 ^ 2 + a2 ^ 2 → B = b1 ^ 2 + b2 ^ 2 → A ≠ 0 → B ≠ 0 →
      ((c1 + w1 + a1 + (1 - 2 * k / A) * (c1 + w1 - (c1 + w1 + a1)) - (c1 + w1 + b1 + (1 - 2 * k / B) * (c1 + w1 - (c1 + w1 + b1)))) ^ 2 +
      (c2 + w2 + a2 + (1 - 2 * k / A) * (c2 + w2 - (c2 + w2 + a2)) - (c2 + w2 + b2 + (1 - 2 * k / B) * (c2 + w2 - (c2 + w2 + b2)))) ^ 2) * (A * B) =
      4 * k ^ 2 * ((a1 - b1) ^ 2 + (a2 - b2) ^ 2) := by
    intro A B hA hB nA nB
    have : ((c1 + w1 + a1 + (1 - 2 * k / A) * (c1 + w1 - (c1 + w1 + a1)) - (c1 + w1 + b1 + (1 - 2 * k / B) * (c1 + w1 - (c1 + w1 + b1)))) ^ 2 +
      (c2 + w2 + a2 + (1 - 2 * k / A) * (c2 + w2 - (c2 + w2 + a2)) - (c2 + w2 + b2 + (1 - 2 * k / B) * (c2 + w2 - (c2 + w2 + b2)))) ^ 2) =
      4 * k ^ 2 * ((a1 ^ 2 + a2 ^ 2) / A ^ 2 + (b1 ^ 2 + b2 ^ 2) / B ^ 2 - 2 * (a1 * b1 + a2 * b2) / (A * B)) := by field_simp; ring
    rw [this, ← hA, ← hB]
    have : (a1 - b1) ^ 2 + (a2 - b2) ^ 2 = A + B - 2 * (a1 * b1 + a2 * b2) := by rw [hA, hB]; ring
    rw [this]; field_simp; ring
  refine mul_right_cancel₀ (mul_ne_zero nA nB) ?_
  have h8 := h7 _ _ rfl rfl nA nB
  linear_combination (w1 ^ 2 + w2 ^ 2) * h8 + ((a1 - b1) ^ 2 + (a2 - b2) ^ 2) * h6

theorem constant_chord' {k₁ k₂ : EuclideanGeometry.Sphere ℂ} {P Q Z Z' : ℂ} (hPQ : P ≠ Q) (hP₁ : P ∈ k₁) (hQ₁ : Q ∈ k₁) (hP₂ : P ∈ k₂) (hQ₂ : Q ∈ k₂)
    (hZ : Z ∈ k₁) (hZP : Z ≠ P) (hZQ : Z ≠ Q) (hZ' : Z' ∈ k₁) (hZP' : Z' ≠ P) (hZQ' : Z' ≠ Q) :
    dist (k₂.secondInter P (Z - P)) (k₂.secondInter Q (Z - Q)) = dist (k₂.secondInter P (Z' - P)) (k₂.secondInter Q (Z' - Q)) := by
  rw [constant_chord hPQ hP₁ hQ₁ hP₂ hQ₂ hZ hZP hZQ, constant_chord hPQ hP₁ hQ₁ hP₂ hQ₂ hZ' hZP' hZQ']

/-! ### Reuschle's theorem -/

/-- If Ceva's product is right, three lines through the vertices are concurrent or parallel. -/
theorem ceva_converse {A B C : V} (hABC : AffineIndependent ℝ ![A, B, C]) {x y z : ℝ} (h : x * y * z = (1 - x) * (1 - y) * (1 - z)) :
    (∃ P, P ∈ line[ℝ, A, AffineMap.lineMap B C x] ∧ P ∈ line[ℝ, B, AffineMap.lineMap C A y] ∧ P ∈ line[ℝ, C, AffineMap.lineMap A B z]) ∨
      line[ℝ, A, AffineMap.lineMap B C x] ∥ line[ℝ, B, AffineMap.lineMap C A y] ∧ line[ℝ, B, AffineMap.lineMap C A y] ∥
        line[ℝ, C, AffineMap.lineMap A B z] := by
  have lm : ∀ (X Y : V) (s : ℝ), AffineMap.lineMap X Y s = (1 - s) • X + s • Y := fun X Y s => AffineMap.lineMap_apply_module _ _ _
  have mem : ∀ {X Y Q : V} (s : ℝ), Q = (1 - s) • X + s • Y → Q ∈ line[ℝ, X, Y] := fun s h =>
    h ▸ lm _ _ _ ▸ AffineMap.lineMap_mem_affineSpan_pair _ _ _
  have par : ∀ {X Y X' Y' : V} (c : ℝ), c ≠ 0 → Y - X = c • (Y' - X') → line[ℝ, X, Y] ∥ line[ℝ, X', Y'] := by
    intro X Y X' Y' c hc h
    have sp : ∀ U W : V, vectorSpan ℝ {U, W} = Submodule.span ℝ {W - U} := fun U W => by
      ext v; rw [mem_vectorSpan_pair_rev, Submodule.mem_span_singleton]; rfl
    rw [AffineSubspace.affineSpan_pair_parallel_iff_vectorSpan_eq, sp, sp, h, Submodule.span_singleton_smul_eq (IsUnit.mk0 c hc)]
  by_cases hd : x = 0 ∧ y = 1
  · obtain ⟨rfl, rfl⟩ := hd
    refine .inl ⟨AffineMap.lineMap A B z, ?_, ?_, right_mem_affineSpan_pair ℝ _ _⟩
    · rw [AffineMap.lineMap_apply_zero]; exact AffineMap.lineMap_mem_affineSpan_pair _ _ _
    · rw [AffineMap.lineMap_apply_one]; exact mem (1 - z) (by rw [lm]; module)
  by_cases hσ : x * y + (1 - x) * (1 - y) + x * (1 - y) = 0
  · right
    have n1 : 1 - y ≠ 0 := fun h0 => hd ⟨by
      have hy : y = 1 := by linarith
      rw [hy] at hσ; linarith, by linarith⟩
    have n2 : x ≠ 0 := by
      rintro rfl; exact n1 (by linarith)
    have n3 : x * y + (1 - x) * (1 - y) ≠ 0 := fun h0 => mul_ne_zero n2 n1 (by linarith)
    have e1 : x * (1 - y) = -(x * y + (1 - x) * (1 - y)) := by linarith
    constructor
    · refine par (x / (1 - y)) (div_ne_zero n2 n1) ?_
      have : (1 - y) • (AffineMap.lineMap B C x - A) = x • (AffineMap.lineMap C A y - B) := by
        rw [lm, lm]
        have hx : x * y = -(1 - y) := by linarith
        have : ∀ u : ℝ, u = x * y + (1 - y) → u • (A - B) = 0 := fun u hu => by rw [hu, hx]; simp
        have h1 := this _ rfl
        linear_combination (norm := module) -h1
      rw [div_eq_inv_mul, mul_smul, ← this, smul_smul, inv_mul_cancel₀ n1, one_smul]
    · refine par ((x * y + (1 - x) * (1 - y)) / x) (div_ne_zero n3 n2) ?_
      have : x • (AffineMap.lineMap C A y - B) = (x * y + (1 - x) * (1 - y)) • (AffineMap.lineMap A B z - C) := by
        rw [lm, lm]
        have h1 : (x * y * z - (1 - x) * (1 - y) * (1 - z)) • (A - B) = 0 := by rw [h, sub_self, zero_smul]
        have h2 : (x * y + (1 - x) * (1 - y) + x * (1 - y)) • (B - C) = 0 := by rw [hσ, zero_smul]
        linear_combination (norm := module) h1 - h2
      rw [div_eq_inv_mul, mul_smul, ← this, smul_smul, inv_mul_cancel₀ n2, one_smul]
  · left
    set σ := x * y + (1 - x) * (1 - y) + x * (1 - y) with hσ'
    have key : ∀ {U W : V}, σ • U = σ • W → U = W := fun h => smul_right_injective V hσ h
    refine ⟨σ⁻¹ • ((x * y) • A + ((1 - x) * (1 - y)) • B + (x * (1 - y)) • C), mem ((1 - y) / σ) (key ?_), mem (x / σ) (key ?_),
      mem ((x * y + (1 - x) * (1 - y)) / σ) (key ?_)⟩
    all_goals
      have e : ∀ (s : ℝ) (X Y : V), σ • ((1 - s / σ) • X + (s / σ) • Y) = (σ - s) • X + s • Y := fun s X Y => by
        rw [smul_add, smul_smul, smul_smul, mul_div_cancel₀ _ hσ, show σ * (1 - s / σ) = σ - s by field_simp]
      rw [e, lm, smul_smul, mul_inv_cancel₀ hσ, one_smul]
    · rw [hσ']; module
    · rw [hσ']; module
    · have h1 : (x * y * z - (1 - x) * (1 - y) * (1 - z)) • (A - B) = 0 := by rw [h, sub_self, zero_smul]
      rw [hσ']; linear_combination (norm := module) h1

/-- Q2013213, **Reuschle's theorem** (Terquem's theorem): let the points `D`, `E`, `F` lie on the side lines `BC`, `CA`, `AB` of a triangle, different from the
vertices, and let the lines `AD`, `BE`, `CF` be concurrent. A circle through `D`, `E`, `F` meets the side lines a second time in `D'`, `E'`, `F'` (the same
point again if the side line is a tangent). Then the lines `AD'`, `BE'`, `CF'` are concurrent too, or they are parallel. -/
theorem reuschle {A B C P : V} (hABC : AffineIndependent ℝ ![A, B, C]) {x y z : ℝ} (hx : x ≠ 0) (hy : y ≠ 0) (hz : z ≠ 0)
    {k : EuclideanGeometry.Sphere V} (hD : AffineMap.lineMap B C x ∈ k) (hE : AffineMap.lineMap C A y ∈ k) (hF : AffineMap.lineMap A B z ∈ k)
    (h₁ : P ∈ line[ℝ, A, AffineMap.lineMap B C x]) (h₂ : P ∈ line[ℝ, B, AffineMap.lineMap C A y]) (h₃ : P ∈ line[ℝ, C, AffineMap.lineMap A B z]) :
    (∃ P', P' ∈ line[ℝ, A, k.secondInter (AffineMap.lineMap B C x) (C - B)] ∧ P' ∈ line[ℝ, B, k.secondInter (AffineMap.lineMap C A y) (A - C)] ∧
        P' ∈ line[ℝ, C, k.secondInter (AffineMap.lineMap A B z) (B - A)]) ∨
      line[ℝ, A, k.secondInter (AffineMap.lineMap B C x) (C - B)] ∥ line[ℝ, B, k.secondInter (AffineMap.lineMap C A y) (A - C)] ∧
        line[ℝ, B, k.secondInter (AffineMap.lineMap C A y) (A - C)] ∥ line[ℝ, C, k.secondInter (AffineMap.lineMap A B z) (B - A)] := by
  have hceva : x * y * z = (1 - x) * (1 - y) * (1 - z) := by
    have := Affine.Triangle.prod_eq_prod_one_sub_of_mem_line_point_lineMap (t := ⟨![A, B, C], hABC⟩) (r := ![x, y, z]) (p' := P) (by
      intro i; fin_cases i
      · exact h₁
      · exact h₂
      · exact h₃)
    simpa [Fin.prod_univ_three] using this
  -- the second point on a side and the powers of the vertices
  have key : ∀ (X Y : V) (s : ℝ), X ≠ Y → AffineMap.lineMap X Y s ∈ k → ∃ s' : ℝ, k.secondInter (AffineMap.lineMap X Y s) (Y - X) = AffineMap.lineMap X Y s' ∧
      s * s' * ‖Y - X‖ ^ 2 = ‖X - k.center‖ ^ 2 - k.radius ^ 2 ∧ (1 - s) * (1 - s') * ‖Y - X‖ ^ 2 = ‖Y - k.center‖ ^ 2 - k.radius ^ 2 := by
    intro X Y s hXY hs
    have hn : ‖Y - X‖ ≠ 0 := norm_ne_zero_iff.2 (sub_ne_zero.2 hXY.symm)
    rw [EuclideanGeometry.mem_sphere, dist_eq_norm, AffineMap.lineMap_apply, vsub_eq_sub, vadd_eq_add] at hs
    have e0 : s • (Y - X) + X - k.center = s • (Y - X) + (X - k.center) := by abel
    rw [e0] at hs
    have h1 := congrArg (· ^ 2) hs
    simp only [norm_add_sq_real, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs, inner_smul_left, RCLike.conj_to_real] at h1
    refine ⟨-s - 2 * ⟪Y - X, X - k.center⟫ / ‖Y - X‖ ^ 2, ?_, ?_, ?_⟩
    · rw [EuclideanGeometry.Sphere.secondInter, AffineMap.lineMap_apply, AffineMap.lineMap_apply, vsub_eq_sub, vsub_eq_sub, vadd_eq_add, vadd_eq_add,
        vadd_eq_add, e0, inner_add_right, inner_smul_right, real_inner_self_eq_norm_sq, ← add_assoc, ← add_smul]
      congr 2; field_simp; ring
    · field_simp; linear_combination -h1
    · have : ‖Y - k.center‖ ^ 2 = ‖Y - X‖ ^ 2 + 2 * ⟪Y - X, X - k.center⟫ + ‖X - k.center‖ ^ 2 := by rw [← norm_add_sq_real]; congr 2; abel
      rw [this]; field_simp; linear_combination -h1
  have inj := hABC.injective
  have hAB : A ≠ B := fun h => by simpa using inj (show ![A, B, C] 0 = ![A, B, C] 1 from h)
  have hBC : B ≠ C := fun h => by simpa using inj (show ![A, B, C] 1 = ![A, B, C] 2 from h)
  have hCA : C ≠ A := fun h => by simpa using inj (show ![A, B, C] 2 = ![A, B, C] 0 from h)
  obtain ⟨x', ex, x1, x2⟩ := key B C x hBC hD
  obtain ⟨y', ey, y1, y2⟩ := key C A y hCA hE
  obtain ⟨z', ez, z1, z2⟩ := key A B z hAB hF
  rw [ex, ey, ez]
  refine ceva_converse hABC ?_
  have n1 : ‖C - B‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.2 (sub_ne_zero.2 hBC.symm))
  have n2 : ‖A - C‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.2 (sub_ne_zero.2 hCA.symm))
  have n3 : ‖B - A‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.2 (sub_ne_zero.2 hAB.symm))
  refine mul_left_cancel₀ (mul_ne_zero (mul_ne_zero (mul_ne_zero hx hy) hz) (mul_ne_zero (mul_ne_zero n1 n2) n3)) ?_
  calc _ = (x * x' * ‖C - B‖ ^ 2) * (y * y' * ‖A - C‖ ^ 2) * (z * z' * ‖B - A‖ ^ 2) := by ring
    _ = ((1 - x) * (1 - x') * ‖C - B‖ ^ 2) * ((1 - y) * (1 - y') * ‖A - C‖ ^ 2) * ((1 - z) * (1 - z') * ‖B - A‖ ^ 2) := by
      rw [x1, y1, z1, x2, y2, z2]; ring
    _ = _ := by rw [hceva]; ring

/-! ### Lami's theorem -/

/-- Q1149522, **Lami's theorem**: three forces `a`, `b`, `c` that are in equilibrium and do not act along one line are proportional to the sines of the angles
between the two other forces. -/
theorem lami {a b c : V} (h : a + b + c = 0) (hab : LinearIndependent ℝ ![a, b]) :
    ‖a‖ / Real.sin (InnerProductGeometry.angle b c) = ‖b‖ / Real.sin (InnerProductGeometry.angle c a) ∧
      ‖b‖ / Real.sin (InnerProductGeometry.angle c a) = ‖c‖ / Real.sin (InnerProductGeometry.angle a b) ∧
      0 < Real.sin (InnerProductGeometry.angle a b) ∧ 0 < Real.sin (InnerProductGeometry.angle b c) ∧
      0 < Real.sin (InnerProductGeometry.angle c a) := by
  have hc : c = -(a + b) := by rw [eq_neg_iff_add_eq_zero, add_comm]; exact h
  have hli := LinearIndependent.pair_iff.1 hab
  have ha0 : a ≠ 0 := by rintro rfl; exact one_ne_zero (hli 1 0 (by simp)).1
  have hb0 : b ≠ 0 := by rintro rfl; exact one_ne_zero (hli 0 1 (by simp)).2
  have hc0 : c ≠ 0 := by rintro rfl; exact one_ne_zero (hli 1 1 (by simpa using h)).1
  have s1 := InnerProductGeometry.sin_angle_mul_norm_mul_norm a b
  have s2 := InnerProductGeometry.sin_angle_mul_norm_mul_norm b c
  have s3 := InnerProductGeometry.sin_angle_mul_norm_mul_norm c a
  have e2 : ⟪b, b⟫ * ⟪c, c⟫ - ⟪b, c⟫ * ⟪b, c⟫ = ⟪a, a⟫ * ⟪b, b⟫ - ⟪a, b⟫ * ⟪a, b⟫ := by
    rw [hc]; simp only [inner_neg_left, inner_neg_right, inner_add_left, inner_add_right, real_inner_comm a b]; ring
  have e3 : ⟪c, c⟫ * ⟪a, a⟫ - ⟪c, a⟫ * ⟪c, a⟫ = ⟪a, a⟫ * ⟪b, b⟫ - ⟪a, b⟫ * ⟪a, b⟫ := by
    rw [hc]; simp only [inner_neg_left, inner_neg_right, inner_add_left, inner_add_right, real_inner_comm a b]; ring
  rw [e2, ← s1] at s2
  rw [e3, ← s1] at s3
  have na := norm_pos_iff.2 ha0; have nb := norm_pos_iff.2 hb0; have nc := norm_pos_iff.2 hc0
  have hpos : 0 < Real.sin (InnerProductGeometry.angle a b) := by
    refine lt_of_le_of_ne (InnerProductGeometry.sin_angle_nonneg _ _) fun h0 => ?_
    have h1 := InnerProductGeometry.sin_eq_zero_iff_angle_eq_zero_or_angle_eq_pi.1 h0.symm
    rcases h1 with h1 | h1
    · obtain ⟨-, r, hr, h2⟩ := InnerProductGeometry.angle_eq_zero_iff.1 h1
      exact one_ne_zero (neg_eq_zero.1 (hli r (-1) (by rw [h2]; module)).2)
    · obtain ⟨-, r, hr, h2⟩ := InnerProductGeometry.angle_eq_pi_iff.1 h1
      exact one_ne_zero (neg_eq_zero.1 (hli r (-1) (by rw [h2]; module)).2)
  set x := Real.sin (InnerProductGeometry.angle a b)
  have p2 : 0 < Real.sin (InnerProductGeometry.angle b c) := by
    have : 0 < Real.sin (InnerProductGeometry.angle b c) * (‖b‖ * ‖c‖) := by rw [s2]; positivity
    exact pos_of_mul_pos_left this (by positivity)
  have p3 : 0 < Real.sin (InnerProductGeometry.angle c a) := by
    have : 0 < Real.sin (InnerProductGeometry.angle c a) * (‖c‖ * ‖a‖) := by rw [s3]; positivity
    exact pos_of_mul_pos_left this (by positivity)
  refine ⟨?_, ?_, hpos, p2, p3⟩
  · rw [div_eq_div_iff p2.ne' p3.ne']
    exact mul_right_cancel₀ nc.ne' (by linear_combination s3 - s2)
  · rw [div_eq_div_iff p3.ne' hpos.ne']
    exact mul_right_cancel₀ na.ne' (by linear_combination -s3)

/-! ### Dinostratus' theorem -/

/-- The quadratrix of Hippias for the square with the vertices `(0, 0)`, `(a, 0)`, `(a, a)`, `(0, a)`: a horizontal line moves with constant speed from the upper
side to the lower side; in the same time a ray turns with constant speed about `(0, 0)` from the left side to the lower side. The curve consists of the
intersections of the line and the ray at the times `t`, `0 ≤ t < 1` (at the time `1` the line and the ray coincide). -/
def quadratrix (a : ℝ) : Set (ℝ × ℝ) :=
  {p | ∃ t ∈ Ico (0 : ℝ) 1, p.2 = a * (1 - t) ∧ ∃ r : ℝ, 0 ≤ r ∧ p = (r * Real.cos (Real.pi / 2 * (1 - t)), r * Real.sin (Real.pi / 2 * (1 - t)))}

/-- Q1125462, **Dinostratus' theorem**: the quadratrix, closed by its end point, meets the lower side of the square with the side `a` in exactly one point `J`,
and it divides the side in the ratio `AJ : AB = 2 : π`. -/
theorem dinostratus {a : ℝ} (ha : 0 < a) : closure (quadratrix a) ∩ {p | p.2 = 0} = {(a * (2 / Real.pi), 0)} := by
  have hpi := Real.pi_pos
  -- the abscissa as a function of the ordinate
  let φ : ℝ → ℝ := fun y => a * (2 / Real.pi) * Real.cos (Real.pi / (2 * a) * y) / Real.sinc (Real.pi / (2 * a) * y)
  have hs0 : Real.sinc (Real.pi / (2 * a) * 0) ≠ 0 := by simp
  have hφ : ContinuousAt φ 0 := by
    refine ContinuousAt.div (continuousAt_const.mul (Real.continuous_cos.comp (continuous_const.mul continuous_id)).continuousAt) ?_ hs0
    exact (Real.continuous_sinc.comp (continuous_const.mul continuous_id)).continuousAt
  have hφ0 : φ 0 = a * (2 / Real.pi) := by simp [φ]
  have hq : ∀ p, p ∈ quadratrix a ↔ 0 < p.2 ∧ p.2 ≤ a ∧ p.1 = φ p.2 := by
    have hsin : ∀ y, 0 < y → y ≤ a → 0 < Real.sin (Real.pi / (2 * a) * y) := fun y h1 h2 => by
      refine Real.sin_pos_of_pos_of_lt_pi (by positivity) ?_
      rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]; nlinarith
    have hφy : ∀ y, 0 < y → φ y = y * Real.cos (Real.pi / (2 * a) * y) / Real.sin (Real.pi / (2 * a) * y) := fun y hy => by
      simp only [φ]
      rw [Real.sinc_of_ne_zero (by positivity)]
      by_cases h : Real.sin (Real.pi / (2 * a) * y) = 0
      · simp [h]
      · field_simp
    rintro ⟨x, y⟩
    constructor
    · rintro ⟨t, ⟨h0, h1⟩, h2, r, hr, h3⟩
      simp only at h2 ⊢
      have hy : 0 < y := by rw [h2]; exact mul_pos ha (by linarith)
      have hya : y ≤ a := by rw [h2]; nlinarith
      have e : Real.pi / 2 * (1 - t) = Real.pi / (2 * a) * y := by rw [h2]; field_simp
      rw [e] at h3
      refine ⟨hy, hya, ?_⟩
      have h4 := congrArg Prod.fst h3; have h5 := congrArg Prod.snd h3
      simp only at h4 h5
      have := hsin y hy hya
      rw [hφy y hy, eq_div_iff this.ne', h4]
      linear_combination -Real.cos (Real.pi / (2 * a) * y) * h5
    · rintro ⟨h1, h2, h3⟩
      simp only at h1 h2 h3
      have e : Real.pi / 2 * (1 - (1 - y / a)) = Real.pi / (2 * a) * y := by field_simp; ring
      refine ⟨1 - y / a, ⟨by rw [sub_nonneg, div_le_one ha]; exact h2, by have := div_pos h1 ha; linarith⟩, by simp; field_simp,
        y / Real.sin (Real.pi / (2 * a) * y), div_nonneg h1.le (hsin y h1 h2).le, ?_⟩
      have := (hsin y h1 h2).ne'
      rw [e, h3, hφy y h1]
      ext
      · simp; field_simp
      · exact (div_mul_cancel₀ y this).symm
  ext ⟨x, y⟩
  simp only [mem_inter_iff, mem_setOf_eq, mem_singleton_iff, Prod.mk.injEq]
  constructor
  · rintro ⟨h1, rfl⟩
    refine ⟨?_, rfl⟩
    obtain ⟨u, hu, hlim⟩ := mem_closure_iff_seq_limit.1 h1
    have l1 : Filter.Tendsto (fun n => (u n).1) Filter.atTop (nhds x) := (continuous_fst.tendsto _).comp hlim
    have l2 : Filter.Tendsto (fun n => (u n).2) Filter.atTop (nhds 0) := (continuous_snd.tendsto _).comp hlim
    have l3 := hφ.tendsto.comp l2
    rw [hφ0] at l3
    refine tendsto_nhds_unique l1 (l3.congr fun n => ?_)
    exact (((hq _).1 (hu n)).2.2).symm
  · rintro ⟨rfl, rfl⟩
    refine ⟨mem_closure_iff_seq_limit.2 ⟨fun n : ℕ => (φ (a / (n + 1)), a / (n + 1)), fun n => (hq _).2 ⟨by positivity, ?_, rfl⟩, ?_⟩, rfl⟩
    · exact div_le_self ha.le (by linarith [n.cast_nonneg (α := ℝ)])
    · have l2 : Filter.Tendsto (fun n : ℕ => a / ((n : ℝ) + 1)) Filter.atTop (nhds 0) := tendsto_const_div_atTop_nhds_zero_nat a |>.comp
        (Filter.tendsto_add_atTop_nat 1) |>.congr fun n => by simp
      have l3 := hφ.tendsto.comp l2
      rw [hφ0] at l3
      exact l3.prodMk_nhds l2

end Thousand.ShortPlane
