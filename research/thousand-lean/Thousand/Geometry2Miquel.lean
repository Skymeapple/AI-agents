import Thousand.Geometry2Thebault

/-! # Miquel's theorem -/

namespace Thousand.Miquel

open EuclideanGeometry Thousand.Thebault

/-- The computation: `C' = (0, 0)`, the line `A B` is the first axis, `A = (a, 0)`, `B = (b, 0)`, `C = (c, d)`. The
equations of the three circles are `x² + y² - a x - m y = 0`, `x² + y² - b x - n y = 0`, `x² + y² + α x + β y + γ = 0`. -/
theorem core {a b c d m n α β γ t s : ℝ} (hab : a ≠ b) (hd : d ≠ 0) (ht0 : t ≠ 0) (ht1 : t ≠ 1) (hs0 : s ≠ 0)
    (hs1 : s ≠ 1)
    (h1 : (a + t * (c - a)) ^ 2 + (t * d) ^ 2 - a * (a + t * (c - a)) - m * (t * d) = 0)
    (h2 : (b + s * (c - b)) ^ 2 + (s * d) ^ 2 - b * (b + s * (c - b)) - n * (s * d) = 0)
    (h3 : c ^ 2 + d ^ 2 + α * c + β * d + γ = 0)
    (h4 : (a + t * (c - a)) ^ 2 + (t * d) ^ 2 + α * (a + t * (c - a)) + β * (t * d) + γ = 0)
    (h5 : (b + s * (c - b)) ^ 2 + (s * d) ^ 2 + α * (b + s * (c - b)) + β * (s * d) + γ = 0) :
    ∃ x y : ℝ, x ^ 2 + y ^ 2 - a * x - m * y = 0 ∧ x ^ 2 + y ^ 2 - b * x - n * y = 0 ∧
      x ^ 2 + y ^ 2 + α * x + β * y + γ = 0 := by
  have hab' : b - a ≠ 0 := sub_ne_zero.2 hab.symm
  have t1 : 1 - t ≠ 0 := sub_ne_zero.2 ht1.symm
  have s1 : 1 - s ≠ 0 := sub_ne_zero.2 hs1.symm
  have e1 : a * (c - a) + t * ((c - a) ^ 2 + d ^ 2) - m * d = 0 := by
    apply mul_left_cancel₀ ht0; linear_combination h1
  have e2 : b * (c - b) + s * ((c - b) ^ 2 + d ^ 2) - n * d = 0 := by
    apply mul_left_cancel₀ hs0; linear_combination h2
  have e3 : a ^ 2 + α * a + γ = t * ((c - a) ^ 2 + d ^ 2) := by
    apply mul_left_cancel₀ t1; linear_combination h4 - t * h3
  have e4 : b ^ 2 + α * b + γ = s * ((c - b) ^ 2 + d ^ 2) := by
    apply mul_left_cancel₀ s1; linear_combination h5 - s * h3
  have g1 : α * a + γ = -a * c + m * d := by linear_combination e3 + e1
  have g2 : α * b + γ = -b * c + n * d := by linear_combination e4 + e2
  have hα : α = -c + (n - m) * d / (b - a) := by
    field_simp; linear_combination g2 - g1
  have hγ : γ = -a * c + m * d - α * a := by linear_combination g1
  have hβ : β = -(c ^ 2 + d ^ 2 + α * c + γ) / d := by
    field_simp; linear_combination h3
  have hN : (m - n) ^ 2 + (b - a) ^ 2 ≠ 0 := by positivity
  refine ⟨(a * (m - n) + m * (b - a)) / ((m - n) ^ 2 + (b - a) ^ 2) * (m - n),
    (a * (m - n) + m * (b - a)) / ((m - n) ^ 2 + (b - a) ^ 2) * (b - a), ?_, ?_, ?_⟩
  · field_simp; ring
  · field_simp; ring
  · rw [hβ, hγ, hα]; field_simp; ring

/-- Q2449984, **Miquel's theorem**: let `A B C` be a triangle and let `A'`, `B'`, `C'` be points of the lines `B C`, `C A`,
`A B` (on the sides or their extensions) different from the vertices. Then the circles through `A B' C'`, through
`A' B C'` and through `A' B' C` have a common point. The plane is `ℂ`. -/
theorem miquel {A B C A' B' C' : ℂ} (hABC : AffineIndependent ℝ ![A, B, C])
    (hA' : A' ∈ line[ℝ, B, C]) (hB' : B' ∈ line[ℝ, C, A]) (hC' : C' ∈ line[ℝ, A, B])
    (hA'B : A' ≠ B) (hA'C : A' ≠ C) (hB'C : B' ≠ C) (hB'A : B' ≠ A) (hC'A : C' ≠ A) (hC'B : C' ≠ B)
    {sA sB sC : Sphere ℂ} (a1 : A ∈ sA) (a2 : B' ∈ sA) (a3 : C' ∈ sA) (b1 : A' ∈ sB) (b2 : B ∈ sB) (b3 : C' ∈ sB)
    (c1 : A' ∈ sC) (c2 : B' ∈ sC) (c3 : C ∈ sC) : ∃ M, M ∈ sA ∧ M ∈ sB ∧ M ∈ sC := by
  have hAB : A ≠ B := by have := hABC.injective.ne (show (0 : Fin 3) ≠ 1 by decide); simpa using this
  have hL : 0 < dist B A := dist_pos.2 hAB.symm
  have hL2 := GeometryErected.dist_sq B A
  set L := dist B A
  obtain ⟨u, u1, u2⟩ : ∃ u : ℂ, L * u.re = B.re - A.re ∧ L * u.im = B.im - A.im :=
    ⟨⟨(B.re - A.re) / L, (B.im - A.im) / L⟩, by field_simp, by field_simp⟩
  have hu : u.re ^ 2 + u.im ^ 2 = 1 := by
    have : L ^ 2 * (u.re ^ 2 + u.im ^ 2 - 1) = 0 := by
      linear_combination (L * u.re + (B.re - A.re)) * u1 + (L * u.im + (B.im - A.im)) * u2 - hL2
    linarith [(mul_eq_zero.1 this).resolve_left (by positivity)]
  have hds := dist_sq_coords hu (one_pow 2) (o := C')
  have hlX : ∀ x y : ℂ, ∀ s : ℝ, cx C' u (AffineMap.lineMap x y s) = (1 - s) * cx C' u x + s * cx C' u y := by
    intro x y s; simp [cx, AffineMap.lineMap_apply]; ring
  have hlY : ∀ x y : ℂ, ∀ s : ℝ, cy C' u 1 (AffineMap.lineMap x y s) = (1 - s) * cy C' u 1 x + s * cy C' u 1 y := by
    intro x y s; simp [cy, AffineMap.lineMap_apply]; ring
  have X0 : cx C' u C' = 0 := by simp [cx]
  have Y0 : cy C' u 1 C' = 0 := by simp [cy]
  have hext : ∀ {z w : ℂ}, cx C' u z = cx C' u w → cy C' u 1 z = cy C' u 1 w → z = w :=
    ext_coords hu (one_pow 2)
  have hYAB : cy C' u 1 A = cy C' u 1 B := by
    simp only [cy]; linear_combination u.re * u2 - u.im * u1
  obtain ⟨r, hr⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hC'
  have YA : cy C' u 1 A = 0 := by
    have := hlY A B r; rw [hr, Y0, ← hYAB] at this; linarith
  have YB : cy C' u 1 B = 0 := by rw [← hYAB, YA]
  have hab : cx C' u A ≠ cx C' u B := fun h => hAB (hext h hYAB)
  have ha0 : cx C' u A ≠ 0 := fun h => hC'A (hext (by rw [X0, h]) (by rw [Y0, YA]))
  have hb0 : cx C' u B ≠ 0 := fun h => hC'B (hext (by rw [X0, h]) (by rw [Y0, YB]))
  have hd : cy C' u 1 C ≠ 0 := by
    intro h
    have hnc := affineIndependent_iff_not_collinear_set.1 hABC
    apply hnc
    have : C ∈ line[ℝ, A, B] := by
      refine mem_affineSpan_pair_iff_exists_lineMap_eq.2 ⟨(cx C' u C - cx C' u A) / (cx C' u B - cx C' u A), ?_⟩
      have h1 : cx C' u B - cx C' u A ≠ 0 := sub_ne_zero.2 hab.symm
      refine hext ?_ ?_
      · rw [hlX]; field_simp; ring
      · rw [hlY, YA, YB, h]; ring
    have h2 := collinear_insert_of_mem_affineSpan_pair this
    convert h2 using 1
    ext x; simp only [Set.mem_insert_iff, Set.mem_singleton_iff]; tauto
  obtain ⟨t, ht⟩ := mem_affineSpan_pair_iff_exists_lineMap_rev_eq.1 hB'
  obtain ⟨s, hs⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hA'
  have ht0 : t ≠ 0 := by rintro rfl; exact hB'A (by simpa using ht.symm)
  have ht1 : t ≠ 1 := by rintro rfl; exact hB'C (by simpa using ht.symm)
  have hs0 : s ≠ 0 := by rintro rfl; exact hA'B (by simpa using hs.symm)
  have hs1 : s ≠ 1 := by rintro rfl; exact hA'C (by simpa using hs.symm)
  have eq : ∀ {S : Sphere ℂ} {Z : ℂ}, Z ∈ S → (cx C' u Z - cx C' u S.center) ^ 2 +
      (cy C' u 1 Z - cy C' u 1 S.center) ^ 2 = S.radius ^ 2 := by
    intro S Z h; rw [← hds, mem_sphere.1 h]
  have eqA := eq a1
  have eqA' := eq a2
  have eqA'' := eq a3
  have eqB := eq b1
  have eqB' := eq b2
  have eqB'' := eq b3
  have eqC := eq c1
  have eqC' := eq c2
  have eqC'' := eq c3
  rw [← hs, hlX, hlY] at eqB eqC
  rw [← ht, hlX, hlY] at eqA' eqC'
  rw [X0, Y0] at eqA'' eqB''
  rw [YA] at eqA eqA' eqC'
  rw [YB] at eqB eqB' eqC
  have pA : 2 * cx C' u sA.center = cx C' u A := by
    apply mul_left_cancel₀ ha0; linear_combination eqA'' - eqA
  have pB : 2 * cx C' u sB.center = cx C' u B := by
    apply mul_left_cancel₀ hb0; linear_combination eqB'' - eqB'
  obtain ⟨x, y, h1, h2, h3⟩ := core (a := cx C' u A) (b := cx C' u B) (c := cx C' u C) (d := cy C' u 1 C)
    (m := 2 * cy C' u 1 sA.center) (n := 2 * cy C' u 1 sB.center) (α := -2 * cx C' u sC.center)
    (β := -2 * cy C' u 1 sC.center)
    (γ := cx C' u sC.center ^ 2 + cy C' u 1 sC.center ^ 2 - sC.radius ^ 2) hab hd ht0 ht1 hs0 hs1
    (by rw [← pA] at eqA' ⊢; linear_combination eqA' - eqA'') (by rw [← pB] at eqB ⊢; linear_combination eqB - eqB'')
    (by linear_combination eqC'') (by linear_combination eqC') (by linear_combination eqC)
  have hM : ∃ M : ℂ, cx C' u M = x ∧ cy C' u 1 M = y := by
    refine ⟨⟨C'.re + x * u.re - y * u.im, C'.im + x * u.im + y * u.re⟩, ?_, ?_⟩
    · simp only [cx]; linear_combination x * hu
    · simp only [cy]; linear_combination y * hu
  obtain ⟨M, M1, M2⟩ := hM
  have back : ∀ {S : Sphere ℂ}, 0 ≤ S.radius → (x - cx C' u S.center) ^ 2 + (y - cy C' u 1 S.center) ^ 2 = S.radius ^ 2 →
      M ∈ S := by
    intro S h0 h
    rw [mem_sphere]
    refine (sq_eq_sq₀ dist_nonneg h0).1 ?_
    rw [hds, M1, M2, h]
  refine ⟨M, back (Sphere.radius_nonneg_of_mem a1) ?_, back (Sphere.radius_nonneg_of_mem b1) ?_,
    back (Sphere.radius_nonneg_of_mem c1) ?_⟩
  · rw [← pA] at h1; linear_combination h1 + eqA''
  · rw [← pB] at h2; linear_combination h2 + eqB''
  · linear_combination h3

end Thousand.Miquel
