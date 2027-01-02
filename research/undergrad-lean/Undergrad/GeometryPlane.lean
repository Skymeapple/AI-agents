import Mathlib

/-! # Plane geometry with complex numbers, similarities, regular polygons (entries 33, 37, 39)

The Euclidean plane is identified with `ℂ`, oriented by the basis `(1, i)`. -/

open Module EuclideanGeometry Complex
open scoped ComplexConjugate Real

namespace Undergrad.ComplexPlane

attribute [local instance] Complex.finrank_real_complex_fact

/-- The standard orientation of the complex plane. -/
noncomputable instance : Module.Oriented ℝ ℂ (Fin 2) := ⟨Complex.orientation⟩

/-! ## Angles, alignment, concyclicity, equilateral triangles -/

/-- **Entry 39, angles.** The oriented angle `∠(u - v, w - v)` is the argument of
`(w - v) / (u - v)`. -/
theorem oangle_eq_arg (u v w : ℂ) : ∡ u v w = (arg ((w - v) / (u - v)) : Real.Angle) := by
  change Complex.orientation.oangle (u - v) (w - v) = _
  rw [Complex.oangle]
  by_cases hu : u - v = 0
  · simp [hu]
  by_cases hw : w - v = 0
  · simp [hw]
  rw [Complex.arg_mul_coe_angle ((map_ne_zero _).2 hu) hw, Complex.arg_div_coe_angle hw hu,
    Complex.arg_conj_coe_angle]
  abel

/-- **Entry 39, alignment.** Three points `a ≠ b`, `c` are collinear iff `(c - a) / (b - a)` is real. -/
theorem collinear_iff {a b : ℂ} (hab : a ≠ b) (c : ℂ) :
    Collinear ℝ ({a, b, c} : Set ℂ) ↔ ((c - a) / (b - a)).im = 0 := by
  have h0 : b - a ≠ 0 := sub_ne_zero.2 hab.symm
  rw [collinear_iff_of_mem (p₀ := a) (by simp)]
  constructor
  · rintro ⟨v, hv⟩
    obtain ⟨r, hr⟩ := hv b (by simp)
    obtain ⟨s, hs⟩ := hv c (by simp)
    have h1 : b - a = r * v := by rw [hr]; simp
    have h2 : c - a = s * v := by rw [hs]; simp
    rw [h1] at h0 ⊢
    rw [h2, mul_div_mul_right _ _ (right_ne_zero_of_mul h0), ← ofReal_div, ofReal_im]
  · intro h
    refine ⟨b - a, ?_⟩
    have h1 : c = (((c - a) / (b - a)).re : ℝ) • (b - a) + a := by
      have h2 : (((c - a) / (b - a)).re : ℂ) = (c - a) / (b - a) :=
        Complex.ext (by simp) (by simp [h])
      rw [real_smul, h2, div_mul_cancel₀ _ h0]; ring
    rintro p (rfl | rfl | rfl)
    · exact ⟨0, by simp⟩
    · exact ⟨1, by simp⟩
    · exact ⟨_, h1⟩

/-- **Entry 39, orthogonality.** For `a ≠ b` and `a ≠ c`, the angle at `a` is right iff
`(c - a) / (b - a)` is purely imaginary. -/
theorem angle_eq_pi_div_two_iff {a b : ℂ} (hab : a ≠ b) (c : ℂ) :
    ∠ b a c = π / 2 ↔ ((c - a) / (b - a)).re = 0 := by
  have h0 : b - a ≠ 0 := sub_ne_zero.2 hab.symm
  have hn : normSq (b - a) ≠ 0 := by simpa using h0
  rw [EuclideanGeometry.angle, ← InnerProductGeometry.inner_eq_zero_iff_angle_eq_pi_div_two,
    vsub_eq_sub, vsub_eq_sub, Complex.inner, div_eq_mul_inv, Complex.inv_def, ← mul_assoc,
    re_mul_ofReal, mul_eq_zero, or_iff_left (inv_ne_zero hn)]

theorem two_zsmul_arg_eq_iff {z w : ℂ} (hz : z ≠ 0) (hw : w ≠ 0) :
    (2 : ℤ) • (arg z : Real.Angle) = (2 : ℤ) • (arg w : Real.Angle) ↔ (z / w).im = 0 := by
  rw [← sub_eq_zero, ← zsmul_sub, ← Complex.arg_div_coe_angle hz hw,
    Real.Angle.two_zsmul_eq_zero_iff, ← Real.Angle.sin_eq_zero_iff, Real.Angle.sin_coe, sin_arg,
    div_eq_zero_iff, or_iff_left (by simpa using div_ne_zero hz hw)]

/-- **Entry 39, concyclic points.** Four distinct points `a, b, c, d` are concyclic or collinear iff
their cross-ratio `((b - c) / (a - c)) / ((b - d) / (a - d))` is real. -/
theorem concyclic_or_collinear_iff {a b c d : ℂ} (hab : a ≠ b) (hac : a ≠ c) (had : a ≠ d)
    (hbc : b ≠ c) (hbd : b ≠ d) (hcd : c ≠ d) :
    Concyclic ({a, c, d, b} : Set ℂ) ∨ Collinear ℝ ({a, c, d, b} : Set ℂ) ↔
      (((b - c) / (a - c)) / ((b - d) / (a - d))).im = 0 := by
  have h1 : (b - c) / (a - c) ≠ 0 := div_ne_zero (sub_ne_zero.2 hbc) (sub_ne_zero.2 hac)
  have h2 : (b - d) / (a - d) ≠ 0 := div_ne_zero (sub_ne_zero.2 hbd) (sub_ne_zero.2 had)
  have key : (2 : ℤ) • ∡ a c b = (2 : ℤ) • ∡ a d b ↔
      (((b - c) / (a - c)) / ((b - d) / (a - d))).im = 0 := by
    rw [oangle_eq_arg, oangle_eq_arg, two_zsmul_arg_eq_iff h1 h2]
  rw [← key]
  constructor
  · rintro (h | h)
    · exact h.Cospherical.two_zsmul_oangle_eq hac.symm hbc.symm had.symm hbd.symm
    · have e1 : ((b - c) / (a - c)).im = 0 :=
        (collinear_iff hac.symm b).1 (h.subset (by simp [Set.insert_subset_iff]))
      have e2 : ((b - d) / (a - d)).im = 0 :=
        (collinear_iff had.symm b).1 (h.subset (by simp [Set.insert_subset_iff]))
      rw [key, Complex.div_im, e1, e2]; simp
  · exact concyclic_or_collinear_of_two_zsmul_oangle_eq

/-- **Entry 39, equilateral triangles.** Let `j = exp (2iπ/3)`. A triangle `a b c` is equilateral iff
`a + j b + j² c = 0` or `a + j² b + j c = 0` (according to its orientation). The degenerate case
`a = b = c`, where both equations hold, is included. -/
theorem equilateral_iff (a b c : ℂ) {j : ℂ} (hj : j ^ 2 + j + 1 = 0) :
    (dist a b = dist b c ∧ dist b c = dist c a) ↔
      (a + j * b + j ^ 2 * c = 0 ∨ a + j ^ 2 * b + j * c = 0) := by
  have hj3 : j ^ 3 = 1 := by linear_combination (j - 1) * hj
  have hjn : ‖j‖ = 1 := norm_eq_one_of_pow_eq_one hj3 (by norm_num)
  constructor
  · rintro ⟨h1, h2⟩
    by_cases h0 : b - a = 0
    · have hb : b = a := sub_eq_zero.1 h0
      have h3 : dist b c = 0 := by rw [← h1, hb, dist_self]
      have hc : c = a := by rw [← dist_eq_zero.1 h3, hb]
      left; rw [hb, hc]; linear_combination a * hj
    · -- `q = (c - a) / (b - a)` has `|q| = |q - 1| = 1`, hence `q² - q + 1 = 0`
      have h3 : ‖c - a‖ = ‖b - a‖ := by
        rw [← dist_eq, ← dist_eq, ← h2, ← h1, dist_comm]
      have h4 : ‖c - b‖ = ‖b - a‖ := by
        rw [← dist_eq, ← dist_eq, dist_comm c b, ← h1, dist_comm]
      have h5 : (c - a) * conj (c - a) = (b - a) * conj (b - a) := by
        rw [mul_conj', mul_conj', h3]
      have h6 : (c - b) * conj (c - b) = (b - a) * conj (b - a) := by
        rw [mul_conj', mul_conj', h4]
      have h0' : conj (b - a) ≠ 0 := (map_ne_zero _).2 h0
      simp only [map_sub] at h5 h6 h0'
      have h7 : (c - a) ^ 2 - (c - a) * (b - a) + (b - a) ^ 2 = 0 := by
        refine (mul_eq_zero.1 (?_ : (conj b - conj a) * _ = 0)).resolve_left h0'
        linear_combination (-(c - a)) * h6 + (c - b) * h5
      have h8 : (a + j * b + j ^ 2 * c) * (a + j ^ 2 * b + j * c) = 0 := by
        linear_combination h7 +
          (a * (b + c) + (j - 1) * (b ^ 2 + c ^ 2) + b * c * (j ^ 2 - j + 1)) * hj
      exact mul_eq_zero.1 h8
  · have aux : ∀ k : ℂ, ‖k‖ = 1 → k ^ 2 + k + 1 = 0 → a + k * b + k ^ 2 * c = 0 →
        (dist a b = dist b c ∧ dist b c = dist c a) := by
      intro k hk hk2 h
      rw [dist_eq, dist_eq, dist_eq]
      have e1 : b - c = k * (a - b) := by linear_combination (-k) * h + (b + c * k - c) * hk2
      have e2 : c - a = k * (b - c) := by linear_combination (-1) * h + c * hk2
      rw [e2, e1]; simp [hk]
    rintro (h | h)
    · exact aux j hjn hj h
    · refine aux (j ^ 2) (by rw [norm_pow, hjn, one_pow]) ?_ ?_
      · linear_combination (j ^ 2 - j + 1) * hj
      · linear_combination h + c * (j ^ 2 - j) * hj

/-! ## Similarities -/

/-- A similarity of ratio `r` of the plane. -/
def IsSimilarity (r : ℝ) (f : ℂ → ℂ) : Prop := 0 < r ∧ ∀ z w, dist (f z) (f w) = r * dist z w

/-- **Entry 33, similarities of the plane.** A map `f : ℂ → ℂ` multiplies distances by `r > 0` iff it is
of the form `z ↦ a z + b` (direct similarity) or `z ↦ a z̄ + b` (opposite similarity), with `|a| = r`. -/
theorem isSimilarity_iff {r : ℝ} (hr : 0 < r) (f : ℂ → ℂ) :
    IsSimilarity r f ↔ ∃ a b : ℂ, ‖a‖ = r ∧ ((∀ z, f z = a * z + b) ∨ (∀ z, f z = a * conj z + b)) := by
  constructor
  · rintro ⟨-, h⟩
    have hu : ‖f 1 - f 0‖ = r := by rw [← dist_eq, h]; simp
    have hu0 : f 1 - f 0 ≠ 0 := by rw [← norm_ne_zero_iff, hu]; exact hr.ne'
    let g : ℂ → ℂ := fun z => (f z - f 0) / (f 1 - f 0)
    have hg : ∀ z w, ‖g z - g w‖ = ‖z - w‖ := fun z w => by
      rw [← sub_div, sub_sub_sub_cancel_right, norm_div, hu, ← dist_eq, h, dist_eq,
        mul_div_cancel_left₀ _ hr.ne']
    have hg0 : g 0 = 0 := by simp [g]
    have hg1 : g 1 = 1 := div_self hu0
    have hsq : ∀ z w, ((g z).re - (g w).re) ^ 2 + ((g z).im - (g w).im) ^ 2 =
        (z.re - w.re) ^ 2 + (z.im - w.im) ^ 2 := fun z w => by
      have := congrArg (· ^ 2) (hg z w)
      simp only [Complex.sq_norm, normSq_apply, sub_re, sub_im] at this
      linarith
    have hre : ∀ z, (g z).re = z.re ∧ (g z).im ^ 2 = z.im ^ 2 := fun z => by
      have h1 := hsq z 0
      have h2 := hsq z 1
      rw [hg0] at h1
      rw [hg1] at h2
      simp at h1 h2
      have : (g z).re = z.re := by linarith
      rw [this] at h1
      exact ⟨this, by linarith⟩
    have hI := hre I
    have hfz : ∀ z, f z = (f 1 - f 0) * g z + f 0 := fun z => by
      change _ = (f 1 - f 0) * ((f z - f 0) / (f 1 - f 0)) + f 0
      rw [mul_div_cancel₀ _ hu0]; ring
    refine ⟨f 1 - f 0, f 0, hu, ?_⟩
    simp at hI
    rcases hI.2 with hI2 | hI2
    · left; intro z
      have h3 := hsq z I
      rw [(hre z).1, hI.1, hI2] at h3
      simp at h3
      rw [hfz, show g z = z from Complex.ext (hre z).1 (by nlinarith [(hre z).2])]
    · right; intro z
      have h3 := hsq z I
      rw [(hre z).1, hI.1, hI2] at h3
      simp at h3
      rw [hfz, show g z = conj z from Complex.ext (by simpa using (hre z).1)
        (by rw [conj_im]; nlinarith [(hre z).2])]
  · rintro ⟨a, b, ha, h | h⟩ <;> refine ⟨hr, fun z w => ?_⟩
    · rw [h, h, dist_eq, dist_eq, ← ha, ← norm_mul]; congr 1; ring
    · rw [h, h, dist_eq, dist_eq, ← ha, ← Complex.norm_conj (z - w), ← norm_mul, map_sub]
      congr 1; ring

/-- **Entry 33.** The two kinds of similarity are mutually exclusive. -/
theorem direct_ne_opposite {a b a' b' : ℂ} (ha : a ≠ 0) :
    (fun z => a * z + b) ≠ fun z => a' * conj z + b' := by
  intro h
  have h0 := congrFun h 0
  have h1 := congrFun h 1
  have hI := congrFun h I
  simp at h0 h1 hI
  rw [h0] at h1 hI
  have h2 : a = a' := by linear_combination h1
  have h3 : a * I = a' * (-I) := by linear_combination hI
  rw [← h2] at h3
  exact ha (by have : 2 * a * I = 0 := by linear_combination h3
               simpa using this)

/-- **Entry 33.** The coefficients `a`, `b` of a direct, respectively opposite, similarity are unique. -/
theorem coefficients_unique (a b a' b' : ℂ) :
    ((∀ z, a * z + b = a' * z + b') → a = a' ∧ b = b') ∧
    ((∀ z, a * conj z + b = a' * conj z + b') → a = a' ∧ b = b') := by
  constructor <;> intro h <;> have h0 := h 0 <;> have h1 := h 1 <;> simp at h0 h1 <;>
    exact ⟨by linear_combination h1 - h0, h0⟩

/-- **Entry 33.** Direct similarities preserve oriented angles, opposite ones change their sign. -/
theorem oangle_similarity {a : ℂ} (ha : a ≠ 0) (b u v w : ℂ) :
    ∡ (a * u + b) (a * v + b) (a * w + b) = ∡ u v w ∧
    ∡ (a * conj u + b) (a * conj v + b) (a * conj w + b) = -∡ u v w := by
  simp only [oangle_eq_arg]
  constructor
  · congr 2
    rw [show a * w + b - (a * v + b) = a * (w - v) by ring,
      show a * u + b - (a * v + b) = a * (u - v) by ring, mul_div_mul_left _ _ ha]
  · rw [show a * conj w + b - (a * conj v + b) = a * conj (w - v) by rw [map_sub]; ring,
      show a * conj u + b - (a * conj v + b) = a * conj (u - v) by rw [map_sub]; ring,
      mul_div_mul_left _ _ ha, ← map_div₀, arg_conj_coe_angle]

/-- **Entry 33, centre.** A similarity of ratio `r ≠ 1` has exactly one fixed point (its centre). -/
theorem existsUnique_center {r : ℝ} (hr : r ≠ 1) {f : ℂ → ℂ} (h : IsSimilarity r f) :
    ∃! z, f z = z := by
  have huniq : ∀ z w, f z = z → f w = w → z = w := fun z w hz hw => by
    have h1 := h.2 z w
    rw [hz, hw] at h1
    have h2 : (1 - r) * dist z w = 0 := by linear_combination h1
    exact dist_eq_zero.1 ((mul_eq_zero.1 h2).resolve_left (sub_ne_zero.2 hr.symm))
  obtain ⟨a, b, ha, hf | hf⟩ := (isSimilarity_iff h.1 f).1 h
  · have h1 : 1 - a ≠ 0 := by
      intro h1; apply hr; rw [← ha, ← sub_eq_zero.1 h1, norm_one]
    have : f (b / (1 - a)) = b / (1 - a) := by rw [hf]; field_simp; ring
    exact ⟨_, this, fun y hy => huniq _ _ hy this⟩
  · have h1 : 1 - a * conj a ≠ 0 := by
      rw [mul_conj', ha]
      intro h1
      have h2 : (1 - r ^ 2 : ℝ) = 0 := by exact_mod_cast h1
      have h3 : (1 - r) * (1 + r) = 0 := by linear_combination h2
      rcases mul_eq_zero.1 h3 with h4 | h4
      · exact hr (by linarith)
      · linarith [h.1]
    have h1' : 1 - conj a * a ≠ 0 := by rwa [mul_comm]
    have : f ((a * conj b + b) / (1 - a * conj a)) = (a * conj b + b) / (1 - a * conj a) := by
      rw [hf]
      simp only [map_div₀, map_add, map_mul, map_sub, map_one, conj_conj]
      rw [mul_comm (conj a) a]
      field_simp; ring
    exact ⟨_, this, fun y hy => huniq _ _ hy this⟩

/-- **Entry 33.** Given `p ≠ q` and `p' ≠ q'` there is exactly one direct similarity `z ↦ a z + b` with
`p ↦ p'`, `q ↦ q'`. -/
theorem existsUnique_direct {p q p' q' : ℂ} (h : p ≠ q) (h' : p' ≠ q') :
    ∃! s : ℂ × ℂ, s.1 ≠ 0 ∧ s.1 * p + s.2 = p' ∧ s.1 * q + s.2 = q' := by
  have h0 : p - q ≠ 0 := sub_ne_zero.2 h
  refine ⟨((p' - q') / (p - q), p' - (p' - q') / (p - q) * p),
    ⟨div_ne_zero (sub_ne_zero.2 h') h0, by simp, by field_simp; ring⟩, ?_⟩
  rintro ⟨a, b⟩ ⟨-, h1, h2⟩
  have h3 : a = (p' - q') / (p - q) := by
    rw [eq_div_iff h0]; linear_combination h1 - h2
  simp only at h1 h2
  exact Prod.ext h3 (by simp only; rw [← h3]; linear_combination h1)

/-! ## Regular polygons -/

/-- A regular polygon with `n` vertices `v 0, …, v (n-1)` (indices mod `n`): the vertices are distinct,
all sides have the same length and all oriented angles between consecutive sides are equal. Star polygons
are included. -/
structure IsRegularPolygon {n : ℕ} (v : ZMod n → ℂ) : Prop where
  injective : Function.Injective v
  sides : ∃ l : ℝ, ∀ i, dist (v i) (v (i + 1)) = l
  angles : ∃ θ : Real.Angle, ∀ i, ∡ (v i) (v (i + 1)) (v (i + 2)) = θ

/-- **Entry 37, regular polygons.** For `n ≥ 3`, `v` is a regular polygon iff
`v k = c + R ζ ^ k` for some centre `c`, some `R ≠ 0` and some primitive `n`-th root of unity `ζ`. In
particular its vertices lie on a circle and are permuted by the rotation of centre `c` and factor `ζ`. -/
theorem isRegularPolygon_iff {n : ℕ} (hn : 3 ≤ n) (v : ZMod n → ℂ) :
    IsRegularPolygon v ↔ ∃ c R ζ : ℂ, R ≠ 0 ∧ IsPrimitiveRoot ζ n ∧ ∀ k : ℕ, v k = c + R * ζ ^ k := by
  have : NeZero n := ⟨by omega⟩
  have : Fact (1 < n) := ⟨by omega⟩
  have h10 : (1 : ZMod n) ≠ 0 := one_ne_zero
  constructor
  · rintro ⟨hinj, ⟨l, hl⟩, ⟨θ, hθ⟩⟩
    have hd : ∀ i, v (i + 1) - v i ≠ 0 := fun i => sub_ne_zero.2 fun h => h10 (by
      have := hinj h; simpa using this)
    have hq : ∀ i, (v (i + 2) - v (i + 1)) / (v i - v (i + 1)) =
        (v 2 - v 1) / (v 0 - v 1) := by
      have key : ∀ i, ‖(v (i + 2) - v (i + 1)) / (v i - v (i + 1))‖ = 1 := fun i => by
        rw [norm_div, ← dist_eq, ← dist_eq, hl i, dist_comm,
          show i + 2 = i + 1 + 1 by ring, hl (i + 1), div_self]
        rw [← hl i, dist_ne_zero]
        exact fun h => hd i (by rw [h, sub_self])
      intro i
      have h1 := hθ i
      have h2 := hθ 0
      rw [← h2, oangle_eq_arg, oangle_eq_arg, arg_coe_angle_eq_iff] at h1
      have k0 := key 0
      simp only [zero_add] at h1 k0
      exact Complex.ext_norm_arg (by rw [key i, k0]) h1
    set w := -((v 2 - v 1) / (v 0 - v 1)) with hw
    have hstep : ∀ i, v (i + 2) - v (i + 1) = w * (v (i + 1) - v i) := fun i => by
      rw [hw, ← hq i]
      have : v i - v (i + 1) ≠ 0 := by rw [← neg_sub]; exact neg_ne_zero.2 (hd i)
      field_simp; ring
    set d := v 1 - v 0 with hd0
    have hdne : d ≠ 0 := by simpa using hd 0
    have hdk : ∀ k : ℕ, v ((k : ZMod n) + 1) - v k = w ^ k * d := by
      intro k
      induction k with
      | zero => simp [hd0]
      | succ k ih =>
        have := hstep k
        rw [ih] at this
        rw [Nat.cast_succ, show (k : ZMod n) + 1 + 1 = k + 2 by ring, this, pow_succ]; ring
    have hw1 : w ≠ 1 := by
      intro h1
      have h2 : ∀ k : ℕ, v k = v 0 + k * d := by
        intro k
        induction k with
        | zero => simp
        | succ k ih =>
          have := hdk k
          rw [h1, one_pow, one_mul, ih] at this
          rw [Nat.cast_succ, Nat.cast_succ]; linear_combination this
      have h3 := h2 n
      rw [ZMod.natCast_self] at h3
      have h4 : (n : ℂ) * d = 0 := by linear_combination -h3
      exact hdne ((mul_eq_zero.1 h4).resolve_left (Nat.cast_ne_zero.2 (NeZero.ne n)))
    have hw1' : w - 1 ≠ 0 := sub_ne_zero.2 hw1
    have hform : ∀ k : ℕ, v k = (v 0 - d / (w - 1)) + d / (w - 1) * w ^ k := by
      intro k
      induction k with
      | zero => simp
      | succ k ih =>
        have := hdk k
        rw [Nat.cast_succ]
        have e : d / (w - 1) * w = d / (w - 1) + d := by field_simp; ring
        rw [pow_succ]
        linear_combination this + ih - w ^ k * e
    have hR : d / (w - 1) ≠ 0 := div_ne_zero hdne hw1'
    refine ⟨_, _, w, hR, ?_, hform⟩
    have hpow : ∀ k : ℕ, w ^ k = 1 ↔ (k : ZMod n) = 0 := fun k => by
      rw [← hinj.eq_iff, hform k]
      constructor
      · intro h; rw [h]; ring
      · intro h
        have : d / (w - 1) * (w ^ k - 1) = 0 := by linear_combination h
        exact sub_eq_zero.1 ((mul_eq_zero.1 this).resolve_left hR)
    exact ⟨(hpow n).2 (ZMod.natCast_self n), fun k hk =>
      (ZMod.natCast_eq_zero_iff k n).1 ((hpow k).1 hk)⟩
  · rintro ⟨c, R, ζ, hR, hζ, hv⟩
    have hv' : ∀ i : ZMod n, v i = c + R * ζ ^ i.val := fun i => by
      rw [← hv, ZMod.natCast_zmod_val]
    have h1 : ∀ (i : ZMod n) (m : ℕ), v (i + m) = c + R * ζ ^ (i.val + m) := fun i m => by
      rw [← hv, Nat.cast_add, ZMod.natCast_zmod_val]
    have hζ1 : ‖ζ‖ = 1 := norm_eq_one_of_pow_eq_one hζ.pow_eq_one (by omega)
    have hζ0 : ζ ≠ 0 := by rw [← norm_ne_zero_iff, hζ1]; exact one_ne_zero
    refine ⟨fun i j hij => ?_, ⟨‖R‖ * ‖1 - ζ‖, fun i => ?_⟩,
      ⟨(arg ((ζ ^ 2 - ζ) / (1 - ζ)) : Real.Angle), fun i => ?_⟩⟩
    · rw [hv', hv'] at hij
      have := mul_left_cancel₀ hR (add_left_cancel hij)
      exact ZMod.val_injective n (hζ.pow_inj (ZMod.val_lt i) (ZMod.val_lt j) this)
    · have := h1 i 1
      rw [Nat.cast_one] at this
      rw [this, hv', dist_eq, show c + R * ζ ^ i.val - (c + R * ζ ^ (i.val + 1)) =
        ζ ^ i.val * (R * (1 - ζ)) by ring, norm_mul, norm_pow, hζ1, one_pow, one_mul, norm_mul]
    · have e1 := h1 i 1
      have e2 := h1 i 2
      rw [Nat.cast_one] at e1
      rw [Nat.cast_ofNat] at e2
      rw [oangle_eq_arg, e1, e2, hv',
        show c + R * ζ ^ (i.val + 2) - (c + R * ζ ^ (i.val + 1)) = (R * ζ ^ i.val) * (ζ ^ 2 - ζ) by ring,
        show c + R * ζ ^ i.val - (c + R * ζ ^ (i.val + 1)) = (R * ζ ^ i.val) * (1 - ζ) by ring,
        mul_div_mul_left _ _ (mul_ne_zero hR (pow_ne_zero _ hζ0))]

/-- **Entry 37, side and angle of the convex regular polygon.** For the convex regular `n`-gon with centre
`c` and circumradius `|R|` (the case `ζ = exp (2iπ/n)`), the sides have length `2 |R| sin (π/n)` and the
interior angles are `(n - 2) π / n`. -/
theorem side_and_angle {n : ℕ} (hn : 3 ≤ n) {c R : ℂ} (hR : R ≠ 0) (k : ℕ) :
    let v : ℕ → ℂ := fun k => c + R * exp (2 * π * I / n) ^ k
    dist (v k) (v (k + 1)) = 2 * ‖R‖ * Real.sin (π / n) ∧
      ∠ (v k) (v (k + 1)) (v (k + 2)) = (n - 2) * π / n := by
  intro v
  have hn0 : (0 : ℝ) < n := by exact_mod_cast (by omega : 0 < n)
  have hn3 : (3 : ℝ) ≤ n := by exact_mod_cast hn
  set α : ℝ := π / n with hα
  have hα0 : 0 < α := div_pos Real.pi_pos hn0
  have hα1 : α ≤ π / 3 := div_le_div_of_nonneg_left Real.pi_pos.le (by norm_num) hn3
  have hπ := Real.pi_pos
  have hsin : 0 < Real.sin α := Real.sin_pos_of_pos_of_lt_pi hα0 (by linarith)
  set e : ℂ := exp (α * I) with he
  have hζ : exp (2 * π * I / n) = e ^ 2 := by
    rw [he, ← exp_nat_mul]; congr 1; rw [hα]; push_cast; ring
  have hen : ‖e‖ = 1 := norm_exp_ofReal_mul_I α
  have he0 : e ≠ 0 := exp_ne_zero _
  have h1 : e ^ 2 - 1 = 2 * I * Real.sin α * e := by
    have h2 : e * exp (-(α * I)) = 1 := by rw [he, ← exp_add]; simp
    have h3 : 2 * I * Real.sin α = e - exp (-(α * I)) := by
      rw [ofReal_sin, Complex.sin, he, ← neg_mul]; field_simp; rw [I_sq]; ring
    rw [h3, sub_mul, mul_comm (exp (-(α * I))), h2]; ring
  have hv1 : ∀ k, v (k + 1) - v k = R * (e ^ 2) ^ k * (2 * I * Real.sin α * e) := fun k => by
    simp only [v]; rw [hζ, ← h1]; ring
  constructor
  · rw [dist_comm, dist_eq, hv1]
    simp only [norm_mul, norm_pow, hen, one_pow, mul_one, norm_I, norm_real, Real.norm_eq_abs,
      abs_of_pos hsin]
    rw [show ‖(2 : ℂ)‖ = 2 by simp]; ring
  · have hne : v (k + 1) - v k ≠ 0 := by
      rw [hv1]
      refine mul_ne_zero (mul_ne_zero hR (pow_ne_zero _ (pow_ne_zero _ he0))) (mul_ne_zero ?_ he0)
      exact mul_ne_zero (mul_ne_zero two_ne_zero I_ne_zero) (ofReal_ne_zero.2 hsin.ne')
    have h4 : v (k + 2) - v (k + 1) = e ^ 2 * (v (k + 1) - v k) := by
      rw [show k + 2 = k + 1 + 1 from rfl, hv1, hv1]; ring
    rw [EuclideanGeometry.angle, vsub_eq_sub, vsub_eq_sub, ← neg_sub (v (k + 1)),
      InnerProductGeometry.angle_neg_left, h4, InnerProductGeometry.angle_comm,
      Complex.angle_eq_abs_arg (mul_ne_zero (pow_ne_zero _ he0) hne) hne,
      mul_div_cancel_right₀ _ hne, he, ← exp_nat_mul,
      show ((2 : ℕ) : ℂ) * (α * I) = ((2 * α : ℝ) : ℂ) * I by push_cast; ring, arg_exp_mul_I,
      (toIocMod_eq_self _).2 ⟨by linarith, by linarith⟩, abs_of_pos (by linarith), hα]
    field_simp

end Undergrad.ComplexPlane
