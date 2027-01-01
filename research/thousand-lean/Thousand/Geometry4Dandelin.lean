import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.Analysis.InnerProductSpace.Projection.FiniteDimensional
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Topology.MetricSpace.HausdorffDistance
import Mathlib.Tactic

/-! # Dandelin's theorem -/

namespace Thousand.Dandelin

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

local notation "⟪" x ", " y "⟫" => inner ℝ x y

/-- The circular cone (one nappe) with the apex `0`, the axis in the direction of the unit vector `a` and the half-angle `α`. -/
def Cone (a : V) (α : ℝ) : Set V := {x | ⟪x, a⟫ = Real.cos α * ‖x‖}

/-- The double cone. -/
def DoubleCone (a : V) (α : ℝ) : Set V := Cone a α ∪ Cone (-a) α

/-- The plane with the unit normal vector `n` at the distance `d` from the apex. -/
def Plane (n : V) (d : ℝ) : Set V := {x | ⟪x, n⟫ = d}

/-- The sphere with the centre `c` and the radius `r` is inscribed in the double cone with the axis `a`: the centre lies on the axis, the cone has no point inside the sphere, and
it has common points with the sphere. -/
def Inscribed (a : V) (α : ℝ) (c : V) (r : ℝ) : Prop :=
  0 < r ∧ (∃ t : ℝ, c = t • a) ∧ (∀ x ∈ DoubleCone a α, r ≤ dist x c) ∧ ∃ x ∈ DoubleCone a α, dist x c = r

/-- The sphere with the centre `c` and the radius `r` touches the plane in `F`: this is the only common point. -/
def Touches (c : V) (r : ℝ) (n : V) (d : ℝ) (F : V) : Prop := ∀ x, x ∈ Plane n d ∧ dist x c = r ↔ x = F

theorem mem_doubleCone {a : V} {α : ℝ} (hα : 0 < Real.cos α) {x : V} : x ∈ DoubleCone a α ↔ ‖x‖ ^ 2 = (⟪x, a⟫ / Real.cos α) ^ 2 := by
  simp only [DoubleCone, Cone, Set.mem_union, Set.mem_setOf_eq, inner_neg_right]
  rw [sq_eq_sq_iff_abs_eq_abs, abs_norm, abs_div, abs_of_pos hα, eq_div_iff hα.ne', eq_comm (a := ‖x‖ * _), mul_comm ‖x‖]
  constructor
  · rintro (h | h)
    · rw [h, abs_of_nonneg (by positivity)]
    · rw [← abs_neg, h, abs_of_nonneg (by positivity)]
  · intro h
    rcases abs_cases ⟪x, a⟫ with ⟨h1, -⟩ | ⟨h1, -⟩ <;> rw [h1] at h
    · exact Or.inl h
    · exact Or.inr h

theorem dist_center {a : V} (ha : ‖a‖ = 1) (x : V) (t : ℝ) : dist x (t • a) ^ 2 = ‖x‖ ^ 2 - 2 * t * ⟪x, a⟫ + t ^ 2 := by
  rw [dist_eq_norm, norm_sub_sq_real, inner_smul_right, norm_smul, ha, mul_one, Real.norm_eq_abs, sq_abs]; ring

theorem dist_foot {n : V} (hn : ‖n‖ = 1) {d : ℝ} {c F x : V} {ρ : ℝ} (hF : F = c + ρ • n) (hFd : ⟪F, n⟫ = d) (hx : x ∈ Plane n d) :
    dist x F ^ 2 = dist x c ^ 2 - ρ ^ 2 := by
  have h1 : ⟪x - F, n⟫ = 0 := by rw [inner_sub_left, hFd, hx, sub_self]
  have h2 : x - c = (x - F) + ρ • n := by rw [hF]; abel
  rw [dist_eq_norm, dist_eq_norm, h2, norm_add_sq_real, inner_smul_right, h1, norm_smul, hn, mul_one, Real.norm_eq_abs, sq_abs]; ring

theorem touches {n : V} (hn : ‖n‖ = 1) {d : ℝ} {c F : V} {r ρ : ℝ} (hr : 0 < r) (hρ : ρ ^ 2 = r ^ 2) (hF : F = c + ρ • n) (hFd : ⟪F, n⟫ = d) : Touches c r n d F := by
  intro x
  constructor
  · rintro ⟨hx, h⟩
    have := dist_foot hn hF hFd hx
    rw [h, hρ, sub_self] at this
    exact dist_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 this)
  · rintro rfl
    refine ⟨hFd, ?_⟩
    rw [hF, dist_eq_norm, add_sub_cancel_left, norm_smul, hn, mul_one, Real.norm_eq_abs, ← abs_of_pos hr]
    exact (sq_eq_sq_iff_abs_eq_abs _ _).1 hρ

/-- The distance from a point `x` of the plane to the point `F` where the sphere with the centre `t • a` touches the plane. -/
theorem dist_focus {a n : V} (ha : ‖a‖ = 1) (hn : ‖n‖ = 1) {α d t ρ : ℝ} (hα : 0 < Real.cos α) (hρ : ρ ^ 2 = (t * Real.sin α) ^ 2) {F x : V}
    (hF : F = t • a + ρ • n) (hFd : ⟪F, n⟫ = d) (hx : x ∈ Plane n d) :
    dist x F ^ 2 = ‖x‖ ^ 2 - (⟪x, a⟫ / Real.cos α) ^ 2 + (⟪x, a⟫ / Real.cos α - t * Real.cos α) ^ 2 := by
  rw [dist_foot hn hF hFd hx, dist_center ha, hρ]
  have h := Real.sin_sq_add_cos_sq α
  have h2 : ⟪x, a⟫ / Real.cos α * Real.cos α = ⟪x, a⟫ := div_mul_cancel₀ _ hα.ne'
  linear_combination (-t ^ 2) * h + 2 * t * h2

theorem exists_orthogonal [Fact (Module.finrank ℝ V = 3)] {a : V} (ha : ‖a‖ = 1) : ∃ b : V, ‖b‖ = 1 ∧ ⟪b, a⟫ = 0 := by
  have ha0 : a ≠ 0 := by rintro rfl; simp at ha
  have : Fact (Module.finrank ℝ V = 2 + 1) := ‹_›
  have h1 : Module.finrank ℝ (ℝ ∙ a)ᗮ = 2 := Submodule.finrank_orthogonal_span_singleton ha0
  have h2 : (ℝ ∙ a)ᗮ ≠ ⊥ := by intro h; rw [h, finrank_bot] at h1; norm_num at h1
  obtain ⟨b, hb, hb0⟩ := Submodule.exists_mem_ne_zero_of_ne_bot h2
  refine ⟨‖b‖⁻¹ • b, norm_smul_inv_norm hb0, ?_⟩
  rw [inner_smul_left, real_inner_comm, Submodule.mem_orthogonal_singleton_iff_inner_right.1 hb, mul_zero]

theorem inscribed [Fact (Module.finrank ℝ V = 3)] {a : V} (ha : ‖a‖ = 1) {α t : ℝ} (h0 : 0 < Real.sin α) (hα : 0 < Real.cos α) (ht : t ≠ 0) :
    Inscribed a α (t • a) (|t| * Real.sin α) := by
  obtain ⟨b, hb, hab⟩ := exists_orthogonal ha
  have hr : 0 < |t| * Real.sin α := mul_pos (abs_pos.2 ht) h0
  have h := Real.sin_sq_add_cos_sq α
  have e : ∀ x ∈ DoubleCone a α, dist x (t • a) ^ 2 = (|t| * Real.sin α) ^ 2 + (⟪x, a⟫ / Real.cos α - t * Real.cos α) ^ 2 := by
    intro x hx
    rw [dist_center ha, (mem_doubleCone hα).1 hx, mul_pow, sq_abs]
    have h2 : ⟪x, a⟫ / Real.cos α * Real.cos α = ⟪x, a⟫ := div_mul_cancel₀ _ hα.ne'
    linear_combination (-t ^ 2) * h + 2 * t * h2
  refine ⟨hr, ⟨t, rfl⟩, fun x hx => ?_, ?_⟩
  · refine le_of_sq_le_sq ?_ dist_nonneg
    rw [e x hx]; nlinarith [sq_nonneg (⟪x, a⟫ / Real.cos α - t * Real.cos α)]
  · let x := (t * Real.cos α) • (Real.cos α • a + Real.sin α • b)
    have hxa : ⟪x, a⟫ = t * Real.cos α * Real.cos α := by
      simp only [x, inner_smul_left, inner_add_left, hab, real_inner_self_eq_norm_sq, ha]; simp
    have hx : x ∈ DoubleCone a α := by
      rw [mem_doubleCone hα, hxa, mul_div_cancel_right₀ _ hα.ne', norm_smul, mul_pow, norm_add_sq_real, inner_smul_left, inner_smul_right, real_inner_comm, hab,
        norm_smul, norm_smul, ha, hb]
      simp only [Real.norm_eq_abs, sq_abs, mul_one, mul_zero, add_zero]
      linear_combination (t * Real.cos α) ^ 2 * h
    refine ⟨x, hx, ?_⟩
    rw [← abs_of_nonneg (dist_nonneg (x := x) (y := t • a)), ← abs_of_pos hr, ← sq_eq_sq_iff_abs_eq_abs, e x hx, hxa, mul_div_cancel_right₀ _ hα.ne']
    ring

/-- The points of the cone on an inscribed sphere are the points of the cone in the plane `⟪x, a⟫ = t (cos α) ^ 2`: the sphere touches the cone along a circle. -/
theorem contact_circle {a : V} (ha : ‖a‖ = 1) {α t : ℝ} (hα : 0 < Real.cos α) {x : V} (hx : x ∈ DoubleCone a α) :
    dist x (t • a) ^ 2 = (|t| * Real.sin α) ^ 2 ↔ ⟪x, a⟫ = t * Real.cos α ^ 2 := by
  have h := Real.sin_sq_add_cos_sq α
  rw [dist_center ha, (mem_doubleCone hα).1 hx, mul_pow, sq_abs]
  have h2 : ⟪x, a⟫ / Real.cos α * Real.cos α = ⟪x, a⟫ := div_mul_cancel₀ _ hα.ne'
  have h3 : (⟪x, a⟫ / Real.cos α) ^ 2 - 2 * t * ⟪x, a⟫ + t ^ 2 - t ^ 2 * Real.sin α ^ 2 = (⟪x, a⟫ / Real.cos α - t * Real.cos α) ^ 2 := by
    linear_combination (-t ^ 2) * h + 2 * t * h2
  rw [← sub_eq_zero, h3, pow_eq_zero_iff two_ne_zero, sub_eq_zero, div_eq_iff hα.ne']
  constructor <;> intro h <;> rw [h] <;> ring

variable [Fact (Module.finrank ℝ V = 3)]

/-- Q676413, **Dandelin's theorem**, ellipse: `V` is the three-dimensional space. A plane that does not contain the apex of a circular cone with the half-angle `α`, and whose unit normal vector `n` makes with the
axis `a` an angle smaller than `π / 2 - α`, touches two spheres that are inscribed in the cone, one in `F₁` and one in `F₂`. The section of the plane with the cone is the ellipse with the foci `F₁` and `F₂`:
the set of the points of the plane with a constant sum of the distances from `F₁` and `F₂`. -/
theorem dandelin_ellipse {a n : V} (ha : ‖a‖ = 1) (hn : ‖n‖ = 1) {α d : ℝ} (h0 : 0 < α) (h1 : α < Real.pi / 2) (hd : 0 < d) (hm : Real.sin α < ⟪a, n⟫) :
    ∃ (c₁ c₂ F₁ F₂ : V) (r₁ r₂ s : ℝ), Inscribed a α c₁ r₁ ∧ Inscribed a α c₂ r₂ ∧ Touches c₁ r₁ n d F₁ ∧ Touches c₂ r₂ n d F₂ ∧ dist F₁ F₂ < s ∧
      Plane n d ∩ Cone a α = {x ∈ Plane n d | dist x F₁ + dist x F₂ = s} := by
  have hs : 0 < Real.sin α := Real.sin_pos_of_pos_of_lt_pi h0 (by linarith [Real.pi_pos])
  have hc : 0 < Real.cos α := Real.cos_pos_of_mem_Ioo ⟨by linarith, h1⟩
  have hsc := Real.sin_sq_add_cos_sq α
  set σ := Real.sin α with hσ
  set κ := Real.cos α with hκ
  set m := ⟪a, n⟫ with hmdef
  have p1 : 0 < m + σ := by linarith
  have p2 : 0 < m - σ := by linarith
  obtain ⟨t₁, ht₁⟩ : ∃ t, t = d / (m + σ) := ⟨_, rfl⟩
  obtain ⟨t₂, ht₂⟩ : ∃ t, t = d / (m - σ) := ⟨_, rfl⟩
  have q1 : 0 < t₁ := ht₁ ▸ div_pos hd p1
  have q2 : t₁ < t₂ := by rw [ht₁, ht₂]; exact div_lt_div_of_pos_left hd p2 (by linarith)
  have e1 : t₁ * (m + σ) = d := by rw [ht₁]; exact div_mul_cancel₀ _ p1.ne'
  have e2 : t₂ * (m - σ) = d := by rw [ht₂]; exact div_mul_cancel₀ _ p2.ne'
  have hnn : ⟪n, n⟫ = 1 := by rw [real_inner_self_eq_norm_sq, hn]; norm_num
  have f1 : ⟪t₁ • a + (t₁ * σ) • n, n⟫ = d := by simp only [inner_add_left, real_inner_smul_left, hnn]; rw [← hmdef]; linarith
  have f2 : ⟪t₂ • a + (-(t₂ * σ)) • n, n⟫ = d := by simp only [inner_add_left, real_inner_smul_left, hnn]; rw [← hmdef]; linarith
  have g1 := fun x (hx : x ∈ Plane n d) => dist_focus ha hn hc (ρ := t₁ * σ) rfl rfl f1 hx
  have g2 := fun x (hx : x ∈ Plane n d) => dist_focus ha hn hc (ρ := -(t₂ * σ)) (by ring) rfl f2 hx
  rw [← hκ] at g1 g2
  refine ⟨t₁ • a, t₂ • a, _, _, |t₁| * σ, |t₂| * σ, (t₂ - t₁) * κ, inscribed ha hs hc q1.ne', inscribed ha hs hc (q1.trans q2).ne',
    touches hn (by positivity) (by rw [mul_pow, mul_pow, sq_abs]) rfl f1,
    touches hn (mul_pos (abs_pos.2 (q1.trans q2).ne') hs) (by rw [neg_sq, mul_pow, mul_pow, sq_abs]) rfl f2, ?_, ?_⟩
  · refine lt_of_pow_lt_pow_left₀ 2 (mul_nonneg (by linarith) hc.le) ?_
    have : t₁ • a + (t₁ * σ) • n - (t₂ • a + (-(t₂ * σ)) • n) = (t₁ - t₂) • a + ((t₁ + t₂) * σ) • n := by module
    rw [dist_eq_norm, this, norm_add_sq_real, norm_smul, norm_smul, ha, hn, inner_smul_left, inner_smul_right, ← hmdef]
    simp only [Real.norm_eq_abs, sq_abs, mul_one, conj_trivial]
    have h3 : (t₂ - t₁) * m = (t₁ + t₂) * σ := by linarith
    have h4 : (t₁ - t₂) ^ 2 + 2 * ((t₁ - t₂) * ((t₁ + t₂) * σ * m)) + ((t₁ + t₂) * σ) ^ 2 = (t₂ - t₁) ^ 2 * (1 - m ^ 2) := by rw [← h3]; ring
    rw [h4, mul_pow]
    have h5 : 0 < (t₂ - t₁) ^ 2 := by have : 0 < t₂ - t₁ := by linarith
                                      positivity
    refine mul_lt_mul_of_pos_left ?_ h5
    nlinarith
  · ext x
    simp only [Set.mem_inter_iff, Set.mem_setOf_eq, and_congr_right_iff]
    intro hx
    have G1 := g1 x hx; have G2 := g2 x hx
    set q := ⟪x, a⟫ / κ with hq
    have hqa : ⟪x, a⟫ = q * κ := by rw [hq, div_mul_cancel₀ _ hc.ne']
    constructor
    · intro hxc
      have hxq : ‖x‖ = q := by
        have : ⟪x, a⟫ = κ * ‖x‖ := hxc
        rw [hq, this, mul_div_cancel_left₀ _ hc.ne']
      rw [hxq, sub_self, zero_add] at G1 G2
      -- the line from the apex to `x` meets the spheres on the two sides of the plane
      have hq0 : 0 < q := by
        refine lt_of_le_of_ne (hxq ▸ norm_nonneg x) fun h => ?_
        have : x = 0 := norm_eq_zero.1 (by rw [hxq, ← h])
        have hx' : ⟪x, n⟫ = d := hx
        rw [this, inner_zero_left] at hx'; linarith
      have hxn : ⟪x, n⟫ = d := hx
      have near : ∀ t ρ : ℝ, 0 < ρ → ρ ^ 2 = (t * σ) ^ 2 → |t * κ * d / q - t * m| ≤ ρ := by
        intro t ρ hρ h
        have h1 : ⟪(t * κ / q) • x - t • a, n⟫ = t * κ * d / q - t * m := by rw [inner_sub_left, real_inner_smul_left, real_inner_smul_left, hxn]; ring
        rw [← h1]
        refine (abs_real_inner_le_norm _ _).trans ?_
        rw [hn, mul_one]
        refine le_of_sq_le_sq ?_ hρ.le
        rw [norm_sub_sq_real, norm_smul, norm_smul, ha, inner_smul_left, inner_smul_right, hxq, hqa, h]
        simp only [Real.norm_eq_abs, mul_pow, sq_abs, conj_trivial]
        have : (t * κ / q) ^ 2 * q ^ 2 - 2 * (t * κ / q * (t * (q * κ))) + t ^ 2 * 1 ^ 2 = t ^ 2 * (1 - κ ^ 2) := by field_simp; ring
        rw [this, ← hsc]; apply le_of_eq; ring
      have n1 := (abs_le.1 (near t₁ (t₁ * σ) (by positivity) rfl)).2
      have n2 := (abs_le.1 (near t₂ (t₂ * σ) (mul_pos (q1.trans q2) hs) rfl)).1
      have k1 : t₁ * κ ≤ q := by
        have : t₁ * κ * d / q ≤ d := by linarith
        rw [div_le_iff₀ hq0] at this; exact le_of_mul_le_mul_right (by linarith) hd
      have k2 : q ≤ t₂ * κ := by
        have : d ≤ t₂ * κ * d / q := by linarith
        rw [le_div_iff₀ hq0] at this; exact le_of_mul_le_mul_right (by linarith) hd
      have D1 : dist x (t₁ • a + (t₁ * σ) • n) = q - t₁ * κ := by
        rw [← abs_of_nonneg (dist_nonneg (x := x)), (sq_eq_sq_iff_abs_eq_abs _ _).1 G1, abs_of_nonneg (by linarith)]
      have D2 : dist x (t₂ • a + (-(t₂ * σ)) • n) = t₂ * κ - q := by
        rw [← abs_of_nonneg (dist_nonneg (x := x)), (sq_eq_sq_iff_abs_eq_abs _ _).1 G2, abs_of_nonpos (by linarith)]; ring
      rw [D1, D2]; ring
    · intro hsum
      set A := dist x (t₁ • a + (t₁ * σ) • n)
      set B := dist x (t₂ • a + (-(t₂ * σ)) • n)
      have hpos : 0 < (t₂ - t₁) * κ := mul_pos (by linarith) hc
      have hdiff : A - B = 2 * q - (t₁ + t₂) * κ := by
        have : (A - B) * ((t₂ - t₁) * κ) = (2 * q - (t₁ + t₂) * κ) * ((t₂ - t₁) * κ) := by rw [← hsum]; linear_combination G1 - G2 + (2 * q - (t₁ + t₂) * κ) * (-hsum)
        exact mul_right_cancel₀ hpos.ne' this
      have hA : A = q - t₁ * κ := by linarith
      have hA0 : 0 ≤ A := dist_nonneg
      rw [hA] at G1
      have h3 : ‖x‖ ^ 2 = q ^ 2 := by linarith
      have hq0 : 0 ≤ q := by nlinarith
      have h4 : ‖x‖ = q := (sq_eq_sq₀ (norm_nonneg _) hq0).1 h3
      change ⟪x, a⟫ = κ * ‖x‖
      rw [h4, hqa, mul_comm]

/-- **Dandelin's theorem**, hyperbola: if the plane does not contain the apex and its normal vector makes with the axis an angle between `π / 2 - α` and `π / 2 + α`, then it touches two inscribed spheres, one in each nappe, and its
section with the double cone is the hyperbola with the foci `F₁` and `F₂`: the set of the points of the plane with a constant absolute difference of the distances from `F₁` and `F₂`. -/
theorem dandelin_hyperbola {a n : V} (ha : ‖a‖ = 1) (hn : ‖n‖ = 1) {α d : ℝ} (h0 : 0 < α) (h1 : α < Real.pi / 2) (hd : 0 < d) (hm : |⟪a, n⟫| < Real.sin α) :
    ∃ (c₁ c₂ F₁ F₂ : V) (r₁ r₂ s : ℝ), Inscribed a α c₁ r₁ ∧ Inscribed a α c₂ r₂ ∧ 0 < ⟪c₁, a⟫ ∧ ⟪c₂, a⟫ < 0 ∧ Touches c₁ r₁ n d F₁ ∧ Touches c₂ r₂ n d F₂ ∧
      0 < s ∧ s < dist F₁ F₂ ∧ Plane n d ∩ DoubleCone a α = {x ∈ Plane n d | |dist x F₁ - dist x F₂| = s} := by
  have hs : 0 < Real.sin α := Real.sin_pos_of_pos_of_lt_pi h0 (by linarith [Real.pi_pos])
  have hc : 0 < Real.cos α := Real.cos_pos_of_mem_Ioo ⟨by linarith, h1⟩
  have hsc := Real.sin_sq_add_cos_sq α
  have mem := fun x => mem_doubleCone (a := a) hc (x := x)
  set σ := Real.sin α with hσ
  set κ := Real.cos α with hκ
  set m := ⟪a, n⟫ with hmdef
  obtain ⟨hm1, hm2⟩ := abs_lt.1 hm
  have p1 : 0 < m + σ := by linarith
  have p2 : m - σ < 0 := by linarith
  obtain ⟨t₁, ht₁⟩ : ∃ t, t = d / (m + σ) := ⟨_, rfl⟩
  obtain ⟨t₂, ht₂⟩ : ∃ t, t = d / (m - σ) := ⟨_, rfl⟩
  have q1 : 0 < t₁ := ht₁ ▸ div_pos hd p1
  have q2 : t₂ < 0 := ht₂ ▸ div_neg_of_pos_of_neg hd p2
  have e1 : t₁ * (m + σ) = d := by rw [ht₁]; exact div_mul_cancel₀ _ p1.ne'
  have e2 : t₂ * (m - σ) = d := by rw [ht₂]; exact div_mul_cancel₀ _ p2.ne
  have hnn : ⟪n, n⟫ = 1 := by rw [real_inner_self_eq_norm_sq, hn]; norm_num
  have haa : ⟪a, a⟫ = 1 := by rw [real_inner_self_eq_norm_sq, ha]; norm_num
  have f1 : ⟪t₁ • a + (t₁ * σ) • n, n⟫ = d := by simp only [inner_add_left, real_inner_smul_left, hnn]; rw [← hmdef]; linarith
  have f2 : ⟪t₂ • a + (-(t₂ * σ)) • n, n⟫ = d := by simp only [inner_add_left, real_inner_smul_left, hnn]; rw [← hmdef]; linarith
  have g1 := fun x (hx : x ∈ Plane n d) => dist_focus ha hn hc (ρ := t₁ * σ) rfl rfl f1 hx
  have g2 := fun x (hx : x ∈ Plane n d) => dist_focus ha hn hc (ρ := -(t₂ * σ)) (by ring) rfl f2 hx
  rw [← hκ] at g1 g2
  have hS : 0 < (t₁ - t₂) * κ := mul_pos (by linarith) hc
  refine ⟨t₁ • a, t₂ • a, _, _, |t₁| * σ, |t₂| * σ, (t₁ - t₂) * κ, inscribed ha hs hc q1.ne', inscribed ha hs hc q2.ne,
    by rw [real_inner_smul_left, haa]; linarith, by rw [real_inner_smul_left, haa]; linarith,
    touches hn (by positivity) (by rw [mul_pow, mul_pow, sq_abs]) rfl f1,
    touches hn (mul_pos (abs_pos.2 q2.ne) hs) (by rw [neg_sq, mul_pow, mul_pow, sq_abs]) rfl f2, hS, ?_, ?_⟩
  · refine lt_of_pow_lt_pow_left₀ 2 dist_nonneg ?_
    have : t₁ • a + (t₁ * σ) • n - (t₂ • a + (-(t₂ * σ)) • n) = (t₁ - t₂) • a + ((t₁ + t₂) * σ) • n := by module
    rw [dist_eq_norm, this, norm_add_sq_real, norm_smul, norm_smul, ha, hn, inner_smul_left, inner_smul_right, ← hmdef]
    simp only [Real.norm_eq_abs, sq_abs, mul_one, conj_trivial]
    have h3 : (t₂ - t₁) * m = (t₁ + t₂) * σ := by linarith
    have h4 : (t₁ - t₂) ^ 2 + 2 * ((t₁ - t₂) * ((t₁ + t₂) * σ * m)) + ((t₁ + t₂) * σ) ^ 2 = (t₁ - t₂) ^ 2 * (1 - m ^ 2) := by rw [← h3]; ring
    rw [h4, mul_pow]
    have h5 : 0 < (t₁ - t₂) ^ 2 := by have : 0 < t₁ - t₂ := by linarith
                                      positivity
    refine mul_lt_mul_of_pos_left ?_ h5
    nlinarith
  · ext x
    simp only [Set.mem_inter_iff, Set.mem_setOf_eq, and_congr_right_iff]
    intro hx
    have G1 := g1 x hx; have G2 := g2 x hx
    rw [mem]
    set q := ⟪x, a⟫ / κ with hq
    have hqa : ⟪x, a⟫ = q * κ := by rw [hq, div_mul_cancel₀ _ hc.ne']
    constructor
    · intro hxq
      rw [hxq, sub_self, zero_add] at G1 G2
      have hxn : ⟪x, n⟫ = d := hx
      have hq0 : q ≠ 0 := by
        intro h
        rw [h, zero_pow two_ne_zero, pow_eq_zero_iff two_ne_zero, norm_eq_zero] at hxq
        rw [hxq, inner_zero_left] at hxn; linarith
      have near : ∀ t ρ : ℝ, 0 < ρ → ρ ^ 2 = (t * σ) ^ 2 → t * κ * d / q - t * m ≤ ρ := by
        intro t ρ hρ h
        have h1 : ⟪(t * κ / q) • x - t • a, n⟫ = t * κ * d / q - t * m := by rw [inner_sub_left, real_inner_smul_left, real_inner_smul_left, hxn]; ring
        rw [← h1]
        refine (le_abs_self _).trans ((abs_real_inner_le_norm _ _).trans ?_)
        rw [hn, mul_one]
        refine le_of_sq_le_sq ?_ hρ.le
        rw [norm_sub_sq_real, norm_smul, norm_smul, ha, inner_smul_left, inner_smul_right, hqa, h, mul_pow, hxq]
        simp only [Real.norm_eq_abs, mul_pow, sq_abs, conj_trivial]
        have : (t * κ / q) ^ 2 * q ^ 2 - 2 * (t * κ / q * (t * (q * κ))) + t ^ 2 * 1 ^ 2 = t ^ 2 * (1 - κ ^ 2) := by field_simp; ring
        rw [this, ← hsc]; apply le_of_eq; ring
      have n1 := near t₁ (t₁ * σ) (by positivity) rfl
      have n2 := near t₂ (-(t₂ * σ)) (by nlinarith) (by ring)
      have k1 : t₁ * κ / q ≤ 1 := by
        have : t₁ * κ / q * d ≤ 1 * d := by rw [div_mul_eq_mul_div]; linarith
        exact le_of_mul_le_mul_right this hd
      have k2 : t₂ * κ / q ≤ 1 := by
        have : t₂ * κ / q * d ≤ 1 * d := by rw [div_mul_eq_mul_div]; linarith
        exact le_of_mul_le_mul_right this hd
      have D1 : dist x (t₁ • a + (t₁ * σ) • n) = |q - t₁ * κ| := by
        rw [← abs_of_nonneg (dist_nonneg (x := x)), (sq_eq_sq_iff_abs_eq_abs _ _).1 G1]
      have D2 : dist x (t₂ • a + (-(t₂ * σ)) • n) = |q - t₂ * κ| := by
        rw [← abs_of_nonneg (dist_nonneg (x := x)), (sq_eq_sq_iff_abs_eq_abs _ _).1 G2]
      have hk2 : t₂ * κ < 0 := mul_neg_of_neg_of_pos q2 hc
      have hk1 : 0 < t₁ * κ := mul_pos q1 hc
      rw [D1, D2]
      rcases lt_or_gt_of_ne hq0 with hneg | hp
      · have : q ≤ t₂ * κ := by rwa [div_le_one_of_neg hneg] at k2
        rw [abs_of_nonpos (by linarith : q - t₁ * κ ≤ 0), abs_of_nonpos (by linarith : q - t₂ * κ ≤ 0), abs_of_pos (by linarith)]; ring
      · have : t₁ * κ ≤ q := by rwa [div_le_one hp] at k1
        rw [abs_of_nonneg (by linarith : 0 ≤ q - t₁ * κ), abs_of_nonneg (by linarith : 0 ≤ q - t₂ * κ), abs_of_neg (by linarith)]; ring
    · intro hsum
      set A := dist x (t₁ • a + (t₁ * σ) • n)
      set B := dist x (t₂ • a + (-(t₂ * σ)) • n)
      rcases abs_eq hS.le |>.1 hsum with h | h
      · have hdiff : A + B = -(2 * q - (t₁ + t₂) * κ) := by
          have : (A + B) * ((t₁ - t₂) * κ) = -(2 * q - (t₁ + t₂) * κ) * ((t₁ - t₂) * κ) := by rw [← h]; linear_combination G1 - G2 + (2 * q - (t₁ + t₂) * κ) * h
          exact mul_right_cancel₀ hS.ne' this
        have hA : A = -(q - t₁ * κ) := by linarith
        rw [hA] at G1; linarith
      · have hdiff : A + B = 2 * q - (t₁ + t₂) * κ := by
          have : (A + B) * ((t₁ - t₂) * κ) = (2 * q - (t₁ + t₂) * κ) * ((t₁ - t₂) * κ) := by linear_combination -(G1 - G2) + (A + B) * h
          exact mul_right_cancel₀ hS.ne' this
        have hA : A = q - t₁ * κ := by linarith
        rw [hA] at G1; linarith

/-- **Dandelin's theorem**, focus and directrix: let an inscribed sphere with the centre `t • a` touch a plane, which is not orthogonal to the axis, in `F`. The directrix is the line in which the plane meets the plane of the circle where the sphere touches the
cone (`contact_circle`). A point of the plane lies on the double cone if and only if the quotient of its distances from `F` and from the directrix is the eccentricity `sin β / cos α`, where `β` is the angle between the axis and the normal vector
of the plane. -/
theorem dandelin_directrix {a n : V} (ha : ‖a‖ = 1) (hn : ‖n‖ = 1) {α d t ρ : ℝ} (h0 : 0 < α) (h1 : α < Real.pi / 2) (hm : ⟪a, n⟫ ^ 2 < 1) (hρ : ρ ^ 2 = (t * Real.sin α) ^ 2)
    {F : V} (hF : F = t • a + ρ • n) (hFd : F ∈ Plane n d) {x : V} (hx : x ∈ Plane n d) :
    x ∈ DoubleCone a α ↔ dist x F = √(1 - ⟪a, n⟫ ^ 2) / Real.cos α * Metric.infDist x {y ∈ Plane n d | ⟪y, a⟫ = t * Real.cos α ^ 2} := by
  have hc : 0 < Real.cos α := Real.cos_pos_of_mem_Ioo ⟨by linarith, h1⟩
  have g := dist_focus ha hn hc hρ hF hFd hx
  rw [mem_doubleCone hc]
  set κ := Real.cos α
  set m := ⟪a, n⟫ with hmdef
  set q := ⟪x, a⟫ / κ with hq
  have hqa : ⟪x, a⟫ = q * κ := by rw [hq, div_mul_cancel₀ _ hc.ne']
  have hw : 0 < 1 - m ^ 2 := by linarith
  have hnn : ⟪n, n⟫ = 1 := by rw [real_inner_self_eq_norm_sq, hn]; norm_num
  have haa : ⟪a, a⟫ = 1 := by rw [real_inner_self_eq_norm_sq, ha]; norm_num
  have hna : ⟪n, a⟫ = m := real_inner_comm _ _
  have hxn : ⟪x, n⟫ = d := hx
  -- the projection of the axis to the plane
  let b := a - m • n
  have hbn : ⟪b, n⟫ = 0 := by simp only [b, inner_sub_left, real_inner_smul_left, hnn]; rw [← hmdef]; ring
  have hba : ⟪b, a⟫ = 1 - m ^ 2 := by simp only [b, inner_sub_left, real_inner_smul_left, haa, hna]; ring
  have hbb : ‖b‖ ^ 2 = 1 - m ^ 2 := by
    rw [← real_inner_self_eq_norm_sq]; nth_rw 2 [show b = a - m • n from rfl]
    rw [inner_sub_right, inner_smul_right, hbn, hba]; ring
  have hbn' : ‖b‖ = √(1 - m ^ 2) := by rw [← hbb, Real.sqrt_sq (norm_nonneg _)]
  have hb0 : 0 < ‖b‖ := by rw [hbn']; exact Real.sqrt_pos.2 hw
  have hdist : Metric.infDist x {y ∈ Plane n d | ⟪y, a⟫ = t * κ ^ 2} = |⟪x, a⟫ - t * κ ^ 2| / ‖b‖ := by
    let y := x - ((⟪x, a⟫ - t * κ ^ 2) / ‖b‖ ^ 2) • b
    have hy : y ∈ {y ∈ Plane n d | ⟪y, a⟫ = t * κ ^ 2} := by
      constructor
      · change ⟪y, n⟫ = d
        simp only [y, inner_sub_left, real_inner_smul_left, hbn, hxn]; ring
      · simp only [y, inner_sub_left, real_inner_smul_left, hba, hbb]
        rw [div_mul_cancel₀ _ hw.ne']; ring
    refine le_antisymm ((Metric.infDist_le_dist_of_mem hy).trans (le_of_eq ?_)) ((Metric.le_infDist ⟨y, hy⟩).2 fun z hz => ?_)
    · rw [dist_eq_norm, show x - y = ((⟪x, a⟫ - t * κ ^ 2) / ‖b‖ ^ 2) • b by simp only [y]; abel, norm_smul, Real.norm_eq_abs, abs_div, abs_of_pos (pow_pos hb0 2)]
      field_simp
    · have hzn : ⟪z, n⟫ = d := hz.1
      have h2 : ⟪x - z, b⟫ = ⟪x, a⟫ - t * κ ^ 2 := by
        simp only [b, inner_sub_right, inner_sub_left, inner_smul_right, hz.2, hxn, hzn]; ring
      rw [div_le_iff₀ hb0, ← h2, dist_eq_norm]; exact abs_real_inner_le_norm _ _
  rw [hdist, ← hbn', show ‖b‖ / κ * (|⟪x, a⟫ - t * κ ^ 2| / ‖b‖) = |⟪x, a⟫ - t * κ ^ 2| / κ by field_simp,
    hqa, show q * κ - t * κ ^ 2 = (q - t * κ) * κ by ring, abs_mul, abs_of_pos hc, mul_div_cancel_right₀ _ hc.ne',
    ← sq_eq_sq₀ dist_nonneg (abs_nonneg _), sq_abs, g]
  constructor <;> intro h <;> linarith

/-- **Dandelin's theorem**, parabola: if the plane is parallel to a generating line of the cone (`⟪a, n⟫ = sin α`), then it touches one inscribed sphere in a point `F`, and the section with the cone is the parabola with the focus `F`: the set of the
points of the plane that have the same distance from `F` and from a line `D` that does not contain `F`. -/
theorem dandelin_parabola {a n : V} (ha : ‖a‖ = 1) (hn : ‖n‖ = 1) {α d : ℝ} (h0 : 0 < α) (h1 : α < Real.pi / 2) (hd : 0 < d) (hm : ⟪a, n⟫ = Real.sin α) :
    ∃ (c F : V) (r τ : ℝ), Inscribed a α c r ∧ Touches c r n d F ∧ ⟪F, a⟫ ≠ τ ∧
      Plane n d ∩ DoubleCone a α = {x ∈ Plane n d | dist x F = Metric.infDist x {y ∈ Plane n d | ⟪y, a⟫ = τ}} := by
  have hs : 0 < Real.sin α := Real.sin_pos_of_pos_of_lt_pi h0 (by linarith [Real.pi_pos])
  have hc : 0 < Real.cos α := Real.cos_pos_of_mem_Ioo ⟨by linarith, h1⟩
  have hsc := Real.sin_sq_add_cos_sq α
  have hnn : ⟪n, n⟫ = 1 := by rw [real_inner_self_eq_norm_sq, hn]; norm_num
  have haa : ⟪a, a⟫ = 1 := by rw [real_inner_self_eq_norm_sq, ha]; norm_num
  obtain ⟨t, ht⟩ : ∃ t, t = d / (2 * Real.sin α) := ⟨_, rfl⟩
  have ht0 : 0 < t := ht ▸ by positivity
  have e : t * (2 * Real.sin α) = d := by rw [ht]; exact div_mul_cancel₀ _ (by positivity)
  have f : ⟪t • a + (t * Real.sin α) • n, n⟫ = d := by simp only [inner_add_left, real_inner_smul_left, hnn, hm]; linarith
  refine ⟨t • a, _, |t| * Real.sin α, t * Real.cos α ^ 2, inscribed ha hs hc ht0.ne', touches hn (by positivity) (by rw [mul_pow, mul_pow, sq_abs]) rfl f, ?_, ?_⟩
  · rw [inner_add_left, real_inner_smul_left, real_inner_smul_left, haa, real_inner_comm, hm]
    have : 0 < t * Real.sin α ^ 2 := by positivity
    intro h; nlinarith
  · ext x
    simp only [Set.mem_inter_iff, Set.mem_setOf_eq, and_congr_right_iff]
    intro hx
    have h2 : 1 - Real.sin α ^ 2 = Real.cos α ^ 2 := by linarith
    have := dandelin_directrix ha hn h0 h1 (by rw [hm]; nlinarith [pow_pos hc 2]) rfl rfl (show _ ∈ Plane n d from f) hx
    rw [hm, h2, Real.sqrt_sq hc.le, div_self hc.ne', one_mul] at this
    exact this

end Thousand.Dandelin
