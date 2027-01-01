import Thousand.Geometry3Constructible

/-! # The theorems of Mohr and Mascheroni and of Poncelet and Steiner -/

namespace Thousand.Constructible

open Complex

/-! ### Constructible points have coordinates in every field that is closed under square roots -/

section QuadraticallyClosed

variable {F : Subfield ℝ}

/-- Membership in the field `F`. -/
def QT (F : Subfield ℝ) (x : ℝ) : Prop := x ∈ F

theorem QT.add {a b : ℝ} (ha : QT F a) (hb : QT F b) : QT F (a + b) := F.add_mem ha hb
theorem QT.sub {a b : ℝ} (ha : QT F a) (hb : QT F b) : QT F (a - b) := F.sub_mem ha hb
theorem QT.mul {a b : ℝ} (ha : QT F a) (hb : QT F b) : QT F (a * b) := F.mul_mem ha hb
theorem QT.div {a b : ℝ} (ha : QT F a) (hb : QT F b) : QT F (a / b) := F.div_mem ha hb
theorem qt_two : QT F 2 := by have := F.add_mem F.one_mem F.one_mem; rwa [one_add_one_eq_two] at this
theorem qt_four : QT F 4 := by have := F.add_mem (qt_two (F := F)) (qt_two (F := F)); rwa [two_add_two_eq_four] at this

theorem QT.quadratic (hF : ∀ x, x ^ 2 ∈ F → x ∈ F) {x a b c : ℝ} (ha : QT F a) (hb : QT F b) (hc : QT F c) (h0 : a ≠ 0) (h : a * x ^ 2 + b * x + c = 0) : QT F x := by
  have h2 : QT F 2 := qt_two
  have h4 : QT F 4 := qt_four
  have h1 : QT F ((2 * a * x + b) ^ 2) := by
    rw [show (2 * a * x + b) ^ 2 = b * b - 4 * a * c by linear_combination 4 * a * h]
    exact (hb.mul hb).sub ((h4.mul ha).mul hc)
  have h3 := ((show QT F _ from hF _ h1).sub hb).div (h2.mul ha)
  rwa [show (2 * a * x + b - b) / (2 * a) = x by field_simp; ring] at h3

/-- The intersection of a line and a circle, in coordinates. -/
theorem line_circle_qt (hF : ∀ x, x ^ 2 ∈ F → x ∈ F) {x y a b c d e f : ℝ} (ha : QT F a) (hb : QT F b) (hc : QT F c) (hd : QT F d) (he : QT F e) (hf : QT F f) (h0 : a ≠ 0 ∨ b ≠ 0)
    (h1 : a * x + b * y = c) (h2 : x ^ 2 + y ^ 2 + d * x + e * y + f = 0) : QT F x ∧ QT F y := by
  have key : ∀ {x y a b d e : ℝ}, QT F a → QT F b → QT F d → QT F e → b ≠ 0 → a * x + b * y = c → x ^ 2 + y ^ 2 + d * x + e * y + f = 0 →
      QT F x ∧ QT F y := by
    intro x y a b d e ha hb hd he h0 h1 h2
    have r2 : QT F 2 := qt_two
    have hx : QT F x := by
      refine QT.quadratic hF (a := a * a + b * b) (b := b * b * d - 2 * a * c - a * b * e) (c := c * c + b * c * e + b * b * f)
        ((ha.mul ha).add (hb.mul hb)) ((((hb.mul hb).mul hd).sub ((r2.mul ha).mul hc)).sub ((ha.mul hb).mul he))
        (((hc.mul hc).add ((hb.mul hc).mul he)).add ((hb.mul hb).mul hf)) ?_ ?_
      · have := mul_self_pos.2 h0; nlinarith [mul_self_nonneg a]
      · subst h1; linear_combination b ^ 2 * h2
    refine ⟨hx, ?_⟩
    have := (hc.sub (ha.mul hx)).div hb
    rwa [show (c - a * x) / b = y by rw [div_eq_iff h0]; linarith] at this
  rcases h0 with h0 | h0
  · exact (key hb ha he hd h0 (x := y) (y := x) (by linarith) (by linarith)).symm
  · exact key ha hb hd he h0 h1 h2

/-- If a field of real numbers is closed under square roots and contains the coordinates of the given points, then it contains the coordinates of all points that can be constructed. -/
theorem Constr.coord_mem (hF : ∀ x, x ^ 2 ∈ F → x ∈ F) {S : Set ℂ} (hS : ∀ s ∈ S, QT F s.re ∧ QT F s.im) {z : ℂ} (hz : Constr S z) : QT F z.re ∧ QT F z.im := by
  have r0 : QT F 0 := F.zero_mem
  have r2 : QT F 2 := qt_two
  induction hz with
  | given h => exact hS _ h
  | @line_line a b c d p _ _ _ _ hab hcd hne h1 h2 ia ib ic id =>
    have e1 := line_eq h1
    have e2 := line_eq h2
    set u := b.im - a.im with hu
    set v := a.re - b.re with hv
    set u' := d.im - c.im with hu'
    set v' := c.re - d.re with hv'
    have ru : QT F u := ib.2.sub ia.2
    have rv : QT F v := ia.1.sub ib.1
    have ru' : QT F u' := id.2.sub ic.2
    have rv' : QT F v' := ic.1.sub id.1
    have hD : u * v' - u' * v ≠ 0 := by
      intro hD
      apply hne
      obtain ⟨t, ht⟩ := mem_line.1 h1
      obtain ⟨s, hs⟩ := mem_line.1 h2
      -- parallel lines with a common point are equal
      have hdir : ∃ k : ℝ, d - c = k * (b - a) := by
        rcases ne_coord hab with h | h
        · refine ⟨u' / u, Complex.ext ?_ ?_⟩
          · simp; rw [div_mul_eq_mul_div, eq_div_iff h]; linear_combination -hD
          · simp; rw [div_mul_eq_mul_div, eq_div_iff h]
        · refine ⟨v' / v, Complex.ext ?_ ?_⟩
          · simp; rw [div_mul_eq_mul_div, eq_div_iff h]; ring
          · simp; rw [div_mul_eq_mul_div, eq_div_iff h]; linear_combination -hD
      obtain ⟨k, hk⟩ := hdir
      have hk0 : (k : ℂ) ≠ 0 := by
        rintro h; rw [h, zero_mul, sub_eq_zero] at hk; exact hcd hk.symm
      ext q
      rw [mem_line, mem_line]
      constructor
      · rintro ⟨r, rfl⟩
        refine ⟨s + (r - t) / k, ?_⟩
        push_cast
        have : ((r : ℂ) - t) / k * (d - c) = (r - t) * (b - a) := by rw [hk]; field_simp
        linear_combination hs - ht - this
      · rintro ⟨r, rfl⟩
        refine ⟨t + (r - s) * k, ?_⟩
        push_cast
        linear_combination ht - hs + (r - s) * hk
    have rc := (ru.mul ia.1).add (rv.mul ia.2)
    have rc' := (ru'.mul ic.1).add (rv'.mul ic.2)
    have rD := (ru.mul rv').sub (ru'.mul rv)
    constructor
    · have := ((rc.mul rv').sub (rc'.mul rv)).div rD
      rwa [show ((u * a.re + v * a.im) * v' - (u' * c.re + v' * c.im) * v) / (u * v' - u' * v) = p.re by
        rw [div_eq_iff hD]; linear_combination v * e2 - v' * e1] at this
    · have := ((ru.mul rc').sub (ru'.mul rc)).div rD
      rwa [show (u * (u' * c.re + v' * c.im) - u' * (u * a.re + v * a.im)) / (u * v' - u' * v) = p.im by
        rw [div_eq_iff hD]; linear_combination u' * e1 - u * e2] at this
  | @line_circle a b c d e p _ _ _ _ _ hab h1 h2 ia ib ic id ie =>
    have e1 := line_eq h1
    have e2 := circle_eq h2
    have ru := ib.2.sub ia.2
    have rv := ia.1.sub ib.1
    have rd := id.1.sub ie.1
    have re := id.2.sub ie.2
    refine line_circle_qt hF (d := (0 - 2) * c.re) (e := (0 - 2) * c.im)
      (f := c.re * c.re + c.im * c.im - ((d.re - e.re) * (d.re - e.re) + (d.im - e.im) * (d.im - e.im)))
      ru rv ((ru.mul ia.1).add (rv.mul ia.2)) ((r0.sub r2).mul ic.1) ((r0.sub r2).mul ic.2)
      (((ic.1.mul ic.1).add (ic.2.mul ic.2)).sub ((rd.mul rd).add (re.mul re))) (ne_coord hab) e1 (by linear_combination e2)
  | @circle_circle a b c a' b' c' p _ _ _ _ _ _ hcc h1 h2 ia ib ic ia' ib' ic' =>
    have e1 := circle_eq h1
    have e2 := circle_eq h2
    have rd := ia.1.sub ib.1
    have re := ia.2.sub ib.2
    have rd' := ia'.1.sub ib'.1
    have re' := ia'.2.sub ib'.2
    have rf := ((ic.1.mul ic.1).add (ic.2.mul ic.2)).sub ((rd.mul rd).add (re.mul re))
    have rf' := ((ic'.1.mul ic'.1).add (ic'.2.mul ic'.2)).sub ((rd'.mul rd').add (re'.mul re'))
    have h0 : 2 * (c'.re - c.re) ≠ 0 ∨ 2 * (c'.im - c.im) ≠ 0 := by
      by_contra hc
      push Not at hc
      exact hcc (Complex.ext (by linarith [hc.1]) (by linarith [hc.2]))
    exact line_circle_qt hF (r2.mul (ic'.1.sub ic.1)) (r2.mul (ic'.2.sub ic.2)) (rf'.sub rf) ((r0.sub r2).mul ic.1) ((r0.sub r2).mul ic.2) rf h0
      (by linear_combination e1 - e2) (by linear_combination e1)

end QuadraticallyClosed

/-! ### Similarities -/

/-- Constructions are compatible with the similarity `z ↦ (z - o) * k`. -/
theorem Constr.map {S : Set ℂ} {p : ℂ} (h : Constr S p) (o k : ℂ) (hk : k ≠ 0) : Constr ((fun z => (z - o) * k) '' S) ((p - o) * k) := by
  have hl : ∀ a b p : ℂ, (p - o) * k ∈ line[ℝ, (a - o) * k, (b - o) * k] ↔ p ∈ line[ℝ, a, b] := by
    intro a b p
    rw [mem_line, mem_line]
    refine exists_congr fun t => ?_
    constructor
    · intro h; exact mul_right_cancel₀ hk (by linear_combination h)
    · intro h; linear_combination k * h
  have hd : ∀ a b : ℂ, dist ((a - o) * k) ((b - o) * k) = dist a b * ‖k‖ := fun a b => by
    rw [dist_eq_norm, dist_eq_norm, ← norm_mul]; congr 1; ring
  have hne : ∀ a b : ℂ, a ≠ b → (a - o) * k ≠ (b - o) * k := fun a b h h' => h (by have := mul_right_cancel₀ hk h'; linear_combination this)
  induction h with
  | given h => exact .given ⟨_, h, rfl⟩
  | @line_line a b c d p _ _ _ _ hab hcd hn h1 h2 ia ib ic id =>
    refine .line_line ia ib ic id (hne _ _ hab) (hne _ _ hcd) (fun he => hn ?_) ((hl _ _ _).2 h1) ((hl _ _ _).2 h2)
    ext q
    rw [← hl a b q, ← hl c d q, he]
  | line_circle _ _ _ _ _ hab h1 h2 ia ib ic id ie =>
    exact .line_circle ia ib ic id ie (hne _ _ hab) ((hl _ _ _).2 h1) (by rw [hd, hd, h2])
  | circle_circle _ _ _ _ _ _ hcc h1 h2 ia ib ic ia' ib' ic' =>
    exact .circle_circle ia ib ic ia' ib' ic' (hne _ _ hcc) (by rw [hd, hd, h1]) (by rw [hd, hd, h2])

/-- From one point nothing new can be constructed. -/
theorem Constr.subsingleton {S : Set ℂ} {p : ℂ} (h : Constr S p) (hS : S.Subsingleton) : p ∈ S := by
  induction h with
  | given h => exact h
  | line_line _ _ _ _ hab _ _ _ _ ia ib _ _ => exact absurd (hS ia ib) hab
  | line_circle _ _ _ _ _ hab _ _ ia ib _ _ _ => exact absurd (hS ia ib) hab
  | circle_circle _ _ _ _ _ _ hcc _ _ _ _ ic _ _ ic' => exact absurd (hS ic ic') hcc

/-- A set of numbers that contains `1` and is closed under addition, negation and inversion is closed under multiplication. -/
theorem mul_closed {K : Type*} [Field K] [CharZero K] {A : K → Prop} (h1 : A 1) (hn : ∀ a, A a → A (-a)) (ha : ∀ a b, A a → A b → A (a + b)) (hi : ∀ a, A a → A a⁻¹)
    {a b : K} (h : A a) (h' : A b) : A (a * b) := by
  have h0 : A 0 := by have := ha _ _ h1 (hn _ h1); rwa [add_neg_cancel] at this
  have sq : ∀ s, A s → A (s ^ 2) := by
    intro s hs
    by_cases hs0 : s = 0
    · rw [hs0]; simpa using h0
    by_cases hs1 : s + 1 = 0
    · rw [show s = -1 by linear_combination hs1]; simpa using h1
    have := ha _ _ (hi _ (ha _ _ (hi _ hs) (hn _ (hi _ (ha _ _ hs h1))))) (hn _ hs)
    rwa [show (s⁻¹ + -(s + 1)⁻¹)⁻¹ + -s = s ^ 2 by
      rw [show s⁻¹ + -(s + 1)⁻¹ = (s * (s + 1))⁻¹ by field_simp; ring, inv_inv]; ring] at this
  have half : ∀ s, A s → A (s / 2) := by
    intro s hs
    have := hi _ (ha _ _ (hi _ hs) (hi _ hs))
    rwa [show (s⁻¹ + s⁻¹)⁻¹ = s / 2 by rw [← two_mul, mul_inv, inv_inv]; ring] at this
  have := half _ (ha _ _ (sq _ (ha _ _ h h')) (hn _ (ha _ _ (sq _ h) (sq _ h'))))
  rwa [show ((a + b) ^ 2 + -(a ^ 2 + b ^ 2)) / 2 = a * b by ring] at this

/-! ### Mohr–Mascheroni -/

/-- The points that can be constructed from the set `S` with the compass alone: in every step one intersects two circles with different constructed centres, where each circle goes through a constructed point.
(So the compass may even be one that collapses when it is lifted.) -/
inductive CompassOnly (S : Set ℂ) : ℂ → Prop
  | given {p : ℂ} : p ∈ S → CompassOnly S p
  | circle_circle {a b c d p : ℂ} : CompassOnly S a → CompassOnly S b → CompassOnly S c → CompassOnly S d → a ≠ c →
      dist p a = dist b a → dist p c = dist d c → CompassOnly S p

theorem CompassOnly.map {S : Set ℂ} {p : ℂ} (h : CompassOnly S p) (o k : ℂ) (hk : k ≠ 0) : CompassOnly ((fun z => z * k + o) '' S) (p * k + o) := by
  have hd : ∀ a b : ℂ, dist (a * k + o) (b * k + o) = dist a b * ‖k‖ := fun a b => by
    rw [dist_eq_norm, dist_eq_norm, ← norm_mul]; congr 1; ring
  induction h with
  | given h => exact .given ⟨_, h, rfl⟩
  | circle_circle _ _ _ _ hac h1 h2 ia ib ic id =>
    exact .circle_circle ia ib ic id (fun h => hac (mul_right_cancel₀ hk (add_right_cancel h))) (by rw [hd, hd, h1]) (by rw [hd, hd, h2])

/-- The corner of an equilateral triangle. -/
noncomputable def om : ℂ := ⟨1 / 2, √3 / 2⟩

theorem om_sq : om ^ 2 = om - 1 := by
  have h : √3 * √3 = 3 := Real.mul_self_sqrt (by norm_num)
  apply Complex.ext <;> simp [om, pow_two] <;> nlinarith

theorem one_sub_om : 1 - om = (starRingEnd ℂ) om := by apply Complex.ext <;> simp [om]; norm_num

theorem norm_om : ‖om‖ = 1 := by
  have h : √3 * √3 = 3 := Real.mul_self_sqrt (by norm_num)
  rw [← sq_eq_sq₀ (norm_nonneg _) zero_le_one, ← normSq_eq_norm_sq, normSq_apply]
  simp only [om]; nlinarith

theorem norm_conj_om : ‖(starRingEnd ℂ) om‖ = 1 := by rw [Complex.norm_conj, norm_om]

/-- The compass can carry a distance: there is a constructed point with the distance `b c` from `a`. -/
theorem CompassOnly.carry {S : Set ℂ} {a b c : ℂ} (ha : CompassOnly S a) (hb : CompassOnly S b) (hc : CompassOnly S c) : ∃ x, CompassOnly S x ∧ dist x a = dist b c := by
  by_cases hab : a = b
  · subst hab; exact ⟨c, hc, dist_comm _ _⟩
  have hab' : a - b ≠ 0 := sub_ne_zero.2 hab
  have n1 : ‖1 - om‖ = 1 := by rw [one_sub_om, norm_conj_om]
  have n2 : ‖1 - (starRingEnd ℂ) om‖ = 1 := by rw [← one_sub_om, sub_sub_cancel, norm_om]
  have corner : ∀ z : ℂ, ‖z‖ = 1 → ‖1 - z‖ = 1 → CompassOnly S (b + (a - b) * z) := by
    intro z h1 h2
    refine .circle_circle (a := b) (b := a) (c := a) (d := b) hb ha ha hb (Ne.symm hab) ?_ ?_
    · rw [dist_eq_norm, add_sub_cancel_left, norm_mul, h1, mul_one, dist_eq_norm]
    · rw [dist_eq_norm, show b + (a - b) * z - a = (b - a) * (1 - z) by ring, norm_mul, h2, mul_one, dist_eq_norm]
  have hD := corner _ norm_om n1
  have hE := corner _ norm_conj_om n2
  let w := (c - b) / (a - b)
  have hw : c = b + (a - b) * w := by simp only [w]; rw [mul_div_cancel₀ _ hab']; ring
  have key : ∀ z : ℂ, ‖1 - (starRingEnd ℂ) w - z‖ = ‖w - (starRingEnd ℂ) (1 - z)‖ := fun z => by
    rw [← Complex.norm_conj (w - _), ← norm_neg]; congr 1; simp; ring
  refine ⟨b + (a - b) * (1 - (starRingEnd ℂ) w), ?_, ?_⟩
  · refine .circle_circle hD hc hE hc ?_ ?_ ?_
    · intro h
      have h2 := mul_left_cancel₀ hab' (add_left_cancel h)
      have h3 := congrArg im h2
      have : 0 < √3 := Real.sqrt_pos.2 (by norm_num)
      simp [om] at h3; linarith
    · rw [dist_eq_norm, dist_eq_norm, hw, show ∀ x y : ℂ, b + (a - b) * x - (b + (a - b) * y) = (a - b) * (x - y) by intros; ring,
        show ∀ x y : ℂ, b + (a - b) * x - (b + (a - b) * y) = (a - b) * (x - y) by intros; ring, norm_mul, norm_mul, key, one_sub_om, Complex.conj_conj]
    · rw [dist_eq_norm, dist_eq_norm, hw, show ∀ x y : ℂ, b + (a - b) * x - (b + (a - b) * y) = (a - b) * (x - y) by intros; ring,
        show ∀ x y : ℂ, b + (a - b) * x - (b + (a - b) * y) = (a - b) * (x - y) by intros; ring, norm_mul, norm_mul, key,
        show (starRingEnd ℂ) (1 - (starRingEnd ℂ) om) = (starRingEnd ℂ) om by rw [← one_sub_om, sub_sub_cancel, one_sub_om]]
  · rw [dist_eq_norm, show b + (a - b) * (1 - (starRingEnd ℂ) w) - a = -((a - b) * (starRingEnd ℂ) w) by ring, norm_neg, norm_mul, Complex.norm_conj, ← norm_mul,
      dist_comm, dist_eq_norm]
    congr 1; rw [eq_sub_iff_add_eq, add_comm]; exact hw.symm

theorem CompassOnly.circles {S : Set ℂ} {a b b' c d d' p : ℂ} (ha : CompassOnly S a) (hb : CompassOnly S b) (hb' : CompassOnly S b') (hc : CompassOnly S c)
    (hd : CompassOnly S d) (hd' : CompassOnly S d') (hac : a ≠ c) (h1 : dist p a = dist b b') (h2 : dist p c = dist d d') : CompassOnly S p := by
  obtain ⟨x, hx, ex⟩ := ha.carry hb hb'
  obtain ⟨y, hy, ey⟩ := hc.carry hd hd'
  exact .circle_circle ha hx hc hy hac (by rw [h1, ex]) (by rw [h2, ey])

section Compass

variable {S : Set ℂ}

theorem CompassOnly.double {a b : ℂ} (ha : CompassOnly S a) (hb : CompassOnly S b) : CompassOnly S (2 * b - a) := by
  by_cases hab : a = b
  · subst hab; rwa [show 2 * a - a = a by ring]
  have hab' : a - b ≠ 0 := sub_ne_zero.2 hab
  have n1 : ‖1 - om‖ = 1 := by rw [one_sub_om, norm_conj_om]
  have o0 : om ≠ 0 := by intro h; have := norm_om; rw [h, norm_zero] at this; exact zero_ne_one this
  have h1 : CompassOnly S (b + (a - b) * om) := by
    refine hb.circles ha hb ha ha hb (Ne.symm hab) ?_ ?_
    · rw [dist_eq_norm, add_sub_cancel_left, norm_mul, norm_om, mul_one, dist_eq_norm]
    · rw [dist_eq_norm, show b + (a - b) * om - a = -((a - b) * (1 - om)) by ring, norm_neg, norm_mul, n1, mul_one, dist_eq_norm]
  have h2 : CompassOnly S (b + (a - b) * om ^ 2) := by
    refine hb.circles ha hb h1 ha hb (fun h => mul_ne_zero hab' o0 (by linear_combination -h)) ?_ ?_
    · rw [dist_eq_norm, add_sub_cancel_left, norm_mul, norm_pow, norm_om, one_pow, mul_one, dist_eq_norm]
    · rw [dist_eq_norm, show b + (a - b) * om ^ 2 - (b + (a - b) * om) = -((a - b) * (om * (1 - om))) by ring, norm_neg, norm_mul, norm_mul, norm_om, n1,
        mul_one, mul_one, dist_eq_norm]
  refine hb.circles ha hb h2 ha hb (fun h => mul_ne_zero hab' (pow_ne_zero 2 o0) (by linear_combination -h)) ?_ ?_
  · rw [dist_eq_norm, show 2 * b - a - b = -(a - b) by ring, norm_neg, dist_eq_norm]
  · rw [dist_eq_norm, om_sq, show 2 * b - a - (b + (a - b) * (om - 1)) = -((a - b) * om) by ring, norm_neg, norm_mul, norm_om, mul_one, dist_eq_norm]

theorem CompassOnly.neg {a : ℂ} (ha : CompassOnly S a) (h0 : CompassOnly S 0) : CompassOnly S (-a) := by simpa using ha.double h0

theorem CompassOnly.add {a b : ℂ} (ha : CompassOnly S a) (h0 : CompassOnly S 0) (hb : CompassOnly S b) : CompassOnly S (a + b) := by
  by_cases hab : a = b
  · subst hab; simpa [two_mul] using h0.double ha
  · exact ha.circles hb h0 hb ha h0 hab (by simp [dist_eq_norm]) (by simp [dist_eq_norm])

theorem CompassOnly.conj {a : ℂ} (ha : CompassOnly S a) (h0 : CompassOnly S 0) (h1 : CompassOnly S 1) : CompassOnly S ((starRingEnd ℂ) a) := by
  refine .circle_circle h0 ha h1 ha zero_ne_one ?_ ?_
  · rw [dist_eq_norm, dist_eq_norm, sub_zero, sub_zero, Complex.norm_conj]
  · rw [dist_eq_norm, dist_eq_norm, ← Complex.norm_conj]; simp

/-- Inversion in the unit circle, for points that are not too near to the centre. -/
theorem CompassOnly.inv_aux {a : ℂ} (ha : CompassOnly S a) (h0 : CompassOnly S 0) (h1 : CompassOnly S 1) (h : 1 / 2 < ‖a‖) : CompassOnly S ((starRingEnd ℂ) a)⁻¹ := by
  have hpos : 0 < ‖a‖ := by linarith
  have ha0 : a ≠ 0 := norm_pos_iff.1 hpos
  have hca : (starRingEnd ℂ) a ≠ 0 := (map_ne_zero _).2 ha0
  have hmul : a * (starRingEnd ℂ) a = (‖a‖ : ℂ) ^ 2 := by rw [mul_conj, normSq_eq_norm_sq]; push_cast; rfl
  have hn0 : (‖a‖ : ℂ) ≠ 0 := by exact_mod_cast hpos.ne'
  set n := ‖a‖ with hn
  obtain ⟨s, hs⟩ : ∃ s, s = √(1 - 1 / (4 * n ^ 2)) := ⟨_, rfl⟩
  have hin : 0 < 1 - 1 / (4 * n ^ 2) := by
    rw [sub_pos, div_lt_one (by positivity)]; nlinarith
  have hs0 : 0 < s := hs ▸ Real.sqrt_pos.2 hin
  have hs2 : s ^ 2 = 1 - (1 / (2 * n)) ^ 2 := by rw [hs, Real.sq_sqrt hin.le]; ring
  -- the two intersections of the unit circle with the circle around `a` through `0`
  have unit : ∀ e : ℝ, e ^ 2 = s ^ 2 → ‖(⟨1 / (2 * n), e⟩ : ℂ)‖ = 1 := by
    intro e he
    rw [← sq_eq_sq₀ (norm_nonneg _) zero_le_one, ← normSq_eq_norm_sq, normSq_apply]
    simp only; nlinarith
  have pts : ∀ e : ℝ, e ^ 2 = s ^ 2 → CompassOnly S (a / n * ⟨1 / (2 * n), e⟩) ∧ dist ((starRingEnd ℂ) a)⁻¹ (a / n * ⟨1 / (2 * n), e⟩) = 1 := by
    intro e he
    have hu : ‖a / n‖ = 1 := by rw [norm_div, norm_real, Real.norm_of_nonneg hpos.le]; exact div_self hpos.ne'
    have hz := unit e he
    have hz2 : (1 / (2 * n)) ^ 2 + e ^ 2 = 1 := by rw [he, hs2]; ring
    constructor
    · refine .circle_circle h0 h1 ha h0 ha0.symm ?_ ?_
      · rw [dist_eq_norm, sub_zero, norm_mul, hu, hz]; simp
      · have : a / n * ⟨1 / (2 * n), e⟩ - a = a / n * (⟨1 / (2 * n), e⟩ - (n : ℂ)) := by field_simp
        rw [dist_eq_norm, this, norm_mul, hu, one_mul, dist_eq_norm, zero_sub, norm_neg, ← hn, ← sq_eq_sq₀ (norm_nonneg _) hpos.le, ← normSq_eq_norm_sq, normSq_apply]
        simp only [sub_re, sub_im, ofReal_re, ofReal_im, sub_zero]
        have h3 : 1 / (2 * n) * n = 1 / 2 := by field_simp
        nlinarith
    · have : ((starRingEnd ℂ) a)⁻¹ - a / n * ⟨1 / (2 * n), e⟩ = a / n * (((1 / n : ℝ) : ℂ) - ⟨1 / (2 * n), e⟩) := by
        rw [mul_sub]; congr 1
        refine inv_eq_of_mul_eq_one_left ?_
        push_cast; field_simp; linear_combination hmul
      rw [dist_eq_norm, this, norm_mul, hu, one_mul, ← sq_eq_sq₀ (norm_nonneg _) zero_le_one, ← normSq_eq_norm_sq, normSq_apply]
      simp only [sub_re, sub_im, ofReal_re, ofReal_im, zero_sub]
      have h3 : 1 / n = 2 * (1 / (2 * n)) := by field_simp
      rw [h3]; nlinarith
  obtain ⟨p1, d1⟩ := pts s rfl
  obtain ⟨p2, d2⟩ := pts (-s) (by ring)
  refine p1.circles h1 h0 p2 h1 h0 (fun he => ?_) (by rw [d1]; simp) (by rw [d2]; simp)
  have h3 := mul_left_cancel₀ (div_ne_zero ha0 hn0) he
  have := congrArg im h3
  simp only at this; linarith

theorem CompassOnly.inv {a : ℂ} (ha : CompassOnly S a) (h0 : CompassOnly S 0) (h1 : CompassOnly S 1) : CompassOnly S a⁻¹ := by
  by_cases ha0 : a = 0
  · rw [ha0, inv_zero]; exact h0
  have hpos : 0 < ‖a‖ := norm_pos_iff.2 ha0
  have mult : ∀ {z : ℂ}, CompassOnly S z → ∀ n : ℕ, CompassOnly S (n * z) := by
    intro z hz n
    induction n with
    | zero => simpa using h0
    | succ n ih => rw [show ((n + 1 : ℕ) : ℂ) * z = n * z + z by push_cast; ring]; exact ih.add h0 hz
  obtain ⟨n, hn⟩ := exists_nat_gt (1 / 2 / ‖a‖)
  rw [div_lt_iff₀ hpos] at hn
  have hn0 : (n : ℂ) ≠ 0 := by rintro h; have : (n : ℝ) = 0 := by exact_mod_cast h
                               rw [this] at hn; linarith
  have h2 := mult (((mult ha n).inv_aux h0 h1 (by rw [norm_mul, Complex.norm_natCast]; exact hn)).conj h0 h1) n
  rwa [map_inv₀, Complex.conj_conj, mul_inv, mul_inv_cancel_left₀ hn0] at h2

theorem CompassOnly.mul {a b : ℂ} (ha : CompassOnly S a) (h0 : CompassOnly S 0) (h1 : CompassOnly S 1) (hb : CompassOnly S b) : CompassOnly S (a * b) :=
  mul_closed h1 (fun _ h => h.neg h0) (fun _ _ h h' => h.add h0 h') (fun _ h => h.inv h0 h1) ha hb

theorem CompassOnly.mul_I_of_sq {y : ℝ} (h : CompassOnly S ((y ^ 2 : ℝ) : ℂ)) (h0 : CompassOnly S 0) (h1 : CompassOnly S 1) (hy : y ^ 2 ≠ 1) : CompassOnly S (y * I) := by
  have half : ∀ {z : ℂ}, CompassOnly S z → CompassOnly S (2⁻¹ * z) := fun hz => by
    have := ((h1.add h0 h1).inv h0 h1).mul h0 h1 hz
    rwa [one_add_one_eq_two] at this
  have c1 : CompassOnly S ((2⁻¹ : ℂ) * ((y ^ 2 : ℝ) + -1)) := half (h.add h0 (h1.neg h0))
  have c2 : CompassOnly S ((2⁻¹ : ℂ) * ((y ^ 2 : ℝ) + 1)) := half (h.add h0 h1)
  have key : ∀ e : ℝ, e ^ 2 = 1 → dist ((y : ℂ) * I) ((e : ℂ) * ((2⁻¹ : ℂ) * ((y ^ 2 : ℝ) + -1))) = dist ((2⁻¹ : ℂ) * ((y ^ 2 : ℝ) + 1)) 0 := by
    intro e he
    rw [dist_eq_norm, dist_eq_norm, sub_zero, ← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _), ← normSq_eq_norm_sq, ← normSq_eq_norm_sq,
      show (y : ℂ) * I - (e : ℂ) * ((2⁻¹ : ℂ) * ((y ^ 2 : ℝ) + -1)) = ⟨-(e * (2⁻¹ * (y ^ 2 - 1))), y⟩ by apply Complex.ext <;> simp [-mul_eq_mul_left_iff, pow_two] <;> ring,
      show (2⁻¹ : ℂ) * ((y ^ 2 : ℝ) + 1) = ((2⁻¹ * (y ^ 2 + 1) : ℝ) : ℂ) by push_cast; ring, normSq_ofReal, normSq_apply]
    simp only; linear_combination (2⁻¹ * (y ^ 2 - 1)) ^ 2 * he
  have k1 := key 1 (by norm_num)
  have k2 := key (-1) (by norm_num)
  refine c1.circles c2 h0 (c1.neg h0) c2 h0 (fun he => hy ?_) (by simpa using k1) (by simpa using k2)
  have h3 : ((y ^ 2 : ℝ) : ℂ) = (1 : ℝ) := by push_cast at he ⊢; linear_combination he
  exact_mod_cast h3

theorem CompassOnly.I (h0 : CompassOnly S 0) (h1 : CompassOnly S 1) : CompassOnly S I := by
  have h2 := h1.add h0 h1
  have h4 : CompassOnly S (((2 : ℝ) ^ 2 : ℝ) : ℂ) := by have := h2.add h0 h2; norm_num at this ⊢; exact this
  have := (h2.inv h0 h1).mul h0 h1 (h4.mul_I_of_sq h0 h1 (by norm_num))
  rwa [show ((1 : ℂ) + 1)⁻¹ * (((2 : ℝ) : ℂ) * Complex.I) = Complex.I by push_cast; rw [one_add_one_eq_two, ← mul_assoc, inv_mul_cancel₀ two_ne_zero, one_mul]] at this

theorem CompassOnly.real_sqrt {y : ℝ} (h : CompassOnly S ((y ^ 2 : ℝ) : ℂ)) (h0 : CompassOnly S 0) (h1 : CompassOnly S 1) : CompassOnly S (y : ℂ) := by
  by_cases hy : y ^ 2 = 1
  · rcases (sq_eq_sq_iff_eq_or_eq_neg.1 (hy.trans (one_pow 2).symm)) with h | h
    · rw [h]; simpa using h1
    · rw [h]; simpa using h1.neg h0
  · have := ((h.mul_I_of_sq h0 h1 hy).mul h0 h1 (CompassOnly.I h0 h1)).neg h0
    rwa [show -((y : ℂ) * Complex.I * Complex.I) = y by rw [mul_assoc, I_mul_I]; ring] at this

end Compass

/-- Q1152521, **Mohr–Mascheroni theorem**: every point that can be constructed from given points with compass and straightedge can be constructed from them with the compass alone (and conversely). -/
theorem mohr_mascheroni (S : Set ℂ) (p : ℂ) : Constr S p ↔ CompassOnly S p := by
  constructor
  · intro h
    by_cases hS : S.Subsingleton
    · exact .given (h.subsingleton hS)
    obtain ⟨u, hu, v, hv, huv⟩ := Set.not_subsingleton_iff.1 hS
    have hw : v - u ≠ 0 := sub_ne_zero.2 huv.symm
    have h2 := h.map u (v - u)⁻¹ (inv_ne_zero hw)
    set T := (fun z => (z - u) * (v - u)⁻¹) '' S with hT
    have t0 : CompassOnly T 0 := .given ⟨u, hu, by simp⟩
    have t1 : CompassOnly T 1 := .given ⟨v, hv, mul_inv_cancel₀ hw⟩
    let F : Subfield ℝ :=
      { carrier := {x | CompassOnly T (x : ℂ)}
        mul_mem' := fun ha hb => by simp only [Set.mem_setOf_eq, ofReal_mul]; exact CompassOnly.mul ha t0 t1 hb
        one_mem' := by simpa using t1
        add_mem' := fun ha hb => by simp only [Set.mem_setOf_eq, ofReal_add]; exact CompassOnly.add ha t0 hb
        zero_mem' := by simpa using t0
        neg_mem' := fun ha => by simp only [Set.mem_setOf_eq, ofReal_neg]; exact CompassOnly.neg ha t0
        inv_mem' := fun x ha => by simp only [Set.mem_setOf_eq, ofReal_inv]; exact CompassOnly.inv ha t0 t1 }
    have hI := CompassOnly.I t0 t1
    have hre : ∀ {z : ℂ}, CompassOnly T z → CompassOnly T (z.re : ℂ) := by
      intro z hz
      have := ((t1.add t0 t1).inv t0 t1).mul t0 t1 (hz.add t0 (hz.conj t0 t1))
      rwa [show ((1 : ℂ) + 1)⁻¹ * (z + (starRingEnd ℂ) z) = z.re by rw [add_conj, one_add_one_eq_two]; push_cast; ring] at this
    have him : ∀ {z : ℂ}, CompassOnly T z → CompassOnly T (z.im : ℂ) := by
      intro z hz
      have := hre ((hz.mul t0 t1 hI).neg t0)
      rwa [show (-(z * I)).re = z.im by simp] at this
    have hp := h2.coord_mem (F := F) (fun x hx => CompassOnly.real_sqrt hx t0 t1) fun s hs => ⟨hre (.given hs), him (.given hs)⟩
    have h3 : CompassOnly T ((p - u) * (v - u)⁻¹) := by
      have := CompassOnly.add hp.1 t0 (CompassOnly.mul hp.2 t0 t1 hI)
      rwa [re_add_im] at this
    have h4 := h3.map u (v - u) hw
    have e : ∀ z, (z - u) * (v - u)⁻¹ * (v - u) + u = z := fun z => by rw [inv_mul_cancel_right₀ hw]; ring
    rw [e, hT, Set.image_image] at h4
    simpa only [e, Set.image_id'] using h4
  · intro h
    induction h with
    | given h => exact .given h
    | circle_circle _ _ _ _ hac h1 h2 ia ib ic id => exact .circle_circle ib ia ia id ic ic hac h1 h2

end Thousand.Constructible
