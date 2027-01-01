import Mathlib.Geometry.Euclidean.Sphere.Basic
import Mathlib.Analysis.Convex.StrictConvexBetween
import Mathlib.Tactic

/-! # Chords of a circle: the butterfly theorem and Brahmagupta's theorem -/

namespace Thousand.Chords

open EuclideanGeometry

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P] [NormedAddTorsor V P]

local notation "⟪" x ", " y "⟫" => inner ℝ x y

theorem norm_sub_sq (x o : V) : ‖x - o‖ ^ 2 = ⟪x, x⟫ - 2 * ⟪x, o⟫ + ‖o‖ ^ 2 := by
  rw [norm_sub_sq_real, real_inner_self_eq_norm_sq]

/-- Power of a point, in vectors from the point: if `M` is not on the sphere, a chord `A B` through `M` has
`B - M = β (A - M)` with `β |A - M|² = |M - O|² - R²`. -/
theorem chord {s : Sphere P} {A B M : P} (hA : A ∈ s) (hB : B ∈ s) (hAB : A ≠ B) (hM : M ∈ line[ℝ, A, B])
    (hMs : M ∉ s) : ∃ β : ℝ, B -ᵥ M = β • (A -ᵥ M) ∧ β * ⟪A -ᵥ M, A -ᵥ M⟫ = ‖s.center -ᵥ M‖ ^ 2 - s.radius ^ 2 := by
  have hAM : A ≠ M := by rintro rfl; exact hMs hA
  obtain ⟨r, hr⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hM
  have h1 : M -ᵥ A = r • (B -ᵥ A) := by rw [← hr, AffineMap.lineMap_vsub_left]
  have hr0 : r ≠ 0 := by rintro rfl; simp at hr; exact hAM hr
  have h2 : B -ᵥ M = ((r - 1) / r) • (A -ᵥ M) := by
    rw [← vsub_sub_vsub_cancel_right B M A, ← neg_vsub_eq_vsub_rev M A, h1, smul_neg, smul_smul,
      div_mul_cancel₀ _ hr0]
    module
  refine ⟨(r - 1) / r, h2, ?_⟩
  set β := (r - 1) / r
  have eA : ‖(A -ᵥ M) - (s.center -ᵥ M)‖ ^ 2 = s.radius ^ 2 := by
    rw [vsub_sub_vsub_cancel_right, ← dist_eq_norm_vsub, mem_sphere.1 hA]
  have eB : ‖(B -ᵥ M) - (s.center -ᵥ M)‖ ^ 2 = s.radius ^ 2 := by
    rw [vsub_sub_vsub_cancel_right, ← dist_eq_norm_vsub, mem_sphere.1 hB]
  rw [norm_sub_sq] at eA eB
  rw [h2, inner_smul_left, inner_smul_left, inner_smul_right] at eB
  simp only [RCLike.conj_to_real] at eB
  have hβ : β ≠ 1 := by
    intro h; rw [h, one_smul] at h2
    exact hAB (vsub_left_cancel h2).symm
  have : (β - 1) * (β * ⟪A -ᵥ M, A -ᵥ M⟫ - (‖s.center -ᵥ M‖ ^ 2 - s.radius ^ 2)) = 0 := by
    linear_combination eB - β * eA
  linarith [(mul_eq_zero.1 this).resolve_left (sub_ne_zero.2 hβ)]

theorem midpoint_of_add {X Y M : P} (h : (X -ᵥ M) + (Y -ᵥ M) = 0) : midpoint ℝ X Y = M := by
  rw [midpoint_eq_iff, AffineEquiv.pointReflection_apply, ← neg_vsub_eq_vsub_rev, neg_eq_of_add_eq_zero_right h,
    vsub_vadd]

/-- Q377047, **Butterfly theorem**: let `M` be the midpoint of a chord `P Q` of a circle, and let `A B` and `C D` be two
other chords through `M` (on different lines). If `A D` meets `P Q` in `X` and `B C` meets `P Q` in `Y`, then `M` is
the midpoint of `X Y`. (The circle may be a sphere in any real inner product space.) -/
theorem butterfly {s : Sphere P} {p q A B C D M X Y : P} (hp : p ∈ s) (hq : q ∈ s) (hpq : p ≠ q)
    (hM : M = midpoint ℝ p q) (hA : A ∈ s) (hB : B ∈ s) (hC : C ∈ s) (hD : D ∈ s) (hAB : A ≠ B) (hCD : C ≠ D)
    (hMAB : M ∈ line[ℝ, A, B]) (hMCD : M ∈ line[ℝ, C, D]) (hne : line[ℝ, A, B] ≠ line[ℝ, C, D])
    (hX : X ∈ line[ℝ, A, D]) (hX' : X ∈ line[ℝ, p, q]) (hY : Y ∈ line[ℝ, B, C]) (hY' : Y ∈ line[ℝ, p, q]) :
    M = midpoint ℝ X Y := by
  -- the centre is equidistant from `p` and `q`
  have hqM : q -ᵥ M = -(p -ᵥ M) := by rw [hM]; simp [← smul_neg]
  have ep : ‖(p -ᵥ M) - (s.center -ᵥ M)‖ ^ 2 = s.radius ^ 2 := by
    rw [vsub_sub_vsub_cancel_right, ← dist_eq_norm_vsub, mem_sphere.1 hp]
  have eq : ‖(q -ᵥ M) - (s.center -ᵥ M)‖ ^ 2 = s.radius ^ 2 := by
    rw [vsub_sub_vsub_cancel_right, ← dist_eq_norm_vsub, mem_sphere.1 hq]
  rw [norm_sub_sq] at ep eq
  rw [hqM, inner_neg_left, inner_neg_right, inner_neg_left] at eq
  have hpO : ⟪p -ᵥ M, s.center -ᵥ M⟫ = 0 := by linarith
  have hp0 : 0 < ⟪p -ᵥ M, p -ᵥ M⟫ := by
    rw [real_inner_self_pos]
    intro h; rw [h, neg_zero] at hqM
    exact hpq ((vsub_eq_zero_iff_eq.1 h).trans (vsub_eq_zero_iff_eq.1 hqM).symm)
  have hk : ‖s.center -ᵥ M‖ ^ 2 - s.radius ^ 2 < 0 := by linarith
  have hMs : M ∉ s := by
    intro h; rw [mem_sphere', dist_eq_norm_vsub] at h; rw [h] at hk; simp at hk
  obtain ⟨β, hβ, hβ'⟩ := chord hA hB hAB hMAB hMs
  obtain ⟨γ, hγ, hγ'⟩ := chord hD hC hCD.symm (by rwa [Set.pair_comm]) hMs
  have hAM : A ≠ M := by rintro rfl; exact hMs hA
  have hDM : D ≠ M := by rintro rfl; exact hMs hD
  have eA : ‖(A -ᵥ M) - (s.center -ᵥ M)‖ ^ 2 = s.radius ^ 2 := by
    rw [vsub_sub_vsub_cancel_right, ← dist_eq_norm_vsub, mem_sphere.1 hA]
  have eD : ‖(D -ᵥ M) - (s.center -ᵥ M)‖ ^ 2 = s.radius ^ 2 := by
    rw [vsub_sub_vsub_cancel_right, ← dist_eq_norm_vsub, mem_sphere.1 hD]
  rw [norm_sub_sq] at eA eD
  have line : ∀ {x a b : P}, x ∈ line[ℝ, a, b] → ∃ r : ℝ, x -ᵥ M = (1 - r) • (a -ᵥ M) + r • (b -ᵥ M) := by
    intro x a b h
    obtain ⟨r, rfl⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 h
    refine ⟨r, ?_⟩
    rw [AffineMap.lineMap_apply, vadd_vsub_assoc, ← vsub_sub_vsub_cancel_right b a M]; module
  -- `A - M` and `D - M` are linearly independent
  have indep : ∀ x y : ℝ, x • (A -ᵥ M) + y • (D -ᵥ M) = 0 → x = 0 ∧ y = 0 := by
    intro x y h
    have hy : y = 0 := by
      by_contra hy
      apply hne
      have h1 : D -ᵥ M = (-x / y) • (A -ᵥ M) := by
        have : D -ᵥ M = y⁻¹ • (y • (D -ᵥ M)) := by rw [smul_smul, inv_mul_cancel₀ hy, one_smul]
        rw [this, eq_neg_of_add_eq_zero_right h, smul_neg, smul_smul, ← neg_smul]; congr 1; field_simp
      have h2 : D ∈ line[ℝ, M, A] := by
        rw [← vsub_vadd D M, h1]; exact smul_vsub_vadd_mem_affineSpan_pair _ _ _
      have h3 : line[ℝ, M, A] = line[ℝ, A, B] :=
        affineSpan_pair_eq_of_mem_of_mem_of_ne hMAB (left_mem_affineSpan_pair _ _ _) hAM.symm
      have h4 : line[ℝ, M, D] = line[ℝ, M, A] :=
        affineSpan_pair_eq_of_mem_of_mem_of_ne (left_mem_affineSpan_pair _ _ _) h2 hDM.symm
      have h5 : line[ℝ, M, D] = line[ℝ, C, D] :=
        affineSpan_pair_eq_of_mem_of_mem_of_ne hMCD (right_mem_affineSpan_pair _ _ _) hDM.symm
      rw [← h3, ← h4, h5]
    rw [hy, zero_smul, add_zero, smul_eq_zero] at h
    exact ⟨h.resolve_right (vsub_ne_zero.2 hAM), hy⟩
  obtain ⟨a, ha⟩ := line hX
  obtain ⟨b, hb⟩ := line hY
  obtain ⟨x', hx⟩ := line hX'
  obtain ⟨y', hy⟩ := line hY'
  rw [hqM] at hx hy
  obtain ⟨x, hx⟩ : ∃ x : ℝ, X -ᵥ M = x • (p -ᵥ M) := ⟨1 - x' - x', by rw [hx]; module⟩
  obtain ⟨y, hy⟩ : ∃ y : ℝ, Y -ᵥ M = y • (p -ᵥ M) := ⟨1 - y' - y', by rw [hy]; module⟩
  rw [hβ, hγ] at hb
  have key := indep (x * (1 - b) * β - y * (1 - a)) (x * b * γ - y * a) (by
    have : x • (Y -ᵥ M) - y • (X -ᵥ M) = 0 := by rw [hx, hy]; module
    rw [ha, hb] at this
    rw [← this]; module)
  have i1 : (1 - a) * ⟪A -ᵥ M, s.center -ᵥ M⟫ + a * ⟪D -ᵥ M, s.center -ᵥ M⟫ = 0 := by
    have := congrArg (fun v => ⟪v, s.center -ᵥ M⟫) (ha.symm.trans hx)
    simpa [inner_add_left, inner_smul_left, hpO] using this
  have i2 : (1 - b) * β * ⟪A -ᵥ M, s.center -ᵥ M⟫ + b * γ * ⟪D -ᵥ M, s.center -ᵥ M⟫ = 0 := by
    have := congrArg (fun v => ⟪v, s.center -ᵥ M⟫) (hb.symm.trans hy)
    simpa [inner_add_left, inner_smul_left, hpO, mul_assoc] using this
  set k := ‖s.center -ᵥ M‖ ^ 2 - s.radius ^ 2 with hkdef
  have j1 : 2 * β * ⟪A -ᵥ M, s.center -ᵥ M⟫ = k * (1 + β) := by linear_combination hβ' - β * eA
  have j2 : 2 * γ * ⟪D -ᵥ M, s.center -ᵥ M⟫ = k * (1 + γ) := by linear_combination hγ' - γ * eD
  have l2 : (1 - b) * (1 + β) + b * (1 + γ) = 0 := by
    apply mul_left_cancel₀ hk.ne
    linear_combination 2 * i2 - (1 - b) * j1 - b * j2
  have fin : x + y = 0 := by
    linear_combination x * l2 - key.1 - key.2
  exact (midpoint_of_add (by rw [hx, hy, ← add_smul, fin, zero_smul])).symm

/-- Q1425308, **Brahmagupta theorem**: let `A B C D` be a cyclic quadrilateral whose diagonals `A C` and `B D` are
perpendicular and meet in `M`. The line through `M` perpendicular to the side `B C` meets the opposite side `A D` in its
midpoint: a point `F` of the line `A D` with `F M ⟂ B C` is the midpoint of `A D`. -/
theorem brahmagupta {A B C D M F : P} (hcyc : Cospherical ({A, B, C, D} : Set P)) (hAC : Sbtw ℝ A M C)
    (hBD : Sbtw ℝ B M D) (hperp : ⟪C -ᵥ A, D -ᵥ B⟫ = 0) (hF : F ∈ line[ℝ, A, D]) (hFM : ⟪F -ᵥ M, C -ᵥ B⟫ = 0) :
    F = midpoint ℝ A D := by
  obtain ⟨o, R, hS⟩ := hcyc
  have mA := hS A (by simp)
  have mB := hS B (by simp)
  have mC := hS C (by simp)
  have mD := hS D (by simp)
  have hMR : dist M o < R := by
    have := hAC.dist_lt_max_dist o; rwa [mA, mC, max_self] at this
  have hMs : M ∉ (⟨o, R⟩ : Sphere P) := by intro h; exact hMR.ne h
  have hk : ‖o -ᵥ M‖ ^ 2 - R ^ 2 < 0 := by
    rw [← dist_eq_norm_vsub, dist_comm]
    have := pow_lt_pow_left₀ hMR dist_nonneg two_ne_zero; linarith
  obtain ⟨γ, hγ, hγ'⟩ := chord (s := ⟨o, R⟩) mA mC hAC.left_ne_right hAC.wbtw.mem_affineSpan hMs
  obtain ⟨β, hβ, hβ'⟩ := chord (s := ⟨o, R⟩) mD mB hBD.left_ne_right.symm
    (by rw [Set.pair_comm]; exact hBD.wbtw.mem_affineSpan) hMs
  simp only at hγ' hβ'
  have hβ1 : β ≠ 1 := by
    rintro rfl; rw [one_smul] at hβ; exact hBD.left_ne_right (vsub_left_cancel hβ)
  have hγ1 : γ ≠ 1 := by
    rintro rfl; rw [one_smul] at hγ; exact hAC.left_ne_right (vsub_left_cancel hγ).symm
  have h0 : ⟪A -ᵥ M, D -ᵥ M⟫ = 0 := by
    rw [← vsub_sub_vsub_cancel_right C A M, ← vsub_sub_vsub_cancel_right D B M, hγ, hβ] at hperp
    simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, RCLike.conj_to_real] at hperp
    have : (γ - 1) * (1 - β) * ⟪A -ᵥ M, D -ᵥ M⟫ = 0 := by linear_combination hperp
    exact (mul_eq_zero.1 this).resolve_left (mul_ne_zero (sub_ne_zero.2 hγ1) (sub_ne_zero.2 hβ1.symm))
  obtain ⟨r, hr⟩ := mem_affineSpan_pair_iff_exists_lineMap_eq.1 hF
  have hFv : F -ᵥ M = (1 - r) • (A -ᵥ M) + r • (D -ᵥ M) := by
    rw [← hr, AffineMap.lineMap_apply, vadd_vsub_assoc, ← vsub_sub_vsub_cancel_right D A M]; module
  rw [hFv, ← vsub_sub_vsub_cancel_right C B M, hγ, hβ] at hFM
  simp only [inner_sub_right, inner_add_left, inner_smul_left, inner_smul_right, RCLike.conj_to_real,
    real_inner_comm (A -ᵥ M) (D -ᵥ M), h0] at hFM
  have : (‖o -ᵥ M‖ ^ 2 - R ^ 2) * (1 - 2 * r) = 0 := by
    linear_combination hFM - (1 - r) * hγ' + r * hβ'
  have hr2 : r = 1 / 2 := by linarith [(mul_eq_zero.1 this).resolve_left hk.ne]
  rw [← hr, hr2, midpoint, one_div, invOf_eq_inv]

end Thousand.Chords
