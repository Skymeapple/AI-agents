import Mathlib.Analysis.Complex.Basic
import Mathlib.LinearAlgebra.AffineSpace.AffineSubspace.Basic
import Mathlib.FieldTheory.Relrank
import Mathlib.NumberTheory.Cyclotomic.Gal
import Mathlib.NumberTheory.Cyclotomic.PrimitiveRoots
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.NumberTheory.Fermat
import Mathlib.GroupTheory.Sylow
import Mathlib.Tactic

/-! # Constructions with compass and straightedge

The theorem of Gauss and Wantzel on regular polygons and the impossibility of the trisection of angles. -/

namespace Thousand.Constructible

open Complex

/-- The points of the plane `ℂ` that can be constructed with compass and straightedge from the set `S`: in every step one intersects two
different lines through constructed points, or such a line with a circle, or two circles with different centres, where a circle has a
constructed centre and the distance between two constructed points as radius. -/
inductive Constr (S : Set ℂ) : ℂ → Prop
  | given {p : ℂ} : p ∈ S → Constr S p
  | line_line {a b c d p : ℂ} : Constr S a → Constr S b → Constr S c → Constr S d → a ≠ b → c ≠ d →
      line[ℝ, a, b] ≠ line[ℝ, c, d] → p ∈ line[ℝ, a, b] → p ∈ line[ℝ, c, d] → Constr S p
  | line_circle {a b c d e p : ℂ} : Constr S a → Constr S b → Constr S c → Constr S d → Constr S e → a ≠ b →
      p ∈ line[ℝ, a, b] → dist p c = dist d e → Constr S p
  | circle_circle {a b c a' b' c' p : ℂ} : Constr S a → Constr S b → Constr S c → Constr S a' → Constr S b' → Constr S c' → c ≠ c' →
      dist p c = dist a b → dist p c' = dist a' b' → Constr S p

theorem mem_line {a b p : ℂ} : p ∈ line[ℝ, a, b] ↔ ∃ t : ℝ, p = a + t * (b - a) := by
  rw [mem_affineSpan_pair_iff_exists_lineMap_eq]
  refine exists_congr fun t => ?_
  rw [AffineMap.lineMap_apply, vsub_eq_sub, vadd_eq_add, real_smul, add_comm, eq_comm]

/-! ### The constructible points form a field that is closed under square roots -/

/-- Constructible from two points at distance `1`. -/
abbrev Con (z : ℂ) : Prop := Constr {0, 1} z

theorem con_zero : Con 0 := .given (by simp)
theorem con_one : Con 1 := .given (by simp)

/-- Points on a constructed line through `0` with a constructed distance from `0`. -/
theorem Con.on_line {a p z : ℂ} (ha : Con a) (h0 : a ≠ 0) (hz : Con z) (t : ℝ) (hp : p = t * a) (h : ‖p‖ = ‖z‖) : Con p :=
  .line_circle con_zero ha con_zero con_zero hz h0.symm (mem_line.2 ⟨t, by rw [hp]; ring⟩) (by simpa [dist_eq_norm] using h)

theorem Con.neg {z : ℂ} (hz : Con z) : Con (-z) := by
  by_cases h : z = 0
  · rw [h, neg_zero]; exact con_zero
  · exact hz.on_line h hz (-1) (by push_cast; ring) (norm_neg z)

theorem Con.add {a b : ℂ} (ha : Con a) (hb : Con b) : Con (a + b) := by
  by_cases h : a = b
  · subst h
    by_cases h0 : a = 0
    · subst h0; simpa using con_zero
    · exact .line_circle con_zero ha ha con_zero ha (Ne.symm h0) (mem_line.2 ⟨2, by push_cast; ring⟩) (by simp [dist_eq_norm])
  · exact .circle_circle con_zero hb ha con_zero ha hb h (by simp [dist_eq_norm]) (by simp [dist_eq_norm])

theorem Con.sub {a b : ℂ} (ha : Con a) (hb : Con b) : Con (a - b) := by rw [sub_eq_add_neg]; exact ha.add hb.neg

theorem con_I : Con I := by
  have h2 : Con (1 + 1) := con_one.add con_one
  have h3 : Con ((√3 : ℝ) * I) := by
    have key : ∀ x : ℂ, x = 1 ∨ x = -1 → ‖(√3 : ℝ) * I - x‖ = ‖(1 + 1 : ℂ)‖ := by
      rintro x (rfl | rfl)
      all_goals
        rw [← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _), ← normSq_eq_norm_sq, ← normSq_eq_norm_sq, normSq_apply, normSq_apply]
        have := Real.mul_self_sqrt (show (0 : ℝ) ≤ 3 by norm_num)
        simp; nlinarith
    exact .circle_circle con_zero h2 con_one con_zero h2 con_one.neg (by norm_num) (by rw [dist_eq_norm, dist_eq_norm, key _ (.inl rfl), zero_sub, norm_neg])
      (by rw [dist_eq_norm, dist_eq_norm, key _ (.inr rfl), zero_sub, norm_neg])
  have h0 : √3 ≠ 0 := by positivity
  refine h3.on_line (by simp [h0]) con_one (√3)⁻¹ ?_ (by simp)
  rw [← mul_assoc, ← ofReal_mul, inv_mul_cancel₀ h0, ofReal_one, one_mul]

theorem Con.real_of_norm {z : ℂ} (hz : Con z) {x : ℝ} (h : |x| = ‖z‖) : Con (x : ℂ) :=
  con_one.on_line one_ne_zero hz x (by simp) (by simpa using h)

theorem Con.mul_I {x : ℝ} (hx : Con x) : Con (x * I) := con_I.on_line I_ne_zero hx x rfl (by simp)

theorem Con.of_mul_I {x : ℝ} (hx : Con (x * I)) : Con (x : ℂ) := hx.real_of_norm (by simp)

theorem real_mul {x y : ℝ} (hx : Con x) (hy : Con y) : Con ((x * y : ℝ) : ℂ) := by
  refine Con.of_mul_I ?_
  have h1 : Con ((y : ℂ) + (x * I - 1)) := hy.add (hx.mul_I.sub con_one)
  have hne : (x : ℂ) * I - 1 ≠ 0 := fun h => by simpa using congrArg re h
  refine .line_line con_zero con_I hy h1 I_ne_zero.symm (fun h => hne (by linear_combination -h)) ?_ (mem_line.2 ⟨x * y, by ring⟩)
    (mem_line.2 ⟨y, by push_cast; ring⟩)
  intro h
  have h2 : (y : ℂ) ∈ line[ℝ, (0 : ℂ), I] := h ▸ left_mem_affineSpan_pair ℝ _ _
  have h3 : (y : ℂ) + (x * I - 1) ∈ line[ℝ, (0 : ℂ), I] := h ▸ right_mem_affineSpan_pair ℝ _ _
  obtain ⟨s, hs⟩ := mem_line.1 h2
  obtain ⟨t, ht⟩ := mem_line.1 h3
  have h4 := congrArg re hs
  have h5 := congrArg re ht
  simp at h4 h5
  linarith

theorem real_inv {x : ℝ} (hx : Con x) : Con ((x⁻¹ : ℝ) : ℂ) := by
  by_cases h0 : x = 0
  · rw [h0, inv_zero, ofReal_zero]; exact con_zero
  have h1 : Con (I + (1 - x * I)) := con_I.add (con_one.sub hx.mul_I)
  have hne : 1 - (x : ℂ) * I ≠ 0 := fun h => by simpa using congrArg re h
  refine .line_line con_zero con_one con_I h1 zero_ne_one (fun h => hne (by linear_combination -h)) ?_ (mem_line.2 ⟨x⁻¹, by ring⟩) (mem_line.2 ⟨x⁻¹, ?_⟩)
  · intro h
    have h2 : I ∈ line[ℝ, (0 : ℂ), 1] := h ▸ left_mem_affineSpan_pair ℝ _ _
    obtain ⟨s, hs⟩ := mem_line.1 h2
    simpa using congrArg im hs
  · have : (x : ℂ) ≠ 0 := by exact_mod_cast h0
    push_cast; field_simp; ring

theorem Con.re {z : ℂ} (hz : Con z) : Con (z.re : ℂ) := by
  have hc : Con ((starRingEnd ℂ) z) := by
    refine .circle_circle (a := 0) (b := z) (c := 0) (a' := 1) (b' := z) (c' := 1) con_zero hz con_zero con_one hz con_one zero_ne_one ?_ ?_
    · simp [dist_eq_norm]
    · rw [dist_eq_norm, dist_comm, dist_eq_norm, ← RCLike.norm_conj, map_sub, conj_conj, map_one]
  have h2 : Con ((2 : ℝ) : ℂ) := by have := con_one.add con_one; norm_num at this ⊢; exact this
  have h3 : Con ((z.re * 2 : ℝ) : ℂ) := by
    have := hz.add hc
    rwa [add_conj, mul_comm] at this
  have := real_mul h3 (real_inv h2)
  rwa [mul_assoc, mul_inv_cancel₀ two_ne_zero, mul_one] at this

theorem Con.im {z : ℂ} (hz : Con z) : Con (z.im : ℂ) := by
  refine Con.of_mul_I ?_
  have := hz.sub hz.re
  rwa [show z - z.re = z.im * I by nth_rw 1 [← re_add_im z]; ring] at this

theorem con_mk {z : ℂ} (h1 : Con (z.re : ℂ)) (h2 : Con (z.im : ℂ)) : Con z := by
  rw [← re_add_im z]; exact h1.add h2.mul_I

theorem Con.mul {a b : ℂ} (ha : Con a) (hb : Con b) : Con (a * b) := by
  refine con_mk ?_ ?_
  · rw [mul_re, ofReal_sub]; exact (real_mul ha.re hb.re).sub (real_mul ha.im hb.im)
  · rw [mul_im, ofReal_add]; exact (real_mul ha.re hb.im).add (real_mul ha.im hb.re)

theorem Con.inv {a : ℂ} (ha : Con a) : Con a⁻¹ := by
  have hn : Con ((normSq a : ℝ) : ℂ) := by
    rw [normSq_apply, ofReal_add]; exact (real_mul ha.re ha.re).add (real_mul ha.im ha.im)
  refine con_mk ?_ ?_
  · rw [inv_re, div_eq_mul_inv]; exact real_mul ha.re (real_inv hn)
  · rw [inv_im, div_eq_mul_inv]
    refine real_mul ?_ (real_inv hn)
    rw [ofReal_neg]; exact ha.im.neg

theorem con_ratCast (q : ℚ) : Con (q : ℂ) := by
  have hn : ∀ n : ℕ, Con (n : ℂ) := fun n => by
    induction n with
    | zero => simpa using con_zero
    | succ n ih => push_cast; exact ih.add con_one
  have hz : ∀ n : ℤ, Con (n : ℂ) := fun n => by
    obtain ⟨m, rfl | rfl⟩ := n.eq_nat_or_neg
    · exact_mod_cast hn m
    · push_cast; exact (hn m).neg
  rw [Rat.cast_def, div_eq_mul_inv]; exact (hz _).mul (hn _).inv

theorem real_sqrt {x : ℝ} (hx : Con ((x ^ 2 : ℝ) : ℂ)) : Con (x : ℂ) := by
  refine Con.of_mul_I ?_
  have hh : Con (((2 : ℝ)⁻¹ : ℝ) : ℂ) := by simpa using con_ratCast (2⁻¹)
  have hc : Con (((x ^ 2 - 1) * 2⁻¹ : ℝ) : ℂ) := real_mul (by rw [ofReal_sub]; simpa using hx.sub con_one) hh
  refine .line_circle con_zero con_I hc hc hx I_ne_zero.symm (mem_line.2 ⟨x, by ring⟩) ?_
  rw [dist_eq_norm, dist_eq_norm, ← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _), ← normSq_eq_norm_sq, ← normSq_eq_norm_sq, normSq_apply,
    normSq_apply]
  simp only [sub_re, sub_im, mul_re, mul_im, ofReal_re, ofReal_im, I_re, I_im]
  ring

theorem Con.sqrt {z : ℂ} (hz : Con (z ^ 2)) : Con z := by
  have hn : Con ((‖z ^ 2‖ : ℝ) : ℂ) := hz.real_of_norm (by rw [abs_of_nonneg (norm_nonneg _)])
  have hh : Con (((2 : ℝ)⁻¹ : ℝ) : ℂ) := by simpa using con_ratCast (2⁻¹)
  have e : ‖z ^ 2‖ = z.re ^ 2 + z.im ^ 2 := by rw [norm_pow, ← normSq_eq_norm_sq, normSq_apply]; ring
  have e2 : (z ^ 2).re = z.re ^ 2 - z.im ^ 2 := by rw [sq, mul_re]; ring
  refine con_mk (real_sqrt ?_) (real_sqrt ?_)
  · have := real_mul (x := ‖z ^ 2‖ + (z ^ 2).re) (by rw [ofReal_add]; exact hn.add hz.re) hh
    rw [e, e2] at this; convert this using 2; ring
  · have := real_mul (x := ‖z ^ 2‖ - (z ^ 2).re) (by rw [ofReal_sub]; exact hn.sub hz.re) hh
    rw [e, e2] at this; convert this using 2; ring

/-- Roots of quadratic polynomials with constructible coefficients. -/
theorem Con.quadratic {x T P : ℂ} (hT : Con T) (hP : Con P) (h : x ^ 2 - T * x + P = 0) : Con x := by
  have h2 : Con (2 : ℂ) := by simpa using con_ratCast 2
  have h1 : Con ((2 * x - T) ^ 2) := by
    have : (2 * x - T) ^ 2 = T * T - 2 * 2 * P := by linear_combination 4 * h
    rw [this]; exact (hT.mul hT).sub ((h2.mul h2).mul hP)
  have h3 := (h1.sqrt.add hT).mul h2.inv
  rwa [show (2 * x - T + T) * 2⁻¹ = x by ring] at h3

/-! ### Towers of quadratic extensions -/

/-- Subfields of `ℂ` that are reached from `ℚ` by adjoining square roots, one after the other. -/
inductive Tower : IntermediateField ℚ ℂ → Prop
  | bot : Tower ⊥
  | step {F : IntermediateField ℚ ℂ} {z : ℂ} : Tower F → z ^ 2 ∈ F → Tower (F ⊔ IntermediateField.adjoin ℚ {z})

theorem Tower.sup {F G : IntermediateField ℚ ℂ} (hF : Tower F) (hG : Tower G) : Tower (F ⊔ G) := by
  induction hG with
  | bot => rwa [sup_bot_eq]
  | @step G z _ hz ih => rw [← sup_assoc]; exact .step ih (le_sup_right (a := F) hz)

theorem Tower.finrank {F : IntermediateField ℚ ℂ} (hF : Tower F) : ∃ k, Module.finrank ℚ F = 2 ^ k := by
  induction hF with
  | bot => exact ⟨0, by simp⟩
  | @step F z _ hz ih =>
    obtain ⟨k, hk⟩ := ih
    have hz' : IsIntegral F z := ⟨Polynomial.X ^ 2 - Polynomial.C ⟨z ^ 2, hz⟩, Polynomial.monic_X_pow_sub_C _ two_ne_zero, by
      simp⟩
    have h1 : Module.finrank F (IntermediateField.adjoin F {z}) ≤ 2 := by
      rw [IntermediateField.adjoin.finrank hz']
      have hm : (Polynomial.X ^ 2 - Polynomial.C (⟨z ^ 2, hz⟩ : F)).Monic := Polynomial.monic_X_pow_sub_C _ two_ne_zero
      refine (Polynomial.natDegree_le_of_dvd (minpoly.dvd F z ?_) hm.ne_zero).trans_eq (Polynomial.natDegree_X_pow_sub_C _)
      simp
    have h2 : 0 < Module.finrank F (IntermediateField.adjoin F {z}) := by
      rw [IntermediateField.adjoin.finrank hz']; exact minpoly.natDegree_pos hz'
    have h3 : Module.finrank ℚ ((IntermediateField.adjoin F {z}).restrictScalars ℚ) = 2 ^ k * Module.finrank F (IntermediateField.adjoin F {z}) := by
      rw [← hk]; exact (Module.finrank_mul_finrank ℚ F (IntermediateField.adjoin F {z})).symm
    have h4 : (IntermediateField.adjoin F {z}).restrictScalars ℚ = F ⊔ IntermediateField.adjoin ℚ {z} :=
      IntermediateField.restrictScalars_adjoin_eq_sup _ _ _
    rw [h4] at h3
    interval_cases h : Module.finrank F (IntermediateField.adjoin F {z})
    · exact ⟨k, by rw [h3, mul_one]⟩
    · exact ⟨k + 1, by rw [h3, pow_succ]⟩

/-- Numbers that lie in such a tower. -/
def InTower (z : ℂ) : Prop := ∃ F, Tower F ∧ z ∈ F

theorem InTower.map₂ {a b c : ℂ} (ha : InTower a) (hb : InTower b) (h : ∀ F : IntermediateField ℚ ℂ, a ∈ F → b ∈ F → c ∈ F) : InTower c := by
  obtain ⟨F, hF, h1⟩ := ha
  obtain ⟨G, hG, h2⟩ := hb
  exact ⟨F ⊔ G, hF.sup hG, h _ (le_sup_left (a := F) h1) (le_sup_right (a := F) h2)⟩

theorem InTower.add {a b : ℂ} (ha : InTower a) (hb : InTower b) : InTower (a + b) := ha.map₂ hb fun F h1 h2 => F.add_mem h1 h2
theorem InTower.sub {a b : ℂ} (ha : InTower a) (hb : InTower b) : InTower (a - b) := ha.map₂ hb fun F h1 h2 => F.sub_mem h1 h2
theorem InTower.mul {a b : ℂ} (ha : InTower a) (hb : InTower b) : InTower (a * b) := ha.map₂ hb fun F h1 h2 => F.mul_mem h1 h2
theorem InTower.div {a b : ℂ} (ha : InTower a) (hb : InTower b) : InTower (a / b) := ha.map₂ hb fun F h1 h2 => F.div_mem h1 h2

theorem inTower_ratCast (q : ℚ) : InTower (q : ℂ) := ⟨⊥, .bot, (⊥ : IntermediateField ℚ ℂ).algebraMap_mem q⟩

theorem InTower.sqrt {a : ℂ} (ha : InTower (a ^ 2)) : InTower a := by
  obtain ⟨F, hF, h⟩ := ha
  exact ⟨_, hF.step h, le_sup_right (a := F) (IntermediateField.mem_adjoin_simple_self ℚ a)⟩

/-- Real numbers in a tower. -/
def RT (x : ℝ) : Prop := InTower (x : ℂ)

theorem RT.add {a b : ℝ} (ha : RT a) (hb : RT b) : RT (a + b) := by rw [RT, ofReal_add]; exact InTower.add ha hb
theorem RT.sub {a b : ℝ} (ha : RT a) (hb : RT b) : RT (a - b) := by rw [RT, ofReal_sub]; exact InTower.sub ha hb
theorem RT.mul {a b : ℝ} (ha : RT a) (hb : RT b) : RT (a * b) := by rw [RT, ofReal_mul]; exact InTower.mul ha hb
theorem RT.div {a b : ℝ} (ha : RT a) (hb : RT b) : RT (a / b) := by rw [RT, ofReal_div]; exact InTower.div ha hb
theorem RT.sqrt {a : ℝ} (ha : RT (a ^ 2)) : RT a := by rw [RT, ofReal_pow] at ha; exact InTower.sqrt ha
theorem rt_rat (q : ℚ) : RT q := by rw [RT, ofReal_ratCast]; exact inTower_ratCast q

theorem RT.quadratic {x a b c : ℝ} (ha : RT a) (hb : RT b) (hc : RT c) (h0 : a ≠ 0) (h : a * x ^ 2 + b * x + c = 0) : RT x := by
  have h2 : RT 2 := by exact_mod_cast rt_rat 2
  have h4 : RT 4 := by exact_mod_cast rt_rat 4
  have h1 : RT ((2 * a * x + b) ^ 2) := by
    rw [show (2 * a * x + b) ^ 2 = b * b - 4 * a * c by linear_combination 4 * a * h]
    exact (hb.mul hb).sub ((h4.mul ha).mul hc)
  have h3 := (h1.sqrt.sub hb).div (h2.mul ha)
  rwa [show (2 * a * x + b - b) / (2 * a) = x by field_simp; ring] at h3

/-- The intersection of a line and a circle, in coordinates. -/
theorem line_circle_rt {x y a b c d e f : ℝ} (ha : RT a) (hb : RT b) (hc : RT c) (hd : RT d) (he : RT e) (hf : RT f) (h0 : a ≠ 0 ∨ b ≠ 0)
    (h1 : a * x + b * y = c) (h2 : x ^ 2 + y ^ 2 + d * x + e * y + f = 0) : RT x ∧ RT y := by
  have key : ∀ {x y a b d e : ℝ}, RT a → RT b → RT d → RT e → b ≠ 0 → a * x + b * y = c → x ^ 2 + y ^ 2 + d * x + e * y + f = 0 →
      RT x ∧ RT y := by
    intro x y a b d e ha hb hd he h0 h1 h2
    have r2 : RT 2 := by exact_mod_cast rt_rat 2
    have hx : RT x := by
      refine RT.quadratic (a := a * a + b * b) (b := b * b * d - 2 * a * c - a * b * e) (c := c * c + b * c * e + b * b * f)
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

theorem line_eq {a b p : ℂ} (h : p ∈ line[ℝ, a, b]) : (b.im - a.im) * p.re + (a.re - b.re) * p.im = (b.im - a.im) * a.re + (a.re - b.re) * a.im := by
  obtain ⟨t, rfl⟩ := mem_line.1 h
  simp; ring

theorem circle_eq {p c d e : ℂ} (h : dist p c = dist d e) :
    (p.re - c.re) ^ 2 + (p.im - c.im) ^ 2 = (d.re - e.re) ^ 2 + (d.im - e.im) ^ 2 := by
  rw [dist_eq_norm, dist_eq_norm, ← sq_eq_sq₀ (norm_nonneg _) (norm_nonneg _), ← normSq_eq_norm_sq, ← normSq_eq_norm_sq, normSq_apply,
    normSq_apply] at h
  simp only [sub_re, sub_im] at h
  linarith

theorem ne_coord {a b : ℂ} (h : a ≠ b) : b.im - a.im ≠ 0 ∨ a.re - b.re ≠ 0 := by
  by_contra hc
  push Not at hc
  exact h (Complex.ext (by linarith) (by linarith))

/-- The coordinates of constructible points lie in towers of quadratic extensions. -/
theorem Con.tower {z : ℂ} (hz : Con z) : RT z.re ∧ RT z.im := by
  have r0 : RT 0 := by exact_mod_cast rt_rat 0
  have r1 : RT 1 := by exact_mod_cast rt_rat 1
  have r2 : RT 2 := by exact_mod_cast rt_rat 2
  induction hz with
  | given h =>
    rcases h with rfl | h
    · simpa using r0
    · rw [Set.mem_singleton_iff.1 h]; simpa using ⟨r1, r0⟩
  | @line_line a b c d p _ _ _ _ hab hcd hne h1 h2 ia ib ic id =>
    have e1 := line_eq h1
    have e2 := line_eq h2
    set u := b.im - a.im with hu
    set v := a.re - b.re with hv
    set u' := d.im - c.im with hu'
    set v' := c.re - d.re with hv'
    have ru : RT u := ib.2.sub ia.2
    have rv : RT v := ia.1.sub ib.1
    have ru' : RT u' := id.2.sub ic.2
    have rv' : RT v' := ic.1.sub id.1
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
    refine line_circle_rt (d := (0 - 2) * c.re) (e := (0 - 2) * c.im)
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
    exact line_circle_rt (r2.mul (ic'.1.sub ic.1)) (r2.mul (ic'.2.sub ic.2)) (rf'.sub rf) ((r0.sub r2).mul ic.1) ((r0.sub r2).mul ic.2) rf h0
      (by linear_combination e1 - e2) (by linear_combination e1)

theorem Con.inTower {z : ℂ} (hz : Con z) : InTower z := by
  have hI : InTower I := InTower.sqrt (by rw [I_sq]; simpa using inTower_ratCast (-1))
  have := InTower.add hz.tower.1 (InTower.mul hz.tower.2 hI)
  rwa [re_add_im] at this

/-! ### Galois extensions of degree a power of two -/

theorem con_of_galois {K : IntermediateField ℚ ℂ} [FiniteDimensional ℚ K] [IsGalois ℚ K] {k : ℕ} (hk : Module.finrank ℚ K = 2 ^ k) :
    ∀ m ≤ k, ∀ H : Subgroup Gal(K/ℚ), Nat.card H = 2 ^ (k - m) → ∀ x : K, (∀ σ ∈ H, σ x = x) → Con (x : ℂ) := by
  have hG : Nat.card Gal(K/ℚ) = 2 ^ k := by rw [IsGalois.card_aut_eq_finrank, hk]
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  intro m
  induction m with
  | zero =>
    intro _ H hH x hx
    have hT : H = ⊤ := Subgroup.eq_top_of_card_eq H (by rw [hH, hG, Nat.sub_zero])
    obtain ⟨q, hq⟩ := IntermediateField.mem_bot.1 ((IsGalois.mem_bot_iff_fixed x).2 fun σ => hx σ (by rw [hT]; trivial))
    have : (x : ℂ) = (q : ℂ) := by rw [← hq]; simp
    rw [this]; exact con_ratCast q
  | succ m ih =>
    intro hm H hH x hx
    obtain ⟨H', hH', hle⟩ := Sylow.exists_subgroup_card_pow_succ (p := 2) (n := k - (m + 1)) (by rw [hG]; exact pow_dvd_pow 2 (by omega)) hH
    have hidx : (H.subgroupOf H').index = 2 := by
      have h1 := Subgroup.card_mul_index (H.subgroupOf H')
      rw [Nat.card_congr (Subgroup.subgroupOfEquivOfLe hle).toEquiv, hH, hH', pow_succ] at h1
      exact Nat.eq_of_mul_eq_mul_left (by positivity) h1
    have hmul : ∀ a ∈ H', ∀ b ∈ H', (a * b ∈ H ↔ (a ∈ H ↔ b ∈ H)) := by
      intro a ha b hb
      have := Subgroup.mul_mem_iff_of_index_two hidx (a := ⟨a, ha⟩) (b := ⟨b, hb⟩)
      simpa [Subgroup.mem_subgroupOf] using this
    obtain ⟨σ, hσ, hσH⟩ : ∃ σ ∈ H', σ ∉ H := by
      by_contra hcon
      push Not at hcon
      have : H = H' := le_antisymm hle hcon
      rw [this, hH'] at hH
      have := Nat.pow_right_injective le_rfl hH; omega
    have hcard : Nat.card H' = 2 ^ (k - m) := by rw [hH', show k - (m + 1) + 1 = k - m by omega]
    -- the elements outside `H` all act on `x` like `σ`
    have hout : ∀ τ ∈ H', τ ∉ H → τ x = σ x := by
      intro τ hτ hτH
      have h1 : σ⁻¹ * τ ∈ H := (hmul _ (H'.inv_mem hσ) _ hτ).2 (by rw [H.inv_mem_iff]; tauto)
      have h2 := hx _ h1
      rw [AlgEquiv.mul_apply] at h2
      have h3 := congrArg σ h2
      rwa [← AlgEquiv.mul_apply, mul_inv_cancel, AlgEquiv.one_apply] at h3
    have hact : ∀ τ ∈ H', (τ x = x ∧ τ (σ x) = σ x) ∨ (τ x = σ x ∧ τ (σ x) = x) := by
      intro τ hτ
      by_cases h : τ ∈ H
      · exact .inl ⟨hx τ h, hout (τ * σ) (H'.mul_mem hτ hσ) (by rw [hmul _ hτ _ hσ]; tauto)⟩
      · exact .inr ⟨hout τ hτ h, hx (τ * σ) (by rw [hmul _ hτ _ hσ]; tauto)⟩
    have hT := ih (by omega) H' hcard (x + σ x) fun τ hτ => by
      rw [map_add]; rcases hact τ hτ with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> rw [h1, h2]; ring
    have hP := ih (by omega) H' hcard (x * σ x) fun τ hτ => by
      rw [map_mul]; rcases hact τ hτ with ⟨h1, h2⟩ | ⟨h1, h2⟩ <;> rw [h1, h2]; ring
    refine Con.quadratic hT hP ?_
    push_cast; ring

/-! ### Regular polygons -/

theorem finrank_zeta {n : ℕ} (hn : 0 < n) {ζ : ℂ} (hζ : IsPrimitiveRoot ζ n) :
    Module.finrank ℚ (IntermediateField.adjoin ℚ {ζ}) = n.totient := by
  rw [IntermediateField.adjoin.finrank (hζ.isIntegral hn).tower_top, ← Polynomial.cyclotomic_eq_minpoly_rat hζ hn, Polynomial.natDegree_cyclotomic]

theorem con_zeta {n : ℕ} (hn : 0 < n) {ζ : ℂ} (hζ : IsPrimitiveRoot ζ n) : Con ζ ↔ ∃ k, n.totient = 2 ^ k := by
  haveI : NeZero n := ⟨hn.ne'⟩
  constructor
  · intro h
    obtain ⟨F, hF, hz⟩ := h.inTower
    obtain ⟨k, hk⟩ := hF.finrank
    have h1 : IntermediateField.adjoin ℚ {ζ} ≤ F := by rw [IntermediateField.adjoin_simple_le_iff]; exact hz
    have h2 := IntermediateField.finrank_dvd_of_le_right h1
    rw [finrank_zeta hn hζ, hk, Nat.dvd_prime_pow Nat.prime_two] at h2
    obtain ⟨j, -, hj⟩ := h2
    exact ⟨j, hj⟩
  · rintro ⟨k, hk⟩
    haveI : IsCyclotomicExtension {n} ℚ (IntermediateField.adjoin ℚ {ζ}) := hζ.intermediateField_adjoin_isCyclotomicExtension ℚ
    haveI : FiniteDimensional ℚ (IntermediateField.adjoin ℚ {ζ}) := IsCyclotomicExtension.finiteDimensional {n} ℚ _
    haveI : IsGalois ℚ (IntermediateField.adjoin ℚ {ζ}) := IsCyclotomicExtension.isGalois {n} ℚ _
    refine con_of_galois (k := k) (by rw [finrank_zeta hn hζ, hk]) k le_rfl ⊥ (by simp) ⟨ζ, IntermediateField.mem_adjoin_simple_self ℚ ζ⟩ ?_
    intro σ hσ
    rw [Subgroup.mem_bot.1 hσ]; rfl

/-- The numbers whose totient is a power of two. -/
theorem totient_pow_two_iff {n : ℕ} (hn : 0 < n) : (∃ k, n.totient = 2 ^ k) ↔
    ∃ (a : ℕ) (s : Finset ℕ), (∀ p ∈ s, p.Prime ∧ ∃ m, p = 2 ^ 2 ^ m + 1) ∧ n = 2 ^ a * ∏ p ∈ s, p := by
  constructor
  · rintro ⟨k, hk⟩
    refine ⟨n.factorization 2, n.primeFactors.erase 2, fun p hp => ?_, ?_⟩
    · obtain ⟨hp2, hp⟩ := Finset.mem_erase.1 hp
      have hpp := Nat.prime_of_mem_primeFactors hp
      have h1 := Nat.totient_dvd_of_dvd (Nat.dvd_of_mem_primeFactors hp)
      rw [Nat.totient_prime hpp, hk, Nat.dvd_prime_pow Nat.prime_two] at h1
      obtain ⟨j, -, hj⟩ := h1
      have h2 := hpp.two_le
      have h3 : p = 2 ^ j + 1 := by omega
      have h4 : j ≠ 0 := by rintro rfl; norm_num at h3; exact hp2 h3
      obtain ⟨m, rfl⟩ := Nat.pow_of_pow_add_prime one_lt_two h4 (h3 ▸ hpp)
      exact ⟨hpp, m, h3⟩
    · have h1 : ∀ p ∈ n.primeFactors.erase 2, p ^ n.factorization p = p := by
        intro p hp
        obtain ⟨hp2, hp⟩ := Finset.mem_erase.1 hp
        have hpp := Nat.prime_of_mem_primeFactors hp
        have h2 : n.factorization p ≠ 0 := (hpp.factorization_pos_of_dvd hn.ne' (Nat.dvd_of_mem_primeFactors hp)).ne'
        have h3 : ¬ 2 ≤ n.factorization p := by
          intro h
          have h4 := Nat.totient_dvd_of_dvd ((hpp.pow_dvd_iff_le_factorization hn.ne').2 h)
          rw [Nat.totient_prime_pow hpp two_pos, hk] at h4
          have h5 : p ∣ 2 ^ k := (dvd_mul_right _ _).trans (by simpa using h4)
          exact hp2 ((Nat.prime_dvd_prime_iff_eq hpp Nat.prime_two).1 (hpp.dvd_of_dvd_pow h5))
        rw [show n.factorization p = 1 by omega, pow_one]
      have h2 : n = ∏ p ∈ n.primeFactors, p ^ n.factorization p := (Nat.prod_factorization_pow_eq_self hn.ne').symm
      rw [← Finset.prod_congr rfl h1]
      by_cases h : 2 ∈ n.primeFactors
      · rw [Finset.mul_prod_erase _ (fun p => p ^ n.factorization p) h]; exact h2
      · rw [Finset.erase_eq_of_notMem h, Finsupp.notMem_support_iff.1 (by simpa using h), pow_zero, one_mul]; exact h2
  · rintro ⟨a, s, hs, rfl⟩
    clear hn
    induction s using Finset.induction_on with
    | empty =>
      rcases Nat.eq_zero_or_pos a with rfl | ha
      · exact ⟨0, by simp⟩
      · exact ⟨a - 1, by rw [Finset.prod_empty, mul_one, Nat.totient_prime_pow Nat.prime_two ha]; simp⟩
    | @insert p s hp ih =>
      obtain ⟨k, hk⟩ := ih fun q hq => hs q (Finset.mem_insert_of_mem hq)
      obtain ⟨hpp, m, hm⟩ := hs p (Finset.mem_insert_self _ _)
      have hp2 : p ≠ 2 := by
        rintro rfl
        have : 2 ^ 2 ^ m = 1 := by omega
        simp at this
      have hc : Nat.Coprime p (2 ^ a * ∏ q ∈ s, q) := by
        rw [hpp.coprime_iff_not_dvd, hpp.dvd_mul, not_or]
        constructor
        · intro h; exact hp2 ((Nat.prime_dvd_prime_iff_eq hpp Nat.prime_two).1 (hpp.dvd_of_dvd_pow h))
        · intro h
          obtain ⟨q, hq, hpq⟩ := (Prime.dvd_finsetProd_iff hpp.prime _).1 h
          rw [(Nat.prime_dvd_prime_iff_eq hpp (hs q (Finset.mem_insert_of_mem hq)).1).1 hpq] at hp
          exact hp hq
      refine ⟨2 ^ m + k, ?_⟩
      rw [Finset.prod_insert hp, mul_left_comm, Nat.totient_mul hc, hk, Nat.totient_prime hpp, hm, Nat.add_sub_cancel, pow_add]

/-- The points `v 0, …, v (n - 1)` are the consecutive vertices of a regular `n`-gon: they arise from one point `v 0 ≠ c` by rotations about
the centre `c` through multiples of the angle `2π/n`. -/
def IsRegularPolygon (n : ℕ) (v : ℕ → ℂ) : Prop :=
  ∃ c r : ℂ, r ≠ 0 ∧ ∀ j < n, v j = c + r * exp (2 * Real.pi * I * (j / n))

/-- Q268132, **Gauss–Wantzel theorem**: for `n ≥ 3`, a regular polygon with `n` sides can be constructed with compass and straightedge (from two
points) if and only if `n` is the product of a power of two and distinct Fermat primes, that is, primes of the form `2 ^ 2 ^ m + 1`. -/
theorem gauss_wantzel {n : ℕ} (hn : 3 ≤ n) : (∃ v : ℕ → ℂ, IsRegularPolygon n v ∧ ∀ j < n, Con (v j)) ↔
    ∃ (a : ℕ) (s : Finset ℕ), (∀ p ∈ s, p.Prime ∧ ∃ m, p = 2 ^ 2 ^ m + 1) ∧ n = 2 ^ a * ∏ p ∈ s, p := by
  have hζ := Complex.isPrimitiveRoot_exp n (by omega)
  set ζ := exp (2 * Real.pi * I / n) with hz
  have hpow : ∀ j : ℕ, exp (2 * Real.pi * I * (j / n)) = ζ ^ j := fun j => by
    rw [hz, ← Complex.exp_nat_mul]; congr 1; ring
  rw [← totient_pow_two_iff (by omega), ← con_zeta (by omega) hζ]
  constructor
  · rintro ⟨v, ⟨c, r, hr, hv⟩, hcon⟩
    simp only [hpow] at hv
    have hsum : ∑ j ∈ Finset.range n, v j = n * c := by
      rw [Finset.sum_congr rfl fun j hj => hv j (Finset.mem_range.1 hj), Finset.sum_add_distrib, ← Finset.mul_sum,
        hζ.geom_sum_eq_zero (by omega)]
      simp
    have hs : ∀ m ≤ n, Con (∑ j ∈ Finset.range m, v j) := by
      intro m
      induction m with
      | zero => intro _; simpa using con_zero
      | succ m ih => intro hm; rw [Finset.sum_range_succ]; exact (ih (by omega)).add (hcon m (by omega))
    have hn0 : (n : ℂ) ≠ 0 := by exact_mod_cast (show n ≠ 0 by omega)
    have hc : Con c := by
      have h1 := (hs n le_rfl).mul (con_ratCast n).inv
      rw [hsum] at h1
      have : (n : ℂ) * c * ((n : ℚ) : ℂ)⁻¹ = c := by push_cast; field_simp
      rwa [this] at h1
    have h0 := (hcon 0 (by omega)).sub hc
    have h1 := (hcon 1 (by omega)).sub hc
    rw [hv 0 (by omega), pow_zero, mul_one, add_sub_cancel_left] at h0
    rw [hv 1 (by omega), pow_one, add_sub_cancel_left] at h1
    have := h1.mul h0.inv
    rwa [show r * ζ * r⁻¹ = ζ by field_simp] at this
  · intro h
    refine ⟨fun j => ζ ^ j, ⟨0, 1, one_ne_zero, fun j _ => by rw [hpow]; ring⟩, fun j hj => ?_⟩
    change Con (ζ ^ j)
    clear hj
    induction j with
    | zero => simpa using con_one
    | succ j ih => rw [pow_succ]; exact ih.mul h

/-! ### Angles -/

/-- Q733081, **Impossibility of angle trisection**: there is no construction with compass and straightedge that divides every given angle into
three equal parts. There are constructible points `o`, `a`, `b` such that no point `p ≠ o` with `3 ∠ a o p = ∠ a o b` (oriented angles)
is constructible. Here `∠ a o b = 60°`. All points of the plane are allowed for `p`, in particular those with `∠ a o p = 20°`. -/
theorem no_trisection : ∃ o a b : ℂ, Con o ∧ Con a ∧ Con b ∧ a ≠ o ∧ b ≠ o ∧
    ∀ p : ℂ, p ≠ o → 3 • (((p - o) / (a - o)).arg : Real.Angle) = (((b - o) / (a - o)).arg : Real.Angle) → ¬ Con p := by
  have h3 := Complex.isPrimitiveRoot_exp 3 (by norm_num)
  have c3 : Con (exp (2 * Real.pi * I / 3)) := by
    have := (con_zeta (n := 3) (by norm_num) h3).2 ⟨1, by decide⟩
    simpa using this
  refine ⟨0, 1, -(exp (2 * Real.pi * I / 3)) ^ 2, con_zero, con_one, (by rw [sq]; exact (c3.mul c3).neg), one_ne_zero, by simp [exp_ne_zero],
    fun p hp h hcon => ?_⟩
  set w := exp (2 * Real.pi * I / 3) with hw
  have hw1 : ‖-w ^ 2‖ = 1 := by
    have : ‖w‖ = 1 := by simpa using h3.norm'_eq_one (by norm_num)
    rw [norm_neg, norm_pow, this, one_pow]
  simp only [sub_zero, div_one] at h hp
  have hb0 : -w ^ 2 ≠ 0 := by rw [← norm_ne_zero_iff, hw1]; exact one_ne_zero
  have h1 : ((p ^ 3).arg : Real.Angle) = ((-w ^ 2).arg : Real.Angle) := by
    rw [← h, pow_succ, sq, arg_mul_coe_angle (mul_ne_zero hp hp) hp, arg_mul_coe_angle hp hp]; abel
  rw [arg_coe_angle_eq_iff, arg_eq_arg_iff (pow_ne_zero 3 hp) hb0, hw1] at h1
  -- the point of the ray at distance `1` from the vertex
  have hr : (‖p‖ : ℂ) ≠ 0 := by exact_mod_cast norm_ne_zero_iff.2 hp
  have hu : (p * (‖p‖ : ℂ)⁻¹) ^ 3 = -w ^ 2 := by
    rw [← h1, norm_pow]; push_cast; field_simp
  have cu : Con (p * (‖p‖ : ℂ)⁻¹) := hcon.mul (hcon.real_of_norm (abs_of_nonneg (norm_nonneg _))).inv
  set u := p * (‖p‖ : ℂ)⁻¹
  have hw3 : w ^ 3 = 1 := by simpa using h3.pow_eq_one
  have h9 : IsPrimitiveRoot (u ^ 2) (3 ^ (1 + 1)) := by
    refine IsPrimitiveRoot.iff_orderOf.2 (orderOf_eq_prime_pow (fun h => ?_) ?_)
    · have h4 : w ^ 4 = 1 := by
        have : (u ^ 2) ^ 3 ^ 1 = (u ^ 3) ^ 2 := by ring
        rw [this, hu] at h; linear_combination h
      have h5 : w = 1 := by linear_combination h4 - w * hw3
      exact h3.ne_one (by norm_num) (by simpa using h5)
    · have : (u ^ 2) ^ 3 ^ (1 + 1) = (u ^ 3) ^ 6 := by ring
      rw [this, hu]; linear_combination (w ^ 9 + w ^ 6 + w ^ 3 + 1) * hw3
  obtain ⟨k, hk⟩ := (con_zeta (by norm_num) h9).1 (by rw [sq]; exact cu.mul cu)
  have h6 : Nat.totient (3 ^ (1 + 1)) = 6 := by decide
  rw [h6] at hk
  have h7 : 3 ∣ 2 ^ k := ⟨2, by omega⟩
  have := Nat.prime_three.dvd_of_dvd_pow h7
  omega

end Thousand.Constructible
