import Mathlib

/-! # Progressive tax schedules (81) -/

namespace Discipline.Tax

open Finset

/-- A bracket schedule: bracket `i` begins at the income `start i` and is taxed at the marginal rate
`rate i`. Brackets `0, …, top` are in use; the last one has no upper end. The first begins at `0`. -/
structure Schedule where
  /-- the index of the last bracket -/
  top : ℕ
  /-- lower ends of the brackets -/
  start : ℕ → ℝ
  /-- marginal rates -/
  rate : ℕ → ℝ
  start_zero : start 0 = 0
  start_lt : ∀ i < top, start i < start (i + 1)
  rate_nonneg : ∀ i ≤ top, 0 ≤ rate i
  rate_lt_one : ∀ i ≤ top, rate i < 1

namespace Schedule

/-- The part of the income `x` above `a`. -/
noncomputable def above (a x : ℝ) : ℝ := max (x - a) 0

variable (T : Schedule)

/-- The part of the income `x` that falls into bracket `i`. -/
noncomputable def part (i : ℕ) (x : ℝ) : ℝ :=
  if i < T.top then max (min x (T.start (i + 1)) - T.start i) 0 else max (x - T.start i) 0

/-- The tax on the income `x`: in each bracket, the rate times the income that falls into it. -/
noncomputable def tax (x : ℝ) : ℝ := ∑ i ∈ range (T.top + 1), T.rate i * T.part i x

/-- Income after tax. -/
noncomputable def net (x : ℝ) : ℝ := x - T.tax x

theorem part_lt {i : ℕ} (hi : i < T.top) (x : ℝ) :
    T.part i x = above (T.start i) x - above (T.start (i + 1)) x := by
  have := T.start_lt i hi
  rw [part, if_pos hi, above, above]
  rcases le_total x (T.start (i + 1)) with h | h
  · rw [min_eq_left h, max_eq_right (a := x - T.start (i + 1)) (by linarith), sub_zero]
  · rw [min_eq_right h, max_eq_left (by linarith), max_eq_left (by linarith), max_eq_left (by linarith)]
    ring

theorem part_top (x : ℝ) : T.part T.top x = above (T.start T.top) x := by
  rw [part, if_neg (lt_irrefl _), above]

theorem part_mono {i : ℕ} (hi : i ≤ T.top) : Monotone (T.part i) := by
  intro x y h
  unfold part
  split_ifs <;> gcongr

/-- The brackets divide the income without gap or overlap. -/
theorem sum_part {x : ℝ} (hx : 0 ≤ x) : ∑ i ∈ range (T.top + 1), T.part i x = x := by
  rw [sum_range_succ, part_top, sum_congr rfl fun i hi => T.part_lt (mem_range.1 hi) x,
    sum_range_sub', T.start_zero]
  simp [above, hx]

/-- Entry 81, **the tax is a continuous function of income**. -/
theorem continuous_tax : Continuous T.tax := by
  refine continuous_finsetSum _ fun i _ => ?_
  suffices h : Continuous (T.part i) from continuous_const.mul h
  by_cases hi : i < T.top
  · have e : T.part i = fun x => max (min x (T.start (i + 1)) - T.start i) 0 := funext fun x => if_pos hi
    rw [e]; fun_prop
  · have e : T.part i = fun x => max (x - T.start i) 0 := funext fun x => if_neg hi
    rw [e]; fun_prop

theorem convexOn_above (a : ℝ) : ConvexOn ℝ Set.univ (above a) := by
  have h1 : ConvexOn ℝ Set.univ fun x : ℝ => x - a := by
    refine ⟨convex_univ, fun x _ y _ r s _ _ hrs => le_of_eq ?_⟩
    simp only [smul_eq_mul]
    linear_combination a * hrs
  exact h1.sup (convexOn_const 0 convex_univ)

/-- Summation by parts: each threshold adds the jump of the rate to the slope. -/
theorem tax_eq (x : ℝ) : T.tax x = T.rate 0 * above (T.start 0) x +
    ∑ i ∈ range T.top, (T.rate (i + 1) - T.rate i) * above (T.start (i + 1)) x := by
  rw [tax, sum_range_succ, part_top, sum_congr rfl fun i hi => by rw [T.part_lt (mem_range.1 hi) x]]
  generalize T.top = n
  induction n with
  | zero => simp
  | succ n ih => rw [sum_range_succ, sum_range_succ, ← add_assoc, ← ih]; ring

/-- Entry 81, **the tax is a convex function of income when the rates increase** from bracket to bracket. -/
theorem convexOn_tax (h : ∀ i < T.top, T.rate i ≤ T.rate (i + 1)) : ConvexOn ℝ Set.univ T.tax := by
  have e : T.tax = fun x => T.rate 0 * above (T.start 0) x +
      ∑ i ∈ range T.top, (T.rate (i + 1) - T.rate i) * above (T.start (i + 1)) x := funext T.tax_eq
  rw [e]
  refine ((convexOn_above _).smul (T.rate_nonneg 0 (Nat.zero_le _))).add ?_
  have key : ∀ s ⊆ range T.top, ConvexOn ℝ Set.univ fun x =>
      ∑ i ∈ s, (T.rate (i + 1) - T.rate i) * above (T.start (i + 1)) x := by
    intro s
    induction s using Finset.induction_on with
    | empty => exact fun _ => by simpa using convexOn_const (0 : ℝ) convex_univ
    | insert i s hi ih =>
      intro hs
      simp only [sum_insert hi]
      exact ((convexOn_above _).smul
        (sub_nonneg.2 (h i (mem_range.1 (hs (mem_insert_self _ _)))))).add
        (ih fun j hj => hs (mem_insert_of_mem hj))
  exact key _ (Subset.refl _)

/-- Entry 81, **income after tax strictly increases with income**: a raise never lowers what is left, even
when it leads into a higher bracket. -/
theorem strictMonoOn_net : StrictMonoOn T.net (Set.Ici 0) := by
  intro x hx y hy hxy
  have h : ∀ z, 0 ≤ z → T.net z = ∑ i ∈ range (T.top + 1), (1 - T.rate i) * T.part i z := fun z hz => by
    rw [net, tax]
    conv_lhs => rw [← T.sum_part hz]
    simp [sub_mul, T.sum_part hz]
  rw [h x hx, h y hy]
  have hle : ∀ i ∈ range (T.top + 1), T.part i x ≤ T.part i y := fun i hi =>
    T.part_mono (Nat.lt_succ_iff.1 (mem_range.1 hi)) hxy.le
  have hpos : ∀ i ∈ range (T.top + 1), 0 < 1 - T.rate i := fun i hi =>
    sub_pos.2 (T.rate_lt_one i (Nat.lt_succ_iff.1 (mem_range.1 hi)))
  refine sum_lt_sum (fun i hi => mul_le_mul_of_nonneg_left (hle i hi) (hpos i hi).le) ?_
  have : ∑ i ∈ range (T.top + 1), T.part i x < ∑ i ∈ range (T.top + 1), T.part i y := by
    rwa [T.sum_part hx, T.sum_part hy]
  obtain ⟨i, hi, hlt⟩ := exists_lt_of_sum_lt this
  exact ⟨i, hi, mul_lt_mul_of_pos_left hlt (hpos i hi)⟩

/-- The tax lies between zero and the income. -/
theorem tax_mem {x : ℝ} (hx : 0 ≤ x) : 0 ≤ T.tax x ∧ T.tax x ≤ x := by
  have h0 : T.tax 0 = 0 := by
    have hp : ∀ i ∈ range (T.top + 1), 0 ≤ T.part i 0 := fun i _ => by
      unfold part; split_ifs <;> exact le_max_right _ _
    have := (sum_eq_zero_iff_of_nonneg hp).1 (T.sum_part le_rfl)
    exact sum_eq_zero fun i hi => by rw [this i hi, mul_zero]
  refine ⟨sum_nonneg fun i hi => mul_nonneg
    (T.rate_nonneg i (Nat.lt_succ_iff.1 (mem_range.1 hi))) ?_, ?_⟩
  · unfold part; split_ifs <;> exact le_max_right _ _
  · have := T.strictMonoOn_net.monotoneOn (Set.mem_Ici.2 le_rfl) (Set.mem_Ici.2 hx) hx
    simp only [net, h0] at this
    linarith

/-- An example with three brackets. -/
noncomputable example : Schedule where
  top := 2
  start i := 10000 * i
  rate i := i / 10
  start_zero := by simp
  start_lt i _ := by push_cast; linarith
  rate_nonneg i _ := by positivity
  rate_lt_one i hi := by
    have : (i : ℝ) ≤ 2 := by exact_mod_cast hi
    linarith

end Schedule

end Discipline.Tax
