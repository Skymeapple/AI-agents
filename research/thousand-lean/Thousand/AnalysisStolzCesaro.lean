import Mathlib.Topology.Instances.EReal.Lemmas
import Mathlib.Topology.Order.MonotoneConvergence
import Mathlib.Topology.Algebra.Order.Field
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! # The Stolz–Cesàro theorem

Both cases (`b` unbounded, and `0/0`), with a limit in the extended real line. -/

open Filter Topology

namespace Thousand.StolzCesaro

/-- A limit in `EReal` of real numbers can be checked with real bounds. -/
lemma tendsto_of_bounds {u v : ℕ → ℝ} {l : EReal}
    (h : Tendsto (fun n => (u n : EReal)) atTop (𝓝 l))
    (hup : ∀ c c' : ℝ, c < c' → (∀ᶠ n in atTop, u n < c) → ∀ᶠ n in atTop, v n < c')
    (hlo : ∀ c c' : ℝ, c' < c → (∀ᶠ n in atTop, c < u n) → ∀ᶠ n in atTop, c' < v n) :
    Tendsto (fun n => (v n : EReal)) atTop (𝓝 l) := by
  rw [tendsto_order] at h ⊢
  constructor
  · intro x hx
    obtain ⟨c, hxc, hcl⟩ := EReal.lt_iff_exists_real_btwn.1 hx
    obtain ⟨d, hcd, hdl⟩ := EReal.lt_iff_exists_real_btwn.1 hcl
    filter_upwards [hlo d c (EReal.coe_lt_coe_iff.1 hcd)
      ((h.1 d hdl).mono fun n hn => EReal.coe_lt_coe_iff.1 hn)] with n hn
    exact hxc.trans (EReal.coe_lt_coe_iff.2 hn)
  · intro x hx
    obtain ⟨c, hlc, hcx⟩ := EReal.lt_iff_exists_real_btwn.1 hx
    obtain ⟨d, hld, hdc⟩ := EReal.lt_iff_exists_real_btwn.1 hlc
    filter_upwards [hup d c (EReal.coe_lt_coe_iff.1 hdc)
      ((h.2 d hld).mono fun n hn => EReal.coe_lt_coe_iff.1 hn)] with n hn
    exact (EReal.coe_lt_coe_iff.2 hn).trans hcx

lemma upper_atTop {a b : ℕ → ℝ} (hb : StrictMono b) (hlim : Tendsto b atTop atTop) {c c' : ℝ}
    (hc : c < c') (h : ∀ᶠ n in atTop, (a (n + 1) - a n) / (b (n + 1) - b n) < c) :
    ∀ᶠ n in atTop, a n / b n < c' := by
  obtain ⟨N, hN⟩ := eventually_atTop.1 h
  have key : ∀ n ≥ N, a n - c * b n ≤ a N - c * b N := by
    intro n hn
    induction n, hn using Nat.le_induction with
    | base => exact le_rfl
    | succ n hn ih =>
      have := (div_lt_iff₀ (sub_pos.2 (hb n.lt_succ_self))).1 (hN n hn)
      rw [Nat.succ_eq_add_one] at this
      linarith
  filter_upwards [eventually_ge_atTop N, hlim.eventually_gt_atTop 0,
    hlim.eventually_gt_atTop ((a N - c * b N) / (c' - c))] with n hn h0 h1
  rw [div_lt_iff₀ h0]
  rw [div_lt_iff₀ (sub_pos.2 hc)] at h1
  linarith [key n hn]

lemma upper_zero {a b : ℕ → ℝ} (hb : StrictAnti b) (hlim : Tendsto b atTop (𝓝 0))
    (ha : Tendsto a atTop (𝓝 0)) {c c' : ℝ}
    (hc : c < c') (h : ∀ᶠ n in atTop, (a (n + 1) - a n) / (b (n + 1) - b n) < c) :
    ∀ᶠ n in atTop, a n / b n < c' := by
  obtain ⟨N, hN⟩ := eventually_atTop.1 h
  have hpos : ∀ n, 0 < b n := fun n =>
    (hb.antitone.le_of_tendsto hlim (n + 1)).trans_lt (hb n.lt_succ_self)
  filter_upwards [eventually_ge_atTop N] with n hn
  have key : ∀ m ≥ n, a n - c * b n ≤ a m - c * b m := by
    intro m hm
    induction m, hm using Nat.le_induction with
    | base => exact le_rfl
    | succ m hm ih =>
      have := (div_lt_iff_of_neg (sub_neg.2 (hb m.lt_succ_self))).1 (hN m (hn.trans hm))
      rw [Nat.succ_eq_add_one] at this
      linarith
  have h2 : Tendsto (fun m => a m - c * b m) atTop (𝓝 (0 - c * 0)) := ha.sub (hlim.const_mul c)
  have h3 := ge_of_tendsto h2 ((eventually_ge_atTop n).mono key)
  rw [div_lt_iff₀ (hpos n)]
  nlinarith [hpos n]

/-- Q1052752, **Stolz–Cesàro theorem**: let `b` be a strictly monotone real sequence that diverges
(to `+∞` or to `-∞`). If `(a (n+1) - a n) / (b (n+1) - b n)` has a limit `l`, finite or infinite,
then `a n / b n` has the same limit. -/
theorem stolz_cesaro {a b : ℕ → ℝ} {l : EReal}
    (hb : (StrictMono b ∧ Tendsto b atTop atTop) ∨ (StrictAnti b ∧ Tendsto b atTop atBot))
    (h : Tendsto (fun n => (((a (n + 1) - a n) / (b (n + 1) - b n) : ℝ) : EReal)) atTop (𝓝 l)) :
    Tendsto (fun n => ((a n / b n : ℝ) : EReal)) atTop (𝓝 l) := by
  wlog hm : StrictMono b ∧ Tendsto b atTop atTop generalizing a b
  · obtain ⟨h1, h2⟩ := hb.resolve_left hm
    have hm' : StrictMono (fun n => -b n) ∧ Tendsto (fun n => -b n) atTop atTop :=
      ⟨h1.neg, tendsto_neg_atBot_atTop.comp h2⟩
    have := this (a := fun n => -a n) (b := fun n => -b n) (.inl hm') ?_ hm'
    · simpa only [neg_div_neg_eq] using this
    · refine h.congr fun n => ?_
      rw [← neg_div_neg_eq]; congr 2 <;> ring
  refine tendsto_of_bounds h (fun c c' hc => upper_atTop hm.1 hm.2 hc) fun c c' hc hu => ?_
  have := upper_atTop (a := fun n => -a n) hm.1 hm.2 (neg_lt_neg hc) (hu.mono fun n hn => by
    have e : (-a (n + 1) - -a n) / (b (n + 1) - b n)
      = -((a (n + 1) - a n) / (b (n + 1) - b n)) := by ring
    rw [e]; exact neg_lt_neg hn)
  refine this.mono fun n hn => ?_
  rw [neg_div] at hn; exact neg_lt_neg_iff.1 hn

/-- The `0/0` case of the Stolz–Cesàro theorem: `a` and `b` tend to `0` and `b` is strictly
monotone. -/
theorem stolz_cesaro_zero {a b : ℕ → ℝ} {l : EReal} (hb : StrictMono b ∨ StrictAnti b)
    (ha0 : Tendsto a atTop (𝓝 0)) (hb0 : Tendsto b atTop (𝓝 0))
    (h : Tendsto (fun n => (((a (n + 1) - a n) / (b (n + 1) - b n) : ℝ) : EReal)) atTop (𝓝 l)) :
    Tendsto (fun n => ((a n / b n : ℝ) : EReal)) atTop (𝓝 l) := by
  wlog hm : StrictAnti b generalizing a b
  · have h1 := hb.resolve_right hm
    have := this (a := fun n => -a n) (b := fun n => -b n) (.inr h1.neg) (by simpa using ha0.neg)
      (by simpa using hb0.neg) ?_ h1.neg
    · simpa only [neg_div_neg_eq] using this
    · refine h.congr fun n => ?_
      rw [← neg_div_neg_eq]; congr 2 <;> ring
  refine tendsto_of_bounds h (fun c c' hc => upper_zero hm hb0 ha0 hc) fun c c' hc hu => ?_
  have := upper_zero (a := fun n => -a n) hm hb0 (by simpa using ha0.neg) (neg_lt_neg hc)
    (hu.mono fun n hn => by
      have e : (-a (n + 1) - -a n) / (b (n + 1) - b n)
        = -((a (n + 1) - a n) / (b (n + 1) - b n)) := by ring
      rw [e]; exact neg_lt_neg hn)
  refine this.mono fun n hn => ?_
  rw [neg_div] at hn; exact neg_lt_neg_iff.1 hn

end Thousand.StolzCesaro
