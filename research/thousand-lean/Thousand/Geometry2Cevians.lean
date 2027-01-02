import Thousand.GeometryElementary
import Thousand.GeometryErected

/-! # Cevians of a triangle: the theorems of Steiner–Lehmus and Routh -/

namespace Thousand.Cevians

open EuclideanGeometry

section steiner

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

/-- Length of the bisector at `A` of a triangle `A B C`:
`AD² (AB + AC)² = AB · AC ((AB + AC)² - BC²)`. -/
theorem bisector_sq {A B C D : P} (hABC : AffineIndependent ℝ ![A, B, C]) (hD : Wbtw ℝ B D C)
    (h : ∠ B A D = ∠ D A C) :
    dist A D ^ 2 * (dist A B + dist A C) ^ 2 = dist A B * dist A C * ((dist A B + dist A C) ^ 2 - dist B C ^ 2) := by
  have hAB : A ≠ B := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 1 by decide); simpa using this
  have hAC : A ≠ C := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 2 by decide); simpa using this
  have hBC : B ≠ C := by have := hABC.injective.ne (show (1 : Fin 3) ≠ 2 by decide); simpa using this
  have hr := (GeometryElementary.angle_bisector hABC hD).1 h
  have c0 := dist_pos.2 hAB
  have b0 := dist_pos.2 hAC
  have a0 := dist_pos.2 hBC
  obtain ⟨t, ⟨ht0, ht1⟩, rfl⟩ := hD
  rw [dist_left_lineMap, dist_lineMap_right, Real.norm_of_nonneg ht0, Real.norm_of_nonneg (by linarith)] at hr
  have ht : t * (dist A B + dist A C) = dist A B := by
    have h1 : 1 - t ≠ 0 := by
      intro h1; rw [h1] at hr; simp at hr; exact (div_pos c0 b0).ne hr
    rw [mul_div_mul_right _ _ a0.ne', div_eq_div_iff h1 b0.ne'] at hr
    linarith
  have hst : dist A (AffineMap.lineMap B C t) ^ 2 = (1 - t) * dist A B ^ 2 + t * dist A C ^ 2 -
      t * (1 - t) * dist B C ^ 2 := by
    have e : A -ᵥ (AffineMap.lineMap B C t : P) = (1 - t) • (A -ᵥ B) + t • (A -ᵥ C) := by
      rw [AffineMap.lineMap_apply, vsub_vadd_eq_vsub_sub, ← vsub_sub_vsub_cancel_left C B A]; module
    rw [dist_eq_norm_vsub V, e, norm_add_sq_real, inner_smul_left, inner_smul_right, norm_smul, norm_smul,
      dist_eq_norm_vsub V A B, dist_eq_norm_vsub V A C, dist_comm B C, dist_eq_norm_vsub V C B,
      ← vsub_sub_vsub_cancel_left C B A, norm_sub_sq_real]
    simp only [Real.norm_eq_abs, mul_pow, sq_abs, RCLike.conj_to_real]
    ring
  rw [hst]
  set c := dist A B
  set b := dist A C
  set a := dist B C
  have h1 : (1 - t) * (c + b) = b := by linarith
  have : ((1 - t) * c ^ 2 + t * b ^ 2 - t * (1 - t) * a ^ 2) * (c + b) ^ 2 =
      ((1 - t) * (c + b)) * c ^ 2 * (c + b) + (t * (c + b)) * b ^ 2 * (c + b) -
        (t * (c + b)) * ((1 - t) * (c + b)) * a ^ 2 := by ring
  rw [this, h1, ht]; ring

/-- Q1631992, **Steiner–Lehmus theorem**: a triangle `A B C` with two bisectors `B D` and `C E` of equal length is
isosceles. Here `D` is the point of the side `A C` on the bisector of the angle at `B`, and `E` the point of the side
`A B` on the bisector of the angle at `C`. -/
theorem steiner_lehmus {A B C D E : P} (hABC : AffineIndependent ℝ ![A, B, C]) (hD : Wbtw ℝ A D C)
    (hE : Wbtw ℝ A E B) (hBD : ∠ A B D = ∠ D B C) (hCE : ∠ A C E = ∠ E C B) (h : dist B D = dist C E) :
    dist A B = dist A C := by
  have hAB : A ≠ B := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 1 by decide); simpa using this
  have hAC : A ≠ C := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 2 by decide); simpa using this
  have hBC : B ≠ C := by have := hABC.injective.ne (show (1 : Fin 3) ≠ 2 by decide); simpa using this
  have i1 : AffineIndependent ℝ ![B, A, C] := by
    have := hABC.comp_embedding (Equiv.swap (0 : Fin 3) 1).toEmbedding
    convert this using 1; ext i; fin_cases i <;> rfl
  have i2 : AffineIndependent ℝ ![C, A, B] := by
    have := hABC.comp_embedding (finRotate 3).symm.toEmbedding
    convert this using 1; ext i; fin_cases i <;> rfl
  have e1 := bisector_sq i1 hD hBD
  have e2 := bisector_sq i2 hE hCE
  rw [h, dist_comm B A] at e1
  rw [dist_comm C A, dist_comm C B] at e2
  have c0 := dist_pos.2 hAB
  have b0 := dist_pos.2 hAC
  have a0 := dist_pos.2 hBC
  set c := dist A B
  set b := dist A C
  set a := dist B C
  set x := dist C E ^ 2
  have key : a * (b - c) * ((a + b + c) * (a ^ 3 + a ^ 2 * b + a ^ 2 * c + 3 * a * b * c + b ^ 2 * c + b * c ^ 2)) = 0 := by
    linear_combination (b + a) ^ 2 * e1 - (c + a) ^ 2 * e2
  have h1 : a * (b - c) = 0 := (mul_eq_zero.1 key).resolve_right (by positivity)
  linarith [(mul_eq_zero.1 h1).resolve_left a0.ne']

end steiner

section routh

open Thousand.GeometryErected

theorem orient_eq_zero {a b p : ℂ} (h : p ∈ line[ℝ, a, b]) : orient a b p = 0 := by
  obtain ⟨t, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 h
  simp [orient, AffineMap.lineMap_apply]; ring

/-- The point that divides `X Y` in the ratio `1 : k`. -/
theorem divide {X Y D : ℂ} {k : ℝ} (h : Sbtw ℝ X D Y) (hk : dist Y D = k * dist X D) :
    0 < k ∧ (1 + k) * D.re = k * X.re + Y.re ∧ (1 + k) * D.im = k * X.im + Y.im := by
  have h0 : 0 < dist X D := dist_pos.2 h.ne_left.symm
  have h1 : 0 < dist Y D := dist_pos.2 h.ne_right.symm
  have hXY : 0 < dist X Y := dist_pos.2 h.left_ne_right
  obtain ⟨⟨t, ⟨t0, t1⟩, rfl⟩, -, -⟩ := h
  rw [dist_comm Y, dist_lineMap_right, dist_left_lineMap, Real.norm_of_nonneg t0,
    Real.norm_of_nonneg (by linarith)] at hk
  have hk' : 1 - t = k * t := by
    apply mul_right_cancel₀ hXY.ne'; rw [hk]; ring
  refine ⟨?_, ?_, ?_⟩
  · by_contra hneg
    rw [dist_left_lineMap, Real.norm_of_nonneg t0] at h0
    rw [dist_comm Y, dist_lineMap_right, Real.norm_of_nonneg (by linarith), hk'] at h1
    have : 0 < t := (pos_iff_pos_of_mul_pos h0).2 hXY
    nlinarith [mul_pos this hXY]
  · simp [AffineMap.lineMap_apply]; linear_combination (-(Y.re - X.re)) * hk'
  · simp [AffineMap.lineMap_apply]; linear_combination (-(Y.im - X.im)) * hk'

/-- Q1789863, **Routh's theorem**: in a triangle `A B C` take points `D`, `E`, `F` on the sides `B C`, `C A`, `A B` with
`CD = x BD`, `AE = y CE`, `BF = z AF`. The lines `A D`, `B E`, `C F` intersect in `P` (`AD` and `BE`), `Q` (`BE` and `CF`)
and `R` (`CF` and `AD`), and the area of `P Q R` is `(x y z - 1)² / ((x y + y + 1) (y z + z + 1) (z x + x + 1))` times
the area of `A B C`. Here `orient` is twice the signed area; so the two triangles also have the same orientation. -/
theorem routh {A B C D E F P Q R : ℂ} {x y z : ℝ} (hABC : orient A B C ≠ 0) (hD : Sbtw ℝ B D C) (hE : Sbtw ℝ C E A)
    (hF : Sbtw ℝ A F B) (hx : dist C D = x * dist B D) (hy : dist A E = y * dist C E) (hz : dist B F = z * dist A F)
    (hP : P ∈ line[ℝ, A, D]) (hP' : P ∈ line[ℝ, B, E]) (hQ : Q ∈ line[ℝ, B, E]) (hQ' : Q ∈ line[ℝ, C, F])
    (hR : R ∈ line[ℝ, C, F]) (hR' : R ∈ line[ℝ, A, D]) :
    orient P Q R = (x * y * z - 1) ^ 2 / ((x * y + y + 1) * (y * z + z + 1) * (z * x + x + 1)) * orient A B C := by
  obtain ⟨x0, D1, D2⟩ := divide hD hx
  obtain ⟨y0, E1, E2⟩ := divide hE hy
  obtain ⟨z0, F1, F2⟩ := divide hF hz
  -- coordinates with respect to `A`, `B - A`, `C - A`
  have coord : ∀ T : ℂ, ∃ u v : ℝ, T.re = A.re + u * (B.re - A.re) + v * (C.re - A.re) ∧
      T.im = A.im + u * (B.im - A.im) + v * (C.im - A.im) := by
    intro T
    refine ⟨orient A T C / orient A B C, orient A B T / orient A B C, ?_, ?_⟩ <;>
    · field_simp
      simp only [orient, Complex.sub_re, Complex.sub_im]; ring
  have lAD : ∀ T : ℂ, T ∈ line[ℝ, A, D] → ∀ u v : ℝ, T.re = A.re + u * (B.re - A.re) + v * (C.re - A.re) →
      T.im = A.im + u * (B.im - A.im) + v * (C.im - A.im) → u = x * v := by
    intro T hT u v h1 h2
    have h := orient_eq_zero hT
    have : orient A B C * (x * v - u) = 0 := by
      have e : (1 + x) * orient A D T = orient A B C * (x * v - u) := by
        simp only [orient, Complex.sub_re, Complex.sub_im, h1, h2]
        linear_combination (u * (B.im - A.im) + v * (C.im - A.im)) * D1 - (u * (B.re - A.re) + v * (C.re - A.re)) * D2
      rw [← e, h, mul_zero]
    linarith [(mul_eq_zero.1 this).resolve_left hABC]
  have lBE : ∀ T : ℂ, T ∈ line[ℝ, B, E] → ∀ u v : ℝ, T.re = A.re + u * (B.re - A.re) + v * (C.re - A.re) →
      T.im = A.im + u * (B.im - A.im) + v * (C.im - A.im) → (1 - u) * y = v * (1 + y) := by
    intro T hT u v h1 h2
    have h := orient_eq_zero hT
    have : orient A B C * ((1 - u) * y - v * (1 + y)) = 0 := by
      have e : (1 + y) * orient B E T = orient A B C * ((1 - u) * y - v * (1 + y)) := by
        simp only [orient, Complex.sub_re, Complex.sub_im, h1, h2]
        linear_combination (A.im + u * (B.im - A.im) + v * (C.im - A.im) - B.im) * E1 -
          (A.re + u * (B.re - A.re) + v * (C.re - A.re) - B.re) * E2
      rw [← e, h, mul_zero]
    linarith [(mul_eq_zero.1 this).resolve_left hABC]
  have lCF : ∀ T : ℂ, T ∈ line[ℝ, C, F] → ∀ u v : ℝ, T.re = A.re + u * (B.re - A.re) + v * (C.re - A.re) →
      T.im = A.im + u * (B.im - A.im) + v * (C.im - A.im) → u * (1 + z) = 1 - v := by
    intro T hT u v h1 h2
    have h := orient_eq_zero hT
    have : orient A B C * (u * (1 + z) - (1 - v)) = 0 := by
      have e : (1 + z) * orient C F T = orient A B C * (u * (1 + z) - (1 - v)) := by
        simp only [orient, Complex.sub_re, Complex.sub_im, h1, h2]
        linear_combination (A.im + u * (B.im - A.im) + v * (C.im - A.im) - C.im) * F1 -
          (A.re + u * (B.re - A.re) + v * (C.re - A.re) - C.re) * F2
      rw [← e, h, mul_zero]
    linarith [(mul_eq_zero.1 this).resolve_left hABC]
  obtain ⟨u₁, v₁, P1, P2⟩ := coord P
  obtain ⟨u₂, v₂, Q1, Q2⟩ := coord Q
  obtain ⟨u₃, v₃, R1, R2⟩ := coord R
  have a1 := lAD P hP _ _ P1 P2
  have a2 := lBE P hP' _ _ P1 P2
  have b1 := lBE Q hQ _ _ Q1 Q2
  have b2 := lCF Q hQ' _ _ Q1 Q2
  have c1 := lCF R hR _ _ R1 R2
  have c2 := lAD R hR' _ _ R1 R2
  have k1 : x * y + y + 1 ≠ 0 := by positivity
  have k2 : y * z + z + 1 ≠ 0 := by positivity
  have k3 : z * x + x + 1 ≠ 0 := by positivity
  have v1 : v₁ = y / (x * y + y + 1) := by
    rw [eq_div_iff k1]; rw [a1] at a2; linear_combination -a2
  have u1 : u₁ = x * y / (x * y + y + 1) := by rw [a1, v1]; ring
  have u2 : u₂ = 1 / (y * z + z + 1) := by
    rw [eq_div_iff k2]; linear_combination (1 + y) * b2 + b1
  have v2 : v₂ = y * z / (y * z + z + 1) := by
    have : v₂ = 1 - u₂ * (1 + z) := by linarith
    rw [this, u2]; field_simp; ring
  have v3 : v₃ = 1 / (z * x + x + 1) := by
    rw [eq_div_iff k3]; rw [c2] at c1; linear_combination c1
  have u3 : u₃ = x / (z * x + x + 1) := by rw [c2, v3]; ring
  have e : orient P Q R = ((u₂ - u₁) * (v₃ - v₁) - (v₂ - v₁) * (u₃ - u₁)) * orient A B C := by
    simp only [orient, Complex.sub_re, Complex.sub_im, P1, P2, Q1, Q2, R1, R2]; ring
  rw [e, u1, u2, u3, v1, v2, v3]
  congr 1
  field_simp
  ring

end routh

end Thousand.Cevians
