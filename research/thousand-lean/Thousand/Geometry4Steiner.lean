import Thousand.Geometry4Compass

/-! # The Poncelet–Steiner theorem -/

namespace Thousand.Constructible

open Complex

/-! ### Constructions with the ruler in a coordinate grid -/

/-- A set of points of the coordinate plane that contains the four unit points of the axes and the origin, and that contains with four points the intersection of the lines through them. -/
structure Grid (P : ℝ → ℝ → Prop) : Prop where
  o : P 0 0
  e : P 1 0
  w : P (-1) 0
  n : P 0 1
  s : P 0 (-1)
  inter : ∀ {a b a' b' c d c' d' x y : ℝ}, P a b → P a' b' → P c d → P c' d' → (a' - a) * (d' - d) - (b' - b) * (c' - c) ≠ 0 →
    (a' - a) * (y - b) = (b' - b) * (x - a) → (c' - c) * (y - d) = (d' - d) * (x - c) → P x y

namespace Grid

variable {P : ℝ → ℝ → Prop} (G : Grid P)
include G

theorem swap : Grid fun x y => P y x :=
  ⟨G.o, G.n, G.s, G.e, G.w, fun h1 h2 h3 h4 hD e1 e2 => G.inter h1 h2 h3 h4 (fun h => hD (by linarith)) e1.symm e2.symm⟩

theorem flip : Grid fun x y => P x (-y) :=
  ⟨by simpa using G.o, by simpa using G.e, by simpa using G.w, G.s, by simpa using G.n, fun h1 h2 h3 h4 hD e1 e2 =>
    G.inter h1 h2 h3 h4 (fun h => hD (by linarith)) (by linarith) (by linarith)⟩

theorem refl_gen {a b : ℝ} (h : P a b) (ha : a ≠ 0) (h1 : 1 + a ≠ 0) (h2 : 1 - a ≠ 0) (hb : b ≠ 0) : P (-a) b := by
  have x1 : P 0 (b / (1 + a)) := G.inter G.w h G.n G.s (by intro h; apply h1; linarith) (by field_simp; ring) (by ring)
  have x2 : P 0 (b / (1 - a)) := G.inter G.e h G.n G.s (by intro h; apply h2; linarith) (by field_simp; ring) (by ring)
  refine G.inter G.w x2 G.e x1 ?_ (by field_simp; ring) (by field_simp; ring)
  have : (0 - -1) * (b / (1 + a) - 0) - (b / (1 - a) - 0) * (0 - 1) = 2 * b / ((1 + a) * (1 - a)) := by field_simp; ring
  rw [this]; exact div_ne_zero (mul_ne_zero two_ne_zero hb) (mul_ne_zero h1 h2)

theorem neg_axis {a : ℝ} (h : P a 0) : P (-a) 0 := by
  by_cases ha : a = 0
  · subst ha; simpa using h
  by_cases h1 : 1 + a = 0
  · rw [show -a = 1 by linarith]; exact G.e
  by_cases h2 : 1 - a = 0
  · rw [show -a = -1 by linarith]; exact G.w
  by_cases h3 : 1 + 3 * a = 0
  · have ha3 : a = -1 / 3 := by linarith
    subst ha3
    have x1 : P (-1 / 2) (-1 / 2) := G.inter h G.n G.w G.s (by norm_num) (by norm_num) (by norm_num)
    have x2 := G.refl_gen x1 (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    exact G.inter G.n x2 G.w G.e (by norm_num) (by norm_num) (by norm_num)
  have x1 : P (2 * a / (1 + a)) ((a - 1) / (1 + a)) := by
    refine G.inter h G.n G.e G.s (fun h => h1 (by linarith)) ?_ ?_ <;> field_simp <;> ring
  have x2 := G.refl_gen x1 (div_ne_zero (mul_ne_zero two_ne_zero ha) h1)
    (by rw [show 1 + 2 * a / (1 + a) = (1 + 3 * a) / (1 + a) by field_simp; ring]; exact div_ne_zero h3 h1)
    (by rw [show 1 - 2 * a / (1 + a) = (1 - a) / (1 + a) by field_simp; ring]; exact div_ne_zero h2 h1)
    (div_ne_zero (fun h => h2 (by linarith)) h1)
  refine G.inter G.n x2 G.w G.e ?_ (by field_simp; ring) (by ring)
  rw [show (-(2 * a / (1 + a)) - 0) * (0 - 0) - ((a - 1) / (1 + a) - 1) * (1 - -1) = 4 / (1 + a) by field_simp; ring]
  exact div_ne_zero four_ne_zero h1

theorem refl_one {a : ℝ} (h : P a 1) : P (-a) 1 := by
  by_cases ha : a = 0
  · subst ha; simpa using h
  have x1 : P (-(a / 2)) 0 := G.neg_axis (G.inter G.s h G.w G.e (by norm_num) (by ring) (by ring))
  by_cases hs : (1 + a) * (2 + a) = 0
  · have h1 : 1 - a ≠ 0 := by rcases mul_eq_zero.1 hs with h | h <;> intro h' <;> linarith
    have z : P 0 (1 / (1 - a)) := G.inter G.e h G.n G.s (fun h => h1 (by linarith)) (by field_simp; ring) (by ring)
    refine G.inter G.s x1 G.w z ?_ (by ring) (by field_simp; ring)
    rw [show (-(a / 2) - 0) * (1 / (1 - a) - 0) - (0 - -1) * (0 - -1) = (a - 2) / (2 * (1 - a)) by field_simp; ring]
    exact div_ne_zero (by rcases mul_eq_zero.1 hs with h | h <;> intro h' <;> linarith) (mul_ne_zero two_ne_zero h1)
  · obtain ⟨h1, h2⟩ := mul_ne_zero_iff.1 hs
    have z : P 0 (1 / (1 + a)) := G.inter G.w h G.n G.s (fun h => h1 (by linarith)) (by field_simp; ring) (by ring)
    refine G.inter G.s x1 G.e z ?_ (by ring) (by field_simp; ring)
    rw [show (-(a / 2) - 0) * (1 / (1 + a) - 0) - (0 - -1) * (0 - 1) = (2 + a) / (2 * (1 + a)) by field_simp; ring]
    exact div_ne_zero h2 (mul_ne_zero two_ne_zero h1)

theorem refl {a b : ℝ} (h : P a b) : P (-a) b := by
  by_cases ha : a = 0
  · subst ha; simpa using h
  by_cases h1 : 1 - b = 0
  · rw [show b = 1 by linarith] at h ⊢; exact G.refl_one h
  by_cases h2 : 1 + b = 0
  · rw [show b = -1 by linarith] at h ⊢; exact G.flip.refl_one h
  have p1 : P (-(a / (1 - b))) 0 := G.neg_axis (G.inter G.n h G.w G.e (fun h => h1 (by linarith)) (by field_simp; ring) (by ring))
  have p2 : P (-(a / (1 + b))) 0 := G.neg_axis (G.inter G.s h G.w G.e (fun h => h2 (by linarith)) (by field_simp; ring) (by ring))
  refine G.inter G.n p1 G.s p2 ?_ (by field_simp; ring) (by field_simp; ring)
  rw [show (-(a / (1 - b)) - 0) * (0 - -1) - (0 - 1) * (-(a / (1 + b)) - 0) = -(2 * a) / ((1 - b) * (1 + b)) by field_simp; ring]
  exact div_ne_zero (neg_ne_zero.2 (mul_ne_zero two_ne_zero ha)) (mul_ne_zero h1 h2)

theorem proj_y {a b : ℝ} (h : P a b) : P 0 b := by
  by_cases ha : a = 0
  · subst ha; exact h
  · exact G.inter h (G.refl h) G.s G.n (fun h => ha (by linarith)) (by ring) (by ring)

theorem proj_x {a b : ℝ} (h : P a b) : P a 0 := G.swap.proj_y h

theorem cross {a c : ℝ} (ha : P a 0) (hc : P c 0) (ha0 : a ≠ 0) (hc0 : c ≠ 0) (h : a + c ≠ 0) : P (2 * a * c / (a + c)) ((a - c) / (a + c)) := by
  refine G.inter ha G.n hc G.s (fun h' => h (by linarith)) ?_ ?_ <;> field_simp <;> ring

theorem inv_axis {a : ℝ} (ha : P a 0) : P a⁻¹ 0 := by
  by_cases h0 : a = 0
  · subst h0; simpa using ha
  by_cases h1 : a + 1 = 0
  · rw [show a = -1 by linarith]; simpa using G.w
  by_cases h2 : a - 1 = 0
  · rw [show a = 1 by linarith]; simpa using G.e
  have hw := G.proj_y (G.cross ha G.e h0 one_ne_zero h1)
  have e1 : (a - 1) / (a + 1) + 1 = 2 * a / (a + 1) := by field_simp; ring
  have h3 := G.swap.proj_y (G.swap.cross hw G.n (div_ne_zero h2 h1) one_ne_zero (by rw [e1]; exact div_ne_zero (mul_ne_zero two_ne_zero h0) h1))
  have h4 := G.neg_axis h3
  rwa [show -(((a - 1) / (a + 1) - 1) / ((a - 1) / (a + 1) + 1)) = a⁻¹ by rw [e1]; field_simp; ring] at h4

theorem mean {s t : ℝ} (hs : P s 0) (ht : P t 0) (h0 : s ≠ 0) (h1 : t ≠ 0) (h : s + t ≠ 0) : P ((s + t) / 2) 0 := by
  have e : s⁻¹ + t⁻¹ = (s + t) / (s * t) := by field_simp; ring
  have := G.inv_axis (G.proj_x (G.cross (G.inv_axis hs) (G.inv_axis ht) (inv_ne_zero h0) (inv_ne_zero h1) (by rw [e]; exact div_ne_zero h (mul_ne_zero h0 h1))))
  rwa [e, show (2 * s⁻¹ * t⁻¹ / ((s + t) / (s * t)))⁻¹ = (s + t) / 2 by field_simp] at this

theorem half_gen {s : ℝ} (hs : P s 0) (h0 : s ≠ 0) (h1 : s + 1 ≠ 0) (h2 : s - 1 ≠ 0) : P (s / 2) 0 := by
  have a := G.mean hs G.e h0 one_ne_zero h1
  have b := G.mean hs G.w h0 (by norm_num) h2
  have := G.mean a b (div_ne_zero h1 two_ne_zero) (div_ne_zero h2 two_ne_zero) (by intro h; apply h0; linarith)
  rwa [show ((s + 1) / 2 + (s + -1) / 2) / 2 = s / 2 by ring] at this

variable {g : ℝ} (hg : P g 0) (g0 : g ≠ 0) (g1 : g + 1 ≠ 0) (g2 : g - 1 ≠ 0)
include hg g0 g1 g2

theorem half_one : P (1 / 2) 0 := by
  have a := G.mean hg G.e g0 one_ne_zero g1
  have b := G.neg_axis (G.mean hg G.w g0 (by norm_num) g2)
  have := G.mean a b (div_ne_zero g1 two_ne_zero) (neg_ne_zero.2 (div_ne_zero g2 two_ne_zero)) (by intro h; linarith)
  rwa [show ((g + 1) / 2 + -((g + -1) / 2)) / 2 = 1 / 2 by ring] at this

theorem half {s : ℝ} (hs : P s 0) : P (s / 2) 0 := by
  by_cases h0 : s = 0
  · subst h0; simpa using hs
  by_cases h1 : s + 1 = 0
  · rw [show s / 2 = -(1 / 2) by linarith]; exact G.neg_axis (G.half_one hg g0 g1 g2)
  by_cases h2 : s - 1 = 0
  · rw [show s / 2 = 1 / 2 by linarith]; exact G.half_one hg g0 g1 g2
  exact G.half_gen hs h0 h1 h2

theorem add {s t : ℝ} (hs : P s 0) (ht : P t 0) : P (s + t) 0 := by
  by_cases h0 : s = 0
  · subst h0; simpa using ht
  by_cases h1 : t = 0
  · subst h1; simpa using hs
  by_cases h2 : s + t = 0
  · rw [h2]; exact G.o
  have := G.inv_axis (G.half hg g0 g1 g2 (G.inv_axis (G.mean hs ht h0 h1 h2)))
  rwa [show (((s + t) / 2)⁻¹ / 2)⁻¹ = s + t by field_simp] at this

/-- The abscissas of the points form a field. -/
def field : Subfield ℝ where
  carrier := {x | P x 0}
  mul_mem' := fun ha hb => mul_closed (A := fun x => P x 0) G.e (fun _ h => G.neg_axis h) (fun _ _ h h' => G.add hg g0 g1 g2 h h') (fun _ h => G.inv_axis h) ha hb
  one_mem' := G.e
  add_mem' := fun ha hb => G.add hg g0 g1 g2 ha hb
  zero_mem' := G.o
  neg_mem' := fun ha => G.neg_axis ha
  inv_mem' := fun _ ha => G.inv_axis ha

omit g0 g1 g2 hg in
theorem axis_swap {z : ℝ} (hz : P z 0) (add : ∀ {s t : ℝ}, P s 0 → P t 0 → P (s + t) 0) : P 0 z := by
  by_cases h1 : 1 - z = 0
  · rw [show z = 1 by linarith]; exact G.n
  by_cases h2 : 1 + z = 0
  · rw [show z = -1 by linarith]; exact G.s
  have ha : P ((1 + z) / (1 - z)) 0 := mul_closed (A := fun x => P x 0) G.e (fun _ h => G.neg_axis h) (fun _ _ h h' => add h h') (fun _ h => G.inv_axis h)
    (add G.e hz) (G.inv_axis (by have := add G.e (G.neg_axis hz); rwa [← sub_eq_add_neg] at this))
  have e : (1 + z) / (1 - z) + 1 = 2 / (1 - z) := by field_simp; ring
  have := G.proj_y (G.cross ha G.e (div_ne_zero h2 h1) one_ne_zero (by rw [e]; exact div_ne_zero two_ne_zero h1))
  rwa [show ((1 + z) / (1 - z) - 1) / ((1 + z) / (1 - z) + 1) = z by rw [e]; field_simp; ring] at this

/-- The points of the grid are the points with coordinates in the field. -/
theorem iff_field {a b : ℝ} : P a b ↔ a ∈ G.field hg g0 g1 g2 ∧ b ∈ G.field hg g0 g1 g2 := by
  have hh : P 0 (1 / 2) := G.axis_swap (G.half_one hg g0 g1 g2) (G.add hg g0 g1 g2)
  have addy : ∀ {s t : ℝ}, P 0 s → P 0 t → P 0 (s + t) := fun h h' => G.swap.add hh (by norm_num) (by norm_num) (by norm_num) h h'
  constructor
  · intro h; exact ⟨G.proj_x h, G.swap.axis_swap (G.proj_y h) addy⟩
  · rintro ⟨ha, hb⟩
    have ha' : P a 0 := ha
    have hb' : P 0 b := G.axis_swap hb (G.add hg g0 g1 g2)
    by_cases h0 : a = 0
    · subst h0; exact hb'
    by_cases h1 : b = 0
    · subst h1; exact ha'
    have a2 := G.add hg g0 g1 g2 ha' ha'
    have a3 := G.half hg g0 g1 g2 (G.add hg g0 g1 g2 a2 ha')
    have b2 := addy hb' hb'
    have b3 := addy b2 hb'
    refine G.inter a2 b2 a3 b3 ?_ (by ring) (by ring)
    rw [show (0 - (a + a)) * (b + b + b - 0) - (b + b - 0) * (0 - (a + a + a) / 2) = -3 * (a * b) by ring]
    exact mul_ne_zero (by norm_num) (mul_ne_zero h0 h1)

end Grid

/-! ### The Poncelet–Steiner theorem -/

/-- The points that can be constructed from the set `S` with the straightedge alone if one circle, with the centre `o` and the radius `r`, is drawn in the plane. In every step one intersects two different lines
through constructed points, or such a line with the given circle; or one chooses an auxiliary point `q` anywhere in a region `U` of the plane (an open set), where the constructed point `p` must not depend on
the choice. -/
inductive SteinerConstr (o : ℂ) (r : ℝ) : Set ℂ → ℂ → Prop
  | given {S : Set ℂ} {p : ℂ} : p ∈ S → SteinerConstr o r S p
  | line_line {S : Set ℂ} {a b c d p : ℂ} : SteinerConstr o r S a → SteinerConstr o r S b → SteinerConstr o r S c → SteinerConstr o r S d → a ≠ b → c ≠ d →
      line[ℝ, a, b] ≠ line[ℝ, c, d] → p ∈ line[ℝ, a, b] → p ∈ line[ℝ, c, d] → SteinerConstr o r S p
  | line_circle {S : Set ℂ} {a b p : ℂ} : SteinerConstr o r S a → SteinerConstr o r S b → a ≠ b → p ∈ line[ℝ, a, b] → dist p o = r → SteinerConstr o r S p
  | choose {S U : Set ℂ} {p : ℂ} : IsOpen U → U.Nonempty → (∀ q ∈ U, SteinerConstr o r (insert q S) p) → SteinerConstr o r S p

/-- The cross product. -/
def crs (z w : ℂ) : ℝ := z.re * w.im - z.im * w.re

theorem mem_line_of_crs {a b p : ℂ} (hab : a ≠ b) (h : crs (b - a) (p - a) = 0) : p ∈ line[ℝ, a, b] := by
  rw [mem_line]
  simp only [crs, sub_re, sub_im] at h
  by_cases h1 : b.re - a.re = 0
  · have h2 : b.im - a.im ≠ 0 := fun h2 => hab (Complex.ext (by linarith) (by linarith))
    obtain ⟨t, ht⟩ : ∃ t, t = (p.im - a.im) / (b.im - a.im) := ⟨_, rfl⟩
    rw [eq_div_iff h2] at ht
    have h3 : (b.im - a.im) * (p.re - a.re) = 0 := by rw [h1] at h; linarith
    have h4 := (mul_eq_zero.1 h3).resolve_left h2
    refine ⟨t, Complex.ext ?_ ?_⟩
    · simp [h1]; linarith
    · simp; linarith
  · obtain ⟨t, ht⟩ : ∃ t, t = (p.re - a.re) / (b.re - a.re) := ⟨_, rfl⟩
    rw [eq_div_iff h1] at ht
    refine ⟨t, Complex.ext ?_ ?_⟩
    · simp; linarith
    · simp
      refine mul_left_cancel₀ h1 ?_
      linear_combination h - (b.im - a.im) * ht

theorem crs_of_mem_line {a b p q : ℂ} (hp : p ∈ line[ℝ, a, b]) (hq : q ∈ line[ℝ, a, b]) : crs (b - a) (q - p) = 0 := by
  obtain ⟨t, rfl⟩ := mem_line.1 hp
  obtain ⟨s, rfl⟩ := mem_line.1 hq
  simp [crs]; ring

section Steiner

variable {o : ℂ} {r : ℝ} {S : Set ℂ}

theorem SteinerConstr.inter {a b c d p : ℂ} (ha : SteinerConstr o r S a) (hb : SteinerConstr o r S b) (hc : SteinerConstr o r S c) (hd : SteinerConstr o r S d)
    (hD : crs (b - a) (d - c) ≠ 0) (h1 : crs (b - a) (p - a) = 0) (h2 : crs (d - c) (p - c) = 0) : SteinerConstr o r S p := by
  have hab : a ≠ b := by rintro rfl; exact hD (by simp [crs])
  have hcd : c ≠ d := by rintro rfl; exact hD (by simp [crs])
  refine .line_line ha hb hc hd hab hcd (fun h => hD ?_) (mem_line_of_crs hab h1) (mem_line_of_crs hcd h2)
  exact crs_of_mem_line (h ▸ left_mem_affineSpan_pair ℝ c d) (h ▸ right_mem_affineSpan_pair ℝ c d)

/-- The constructed points in the coordinates with the origin `o` and the basis `r e`, `r f`, where `e` and `f` belong to constructed points of the circle. -/
theorem grid (hr : 0 < r) (ho : SteinerConstr o r S o) {e f : ℂ} (he : ‖e‖ = 1) (hf : ‖f‖ = 1) (hef : crs e f ≠ 0) (h1 : SteinerConstr o r S (o + r * e))
    (h2 : SteinerConstr o r S (o + r * f)) : Grid fun x y => SteinerConstr o r S (o + r * (x * e + y * f)) := by
  have hr0 : (r : ℂ) ≠ 0 := by exact_mod_cast hr.ne'
  have neg : ∀ e : ℂ, ‖e‖ = 1 → SteinerConstr o r S (o + r * e) → SteinerConstr o r S (o + r * (-e)) := by
    intro e he h
    have he0 : e ≠ 0 := by rintro rfl; simp at he
    refine .line_circle ho h (fun h => mul_ne_zero hr0 he0 (by linear_combination -h)) (mem_line.2 ⟨-1, by push_cast; ring⟩) ?_
    rw [dist_eq_norm, add_sub_cancel_left, norm_mul, norm_neg, he, mul_one, norm_real, Real.norm_of_nonneg hr.le]
  have hc : ∀ a b c d a' b' c' d' : ℝ, crs (o + r * (a * e + b * f) - (o + r * (a' * e + b' * f))) (o + r * (c * e + d * f) - (o + r * (c' * e + d' * f))) =
      r ^ 2 * crs e f * ((a - a') * (d - d') - (b - b') * (c - c')) := by
    intros; simp [crs]; ring
  have hk : r ^ 2 * crs e f ≠ 0 := mul_ne_zero (pow_ne_zero 2 hr.ne') hef
  refine ⟨by simpa using ho, by simpa using h1, by simpa using neg e he h1, by simpa using h2, by simpa using neg f hf h2, ?_⟩
  intro a b a' b' c d c' d' x y pa pb pc pd hD e1 e2
  refine pa.inter pb pc pd ?_ ?_ ?_
  · rw [hc]; exact mul_ne_zero hk hD
  · rw [hc, show (a' - a) * (y - b) - (b' - b) * (x - a) = 0 by linarith, mul_zero]
  · rw [hc, show (c' - c) * (y - d) - (d' - d) * (x - c) = 0 by linarith, mul_zero]

/-- A constructed point, different from the centre, gives the points of the circle on the line to the centre. -/
theorem SteinerConstr.normalize (hr : 0 < r) (ho : SteinerConstr o r S o) {z : ℂ} (hz : z ≠ 0) (h : SteinerConstr o r S (o + z)) {e : ℂ} (he : ‖e‖ = 1) {t : ℝ}
    (ht : e = t * z) : SteinerConstr o r S (o + r * e) := by
  refine .line_circle ho h (fun h => hz (by linear_combination -h)) (mem_line.2 ⟨r * t, by rw [ht]; push_cast; ring⟩) ?_
  rw [dist_eq_norm, add_sub_cancel_left, norm_mul, he, mul_one, norm_real, Real.norm_of_nonneg hr.le]

/-- The theorem in the case that there are two points that form a triangle with the centre, and one of them is not on the circle. -/
theorem poncelet_steiner_aux (hr : 0 < r) (ho : o ∈ S) {x q : ℂ} (hx : o + x ∈ S) (hq : o + q ∈ S) (hxq : crs x q ≠ 0) (hqr : ‖q‖ ≠ r) {p : ℂ} (hp : Constr S p) :
    SteinerConstr o r S p := by
  have ho' : SteinerConstr o r S o := .given ho
  have hr0 : (r : ℂ) ≠ 0 := by exact_mod_cast hr.ne'
  have x0 : x ≠ 0 := by rintro rfl; simp [crs] at hxq
  have q0 : q ≠ 0 := by rintro rfl; simp [crs] at hxq
  have nx : 0 < ‖x‖ := norm_pos_iff.2 x0
  have nq : 0 < ‖q‖ := norm_pos_iff.2 q0
  have unit : ∀ z : ℂ, z ≠ 0 → ‖((‖z‖⁻¹ : ℝ) : ℂ) * z‖ = 1 := fun z hz => by
    rw [norm_mul, norm_real, norm_inv, norm_norm]; exact inv_mul_cancel₀ (norm_ne_zero_iff.2 hz)
  -- the first grid: the directions of the two points
  let u : ℂ := ((‖x‖⁻¹ : ℝ) : ℂ) * x
  let v : ℂ := ((‖q‖⁻¹ : ℝ) : ℂ) * q
  have hu : ‖u‖ = 1 := unit x x0
  have hv : ‖v‖ = 1 := unit q q0
  have huv : crs v u ≠ 0 := by
    have : crs v u = -(‖x‖⁻¹ * ‖q‖⁻¹ * crs x q) := by simp [u, v, crs]; ring
    rw [this]; exact neg_ne_zero.2 (mul_ne_zero (mul_ne_zero (inv_ne_zero nx.ne') (inv_ne_zero nq.ne')) hxq)
  have G := grid hr ho' hv hu huv (SteinerConstr.normalize hr ho' q0 (.given hq) hv rfl) (SteinerConstr.normalize hr ho' x0 (.given hx) hu rfl)
  have hg : SteinerConstr o r S (o + r * (((‖q‖ / r : ℝ) : ℂ) * v + ((0 : ℝ) : ℂ) * u)) := by
    have : (r : ℂ) * (((‖q‖ / r : ℝ) : ℂ) * v + ((0 : ℝ) : ℂ) * u) = q := by
      have : (‖q‖ : ℂ) ≠ 0 := by exact_mod_cast nq.ne'
      simp only [v]; push_cast; field_simp; ring
    rw [this]; exact .given hq
  have hgp : 0 < ‖q‖ / r := div_pos nq hr
  have hg2 : ‖q‖ / r - 1 ≠ 0 := by rw [sub_ne_zero, ne_eq, div_eq_one_iff_eq hr.ne']; exact hqr
  have key := fun a b => G.iff_field hg hgp.ne' (by linarith) hg2 (a := a) (b := b)
  set F := G.field hg hgp.ne' (by linarith) hg2
  -- two perpendicular directions
  have cuv : crs v u = v.re * u.im - v.im * u.re := rfl
  have su : u.re ^ 2 + u.im ^ 2 = 1 := by have := normSq_eq_norm_sq u; rw [hu, normSq_apply] at this; linarith
  have sv : v.re ^ 2 + v.im ^ 2 = 1 := by have := normSq_eq_norm_sq v; rw [hv, normSq_apply] at this; linarith
  have hs0 : v + u ≠ 0 := by
    intro h
    have h1 := congrArg re h; have h2 := congrArg im h
    simp only [add_re, add_im, zero_re, zero_im] at h1 h2
    exact huv (by rw [cuv, show u.im = -v.im by linarith, show u.re = -v.re by linarith]; ring)
  have hd0 : v - u ≠ 0 := by
    intro h
    exact huv (by rw [sub_eq_zero.1 h]; simp [crs]; ring)
  let m := ‖v + u‖⁻¹
  have hm : m ≠ 0 := inv_ne_zero (norm_ne_zero_iff.2 hs0)
  let e : ℂ := (m : ℂ) * (v + u)
  have he : ‖e‖ = 1 := unit _ hs0
  have hIe : ‖I * e‖ = 1 := by rw [norm_mul, norm_I, he, mul_one]
  have r1 : (1 : ℝ) ∈ F := F.one_mem
  have P1 : SteinerConstr o r S (o + r * (v + u)) := by simpa using (key 1 1).2 ⟨r1, r1⟩
  have P2 : SteinerConstr o r S (o + r * (v - u)) := by simpa [sub_eq_add_neg] using (key 1 (-1)).2 ⟨r1, F.neg_mem r1⟩
  have E1 : SteinerConstr o r S (o + r * e) :=
    SteinerConstr.normalize hr ho' (mul_ne_zero hr0 hs0) P1 he (t := m / r) (by simp only [e]; push_cast; field_simp)
  have E2 : SteinerConstr o r S (o + r * (I * e)) := by
    have h2 : (v - u) * ((v.re + u.re) ^ 2 + (v.im + u.im) ^ 2 : ℝ) = -2 * crs v u * (I * (v + u)) := by
      obtain ⟨N, hN⟩ : ∃ N, N = (v.re + u.re) ^ 2 + (v.im + u.im) ^ 2 := ⟨_, rfl⟩
      rw [← hN]
      apply Complex.ext
      · simp [crs]; rw [hN]; linear_combination (v.re - u.re) * (su + sv) + 2 * (u.re * sv - v.re * su)
      · simp [crs]; rw [hN]; linear_combination (v.im - u.im) * (su + sv) + 2 * (u.im * sv - v.im * su)
    have hc0 : ((-2 * crs v u : ℝ) : ℂ) ≠ 0 := by exact_mod_cast mul_ne_zero (by norm_num) huv
    refine SteinerConstr.normalize hr ho' (mul_ne_zero hr0 hd0) P2 hIe (t := m / r * (((v.re + u.re) ^ 2 + (v.im + u.im) ^ 2) / (-2 * crs v u))) ?_
    have h3 : I * (v + u) = (v - u) * ((v.re + u.re) ^ 2 + (v.im + u.im) ^ 2 : ℝ) / ((-2 * crs v u : ℝ) : ℂ) := by rw [eq_div_iff hc0, h2]; push_cast; ring
    rw [show I * e = m * (I * (v + u)) by simp only [e]; ring, h3]
    push_cast at hc0 ⊢; field_simp
  -- the second grid
  have hcross : crs e (I * e) ≠ 0 := by
    have : crs e (I * e) = ‖e‖ ^ 2 := by rw [← normSq_eq_norm_sq, normSq_apply]; simp [crs]
    rw [this, he]; norm_num
  have G2 := grid hr ho' he hIe hcross E1 E2
  have hhalf : SteinerConstr o r S (o + r * (((1 / 2 : ℝ) : ℂ) * e + ((0 : ℝ) : ℂ) * (I * e))) := by
    have h1 : m ∈ F := ((key m m).1 (by rwa [← mul_add])).1
    have h2 : m / 2 ∈ F := by rw [div_eq_mul_inv, ← one_add_one_eq_two]; exact F.mul_mem h1 (F.inv_mem (F.add_mem r1 r1))
    have h3 := (key _ _).2 ⟨h2, h2⟩
    have h4 : ((m / 2 : ℝ) : ℂ) * v + ((m / 2 : ℝ) : ℂ) * u = ((1 / 2 : ℝ) : ℂ) * e + ((0 : ℝ) : ℂ) * (I * e) := by simp only [e]; push_cast; ring
    rwa [h4] at h3
  have key2 := fun a b => G2.iff_field hhalf (by norm_num) (by norm_num) (by norm_num) (a := a) (b := b)
  set F2 := G2.field hhalf (by norm_num) (by norm_num) (by norm_num)
  have hF2 : ∀ x, x ^ 2 ∈ F2 → x ∈ F2 := by
    intro x hx
    have o1 : (1 : ℝ) ∈ F2 := F2.one_mem
    have hpos : 0 < x ^ 2 + 1 := by positivity
    have c1 : (x ^ 2 - 1) / (x ^ 2 + 1) ∈ F2 := F2.div_mem (F2.sub_mem hx o1) (F2.add_mem hx o1)
    have A := (key2 0 _).2 ⟨F2.zero_mem, c1⟩
    have B := (key2 1 _).2 ⟨o1, c1⟩
    have e0 : e ≠ 0 := by intro h; rw [h, norm_zero] at he; exact zero_ne_one he
    have C : SteinerConstr o r S (o + r * (((2 * x / (x ^ 2 + 1) : ℝ) : ℂ) * e + (((x ^ 2 - 1) / (x ^ 2 + 1) : ℝ) : ℂ) * (I * e))) := by
      refine .line_circle A B (fun h => mul_ne_zero hr0 e0 (by push_cast at h; linear_combination -h)) (mem_line.2 ⟨2 * x / (x ^ 2 + 1), by push_cast; ring⟩) ?_
      have h1 : ‖(⟨2 * x / (x ^ 2 + 1), (x ^ 2 - 1) / (x ^ 2 + 1)⟩ : ℂ)‖ = 1 := by
        rw [← sq_eq_sq₀ (norm_nonneg _) zero_le_one, ← normSq_eq_norm_sq, normSq_apply]
        simp only; field_simp; ring
      have h2 : ((2 * x / (x ^ 2 + 1) : ℝ) : ℂ) * e + (((x ^ 2 - 1) / (x ^ 2 + 1) : ℝ) : ℂ) * (I * e) = ⟨2 * x / (x ^ 2 + 1), (x ^ 2 - 1) / (x ^ 2 + 1)⟩ * e := by
        rw [Complex.mk_eq_add_mul_I]; ring
      rw [dist_eq_norm, add_sub_cancel_left, h2, norm_mul, norm_mul, h1, he, one_mul, mul_one, norm_real, Real.norm_of_nonneg hr.le]
    have h1 := ((key2 _ _).1 C).1
    have h2 := F2.mul_mem h1 (F2.div_mem (F2.add_mem hx o1) (F2.add_mem o1 o1))
    rwa [show 2 * x / (x ^ 2 + 1) * ((x ^ 2 + 1) / (1 + 1)) = x by field_simp; ring] at h2
  -- all constructible points have coordinates in the second field
  have e0 : e ≠ 0 := by intro h; rw [h, norm_zero] at he; exact zero_ne_one he
  have hk : ((r : ℂ) * e)⁻¹ ≠ 0 := inv_ne_zero (mul_ne_zero hr0 e0)
  have back : ∀ z : ℂ, SteinerConstr o r S z ↔ ((z - o) * ((r : ℂ) * e)⁻¹).re ∈ F2 ∧ ((z - o) * ((r : ℂ) * e)⁻¹).im ∈ F2 := by
    intro z
    rw [← key2]
    set w := (z - o) * ((r : ℂ) * e)⁻¹ with hw
    have : o + r * ((w.re : ℂ) * e + (w.im : ℂ) * (I * e)) = z := by
      have h1 : (w.re : ℂ) * e + (w.im : ℂ) * (I * e) = w * e := by nth_rw 3 [← re_add_im w]; ring
      rw [h1, hw]; field_simp; ring
    rw [this]
  rw [back]
  refine (hp.map o _ hk).coord_mem hF2 ?_
  rintro _ ⟨s, hs, rfl⟩
  exact (back s).1 (.given hs)

end Steiner

/-- Q1186134, **Poncelet–Steiner theorem**: let one circle with its centre `o` be given. Then every point that can be constructed from given points with compass and straightedge can be constructed from them with the straightedge alone. -/
theorem poncelet_steiner {o : ℂ} {r : ℝ} (hr : 0 < r) {S : Set ℂ} (ho : o ∈ S) {p : ℂ} (hp : Constr S p) : SteinerConstr o r S p := by
  by_cases hS : S.Subsingleton
  · exact .given (hp.subsingleton hS)
  obtain ⟨y, hy, hyo⟩ : ∃ y ∈ S, y ≠ o := by
    by_contra h
    push Not at h
    exact hS fun a ha b hb => (h a ha).trans (h b hb).symm
  let x := y - o
  have hx0 : x ≠ 0 := sub_ne_zero.2 hyo
  refine .choose (U := {q | crs x (q - o) ≠ 0 ∧ ‖q - o‖ ≠ r}) ?_ ?_ fun q hq => ?_
  · refine IsOpen.inter (isOpen_ne_fun ?_ continuous_const) (isOpen_ne_fun (by fun_prop) continuous_const)
    unfold crs; fun_prop
  · have hxp : 0 < ‖x‖ := norm_pos_iff.2 hx0
    refine ⟨o + ((2 * r / ‖x‖ : ℝ) : ℂ) * (I * x), ?_, ?_⟩
    · have : crs x (o + ((2 * r / ‖x‖ : ℝ) : ℂ) * (I * x) - o) = 2 * r / ‖x‖ * ‖x‖ ^ 2 := by
        rw [← normSq_eq_norm_sq, normSq_apply, add_sub_cancel_left]; simp [crs]; ring
      rw [this]; positivity
    · rw [add_sub_cancel_left, norm_mul, norm_mul, norm_I, one_mul, norm_real, Real.norm_of_nonneg (by positivity), div_mul_cancel₀ _ hxp.ne']
      intro h; linarith
  · have hsub : S ⊆ insert q S := Set.subset_insert _ _
    have mono : Constr (insert q S) p := by
      induction hp with
      | given h => exact .given (hsub h)
      | line_line _ _ _ _ h1 h2 h3 h4 h5 ia ib ic id => exact .line_line ia ib ic id h1 h2 h3 h4 h5
      | line_circle _ _ _ _ _ h1 h2 h3 ia ib ic id ie => exact .line_circle ia ib ic id ie h1 h2 h3
      | circle_circle _ _ _ _ _ _ h1 h2 h3 ia ib ic id ie ig => exact .circle_circle ia ib ic id ie ig h1 h2 h3
    exact poncelet_steiner_aux hr (hsub ho) (x := x) (q := q - o) (hsub (by simpa [x] using hy)) (by simp) hq.1 hq.2 mono

/-- Points that are constructed from constructed points are constructed. -/
theorem Constr.cut {S T : Set ℂ} (hT : ∀ s ∈ T, Constr S s) {p : ℂ} (h : Constr T p) : Constr S p := by
  induction h with
  | given h => exact hT _ h
  | line_line _ _ _ _ h1 h2 h3 h4 h5 a b c d => exact .line_line a b c d h1 h2 h3 h4 h5
  | line_circle _ _ _ _ _ h1 h2 h3 a b c d e => exact .line_circle a b c d e h1 h2 h3
  | circle_circle _ _ _ _ _ _ h1 h2 h3 a b c d e f => exact .circle_circle a b c d e f h1 h2 h3

/-- Every open set contains points that can be constructed from `o` and `o + r` -/
theorem exists_constr_mem_open {o : ℂ} {r : ℝ} (hr : 0 < r) {S : Set ℂ} (h0 : o ∈ S) (h1 : o + r ∈ S) {U : Set ℂ} (hU : IsOpen U) (hne : U.Nonempty) :
    ∃ q ∈ U, Constr S q := by
  have hr' : (r : ℂ) ≠ 0 := by exact_mod_cast hr.ne'
  let f : ℝ × ℝ → ℂ := fun x => ((x.1 : ℂ) + x.2 * I - (-o / r)) * r
  have hf : Continuous f := by fun_prop
  have hne' : (f ⁻¹' U).Nonempty := by
    obtain ⟨u, hu⟩ := hne
    refine ⟨(((u - o) / r).re, ((u - o) / r).im), ?_⟩
    have : f (((u - o) / r).re, ((u - o) / r).im) = u := by
      simp only [f, re_add_im]; field_simp; ring
    rw [Set.mem_preimage, this]; exact hu
  have hd : DenseRange (Prod.map ((↑) : ℚ → ℝ) ((↑) : ℚ → ℝ)) := (Rat.denseRange_cast (𝕜 := ℝ)).prodMap (Rat.denseRange_cast (𝕜 := ℝ))
  obtain ⟨y, hx⟩ := hd.exists_mem_open (hU.preimage hf) hne'
  refine ⟨_, hx, ?_⟩
  have hc : Con (((y.1 : ℝ) : ℂ) + ((y.2 : ℝ) : ℂ) * I) := by
    refine (by simpa using con_ratCast y.1 : Con _).add (by simpa using (con_ratCast y.2).mul con_I)
  refine Constr.cut ?_ (hc.map (-o / r) r hr')
  rintro _ ⟨z, rfl | rfl, rfl⟩
  · convert Constr.given h0 using 1; field_simp; ring
  · convert Constr.given h1 using 1; field_simp; ring

/-- The converse of the **Poncelet–Steiner theorem**: the rule `choose` gives nothing new. If a point of the circle is among the given points (which fixes the circle), then every construction
with the straightedge and the circle can be done with compass and straightedge -/
theorem SteinerConstr.constr {o : ℂ} {r : ℝ} (hr : 0 < r) {S : Set ℂ} {p : ℂ} (h : SteinerConstr o r S p) (h0 : o ∈ S) (h1 : o + r ∈ S) : Constr S p := by
  induction h with
  | given h => exact .given h
  | line_line _ _ _ _ e1 e2 e3 e4 e5 a b c d => exact .line_line (a h0 h1) (b h0 h1) (c h0 h1) (d h0 h1) e1 e2 e3 e4 e5
  | line_circle _ _ e1 e2 e3 a b =>
    exact .line_circle (a h0 h1) (b h0 h1) (.given h0) (.given h1) (.given h0) e1 e2 (by rw [e3]; simp [abs_of_pos hr])
  | choose hU hne _ ih =>
    obtain ⟨q, hq, hc⟩ := exists_constr_mem_open hr h0 h1 hU hne
    refine Constr.cut ?_ (ih q hq (Set.mem_insert_of_mem _ h0) (Set.mem_insert_of_mem _ h1))
    rintro s (rfl | hs)
    · exact hc
    · exact .given hs

end Thousand.Constructible
