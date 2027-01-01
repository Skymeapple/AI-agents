import Mathlib

/-! # The fundamental theorem of asset pricing in a finite one-period market (68) -/

namespace Discipline.AssetPricing

open Finset

variable {Ω ι : Type*} [Fintype Ω] [Fintype ι]

/-- A one-period market on a finite probability space `(Ω, P)`: a riskless asset that costs `1` and pays
`1 + r`, and assets `i` with price `price i` today and payoff `payoff i ω` tomorrow. -/
structure Market (Ω ι : Type*) [Fintype Ω] where
  P : Ω → ℝ
  P_nonneg : ∀ ω, 0 ≤ P ω
  P_sum : ∑ ω, P ω = 1
  r : ℝ
  r_gt : -1 < r
  price : ι → ℝ
  payoff : ι → Ω → ℝ

variable (M : Market Ω ι)

/-- Tomorrow's value of the portfolio with `a` units of the riskless asset and `θ i` of asset `i`. -/
def Market.value (a : ℝ) (θ : ι → ℝ) (ω : Ω) : ℝ := a * (1 + M.r) + ∑ i, θ i * M.payoff i ω

/-- An arbitrage: a portfolio that costs nothing (or less), almost surely does not lose, and gains with
positive probability. -/
def Market.IsArbitrage (a : ℝ) (θ : ι → ℝ) : Prop :=
  a + ∑ i, θ i * M.price i ≤ 0 ∧ (∀ ω, 0 < M.P ω → 0 ≤ M.value a θ ω) ∧
    ∃ ω, 0 < M.P ω ∧ 0 < M.value a θ ω

/-- `Q` is an equivalent martingale measure: a probability with the same null sets as `P` under which
every price is the expected discounted payoff. -/
structure Market.IsEMM (Q : Ω → ℝ) : Prop where
  nonneg : ∀ ω, 0 ≤ Q ω
  sum : ∑ ω, Q ω = 1
  equivalent : ∀ ω, Q ω = 0 ↔ M.P ω = 0
  martingale : ∀ i, ∑ ω, Q ω * (M.payoff i ω / (1 + M.r)) = M.price i

/-- Entry 68, **fundamental theorem of asset pricing** (finite, one period): there is no arbitrage if and
only if there is an equivalent martingale measure. -/
theorem ftap : (¬ ∃ a θ, M.IsArbitrage a θ) ↔ ∃ Q, M.IsEMM Q := by
  classical
  have hr : 0 < 1 + M.r := by linarith [M.r_gt]
  constructor
  · intro hna
    -- gains of zero-cost portfolios, on the states of positive probability
    let S := {ω // 0 < M.P ω}
    let G : (ι → ℝ) →ₗ[ℝ] (S → ℝ) :=
      { toFun := fun θ ω => ∑ i, θ i * (M.payoff i ω - (1 + M.r) * M.price i)
        map_add' := fun θ η => by
          funext ω; simp only [Pi.add_apply, add_mul, sum_add_distrib]
        map_smul' := fun c θ => by
          funext ω; simp only [Pi.smul_apply, smul_eq_mul, mul_assoc, mul_sum, RingHom.id_apply] }
    have hG : ∀ θ ω, G θ ω = M.value (-∑ i, θ i * M.price i) θ ω := fun θ ω => by
      change ∑ i, θ i * (M.payoff i ω - (1 + M.r) * M.price i) = _
      unfold Market.value
      rw [neg_mul, sum_mul, ← sum_neg_distrib, ← sum_add_distrib]
      exact sum_congr rfl fun i _ => by ring
    have hdisj : Disjoint (stdSimplex ℝ S) (LinearMap.range G : Set (S → ℝ)) := by
      rw [Set.disjoint_left]
      rintro _ ⟨h0, h1⟩ ⟨θ, rfl⟩
      refine hna ⟨-∑ i, θ i * M.price i, θ, by simp, fun ω hω => ?_, ?_⟩
      · have := h0 ⟨ω, hω⟩; rwa [hG] at this
      · by_contra hc
        push Not at hc
        have : ∑ ω : S, G θ ω ≤ 0 := sum_nonpos fun ω _ => by rw [hG]; exact hc ω ω.2
        linarith
    obtain ⟨f, u, v, hf1, huv, hf2⟩ := geometric_hahn_banach_compact_closed
      (convex_stdSimplex ℝ S) (isCompact_stdSimplex ℝ S) (LinearMap.range G).convex
      (Submodule.closed_of_finiteDimensional _) hdisj
    have hv : v < 0 := by simpa using hf2 0 (LinearMap.range G).zero_mem
    -- a linear functional bounded below on a subspace vanishes there
    have hzero : ∀ θ, f (G θ) = 0 := by
      intro θ
      by_contra hne
      have := hf2 (G ((v / f (G θ)) • θ)) ⟨_, rfl⟩
      rw [map_smul, map_smul, smul_eq_mul, div_mul_cancel₀ _ hne] at this
      exact lt_irrefl _ this
    let q : S → ℝ := fun ω => -f (Pi.single ω 1)
    have hq : ∀ ω, 0 < q ω := fun ω => by
      have := hf1 _ (single_mem_stdSimplex ℝ ω)
      simp only [q]; linarith
    have hfq : ∀ x : S → ℝ, f x = -∑ ω, q ω * x ω := fun x => by
      have := LinearMap.pi_apply_eq_sum_univ (f : (S → ℝ) →ₗ[ℝ] ℝ) x
      simp only [ContinuousLinearMap.coe_coe, smul_eq_mul] at this
      rw [this, ← sum_neg_distrib]
      refine sum_congr rfl fun ω _ => ?_
      have h1 : (fun j => if ω = j then (1 : ℝ) else 0) = Pi.single ω 1 := by
        funext j; simp [Pi.single_apply, eq_comm]
      rw [h1]; simp only [q]; ring
    have hSne : Nonempty S := by
      by_contra h
      have : ∀ ω, M.P ω = 0 := fun ω => le_antisymm
        (not_lt.1 fun h' => h ⟨⟨ω, h'⟩⟩) (M.P_nonneg ω)
      have h1 := M.P_sum
      simp [this] at h1
    have hpos : 0 < ∑ ω, q ω := sum_pos (fun ω _ => hq ω) univ_nonempty
    let Q : Ω → ℝ := fun ω => if h : 0 < M.P ω then q ⟨ω, h⟩ / ∑ ω, q ω else 0
    have hQsum : ∀ g : Ω → ℝ, ∑ ω, Q ω * g ω = (∑ ω : S, q ω * g ω) / ∑ ω, q ω := by
      intro g
      have h1 : ∑ ω, Q ω * g ω = ∑ ω ∈ univ.filter (fun ω => 0 < M.P ω), Q ω * g ω := by
        refine (sum_filter_of_ne fun ω _ h => ?_).symm
        by_contra hn
        exact h (by simp [Q, hn])
      rw [h1, sum_subtype (p := fun ω => 0 < M.P ω) _ (by simp), sum_div]
      refine sum_congr rfl fun ω _ => ?_
      have : Q ω = q ω / ∑ ω, q ω := by simp only [Q, dif_pos ω.2]
      rw [this]; ring
    have hQ1 : ∑ ω, Q ω = 1 := by
      have := hQsum fun _ => 1
      simp only [mul_one] at this
      rw [this, div_self hpos.ne']
    refine ⟨Q, fun ω => ?_, hQ1, fun ω => ?_, fun i => ?_⟩
    · by_cases h : 0 < M.P ω
      · simp only [Q, dif_pos h]; exact (div_pos (hq _) hpos).le
      · simp [Q, h]
    · by_cases h : 0 < M.P ω
      · simp only [Q, dif_pos h, h.ne', iff_false]; exact (div_pos (hq _) hpos).ne'
      · simp only [Q, dif_neg h, true_iff]; exact le_antisymm (not_lt.1 h) (M.P_nonneg ω)
    · have h1 := hzero (Pi.single i 1)
      rw [hfq, neg_eq_zero] at h1
      have h2 : ∀ ω : S, G (Pi.single i 1) ω = M.payoff i ω - (1 + M.r) * M.price i := fun ω => by
        change ∑ k, (Pi.single i 1 : ι → ℝ) k * _ = _
        simp [Pi.single_apply]
      simp_rw [h2] at h1
      have h3 := hQsum fun ω => M.payoff i ω - (1 + M.r) * M.price i
      rw [h1, zero_div] at h3
      simp_rw [mul_sub, sum_sub_distrib, ← sum_mul, hQ1, one_mul] at h3
      simp_rw [← mul_div_assoc, ← sum_div]
      rw [div_eq_iff hr.ne']; linarith
  · rintro ⟨Q, hQ⟩ ⟨a, θ, hcost, hnn, ω₀, hω₀, hpos⟩
    have hQpos : ∀ ω, 0 < Q ω ↔ 0 < M.P ω := fun ω => by
      have h1 := hQ.equivalent ω
      have h2 := hQ.nonneg ω
      have h3 := M.P_nonneg ω
      rw [h2.lt_iff_ne', h3.lt_iff_ne', ne_eq, ne_eq, h1]
    have h1 : ∑ ω, Q ω * M.value a θ ω = (1 + M.r) * (a + ∑ i, θ i * M.price i) := by
      have h2 : ∀ i, ∑ ω, Q ω * M.payoff i ω = (1 + M.r) * M.price i := fun i => by
        rw [← hQ.martingale i, mul_sum]
        exact sum_congr rfl fun ω _ => by field_simp
      unfold Market.value
      simp_rw [mul_add, sum_add_distrib, ← sum_mul, hQ.sum, mul_sum]
      rw [sum_comm]
      congr 1
      · ring
      · refine sum_congr rfl fun i _ => ?_
        calc ∑ ω, Q ω * (θ i * M.payoff i ω) = θ i * ∑ ω, Q ω * M.payoff i ω := by
              rw [mul_sum]; exact sum_congr rfl fun ω _ => by ring
          _ = _ := by rw [h2]; ring
    have h2 : 0 < ∑ ω, Q ω * M.value a θ ω := by
      refine sum_pos' (fun ω _ => ?_) ⟨ω₀, mem_univ _, mul_pos ((hQpos ω₀).2 hω₀) hpos⟩
      by_cases h : 0 < M.P ω
      · exact mul_nonneg (hQ.nonneg ω) (hnn ω h)
      · have : Q ω = 0 := (hQ.equivalent ω).2 (le_antisymm (not_lt.1 h) (M.P_nonneg ω))
        simp [this]
    rw [h1] at h2
    nlinarith

end Discipline.AssetPricing
