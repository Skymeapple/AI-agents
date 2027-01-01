import Mathlib.Topology.UnitInterval
import Mathlib.Topology.Order.MonotoneContinuity
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecificLimits.Basic

/-!
# Cox's theorem

Plausibilities in `[0, 1]` which satisfy a product rule `Bel (A ∧ B | X) = F (Bel (B | A ∧ X), Bel (A | X))` and a negation rule
`Bel (¬A | X) = S (Bel (A | X))` are, after a change of scale, conditional probabilities.

* `exists_generator`: the associativity equation. A continuous, associative, strictly increasing `F` with unit `1` is the product in another scale. The
  logarithm of the scale is obtained by counting the powers of the `2 ^ k`-th root of a fixed element.
* `exists_exponent`: the equation for the negation. Its solutions are `s(x) = (1 - x ^ m)^{1/m}`.
-/

set_option autoImplicit false

open Filter Topology Set unitInterval

namespace Thousand.Cox

/-! ### The associativity equation -/

section generator

variable {F : I → I → I}

theorem mono_of_strict (hc : Continuous (Function.uncurry F)) (h1 : ∀ x y z : I, 0 < x → x < y → 0 < z → F x z < F y z)
    (h2 : ∀ x y z : I, 0 < x → x < y → 0 < z → F z x < F z y) {x x' y y' : I} (hx : x ≤ x') (hy : y ≤ y') : F x y ≤ F x' y' := by
  have hlim (a b : I) : Tendsto (fun e : I => F (max a e) (max b e)) (𝓝[>] 0) (𝓝 (F a b)) := by
    have h3 : Continuous fun e : I => F (max a e) (max b e) :=
      hc.comp ((continuous_const.max continuous_id).prodMk (continuous_const.max continuous_id))
    have h4 := h3.tendsto 0
    rw [max_eq_left (nonneg' : 0 ≤ a), max_eq_left (nonneg' : 0 ≤ b)] at h4
    exact h4.mono_left nhdsWithin_le_nhds
  haveI : (𝓝[>] (0 : I)).NeBot := nhdsGT_neBot_of_exists_gt ⟨1, zero_lt_one⟩
  refine le_of_tendsto_of_tendsto (hlim x y) (hlim x' y') ?_
  filter_upwards [self_mem_nhdsWithin] with e he
  have he0 : (0 : I) < e := he
  have h3 : F (max x e) (max y e) ≤ F (max x' e) (max y e) := by
    rcases (max_le_max hx le_rfl : max x e ≤ max x' e).eq_or_lt with h | h
    · rw [h]
    · exact (h1 _ _ _ (lt_max_of_lt_right he0) h (lt_max_of_lt_right he0)).le
  refine h3.trans ?_
  rcases (max_le_max hy le_rfl : max y e ≤ max y' e).eq_or_lt with h | h
  · rw [h]
  · exact (h2 _ _ _ (lt_max_of_lt_right he0) h (lt_max_of_lt_right he0)).le

/-- The powers with respect to `F`. -/
def pw (F : I → I → I) (u : I) : ℕ → I
  | 0 => 1
  | n + 1 => F (pw F u n) u

/-- The assumptions on the operation `F`. -/
structure IsOp (F : I → I → I) : Prop where
  cont : Continuous (Function.uncurry F)
  assoc : ∀ x y z, F (F x y) z = F x (F y z)
  mul_one : ∀ x, F x 1 = x
  one_mul : ∀ x, F 1 x = x
  left : ∀ x y z : I, 0 < x → x < y → 0 < z → F x z < F y z
  right : ∀ x y z : I, 0 < x → x < y → 0 < z → F z x < F z y

namespace IsOp

variable (hF : IsOp F)
include hF

theorem mono {x x' y y' : I} (hx : x ≤ x') (hy : y ≤ y') : F x y ≤ F x' y' := mono_of_strict hF.cont hF.left hF.right hx hy

theorem zero_mul (x : I) : F 0 x = 0 := le_antisymm ((hF.mono le_rfl le_one').trans_eq (hF.mul_one 0)) nonneg'

theorem mul_zero (x : I) : F x 0 = 0 := le_antisymm ((hF.mono le_one' le_rfl).trans_eq (hF.one_mul 0)) nonneg'

theorem pos {x y : I} (hx : 0 < x) (hy : 0 < y) : 0 < F x y := by
  obtain ⟨x', h1, h2⟩ := exists_between hx
  exact (nonneg' : 0 ≤ F x' y).trans_lt (hF.left x' x y h1 h2 hy)

theorem strict {x x' y y' : I} (hx0 : 0 < x') (hy0 : 0 < y') (hx : x < x') (hy : y < y') : F x y < F x' y' := by
  rcases (nonneg' : 0 ≤ x).eq_or_lt with h | h
  · rw [← h, hF.zero_mul]; exact hF.pos hx0 hy0
  · exact (hF.mono le_rfl hy.le).trans_lt (hF.left x x' y' h hx hy0)

theorem pw_add (v : I) (m n : ℕ) : pw F v (m + n) = F (pw F v m) (pw F v n) := by
  induction n with
  | zero => exact (hF.mul_one _).symm
  | succ n ih => rw [← add_assoc, pw, ih, hF.assoc]; rfl

theorem pw_pos {v : I} (hv : 0 < v) (n : ℕ) : 0 < pw F v n := by
  induction n with
  | zero => exact zero_lt_one
  | succ n ih => exact hF.pos ih hv

theorem pw_anti (v : I) : Antitone (pw F v) :=
  antitone_nat_of_succ_le fun n => (hF.mono le_rfl le_one').trans_eq (hF.mul_one _)

theorem pw_lt {v : I} (hv : v < 1) {x : I} (hx : 0 < x) : ∃ n, pw F v n < x := by
  by_contra hcon
  push Not at hcon
  have h1 : Antitone fun n => ((pw F v n : I) : ℝ) := fun m n h => hF.pw_anti v h
  have h2 := tendsto_atTop_ciInf h1 ⟨0, forall_mem_range.2 fun n => (pw F v n).2.1⟩
  set l := ⨅ n, ((pw F v n : I) : ℝ)
  have hl : l ∈ I := ⟨ge_of_tendsto' h2 fun n => (pw F v n).2.1, le_of_tendsto' h2 fun n => (pw F v n).2.2⟩
  have h3 : Tendsto (pw F v) atTop (𝓝 (⟨l, hl⟩ : I)) := tendsto_subtype_rng.2 h2
  have h4 : Tendsto (fun n => F (pw F v n) v) atTop (𝓝 (F ⟨l, hl⟩ v)) :=
    (hF.cont.tendsto (⟨l, hl⟩, v)).comp (h3.prodMk_nhds tendsto_const_nhds)
  have h5 := tendsto_nhds_unique h4 ((tendsto_add_atTop_iff_nat 1).2 h3)
  have h6 : (0 : I) < ⟨l, hl⟩ := hx.trans_le (ge_of_tendsto' h3 hcon)
  rcases (nonneg' : 0 ≤ v).eq_or_lt with h | h
  · rw [← h, hF.mul_zero] at h5; exact h6.ne h5
  · have h7 := hF.right v 1 ⟨l, hl⟩ h hv h6
    rw [hF.mul_one, h5] at h7; exact lt_irrefl _ h7

theorem exists_root (x : I) : ∃ r, F r r = x := by
  have h1 : Continuous fun r : I => F r r := hF.cont.comp (continuous_id.prodMk continuous_id)
  have h2 := mem_range_of_exists_le_of_exists_ge (c := x) h1 ⟨0, by rw [hF.zero_mul]; exact nonneg'⟩ ⟨1, by rw [hF.mul_one]; exact le_one'⟩
  exact h2

/-- A sequence of roots. -/
theorem exists_roots : ∃ r : ℕ → I, (∀ k, 0 < r k) ∧ (∀ k, r k < 1) ∧ ∀ k, F (r (k + 1)) (r (k + 1)) = r k := by
  choose ρ hρ using hF.exists_root
  let r : ℕ → I := fun k => ρ^[k] ⟨1 / 2, by norm_num, by norm_num⟩
  have h1 (k : ℕ) : F (r (k + 1)) (r (k + 1)) = r k := by
    change F (ρ^[k + 1] _) (ρ^[k + 1] _) = _
    rw [Function.iterate_succ_apply', hρ]
  refine ⟨r, fun k => ?_, fun k => ?_, h1⟩
  · induction k with
    | zero => exact Subtype.coe_lt_coe.1 (by change (0 : ℝ) < 1 / 2; norm_num)
    | succ k ih =>
      refine lt_of_le_of_ne nonneg' fun h => ?_
      have h2 := h1 k
      rw [← h, hF.zero_mul] at h2; exact ih.ne h2
  · induction k with
    | zero => exact Subtype.coe_lt_coe.1 (by change (1 : ℝ) / 2 < 1; norm_num)
    | succ k ih =>
      refine lt_of_le_of_ne le_one' fun h => ?_
      have h2 := h1 k
      rw [h, hF.mul_one] at h2; exact ih.ne h2.symm

end IsOp

/-- A logarithm for `F`. -/
theorem IsOp.exists_log (hF : IsOp F) : ∃ L : I → ℝ, (∀ x y, 0 < x → 0 < y → L (F x y) = L x + L y) ∧ (∀ x y, 0 < x → x < y → L y < L x) ∧
    (∀ x, 0 < x → 0 ≤ L x) ∧ ∀ k j : ℕ, ∃ x, 0 < x ∧ L x = j / 2 ^ k := by
  classical
  obtain ⟨r, hr0, hr1, hr⟩ := hF.exists_roots
  have hdouble (k j : ℕ) : pw F (r (k + 1)) (2 * j) = pw F (r k) j := by
    induction j with
    | zero => rfl
    | succ j ih =>
      have : pw F (r (k + 1)) 2 = r k := by rw [← hr k]; change F (F 1 _) _ = _; rw [hF.one_mul]
      rw [mul_add, hF.pw_add, ih, _root_.mul_one, this]; rfl
  let N : ℕ → I → ℕ := fun k x => if h : 0 < x then Nat.find (hF.pw_lt (hr1 k) h) else 1
  have hN {k : ℕ} {x : I} (hx : 0 < x) (j : ℕ) : N k x ≤ j ↔ pw F (r k) j < x := by
    have : N k x = Nat.find (hF.pw_lt (hr1 k) hx) := dif_pos hx
    rw [this, Nat.find_le_iff]
    exact ⟨fun ⟨m, h1, h2⟩ => (hF.pw_anti _ h1).trans_lt h2, fun h => ⟨j, le_rfl, h⟩⟩
  have hNpos {k : ℕ} {x : I} (hx : 0 < x) : 1 ≤ N k x := by
    by_contra h
    have h1 := (hN (k := k) hx 0).1 (by omega)
    exact (le_one' : x ≤ 1).not_gt h1
  have hN1 {k : ℕ} {x : I} (hx : 0 < x) : N (k + 1) x ≤ 2 * N k x := by rw [hN hx, hdouble, ← hN hx]
  have hN2 {k : ℕ} {x : I} (hx : 0 < x) : 2 * N k x ≤ N (k + 1) x + 1 := by
    by_contra h
    have h1 := hNpos (k := k) hx
    have h2 : N (k + 1) x ≤ 2 * (N k x - 1) := by omega
    rw [hN hx, hdouble, ← hN hx] at h2; omega
  -- the limit
  let L : I → ℝ := fun x => ⨅ k, (N k x : ℝ) / 2 ^ k
  have hanti {x : I} (hx : 0 < x) : Antitone fun k => (N k x : ℝ) / 2 ^ k := antitone_nat_of_succ_le fun k => by
    have : (N (k + 1) x : ℝ) ≤ 2 * N k x := by exact_mod_cast hN1 hx
    rw [pow_succ, div_le_div_iff₀ (by positivity) (by positivity)]
    calc (N (k + 1) x : ℝ) * 2 ^ k ≤ 2 * N k x * 2 ^ k := by gcongr
      _ = _ := by ring
  have hmono {x : I} (hx : 0 < x) : Monotone fun k => ((N k x : ℝ) - 1) / 2 ^ k := monotone_nat_of_le_succ fun k => by
    have : 2 * (N k x : ℝ) ≤ N (k + 1) x + 1 := by exact_mod_cast hN2 hx
    rw [pow_succ, div_le_div_iff₀ (by positivity) (by positivity)]
    calc ((N k x : ℝ) - 1) * (2 ^ k * 2) = (2 * N k x - 2) * 2 ^ k := by ring
      _ ≤ _ := mul_le_mul_of_nonneg_right (by linarith) (by positivity)
  have hbdd (x : I) : BddBelow (range fun k => (N k x : ℝ) / 2 ^ k) := ⟨0, forall_mem_range.2 fun k => by positivity⟩
  have hle {x : I} (k : ℕ) : L x ≤ N k x / 2 ^ k := ciInf_le (hbdd x) k
  have hge {x : I} (hx : 0 < x) (k : ℕ) : ((N k x : ℝ) - 1) / 2 ^ k ≤ L x := by
    refine le_ciInf fun i => ?_
    have h1 := hmono hx (le_max_left k i)
    have h2 := hanti hx (le_max_right k i)
    refine h1.trans (le_trans ?_ h2)
    dsimp only; gcongr; linarith
  have hpow0 : Tendsto (fun k : ℕ => (1 : ℝ) / 2 ^ k) atTop (𝓝 0) := by
    simpa using tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)
  have hsq {a b : ℝ} (c : ℝ) (h : ∀ k : ℕ, a - b ≤ c * (1 / 2 ^ k)) : a ≤ b := by
    have h1 := ge_of_tendsto' (hpow0.const_mul c) h
    linarith
  have hLanti {x y : I} (hx : 0 < x) (hxy : x ≤ y) : L y ≤ L x := by
    refine le_ciInf fun k => (hle k).trans ?_
    have : N k y ≤ N k x := by rw [hN (hx.trans_le hxy)]; exact ((hN hx _).1 le_rfl).trans_le hxy
    gcongr
  have hval (k j : ℕ) : L (pw F (r k) j) = j / 2 ^ k := by
    have h0 := hF.pw_pos (hr0 k) j
    have h1 (i : ℕ) : pw F (r (k + i)) (2 ^ i * j) = pw F (r k) j := by
      induction i with
      | zero => simp
      | succ i ih => rw [← add_assoc, show 2 ^ (i + 1) * j = 2 * (2 ^ i * j) by ring, hdouble, ih]
    have h2 (i : ℕ) : N (k + i) (pw F (r k) j) = 2 ^ i * j + 1 := by
      have h3 : ¬N (k + i) (pw F (r k) j) ≤ 2 ^ i * j := by rw [hN h0, h1]; exact lt_irrefl _
      have h4 : N (k + i) (pw F (r k) j) ≤ 2 ^ i * j + 1 := by
        rw [hN h0, ← h1 i]
        have h5 := hF.right (r (k + i)) 1 (pw F (r (k + i)) (2 ^ i * j)) (hr0 _) (hr1 _) (hF.pw_pos (hr0 _) _)
        rwa [hF.mul_one] at h5
      omega
    have e (i : ℕ) : ((2 ^ i * j : ℕ) : ℝ) / 2 ^ (k + i) = j / 2 ^ k := by push_cast; rw [pow_add]; field_simp
    have h3 (i : ℕ) := hle (x := pw F (r k) j) (k + i)
    have h4 (i : ℕ) := hge h0 (k + i)
    simp only [h2] at h3 h4
    refine le_antisymm (hsq (1 / 2 ^ k) fun i => ?_) ?_
    · have h5 := h3 i
      rw [Nat.cast_add, add_div, e, Nat.cast_one] at h5
      have : (1 : ℝ) / 2 ^ (k + i) = 1 / 2 ^ k * (1 / 2 ^ i) := by rw [pow_add]; field_simp
      linarith
    · have h5 := h4 0
      rw [Nat.cast_add, Nat.cast_one, add_sub_cancel_right, e] at h5
      exact h5
  refine ⟨L, fun x y hx hy => ?_, fun x y hx hxy => ?_, fun x hx => le_ciInf fun k => by positivity, fun k j => ⟨_, hF.pw_pos (hr0 k) j, hval k j⟩⟩
  · have hxy := hF.pos hx hy
    have h1 (k : ℕ) : N k (F x y) ≤ N k x + N k y := by
      rw [hN hxy, hF.pw_add]; exact hF.strict hx hy ((hN hx _).1 le_rfl) ((hN hy _).1 le_rfl)
    have h2 (k : ℕ) : N k x + N k y ≤ N k (F x y) + 1 := by
      have a1 := hNpos (k := k) hx
      have a2 := hNpos (k := k) hy
      have b1 : x ≤ pw F (r k) (N k x - 1) := by rw [← not_lt, ← hN hx]; omega
      have b2 : y ≤ pw F (r k) (N k y - 1) := by rw [← not_lt, ← hN hy]; omega
      have h3 := hF.mono b1 b2
      rw [← hF.pw_add, ← not_lt, ← hN hxy] at h3
      omega
    refine le_antisymm (hsq 2 fun k => ?_) (hsq 2 fun k => ?_)
    · have e1 := hle (x := F x y) k
      have e2 := hge hx k
      have e3 := hge hy k
      have e4 : (N k (F x y) : ℝ) / 2 ^ k ≤ (N k x + N k y) / 2 ^ k := by
        have : (N k (F x y) : ℝ) ≤ N k x + N k y := by exact_mod_cast h1 k
        gcongr
      rw [add_div] at e4
      rw [sub_div] at e2 e3
      linarith
    · have e1 := hge hxy k
      have e2 := hle (x := x) k
      have e3 := hle (x := y) k
      have e4 : ((N k x : ℝ) + N k y) / 2 ^ k ≤ (N k (F x y) + 1) / 2 ^ k := by
        have : (N k x : ℝ) + N k y ≤ N k (F x y) + 1 := by exact_mod_cast h2 k
        gcongr
      rw [add_div, add_div] at e4
      rw [sub_div] at e1
      linarith
  · -- two powers between `x` and `y`
    have hy := hx.trans hxy
    have hr1lim : Tendsto r atTop (𝓝 1) := by
      have h1 : Monotone r := monotone_nat_of_le_succ fun k => by
        rw [← hr k]; exact (hF.mono le_rfl le_one').trans_eq (hF.mul_one _)
      have h2 : Monotone fun n => ((r n : I) : ℝ) := fun m n h => h1 h
      have h3 := tendsto_atTop_ciSup h2 ⟨1, forall_mem_range.2 fun n => (r n).2.2⟩
      set l := ⨆ n, ((r n : I) : ℝ)
      have hl : l ∈ I := ⟨ge_of_tendsto' h3 fun n => (r n).2.1, le_of_tendsto' h3 fun n => (r n).2.2⟩
      have h4 : Tendsto r atTop (𝓝 (⟨l, hl⟩ : I)) := tendsto_subtype_rng.2 h3
      have h5 : Tendsto (fun n => F (r (n + 1)) (r (n + 1))) atTop (𝓝 (F ⟨l, hl⟩ ⟨l, hl⟩)) := by
        have h6 := (tendsto_add_atTop_iff_nat 1).2 h4
        exact (hF.cont.tendsto (⟨l, hl⟩, ⟨l, hl⟩)).comp (h6.prodMk_nhds h6)
      simp only [hr] at h5
      have h6 := tendsto_nhds_unique h5 h4
      have h7 : (0 : I) < ⟨l, hl⟩ := (hr0 0).trans_le (h1.ge_of_tendsto h4 0)
      have h8 : (⟨l, hl⟩ : I) = 1 := by
        by_contra h
        have h9 := hF.right _ 1 _ h7 (lt_of_le_of_ne le_one' h) h7
        rw [hF.mul_one, h6] at h9; exact lt_irrefl _ h9
      rwa [h8] at h4
    have h1 : Tendsto (fun k => F y (F (r k) (r k))) atTop (𝓝 (F y (F 1 1))) := by
      have h2 : Tendsto (fun k => F (r k) (r k)) atTop (𝓝 (F 1 1)) := (hF.cont.tendsto (1, 1)).comp (hr1lim.prodMk_nhds hr1lim)
      exact (hF.cont.tendsto (y, F 1 1)).comp (tendsto_const_nhds.prodMk_nhds h2)
    rw [hF.mul_one, hF.mul_one] at h1
    obtain ⟨k, hk⟩ := (h1.eventually (lt_mem_nhds hxy)).exists
    have a1 := hNpos (k := k) hy
    have b1 : y ≤ pw F (r k) (N k y - 1) := by rw [← not_lt, ← hN hy]; omega
    have h3 : x < pw F (r k) (N k y + 1) := by
      have h4 : N k y + 1 = N k y - 1 + 1 + 1 := by omega
      rw [h4, pw, pw, hF.assoc]
      exact hk.trans_le (hF.mono b1 le_rfl)
    have h4 := hLanti hx h3.le
    have h5 := hLanti (hF.pw_pos (hr0 k) _) ((hN hy _).1 le_rfl).le
    rw [hval] at h4 h5
    refine h5.trans_lt (lt_of_lt_of_le ?_ h4)
    push_cast
    have : (0 : ℝ) < 2 ^ k := by positivity
    gcongr; linarith

/-- The solution of the associativity equation. -/
theorem IsOp.exists_generator (hF : IsOp F) : ∃ g : I ≃o I, ∀ x y, g (F x y) = g x * g y := by
  obtain ⟨L, hadd, hanti, h0, hdy⟩ := hF.exists_log
  let g : I → I := fun x => if h : 0 < x then ⟨Real.exp (-L x), (Real.exp_pos _).le, Real.exp_le_one_iff.2 (neg_nonpos.2 (h0 x h))⟩ else 0
  have hg {x : I} (hx : 0 < x) : ((g x : I) : ℝ) = Real.exp (-L x) := by simp only [g, dif_pos hx]
  have hg0 : g 0 = 0 := dif_neg (lt_irrefl _)
  have hgpos {x : I} (hx : 0 < x) : 0 < g x := Subtype.coe_lt_coe.1 (by rw [hg hx]; exact Real.exp_pos _)
  have hmono : StrictMono g := by
    intro x y hxy
    rcases (nonneg' : 0 ≤ x).eq_or_lt with h | h
    · rw [← h, hg0]; exact hgpos (h ▸ hxy)
    · refine Subtype.coe_lt_coe.1 ?_
      rw [hg h, hg (h.trans hxy)]; exact Real.exp_lt_exp.2 (neg_lt_neg (hanti x y h hxy))
  have hdense : DenseRange g := by
    refine dense_of_exists_between fun a b hab => ?_
    obtain ⟨a', ha1, ha2⟩ := exists_between hab
    have ha'0 : (0 : ℝ) < a' := (nonneg' : 0 ≤ a).trans_lt ha1
    have hb0 : (0 : ℝ) < b := ha'0.trans ha2
    have h1 : -Real.log b < -Real.log a' := neg_lt_neg (Real.log_lt_log ha'0 ha2)
    have hb : 0 ≤ -Real.log b := neg_nonneg.2 (Real.log_nonpos b.2.1 b.2.2)
    obtain ⟨k, hk⟩ := exists_pow_lt_of_lt_one (sub_pos.2 h1) (by norm_num : (1 / 2 : ℝ) < 1)
    have h2 : (0 : ℝ) < 2 ^ k := by positivity
    rw [one_div_pow] at hk
    obtain ⟨x, hx, hLx⟩ := hdy k (⌊-Real.log b * 2 ^ k⌋₊ + 1)
    have h3 : -Real.log b < L x := by
      rw [hLx, lt_div_iff₀ h2]; push_cast; exact Nat.lt_floor_add_one _
    have h4 : L x < -Real.log a' := by
      have h5 := Nat.floor_le (mul_nonneg hb h2.le)
      have h6 : L x ≤ -Real.log b + 1 / 2 ^ k := by
        rw [hLx, div_le_iff₀ h2, add_mul, one_div_mul_cancel h2.ne']; push_cast; linarith
      linarith
    refine ⟨g x, mem_range_self x, ?_, ?_⟩
    · refine ha1.trans (Subtype.coe_lt_coe.1 ?_)
      rw [hg hx, ← Real.exp_log ha'0]; exact Real.exp_lt_exp.2 (by linarith)
    · refine Subtype.coe_lt_coe.1 ?_
      rw [hg hx, ← Real.exp_log hb0]; exact Real.exp_lt_exp.2 (by linarith)
  have hcont : Continuous g := hmono.monotone.continuous_of_denseRange hdense
  have hg1 : g 1 = 1 := by
    have h1 := hadd 1 1 zero_lt_one zero_lt_one
    rw [hF.mul_one] at h1
    refine Subtype.ext ?_
    rw [hg zero_lt_one, show L 1 = 0 by linarith, neg_zero, Real.exp_zero]; rfl
  have hsurj : Function.Surjective g := fun y =>
    mem_range_of_exists_le_of_exists_ge (c := y) hcont ⟨0, by rw [hg0]; exact nonneg'⟩ ⟨1, by rw [hg1]; exact le_one'⟩
  refine ⟨hmono.orderIsoOfSurjective g hsurj, fun x y => ?_⟩
  change g (F x y) = g x * g y
  rcases (nonneg' : 0 ≤ x).eq_or_lt with h | h
  · rw [← h, hF.zero_mul, hg0, MulZeroClass.zero_mul]
  rcases (nonneg' : 0 ≤ y).eq_or_lt with h' | h'
  · rw [← h', hF.mul_zero, hg0, MulZeroClass.mul_zero]
  refine Subtype.ext ?_
  rw [Icc.coe_mul, hg (hF.pos h h'), hg h, hg h', hadd x y h h', neg_add, Real.exp_add]

end generator

/-! ### The equation for the negation -/

section negation

variable {s : I → I}

/-- The functional equation for the negation: `x s(y) = s(x y) s(s(x) / s(x y))`. -/
structure IsNeg (s : I → I) : Prop where
  anti : Antitone s
  invol : ∀ x, s (s x) = x
  eq : ∀ x y z : I, z * s (x * y) = s x → 0 < s (x * y) → x * s y = s (x * y) * s z

/-- `T` is the sum of `u` and `v`: the numbers `u / T` and `v / T` are the plausibilities of a proposition and of its negation. -/
def IsSum (s : I → I) (u v T : ℝ) : Prop := 0 ≤ T ∧ ∃ p : I, u = T * p ∧ v = T * s p

namespace IsNeg

variable (hs : IsNeg s)
include hs

theorem strictAnti : StrictAnti s :=
  hs.anti.strictAnti_of_injective fun x y h => by rw [← hs.invol x, h, hs.invol]

theorem zero : s 0 = 1 := le_antisymm le_one' (by have := hs.anti (nonneg' : 0 ≤ s 1); rwa [hs.invol] at this)

theorem one : s 1 = 0 := by rw [← hs.zero, hs.invol]

theorem continuous : Continuous s := by
  have h1 : Monotone fun x => σ (s x) := fun x y h => by
    have h2 : ((s y : I) : ℝ) ≤ s x := hs.anti h
    refine Subtype.coe_le_coe.1 ?_
    rw [coe_symm_eq, coe_symm_eq]; linarith
  have h2 : Function.Surjective fun x => σ (s x) := fun y => ⟨s (σ y), by simp only [hs.invol, symm_symm]⟩
  have h3 := continuous_symm.comp (h1.continuous_of_surjective h2)
  refine h3.congr fun x => ?_
  simp

theorem isSum_exists {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) : ∃ T, IsSum s u v T := by
  have h1 : Continuous fun p : I => u * s p - v * p :=
    (continuous_const.mul (continuous_subtype_val.comp hs.continuous)).sub (continuous_const.mul continuous_subtype_val)
  obtain ⟨p, hp⟩ := mem_range_of_exists_le_of_exists_ge (c := (0 : ℝ)) h1 ⟨1, by simp [hs.one, hv]⟩ ⟨0, by simp [hs.zero, hu]⟩
  have hp' : u * s p = v * p := sub_eq_zero.1 hp
  have h2 : (0 : ℝ) < p + s p := by
    rcases (nonneg' : 0 ≤ p).eq_or_lt with h | h
    · rw [← h, hs.zero]; simp
    · have : (0 : ℝ) < p := h
      linarith [(s p).2.1]
  refine ⟨(u + v) / (p + s p), by positivity, p, ?_, ?_⟩
  · field_simp; linarith
  · field_simp; linarith

theorem isSum_mono {u v u' v' T T' : ℝ} (h : IsSum s u v T) (h' : IsSum s u' v' T') (hu : u ≤ u') (hv : v ≤ v') : T ≤ T' := by
  obtain ⟨hT, p, h1, h2⟩ := h
  obtain ⟨hT', p', h1', h2'⟩ := h'
  by_contra hcon
  push Not at hcon
  have hT0 : 0 < T := hT'.trans_lt hcon
  have a1 : T * p ≤ T' * p' := by rw [← h1, ← h1']; exact hu
  have a2 : T * s p ≤ T' * s p' := by rw [← h2, ← h2']; exact hv
  have a3 : p ≤ p' := by
    have : T * p ≤ T * p' := a1.trans (mul_le_mul_of_nonneg_right hcon.le p'.2.1)
    exact Subtype.coe_le_coe.1 (le_of_mul_le_mul_left this hT0)
  have a4 : s p ≤ s p' := by
    have : T * s p ≤ T * s p' := a2.trans (mul_le_mul_of_nonneg_right hcon.le (s p').2.1)
    exact Subtype.coe_le_coe.1 (le_of_mul_le_mul_left this hT0)
  have a5 : p' = p := le_antisymm (hs.strictAnti.le_iff_ge.1 a4) a3
  rw [a5] at a1 a2
  have a6 : (p : ℝ) ≤ 0 := by nlinarith [p.2.1]
  have a7 : ((s p : I) : ℝ) ≤ 0 := by nlinarith [(s p).2.1]
  have a8 : p = 0 := le_antisymm a6 nonneg'
  rw [a8, hs.zero] at a7
  norm_num at a7

theorem isSum_unique {u v T T' : ℝ} (h : IsSum s u v T) (h' : IsSum s u v T') : T = T' :=
  le_antisymm (hs.isSum_mono h h' le_rfl le_rfl) (hs.isSum_mono h' h le_rfl le_rfl)

theorem isSum_zero {u : ℝ} (hu : 0 ≤ u) : IsSum s u 0 u := ⟨hu, 1, by simp, by simp [hs.one]⟩

theorem zero_isSum {u : ℝ} (hu : 0 ≤ u) : IsSum s 0 u u := ⟨hu, 0, by simp, by simp [hs.zero]⟩

theorem isSum_assoc {u v w q T M : ℝ} (h1 : IsSum s u v q) (h2 : IsSum s q w T) (h3 : IsSum s v w M) : IsSum s u M T := by
  obtain ⟨hq, y, a1, a2⟩ := h1
  obtain ⟨hT, x, b1, b2⟩ := h2
  refine ⟨hT, x * y, by rw [a1, b1, Icc.coe_mul]; ring, ?_⟩
  refine hs.isSum_unique h3 ?_
  rcases (nonneg' : 0 ≤ s (x * y)).eq_or_lt with h | h
  · have h4 : x * y = 1 := by rw [← hs.invol (x * y), ← h, hs.zero]
    have h5 : x = 1 := le_antisymm le_one' (h4 ▸ mul_le_left)
    have h6 : y = 1 := le_antisymm le_one' (h4 ▸ mul_le_right)
    rw [a2, b2, h5, h6, mul_one, hs.one]
    simpa using hs.isSum_zero le_rfl
  · have h' : (0 : ℝ) < s (x * y) := h
    have h4 : s x ≤ s (x * y) := hs.anti mul_le_left
    have h4' : ((s x : I) : ℝ) ≤ s (x * y) := h4
    let z : I := ⟨s x / s (x * y), div_nonneg (s x).2.1 h'.le, (div_le_one h').2 h4'⟩
    have hz : z * s (x * y) = s x := Subtype.ext (by rw [Icc.coe_mul]; exact div_mul_cancel₀ _ h'.ne')
    have h5 := congrArg (Subtype.val) (hs.eq x y z hz h)
    have h6 := congrArg (Subtype.val) hz
    simp only [Icc.coe_mul] at h5 h6
    refine ⟨mul_nonneg hT h'.le, s z, ?_, ?_⟩
    · rw [a2, b1, mul_assoc, h5]; ring
    · rw [b2, hs.invol, ← h6]; ring

omit hs in
theorem isSum_smul {u v T c : ℝ} (hc : 0 ≤ c) (h : IsSum s u v T) : IsSum s (c * u) (c * v) (c * T) := by
  obtain ⟨hT, p, h1, h2⟩ := h
  exact ⟨mul_nonneg hc hT, p, by rw [h1]; ring, by rw [h2]; ring⟩

/-- The sum of `n` ones. -/
theorem exists_multiples : ∃ θ : ℕ → ℝ, θ 0 = 0 ∧ θ 1 = 1 ∧ (∀ n, 0 ≤ θ n) ∧ ∀ n, IsSum s (θ n) 1 (θ (n + 1)) := by
  classical
  choose! H hH using fun u : ℝ => fun hu : 0 ≤ u => hs.isSum_exists hu zero_le_one
  let θ : ℕ → ℝ := fun n => H^[n] 0
  have h1 (n : ℕ) : 0 ≤ θ n := by
    induction n with
    | zero => exact le_rfl
    | succ n ih => change 0 ≤ H^[n + 1] 0; rw [Function.iterate_succ_apply']; exact (hH _ ih).1
  have h2 (n : ℕ) : IsSum s (θ n) 1 (θ (n + 1)) := by
    change IsSum s (θ n) 1 (H^[n + 1] 0); rw [Function.iterate_succ_apply']; exact hH _ (h1 n)
  exact ⟨θ, rfl, hs.isSum_unique (h2 0) (hs.zero_isSum zero_le_one), h1, h2⟩

/-- The solutions of the functional equation. -/
theorem exists_exponent : ∃ m : ℝ, 0 < m ∧ ∀ p : I, (p : ℝ) ^ m + (s p : ℝ) ^ m = 1 := by
  obtain ⟨θ, h0, h1, hnn, hθ⟩ := hs.exists_multiples
  have hadd (a b : ℕ) : IsSum s (θ a) (θ b) (θ (a + b)) := by
    induction b with
    | zero => rw [h0, add_zero]; exact hs.isSum_zero (hnn a)
    | succ b ih => exact hs.isSum_assoc ih (hθ (a + b)) (hθ b)
  have hmul (a b : ℕ) : θ (a * b) = θ a * θ b := by
    induction b with
    | zero => simp [h0]
    | succ b ih =>
      have h2 := hadd (a * b) a
      have h3 := isSum_smul (hnn a) (hθ b)
      rw [mul_one, ← ih] at h3
      exact hs.isSum_unique h2 h3
  have hstrict : StrictMono θ := strictMono_nat_of_lt_succ fun n => by
    obtain ⟨hT, p, a1, a2⟩ := hθ n
    have hT0 : 0 < θ (n + 1) := lt_of_le_of_ne hT fun h => by rw [← h, zero_mul] at a2; exact one_ne_zero a2
    have hp : p ≠ 1 := fun h => by rw [h, hs.one] at a2; simp at a2
    have hp1 : (p : ℝ) < 1 := lt_of_le_of_ne p.2.2 fun h => hp (Subtype.ext h)
    rw [a1]; exact mul_lt_of_lt_one_right hT0 hp1
  have hpos {n : ℕ} (hn : 0 < n) : 0 < θ n := by rw [← h0]; exact hstrict hn
  have hpow (n k : ℕ) : θ (n ^ k) = θ n ^ k := by
    induction k with
    | zero => simp [h1]
    | succ k ih => rw [pow_succ, pow_succ, hmul, ih]
  have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hθ2 : 1 < θ 2 := by rw [← h1]; exact hstrict one_lt_two
  have hlθ2 : 0 < Real.log (θ 2) := Real.log_pos hθ2
  set κ : ℝ := Real.log (θ 2) / Real.log 2 with hκ
  have hκ0 : 0 < κ := div_pos hlθ2 hl2
  have hlog {n : ℕ} (hn : 1 ≤ n) : Real.log (θ n) = κ * Real.log n := by
    have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
    have hθn := hpos hn
    -- compare `n ^ k` with powers of two
    have h2 (k : ℕ) : |k * (Real.log (θ n) - κ * Real.log n)| ≤ Real.log (θ 2) := by
      set j := Nat.log 2 (n ^ k)
      have e1 : 2 ^ j ≤ n ^ k := Nat.pow_log_le_self 2 (pow_ne_zero _ (by omega))
      have e2 : n ^ k < 2 ^ (j + 1) := Nat.lt_pow_succ_log_self one_lt_two _
      have f1 : θ 2 ^ j ≤ θ n ^ k := by rw [← hpow, ← hpow]; exact hstrict.monotone e1
      have f2 : θ n ^ k ≤ θ 2 ^ (j + 1) := by rw [← hpow, ← hpow]; exact hstrict.monotone e2.le
      have g1 := Real.log_le_log (pow_pos (by linarith) _) f1
      have g2 := Real.log_le_log (pow_pos hθn _) f2
      have g3 : Real.log (2 ^ j) ≤ Real.log (n ^ k) := Real.log_le_log (by positivity) (by exact_mod_cast e1)
      have g4 : Real.log (n ^ k) ≤ Real.log (2 ^ (j + 1)) := Real.log_le_log (by positivity) (by exact_mod_cast e2.le)
      rw [Real.log_pow, Real.log_pow] at g1 g2 g3 g4
      have g5 := mul_le_mul_of_nonneg_left g3 hκ0.le
      have g6 := mul_le_mul_of_nonneg_left g4 hκ0.le
      have g7 : κ * Real.log 2 = Real.log (θ 2) := div_mul_cancel₀ _ hl2.ne'
      have g8 (i : ℝ) : κ * (i * Real.log 2) = i * Real.log (θ 2) := by rw [← g7]; ring
      rw [g8] at g5 g6
      push_cast at g2 g6
      rw [abs_le]; constructor <;> nlinarith
    by_contra hcon
    have h3 : 0 < |Real.log (θ n) - κ * Real.log n| := abs_pos.2 (sub_ne_zero.2 hcon)
    obtain ⟨k, hk⟩ := exists_nat_gt (Real.log (θ 2) / |Real.log (θ n) - κ * Real.log n|)
    rw [div_lt_iff₀ h3] at hk
    have h4 := h2 k
    rw [abs_mul, Nat.abs_cast] at h4
    linarith
  have hθpow (n : ℕ) : θ n = (n : ℝ) ^ κ := by
    rcases Nat.eq_zero_or_pos n with rfl | hn
    · rw [h0, Nat.cast_zero, Real.zero_rpow hκ0.ne']
    · have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
      rw [Real.rpow_def_of_pos hn0, ← Real.exp_log (hpos hn), hlog hn, mul_comm]
  have hrat (a b : ℕ) {n : ℕ} (hn : 0 < n) : IsSum s ((a / n : ℝ) ^ κ) ((b / n : ℝ) ^ κ) (((a + b : ℕ) / n : ℝ) ^ κ) := by
    have h2 := isSum_smul (Real.rpow_nonneg (by positivity : (0 : ℝ) ≤ (n : ℝ)⁻¹) κ) (hadd a b)
    have e (c : ℕ) : ((n : ℝ)⁻¹) ^ κ * θ c = (c / n : ℝ) ^ κ := by
      rw [hθpow, ← Real.mul_rpow (by positivity) (by positivity), div_eq_inv_mul]
    rwa [e, e, e] at h2
  refine ⟨κ⁻¹, inv_pos.2 hκ0, fun p => ?_⟩
  have hp1 : IsSum s p (s p) 1 := ⟨zero_le_one, p, by simp, by simp⟩
  have hinv {x : ℝ} (hx : 0 ≤ x) : (x ^ κ⁻¹) ^ κ = x := Real.rpow_inv_rpow hx hκ0.ne'
  set x := (p : ℝ) ^ κ⁻¹ with hx
  set y := ((s p : I) : ℝ) ^ κ⁻¹ with hy
  have hx0 : 0 ≤ x := Real.rpow_nonneg p.2.1 _
  have hy0 : 0 ≤ y := Real.rpow_nonneg (s p).2.1 _
  have hxp : x ^ κ = p := hinv p.2.1
  have hyp : y ^ κ = s p := hinv (s p).2.1
  by_contra hcon
  rcases lt_or_gt_of_ne hcon with h | h
  · obtain ⟨n, hn⟩ := exists_nat_gt (2 / (1 - (x + y)))
    have hpos' : 0 < 1 - (x + y) := by linarith
    rw [div_lt_iff₀ hpos'] at hn
    have hn0 : (0 : ℝ) < n := by
      by_contra h2
      have : (n : ℝ) * (1 - (x + y)) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (not_lt.1 h2) hpos'.le
      linarith
    have a1 := Nat.le_ceil (x * n)
    have a2 := Nat.le_ceil (y * n)
    have a3 := Nat.ceil_lt_add_one (mul_nonneg hx0 hn0.le)
    have a4 := Nat.ceil_lt_add_one (mul_nonneg hy0 hn0.le)
    have h2 := hs.isSum_mono hp1 (hrat ⌈x * n⌉₊ ⌈y * n⌉₊ (by exact_mod_cast hn0))
      (by rw [← hxp]; exact Real.rpow_le_rpow hx0 ((le_div_iff₀ hn0).2 a1) hκ0.le)
      (by rw [← hyp]; exact Real.rpow_le_rpow hy0 ((le_div_iff₀ hn0).2 a2) hκ0.le)
    refine h2.not_gt (Real.rpow_lt_one (by positivity) ((div_lt_one hn0).2 ?_) hκ0)
    push_cast; linarith
  · obtain ⟨n, hn⟩ := exists_nat_gt (2 / (x + y - 1))
    have hpos' : 0 < x + y - 1 := by linarith
    rw [div_lt_iff₀ hpos'] at hn
    have hn0 : (0 : ℝ) < n := by
      by_contra h2
      have : (n : ℝ) * (x + y - 1) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (not_lt.1 h2) hpos'.le
      linarith
    have a1 := Nat.floor_le (mul_nonneg hx0 hn0.le)
    have a2 := Nat.floor_le (mul_nonneg hy0 hn0.le)
    have a3 := Nat.lt_floor_add_one (x * n)
    have a4 := Nat.lt_floor_add_one (y * n)
    have h2 := hs.isSum_mono (hrat ⌊x * n⌋₊ ⌊y * n⌋₊ (by exact_mod_cast hn0)) hp1
      (by rw [← hxp]; exact Real.rpow_le_rpow (by positivity) ((div_le_iff₀ hn0).2 a1) hκ0.le)
      (by rw [← hyp]; exact Real.rpow_le_rpow (by positivity) ((div_le_iff₀ hn0).2 a2) hκ0.le)
    refine h2.not_gt (Real.one_lt_rpow ((one_lt_div hn0).2 ?_) hκ0)
    push_cast; linarith

end IsNeg

end negation

/-! ### Plausibilities -/

section cox

variable {α : Type*} [BooleanAlgebra α]

/-- Cox's conditions on the plausibility `Bel A X` of the proposition `A` under the condition `X ≠ ⊥`. Propositions are the elements of a Boolean
algebra, so that equivalent propositions are equal. -/
structure IsPlausibility (Bel : α → α → I) (F : I → I → I) (S : I → I) : Prop where
  /-- A proposition that follows from the condition is certain. -/
  certain : ∀ A X, X ≠ ⊥ → X ≤ A → Bel A X = 1
  /-- The product rule. -/
  conj : ∀ A B X, A ⊓ X ≠ ⊥ → Bel (A ⊓ B) X = F (Bel B (A ⊓ X)) (Bel A X)
  /-- The negation rule. -/
  neg : ∀ A X, X ≠ ⊥ → Bel Aᶜ X = S (Bel A X)
  continuous_conj : Continuous (Function.uncurry F)
  strict_left : ∀ x y z : I, 0 < x → x < y → 0 < z → F x z < F y z
  strict_right : ∀ x y z : I, 0 < x → x < y → 0 < z → F z x < F z y
  antitone_neg : Antitone S
  /-- There are enough propositions: three plausibilities in a chain can be prescribed approximately. -/
  dense : ∀ a b c : I, ∀ ε > 0, ∃ X B C D : α, D ≤ C ∧ C ≤ B ∧ B ≤ X ∧ C ≠ ⊥ ∧
    dist (Bel B X) a < ε ∧ dist (Bel C B) b < ε ∧ dist (Bel D C) c < ε

variable {Bel : α → α → I} {F : I → I → I} {S : I → I}

namespace IsPlausibility

variable (h : IsPlausibility Bel F S)
include h

theorem exists_seq (a b c : I) : ∃ X B C D : ℕ → α, (∀ n, D n ≤ C n ∧ C n ≤ B n ∧ B n ≤ X n ∧ C n ≠ ⊥) ∧
    Tendsto (fun n => Bel (B n) (X n)) atTop (𝓝 a) ∧ Tendsto (fun n => Bel (C n) (B n)) atTop (𝓝 b) ∧
    Tendsto (fun n => Bel (D n) (C n)) atTop (𝓝 c) := by
  choose X B C D h1 h2 h3 h4 h5 h6 h7 using fun n : ℕ => h.dense a b c (1 / ((n : ℝ) + 1)) (by positivity)
  have h0 := tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)
  exact ⟨X, B, C, D, fun n => ⟨h1 n, h2 n, h3 n, h4 n⟩, tendsto_iff_dist_tendsto_zero.2 (squeeze_zero (fun _ => dist_nonneg) (fun n => (h5 n).le) h0),
    tendsto_iff_dist_tendsto_zero.2 (squeeze_zero (fun _ => dist_nonneg) (fun n => (h6 n).le) h0),
    tendsto_iff_dist_tendsto_zero.2 (squeeze_zero (fun _ => dist_nonneg) (fun n => (h7 n).le) h0)⟩

/-- The product rule for a chain. -/
theorem chain {A B X : α} (hAB : A ≤ B) (hBX : B ≤ X) (hB : B ≠ ⊥) : Bel A X = F (Bel A B) (Bel B X) := by
  have h1 := h.conj B A X (by rwa [inf_eq_left.2 hBX])
  rwa [inf_eq_right.2 hAB, inf_eq_left.2 hBX] at h1

theorem isOp : IsOp F where
  cont := h.continuous_conj
  left := h.strict_left
  right := h.strict_right
  assoc x y z := by
    obtain ⟨X, B, C, D, h1, h2, h3, h4⟩ := h.exists_seq z y x
    have hc := h.continuous_conj
    have l1 : Tendsto (fun n => F (F (Bel (D n) (C n)) (Bel (C n) (B n))) (Bel (B n) (X n))) atTop (𝓝 (F (F x y) z)) :=
      (hc.tendsto (F x y, z)).comp (((hc.tendsto (x, y)).comp (h4.prodMk_nhds h3)).prodMk_nhds h2)
    have l2 : Tendsto (fun n => F (Bel (D n) (C n)) (F (Bel (C n) (B n)) (Bel (B n) (X n)))) atTop (𝓝 (F x (F y z))) :=
      (hc.tendsto (x, F y z)).comp (h4.prodMk_nhds ((hc.tendsto (y, z)).comp (h3.prodMk_nhds h2)))
    refine tendsto_nhds_unique l1 (l2.congr fun n => ?_)
    obtain ⟨a1, a2, a3, a4⟩ := h1 n
    have a5 : B n ≠ ⊥ := ne_bot_of_le_ne_bot a4 a2
    rw [← h.chain a2 a3 a5, ← h.chain a1 (a2.trans a3) a4, ← h.chain a1 a2 a4, ← h.chain (a1.trans a2) a3 a5]
  mul_one x := by
    obtain ⟨X, B, C, D, h1, h2, h3, h4⟩ := h.exists_seq x x x
    have l1 : Tendsto (fun n => F (Bel (B n) (X n)) 1) atTop (𝓝 (F x 1)) :=
      (h.continuous_conj.tendsto (x, 1)).comp (h2.prodMk_nhds tendsto_const_nhds)
    refine tendsto_nhds_unique l1 (h2.congr fun n => ?_)
    obtain ⟨a1, a2, a3, a4⟩ := h1 n
    have a5 : X n ≠ ⊥ := ne_bot_of_le_ne_bot a4 (a2.trans a3)
    have h5 := h.chain a3 le_rfl a5
    rwa [h.certain (X n) (X n) a5 le_rfl] at h5
  one_mul x := by
    obtain ⟨X, B, C, D, h1, h2, h3, h4⟩ := h.exists_seq x x x
    have l1 : Tendsto (fun n => F 1 (Bel (B n) (X n))) atTop (𝓝 (F 1 x)) :=
      (h.continuous_conj.tendsto (1, x)).comp (tendsto_const_nhds.prodMk_nhds h2)
    refine tendsto_nhds_unique l1 (h2.congr fun n => ?_)
    obtain ⟨a1, a2, a3, a4⟩ := h1 n
    have a5 : B n ≠ ⊥ := ne_bot_of_le_ne_bot a4 a2
    have h5 := h.chain le_rfl a3 a5
    rwa [h.certain (B n) (B n) a5 le_rfl] at h5

theorem neg_neg (x : I) : S (S x) = x := by
  have h1 (a b : I) (hab : a < b) : ∃ A X, X ≠ ⊥ ∧ a < Bel A X ∧ Bel A X < b := by
    obtain ⟨c, h1, h2⟩ := exists_between hab
    obtain ⟨X, B, C, D, h3, h4, -, -⟩ := h.exists_seq c c c
    obtain ⟨n, h5, h6⟩ := ((h4.eventually (lt_mem_nhds h1)).and (h4.eventually (gt_mem_nhds h2))).exists
    obtain ⟨a1, a2, a3, a4⟩ := h3 n
    exact ⟨B n, X n, ne_bot_of_le_ne_bot a4 (a2.trans a3), h5, h6⟩
  have h2 {A X : α} (hX : X ≠ ⊥) : S (S (Bel A X)) = Bel A X := by rw [← h.neg A X hX, ← h.neg _ X hX, compl_compl]
  have h3 : Monotone fun x => S (S x) := fun a b hab => h.antitone_neg (h.antitone_neg hab)
  rcases lt_trichotomy (S (S x)) x with h4 | h4 | h4
  · obtain ⟨A, X, hX, a1, a2⟩ := h1 _ _ h4
    have := h3 a2.le
    simp only [h2 hX] at this
    exact absurd a1 this.not_gt
  · exact h4
  · obtain ⟨A, X, hX, a1, a2⟩ := h1 _ _ h4
    have := h3 a1.le
    simp only [h2 hX] at this
    exact absurd a2 this.not_gt

theorem isNeg (g : I ≃o I) (hg : ∀ x y, g (F x y) = g x * g y) : IsNeg fun x => g (S (g.symm x)) := by
  set s : I → I := fun x => g (S (g.symm x)) with hs
  have hanti : Antitone s := fun x y hxy => g.monotone (h.antitone_neg (g.symm.monotone hxy))
  have hinv (x : I) : s (s x) = x := by simp [hs, h.neg_neg]
  have hcont : Continuous s := by
    have h1 : Monotone fun x => σ (s x) := fun x y hxy => by
      have h2 : ((s y : I) : ℝ) ≤ s x := hanti hxy
      refine Subtype.coe_le_coe.1 ?_
      rw [coe_symm_eq, coe_symm_eq]; linarith
    have h2 : Function.Surjective fun x => σ (s x) := fun y => ⟨s (σ y), by simp only [hinv, symm_symm]⟩
    refine (continuous_symm.comp (h1.continuous_of_surjective h2)).congr fun x => ?_
    simp
  refine ⟨hanti, hinv, fun x y z hz hpos => ?_⟩
  have g1 : g 1 = 1 := g.map_top
  have hsg (A X : α) (hX : X ≠ ⊥) : s (g (Bel A X)) = g (Bel Aᶜ X) := by simp [hs, h.neg A X hX]
  -- the equation for plausibilities
  have key {B C X : α} (hCB : C ≤ B) (hBX : B ≤ X) (hC : C ≠ ⊥) (h0 : 0 < s (g (Bel B X) * g (Bel C B))) :
      ∃ w : I, w * s (g (Bel B X) * g (Bel C B)) = s (g (Bel B X)) ∧
        g (Bel B X) * s (g (Bel C B)) = s (g (Bel B X) * g (Bel C B)) * s w := by
    have hB : B ≠ ⊥ := ne_bot_of_le_ne_bot hC hCB
    have hX : X ≠ ⊥ := ne_bot_of_le_ne_bot hB hBX
    have e1 : g (Bel B X) * g (Bel C B) = g (Bel C X) := by rw [h.chain hCB hBX hB, hg, mul_comm]
    have hCX : Cᶜ ⊓ X ≠ ⊥ := fun h1 => by
      have h2 : X ≤ C := by rwa [inf_comm, ← disjoint_iff, disjoint_compl_right_iff] at h1
      rw [e1, h.certain C X hX h2, g1] at h0
      have h4 : s 1 = 0 := le_antisymm (by have := hanti (le_one' : s 0 ≤ 1); rwa [hinv] at this) nonneg'
      exact h0.ne' h4
    have e2 := h.conj Cᶜ Bᶜ X hCX
    have e3 := h.conj Cᶜ B X hCX
    have e4 := h.conj B Cᶜ X (by rwa [inf_eq_left.2 hBX])
    rw [inf_eq_right.2 (compl_le_compl hCB)] at e2
    rw [inf_eq_left.2 hBX] at e4
    rw [inf_comm, e4] at e3
    refine ⟨g (Bel Bᶜ (Cᶜ ⊓ X)), ?_, ?_⟩
    · rw [e1, hsg C X hX, hsg B X hX, e2, hg]
    · rw [e1, hsg C X hX, hsg C B hB, hsg Bᶜ _ hCX, compl_compl]
      have e5 := congrArg g e3
      rw [hg, hg] at e5
      rw [mul_comm, e5, mul_comm]
  -- the limit
  obtain ⟨X, B, C, D, h1, h2, h3, -⟩ := h.exists_seq (g.symm x) (g.symm y) 0
  have hgc : Continuous g := g.continuous
  have l1 : Tendsto (fun n => g (Bel (B n) (X n))) atTop (𝓝 x) := by simpa [Function.comp_def] using (hgc.tendsto _).comp h2
  have l2 : Tendsto (fun n => g (Bel (C n) (B n))) atTop (𝓝 y) := by simpa [Function.comp_def] using (hgc.tendsto _).comp h3
  have l3 := (hcont.tendsto _).comp (l1.mul l2)
  have l4 := (hcont.tendsto _).comp l1
  have hev := l3.eventually (lt_mem_nhds hpos)
  have hpos' : (0 : ℝ) < s (x * y) := hpos
  have l5 : Tendsto (fun n => ((s (g (Bel (B n) (X n))) : I) : ℝ) / s (g (Bel (B n) (X n)) * g (Bel (C n) (B n)))) atTop
      (𝓝 (s x / s (x * y))) :=
    ((continuous_subtype_val.tendsto _).comp l4).div ((continuous_subtype_val.tendsto _).comp l3) hpos'.ne'
  have hz' : (s x : ℝ) / s (x * y) = z := by
    have := congrArg Subtype.val hz
    rw [Icc.coe_mul] at this
    rw [← this]; exact mul_div_cancel_right₀ _ hpos'.ne'
  rw [hz'] at l5
  have l6 := ((continuous_subtype_val.comp (hcont.comp (continuous_projIcc (h := zero_le_one' ℝ)))).tendsto (z : ℝ)).comp l5
  have l7 := ((continuous_subtype_val.tendsto _).comp l3).mul l6
  have l8 := ((continuous_subtype_val.tendsto _).comp l1).mul ((continuous_subtype_val.tendsto _).comp ((hcont.tendsto _).comp l2))
  have hev2 : ∀ᶠ n in atTop, ((g (Bel (B n) (X n)) : I) : ℝ) * s (g (Bel (C n) (B n))) =
      s (g (Bel (B n) (X n)) * g (Bel (C n) (B n))) *
        s (projIcc 0 1 zero_le_one (((s (g (Bel (B n) (X n))) : I) : ℝ) / s (g (Bel (B n) (X n)) * g (Bel (C n) (B n))))) := by
    filter_upwards [hev] with n hn
    obtain ⟨a1, a2, a3, a4⟩ := h1 n
    obtain ⟨w, hw1, hw2⟩ := key a2 a3 a4 hn
    have hn' : (0 : ℝ) < s (g (Bel (B n) (X n)) * g (Bel (C n) (B n))) := hn
    have e1 : ((s (g (Bel (B n) (X n))) : I) : ℝ) / s (g (Bel (B n) (X n)) * g (Bel (C n) (B n))) = w := by
      rw [← hw1, Icc.coe_mul]; exact mul_div_cancel_right₀ _ hn'.ne'
    rw [e1, projIcc_val]
    have := congrArg Subtype.val hw2
    rwa [Icc.coe_mul, Icc.coe_mul] at this
  have hfin := tendsto_nhds_unique (l8.congr' hev2) l7
  refine Subtype.ext ?_
  rw [Icc.coe_mul, Icc.coe_mul]
  simpa using hfin

end IsPlausibility

/-- Q1054106, **Cox's theorem**: let `Bel A X ∈ [0, 1]` be the plausibility of `A` given `X`, for propositions in a Boolean algebra and `X ≠ ⊥`. Assume that
propositions which follow from the condition have the plausibility `1`; that `Bel (A ∧ B | X) = F (Bel (B | A ∧ X), Bel (A | X))` with a
continuous `F` which is strictly increasing in both variables on `(0, 1]`; that `Bel (¬A | X) = S (Bel (A | X))` with a decreasing `S`; and that there are
enough propositions. Then there is a strictly increasing (and hence continuous) bijection `g` of `[0, 1]` such that `P (A | X) = g (Bel (A | X))` is a
conditional probability: it has values in `[0, 1]`, the certain proposition has probability `1`, it is additive for incompatible propositions, and
`P (A ∧ B | X) = P (A | X) P (B | A ∧ X)`. -/
theorem cox (h : IsPlausibility Bel F S) : ∃ g : I ≃o I, ∀ X, X ≠ ⊥ →
    (∀ A, X ≤ A → (g (Bel A X) : ℝ) = 1) ∧
    (∀ A B, A ⊓ B = ⊥ → (g (Bel (A ⊔ B) X) : ℝ) = g (Bel A X) + g (Bel B X)) ∧
    (∀ A, (g (Bel Aᶜ X) : ℝ) = 1 - g (Bel A X)) ∧
    ∀ A B, A ⊓ X ≠ ⊥ → (g (Bel (A ⊓ B) X) : ℝ) = g (Bel A X) * g (Bel B (A ⊓ X)) := by
  obtain ⟨g, hg⟩ := h.isOp.exists_generator
  obtain ⟨m, hm, hsm⟩ := (h.isNeg g hg).exists_exponent
  -- the power `m` as a bijection of the unit interval
  let φ : I → I := fun x => ⟨(x : ℝ) ^ m, Real.rpow_nonneg x.2.1 _, Real.rpow_le_one x.2.1 x.2.2 hm.le⟩
  have hφ : StrictMono φ := fun x y hxy => Subtype.coe_lt_coe.1 (Real.rpow_lt_rpow x.2.1 hxy hm)
  have hφs : Function.Surjective φ := fun y => ⟨⟨(y : ℝ) ^ m⁻¹, Real.rpow_nonneg y.2.1 _, Real.rpow_le_one y.2.1 y.2.2 (inv_pos.2 hm).le⟩,
    Subtype.ext (Real.rpow_inv_rpow y.2.1 hm.ne')⟩
  refine ⟨g.trans (hφ.orderIsoOfSurjective φ hφs), fun X hX => ?_⟩
  set p : α → α → ℝ := fun A X => ((g (Bel A X) : I) : ℝ) ^ m with hp
  change (∀ A, X ≤ A → p A X = 1) ∧ (∀ A B, A ⊓ B = ⊥ → p (A ⊔ B) X = p A X + p B X) ∧ (∀ A, p Aᶜ X = 1 - p A X) ∧
    ∀ A B, A ⊓ X ≠ ⊥ → p (A ⊓ B) X = p A X * p B (A ⊓ X)
  have hone (A X : α) (hX : X ≠ ⊥) (hA : X ≤ A) : p A X = 1 := by
    simp only [hp]
    have : g 1 = 1 := g.map_top
    rw [h.certain A X hX hA, this]; exact Real.one_rpow _
  have hneg (A X : α) (hX : X ≠ ⊥) : p Aᶜ X = 1 - p A X := by
    have h1 := hsm (g (Bel A X))
    simp only [OrderIso.symm_apply_apply, ← h.neg A X hX] at h1
    simp only [hp]; linarith
  have hconj (A B X : α) (hA : A ⊓ X ≠ ⊥) : p (A ⊓ B) X = p A X * p B (A ⊓ X) := by
    simp only [hp]
    rw [h.conj A B X hA, hg, Icc.coe_mul, Real.mul_rpow (g _).2.1 (g _).2.1, mul_comm]
  refine ⟨fun A hA => hone A X hX hA, fun A B hAB => ?_, fun A => hneg A X hX, fun A B hA => hconj A B X hA⟩
  have h1 : p (A ⊔ B) X = 1 - p (Aᶜ ⊓ Bᶜ) X := by rw [← hneg _ X hX, compl_inf, compl_compl, compl_compl]
  have hBA : B ≤ Aᶜ := le_compl_iff_disjoint_left.2 (disjoint_iff.2 hAB)
  by_cases hA : Aᶜ ⊓ X = ⊥
  · -- `A` is certain and `B` is impossible
    have h2 : X ≤ A := by rwa [inf_comm, ← disjoint_iff, disjoint_compl_right_iff] at hA
    have h3 : X ≤ Bᶜ := h2.trans (le_compl_iff_disjoint_right.2 (disjoint_iff.2 hAB))
    have h4 := hneg B X hX
    rw [hone _ X hX h3] at h4
    rw [hone _ X hX (h2.trans le_sup_left), hone A X hX h2]; linarith
  · have h2 := hconj Aᶜ Bᶜ X hA
    have h3 := hconj Aᶜ B X hA
    rw [inf_eq_right.2 hBA] at h3
    rw [h1, h2, hneg B _ hA, mul_sub, mul_one, ← h3, hneg A X hX]; ring

end cox

end Thousand.Cox
