import Undergrad.GeometryQuadrics

/-! # Foci, directrices and eccentricity of the proper conics (entries 40 and 41)

The reduction of a general equation of degree two to an ellipse, a hyperbola, a parabola or a degenerate
conic is `Undergrad.Quadrics.classification_conics`. -/

open Module Metric
open scoped InnerProductSpace

namespace Undergrad.Conics

open Quadrics

variable {V P : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] [MetricSpace P]
  [NormedAddTorsor V P] (O : P) (b : OrthonormalBasis (Fin 2) ℝ V)

/-- The point of coordinates `(x, y)` in the frame `(O, b)`. -/
noncomputable def pt (x y : ℝ) : P := b.repr.symm (WithLp.toLp 2 ![x, y]) +ᵥ O

/-- The line of equation `x = h` in the frame `(O, b)`. -/
def vline (h : ℝ) : Set P := {q | coord O b q 0 = h}

@[simp] theorem coord_pt_zero (x y : ℝ) : coord O b (pt O b x y) 0 = x := by simp [coord, pt]
@[simp] theorem coord_pt_one (x y : ℝ) : coord O b (pt O b x y) 1 = y := by simp [coord, pt]

theorem dist_sq (p q : P) : dist p q ^ 2 =
    (coord O b p 0 - coord O b q 0) ^ 2 + (coord O b p 1 - coord O b q 1) ^ 2 := by
  rw [dist_eq_norm_vsub V, ← b.repr.norm_map, EuclideanSpace.norm_sq_eq, Fin.sum_univ_two,
    ← vsub_sub_vsub_cancel_right p q O, map_sub]
  simp [coord]

/-- The distance to the line `x = h` is `|x - h|`. -/
theorem infDist_vline (p : P) (h : ℝ) : infDist p (vline O b h) = |coord O b p 0 - h| := by
  have hmem : pt O b h (coord O b p 1) ∈ vline O b h := coord_pt_zero O b _ _
  refine le_antisymm ?_ ((le_infDist ⟨_, hmem⟩).2 fun q hq => ?_)
  · refine (infDist_le_dist_of_mem hmem).trans_eq ?_
    rw [← abs_of_nonneg (dist_nonneg (x := p)), ← sq_eq_sq_iff_abs_eq_abs, dist_sq O b]; simp
  · rw [← abs_of_nonneg (dist_nonneg (x := p)), ← sq_le_sq, dist_sq O b, show coord O b q 0 = h from hq]
    nlinarith [sq_nonneg (coord O b p 1 - coord O b q 1)]

/-- **Entry 40, foci of the ellipse.** Let `0 < b' ≤ a` and `c = √(a² - b'²)`. A point `M` is on the ellipse
`x²/a² + y²/b'² = 1` iff `MF + MF' = 2a`, where `F = (c, 0)` and `F' = (-c, 0)`. -/
theorem ellipse_foci {a b' : ℝ} (hb : 0 < b') (hab : b' ≤ a) (M : P) :
    coord O b M 0 ^ 2 / a ^ 2 + coord O b M 1 ^ 2 / b' ^ 2 = 1 ↔
      dist M (pt O b √(a ^ 2 - b' ^ 2) 0) + dist M (pt O b (-√(a ^ 2 - b' ^ 2)) 0) = 2 * a := by
  have ha : 0 < a := hb.trans_le hab
  have hc2 : √(a ^ 2 - b' ^ 2) ^ 2 = a ^ 2 - b' ^ 2 := Real.sq_sqrt (by nlinarith)
  have hc0 := Real.sqrt_nonneg (a ^ 2 - b' ^ 2)
  have h1 := dist_sq O b M (pt O b √(a ^ 2 - b' ^ 2) 0)
  have h2 := dist_sq O b M (pt O b (-√(a ^ 2 - b' ^ 2)) 0)
  have r0 := dist_nonneg (x := M) (y := pt O b √(a ^ 2 - b' ^ 2) 0)
  have r0' := dist_nonneg (x := M) (y := pt O b (-√(a ^ 2 - b' ^ 2)) 0)
  simp only [coord_pt_zero, coord_pt_one] at h1 h2
  generalize dist M (pt O b √(a ^ 2 - b' ^ 2) 0) = r at *
  generalize dist M (pt O b (-√(a ^ 2 - b' ^ 2)) 0) = r' at *
  generalize √(a ^ 2 - b' ^ 2) = c at *
  generalize coord O b M 0 = x at *
  generalize coord O b M 1 = y at *
  have hE : x ^ 2 / a ^ 2 + y ^ 2 / b' ^ 2 = 1 ↔ x ^ 2 * b' ^ 2 + y ^ 2 * a ^ 2 = a ^ 2 * b' ^ 2 := by
    rw [div_add_div _ _ (by positivity) (by positivity), div_eq_one_iff_eq (by positivity)]
    constructor <;> intro h <;> linear_combination h
  rw [hE]
  constructor
  · intro h
    have hx : x ^ 2 ≤ a ^ 2 := by
      have : 0 < b' ^ 2 := by positivity
      nlinarith [mul_nonneg (sq_nonneg y) (sq_nonneg a)]
    have hx' := abs_le_of_sq_le_sq' hx ha.le
    have hca : c ≤ a := by nlinarith
    have hcx : |c * x| ≤ a * a := by
      rw [abs_mul, abs_of_nonneg hc0]
      exact mul_le_mul hca (abs_le.2 hx') (abs_nonneg _) ha.le
    have hcx' := abs_le.1 hcx
    have e1 : a * r = a * a - c * x := by
      rw [← abs_of_nonneg (mul_nonneg ha.le r0), ← abs_of_nonneg (show 0 ≤ a * a - c * x by linarith),
        ← sq_eq_sq_iff_abs_eq_abs]
      linear_combination a ^ 2 * h1 + h + (a ^ 2 - x ^ 2) * hc2
    have e2 : a * r' = a * a + c * x := by
      rw [← abs_of_nonneg (mul_nonneg ha.le r0'), ← abs_of_nonneg (show 0 ≤ a * a + c * x by linarith),
        ← sq_eq_sq_iff_abs_eq_abs]
      linear_combination a ^ 2 * h2 + h + (a ^ 2 - x ^ 2) * hc2
    exact mul_left_cancel₀ ha.ne' (by linear_combination e1 + e2)
  · intro h
    have e1 : a * r = a * a - c * x := by
      have hr' : r' = 2 * a - r := by linarith
      rw [hr'] at h2
      linear_combination (h1 - h2) / 4
    have e2 : (a * a - c * x) ^ 2 = a ^ 2 * ((x - c) ^ 2 + (y - 0) ^ 2) := by
      rw [← e1, mul_pow, h1]
    linear_combination -e2 - (a ^ 2 - x ^ 2) * hc2

/-- **Entry 40, foci of the hyperbola.** Let `a, b' > 0` and `c = √(a² + b'²)`. A point `M` is on the
hyperbola `x²/a² - y²/b'² = 1` iff `|MF - MF'| = 2a`, where `F = (c, 0)` and `F' = (-c, 0)`. -/
theorem hyperbola_foci {a b' : ℝ} (ha : 0 < a) (hb : 0 < b') (M : P) :
    coord O b M 0 ^ 2 / a ^ 2 - coord O b M 1 ^ 2 / b' ^ 2 = 1 ↔
      |dist M (pt O b √(a ^ 2 + b' ^ 2) 0) - dist M (pt O b (-√(a ^ 2 + b' ^ 2)) 0)| = 2 * a := by
  have hc2 : √(a ^ 2 + b' ^ 2) ^ 2 = a ^ 2 + b' ^ 2 := Real.sq_sqrt (by positivity)
  have hc0 := Real.sqrt_nonneg (a ^ 2 + b' ^ 2)
  have h1 := dist_sq O b M (pt O b √(a ^ 2 + b' ^ 2) 0)
  have h2 := dist_sq O b M (pt O b (-√(a ^ 2 + b' ^ 2)) 0)
  have r0 := dist_nonneg (x := M) (y := pt O b √(a ^ 2 + b' ^ 2) 0)
  have r0' := dist_nonneg (x := M) (y := pt O b (-√(a ^ 2 + b' ^ 2)) 0)
  simp only [coord_pt_zero, coord_pt_one] at h1 h2
  generalize dist M (pt O b √(a ^ 2 + b' ^ 2) 0) = r at *
  generalize dist M (pt O b (-√(a ^ 2 + b' ^ 2)) 0) = r' at *
  generalize √(a ^ 2 + b' ^ 2) = c at *
  generalize coord O b M 0 = x at *
  generalize coord O b M 1 = y at *
  have hE : x ^ 2 / a ^ 2 - y ^ 2 / b' ^ 2 = 1 ↔ x ^ 2 * b' ^ 2 - y ^ 2 * a ^ 2 = a ^ 2 * b' ^ 2 := by
    rw [div_sub_div _ _ (by positivity) (by positivity), div_eq_one_iff_eq (by positivity)]
    constructor <;> intro h <;> linear_combination h
  rw [hE]
  constructor
  · intro h
    have hx : a ^ 2 ≤ x ^ 2 := by
      have : 0 < b' ^ 2 := by positivity
      nlinarith [mul_nonneg (sq_nonneg y) (sq_nonneg a)]
    have hca : a ≤ c := by nlinarith
    have hx' : a ≤ |x| := by rw [← abs_of_pos ha]; exact sq_le_sq.1 hx
    have hcx : a * a ≤ c * |x| := mul_le_mul hca hx' ha.le hc0
    have s1 : (a * r) ^ 2 = (c * x - a * a) ^ 2 := by
      linear_combination a ^ 2 * h1 - h + (a ^ 2 - x ^ 2) * hc2
    have s2 : (a * r') ^ 2 = (c * x + a * a) ^ 2 := by
      linear_combination a ^ 2 * h2 - h + (a ^ 2 - x ^ 2) * hc2
    have t1 := (sq_eq_sq_iff_abs_eq_abs _ _).1 s1
    have t2 := (sq_eq_sq_iff_abs_eq_abs _ _).1 s2
    rw [abs_of_nonneg (mul_nonneg ha.le r0)] at t1
    rw [abs_of_nonneg (mul_nonneg ha.le r0')] at t2
    have haa := mul_pos ha ha
    rcases le_total 0 x with h0 | h0
    · rw [abs_of_nonneg h0] at hcx
      rw [abs_of_nonneg (by linarith)] at t1 t2
      have : r - r' = -(2 * a) := mul_left_cancel₀ ha.ne' (by linear_combination t1 - t2)
      rw [this, abs_neg, abs_of_pos (by linarith)]
    · rw [abs_of_nonpos h0] at hcx
      rw [abs_of_nonpos (by linarith)] at t1 t2
      have : r - r' = 2 * a := mul_left_cancel₀ ha.ne' (by linear_combination t1 - t2)
      rw [this, abs_of_pos (by linarith)]
  · intro h
    have key : (a * r) ^ 2 = (c * x - a * a) ^ 2 := by
      rcases (abs_eq (by linarith)).1 h with h | h
      · have hr' : r' = r - 2 * a := by linarith
        rw [hr'] at h2
        have : a * r = a * a - c * x := by linear_combination (h1 - h2) / 4
        rw [this]; ring
      · have hr' : r' = r + 2 * a := by linarith
        rw [hr'] at h2
        have : a * r = c * x - a * a := by linear_combination (h2 - h1) / 4
        rw [this]
    linear_combination a ^ 2 * h1 - key + (a ^ 2 - x ^ 2) * hc2

/-- **Entry 40, focus of the parabola.** Let `p > 0`. A point `M` is on the parabola `y² = 2px` iff it is
at the same distance from the focus `F = (p/2, 0)` and from the directrix `x = -p/2`. -/
theorem parabola_focus {p : ℝ} (hp : 0 < p) (M : P) :
    coord O b M 1 ^ 2 = 2 * p * coord O b M 0 ↔
      dist M (pt O b (p / 2) 0) = infDist M (vline O b (-(p / 2))) := by
  rw [infDist_vline, ← abs_of_nonneg (dist_nonneg (x := M)), ← sq_eq_sq_iff_abs_eq_abs, dist_sq O b]
  simp only [coord_pt_zero, coord_pt_one]
  have := hp
  constructor <;> intro h <;> linear_combination h

/-- **Entry 41, eccentricity of the ellipse.** Let `0 < b' < a`, `c = √(a² - b'²)` and `e = c / a`. Then
`0 < e < 1`, and a point `M` is on the ellipse `x²/a² + y²/b'² = 1` iff `MF = e d(M, D)` where `F = (c, 0)`
and `D` is the line `x = a²/c`. -/
theorem ellipse_eccentricity {a b' : ℝ} (hb : 0 < b') (hab : b' < a) :
    0 < √(a ^ 2 - b' ^ 2) / a ∧ √(a ^ 2 - b' ^ 2) / a < 1 ∧ ∀ M : P,
      (coord O b M 0 ^ 2 / a ^ 2 + coord O b M 1 ^ 2 / b' ^ 2 = 1 ↔
        dist M (pt O b √(a ^ 2 - b' ^ 2) 0) = √(a ^ 2 - b' ^ 2) / a *
          infDist M (vline O b (a ^ 2 / √(a ^ 2 - b' ^ 2)))) := by
  have ha : 0 < a := hb.trans hab
  have hpos : 0 < a ^ 2 - b' ^ 2 := by nlinarith
  have hc2 : √(a ^ 2 - b' ^ 2) ^ 2 = a ^ 2 - b' ^ 2 := Real.sq_sqrt hpos.le
  have hc0 := Real.sqrt_pos.2 hpos
  refine ⟨by positivity, by rw [div_lt_one ha]; nlinarith, fun M => ?_⟩
  have he : 0 ≤ √(a ^ 2 - b' ^ 2) / a := by positivity
  rw [infDist_vline, ← abs_of_nonneg (dist_nonneg (x := M)), ← abs_of_nonneg he, ← abs_mul,
    ← sq_eq_sq_iff_abs_eq_abs, dist_sq O b]
  simp only [coord_pt_zero, coord_pt_one]
  generalize √(a ^ 2 - b' ^ 2) = c at *
  generalize coord O b M 0 = x
  generalize coord O b M 1 = y
  rw [show c / a * (x - a ^ 2 / c) = (c * x - a ^ 2) / a by field_simp, div_pow,
    eq_div_iff (by positivity), div_add_div _ _ (by positivity) (by positivity),
    div_eq_one_iff_eq (by positivity)]
  constructor <;> intro h
  · linear_combination h + (a ^ 2 - x ^ 2) * hc2
  · linear_combination h - (a ^ 2 - x ^ 2) * hc2

/-- **Entry 41, eccentricity of the hyperbola.** Let `a, b' > 0`, `c = √(a² + b'²)` and `e = c / a`. Then
`e > 1`, and a point `M` is on the hyperbola `x²/a² - y²/b'² = 1` iff `MF = e d(M, D)` where `F = (c, 0)`
and `D` is the line `x = a²/c`. -/
theorem hyperbola_eccentricity {a b' : ℝ} (ha : 0 < a) (hb : 0 < b') :
    1 < √(a ^ 2 + b' ^ 2) / a ∧ ∀ M : P,
      (coord O b M 0 ^ 2 / a ^ 2 - coord O b M 1 ^ 2 / b' ^ 2 = 1 ↔
        dist M (pt O b √(a ^ 2 + b' ^ 2) 0) = √(a ^ 2 + b' ^ 2) / a *
          infDist M (vline O b (a ^ 2 / √(a ^ 2 + b' ^ 2)))) := by
  have hpos : 0 < a ^ 2 + b' ^ 2 := by positivity
  have hc2 : √(a ^ 2 + b' ^ 2) ^ 2 = a ^ 2 + b' ^ 2 := Real.sq_sqrt hpos.le
  have hc0 := Real.sqrt_pos.2 hpos
  refine ⟨by rw [one_lt_div ha]; nlinarith [sq_pos_of_pos hb], fun M => ?_⟩
  have he : 0 ≤ √(a ^ 2 + b' ^ 2) / a := by positivity
  rw [infDist_vline, ← abs_of_nonneg (dist_nonneg (x := M)), ← abs_of_nonneg he, ← abs_mul,
    ← sq_eq_sq_iff_abs_eq_abs, dist_sq O b]
  simp only [coord_pt_zero, coord_pt_one]
  generalize √(a ^ 2 + b' ^ 2) = c at *
  generalize coord O b M 0 = x
  generalize coord O b M 1 = y
  rw [show c / a * (x - a ^ 2 / c) = (c * x - a ^ 2) / a by field_simp, div_pow,
    eq_div_iff (by positivity), div_sub_div _ _ (by positivity) (by positivity),
    div_eq_one_iff_eq (by positivity)]
  constructor <;> intro h
  · linear_combination -h + (a ^ 2 - x ^ 2) * hc2
  · linear_combination -h + (a ^ 2 - x ^ 2) * hc2

omit O b in
/-- A point `F` outside a line `D` of a plane: there is an orthonormal frame in which `D` is the line
`x = 0` and `F = (k, 0)` with `k > 0`. -/
theorem exists_frame (hV : finrank ℝ V = 2) {D : AffineSubspace ℝ P} (hD : finrank ℝ D.direction = 1)
    (hne : (D : Set P).Nonempty) {F : P} (hF : F ∉ D) :
    ∃ (O : P) (b : OrthonormalBasis (Fin 2) ℝ V) (k : ℝ), 0 < k ∧ (D : Set P) = vline O b 0 ∧
      F = pt O b k 0 := by
  have hfd : FiniteDimensional ℝ V := .of_finrank_pos (by omega)
  have : Nonempty D := hne.to_subtype
  let O : P := EuclideanGeometry.orthogonalProjection D F
  have hO : O ∈ D := EuclideanGeometry.orthogonalProjection_mem F
  have hperp : F -ᵥ O ∈ D.directionᗮ := EuclideanGeometry.vsub_orthogonalProjection_mem_direction_orthogonal D F
  set w := F -ᵥ O
  have hw : w ≠ 0 := fun h => hF (by rw [vsub_eq_zero_iff_eq.1 h]; exact hO)
  have hn : 0 < ‖w‖ := norm_pos_iff.2 hw
  let f : Fin 2 → V := fun _ => ‖w‖⁻¹ • w
  have hf : Orthonormal ℝ (({0} : Set (Fin 2)).restrict f) := by
    constructor
    · intro i
      change ‖‖w‖⁻¹ • w‖ = 1
      simp [norm_smul, hn.ne']
    · intro i j hij
      exact absurd (Subsingleton.elim i j) hij
  obtain ⟨b, hb⟩ := hf.exists_orthonormalBasis_extension_of_card_eq (by simp [hV])
  have hb0 : b 0 = ‖w‖⁻¹ • w := hb 0 rfl
  have hwb : w = ‖w‖ • b 0 := by rw [hb0, smul_smul, mul_inv_cancel₀ hn.ne', one_smul]
  have hdir : D.direction = (ℝ ∙ w)ᗮ := by
    refine Submodule.eq_of_le_of_finrank_eq (fun x hx => ?_) ?_
    · rw [Submodule.mem_orthogonal_singleton_iff_inner_left]
      exact hperp x hx
    · have := (ℝ ∙ w).finrank_add_finrank_orthogonal
      rw [finrank_span_singleton hw] at this
      omega
  refine ⟨O, b, ‖w‖, hn, ?_, ?_⟩
  · ext q
    change q ∈ D ↔ coord O b q 0 = 0
    rw [← AffineSubspace.vsub_right_mem_direction_iff_mem hO, hdir,
      Submodule.mem_orthogonal_singleton_iff_inner_right, coord, b.repr_apply_apply, hb0,
      inner_smul_left]
    simp [hw]
  · have h1 : b.repr w = WithLp.toLp 2 ![‖w‖, 0] := by
      conv_lhs => rw [hwb, map_smul, b.repr_self]
      ext i; fin_cases i <;> simp
    rw [pt, ← h1, LinearIsometryEquiv.symm_apply_apply, vsub_vadd]

/-- **Entry 41, conics by focus, directrix and eccentricity.** Let `D` be a line of a Euclidean plane, `F` a
point outside `D` and `e > 0`. The set of points `M` with `MF = e d(M, D)` is, in a suitable orthonormal
frame,
* if `e < 1`, an ellipse `x²/a² + y²/b'² = 1` with `b' < a`, with focus `F = (-c, 0)`, `c = √(a² - b'²) = e a`;
* if `e = 1`, a parabola `y² = 2px` with focus `F = (p/2, 0)`;
* if `e > 1`, a hyperbola `x²/a² - y²/b'² = 1`, with focus `F = (c, 0)`, `c = √(a² + b'²) = e a`. -/
theorem focus_directrix (hV : finrank ℝ V = 2) {D : AffineSubspace ℝ P} (hD : finrank ℝ D.direction = 1)
    (hne : (D : Set P).Nonempty) {F : P} (hF : F ∉ D) {e : ℝ} (he : 0 < e) :
    ∃ (O : P) (b : OrthonormalBasis (Fin 2) ℝ V),
      (e < 1 → ∃ a b', 0 < b' ∧ b' < a ∧ √(a ^ 2 - b' ^ 2) = e * a ∧ F = pt O b (-(e * a)) 0 ∧
        ∀ M, dist M F = e * infDist M D ↔
          coord O b M 0 ^ 2 / a ^ 2 + coord O b M 1 ^ 2 / b' ^ 2 = 1) ∧
      (e = 1 → ∃ p, 0 < p ∧ F = pt O b (p / 2) 0 ∧
        ∀ M, dist M F = e * infDist M D ↔ coord O b M 1 ^ 2 = 2 * p * coord O b M 0) ∧
      (1 < e → ∃ a b', 0 < a ∧ 0 < b' ∧ √(a ^ 2 + b' ^ 2) = e * a ∧ F = pt O b (e * a) 0 ∧
        ∀ M, dist M F = e * infDist M D ↔
          coord O b M 0 ^ 2 / a ^ 2 - coord O b M 1 ^ 2 / b' ^ 2 = 1) := by
  obtain ⟨O₀, b, k, hk, hDl, rfl⟩ := exists_frame hV hD hne hF
  have key : ∀ M, dist M (pt O₀ b k 0) = e * infDist M D ↔
      (coord O₀ b M 0 - k) ^ 2 + coord O₀ b M 1 ^ 2 = e ^ 2 * coord O₀ b M 0 ^ 2 := by
    intro M
    rw [hDl, infDist_vline, ← abs_of_nonneg (dist_nonneg (x := M)), ← abs_of_pos he, ← abs_mul,
      ← sq_eq_sq_iff_abs_eq_abs, dist_sq O₀ b, abs_of_pos he]
    simp [mul_pow]
  -- change of origin along the first axis
  have hsh : ∀ (h : ℝ) (M : P), coord (pt O₀ b h 0) b M 0 = coord O₀ b M 0 - h ∧
      coord (pt O₀ b h 0) b M 1 = coord O₀ b M 1 := by
    intro h M
    have e1 : M -ᵥ pt O₀ b h 0 = (M -ᵥ O₀) - (pt O₀ b h 0 -ᵥ O₀) :=
      (vsub_sub_vsub_cancel_right _ _ _).symm
    have e2 : b.repr (pt O₀ b h 0 -ᵥ O₀) = WithLp.toLp 2 ![h, 0] := by simp [pt]
    constructor <;> simp only [coord, e1, map_sub, e2] <;> simp
  have hpt : ∀ h x : ℝ, pt (pt O₀ b h 0) b x 0 = pt O₀ b (h + x) 0 := by
    intro h x
    simp only [pt]
    rw [vadd_vadd, ← map_add]
    congr 2
    ext i; fin_cases i <;> simp [add_comm]
  rcases lt_trichotomy e 1 with h1 | h1 | h1
  · have hd : 0 < 1 - e ^ 2 := by nlinarith
    have hs := Real.sq_sqrt hd.le
    have hs0 := Real.sqrt_pos.2 hd
    refine ⟨pt O₀ b (k / (1 - e ^ 2)) 0, b, fun _ => ⟨k * e / (1 - e ^ 2), k * e / √(1 - e ^ 2), ?_⟩,
      fun h => absurd h h1.ne, fun h => absurd h h1.le.not_gt⟩
    have ea : (k * e / √(1 - e ^ 2)) ^ 2 = (k * e) ^ 2 / (1 - e ^ 2) := by rw [div_pow, hs]
    refine ⟨by positivity, ?_, ?_, ?_, fun M => ?_⟩
    · refine lt_of_pow_lt_pow_left₀ 2 (by positivity) ?_
      rw [ea, div_pow]
      refine div_lt_div_of_pos_left (by positivity) (by positivity) ?_
      nlinarith [sq_pos_of_pos he]
    · rw [ea, show (k * e / (1 - e ^ 2)) ^ 2 - (k * e) ^ 2 / (1 - e ^ 2) =
        (e * (k * e / (1 - e ^ 2))) ^ 2 by field_simp; ring]
      exact Real.sqrt_sq (by positivity)
    · rw [hpt]; congr 1; field_simp; ring
    · rw [key, (hsh _ M).1, (hsh _ M).2, ea]
      generalize coord O₀ b M 0 = x
      generalize coord O₀ b M 1 = y
      have hke : k * e ≠ 0 := by positivity
      have hd' := hd.ne'
      rw [show (x - k / (1 - e ^ 2)) ^ 2 / (k * e / (1 - e ^ 2)) ^ 2 + y ^ 2 / ((k * e) ^ 2 / (1 - e ^ 2)) =
        ((x * (1 - e ^ 2) - k) ^ 2 + y ^ 2 * (1 - e ^ 2)) / (k * e) ^ 2 by field_simp,
        div_eq_one_iff_eq (by positivity)]
      constructor <;> intro h
      · linear_combination (1 - e ^ 2) * h
      · exact mul_left_cancel₀ hd' (by linear_combination h)
  · subst h1
    refine ⟨pt O₀ b (k / 2) 0, b, fun h => absurd h (lt_irrefl _), fun _ => ⟨k, hk, ?_, fun M => ?_⟩,
      fun h => absurd h (lt_irrefl _)⟩
    · rw [hpt, add_halves]
    · rw [key, (hsh _ M).1, (hsh _ M).2]
      constructor <;> intro h <;> linear_combination h
  · have hd : 0 < e ^ 2 - 1 := by nlinarith
    have hs := Real.sq_sqrt hd.le
    have hs0 := Real.sqrt_pos.2 hd
    refine ⟨pt O₀ b (-(k / (e ^ 2 - 1))) 0, b, fun h => absurd h h1.le.not_gt, fun h => absurd h h1.ne',
      fun _ => ⟨k * e / (e ^ 2 - 1), k * e / √(e ^ 2 - 1), ?_⟩⟩
    have ea : (k * e / √(e ^ 2 - 1)) ^ 2 = (k * e) ^ 2 / (e ^ 2 - 1) := by rw [div_pow, hs]
    refine ⟨by positivity, by positivity, ?_, ?_, fun M => ?_⟩
    · rw [ea, show (k * e / (e ^ 2 - 1)) ^ 2 + (k * e) ^ 2 / (e ^ 2 - 1) =
        (e * (k * e / (e ^ 2 - 1))) ^ 2 by field_simp; ring]
      exact Real.sqrt_sq (by positivity)
    · rw [hpt]; congr 1; field_simp; ring
    · rw [key, (hsh _ M).1, (hsh _ M).2, ea]
      generalize coord O₀ b M 0 = x
      generalize coord O₀ b M 1 = y
      have hke : k * e ≠ 0 := by positivity
      have hd' := hd.ne'
      rw [show (x - -(k / (e ^ 2 - 1))) ^ 2 / (k * e / (e ^ 2 - 1)) ^ 2 -
          y ^ 2 / ((k * e) ^ 2 / (e ^ 2 - 1)) =
        ((x * (e ^ 2 - 1) + k) ^ 2 - y ^ 2 * (e ^ 2 - 1)) / (k * e) ^ 2 by field_simp; ring,
        div_eq_one_iff_eq (by positivity)]
      constructor <;> intro h
      · linear_combination (-(e ^ 2 - 1)) * h
      · exact mul_left_cancel₀ hd' (by linear_combination -h)

end Undergrad.Conics
