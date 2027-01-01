import Mathlib.LinearAlgebra.Matrix.Permanent
import Mathlib.GroupTheory.Perm.DomMulAct
import Mathlib.Data.Fin.Tuple.Sort
import Mathlib.Probability.Independence.Basic
import Mathlib.MeasureTheory.Constructions.BorelSpace.Order
import Mathlib.MeasureTheory.Measure.Real
import Mathlib.Probability.Notation
import Mathlib.Tactic

/-!
# The Bapat–Beg theorem

The joint distribution of order statistics of independent random variables that need not be identically distributed.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory Finset Equiv

namespace Thousand.BapatBeg

variable {n k : ℕ}

/-- The order statistics: `orderStat x m` is the value at the place `m` (counted from 0) if the numbers `x i` are written
in increasing order. -/
noncomputable def orderStat (x : Fin n → ℝ) (m : Fin n) : ℝ := x (Tuple.sort x m)

theorem orderStat_le_iff (x : Fin n → ℝ) (m : Fin n) (u : ℝ) : orderStat x m ≤ u ↔ (m : ℕ) < #{r | x r ≤ u} := by
  have h1 := Tuple.lt_card_le_iff_apply_le_of_monotone (f := x ∘ Tuple.sort x) (a := u) (j := m) (Tuple.monotone_sort x)
  have h2 : #{r | (x ∘ Tuple.sort x) r ≤ u} = #{r | x r ≤ u} :=
    card_bij' (fun r _ => Tuple.sort x r) (fun r _ => (Tuple.sort x).symm r) (by simp) (by simp) (by simp) (by simp)
  rw [h2] at h1
  exact h1.symm

/-! ### The cells -/

/-- The number of the cell of `u` with respect to the points `t 0 ≤ t 1 ≤ …`: the number of points that are less
than `u`. -/
noncomputable def cell (t : Fin k → ℝ) (u : ℝ) : Fin (k + 1) := ⟨#{j | t j < u}, by
  have := card_filter_le (univ : Finset (Fin k)) (fun j => t j < u)
  rw [card_univ, Fintype.card_fin] at this; omega⟩

theorem card_initial (s : Finset (Fin k)) (hs : ∀ i ∈ s, ∀ j ≤ i, j ∈ s) (j : Fin k) : #s ≤ j ↔ j ∉ s := by
  constructor
  · intro h hj
    have : Iic j ⊆ s := fun i hi => hs j hj i (mem_Iic.1 hi)
    have := card_le_card this
    rw [Fin.card_Iic] at this; omega
  · intro h
    have : s ⊆ Iio j := fun i hi => mem_Iio.2 (not_le.1 fun hji => h (hs i hi j hji))
    have := card_le_card this
    rwa [Fin.card_Iio] at this

theorem cell_le_iff {t : Fin k → ℝ} (ht : Monotone t) (u : ℝ) (j : Fin k) : (cell t u : ℕ) ≤ j ↔ u ≤ t j := by
  rw [cell, card_initial _ (fun i hi j hj => by simp only [mem_filter, mem_univ, true_and] at hi ⊢; exact (ht hj).trans_lt hi)]
  simp

/-- The number of indices in the first `j + 1` cells. -/
def cnt (c : Fin n → Fin (k + 1)) (j : Fin k) : ℕ := #{r | (c r : ℕ) ≤ j}

theorem cnt_monotone (c : Fin n → Fin (k + 1)) : Monotone (cnt c) := fun i j hij => by
  refine card_le_card fun r hr => ?_
  simp only [mem_filter, mem_univ, true_and] at hr ⊢
  exact hr.trans hij

theorem cnt_le (c : Fin n → Fin (k + 1)) (j : Fin k) : cnt c j ≤ n := by
  have := card_filter_le (univ : Finset (Fin n)) (fun r => (c r : ℕ) ≤ j)
  rwa [card_univ, Fintype.card_fin] at this

/-- The sizes of the blocks that are given by the numbers `i 0 ≤ i 1 ≤ … ≤ n`:
`i 0, i 1 - i 0, …, n - i (k - 1)`. -/
def blockSize (n : ℕ) (i : Fin k → ℕ) (b : Fin (k + 1)) : ℕ :=
  (if h : (b : ℕ) < k then i ⟨b, h⟩ else n) - if h : 0 < (b : ℕ) then i ⟨b - 1, by omega⟩ else 0

/-- The block that contains the column `s`: the columns `0, …, i 0 - 1` are in the block 0, the columns
`i 0, …, i 1 - 1` are in the block 1, and so on. -/
def block (i : Fin k → ℕ) (s : Fin n) : Fin (k + 1) := ⟨#{j | i j ≤ (s : ℕ)}, by
  have := card_filter_le (univ : Finset (Fin k)) (fun j => i j ≤ (s : ℕ))
  rw [card_univ, Fintype.card_fin] at this; omega⟩

theorem block_le_iff {i : Fin k → ℕ} (hi : Monotone i) (s : Fin n) (j : Fin k) : (block i s : ℕ) ≤ j ↔ (s : ℕ) < i j := by
  rw [block, card_initial _ (fun a ha j hj => by simp only [mem_filter, mem_univ, true_and] at ha ⊢; exact (hi hj).trans ha)]
  simp

theorem card_fiber (c : Fin n → Fin (k + 1)) (b : Fin (k + 1)) : #{r | c r = b} = blockSize n (cnt c) b := by
  have h1 : #{r | (c r : ℕ) ≤ b} = if h : (b : ℕ) < k then cnt c ⟨b, h⟩ else n := by
    split_ifs with h
    · rfl
    · rw [filter_true_of_mem fun r _ => by have := (c r).2; have := b.2; omega, card_univ, Fintype.card_fin]
  have h2 : #{r | (c r : ℕ) < b} = if h : 0 < (b : ℕ) then cnt c ⟨b - 1, by omega⟩ else 0 := by
    split_ifs with h
    · rw [cnt]; congr 1; ext r; simp only [mem_filter, mem_univ, true_and]; omega
    · rw [card_eq_zero, filter_eq_empty_iff]; intro r _; omega
  rw [blockSize, ← h1, ← h2]
  have h3 : (univ.filter fun r : Fin n => (c r : ℕ) ≤ b) =
      (univ.filter fun r => c r = b) ∪ univ.filter fun r => (c r : ℕ) < b := by
    ext r; simp only [mem_filter, mem_univ, true_and, mem_union, Fin.ext_iff]; omega
  rw [h3, card_union_of_disjoint, Nat.add_sub_cancel]
  rw [disjoint_filter]; intro r _ h h'; rw [h] at h'; omega

theorem cnt_block {i : Fin k → ℕ} (hi : Monotone i) (hn : ∀ j, i j ≤ n) : cnt (block (n := n) i) = i := by
  ext j
  rw [cnt]
  simp only [block_le_iff hi]
  rw [Fin.card_filter_val_lt]
  exact min_eq_right (hn j)

theorem cnt_comp (c : Fin n → Fin (k + 1)) (σ : Perm (Fin n)) : cnt (c ∘ σ) = cnt c := by
  ext j
  exact card_bij' (fun r _ => σ r) (fun r _ => σ.symm r) (by simp) (by simp) (by simp) (by simp)

/-- The number of the permutations that transform `c` into the block function. -/
theorem card_perm {i : Fin k → ℕ} (hi : Monotone i) (hn : ∀ j, i j ≤ n) (c : Fin n → Fin (k + 1)) :
    #{σ : Perm (Fin n) | c ∘ σ = block i} = if cnt c = i then ∏ b, (blockSize n i b).factorial else 0 := by
  split_ifs with h
  · have h1 (b : Fin (k + 1)) : Fintype.card {s : Fin n // block i s = b} = Fintype.card {r // c r = b} := by
      rw [Fintype.card_subtype, Fintype.card_subtype, card_fiber, card_fiber, cnt_block hi hn, h]
    obtain ⟨σ₀, hσ₀⟩ : ∃ σ₀ : Perm (Fin n), c ∘ σ₀ = block i :=
      ⟨Equiv.ofFiberEquiv fun b => Fintype.equivOfCardEq (h1 b), funext fun s => Equiv.ofFiberEquiv_map _ s⟩
    have h2 := DomMulAct.stabilizer_card c
    rw [Fintype.card_subtype] at h2
    have h3 : #{σ : Perm (Fin n) | c ∘ σ = block i} = #{σ : Perm (Fin n) | c ∘ σ = c} := by
      refine card_bij' (fun σ _ => σ * σ₀⁻¹) (fun σ _ => σ * σ₀) ?_ ?_ (by simp) (by simp)
      · intro σ hσ
        simp only [mem_filter, mem_univ, true_and] at hσ ⊢
        rw [Perm.coe_mul, ← Function.comp_assoc, hσ, ← hσ₀]; ext r; simp
      · intro σ hσ
        simp only [mem_filter, mem_univ, true_and] at hσ ⊢
        rw [Perm.coe_mul, ← Function.comp_assoc, hσ, hσ₀]
    rw [h3, h2]
    refine prod_congr rfl fun b _ => ?_
    rw [Fintype.card_subtype, card_fiber, h]
  · rw [card_eq_zero, filter_eq_empty_iff]
    intro σ _ hσ
    exact h (by rw [← cnt_comp c σ, hσ, cnt_block hi hn])

/-! ### The theorem -/

/-- The probability that a random variable with the distribution function `F` is in the cell `b`:
`F (t 0), F (t 1) - F (t 0), …, 1 - F (t (k - 1))`. -/
noncomputable def cellProb (t : Fin k → ℝ) (F : ℝ → ℝ) (b : Fin (k + 1)) : ℝ :=
  (if h : (b : ℕ) < k then F (t ⟨b, h⟩) else 1) - if h : 0 < (b : ℕ) then F (t ⟨b - 1, by omega⟩) else 0

/-- The matrix of the Bapat–Beg formula: the row `r` belongs to the random variable `X r`; the first `i 0` columns are
`F r (t 0)`, the next `i 1 - i 0` columns are `F r (t 1) - F r (t 0)`, …, and the last `n - i (k - 1)` columns are
`1 - F r (t (k - 1))`. -/
noncomputable def bapatBegMatrix (t : Fin k → ℝ) (F : Fin n → ℝ → ℝ) (i : Fin k → ℕ) : Matrix (Fin n) (Fin n) ℝ :=
  Matrix.of fun r s => cellProb t (F r) (block i s)

theorem permanent_eq (t : Fin k → ℝ) (F : Fin n → ℝ → ℝ) {i : Fin k → ℕ} (hi : Monotone i) (hn : ∀ j, i j ≤ n) :
    (bapatBegMatrix t F i).permanent / ∏ b, ((blockSize n i b).factorial : ℝ) =
      ∑ c : Fin n → Fin (k + 1) with cnt c = i, ∏ r, cellProb t (F r) (c r) := by
  have h0 : (∏ b, ((blockSize n i b).factorial : ℝ)) ≠ 0 :=
    prod_ne_zero_iff.2 fun b _ => by exact_mod_cast Nat.factorial_ne_zero _
  rw [div_eq_iff h0, Matrix.permanent]
  rw [← sum_fiberwise (univ : Finset (Perm (Fin n))) (fun σ => block i ∘ σ.symm)
    (fun σ => ∏ s, bapatBegMatrix t F i (σ s) s), sum_filter, sum_mul]
  refine sum_congr rfl fun c _ => ?_
  have h1 : ∀ σ ∈ (univ : Finset (Perm (Fin n))).filter (fun σ => block i ∘ σ.symm = c),
      ∏ s, bapatBegMatrix t F i (σ s) s = ∏ r, cellProb t (F r) (c r) := by
    intro σ hσ
    have hσ := (mem_filter.1 hσ).2
    rw [← hσ, ← Equiv.prod_comp σ (fun r => cellProb t (F r) ((block i ∘ σ.symm) r))]
    exact prod_congr rfl fun s _ => by simp [bapatBegMatrix]
  have h2 : (univ : Finset (Perm (Fin n))).filter (fun σ => block i ∘ σ.symm = c) =
      (univ : Finset (Perm (Fin n))).filter (fun σ : Perm (Fin n) => c ∘ σ = block i) := by
    ext σ
    simp only [mem_filter, mem_univ, true_and]
    constructor
    · rintro rfl; ext s; simp
    · intro h; rw [← h]; ext s; simp
  rw [sum_congr rfl h1, sum_const, h2, card_perm hi hn, nsmul_eq_mul]
  split_ifs
  · push_cast; ring
  · simp

variable {Ω : Type*} [MeasurableSpace Ω] {μ : Measure Ω} [IsProbabilityMeasure μ] {X : Fin n → Ω → ℝ}

theorem measure_cell {Y : Ω → ℝ} (hY : Measurable Y) {t : Fin k → ℝ} (ht : Monotone t) (b : Fin (k + 1)) :
    μ.real {ω | cell t (Y ω) = b} = cellProb t (fun u => μ.real {ω | Y ω ≤ u}) b := by
  have hempty (h : ¬ 0 < (b : ℕ)) : {ω | (cell t (Y ω) : ℕ) < b} = ∅ :=
    Set.eq_empty_iff_forall_notMem.2 fun ω hω => by
      have hω : (cell t (Y ω) : ℕ) < b := hω
      omega
  have h1 : μ.real {ω | (cell t (Y ω) : ℕ) ≤ b} = if h : (b : ℕ) < k then μ.real {ω | Y ω ≤ t ⟨b, h⟩} else 1 := by
    split_ifs with h
    · congr 1; ext ω; exact cell_le_iff ht (Y ω) ⟨b, h⟩
    · have h3 : {ω | (cell t (Y ω) : ℕ) ≤ b} = Set.univ := Set.eq_univ_iff_forall.2 fun ω => by
        change (cell t (Y ω) : ℕ) ≤ b
        have := (cell t (Y ω)).2; have := b.2; omega
      rw [h3]; exact probReal_univ
  have h2 : μ.real {ω | (cell t (Y ω) : ℕ) < b} =
      if h : 0 < (b : ℕ) then μ.real {ω | Y ω ≤ t ⟨b - 1, by omega⟩} else 0 := by
    split_ifs with h
    · congr 1; ext ω
      refine Iff.trans ?_ (cell_le_iff ht (Y ω) ⟨b - 1, by omega⟩)
      simp only [Set.mem_ofPred_eq]; omega
    · rw [hempty h]; simp
  have hm : MeasurableSet {ω | (cell t (Y ω) : ℕ) < b} := by
    by_cases h : 0 < (b : ℕ)
    · have : {ω | (cell t (Y ω) : ℕ) < b} = {ω | Y ω ≤ t ⟨b - 1, by omega⟩} := by
        ext ω
        refine Iff.trans ?_ (cell_le_iff ht (Y ω) ⟨b - 1, by omega⟩)
        simp only [Set.mem_ofPred_eq]; omega
      rw [this]; exact measurableSet_le hY measurable_const
    · rw [hempty h]; exact MeasurableSet.empty
  rw [cellProb, ← h1, ← h2, ← measureReal_sdiff (show {ω | (cell t (Y ω) : ℕ) < b} ⊆ {ω | (cell t (Y ω) : ℕ) ≤ b} from fun ω hω => Nat.le_of_lt hω) hm]
  congr 1; ext ω
  simp only [Set.mem_ofPred_eq, Set.mem_sdiff, Fin.ext_iff]; omega

theorem measurableSet_cell {Y : Ω → ℝ} (hY : Measurable Y) {t : Fin k → ℝ} (b : Fin (k + 1)) :
    MeasurableSet {ω | cell t (Y ω) = b} := by
  have h1 : Measurable fun u : ℝ => ∑ j, if t j < u then 1 else 0 :=
    Finset.measurable_sum _ fun j _ => Measurable.ite measurableSet_Ioi measurable_const measurable_const
  have h2 : {ω | cell t (Y ω) = b} = (fun ω => ∑ j, if t j < Y ω then 1 else 0) ⁻¹' {(b : ℕ)} := by
    ext ω
    change cell t (Y ω) = b ↔ (∑ j, if t j < Y ω then 1 else 0) = (b : ℕ)
    rw [Fin.ext_iff, show (cell t (Y ω) : ℕ) = #{j | t j < Y ω} from rfl, card_filter]
  rw [h2]; exact (h1.comp hY) (measurableSet_singleton _)

/-- Q4857506, **Bapat–Beg theorem**: let `X 0, …, X (n - 1)` be independent real random variables with the distribution
functions `F r u = P(X r ≤ u)`, and let `X₍₀₎ ≤ … ≤ X₍ₙ₋₁₎` be their order statistics. For `t 0 ≤ … ≤ t (k - 1)` the joint
distribution function of the order statistics with the numbers `N 0, …, N (k - 1)` (counted from 0) is
`P(X₍N 0₎ ≤ t 0, …, X₍N (k-1)₎ ≤ t (k - 1)) = ∑ i, perm (A i) / (i 0! (i 1 - i 0)! ⋯ (n - i (k - 1))!)`, where the sum is
over all `i 0 ≤ … ≤ i (k - 1)` with `N j + 1 ≤ i j ≤ n`, and `A i` is the matrix with the entries `F r (t 0)` in the first
`i 0` columns, `F r (t 1) - F r (t 0)` in the next `i 1 - i 0` columns, …, and `1 - F r (t (k - 1))` in the last
columns. -/
theorem bapat_beg (hX : ∀ r, Measurable (X r)) (hind : iIndepFun X μ) (N : Fin k → Fin n) {t : Fin k → ℝ}
    (ht : Monotone t) :
    μ.real {ω | ∀ j, orderStat (fun r => X r ω) (N j) ≤ t j} =
      ∑ i ∈ (Fintype.piFinset fun j => Icc ((N j : ℕ) + 1) n).filter Monotone,
        (bapatBegMatrix t (fun r u => μ.real {ω | X r ω ≤ u}) i).permanent / ∏ b, ((blockSize n i b).factorial : ℝ) := by
  have h1 (c : Fin n → Fin (k + 1)) : μ.real {ω | (fun r => cell t (X r ω)) = c} =
      ∏ r, cellProb t (fun u => μ.real {ω | X r ω ≤ u}) (c r) := by
    have e : {ω | (fun r => cell t (X r ω)) = c} = ⋂ r ∈ (univ : Finset (Fin n)), X r ⁻¹' {u | cell t u = c r} := by
      ext ω; simp [funext_iff]
    rw [e, measureReal_def, hind.measure_inter_preimage_eq_mul univ (sets := fun r => {u | cell t u = c r})
        fun r _ => measurableSet_cell measurable_id _,
      ENNReal.toReal_prod]
    exact prod_congr rfl fun r _ => measure_cell (hX r) ht (c r)
  have h2 : {ω | ∀ j, orderStat (fun r => X r ω) (N j) ≤ t j} =
      ⋃ c ∈ (univ : Finset (Fin n → Fin (k + 1))).filter (fun c => ∀ j, (N j : ℕ) < cnt c j),
        {ω | (fun r => cell t (X r ω)) = c} := by
    ext ω
    simp only [Set.mem_iUnion, mem_filter, mem_univ, true_and, exists_prop]
    change (∀ j, orderStat (fun r => X r ω) (N j) ≤ t j) ↔
      ∃ c : Fin n → Fin (k + 1), (∀ j, (N j : ℕ) < cnt c j) ∧ (fun r => cell t (X r ω)) = c
    rw [exists_eq_right']
    simp only [orderStat_le_iff, cnt, cell_le_iff ht]
  have h3 (c : Fin n → Fin (k + 1)) : MeasurableSet {ω | (fun r => cell t (X r ω)) = c} := by
    have e : {ω | (fun r => cell t (X r ω)) = c} = ⋂ r, {ω | cell t (X r ω) = c r} := by ext ω; simp [funext_iff]
    rw [e]; exact MeasurableSet.iInter fun r => measurableSet_cell (hX r) _
  rw [h2, measureReal_def, measure_biUnion_finset (fun c _ d _ hcd => Set.disjoint_left.2 fun ω
    (h : (fun r => cell t (X r ω)) = c) (h' : (fun r => cell t (X r ω)) = d) => hcd (h.symm.trans h')) fun c _ => h3 c,
    ENNReal.toReal_sum fun _ _ => measure_ne_top _ _]
  rw [← sum_fiberwise_of_maps_to (g := cnt) (t := (Fintype.piFinset fun j => Icc ((N j : ℕ) + 1) n).filter Monotone)]
  · refine sum_congr rfl fun i hi => ?_
    obtain ⟨hi1, hi2⟩ := mem_filter.1 hi
    have hi1 := fun j => mem_Icc.1 (Fintype.mem_piFinset.1 hi1 j)
    rw [permanent_eq t _ hi2 fun j => (hi1 j).2, filter_filter]
    refine sum_congr ?_ fun c _ => h1 c
    ext c
    simp only [mem_filter, mem_univ, true_and]
    exact ⟨fun h => h.2, fun h => ⟨fun j => by rw [h]; exact (hi1 j).1, h⟩⟩
  · intro c hc
    have hc := (mem_filter.1 hc).2
    exact mem_filter.2 ⟨Fintype.mem_piFinset.2 fun j => mem_Icc.2 ⟨hc j, cnt_le c j⟩, cnt_monotone c⟩

end Thousand.BapatBeg
