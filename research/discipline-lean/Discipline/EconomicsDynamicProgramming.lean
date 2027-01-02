import Mathlib

/-! # Discounted dynamic programming (61)

A Markov decision problem with finitely many states and actions. Policies may depend on the whole
history and may randomise. -/

namespace Discipline.DynamicProgramming

open Finset Filter Topology

variable {S A : Type*} [Fintype S] [Fintype A]

/-- A discounted Markov decision problem: feasible actions, transition probabilities `P s a s'`,
rewards, and a discount factor. -/
structure MDP (S A : Type*) [Fintype S] [Fintype A] where
  feasible : S → Finset A
  feasible_nonempty : ∀ s, (feasible s).Nonempty
  P : S → A → S → ℝ
  P_nonneg : ∀ s a s', 0 ≤ P s a s'
  P_sum : ∀ s a, ∑ s', P s a s' = 1
  reward : S → A → ℝ
  β : ℝ
  β_nonneg : 0 ≤ β
  β_lt_one : β < 1

/-- A policy gives the probability `π h s a` of action `a` in state `s` after the history `h` of earlier
states and actions (oldest first). -/
abbrev Policy (S A : Type*) := List (S × A) → S → A → ℝ

variable (M : MDP S A)

/-- Policies that choose feasible actions with probabilities that add up to one. -/
structure MDP.Admissible (π : Policy S A) : Prop where
  nonneg : ∀ h s a, 0 ≤ π h s a
  sum : ∀ h s, ∑ a, π h s a = 1
  feasible : ∀ h s a, a ∉ M.feasible s → π h s a = 0

/-- The policy that remains after the first step `(s, a)`. -/
def after (π : Policy S A) (s : S) (a : A) : Policy S A := fun h => π ((s, a) :: h)

/-- The value of action `a` in state `s` if the future is worth `v`. -/
def MDP.q (v : S → ℝ) (s : S) (a : A) : ℝ := M.reward s a + M.β * ∑ s', M.P s a s' * v s'

/-- The expected discounted reward `E ∑_{t < n} βᵗ rₜ` of the first `n` steps under the policy `π`,
computed by conditioning on the first step. -/
def MDP.reward_n : ℕ → Policy S A → S → ℝ
  | 0, _, _ => 0
  | n + 1, π, s => ∑ a, π [] s a *
      (M.reward s a + M.β * ∑ s', M.P s a s' * MDP.reward_n n (after π s a) s')

/-- The expected discounted reward over the infinite horizon. It is a genuine limit by
`tendsto_value`. -/
noncomputable def MDP.value (π : Policy S A) (s : S) : ℝ :=
  limUnder atTop fun n => M.reward_n n π s

/-- The Bellman operator `(T v)(s) = max_a (r(s, a) + β ∑ P(s' | s, a) v(s'))`. -/
noncomputable def MDP.bellman (v : S → ℝ) (s : S) : ℝ :=
  (M.feasible s).sup' (M.feasible_nonempty s) (M.q v s)

variable {M}

theorem MDP.sum_P_le (s : S) (a : A) {v w : S → ℝ} {c : ℝ} (h : ∀ s, v s ≤ w s + c) :
    ∑ s', M.P s a s' * v s' ≤ ∑ s', M.P s a s' * w s' + c := by
  calc _ ≤ ∑ s', M.P s a s' * (w s' + c) :=
        sum_le_sum fun s' _ => mul_le_mul_of_nonneg_left (h s') (M.P_nonneg _ _ _)
    _ = _ := by simp_rw [mul_add, sum_add_distrib, ← sum_mul, M.P_sum, one_mul]

theorem MDP.q_le (s : S) (a : A) {v w : S → ℝ} {c : ℝ} (h : ∀ s, v s ≤ w s + c) :
    M.q v s a ≤ M.q w s a + M.β * c := by
  have := mul_le_mul_of_nonneg_left (M.sum_P_le s a h) M.β_nonneg
  unfold MDP.q; linarith

theorem MDP.bellman_le {v w : S → ℝ} {c : ℝ} (h : ∀ s, v s ≤ w s + c) (s : S) :
    M.bellman v s ≤ M.bellman w s + M.β * c :=
  sup'_le _ _ fun a ha => (M.q_le s a h).trans (by
    have := le_sup' (M.q w s) ha
    unfold MDP.bellman; linarith)

theorem le_add_dist (v w : S → ℝ) (s : S) : v s ≤ w s + dist v w := by
  have := (le_abs_self _).trans ((Real.dist_eq (v s) (w s)).symm.le.trans (dist_le_pi_dist v w s))
  linarith

variable (M) in
/-- Entry 61, **the Bellman operator is a contraction** with the discount factor as constant, in the
supremum norm. -/
theorem bellman_contracting : ContractingWith ⟨M.β, M.β_nonneg⟩ M.bellman := by
  refine ⟨M.β_lt_one, LipschitzWith.of_dist_le_mul fun v w => ?_⟩
  refine (dist_pi_le_iff (mul_nonneg M.β_nonneg dist_nonneg)).2 fun s => ?_
  have h1 := M.bellman_le (le_add_dist v w) s
  have h2 := M.bellman_le (le_add_dist w v) s
  rw [dist_comm w v] at h2
  rw [Real.dist_eq, abs_le]
  change -(M.β * dist v w) ≤ _ ∧ _ ≤ M.β * dist v w
  constructor <;> linarith

/-- Averages with respect to an admissible policy. -/
theorem avg_le {π : Policy S A} (hπ : M.Admissible π) (s : S) {g : A → ℝ} {c : ℝ}
    (h : ∀ a ∈ M.feasible s, g a ≤ c) : ∑ a, π [] s a * g a ≤ c := by
  calc _ ≤ ∑ a, π [] s a * c := sum_le_sum fun a _ => by
        by_cases ha : a ∈ M.feasible s
        · exact mul_le_mul_of_nonneg_left (h a ha) (hπ.nonneg _ _ _)
        · simp [hπ.feasible _ _ _ ha]
    _ = c := by rw [← sum_mul, hπ.sum, one_mul]

theorem Admissible.after {π : Policy S A} (hπ : M.Admissible π) (s : S) (a : A) :
    M.Admissible (after π s a) :=
  ⟨fun _ => hπ.nonneg _, fun _ => hπ.sum _, fun _ => hπ.feasible _⟩

variable (M) in
theorem exists_bound : ∃ C, ∀ s a, |M.reward s a| ≤ C := by
  obtain ⟨C, hC⟩ := (Set.finite_range fun x : S × A => |M.reward x.1 x.2|).bddAbove
  exact ⟨C, fun s a => hC ⟨(s, a), rfl⟩⟩

/-- Adding step `n` changes the reward by at most `C βⁿ`. -/
theorem reward_step {C : ℝ} (hC : ∀ s a, |M.reward s a| ≤ C) (n : ℕ) :
    ∀ π, M.Admissible π → ∀ s, |M.reward_n (n + 1) π s - M.reward_n n π s| ≤ C * M.β ^ n := by
  induction n with
  | zero =>
    intro π hπ s
    have h1 : M.reward_n (0 + 1) π s - M.reward_n 0 π s = ∑ a, π [] s a * M.reward s a := by
      simp [MDP.reward_n]
    rw [h1, pow_zero, mul_one, abs_le]
    constructor
    · have := avg_le hπ s (g := fun a => -M.reward s a) (c := C)
        fun a _ => neg_le.1 (abs_le.1 (hC s a)).1
      simp only [mul_neg, sum_neg_distrib] at this; linarith
    · exact avg_le hπ s fun a _ => (abs_le.1 (hC s a)).2
  | succ n ih =>
    intro π hπ s
    have h1 : M.reward_n (n + 1 + 1) π s - M.reward_n (n + 1) π s = ∑ a, π [] s a *
        (M.β * ∑ s', M.P s a s' *
          (M.reward_n (n + 1) (after π s a) s' - M.reward_n n (after π s a) s')) := by
      rw [MDP.reward_n, MDP.reward_n, ← sum_sub_distrib]
      refine sum_congr rfl fun a _ => ?_
      simp_rw [mul_sub, sum_sub_distrib]; ring
    have h2 : ∀ a, |M.β * ∑ s', M.P s a s' *
        (M.reward_n (n + 1) (after π s a) s' - M.reward_n n (after π s a) s')| ≤
        C * M.β ^ (n + 1) := fun a => by
      have h3 : |∑ s', M.P s a s' *
          (M.reward_n (n + 1) (after π s a) s' - M.reward_n n (after π s a) s')| ≤ C * M.β ^ n := by
        refine (abs_sum_le_sum_abs _ _).trans ?_
        calc _ ≤ ∑ s', M.P s a s' * (C * M.β ^ n) := sum_le_sum fun s' _ => by
              rw [abs_mul, abs_of_nonneg (M.P_nonneg _ _ _)]
              exact mul_le_mul_of_nonneg_left (ih _ (Admissible.after hπ s a) s') (M.P_nonneg _ _ _)
          _ = _ := by rw [← sum_mul, M.P_sum, one_mul]
      rw [abs_mul, abs_of_nonneg M.β_nonneg, pow_succ]
      nlinarith [mul_le_mul_of_nonneg_left h3 M.β_nonneg]
    rw [h1, abs_le]
    constructor
    · have := avg_le hπ s (c := C * M.β ^ (n + 1)) fun a _ => neg_le.1 (abs_le.1 (h2 a)).1
      simp only [mul_neg, sum_neg_distrib] at this; linarith
    · exact avg_le hπ s fun a _ => (abs_le.1 (h2 a)).2

/-- The expected discounted rewards of the first `n` steps converge to `value`. -/
theorem tendsto_value {π : Policy S A} (hπ : M.Admissible π) (s : S) :
    Tendsto (fun n => M.reward_n n π s) atTop (𝓝 (M.value π s)) := by
  obtain ⟨C, hC⟩ := exists_bound M
  refine CauchySeq.tendsto_limUnder (cauchySeq_of_le_geometric M.β C M.β_lt_one fun n => ?_)
  rw [dist_comm, Real.dist_eq]
  exact reward_step hC n π hπ s

/-- The policy that always uses the decision rule `d`. -/
def stationary [DecidableEq A] (d : S → A) : Policy S A := fun _ s a => if a = d s then 1 else 0

variable (M) in
/-- `d` is greedy for `v`: it picks a feasible action that attains the maximum in the Bellman operator. -/
def MDP.Greedy (v : S → ℝ) (d : S → A) : Prop :=
  ∀ s, d s ∈ M.feasible s ∧ ∀ a ∈ M.feasible s, M.q v s a ≤ M.q v s (d s)

theorem exists_greedy (v : S → ℝ) : ∃ d, M.Greedy v d := by
  choose d hd using fun s => exists_max_image (M.feasible s) (M.q v s) (M.feasible_nonempty s)
  exact ⟨d, hd⟩

theorem stationary_admissible [DecidableEq A] {v : S → ℝ} {d : S → A} (hd : M.Greedy v d) :
    M.Admissible (stationary d) := by
  refine ⟨fun _ s a => ?_, fun _ s => ?_, fun _ s a ha => ?_⟩
  · unfold stationary; split_ifs <;> norm_num
  · simp [stationary]
  · unfold stationary
    rw [if_neg]; rintro rfl; exact ha (hd s).1

/-- No policy beats a fixed point of the Bellman operator. -/
theorem value_le {v : S → ℝ} (hv : M.bellman v = v) {π : Policy S A} (hπ : M.Admissible π) (s : S) :
    M.value π s ≤ v s := by
  set c := ∑ s, |v s| with hc
  have hvc : ∀ s, 0 ≤ v s + c := fun s => by
    have : |v s| ≤ ∑ s, |v s| :=
      single_le_sum (f := fun s => |v s|) (fun _ _ => abs_nonneg _) (mem_univ s)
    have := neg_abs_le (v s)
    linarith
  have key : ∀ n, ∀ π, M.Admissible π → ∀ s, M.reward_n n π s ≤ v s + M.β ^ n * c := by
    intro n
    induction n with
    | zero => intro π _ s; simpa [MDP.reward_n] using hvc s
    | succ n ih =>
      intro π hπ s
      refine avg_le hπ s fun a ha => ?_
      have h1 := M.q_le s a (ih (after π s a) (Admissible.after hπ s a))
      have h2 : M.q v s a ≤ v s := by
        conv_rhs => rw [← hv]
        exact le_sup' (M.q v s) ha
      unfold MDP.q at h1 h2
      rw [pow_succ]; linarith
  have hlim : Tendsto (fun n => v s + M.β ^ n * c) atTop (𝓝 (v s)) := by
    simpa using ((tendsto_pow_atTop_nhds_zero_of_lt_one M.β_nonneg M.β_lt_one).mul_const c).const_add
      (v s)
  exact le_of_tendsto_of_tendsto' (tendsto_value hπ s) hlim fun n => key n π hπ s

/-- The value of a greedy policy is the fixed point. -/
theorem value_greedy [DecidableEq A] {v : S → ℝ} (hv : M.bellman v = v) {d : S → A}
    (hd : M.Greedy v d) (s : S) : M.value (stationary d) s = v s := by
  refine le_antisymm (value_le hv (stationary_admissible hd) s) ?_
  set c := ∑ s, |v s| with hc
  have hvc : ∀ s, v s ≤ 0 + c := fun s => by
    have : |v s| ≤ ∑ s, |v s| :=
      single_le_sum (f := fun s => |v s|) (fun _ _ => abs_nonneg _) (mem_univ s)
    have := le_abs_self (v s)
    linarith
  have key : ∀ n, ∀ s, v s ≤ M.reward_n n (stationary d) s + M.β ^ n * c := by
    intro n
    induction n with
    | zero => intro s; simpa [MDP.reward_n] using hvc s
    | succ n ih =>
      intro s
      have h1 : v s = M.q v s (d s) := by
        conv_lhs => rw [← hv]
        exact le_antisymm (sup'_le _ _ (hd s).2) (le_sup' (M.q v s) (hd s).1)
      have h2 : M.reward_n (n + 1) (stationary d) s = M.q (M.reward_n n (stationary d)) s (d s) := by
        have : ∀ s a, after (stationary d) s a = (stationary d : Policy S A) := fun _ _ => rfl
        simp [MDP.reward_n, this, stationary, MDP.q]
      rw [h1, h2, pow_succ]
      have := M.q_le s (d s) ih
      linarith
  have hlim : Tendsto (fun n => M.reward_n n (stationary d) s + M.β ^ n * c) atTop
      (𝓝 (M.value (stationary d) s)) := by
    simpa using (tendsto_value (stationary_admissible hd) s).add
      ((tendsto_pow_atTop_nhds_zero_of_lt_one M.β_nonneg M.β_lt_one).mul_const c)
  exact ge_of_tendsto' hlim fun n => key n s

/-- Entry 61, **principle of dynamic programming**: the Bellman operator has exactly one fixed point
`v`. It is the value function: in every state `s`, `v s` is the largest expected discounted reward of
any admissible policy, including policies that randomise and depend on the history. Value iteration
converges to `v`, greedy decision rules for `v` exist, and the stationary policy of any of them is
optimal in every state. -/
theorem dynamic_programming [DecidableEq A] : ∃ v : S → ℝ, M.bellman v = v ∧
    (∀ w, M.bellman w = w → w = v) ∧
    (∀ s, IsGreatest {x | ∃ π, M.Admissible π ∧ x = M.value π s} (v s)) ∧
    (∀ w, Tendsto (fun n => M.bellman^[n] w) atTop (𝓝 v)) ∧
    (∃ d, M.Greedy v d) ∧
    ∀ d, M.Greedy v d → M.Admissible (stationary d) ∧ ∀ s, M.value (stationary d) s = v s := by
  have hT := bellman_contracting M
  set v := ContractingWith.fixedPoint M.bellman hT with hvdef
  have hv : M.bellman v = v := hT.fixedPoint_isFixedPt
  refine ⟨v, hv, fun w hw => hT.fixedPoint_unique hw, fun s => ⟨?_, ?_⟩,
    fun w => hT.tendsto_iterate_fixedPoint w, exists_greedy v,
    fun d hd => ⟨stationary_admissible hd, value_greedy hv hd⟩⟩
  · obtain ⟨d, hd⟩ := exists_greedy (M := M) v
    exact ⟨_, stationary_admissible hd, (value_greedy hv hd s).symm⟩
  · rintro _ ⟨π, hπ, rfl⟩
    exact value_le hv hπ s

end Discipline.DynamicProgramming
