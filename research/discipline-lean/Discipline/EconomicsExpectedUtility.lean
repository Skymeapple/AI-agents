import Mathlib

/-! # The von Neumann-Morgenstern theorem (57) -/

namespace Discipline.ExpectedUtility

open Finset

variable {E : Type*} [AddCommGroup E] [Module ℝ E]

/-- The compound lottery: `p` with probability `a`, otherwise `q`. -/
def mix (a : ℝ) (p q : E) : E := a • p + (1 - a) • q

/-- Strict preference. -/
def Strict (R : E → E → Prop) (p q : E) : Prop := R p q ∧ ¬ R q p

/-- The von Neumann-Morgenstern conditions for a preference `R p q` ("`p` is at least as good as `q`")
on a convex set `C` of lotteries. -/
structure VNM (C : Set E) (R : E → E → Prop) : Prop where
  /-- completeness -/
  total : ∀ p ∈ C, ∀ q ∈ C, R p q ∨ R q p
  /-- transitivity -/
  trans : ∀ p ∈ C, ∀ q ∈ C, ∀ r ∈ C, R p q → R q r → R p r
  /-- independence -/
  indep : ∀ p ∈ C, ∀ q ∈ C, ∀ r ∈ C, ∀ a, 0 < a → a ≤ 1 → (R p q ↔ R (mix a p r) (mix a q r))
  /-- the Archimedean condition (continuity) -/
  arch : ∀ p ∈ C, ∀ q ∈ C, ∀ r ∈ C, Strict R p q → Strict R q r →
    (∃ a, 0 < a ∧ a < 1 ∧ Strict R (mix a p r) q) ∧ ∃ b, 0 < b ∧ b < 1 ∧ Strict R q (mix b p r)

section General

variable {C : Set E} {R : E → E → Prop}

theorem mix_mem (hC : Convex ℝ C) {p q : E} (hp : p ∈ C) (hq : q ∈ C) {a : ℝ} (h0 : 0 ≤ a)
    (h1 : a ≤ 1) : mix a p q ∈ C := hC hp hq h0 (sub_nonneg.2 h1) (by ring)

theorem mix_comm (a : ℝ) (p q : E) : mix a p q = mix (1 - a) q p := by
  unfold mix; rw [sub_sub_cancel, add_comm]

theorem mix_self (a : ℝ) (p : E) : mix a p p = p := by
  unfold mix; rw [← add_smul]; simp

theorem mix_one (p q : E) : mix 1 p q = p := by simp [mix]
theorem mix_zero (p q : E) : mix 0 p q = q := by simp [mix]

theorem mix_mix (t a b : ℝ) (p q : E) :
    mix t (mix a p q) (mix b p q) = mix (t * a + (1 - t) * b) p q := by
  unfold mix; module

namespace VNM

variable (h : VNM C R)
include h

theorem refl {p : E} (hp : p ∈ C) : R p p := or_self_iff.1 (h.total p hp p hp)

theorem strict_iff {p q : E} (hp : p ∈ C) (hq : q ∈ C) : Strict R p q ↔ ¬ R q p :=
  ⟨fun h1 => h1.2, fun h1 => ⟨(h.total p hp q hq).resolve_right h1, h1⟩⟩

theorem left {p q r : E} (hp : p ∈ C) (hq : q ∈ C) (hr : r ∈ C) {a : ℝ} (h0 : 0 ≤ a)
    (h1 : a ≤ 1) (hpq : R p q) : R (mix a p r) (mix a q r) := by
  rcases h0.eq_or_lt with rfl | h0
  · simpa [mix_zero] using h.refl hr
  · exact (h.indep p hp q hq r hr a h0 h1).1 hpq

theorem right {p q r : E} (hp : p ∈ C) (hq : q ∈ C) (hr : r ∈ C) {a : ℝ} (h0 : 0 ≤ a)
    (h1 : a ≤ 1) (hpq : R p q) : R (mix a r p) (mix a r q) := by
  rw [mix_comm a r p, mix_comm a r q]
  exact h.left hp hq hr (by linarith) (by linarith) hpq

theorem strict_mix (hC : Convex ℝ C) {B W : E} (hB : B ∈ C) (hW : W ∈ C) (hBW : Strict R B W)
    {a b : ℝ} (hb : 0 ≤ b) (hab : b < a) (ha : a ≤ 1) : Strict R (mix a B W) (mix b B W) := by
  have ha0 : 0 < a := hb.trans_lt hab
  have hm := mix_mem hC hB hW ha0.le ha
  have h1 : Strict R (mix a B W) W := by
    rw [h.strict_iff hm hW]
    intro hc
    refine hBW.2 ((h.indep W hW B hB W hW a ha0 ha).2 ?_)
    rwa [mix_self]
  rw [h.strict_iff hm (mix_mem hC hB hW hb (hab.le.trans ha))]
  intro hc
  refine h1.2 ((h.indep W hW _ hm _ hm (1 - b / a) ?_ ?_).2 ?_)
  · rw [sub_pos, div_lt_one ha0]; exact hab
  · linarith [div_nonneg hb ha0.le]
  · rw [mix_self, ← mix_comm]
    have : mix (b / a) (mix a B W) W = mix b B W := by
      have := mix_mix (b / a) a 0 B W
      rw [mix_zero] at this
      rw [this]; congr 1; field_simp; ring
    rwa [this]

theorem le_of_mix (hC : Convex ℝ C) {B W : E} (hB : B ∈ C) (hW : W ∈ C) (hBW : Strict R B W)
    {a b : ℝ} (ha0 : 0 ≤ a) (ha : a ≤ 1) (hb0 : 0 ≤ b) (hb : b ≤ 1) :
    R (mix a B W) (mix b B W) ↔ b ≤ a := by
  constructor
  · intro h1
    by_contra hc
    exact (h.strict_mix hC hB hW hBW ha0 (not_le.1 hc) hb).2 h1
  · intro h1
    rcases h1.eq_or_lt with rfl | h1
    · exact h.refl (mix_mem hC hB hW ha0 ha)
    · exact (h.strict_mix hC hB hW hBW hb0 h1 ha).1

/-- Every lottery between `W` and `B` is equivalent to a mixture of `B` and `W`. -/
theorem exists_equiv (hC : Convex ℝ C) {B W p : E} (hB : B ∈ C) (hW : W ∈ C) (hp : p ∈ C)
    (hBW : Strict R B W) (h1 : R B p) (h2 : R p W) :
    ∃ a, 0 ≤ a ∧ a ≤ 1 ∧ R p (mix a B W) ∧ R (mix a B W) p := by
  by_cases hpB : R p B
  · exact ⟨1, zero_le_one, le_rfl, by rwa [mix_one], by rwa [mix_one]⟩
  by_cases hWp : R W p
  · exact ⟨0, le_rfl, zero_le_one, by rwa [mix_zero], by rwa [mix_zero]⟩
  let S : Set ℝ := {a | 0 ≤ a ∧ a ≤ 1 ∧ R p (mix a B W)}
  have hS0 : (0 : ℝ) ∈ S := ⟨le_rfl, zero_le_one, by rwa [mix_zero]⟩
  have hSb : BddAbove S := ⟨1, fun a ha => ha.2.1⟩
  have ha0 : 0 ≤ sSup S := le_csSup hSb hS0
  have ha1 : sSup S ≤ 1 := csSup_le ⟨0, hS0⟩ fun a ha => ha.2.1
  have hm := mix_mem hC hB hW ha0 ha1
  refine ⟨sSup S, ha0, ha1, ?_, ?_⟩
  · by_contra hc
    obtain ⟨⟨c, hc0, hc1, hc2⟩, -⟩ := h.arch _ hm p hp W hW ((h.strict_iff hm hp).2 hc) ⟨h2, hWp⟩
    have he : mix c (mix (sSup S) B W) W = mix (c * sSup S) B W := by
      have := mix_mix c (sSup S) 0 B W
      rw [mix_zero] at this; rw [this]; congr 1; ring
    rw [he] at hc2
    have hpos : 0 < sSup S := by
      refine ha0.lt_of_ne fun h0 => hc ?_
      rw [← h0, mix_zero]; exact h2
    obtain ⟨s, hs, hlt⟩ := exists_lt_of_lt_csSup ⟨0, hS0⟩
      (show c * sSup S < sSup S by nlinarith)
    have hcs : 0 ≤ c * sSup S := by positivity
    have h3 := (h.strict_mix hC hB hW hBW hcs hlt hs.2.1).1
    exact hc2.2 (h.trans _ hp _ (mix_mem hC hB hW hs.1 hs.2.1) _
      (mix_mem hC hB hW hcs (hlt.le.trans hs.2.1)) hs.2.2 h3)
  · by_contra hc
    obtain ⟨-, c, hc0, hc1, hc2⟩ := h.arch _ hB p hp _ hm ⟨h1, hpB⟩ ((h.strict_iff hp hm).2 hc)
    have he : mix c B (mix (sSup S) B W) = mix (c * 1 + (1 - c) * sSup S) B W := by
      have := mix_mix c 1 (sSup S) B W
      rwa [mix_one] at this
    rw [he] at hc2
    have hlt : sSup S < 1 := by
      refine ha1.lt_of_ne fun h0 => hc ?_
      rw [h0, mix_one]; exact h1
    have : c * 1 + (1 - c) * sSup S ∈ S := ⟨by nlinarith, by nlinarith, hc2.1⟩
    nlinarith [le_csSup hSb this]

end VNM

end General

/-! ## Lotteries on a finite set -/

variable {X : Type*} [Fintype X]

/-- Expected utility of the lottery `p` for the utility `u` of the outcomes. -/
def expect (u : X → ℝ) (p : X → ℝ) : ℝ := ∑ x, p x * u x

/-- `u` represents `R` on the lotteries (probability vectors on `X`) by expected utility. -/
def Represents (u : X → ℝ) (R : (X → ℝ) → (X → ℝ) → Prop) : Prop :=
  ∀ p ∈ stdSimplex ℝ X, ∀ q ∈ stdSimplex ℝ X, (R p q ↔ expect u q ≤ expect u p)

theorem expect_mix (u : X → ℝ) (a : ℝ) (p q : X → ℝ) :
    expect u (mix a p q) = a * expect u p + (1 - a) * expect u q := by
  unfold expect mix
  rw [mul_sum, mul_sum, ← sum_add_distrib]
  exact sum_congr rfl fun x _ => by simp; ring

theorem expect_single [DecidableEq X] (u : X → ℝ) (x : X) : expect u (Pi.single x 1) = u x := by
  simp [expect, Pi.single_apply]

theorem exists_best [DecidableEq X] [Nonempty X] {C : Set (X → ℝ)} {R : (X → ℝ) → (X → ℝ) → Prop}
    (h : VNM C R) (hC : ∀ x, Pi.single x 1 ∈ C) :
    (∃ b : X, ∀ x, R (Pi.single b 1) (Pi.single x 1)) ∧
      ∃ w : X, ∀ x, R (Pi.single x 1) (Pi.single w 1) := by
  have key : ∀ s : Finset X, s.Nonempty → (∃ b ∈ s, ∀ x ∈ s, R (Pi.single b 1) (Pi.single x 1)) ∧
      ∃ w ∈ s, ∀ x ∈ s, R (Pi.single x 1) (Pi.single w 1) := by
    intro s hs
    induction hs using Finset.Nonempty.cons_induction with
    | singleton a => simpa using h.refl (hC a)
    | cons a s ha hs ih =>
      obtain ⟨⟨b, hb, hb'⟩, w, hw, hw'⟩ := ih
      constructor
      · rcases h.total _ (hC a) _ (hC b) with h1 | h1
        · refine ⟨a, by simp, fun x hx => ?_⟩
          rcases Finset.mem_cons.1 hx with rfl | hx
          · exact h.refl (hC _)
          · exact h.trans _ (hC _) _ (hC _) _ (hC _) h1 (hb' x hx)
        · refine ⟨b, by simp [hb], fun x hx => ?_⟩
          rcases Finset.mem_cons.1 hx with rfl | hx
          · exact h1
          · exact hb' x hx
      · rcases h.total _ (hC a) _ (hC w) with h1 | h1
        · refine ⟨w, by simp [hw], fun x hx => ?_⟩
          rcases Finset.mem_cons.1 hx with rfl | hx
          · exact h1
          · exact hw' x hx
        · refine ⟨a, by simp, fun x hx => ?_⟩
          rcases Finset.mem_cons.1 hx with rfl | hx
          · exact h.refl (hC _)
          · exact h.trans _ (hC _) _ (hC _) _ (hC _) (hw' x hx) h1
  obtain ⟨⟨b, -, hb⟩, w, -, hw⟩ := key univ univ_nonempty
  exact ⟨⟨b, fun x => hb x (mem_univ _)⟩, w, fun x => hw x (mem_univ _)⟩

/-- A convex set that contains the sure lotteries contains all lotteries. -/
theorem simplex_subset [DecidableEq X] {T : Set (X → ℝ)} (hT : Convex ℝ T)
    (h : ∀ x, Pi.single x 1 ∈ T) : stdSimplex ℝ X ⊆ T := by
  rw [← convexHull_rangle_single_eq_stdSimplex]
  exact convexHull_min (by rintro _ ⟨x, rfl⟩; exact h x) hT

/-- Entry 57, **von Neumann-Morgenstern theorem**: a preference on the lotteries over a finite set of
outcomes is complete, transitive, independent and Archimedean if and only if it is represented by the
expected value of some utility function `u` of the outcomes. -/
theorem vnm (R : (X → ℝ) → (X → ℝ) → Prop) :
    VNM (stdSimplex ℝ X) R ↔ ∃ u, Represents u R := by
  classical
  have hC := convex_stdSimplex ℝ X
  have hs : ∀ x : X, Pi.single x 1 ∈ stdSimplex ℝ X := single_mem_stdSimplex ℝ
  constructor
  · intro h
    cases isEmpty_or_nonempty X
    · refine ⟨0, fun p hp => ?_⟩
      have := hp.2
      simp at this
    obtain ⟨⟨b, hb⟩, w, hw⟩ := exists_best h hs
    have hB : stdSimplex ℝ X ⊆ {p ∈ stdSimplex ℝ X | R (Pi.single b 1) p} := by
      refine simplex_subset (fun p hp q hq s t h0 h1 hst => ⟨hC hp.1 hq.1 h0 h1 hst, ?_⟩)
        fun x => ⟨hs x, hb x⟩
      obtain rfl : t = 1 - s := by linarith
      change R _ (mix s p q)
      have h1' : s ≤ 1 := by linarith
      have h2 := h.left (hs b) hp.1 hq.1 h0 h1' hp.2
      have h3 := h.right (hs b) hq.1 (hs b) h0 h1' hq.2
      rw [mix_self] at h3
      exact h.trans _ (hs b) _ (mix_mem hC (hs b) hq.1 h0 h1') _ (mix_mem hC hp.1 hq.1 h0 h1') h3 h2
    have hW : stdSimplex ℝ X ⊆ {p ∈ stdSimplex ℝ X | R p (Pi.single w 1)} := by
      refine simplex_subset (fun p hp q hq s t h0 h1 hst => ⟨hC hp.1 hq.1 h0 h1 hst, ?_⟩)
        fun x => ⟨hs x, hw x⟩
      obtain rfl : t = 1 - s := by linarith
      change R (mix s p q) _
      have h1' : s ≤ 1 := by linarith
      have h2 := h.left hp.1 (hs w) hq.1 h0 h1' hp.2
      have h3 := h.right hq.1 (hs w) (hs w) h0 h1' hq.2
      rw [mix_self] at h3
      exact h.trans _ (mix_mem hC hp.1 hq.1 h0 h1') _ (mix_mem hC (hs w) hq.1 h0 h1') _ (hs w) h2 h3
    by_cases hBW : R (Pi.single w 1) (Pi.single b 1)
    · refine ⟨0, fun p hp q hq => ?_⟩
      simp only [expect, Pi.zero_apply, mul_zero, sum_const_zero, le_refl, iff_true]
      exact h.trans _ hp _ (hs w) _ hq (hW hp).2 (h.trans _ (hs w) _ (hs b) _ hq hBW (hB hq).2)
    have hBW' : Strict R (Pi.single b 1) (Pi.single w 1) := ⟨hb w, hBW⟩
    have hex : ∀ p, ∃ a, p ∈ stdSimplex ℝ X → 0 ≤ a ∧ a ≤ 1 ∧
        R p (mix a (Pi.single b 1) (Pi.single w 1)) ∧ R (mix a (Pi.single b 1) (Pi.single w 1)) p := by
      intro p
      by_cases hp : p ∈ stdSimplex ℝ X
      · obtain ⟨a, ha⟩ := h.exists_equiv hC (hs b) (hs w) hp hBW' (hB hp).2 (hW hp).2
        exact ⟨a, fun _ => ha⟩
      · exact ⟨0, fun h => absurd h hp⟩
    choose U hU using hex
    have hmU : ∀ p ∈ stdSimplex ℝ X, mix (U p) (Pi.single b 1) (Pi.single w 1) ∈ stdSimplex ℝ X :=
      fun p hp => mix_mem hC (hs b) (hs w) (hU p hp).1 (hU p hp).2.1
    have hUle : ∀ p ∈ stdSimplex ℝ X, ∀ q ∈ stdSimplex ℝ X, (R p q ↔ U q ≤ U p) := by
      intro p hp q hq
      obtain ⟨p0, p1, p2, p3⟩ := hU p hp
      obtain ⟨q0, q1, q2, q3⟩ := hU q hq
      rw [← h.le_of_mix hC (hs b) (hs w) hBW' p0 p1 q0 q1]
      constructor
      · intro h1
        exact h.trans _ (hmU p hp) _ hp _ (hmU q hq) p3 (h.trans _ hp _ hq _ (hmU q hq) h1 q2)
      · intro h1
        exact h.trans _ hp _ (hmU p hp) _ hq p2 (h.trans _ (hmU p hp) _ (hmU q hq) _ hq h1 q3)
    have hUmix : ∀ p ∈ stdSimplex ℝ X, ∀ q ∈ stdSimplex ℝ X, ∀ t, 0 ≤ t → t ≤ 1 →
        U (mix t p q) = t * U p + (1 - t) * U q := by
      intro p hp q hq t ht0 ht1
      obtain ⟨p0, p1, p2, p3⟩ := hU p hp
      obtain ⟨q0, q1, q2, q3⟩ := hU q hq
      have hm := mix_mem hC hp hq ht0 ht1
      obtain ⟨m0, m1, m2, m3⟩ := hU _ hm
      have hmm := mix_mem hC (hmU p hp) hq ht0 ht1
      have hmm' := mix_mem hC (hmU p hp) (hmU q hq) ht0 ht1
      have e1 : R (mix t p q) (mix t (mix (U p) (Pi.single b 1) (Pi.single w 1))
          (mix (U q) (Pi.single b 1) (Pi.single w 1))) :=
        h.trans _ hm _ hmm _ hmm' (h.left hp (hmU p hp) hq ht0 ht1 p2)
          (h.right hq (hmU q hq) (hmU p hp) ht0 ht1 q2)
      have e2 : R (mix t (mix (U p) (Pi.single b 1) (Pi.single w 1))
          (mix (U q) (Pi.single b 1) (Pi.single w 1))) (mix t p q) :=
        h.trans _ hmm' _ hmm _ hm (h.right (hmU q hq) hq (hmU p hp) ht0 ht1 q3)
          (h.left (hmU p hp) hp hq ht0 ht1 p3)
      rw [mix_mix] at e1 e2 hmm'
      have c0 : 0 ≤ t * U p + (1 - t) * U q :=
        add_nonneg (mul_nonneg ht0 p0) (mul_nonneg (by linarith) q0)
      have c1 : t * U p + (1 - t) * U q ≤ 1 := by nlinarith
      refine le_antisymm ?_ ?_
      · rw [← h.le_of_mix hC (hs b) (hs w) hBW' c0 c1 m0 m1]
        exact h.trans _ hmm' _ hm _ (hmU _ hm) e2 m2
      · rw [← h.le_of_mix hC (hs b) (hs w) hBW' m0 m1 c0 c1]
        exact h.trans _ (hmU _ hm) _ hm _ hmm' m3 e1
    have hlin : stdSimplex ℝ X ⊆
        {p ∈ stdSimplex ℝ X | U p = expect (fun x => U (Pi.single x 1)) p} := by
      refine simplex_subset (fun p hp q hq s t h0 h1 hst => ⟨hC hp.1 hq.1 h0 h1 hst, ?_⟩)
        fun x => ⟨hs x, (expect_single (fun x => U (Pi.single x 1)) x).symm⟩
      obtain rfl : t = 1 - s := by linarith
      change U (mix s p q) = expect _ (mix s p q)
      rw [hUmix p hp.1 q hq.1 s h0 (by linarith), expect_mix, hp.2, hq.2]
    refine ⟨fun x => U (Pi.single x 1), fun p hp q hq => ?_⟩
    rw [hUle p hp q hq, (hlin hp).2, (hlin hq).2]
  · rintro ⟨u, hu⟩
    have hst : ∀ p ∈ stdSimplex ℝ X, ∀ q ∈ stdSimplex ℝ X,
        (Strict R p q ↔ expect u q < expect u p) := fun p hp q hq => by
      unfold Strict
      rw [hu p hp q hq, hu q hq p hp, not_le]
      exact ⟨fun h => h.2, fun h => ⟨h.le, h⟩⟩
    refine ⟨fun p hp q hq => ?_, fun p hp q hq r hr => ?_, fun p hp q hq r hr a h0 h1 => ?_,
      fun p hp q hq r hr h1 h2 => ?_⟩
    · rw [hu p hp q hq, hu q hq p hp]; exact le_total _ _
    · rw [hu p hp q hq, hu q hq r hr, hu p hp r hr]; exact fun h1 h2 => h2.trans h1
    · rw [hu p hp q hq, hu _ (mix_mem hC hp hr h0.le h1) _ (mix_mem hC hq hr h0.le h1), expect_mix,
        expect_mix, add_le_add_iff_right, mul_le_mul_iff_right₀ h0]
    · rw [hst p hp q hq] at h1
      rw [hst q hq r hr] at h2
      set c := (expect u q - expect u r) / (expect u p - expect u r) with hc
      have hd : 0 < expect u p - expect u r := by linarith
      have hc0 : 0 < c := div_pos (by linarith) hd
      have hc1 : c < 1 := by rw [hc, div_lt_one hd]; linarith
      have hc2 : c * (expect u p - expect u r) = expect u q - expect u r := div_mul_cancel₀ _ hd.ne'
      refine ⟨⟨(c + 1) / 2, by linarith, by linarith, ?_⟩, c / 2, by linarith, by linarith, ?_⟩
      · rw [hst _ (mix_mem hC hp hr (by linarith) (by linarith)) _ hq, expect_mix]; nlinarith
      · rw [hst _ hq _ (mix_mem hC hp hr (by linarith) (by linarith)), expect_mix]; nlinarith

/-- Entry 57, **uniqueness of the utility function**: if `u` represents `R`, then `v` represents `R`
if and only if `v = a u + b` for some `a > 0` and `b`. -/
theorem vnm_unique {R : (X → ℝ) → (X → ℝ) → Prop} {u : X → ℝ} (hu : Represents u R) (v : X → ℝ) :
    Represents v R ↔ ∃ a b : ℝ, 0 < a ∧ ∀ x, v x = a * u x + b := by
  classical
  have hC := convex_stdSimplex ℝ X
  have hs : ∀ x : X, Pi.single x 1 ∈ stdSimplex ℝ X := single_mem_stdSimplex ℝ
  constructor
  · intro hv
    have huv : ∀ p ∈ stdSimplex ℝ X, ∀ q ∈ stdSimplex ℝ X,
        (expect u q ≤ expect u p ↔ expect v q ≤ expect v p) := fun p hp q hq =>
      (hu p hp q hq).symm.trans (hv p hp q hq)
    cases isEmpty_or_nonempty X
    · exact ⟨1, 0, one_pos, fun x => isEmptyElim x⟩
    obtain ⟨b, hb⟩ := Finite.exists_max u
    obtain ⟨w, hw⟩ := Finite.exists_min u
    have hsv : ∀ x y, (u x ≤ u y ↔ v x ≤ v y) := fun x y => by
      simpa [expect_single] using huv _ (hs y) _ (hs x)
    rcases (hw b).eq_or_lt with h | h
    · refine ⟨1, v b - u b, one_pos, fun x => ?_⟩
      have h1 : u x = u b := le_antisymm (hb x) (h ▸ hw x)
      have h2 : v x = v b := le_antisymm ((hsv _ _).1 h1.le) ((hsv _ _).1 h1.ge)
      rw [h1, h2]; ring
    · have hv' : v w < v b := by rw [← not_le, ← hsv, not_le]; exact h
      have hd : 0 < u b - u w := sub_pos.2 h
      refine ⟨(v b - v w) / (u b - u w), v w - (v b - v w) / (u b - u w) * u w,
        div_pos (sub_pos.2 hv') hd, fun x => ?_⟩
      set t := (u x - u w) / (u b - u w) with ht
      have ht0 : 0 ≤ t := div_nonneg (sub_nonneg.2 (hw x)) hd.le
      have ht1 : t ≤ 1 := by rw [ht, div_le_one hd]; linarith [hb x]
      have ht2 : t * (u b - u w) = u x - u w := div_mul_cancel₀ _ hd.ne'
      have hm := mix_mem hC (hs b) (hs w) ht0 ht1
      have h1 : expect u (mix t (Pi.single b 1) (Pi.single w 1)) = expect u (Pi.single x 1) := by
        simp only [expect_mix, expect_single]; linarith
      have h2 := le_antisymm ((huv _ (hs x) _ hm).1 h1.le) ((huv _ hm _ (hs x)).1 h1.ge)
      simp only [expect_mix, expect_single] at h2
      have h3 : (v b - v w) / (u b - u w) * (u x - u w) = t * (v b - v w) := by rw [ht]; ring
      linarith
  · rintro ⟨a, b, ha, h⟩ p hp q hq
    have h1 : ∀ p ∈ stdSimplex ℝ X, expect v p = a * expect u p + b := fun p hp => by
      unfold expect
      simp_rw [h, mul_add, sum_add_distrib, ← sum_mul, hp.2, mul_sum]
      rw [one_mul]
      congr 1
      exact sum_congr rfl fun x _ => by ring
    rw [hu p hp q hq, h1 p hp, h1 q hq, add_le_add_iff_right, mul_le_mul_iff_right₀ ha]

end Discipline.ExpectedUtility
