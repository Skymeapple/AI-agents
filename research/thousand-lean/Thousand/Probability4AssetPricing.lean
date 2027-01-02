import Discipline.EconomicsAssetPricing

/-!
# The fundamental theorems of asset pricing in several periods

A market with finitely many states, `T` periods, a numeraire and finitely many assets. The information at time `t` is an equivalence relation on the
states: two states are equivalent if they cannot be distinguished at time `t`.

* First theorem: there is no arbitrage if and only if there is an equivalent martingale measure.
* Second theorem: an arbitrage-free market is complete if and only if the equivalent martingale measure is unique.
-/

set_option autoImplicit false

open Finset

namespace Thousand.AssetPricing

variable {Ω ι : Type*} [Fintype Ω] [Fintype ι]

/-- A market with finitely many states and finitely many periods `0, 1, …, T`. -/
structure Market (Ω ι : Type*) [Fintype Ω] where
  /-- The probabilities of the states; states of probability zero are left out. -/
  P : Ω → ℝ
  P_pos : ∀ ω, 0 < P ω
  P_sum : ∑ ω, P ω = 1
  /-- The number of periods. -/
  T : ℕ
  /-- The states `ω` and `ω'` cannot be distinguished at time `t`. -/
  info : ℕ → Setoid Ω
  /-- The information increases. -/
  info_mono : ∀ s t, s ≤ t → ∀ ω ω', info t ω ω' → info s ω ω'
  /-- The price of the numeraire (for example a bank account). -/
  B : ℕ → Ω → ℝ
  B_pos : ∀ t ω, 0 < B t ω
  B_adapted : ∀ t ω ω', info t ω ω' → B t ω = B t ω'
  /-- The prices of the other assets. -/
  S : ℕ → ι → Ω → ℝ
  S_adapted : ∀ t i ω ω', info t ω ω' → S t i ω = S t i ω'

namespace Market

variable (M : Market Ω ι)

/-- The quantity `f` is known at time `t`. -/
def Known (t : ℕ) (f : Ω → ℝ) : Prop := ∀ ω ω', M.info t ω ω' → f ω = f ω'

/-- The discounted prices. -/
noncomputable def X (t : ℕ) (i : ι) (ω : Ω) : ℝ := M.S t i ω / M.B t ω

/-- A trading strategy: `η t ω` units of the numeraire and `θ t i ω` units of the asset `i` are held from time `t` to time `t + 1`. -/
structure Strategy where
  η : ℕ → Ω → ℝ
  θ : ℕ → ι → Ω → ℝ
  η_known : ∀ t, M.Known t (η t)
  θ_known : ∀ t i, M.Known t (θ t i)

variable {M}

/-- The cost at time `t` of the portfolio that is held from `t` to `t + 1`. -/
def Strategy.cost (s : M.Strategy) (t : ℕ) (ω : Ω) : ℝ := s.η t ω * M.B t ω + ∑ i, s.θ t i ω * M.S t i ω

/-- The wealth at time `t`, before the trades at that time: the initial cost for `t = 0`, and the value of the portfolio of the last period for `t > 0`. -/
def Strategy.wealth (s : M.Strategy) : ℕ → Ω → ℝ
  | 0 => s.cost 0
  | t + 1 => fun ω => s.η t ω * M.B (t + 1) ω + ∑ i, s.θ t i ω * M.S (t + 1) i ω

/-- The strategy is self-financing: at the times `1, …, T - 1` the wealth is reinvested, without deposits and withdrawals. -/
def Strategy.SelfFinancing (s : M.Strategy) : Prop := ∀ t, t + 1 < M.T → s.cost (t + 1) = s.wealth (t + 1)

/-- An arbitrage: a self-financing strategy with initial cost at most `0` which never loses and wins in some state. -/
def Strategy.IsArbitrage (s : M.Strategy) : Prop :=
  s.SelfFinancing ∧ (∀ ω, s.wealth 0 ω ≤ 0) ∧ (∀ ω, 0 ≤ s.wealth M.T ω) ∧ ∃ ω, 0 < s.wealth M.T ω

variable (M)

/-- `Q` is an equivalent martingale measure: a probability which is positive on every state, for which the discounted prices are martingales:
`E_Q [g (X (t + 1) - X t)] = 0` for every `g` that is known at time `t`. -/
structure IsEMM (Q : Ω → ℝ) : Prop where
  pos : ∀ ω, 0 < Q ω
  sum : ∑ ω, Q ω = 1
  martingale : ∀ t < M.T, ∀ i, ∀ g, M.Known t g → ∑ ω, Q ω * (g ω * (M.X (t + 1) i ω - M.X t i ω)) = 0

/-- The market is complete: every payoff at time `T` is the final wealth of a self-financing strategy. -/
def Complete : Prop := ∀ H : Ω → ℝ, ∃ s : M.Strategy, s.SelfFinancing ∧ s.wealth M.T = H

/-- The discounted gain up to time `n` from trading with `θ`. -/
noncomputable def gain (θ : ℕ → ι → Ω → ℝ) (n : ℕ) (ω : Ω) : ℝ := ∑ t ∈ range n, ∑ i, θ t i ω * (M.X (t + 1) i ω - M.X t i ω)

variable {M}

theorem Strategy.wealth_eq (s : M.Strategy) (hs : s.SelfFinancing) : ∀ n ≤ M.T, ∀ ω,
    s.wealth n ω / M.B n ω = s.wealth 0 ω / M.B 0 ω + M.gain s.θ n ω := by
  have hc (t : ℕ) (ω : Ω) : s.cost t ω / M.B t ω = s.η t ω + ∑ i, s.θ t i ω * M.X t i ω := by
    rw [Strategy.cost, add_div, mul_div_cancel_right₀ _ (M.B_pos t ω).ne', sum_div]
    simp only [X, mul_div_assoc]
  have hw (t : ℕ) (ω : Ω) : s.wealth (t + 1) ω / M.B (t + 1) ω = s.η t ω + ∑ i, s.θ t i ω * M.X (t + 1) i ω := by
    rw [Strategy.wealth, add_div, mul_div_cancel_right₀ _ (M.B_pos _ ω).ne', sum_div]
    simp only [X, mul_div_assoc]
  intro n
  induction n with
  | zero => intro _ ω; simp [gain]
  | succ n ih =>
    intro hn ω
    have h1 : s.cost n ω = s.wealth n ω := by
      cases n with
      | zero => rfl
      | succ n => exact congrFun (hs n (by omega)) ω
    have h2 := ih (by omega) ω
    rw [← h1, hc] at h2
    rw [hw, gain, sum_range_succ, ← gain, ← add_assoc, ← h2]
    simp only [mul_sub, sum_sub_distrib]; ring

/-- Every trading in the assets can be completed to a self-financing strategy with a given initial discounted wealth. -/
theorem exists_strategy {θ : ℕ → ι → Ω → ℝ} (hθ : ∀ t i, M.Known t (θ t i)) (c : ℝ) :
    ∃ s : M.Strategy, s.SelfFinancing ∧ s.θ = θ ∧ ∀ ω, s.wealth 0 ω / M.B 0 ω = c := by
  have hX (s t : ℕ) (h : s ≤ t) (i : ι) : M.Known t (M.X s i) := fun ω ω' hω => by
    have := M.info_mono s t h ω ω' hω
    rw [X, X, M.S_adapted s i ω ω' this, M.B_adapted s ω ω' this]
  have hg (t : ℕ) : M.Known t (M.gain θ t) := fun ω ω' hω => by
    refine sum_congr rfl fun r hr => sum_congr rfl fun i _ => ?_
    have hr' := mem_range.1 hr
    rw [hθ r i ω ω' (M.info_mono r t hr'.le _ _ hω), hX (r + 1) t hr' i ω ω' hω, hX r t hr'.le i ω ω' hω]
  let s : M.Strategy :=
    { η := fun t ω => c + M.gain θ t ω - ∑ i, θ t i ω * M.X t i ω
      θ := θ
      η_known := fun t ω ω' hω => by
        dsimp only
        rw [hg t ω ω' hω]; congr 1
        exact sum_congr rfl fun i _ => by rw [hθ t i ω ω' hω, hX t t le_rfl i ω ω' hω]
      θ_known := hθ }
  have hSX (t : ℕ) (i : ι) (ω : Ω) : M.S t i ω = M.X t i ω * M.B t ω := (div_mul_cancel₀ _ (M.B_pos t ω).ne').symm
  have hcost (t : ℕ) (ω : Ω) : s.cost t ω = (c + M.gain θ t ω) * M.B t ω := by
    simp only [Strategy.cost, s, hSX, ← mul_assoc, ← sum_mul]; ring
  refine ⟨s, fun t _ => funext fun ω => ?_, rfl, fun ω => ?_⟩
  · rw [hcost]
    simp only [Strategy.wealth, s, hSX, ← mul_assoc, ← sum_mul]
    rw [gain, sum_range_succ, ← gain]
    simp only [mul_sub, sum_sub_distrib]; ring
  · change s.cost 0 ω / _ = c
    rw [hcost, mul_div_cancel_right₀ _ (M.B_pos 0 ω).ne']; simp [gain]

variable (M)

/-- The space of the discounted gains. -/
noncomputable def gains : Submodule ℝ (Ω → ℝ) where
  carrier := {G | ∃ θ : ℕ → ι → Ω → ℝ, (∀ t i, M.Known t (θ t i)) ∧ G = M.gain θ M.T}
  zero_mem' := ⟨0, fun _ _ _ _ _ => rfl, by ext; simp [gain]⟩
  add_mem' := by
    rintro _ _ ⟨θ, h, rfl⟩ ⟨θ', h', rfl⟩
    refine ⟨θ + θ', fun t i ω ω' hω => ?_, ?_⟩
    · simp only [Pi.add_apply]; rw [h t i ω ω' hω, h' t i ω ω' hω]
    · ext ω; simp [gain, add_mul, sum_add_distrib]
  smul_mem' := by
    rintro a _ ⟨θ, h, rfl⟩
    refine ⟨a • θ, fun t i ω ω' hω => ?_, ?_⟩
    · simp only [Pi.smul_apply]; rw [h t i ω ω' hω]
    · ext ω; simp [gain, mul_sum, mul_assoc]

variable {M}

theorem IsEMM.gain_eq_zero {Q : Ω → ℝ} (hQ : M.IsEMM Q) {G : Ω → ℝ} (hG : G ∈ M.gains) : ∑ ω, Q ω * G ω = 0 := by
  obtain ⟨θ, h, rfl⟩ := hG
  simp only [gain, mul_sum]
  rw [sum_comm]
  refine sum_eq_zero fun t ht => ?_
  rw [sum_comm]
  exact sum_eq_zero fun i _ => hQ.martingale t (mem_range.1 ht) i _ (h t i)

/-- A positive probability which is orthogonal to the gains is an equivalent martingale measure. -/
theorem isEMM_of_orthogonal {Q : Ω → ℝ} (h1 : ∀ ω, 0 < Q ω) (h2 : ∑ ω, Q ω = 1) (h3 : ∀ G ∈ M.gains, ∑ ω, Q ω * G ω = 0) : M.IsEMM Q := by
  classical
  refine ⟨h1, h2, fun t ht i g hg => ?_⟩
  refine h3 (fun ω => g ω * (M.X (t + 1) i ω - M.X t i ω)) ⟨fun t' i' => if t' = t ∧ i' = i then g else 0, fun t' i' ω ω' hω => ?_, ?_⟩
  · by_cases h : t' = t ∧ i' = i
    · simp only [if_pos h]; exact hg ω ω' (h.1 ▸ hω)
    · simp [if_neg h]
  · ext ω
    rw [gain, sum_eq_single t, sum_eq_single i]
    · simp
    · intro j _ hj; simp [hj]
    · intro h; exact absurd (mem_univ _) h
    · intro r _ hr; exact sum_eq_zero fun j _ => by simp [hr]
    · intro h; exact absurd (mem_range.2 ht) h

/-- The existence of a positive functional which vanishes on the gains, from the one-period theorem. -/
theorem exists_emm (h : ∀ G ∈ M.gains, (∀ ω, 0 ≤ G ω) → G = 0) : ∃ Q, M.IsEMM Q := by
  let b := Module.finBasis ℝ M.gains
  let N : Discipline.AssetPricing.Market Ω (Fin (Module.finrank ℝ M.gains)) :=
    { P := M.P, P_nonneg := fun ω => (M.P_pos ω).le, P_sum := M.P_sum, r := 0, r_gt := by norm_num, price := 0, payoff := fun i => b i }
  have h1 : ¬∃ a θ, N.IsArbitrage a θ := by
    rintro ⟨a, θ, h1, h2, ω, -, h3⟩
    have ha : a ≤ 0 := by simpa [N] using h1
    have hG : (fun ω => ∑ i, θ i * (b i : Ω → ℝ) ω) ∈ M.gains := by
      have : (fun ω => ∑ i, θ i * (b i : Ω → ℝ) ω) = ((∑ i, θ i • b i : M.gains) : Ω → ℝ) := by ext ω; simp [Finset.sum_apply]
      rw [this]; exact Subtype.coe_prop _
    have h4 := h _ hG fun ω => by
      have := h2 ω (M.P_pos ω)
      simp only [Discipline.AssetPricing.Market.value, N, add_zero, mul_one] at this
      linarith
    have h5 := congrFun h4 ω
    simp only [Discipline.AssetPricing.Market.value, N, add_zero, mul_one] at h3
    simp only [Pi.zero_apply] at h5
    linarith
  obtain ⟨Q, hQ⟩ := (Discipline.AssetPricing.ftap N).1 h1
  refine ⟨Q, isEMM_of_orthogonal (fun ω => lt_of_le_of_ne (hQ.nonneg ω) fun h0 => (M.P_pos ω).ne' ((hQ.equivalent ω).1 h0.symm)) hQ.sum fun G hG => ?_⟩
  have h2 (i) : ∑ ω, Q ω * (b i : Ω → ℝ) ω = 0 := by simpa [N] using hQ.martingale i
  have h3 : G = ((∑ i, b.repr ⟨G, hG⟩ i • b i : M.gains) : Ω → ℝ) := by rw [b.sum_repr]
  rw [h3]
  simp only [Submodule.coe_sum, Submodule.coe_smul, Finset.sum_apply, Pi.smul_apply, smul_eq_mul, mul_sum]
  rw [sum_comm]
  refine sum_eq_zero fun i _ => ?_
  have : ∀ ω, Q ω * (b.repr ⟨G, hG⟩ i * (b i : Ω → ℝ) ω) = b.repr ⟨G, hG⟩ i * (Q ω * (b i : Ω → ℝ) ω) := fun ω => by ring
  simp only [this, ← mul_sum, h2, mul_zero]

/-- Q5508973, **fundamental theorem of arbitrage-free pricing**, for a market with finitely many states, finitely many periods and finitely many
assets. First part: there is no arbitrage if and only if there is an equivalent martingale measure, that is, a probability with the same null sets for
which the discounted prices are martingales. Second part: if there is no arbitrage, nothing is known at time `0` and the state is known at time `T`,
then the market is complete (every payoff is attained by a self-financing strategy) if and only if there is exactly one equivalent martingale measure. -/
theorem fundamental_theorem (M : Market Ω ι) :
    ((¬∃ s : M.Strategy, s.IsArbitrage) ↔ ∃ Q, M.IsEMM Q) ∧
    ((¬∃ s : M.Strategy, s.IsArbitrage) → (∀ ω ω', M.info 0 ω ω') → (∀ ω ω', M.info M.T ω ω' → ω = ω') →
      (M.Complete ↔ ∃! Q, M.IsEMM Q)) := by
  have hmem (s : M.Strategy) : M.gain s.θ M.T ∈ M.gains := ⟨s.θ, s.θ_known, rfl⟩
  have hfirst : (¬∃ s : M.Strategy, s.IsArbitrage) ↔ ∃ Q, M.IsEMM Q := by
    constructor
    · intro hna
      refine exists_emm fun G hG h0 => ?_
      obtain ⟨θ, hθ, rfl⟩ := hG
      by_contra hne
      obtain ⟨ω, hω⟩ : ∃ ω, M.gain θ M.T ω ≠ 0 := by by_contra h; push Not at h; exact hne (funext h)
      obtain ⟨s, h1, h2, h3⟩ := exists_strategy hθ 0
      have h4 (ω : Ω) : s.wealth M.T ω = M.gain θ M.T ω * M.B M.T ω := by
        have := s.wealth_eq h1 M.T le_rfl ω
        rw [h3, h2, zero_add, div_eq_iff (M.B_pos _ ω).ne'] at this; exact this
      refine hna ⟨s, h1, fun ω => ?_, fun ω => ?_, ω, ?_⟩
      · have := h3 ω
        rw [div_eq_iff (M.B_pos _ ω).ne', zero_mul] at this; exact this.le
      · rw [h4]; exact mul_nonneg (h0 ω) (M.B_pos _ ω).le
      · rw [h4]; exact mul_pos (lt_of_le_of_ne (h0 ω) hω.symm) (M.B_pos _ ω)
    · rintro ⟨Q, hQ⟩ ⟨s, h1, h2, h3, ω, h4⟩
      have h5 : ∑ ω, Q ω * (s.wealth M.T ω / M.B M.T ω) = ∑ ω, Q ω * (s.wealth 0 ω / M.B 0 ω) := by
        simp only [s.wealth_eq h1 M.T le_rfl, mul_add, sum_add_distrib]
        rw [hQ.gain_eq_zero (hmem s), add_zero]
      have h6 : 0 < ∑ ω, Q ω * (s.wealth M.T ω / M.B M.T ω) :=
        sum_pos' (fun ω _ => mul_nonneg (hQ.pos ω).le (div_nonneg (h3 ω) (M.B_pos _ ω).le)) ⟨ω, mem_univ _, mul_pos (hQ.pos ω) (div_pos h4 (M.B_pos _ ω))⟩
      have h7 : ∑ ω, Q ω * (s.wealth 0 ω / M.B 0 ω) ≤ 0 :=
        sum_nonpos fun ω _ => mul_nonpos_of_nonneg_of_nonpos (hQ.pos ω).le (div_nonpos_of_nonpos_of_nonneg (h2 ω) (M.B_pos _ ω).le)
      linarith
  refine ⟨hfirst, fun hna h0 hT => ?_⟩
  obtain ⟨Q, hQ⟩ := hfirst.1 hna
  constructor
  · intro hc
    refine ⟨Q, hQ, fun Q' hQ' => ?_⟩
    classical
    funext ω₀
    obtain ⟨s, h1, h2⟩ := hc fun ω => if ω = ω₀ then M.B M.T ω else 0
    have hconst : ∃ c, ∀ ω, s.wealth 0 ω / M.B 0 ω = c := by
      refine ⟨s.wealth 0 ω₀ / M.B 0 ω₀, fun ω => ?_⟩
      have hω := h0 ω ω₀
      simp only [Strategy.wealth, Strategy.cost, s.η_known 0 ω ω₀ hω, M.B_adapted 0 ω ω₀ hω, M.S_adapted 0 _ ω ω₀ hω, s.θ_known 0 _ ω ω₀ hω]
    obtain ⟨c, hcc⟩ := hconst
    have h3 (R : Ω → ℝ) (hR : M.IsEMM R) : R ω₀ = c := by
      have h4 : ∑ ω, R ω * (s.wealth M.T ω / M.B M.T ω) = c := by
        simp only [s.wealth_eq h1 M.T le_rfl, mul_add, sum_add_distrib, hcc]
        rw [hR.gain_eq_zero (hmem s), add_zero, ← sum_mul, hR.sum, one_mul]
      rw [h2, sum_eq_single ω₀] at h4
      · simpa [(M.B_pos M.T ω₀).ne'] using h4
      · intro ω _ hω; simp [hω]
      · intro h; exact absurd (mem_univ _) h
    rw [h3 Q' hQ', h3 Q hQ]
  · rintro ⟨Q', hQ', huniq⟩ H
    -- the discounted payoffs which are attained
    let A : Submodule ℝ (Ω → ℝ) := Submodule.span ℝ {fun _ => 1} ⊔ M.gains
    have hA : A = ⊤ := by
      by_contra hne
      obtain ⟨f, hf, hfA⟩ := Submodule.exists_le_ker_of_lt_top A (lt_top_iff_ne_top.2 hne)
      classical
      let z : Ω → ℝ := fun ω => f (Pi.single ω 1)
      have hz (G : Ω → ℝ) : f G = ∑ ω, z ω * G ω := by
        conv_lhs => rw [← Finset.univ_sum_single G]
        rw [map_sum]
        refine sum_congr rfl fun ω _ => ?_
        have : (Pi.single ω (G ω) : Ω → ℝ) = G ω • Pi.single ω 1 := by rw [← Pi.single_smul, smul_eq_mul, mul_one]
        rw [this, map_smul, smul_eq_mul, mul_comm]
      have hz1 : ∑ ω, z ω = 0 := by
        have h1 := hfA (Submodule.mem_sup_left (Submodule.mem_span_singleton_self (fun _ => (1 : ℝ))))
        rw [LinearMap.mem_ker, hz] at h1; simpa using h1
      have hzG (G) (hG : G ∈ M.gains) : ∑ ω, z ω * G ω = 0 := by
        have h1 := hfA (Submodule.mem_sup_right hG)
        rwa [LinearMap.mem_ker, hz] at h1
      -- a small perturbation of `Q`
      haveI : Nonempty Ω := by
        by_contra h
        rw [not_nonempty_iff] at h
        have := M.P_sum; simp at this
      obtain ⟨ω₁, hω₁⟩ := Finite.exists_min Q
      let K := ∑ ω, |z ω| + 1
      have hK : 0 < K := by have := sum_nonneg fun ω (_ : ω ∈ univ) => abs_nonneg (z ω); positivity
      let ε := Q ω₁ / K
      have hε : 0 < ε := div_pos (hQ.pos _) hK
      have hQ2 : M.IsEMM fun ω => Q ω + ε * z ω := by
        refine isEMM_of_orthogonal (fun ω => ?_) ?_ fun G hG => ?_
        · have h1 : |z ω| < K := (single_le_sum (f := fun ω => |z ω|) (fun ω _ => abs_nonneg _) (mem_univ ω)).trans_lt (lt_add_one _)
          have h2 : ε * |z ω| < Q ω₁ := by
            calc ε * |z ω| < ε * K := mul_lt_mul_of_pos_left h1 hε
              _ = Q ω₁ := div_mul_cancel₀ _ hK.ne'
          have h3 := hω₁ ω
          have h4 := mul_le_mul_of_nonneg_left (neg_abs_le (z ω)) hε.le
          linarith
        · rw [sum_add_distrib, ← mul_sum, hz1, hQ.sum]; ring
        · simp only [add_mul, sum_add_distrib, mul_assoc, ← mul_sum]
          rw [hQ.gain_eq_zero hG, hzG G hG]; ring
      have h1 := (huniq _ hQ2).trans (huniq _ hQ).symm
      refine hf (LinearMap.ext fun G => ?_)
      rw [hz, LinearMap.zero_apply]
      refine sum_eq_zero fun ω _ => ?_
      have h2 := congrFun h1 ω
      have h3 : ε * z ω = 0 := by linarith
      rw [(mul_eq_zero.1 h3).resolve_left hε.ne', zero_mul]
    have h1 : (fun ω => H ω / M.B M.T ω) ∈ A := hA ▸ Submodule.mem_top
    obtain ⟨u, hu, G, ⟨θ, hθ, rfl⟩, huG⟩ := Submodule.mem_sup.1 h1
    obtain ⟨c, rfl⟩ := Submodule.mem_span_singleton.1 hu
    obtain ⟨s, h2, h3, h4⟩ := exists_strategy hθ c
    refine ⟨s, h2, funext fun ω => ?_⟩
    have h5 := s.wealth_eq h2 M.T le_rfl ω
    have h6 := congrFun huG ω
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul, mul_one] at h6
    rw [h4, h3, h6] at h5
    exact (div_left_inj' (M.B_pos _ ω).ne').1 h5

end Market

end Thousand.AssetPricing
