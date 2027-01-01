import Thousand.Applied3Economics
import Mathlib.Tactic

/-! # The no-trade theorem of Milgrom and Stokey with a payoff-relevant part of the state -/

namespace Thousand.NoTrade

open Finset Thousand.Economics

variable {N Ω G Θ : Type*} [Fintype N] [Fintype Ω]

/-- A function of the state depends only on the part `θ` of the state. -/
def DependsOn {X : Type*} (θ : Ω → Θ) (f : Ω → X) : Prop := ∀ a b, θ a = θ b → f a = f b

/-- In the economy `Y` the utilities and the initial allocation depend on the state only through its payoff-relevant part `θ`.
(The private information may depend on the whole state.) -/
structure PayoffRelevant (Y : Economy N Ω G) (θ : Ω → Θ) : Prop where
  u : ∀ i, DependsOn θ (Y.u i)
  e : ∀ i, DependsOn θ (Y.e i)

/-- The allocation `e` is Pareto efficient ex ante among the allocations that depend only on `θ`: no feasible trade that depends only on `θ` makes
some agent better off and nobody worse off. -/
def EfficientFor (Y : Economy N Ω G) (θ : Ω → Θ) : Prop :=
  ¬ ∃ t, (∀ i, DependsOn θ (t i)) ∧ Y.Feasible t ∧ (∀ i, Y.exAnte 0 i ≤ Y.exAnte t i) ∧ ∃ i, Y.exAnte 0 i < Y.exAnte t i

open Classical in
/-- The **no-trade theorem** as in the paper of Milgrom and Stokey: the state has a payoff-relevant part `θ`; utilities and the initial allocation `e`
depend only on `θ`, the agents are weakly averse to risk, and `e` is Pareto efficient ex ante among the allocations that depend only on `θ`. If
it is common knowledge at `ω` that a feasible trade `t` that depends only on `θ` is acceptable to every agent, then, in every state
that is possible according to the common knowledge, every agent is indifferent between `t` and no trade. -/
theorem no_trade_contingent [Nonempty N] {Y : Economy N Ω G} {θ : Ω → Θ} (hY : PayoffRelevant Y θ) (hE : EfficientFor Y θ)
    (hconc : ∀ i a, ConcaveOn ℝ (Y.cons i) (Y.u i a)) {t : N → Ω → G → ℝ} (hθ : ∀ i, DependsOn θ (t i)) (ht : Y.Feasible t) {ω : Ω}
    (hck : CommonKnowledge Y.info (Y.Acceptable t) ω) :
    ∀ a ∈ reach Y.info ω, ∀ i, condExp Y.prior (Y.info i) (fun b => Y.u i b (Y.e i b + t i b)) a =
      condExp Y.prior (Y.info i) (fun b => Y.u i b (Y.e i b)) a := by
  set M := reach Y.info ω with hMdef
  have hM : ∀ i, ∀ a ∈ M, ∀ b, Y.info i a b → b ∈ M := fun i a ha b hab => ha.tail ⟨i, hab⟩
  have hacc := hck.reach_subset
  let D : N → Ω → ℝ := fun i a => Y.u i a (Y.e i a + t i a) - Y.u i a (Y.e i a)
  have hDθ : ∀ i, DependsOn θ (D i) := fun i a b h => by simp only [D]; rw [hY.u i a b h, hY.e i a b h, hθ i a b h]
  have hq : ∀ i a, 0 < ∑ b with Y.info i a b, Y.prior b := fun i a =>
    sum_pos (fun b _ => Y.prior_pos b) ⟨a, by simpa using (Y.info i).refl a⟩
  have hcell : ∀ i, ∀ a ∈ M, 0 ≤ ∑ b with Y.info i a b, Y.prior b * D i b := by
    intro i a ha
    have := hacc ha i
    rw [condExp, condExp, div_le_div_iff_of_pos_right (hq i a)] at this
    simp only [D, mul_sub, sum_sub_distrib]; linarith
  have hcard : ∀ i a, (0 : ℝ) < #{b | Y.info i a b} := fun i a => by
    exact_mod_cast card_pos.2 ⟨a, by simpa using (Y.info i).refl a⟩
  have hsum : ∀ i, ∑ a with a ∈ M, Y.prior a * D i a = ∑ a with a ∈ M, (∑ b with Y.info i a b, Y.prior b * D i b) / #{b | Y.info i a b} :=
    fun i => sum_cells (hM i) _
  have hnn : ∀ i, 0 ≤ ∑ a with a ∈ M, Y.prior a * D i a := fun i => by
    rw [hsum]; exact sum_nonneg fun a ha => div_nonneg (hcell i a (mem_filter.1 ha).2) (hcard i a).le
  -- the conditional probability of `M` for a given value of `θ`, and the trade scaled with it
  let q : Ω → ℝ := fun a => ∑ b with θ b = θ a, Y.prior b
  let l : Ω → ℝ := fun a => (∑ b with θ b = θ a, if b ∈ M then Y.prior b else 0) / q a
  have hqpos : ∀ a, 0 < q a := fun a => sum_pos (fun b _ => Y.prior_pos b) ⟨a, by simp⟩
  have hl0 : ∀ a, 0 ≤ l a := fun a => div_nonneg (sum_nonneg fun b _ => by split_ifs; exacts [(Y.prior_pos b).le, le_rfl]) (hqpos a).le
  have hl1 : ∀ a, l a ≤ 1 := fun a => by
    rw [div_le_one (hqpos a)]
    exact sum_le_sum fun b _ => by split_ifs; exacts [le_rfl, (Y.prior_pos b).le]
  have hlθ : DependsOn θ l := fun a b h => by simp only [l, q, h]
  let s : N → Ω → G → ℝ := fun i a => l a • t i a
  have mid : ∀ i a, Y.e i a + s i a = (1 - l a) • Y.e i a + l a • (Y.e i a + t i a) := fun i a => by simp only [s]; module
  have hsf : Y.Feasible s := by
    refine ⟨fun a g => ?_, fun i a => ?_⟩
    · simp only [s, Pi.smul_apply, smul_eq_mul, ← mul_sum]; exact mul_nonpos_of_nonneg_of_nonpos (hl0 a) (ht.1 a g)
    · rw [mid]; exact (hconc i a).1 (Y.e_mem i a) (ht.2 i a) (by linarith [hl1 a]) (hl0 a) (by ring)
  have havg : ∀ i, ∑ a, Y.prior a * (l a * D i a) = ∑ a with a ∈ M, Y.prior a * D i a := by
    intro i
    have h1 : ∀ a, Y.prior a * (l a * D i a) = ∑ b, if θ b = θ a then (if b ∈ M then Y.prior b * D i b else 0) * (Y.prior a / q b) else 0 := by
      intro a
      rw [← sum_filter]
      simp only [l]
      rw [div_mul_eq_mul_div, mul_div_assoc', sum_mul, mul_sum, sum_div]
      refine sum_congr rfl fun b hb => ?_
      have hb := (mem_filter.1 hb).2
      have : q b = q a := by simp only [q, hb]
      rw [this, hDθ i b a hb]
      split_ifs <;> ring
    simp_rw [h1]
    rw [sum_comm, sum_filter]
    refine sum_congr rfl fun b _ => ?_
    rw [← sum_filter, ← mul_sum, ← sum_div]
    have : ∑ a with θ b = θ a, Y.prior a = q b := by simp only [q, eq_comm]
    rw [this, div_self (hqpos b).ne', mul_one]
  have hge : ∀ i, ∑ a with a ∈ M, Y.prior a * D i a ≤ Y.exAnte s i - Y.exAnte 0 i := by
    intro i
    rw [← havg, Economy.exAnte, Economy.exAnte, ← sum_sub_distrib]
    refine sum_le_sum fun a _ => ?_
    have h1 := (hconc i a).2 (Y.e_mem i a) (ht.2 i a) (by linarith [hl1 a] : (0 : ℝ) ≤ 1 - l a) (hl0 a) (by ring)
    rw [← mid, smul_eq_mul, smul_eq_mul] at h1
    have h2 := mul_le_mul_of_nonneg_left h1 (Y.prior_pos a).le
    simp only [D, Pi.zero_apply, add_zero]
    linarith
  have hzero : ∀ i, ∑ a with a ∈ M, Y.prior a * D i a = 0 := by
    intro i
    by_contra hne
    refine hE ⟨s, fun j a b h => ?_, hsf, fun j => ?_, i, ?_⟩
    · simp only [s]; rw [hlθ a b h, hθ j a b h]
    · linarith [hnn j, hge j]
    · linarith [lt_of_le_of_ne (hnn i) (Ne.symm hne), hge i]
  intro a ha i
  have h1 := hzero i
  rw [hsum, sum_eq_zero_iff_of_nonneg fun b hb => div_nonneg (hcell i b (mem_filter.1 hb).2) (hcard i b).le] at h1
  have h2 := h1 a (by simpa using ha)
  rw [div_eq_zero_iff, or_iff_left (hcard i a).ne'] at h2
  simp only [D, mul_sub, sum_sub_distrib, sub_eq_zero] at h2
  rw [condExp, condExp, h2]

end Thousand.NoTrade
