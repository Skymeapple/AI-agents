import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.Deriv.Inv
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Fintype.Pi
import Mathlib.Tactic

/-! # Faustmann's rotation theorem, the Coase theorem, the schema theorem -/

namespace Thousand.AppliedFive

open Finset

/-! ### Forest rotation -/

section Faustmann

/-- The value of bare land if trees are planted now at the cost `c`, cut after `T` years, when the timber is worth `f T`, planted again at once, and so on for ever; `r` is the interest rate. -/
noncomputable def landValue (f : ℝ → ℝ) (c r T : ℝ) : ℝ := ∑' n : ℕ, Real.exp (-r * (n * T)) * (Real.exp (-r * T) * f T - c)

theorem landValue_eq (f : ℝ → ℝ) (c : ℝ) {r T : ℝ} (hr : 0 < r) (hT : 0 < T) : landValue f c r T = (Real.exp (-r * T) * f T - c) / (1 - Real.exp (-r * T)) := by
  have h : ∀ n : ℕ, Real.exp (-r * (n * T)) = Real.exp (-r * T) ^ n := fun n => by rw [← Real.exp_nat_mul]; congr 1; ring
  have h1 : Real.exp (-r * T) < 1 := by rw [Real.exp_lt_one_iff]; nlinarith
  simp_rw [landValue, h]
  rw [tsum_mul_right, tsum_geometric_of_lt_one (Real.exp_pos _).le h1, inv_mul_eq_div]

/-- Q5438320, **Faustmann–Ohlin theorem**: if the rotation period `T > 0` maximizes the value of the land under perpetual forestry, then the trees are cut when the growth of the value of the stand is equal to the interest on the value of the stand
and on the value of the land: `f' T = r f T + r W`, where `W` is the land value. -/
theorem faustmann {f : ℝ → ℝ} {c r T f' : ℝ} (hr : 0 < r) (hT : 0 < T) (hf : HasDerivAt f f' T) (hmax : ∀ T' > 0, landValue f c r T' ≤ landValue f c r T) :
    f' = r * f T + r * landValue f c r T := by
  have h1 : Real.exp (-r * T) < 1 := by rw [Real.exp_lt_one_iff]; nlinarith
  have hD : 1 - Real.exp (-r * T) ≠ 0 := by linarith
  have hloc : IsLocalMax (fun T => (Real.exp (-r * T) * f T - c) / (1 - Real.exp (-r * T))) T := by
    filter_upwards [lt_mem_nhds hT] with x hx
    rw [← landValue_eq f c hr hx, ← landValue_eq f c hr hT]; exact hmax x hx
  have he : HasDerivAt (fun T => Real.exp (-r * T)) (Real.exp (-r * T) * (-r * 1)) T := ((hasDerivAt_id T).const_mul (-r)).exp
  have hder := ((he.mul hf).sub_const c).div (he.const_sub 1) hD
  have h0 := hloc.hasDerivAt_eq_zero hder
  rw [div_eq_zero_iff, or_iff_left (pow_ne_zero 2 hD)] at h0
  rw [landValue_eq f c hr hT]
  have hE := Real.exp_pos (-r * T)
  have h2 : (f' - r * f T) * (1 - Real.exp (-r * T)) = r * (Real.exp (-r * T) * f T - c) := by
    refine mul_left_cancel₀ hE.ne' ?_; simp only [Pi.mul_apply] at h0; linear_combination h0
  have h3 : f' - r * f T = r * ((Real.exp (-r * T) * f T - c) / (1 - Real.exp (-r * T))) := by rw [← mul_div_assoc, eq_div_iff hD, h2]
  linarith

end Faustmann

/-! ### Coase -/

section Coase

variable {I X : Type*} [Fintype I] [Nonempty I]

/-- An agreement: an activity `x` (for example the amount of a pollution) and payments `t i` to the persons, which have the sum zero. -/
def Balanced (t : I → ℝ) : Prop := ∑ i, t i = 0

/-- The agreement `(x, t)` is Pareto efficient: no other agreement is better for somebody and worse for nobody. The utility of the person `i` is the value `v i x` of the activity plus money. -/
def Efficient (v : I → X → ℝ) (x : X) (t : I → ℝ) : Prop :=
  ¬ ∃ x' t', Balanced t' ∧ (∀ i, v i x + t i ≤ v i x' + t' i) ∧ ∃ i, v i x + t i < v i x' + t' i

/-- An agreement is a possible result of bargaining without transaction costs, if the law prescribes the activity `d` and the payments (liabilities) `l` in the case that there is no agreement: it is Pareto efficient, and nobody is worse off than
without agreement. -/
def BargainingResult (v : I → X → ℝ) (d : X) (l : I → ℝ) (x : X) (t : I → ℝ) : Prop :=
  Balanced t ∧ Efficient v x t ∧ ∀ i, v i d + l i ≤ v i x + t i

/-- Q1050037, **Coase theorem**: property rights and liability rules are described by the activity `d` and the payments `l` that hold without agreement. If bargaining has no costs and there are no income effects, then under every rule the activities that can result from bargaining
are the same, namely those that maximize the total value `∑ i, v i x`. The efficiency of the agreement is a part of the definition of a bargaining result. So the allocation is efficient and does not depend on the rule (which only changes the payments). -/
theorem coase (v : I → X → ℝ) (d : X) {l : I → ℝ} (hl : Balanced l) (x : X) :
    (∃ t, BargainingResult v d l x t) ↔ ∀ x', ∑ i, v i x' ≤ ∑ i, v i x := by
  classical
  have hn : (0 : ℝ) < Fintype.card I := by exact_mod_cast Fintype.card_pos
  have hcard : ∀ a : ℝ, ∑ _i : I, a / Fintype.card I = a := fun a => by rw [sum_const, card_univ, nsmul_eq_mul, mul_div_cancel₀ _ hn.ne']
  constructor
  · rintro ⟨t, ht, he, -⟩ x'
    by_contra hlt
    push Not at hlt
    let g := ∑ i, v i x' - ∑ i, v i x
    have hg : 0 < g / Fintype.card I := div_pos (by simp only [g]; linarith) hn
    refine he ⟨x', fun i => v i x + t i - v i x' + g / Fintype.card I, ?_, fun i => by linarith, ?_⟩
    · have ht' : ∑ i, t i = 0 := ht
      rw [Balanced, sum_add_distrib, sum_sub_distrib, sum_add_distrib, hcard, ht']; simp only [g]; ring
    · obtain ⟨i⟩ := ‹Nonempty I›; exact ⟨i, by linarith⟩
  · intro h
    let g := ∑ i, v i x - ∑ i, v i d
    have hg : 0 ≤ g / Fintype.card I := div_nonneg (by simp only [g]; linarith [h d]) hn.le
    have hl' : ∑ i, l i = 0 := hl
    have hb : ∑ i, (v i d + l i - v i x + g / Fintype.card I) = 0 := by
      rw [sum_add_distrib, sum_sub_distrib, sum_add_distrib, hcard, hl']; simp only [g]; ring
    refine ⟨fun i => v i d + l i - v i x + g / Fintype.card I, hb, ?_, fun i => by linarith⟩
    rintro ⟨x', t', ht', h1, h2⟩
    have ht0 : ∑ i, t' i = 0 := ht'
    obtain ⟨i, hi⟩ := h2
    have h3 := sum_lt_sum (fun i _ => h1 i) ⟨i, mem_univ _, hi⟩
    rw [sum_add_distrib, hb, sum_add_distrib, ht0] at h3
    linarith [h x']

end Coase

/-! ### The schema theorem -/

section Schema

variable {l : ℕ}

/-- The binary strings of the length `l`. -/
abbrev Str (l : ℕ) := Fin l → Bool

/-- A schema prescribes the symbols at some positions; `none` is the wildcard. -/
abbrev Schema (l : ℕ) := Fin l → Option Bool

/-- The string is an instance of the schema. -/
def Fits (H : Schema l) (x : Str l) : Prop := ∀ i b, H i = some b → x i = b

instance (H : Schema l) : DecidablePred (Fits H) := fun x => by unfold Fits; infer_instance

/-- The prescribed positions. -/
def fixed (H : Schema l) : Finset (Fin l) := univ.filter fun i => H i ≠ none

/-- The order of a schema: the number of its prescribed positions. -/
def order (H : Schema l) : ℕ := (fixed H).card

/-- The cuts that separate prescribed positions: the cut `c` is between the positions `c - 1` and `c`. -/
def badCuts (H : Schema l) : Finset ℕ := (Ico 1 l).filter fun c => (∃ i ∈ fixed H, i.val < c) ∧ ∃ i ∈ fixed H, c ≤ i.val

/-- The defining length: the distance between the first and the last prescribed position. -/
def definingLength (H : Schema l) : ℕ := (fixed H).sup (fun i => i.val) - (if h : (fixed H).Nonempty then ((fixed H).min' h).val else 0)

theorem card_badCuts (H : Schema l) : (badCuts H).card ≤ definingLength H := by
  by_cases h : (fixed H).Nonempty
  · rw [definingLength, dif_pos h, ← Nat.card_Ioc]
    refine card_le_card fun c hc => ?_
    simp only [badCuts, mem_filter] at hc
    obtain ⟨-, ⟨i, hi, hic⟩, j, hj, hcj⟩ := hc
    rw [mem_Ioc]
    exact ⟨lt_of_le_of_lt (Fin.le_def.1 (min'_le _ _ hi)) hic, hcj.trans (le_sup (f := fun i : Fin l => i.val) hj)⟩
  · have : badCuts H = ∅ := by
      rw [not_nonempty_iff_eq_empty] at h; simp [badCuts, h]
    rw [this]; simp

/-- The offspring of one-point crossover: the first `c` symbols come from `x` and the others from `y`. -/
def cross (c : ℕ) (x y : Str l) : Str l := fun i => if i.val < c then x i else y i

/-- The probability that the string is an instance of the schema after mutation: every symbol is changed independently with the probability `pm`; `μ` is the set of changes. -/
noncomputable def survive (pm : ℝ) (H : Schema l) (x : Str l) : ℝ :=
  ∑ μ : Str l, (∏ i, if μ i then pm else 1 - pm) * if Fits H (fun i => xor (x i) (μ i)) then 1 else 0

/-- The probability that the individual `i` of the population is selected as a parent: proportional to its fitness. -/
noncomputable def sel {N : ℕ} (pop : Fin N → Str l) (f : Str l → ℝ) (i : Fin N) : ℝ := f (pop i) / ∑ j, f (pop j)

/-- The expected number of instances of the schema among the two children of a pair of parents that are selected independently. With the probability `pc` the parents exchange their ends at a cut that is uniformly distributed on the `l - 1` possible places; then
the children mutate. -/
noncomputable def pairExpectation {N : ℕ} (pop : Fin N → Str l) (f : Str l → ℝ) (pc pm : ℝ) (H : Schema l) : ℝ :=
  ∑ i, ∑ j, sel pop f i * sel pop f j * ((1 - pc) * (survive pm H (pop i) + survive pm H (pop j)) +
    pc * ((∑ c ∈ Ico 1 l, (survive pm H (cross c (pop i) (pop j)) + survive pm H (cross c (pop j) (pop i)))) / (l - 1 : ℕ)))

/-- The expected number of instances of the schema in the next generation of `N` individuals, which consists of the children of `N / 2` pairs. -/
noncomputable def nextExpectation {N : ℕ} (pop : Fin N → Str l) (f : Str l → ℝ) (pc pm : ℝ) (H : Schema l) : ℝ :=
  (N : ℝ) / 2 * pairExpectation pop f pc pm H

/-- The number of instances of the schema in the population. -/
def count {N : ℕ} (pop : Fin N → Str l) (H : Schema l) : ℕ := (univ.filter fun i => Fits H (pop i)).card

/-- The mean fitness of the instances of the schema. -/
noncomputable def schemaFitness {N : ℕ} (pop : Fin N → Str l) (f : Str l → ℝ) (H : Schema l) : ℝ := (∑ i ∈ univ.filter fun i => Fits H (pop i), f (pop i)) / count pop H

/-- The mean fitness of the population. -/
noncomputable def meanFitness {N : ℕ} (pop : Fin N → Str l) (f : Str l → ℝ) : ℝ := (∑ i, f (pop i)) / N

theorem survive_nonneg {pm : ℝ} (h0 : 0 ≤ pm) (h1 : pm ≤ 1) (H : Schema l) (x : Str l) : 0 ≤ survive pm H x :=
  sum_nonneg fun μ _ => mul_nonneg (prod_nonneg fun i _ => by split_ifs <;> linarith) (by split_ifs <;> norm_num)

theorem survive_ge {pm : ℝ} (h0 : 0 ≤ pm) (h1 : pm ≤ 1) {H : Schema l} {x : Str l} (hx : Fits H x) : (1 - pm) ^ order H ≤ survive pm H x := by
  let S : Finset (Str l) := Fintype.piFinset fun i => if i ∈ fixed H then {false} else univ
  have h2 : ∑ μ ∈ S, ∏ i, (if μ i then pm else 1 - pm) = (1 - pm) ^ order H := by
    rw [← prod_univ_sum (fun i => if i ∈ fixed H then {false} else univ) fun _ b => if b = true then pm else 1 - pm]
    have : ∀ i, ∑ b ∈ (if i ∈ fixed H then ({false} : Finset Bool) else univ), (if b = true then pm else 1 - pm) = if i ∈ fixed H then 1 - pm else 1 := by
      intro i; split_ifs <;> simp
    simp_rw [this]
    rw [prod_ite, prod_const, prod_const_one, mul_one, filter_mem_eq_inter, univ_inter]; rfl
  rw [← h2, survive]
  refine le_trans (sum_le_sum fun μ hμ => ?_) (sum_le_sum_of_subset_of_nonneg (subset_univ S) fun μ _ _ =>
    mul_nonneg (prod_nonneg fun i _ => by split_ifs <;> linarith) (by split_ifs <;> norm_num))
  rw [if_pos, mul_one]
  intro i b hb
  have := Fintype.mem_piFinset.1 hμ i
  rw [if_pos (by simp [fixed, hb]), mem_singleton] at this
  change xor (x i) (μ i) = b
  rw [this, hx i b hb]; simp

/-- Q357192, **Holland's schema theorem**: in a genetic algorithm with selection proportional to fitness, one-point crossover with the probability `pc` and mutation with the probability `pm` per symbol, let the schema `H` have `m` instances in the present population,
with the mean fitness `f(H)`, and let `a` be the mean fitness of the population. Then the expected number of instances in the next generation is at least `m f(H) / a * (1 - (δ(H) / (l - 1) pc + o(H) pm))`, where `δ(H)` is the defining length and `o(H)` the order of the schema. -/
theorem schema_theorem {N : ℕ} (pop : Fin N → Str l) {f : Str l → ℝ} (hf : ∀ x, 0 < f x) (hN : 0 < N) (hl : 2 ≤ l) {pc pm : ℝ} (hc0 : 0 ≤ pc) (hc1 : pc ≤ 1) (hm0 : 0 ≤ pm)
    (hm1 : pm ≤ 1) (H : Schema l) :
    count pop H * schemaFitness pop f H / meanFitness pop f * (1 - (definingLength H / (l - 1 : ℕ) * pc + order H * pm)) ≤ nextExpectation pop f pc pm H := by
  have hL : (0 : ℝ) < (l - 1 : ℕ) := by exact_mod_cast (by omega : 0 < l - 1)
  haveI : Nonempty (Fin N) := ⟨⟨0, hN⟩⟩
  have hN' : (0 : ℝ) < N := by exact_mod_cast hN
  have hS : 0 < ∑ j, f (pop j) := sum_pos (fun _ _ => hf _) univ_nonempty
  have hsel : ∀ i, 0 ≤ sel pop f i := fun i => div_nonneg (hf _).le hS.le
  have hsel1 : ∑ i, sel pop f i = 1 := by simp only [sel]; rw [← sum_div, div_self hS.ne']
  let P := ∑ i, sel pop f i * if Fits H (pop i) then 1 else 0
  have hP0 : 0 ≤ P := sum_nonneg fun i _ => mul_nonneg (hsel i) (by split_ifs <;> norm_num)
  have hP : count pop H * schemaFitness pop f H / meanFitness pop f = N * P := by
    have h1 : count pop H * schemaFitness pop f H = ∑ i ∈ univ.filter fun i => Fits H (pop i), f (pop i) := by
      rw [schemaFitness]
      by_cases h : count pop H = 0
      · have : (univ.filter fun i => Fits H (pop i)) = ∅ := card_eq_zero.1 h
        rw [this, h]; simp
      · rw [mul_div_cancel₀]; exact_mod_cast h
    have h2 : P = (∑ i ∈ univ.filter fun i => Fits H (pop i), f (pop i)) / ∑ j, f (pop j) := by
      simp only [P, sel, mul_ite, mul_one, mul_zero]
      rw [← sum_filter, sum_div]
    rw [h1, h2, meanFitness]; field_simp
  let σ := (1 - pm) ^ order H
  have hσ0 : 0 ≤ σ := pow_nonneg (by linarith) _
  have sv : ∀ x, σ * (if Fits H x then 1 else 0) ≤ survive pm H x := by
    intro x
    split_ifs with h
    · rw [mul_one]; exact survive_ge hm0 hm1 h
    · rw [mul_zero]; exact survive_nonneg hm0 hm1 H x
  let D : ℝ := definingLength H / (l - 1 : ℕ)
  -- the cuts that do not destroy the schema
  have cuts : ∀ x y : Str l, (1 - D) * (σ * ((if Fits H x then 1 else 0) + if Fits H y then 1 else 0)) ≤
      (∑ c ∈ Ico 1 l, (survive pm H (cross c x y) + survive pm H (cross c y x))) / (l - 1 : ℕ) := by
    intro x y
    have q0 : (0 : ℝ) ≤ σ * ((if Fits H x then 1 else 0) + if Fits H y then 1 else 0) := mul_nonneg hσ0 (by split_ifs <;> norm_num)
    have good : ∀ c ∈ Ico 1 l \ badCuts H, σ * ((if Fits H x then 1 else 0) + if Fits H y then 1 else 0) ≤ survive pm H (cross c x y) + survive pm H (cross c y x) := by
      intro c hc
      rw [mem_sdiff, badCuts, mem_filter, not_and] at hc
      have h1 := hc.2 hc.1
      rw [not_and_or] at h1
      have fx : ∀ {i b}, H i = some b → i ∈ fixed H := fun {i b} h => by simp [fixed, h]
      rcases h1 with h1 | h1
      · push Not at h1
        have e : ∀ u v, Fits H (cross c u v) ↔ Fits H v := fun u v => forall₂_congr fun i b => forall_congr' fun hb => by
          rw [cross, if_neg (by have := h1 i (fx hb); omega)]
        have a := sv (cross c x y); have b := sv (cross c y x)
        simp only [e] at a b
        linarith
      · push Not at h1
        have e : ∀ u v, Fits H (cross c u v) ↔ Fits H u := fun u v => forall₂_congr fun i b => forall_congr' fun hb => by
          rw [cross, if_pos (h1 i (fx hb))]
        have a := sv (cross c x y); have b := sv (cross c y x)
        simp only [e] at a b
        linarith
    have h2 : ((Ico 1 l \ badCuts H).card : ℝ) * (σ * ((if Fits H x then 1 else 0) + if Fits H y then 1 else 0)) ≤
        ∑ c ∈ Ico 1 l, (survive pm H (cross c x y) + survive pm H (cross c y x)) := by
      rw [← nsmul_eq_mul, ← sum_const]
      exact (sum_le_sum good).trans (sum_le_sum_of_subset_of_nonneg sdiff_subset fun c _ _ => add_nonneg (survive_nonneg hm0 hm1 _ _) (survive_nonneg hm0 hm1 _ _))
    rw [le_div_iff₀ hL]
    refine le_trans ?_ h2
    have h3 : ((l - 1 : ℕ) : ℝ) - definingLength H ≤ (Ico 1 l \ badCuts H).card := by
      have h4 := card_badCuts H
      have h5 := card_sdiff_add_card_eq_card (show badCuts H ⊆ Ico 1 l from filter_subset _ _)
      rw [Nat.card_Ico] at h5
      have h6 : l - 1 ≤ (Ico 1 l \ badCuts H).card + definingLength H := by omega
      have : ((l - 1 : ℕ) : ℝ) ≤ (Ico 1 l \ badCuts H).card + definingLength H := by exact_mod_cast h6
      linarith
    calc _ = (((l - 1 : ℕ) : ℝ) - definingLength H) * (σ * ((if Fits H x then 1 else 0) + if Fits H y then 1 else 0)) := by simp only [D]; field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_right h3 q0
  have pair : 2 * P * (σ * (1 - D * pc)) ≤ pairExpectation pop f pc pm H := by
    have h1 : 2 * P * (σ * (1 - D * pc)) = ∑ i, ∑ j, sel pop f i * sel pop f j *
        ((1 - pc * D) * (σ * ((if Fits H (pop i) then 1 else 0) + if Fits H (pop j) then 1 else 0))) := by
      have a1 : ∀ i, ∑ j, sel pop f i * sel pop f j * ((1 - pc * D) * (σ * ((if Fits H (pop i) then 1 else 0) + if Fits H (pop j) then 1 else 0))) =
          (1 - pc * D) * σ * (sel pop f i * (if Fits H (pop i) then 1 else 0) + sel pop f i * P) := by
        intro i
        have : ∀ j, sel pop f i * sel pop f j * ((1 - pc * D) * (σ * ((if Fits H (pop i) then 1 else 0) + if Fits H (pop j) then 1 else 0))) =
          (1 - pc * D) * σ * (sel pop f i * (if Fits H (pop i) then 1 else 0)) * sel pop f j + (1 - pc * D) * σ * sel pop f i * (sel pop f j * if Fits H (pop j) then 1 else 0) := fun j => by ring
        simp_rw [this]
        rw [sum_add_distrib, ← mul_sum, ← mul_sum, hsel1]; ring
      simp_rw [a1]
      rw [← mul_sum, sum_add_distrib, ← sum_mul, hsel1]; ring
    rw [h1]
    refine sum_le_sum fun i _ => sum_le_sum fun j _ => mul_le_mul_of_nonneg_left ?_ (mul_nonneg (hsel i) (hsel j))
    have c1 := mul_le_mul_of_nonneg_left (cuts (pop i) (pop j)) hc0
    have c2 := mul_le_mul_of_nonneg_left (add_le_add (sv (pop i)) (sv (pop j))) (sub_nonneg.2 hc1)
    linarith
  have hσ : 1 - order H * pm ≤ σ := by
    have := one_add_mul_le_pow (a := -pm) (by linarith) (order H)
    have e : σ = (1 + -pm) ^ order H := by simp only [σ]; ring
    rw [e]; linarith
  have hσ1 : σ ≤ 1 := pow_le_one₀ (by linarith) (by linarith)
  have hD0 : 0 ≤ D * pc := mul_nonneg (by positivity) hc0
  have fin : 1 - (D * pc + order H * pm) ≤ σ * (1 - D * pc) := by nlinarith
  rw [hP, nextExpectation]
  have h3 := mul_le_mul_of_nonneg_left pair (show (0 : ℝ) ≤ N / 2 by positivity)
  have h4 := mul_le_mul_of_nonneg_left fin (show 0 ≤ N * P by positivity)
  calc _ ≤ N * P * (σ * (1 - D * pc)) := h4
    _ = (N : ℝ) / 2 * (2 * P * (σ * (1 - D * pc))) := by ring
    _ ≤ _ := h3

end Schema

end Thousand.AppliedFive
