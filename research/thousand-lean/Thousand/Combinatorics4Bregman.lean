import Mathlib.Analysis.Convex.SpecificFunctions.Basic
import Mathlib.Analysis.SpecialFunctions.Log.NegMulLog
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.LinearAlgebra.Matrix.Permanent
import Mathlib.Tactic

/-! # The Bregman–Minc inequality -/

universe u

namespace Thousand.Bregman

open Finset

/-- The logarithm of `(r !) ^ (1 / r)`. -/
noncomputable def g (r : ℕ) : ℝ := Real.log (r.factorial) / r

theorem mul_g (r : ℕ) : r * g r = Real.log (r.factorial) := by
  unfold g
  rcases Nat.eq_zero_or_pos r with rfl | h
  · simp
  · rw [mul_div_cancel₀]; exact_mod_cast h.ne'

section

variable {α β : Type*} [Fintype α] [Fintype β] [DecidableEq α] [DecidableEq β]

open Classical in
/-- The bijections that are compatible with the relation `A`. -/
noncomputable def good (A : α → β → Prop) : Finset (α ≃ β) := univ.filter fun e => ∀ i, A i (e i)

open Classical in
/-- The number of the elements that are related to `i`. -/
noncomputable def deg (A : α → β → Prop) (i : α) : ℕ := (univ.filter fun k => A i k).card

/-- The relation without the row `i` and the column `k`. -/
def minor (A : α → β → Prop) (i : α) (k : β) : {a // a ≠ i} → {b // b ≠ k} → Prop := fun a b => A a b

open Classical in
theorem card_fiber_le (A : α → β → Prop) (i : α) (k : β) : ((good A).filter fun e => e i = k).card ≤ (good (minor A i k)).card := by
  refine card_le_card_of_injOn (fun e => if h : e i = k then e.subtypeEquiv (fun a => by rw [← h, ne_eq, ne_eq, e.apply_eq_iff_eq]) else
      if h' : Nonempty ({a // a ≠ i} ≃ {b // b ≠ k}) then h'.some else (e.subtypeEquiv (p := fun a => a ≠ i) (q := fun b => b ≠ e i) (fun a => by
        rw [ne_eq, ne_eq, e.apply_eq_iff_eq])).trans ((Equiv.swap (e i) k).subtypeEquiv fun b => by
          rw [ne_eq, ne_eq, ← Equiv.apply_eq_iff_eq (Equiv.swap (e i) k), Equiv.swap_apply_left])) ?_ ?_
  · intro e he
    obtain ⟨h1, h2⟩ := mem_filter.1 (mem_coe.1 he)
    rw [good, mem_filter] at h1
    simp only [dif_pos h2]
    rw [mem_coe, good, mem_filter]
    exact ⟨mem_univ _, fun a => h1.2 a⟩
  · intro e he e' he' hee
    have h2 := (mem_filter.1 (mem_coe.1 he)).2
    have h2' := (mem_filter.1 (mem_coe.1 he')).2
    simp only [dif_pos h2, dif_pos h2'] at hee
    ext a
    by_cases ha : a = i
    · rw [ha, h2, h2']
    · exact congrArg Subtype.val (Equiv.congr_fun hee ⟨a, ha⟩)

open Classical in
theorem deg_minor (A : α → β → Prop) (i : α) (k : β) (j : {a // a ≠ i}) : deg (minor A i k) j = if A j k then deg A j - 1 else deg A j := by
  have h1 : (deg (minor A i k) j) = ((univ.filter fun b => A j b).erase k).card := by
    unfold deg
    rw [← card_map (Function.Embedding.subtype _)]
    congr 1
    ext b
    simp only [mem_map, mem_filter, mem_univ, true_and, Function.Embedding.coe_subtype, mem_erase, minor]
    constructor
    · rintro ⟨c, hc, rfl⟩; exact ⟨c.2, (mem_filter.1 hc).2⟩
    · rintro ⟨hb, h⟩; exact ⟨⟨b, hb⟩, mem_filter.2 ⟨mem_univ _, h⟩, rfl⟩
  rw [h1]
  split_ifs with h
  · rw [card_erase_of_mem (by simpa using h)]; rfl
  · rw [erase_eq_of_notMem (by simpa using h)]; rfl

/-- The convexity of `x log x`. -/
theorem jensen {ι : Type*} (s : Finset ι) (hs : s.Nonempty) (x : ι → ℝ) (hx : ∀ k ∈ s, 0 ≤ x k) :
    (∑ k ∈ s, x k) * Real.log (∑ k ∈ s, x k) ≤ (∑ k ∈ s, x k) * Real.log s.card + ∑ k ∈ s, x k * Real.log (x k) := by
  have hc : (0 : ℝ) < s.card := by exact_mod_cast hs.card_pos
  have h := Real.convexOn_mul_log.map_sum_le (t := s) (w := fun _ => (s.card : ℝ)⁻¹) (p := x) (fun _ _ => (inv_pos.2 hc).le)
    (by rw [sum_const, nsmul_eq_mul, mul_inv_cancel₀ hc.ne']) hx
  simp only [smul_eq_mul, ← mul_sum] at h
  have h0 := sum_nonneg hx
  rcases h0.eq_or_lt with h0 | h0
  · rw [← h0, zero_mul, zero_mul, zero_add]
    have : ∀ k ∈ s, x k = 0 := (sum_eq_zero_iff_of_nonneg hx).1 h0.symm
    rw [sum_eq_zero fun k hk => by rw [this k hk, zero_mul]]
  · rw [Real.log_mul (inv_ne_zero hc.ne') h0.ne', Real.log_inv, mul_assoc] at h
    have := le_of_mul_le_mul_left h (inv_pos.2 hc)
    linarith

end

/-- The logarithmic form of the inequality. -/
theorem log_bound (n : ℕ) : ∀ (α β : Type u) [Fintype α] [Fintype β] [DecidableEq α] [DecidableEq β] (A : α → β → Prop), Fintype.card α = n →
    (good A).Nonempty → Real.log (good A).card ≤ ∑ i, g (deg A i) := by
  classical
  induction n with
  | zero =>
    intro α β _ _ _ _ A hn _
    have : IsEmpty α := Fintype.card_eq_zero_iff.1 hn
    have h1 : (good A).card ≤ 1 := by
      refine card_le_one.2 fun e _ e' _ => ?_
      ext a; exact isEmptyElim a
    have h2 : ((good A).card : ℝ) ≤ 1 := by exact_mod_cast h1
    simpa using Real.log_nonpos (Nat.cast_nonneg _) h2
  | succ n ih =>
    intro α β _ _ _ _ A hn hne
    have mem : ∀ {e}, e ∈ good A ↔ ∀ i, A i (e i) := fun {e} => by simp [good]
    obtain ⟨N, hN⟩ : ∃ N : ℝ, N = (good A).card := ⟨_, rfl⟩
    have hN0 : 0 < N := by rw [hN]; exact_mod_cast hne.card_pos
    let F : α → β → ℕ := fun i k => ((good A).filter fun e => e i = k).card
    -- the convexity for one row
    have row : ∀ i, N * Real.log N ≤ N * Real.log (deg A i) + ∑ e ∈ good A, Real.log (F i (e i)) := by
      intro i
      let R := univ.filter fun k => A i k
      have hR : R.Nonempty := by obtain ⟨e, he⟩ := hne; exact ⟨e i, by simpa [R] using mem.1 he i⟩
      have hsum : ∑ k ∈ R, (F i k : ℝ) = N := by
        rw [hN, card_eq_sum_card_fiberwise (f := fun e : α ≃ β => e i) (t := R) fun e he => by simpa [R] using mem.1 he i]
        push_cast; rfl
      have h := jensen R hR (fun k => (F i k : ℝ)) fun _ _ => Nat.cast_nonneg _
      rw [hsum] at h
      refine h.trans (le_of_eq ?_)
      congr 1
      rw [← sum_fiberwise_of_maps_to (s := good A) (t := R) (g := fun e : α ≃ β => e i) fun e he => by simpa [R] using mem.1 he i]
      refine sum_congr rfl fun k _ => ?_
      rw [sum_congr rfl fun e he => by rw [(mem_filter.1 he).2], sum_const, nsmul_eq_mul]
    -- the bound for one permutation
    have one : ∀ e ∈ good A, ∑ i, (Real.log (deg A i) + Real.log (F i (e i))) ≤ (n + 1 : ℕ) * ∑ j, g (deg A j) := by
      intro e he
      have hA := mem.1 he
      have hdeg : ∀ j, 0 < deg A j := fun j => card_pos.2 ⟨e j, by simpa using hA j⟩
      have step : ∀ i, Real.log (F i (e i)) ≤ ∑ j ∈ univ.erase i, if A j (e i) then g (deg A j - 1) else g (deg A j) := by
        intro i
        have hpos : 0 < F i (e i) := card_pos.2 ⟨e, mem_filter.2 ⟨he, rfl⟩⟩
        have hle := card_fiber_le A i (e i)
        have h1 := ih _ _ (minor A i (e i)) (by rw [Fintype.card_subtype_compl, hn, Fintype.card_subtype_eq]; rfl) (card_pos.1 (lt_of_lt_of_le hpos hle))
        refine (Real.log_le_log (by exact_mod_cast hpos) (by exact_mod_cast hle)).trans (h1.trans (le_of_eq ?_))
        rw [sum_subtype (univ.erase i) (p := fun a => a ≠ i) (by simp)]
        refine sum_congr rfl fun j _ => ?_
        rw [deg_minor]; split_ifs <;> rfl
      rw [mul_sum]
      calc ∑ i, (Real.log (deg A i) + Real.log (F i (e i)))
          ≤ ∑ i, (Real.log (deg A i) + ∑ j ∈ univ.erase i, if A j (e i) then g (deg A j - 1) else g (deg A j)) := sum_le_sum fun i _ => by linarith [step i]
        _ = ∑ j, (Real.log (deg A j) + ∑ i ∈ univ.erase j, if A j (e i) then g (deg A j - 1) else g (deg A j)) := by
            rw [sum_add_distrib, sum_add_distrib]
            congr 1
            exact sum_comm' fun i j => by simp [eq_comm]
        _ = ∑ j, (n + 1 : ℕ) * g (deg A j) := by
            refine sum_congr rfl fun j _ => ?_
            obtain ⟨d, hd⟩ := Nat.exists_eq_succ_of_ne_zero (hdeg j).ne'
            have c1 : (univ.filter fun i => A j (e i)).card = d + 1 := by
              rw [← Nat.succ_eq_add_one, ← hd]
              refine card_bij (fun i _ => e i) (by simp) (fun _ _ _ _ h => e.injective h) fun k hk => ⟨e.symm k, by simpa using hk, by simp⟩
            have c2 : ((univ.erase j).filter fun i => A j (e i)).card = d := by
              rw [filter_erase, card_erase_of_mem (by simpa using hA j), c1]; rfl
            have c3 : ((univ.erase j).filter fun i => ¬ A j (e i)).card + d = n := by
              have := card_filter_add_card_filter_not (s := univ.erase j) (fun i => A j (e i))
              rw [c2, card_erase_of_mem (mem_univ _), card_univ, hn] at this
              omega
            rw [sum_ite, sum_const, sum_const, nsmul_eq_mul, nsmul_eq_mul, c2, hd, Nat.succ_sub_one, mul_g, ← add_assoc, Nat.succ_eq_add_one,
              ← Real.log_mul (by positivity) (by positivity)]
            have h3 : ((d + 1 : ℕ) : ℝ) * (d.factorial : ℝ) = ((d + 1).factorial : ℝ) := by rw [Nat.factorial_succ]; push_cast; ring
            rw [h3, ← mul_g, ← add_mul, ← Nat.cast_add]
            congr 2; omega
    have h1 : (n + 1 : ℕ) * (N * Real.log N) ≤ N * ((n + 1 : ℕ) * ∑ j, g (deg A j)) := by
      calc (n + 1 : ℕ) * (N * Real.log N) = ∑ _i : α, N * Real.log N := by rw [sum_const, card_univ, hn, nsmul_eq_mul]
        _ ≤ ∑ i, (N * Real.log (deg A i) + ∑ e ∈ good A, Real.log (F i (e i))) := sum_le_sum fun i _ => row i
        _ = ∑ e ∈ good A, ∑ i, (Real.log (deg A i) + Real.log (F i (e i))) := by
            simp_rw [sum_add_distrib]
            rw [sum_const, nsmul_eq_mul, ← hN, mul_sum, sum_comm (s := good A)]
        _ ≤ ∑ _e ∈ good A, (n + 1 : ℕ) * ∑ j, g (deg A j) := sum_le_sum one
        _ = _ := by rw [sum_const, nsmul_eq_mul, ← hN]
    rw [← hN]
    have h2 : (0 : ℝ) < N * (n + 1 : ℕ) := by positivity
    exact le_of_mul_le_mul_left (by linarith) h2

/-- Q25304301, **Bregman–Minc inequality**: let `A` be a square matrix with entries `0` and `1`, and let `r i` be the sum of the row `i`. Then the permanent of `A` is at most the product of the numbers
`(r i !) ^ (1 / r i)`. -/
theorem bregman_minc {ι : Type*} [Fintype ι] [DecidableEq ι] (A : Matrix ι ι ℕ) (hA : ∀ i j, A i j = 0 ∨ A i j = 1) :
    (A.permanent : ℝ) ≤ ∏ i, ((∑ j, A i j).factorial : ℝ) ^ (1 / ((∑ j, A i j : ℕ) : ℝ)) := by
  classical
  have h1 : A.permanent = (good fun i j => A i j = 1).card := by
    rw [← Matrix.permanent_transpose, Matrix.permanent, good, card_filter]
    refine sum_congr rfl fun σ _ => ?_
    simp only [Matrix.transpose_apply]
    split_ifs with h
    · exact prod_eq_one fun i _ => h i
    · push Not at h
      obtain ⟨i, hi⟩ := h
      exact prod_eq_zero (mem_univ i) ((hA _ _).resolve_right hi)
  have h2 : ∀ i, ∑ j, A i j = deg (fun i j => A i j = 1) i := by
    intro i
    rw [deg, card_filter]
    exact sum_congr rfl fun j _ => by rcases hA i j with h | h <;> simp [h]
  rw [h1]
  rcases (good fun i j => A i j = 1).eq_empty_or_nonempty with he | hne
  · rw [he, card_empty, Nat.cast_zero]
    exact prod_nonneg fun i _ => Real.rpow_nonneg (Nat.cast_nonneg _) _
  · have h3 := log_bound _ ι ι (fun i j => A i j = 1) rfl hne
    have hpos : (0 : ℝ) < (good fun i j => A i j = 1).card := by exact_mod_cast hne.card_pos
    rw [Real.log_le_iff_le_exp hpos, Real.exp_sum] at h3
    refine h3.trans (le_of_eq (prod_congr rfl fun i _ => ?_))
    rw [h2, Real.rpow_def_of_pos (by exact_mod_cast Nat.factorial_pos _), g, mul_one_div]

end Thousand.Bregman
