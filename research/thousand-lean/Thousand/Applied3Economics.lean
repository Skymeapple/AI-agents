import Thousand.Applied2Decision
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.FDeriv.Comp
import Mathlib.Analysis.Calculus.FDeriv.Prod
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Convex.Function
import Mathlib.Analysis.Convex.StdSimplex
import Mathlib.Tactic

/-! # Bishop–Cannings, envelope, Modigliani–Miller and no-trade theorems -/

namespace Thousand.Economics

open Finset

/-! ### Bishop–Cannings -/

section BishopCannings

variable {S : Type*} [Fintype S] [DecidableEq S]

/-- The expected payoff of the mixed strategy `p` against the mixed strategy `q`, if `A i j` is the payoff of the pure strategy `i`
against `j`. -/
def payoff (A : S → S → ℝ) (p q : S → ℝ) : ℝ := ∑ i, ∑ j, p i * A i j * q j

/-- `p` is an evolutionarily stable strategy (Maynard Smith and Price): it is a best reply to itself, and against every other best
reply `q` it does better than `q` does against itself. -/
def IsESS (A : S → S → ℝ) (p : S → ℝ) : Prop :=
  p ∈ stdSimplex ℝ S ∧ ∀ q ∈ stdSimplex ℝ S, q ≠ p →
    payoff A q p < payoff A p p ∨ (payoff A q p = payoff A p p ∧ payoff A q q < payoff A p q)

/-- The pure strategy `i` as a mixed strategy. -/
def pure (i : S) : S → ℝ := Pi.single i 1

theorem payoff_eq_sum (A : S → S → ℝ) (p q : S → ℝ) : payoff A p q = ∑ i, p i * payoff A (pure i) q := by
  refine sum_congr rfl fun i _ => ?_
  have h : payoff A (pure i) q = ∑ j, A i j * q j := by
    rw [payoff, sum_eq_single i (fun k _ hk => by simp [pure, hk]) (by simp)]
    exact sum_congr rfl fun j _ => by simp [pure]
  rw [h, mul_sum]; exact sum_congr rfl fun j _ => mul_assoc _ _ _

theorem pure_mem (i : S) : pure i ∈ stdSimplex ℝ S := by
  refine ⟨fun j => ?_, by simp [pure]⟩
  by_cases h : j = i
  · subst h; simp [pure]
  · simp [pure, h]

/-- Q4918128, **Bishop–Cannings theorem**: let `p` be an evolutionarily stable strategy of a symmetric game with finitely many pure
strategies. All pure strategies in the support of `p` have the same expected payoff against `p`, namely the payoff of `p` against
itself. Moreover, if `p` is mixed, then no pure strategy in its support is evolutionarily stable. -/
theorem bishop_cannings (A : S → S → ℝ) {p : S → ℝ} (hp : IsESS A p) :
    (∀ i, 0 < p i → payoff A (pure i) p = payoff A p p) ∧ (∀ i, 0 < p i → p ≠ pure i → ¬ IsESS A (pure i)) := by
  have hle : ∀ i, payoff A (pure i) p ≤ payoff A p p := by
    intro i
    by_cases h : pure i = p
    · rw [h]
    · rcases hp.2 _ (pure_mem i) h with h1 | h1
      · exact h1.le
      · exact h1.1.le
  have heq : ∀ i, 0 < p i → payoff A (pure i) p = payoff A p p := by
    intro i hi
    by_contra hne
    have h1 : ∑ j, p j * payoff A (pure j) p < ∑ j, p j * payoff A p p :=
      sum_lt_sum (fun j _ => mul_le_mul_of_nonneg_left (hle j) (hp.1.1 j))
        ⟨i, mem_univ _, mul_lt_mul_of_pos_left (lt_of_le_of_ne (hle i) hne) hi⟩
    rw [← payoff_eq_sum, ← sum_mul, hp.1.2, one_mul] at h1
    exact lt_irrefl _ h1
  refine ⟨heq, fun i hi hne h => ?_⟩
  rcases hp.2 _ (pure_mem i) hne.symm with h1 | ⟨-, h1⟩
  · exact h1.ne (heq i hi)
  · rcases h.2 p hp.1 hne with h2 | h2
    · exact lt_asymm h1 h2
    · exact h1.ne h2.1.symm

end BishopCannings

/-! ### Envelope theorem -/

section Envelope

open Filter Topology

/-- The **envelope theorem** for an arbitrary choice set (Milgrom and Segal): `V a` is the maximum of `f x a` over `x ∈ X`, and `x₀` is a
maximizer for the parameter `a₀`. If `V` and `f x₀` are differentiable at `a₀`, then the derivatives agree. -/
theorem envelope_choice_set {X E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {C : Set X} {f : X → E → ℝ} {V : E → ℝ}
    (hV : ∀ a, ∀ x ∈ C, f x a ≤ V a) {a₀ : E} {x₀ : X} (hx₀ : x₀ ∈ C) (h₀ : f x₀ a₀ = V a₀) {V' f' : E →L[ℝ] ℝ}
    (hV' : HasFDerivAt V V' a₀) (hf : HasFDerivAt (f x₀) f' a₀) : V' = f' := by
  have h1 : IsLocalMin (fun a => V a - f x₀ a) a₀ := .of_forall fun a => by
    simp only [h₀, sub_self, sub_nonneg]; exact hV a x₀ hx₀
  exact sub_eq_zero.1 (h1.hasFDerivAt_eq_zero (hV'.sub hf))

variable {E P ι : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup P] [NormedSpace ℝ P] [Fintype ι]

/-- Q2478371, **Envelope theorem**: consider the problem to maximize `f (x, a)` over `x` subject to `0 ≤ g j (x, a)`, `j ∈ ι`, with a
parameter `a`. Let `x a` be a solution for every `a` near `a₀`, with the value `V a = f (x a, a)`, let `x` be differentiable at `a₀`, and let `f`
and the `g j` be differentiable at `(x a₀, a₀)`, with the partial derivatives `fx, fa, gx j, ga j`. Let `lam` be Lagrange multipliers at
`a₀` (Karush–Kuhn–Tucker conditions). Then `V` is differentiable at `a₀`, and its derivative is the partial derivative with respect to
the parameter of the Lagrangian `f + ∑ lam j * g j`: the change of the solution has no effect of first order. Without constraints
(`ι` empty) this is the derivative of `f` with respect to the parameter. -/
theorem envelope {f : E × P → ℝ} {g : ι → E × P → ℝ} {x : P → E} {V : P → ℝ} {a₀ : P} {x' : P →L[ℝ] E}
    {fx : E →L[ℝ] ℝ} {fa : P →L[ℝ] ℝ} {gx : ι → E →L[ℝ] ℝ} {ga : ι → P →L[ℝ] ℝ} {lam : ι → ℝ}
    (hV : ∀ᶠ a in 𝓝 a₀, V a = f (x a, a) ∧ (∀ j, 0 ≤ g j (x a, a)) ∧ ∀ y, (∀ j, 0 ≤ g j (y, a)) → f (y, a) ≤ V a)
    (hx : HasFDerivAt x x' a₀) (hf : HasFDerivAt f (fx.coprod fa) (x a₀, a₀))
    (hg : ∀ j, HasFDerivAt (g j) ((gx j).coprod (ga j)) (x a₀, a₀))
    (_hlam : ∀ j, 0 ≤ lam j) (hslack : ∀ j, lam j * g j (x a₀, a₀) = 0) (hstat : fx + ∑ j, lam j • gx j = 0) :
    HasFDerivAt V (fa + ∑ j, lam j • ga j) a₀ := by
  have hc : HasFDerivAt (fun a => (x a, a)) (x'.prod (ContinuousLinearMap.id ℝ P)) a₀ := hx.prodMk (hasFDerivAt_id a₀)
  have h1 : HasFDerivAt (fun a => f (x a, a)) ((fx.coprod fa).comp (x'.prod (ContinuousLinearMap.id ℝ P))) a₀ :=
    HasFDerivAt.comp (f := fun a => (x a, a)) a₀ hf hc
  -- a constraint with a positive multiplier is binding at `a₀`, so along the path it has a minimum there
  have h2 : ∀ j, lam j • ((gx j).coprod (ga j)).comp (x'.prod (ContinuousLinearMap.id ℝ P)) = 0 := by
    intro j
    rcases mul_eq_zero.1 (hslack j) with h | h
    · rw [h, zero_smul]
    · have h3 : IsLocalMin (fun a => g j (x a, a)) a₀ := by
        filter_upwards [hV] with a ha
        simp only [h]; exact ha.2.1 j
      rw [h3.hasFDerivAt_eq_zero (HasFDerivAt.comp (f := fun a => (x a, a)) a₀ (hg j) hc), smul_zero]
  refine (h1.congr_of_eventuallyEq (hV.mono fun a ha => ha.1)).congr_fderiv ?_
  ext v
  have h4 : ∀ j, lam j * (gx j (x' v) + ga j v) = 0 := fun j => by simpa using congrArg (fun L : P →L[ℝ] ℝ => L v) (h2 j)
  have h5 : fx (x' v) + ∑ j, lam j * gx j (x' v) = 0 := by
    simpa using congrArg (fun L : E →L[ℝ] ℝ => L (x' v)) hstat
  have h6 : ∑ j, lam j * gx j (x' v) + ∑ j, lam j * ga j v = 0 := by
    rw [← sum_add_distrib]; exact sum_eq_zero fun j _ => by rw [← mul_add]; exact h4 j
  simp
  linarith

end Envelope

/-! ### Modigliani–Miller -/

section ModiglianiMiller

variable {ι Ω : Type*} [Fintype ι]

/-- A financial market with the securities `ι`: prices today, and payoffs tomorrow in the states of the world `Ω`. There are no taxes and no
transaction costs, and any number of units (also negative) can be traded. -/
structure Market (ι Ω : Type*) where
  price : ι → ℝ
  payoff : ι → Ω → ℝ

/-- There is no portfolio that costs nothing or less, never loses, and has a positive gain today or in some state tomorrow. -/
def Market.NoArbitrage (M : Market ι Ω) : Prop :=
  ¬ ∃ θ : ι → ℝ, ∑ i, θ i * M.price i ≤ 0 ∧ (∀ ω, 0 ≤ ∑ i, θ i * M.payoff i ω) ∧
    (∑ i, θ i * M.price i < 0 ∨ ∃ ω, 0 < ∑ i, θ i * M.payoff i ω)

/-- The securities `e` and `d` are the equity and the debt of a firm with the (random) earnings `X` and debt with the face value `D`: the
creditors get `D`, or all earnings if these are smaller, and the owners get the rest. -/
structure IsFirm (M : Market ι Ω) (X : Ω → ℝ) (D : ℝ) (e d : ι) : Prop where
  debt : ∀ ω, M.payoff d ω = min (X ω) D
  equity : ∀ ω, M.payoff e ω = max (X ω - D) 0

/-- The law of one price. -/
theorem Market.NoArbitrage.price_eq {M : Market ι Ω} (hM : M.NoArbitrage) {θ η : ι → ℝ}
    (h : ∀ ω, ∑ i, θ i * M.payoff i ω = ∑ i, η i * M.payoff i ω) : ∑ i, θ i * M.price i = ∑ i, η i * M.price i := by
  have key : ∀ θ η : ι → ℝ, (∀ ω, ∑ i, θ i * M.payoff i ω = ∑ i, η i * M.payoff i ω) →
      ∑ i, η i * M.price i ≤ ∑ i, θ i * M.price i := by
    intro θ η h
    by_contra hc
    have e : ∀ f : ι → ℝ, ∑ i, (θ i - η i) * f i = ∑ i, θ i * f i - ∑ i, η i * f i := fun f => by
      simp only [sub_mul, sum_sub_distrib]
    refine hM ⟨fun i => θ i - η i, ?_, fun ω => ?_, .inl ?_⟩
    · rw [e]; linarith [not_le.1 hc]
    · rw [e, h, sub_self]
    · rw [e]; linarith [not_le.1 hc]
  exact le_antisymm (key η θ fun ω => (h ω).symm) (key θ η h)

/-- Q117553, **Modigliani–Miller theorem** (proposition I): in a market without arbitrage, taxes and transaction costs, two firms with the
same earnings have the same value (price of the equity plus price of the debt), whatever their debts are. -/
theorem modigliani_miller {M : Market ι Ω} (hM : M.NoArbitrage) {X : Ω → ℝ} {D D' : ℝ} {e d e' d' : ι} (h : IsFirm M X D e d)
    (h' : IsFirm M X D' e' d') : M.price e + M.price d = M.price e' + M.price d' := by
  classical
  have s : ∀ (a b : ι) (f : ι → ℝ), ∑ i, (Pi.single a (1 : ℝ) + Pi.single b (1 : ℝ) : ι → ℝ) i * f i = f a + f b := by
    intro a b f
    simp [add_mul, sum_add_distrib, Pi.single_apply]
  have := hM.price_eq (θ := Pi.single e 1 + Pi.single d 1) (η := Pi.single e' 1 + Pi.single d' 1) fun ω => by
    rw [s e d fun i => M.payoff i ω, s e' d' fun i => M.payoff i ω, h.debt, h.equity, h'.debt, h'.equity]
    have t : ∀ D, max (X ω - D) 0 + min (X ω) D = X ω := by
      intro D
      rcases le_total (X ω) D with h | h
      · rw [max_eq_right (by linarith), min_eq_left h, zero_add]
      · rw [max_eq_left (by linarith), min_eq_right h]; ring
    rw [t, t]
  rwa [s, s] at this

/-- **Modigliani–Miller theorem**, comparison with an unlevered firm `u` (only equity, which pays the earnings). -/
theorem modigliani_miller_unlevered {M : Market ι Ω} (hM : M.NoArbitrage) {X : Ω → ℝ} {D : ℝ} {e d u : ι} (h : IsFirm M X D e d)
    (hu : ∀ ω, M.payoff u ω = X ω) : M.price e + M.price d = M.price u := by
  classical
  have s : ∀ (a b : ι) (f : ι → ℝ), ∑ i, (Pi.single a (1 : ℝ) + Pi.single b (1 : ℝ) : ι → ℝ) i * f i = f a + f b := by
    intro a b f
    simp [add_mul, sum_add_distrib, Pi.single_apply]
  have s' : ∀ (a : ι) (f : ι → ℝ), ∑ i, (Pi.single a (1 : ℝ) : ι → ℝ) i * f i = f a := by
    intro a f; simp [Pi.single_apply]
  have := hM.price_eq (θ := Pi.single e 1 + Pi.single d 1) (η := Pi.single u 1) fun ω => by
    rw [s e d fun i => M.payoff i ω, s' u fun i => M.payoff i ω, h.debt, h.equity, hu]
    rcases le_total (X ω) D with h | h
    · rw [max_eq_right (by linarith), min_eq_left h, zero_add]
    · rw [max_eq_left (by linarith), min_eq_right h]; ring
  rwa [s, s'] at this

/-- The expected rate of return of the security `i` for the probabilities `q` of the states. -/
noncomputable def Market.ret [Fintype Ω] (M : Market ι Ω) (q : Ω → ℝ) (i : ι) : ℝ := (∑ ω, q ω * M.payoff i ω) / M.price i - 1

/-- **Modigliani–Miller theorem** (proposition II): the expected return of the equity of the levered firm is the return `r₀` of the
unlevered firm plus a premium: the ratio of debt to equity times the difference of `r₀` and the return of the debt. -/
theorem modigliani_miller_return [Fintype Ω] {M : Market ι Ω} (hM : M.NoArbitrage) {X : Ω → ℝ} {D : ℝ} {e d u : ι} (h : IsFirm M X D e d)
    (hu : ∀ ω, M.payoff u ω = X ω) (q : Ω → ℝ) (he : 0 < M.price e) (hd : 0 < M.price d) :
    M.ret q e = M.ret q u + M.price d / M.price e * (M.ret q u - M.ret q d) := by
  have h1 := modigliani_miller_unlevered hM h hu
  have h2 : ∑ ω, q ω * M.payoff u ω = ∑ ω, q ω * M.payoff e ω + ∑ ω, q ω * M.payoff d ω := by
    rw [← sum_add_distrib]
    refine sum_congr rfl fun ω _ => ?_
    rw [← mul_add, hu, h.debt, h.equity]
    congr 1
    rcases le_total (X ω) D with h | h
    · rw [max_eq_right (by linarith), min_eq_left h, zero_add]
    · rw [max_eq_left (by linarith), min_eq_right h]; ring
  have h3 : 0 < M.price e + M.price d := by positivity
  simp only [Market.ret]
  rw [h2, ← h1]; field_simp; ring

end ModiglianiMiller

/-! ### No-trade theorem -/

section NoTrade

open Thousand.Decision (cell knows)

variable {N Ω G : Type*} [Fintype N] [Fintype Ω]

/-- The event `F` is common knowledge at `ω` among the agents `N` with the information partitions `r`: everybody knows `F`, everybody
knows that everybody knows `F`, and so on. -/
def CommonKnowledge (r : N → Setoid Ω) (F : Set Ω) (ω : Ω) : Prop := ∀ n : ℕ, ω ∈ (fun G => ⋂ i, knows (r i) G)^[n + 1] F

/-- The states that can be reached from `ω` by steps inside the cells of the partitions. -/
def reach (r : N → Setoid Ω) (ω : Ω) : Set Ω := {a | Relation.ReflTransGen (fun a b => ∃ i, r i a b) ω a}

theorem CommonKnowledge.reach_subset [Nonempty N] {r : N → Setoid Ω} {F : Set Ω} {ω : Ω} (h : CommonKnowledge r F ω) :
    reach r ω ⊆ F := by
  have h1 : ∀ a ∈ reach r ω, CommonKnowledge r F a := by
    intro a ha
    induction ha with
    | refl => exact h
    | tail _ hab ih =>
      obtain ⟨i, hab⟩ := hab
      intro n
      have := ih (n + 1)
      rw [Function.iterate_succ_apply'] at this
      exact Set.mem_iInter.1 this i hab
  intro a ha
  have i := Classical.arbitrary N
  exact Set.mem_iInter.1 (h1 a ha 0) i ((r i).refl a)

open Classical in
/-- The conditional expectation of `f` for an agent with the information partition `r`, at the state `ω`, for the prior `p`. -/
noncomputable def condExp (p : Ω → ℝ) (r : Setoid Ω) (f : Ω → ℝ) (ω : Ω) : ℝ :=
  (∑ a with r ω a, p a * f a) / ∑ a with r ω a, p a

/-- An exchange economy under uncertainty with a common prior. An agent `i` consumes a vector of goods `G` in every state. -/
structure Economy (N Ω G : Type*) [Fintype Ω] where
  /-- the common prior -/
  prior : Ω → ℝ
  prior_pos : ∀ ω, 0 < prior ω
  /-- the private information -/
  info : N → Setoid Ω
  /-- the set of possible consumption vectors, for example the nonnegative ones -/
  cons : N → Set (G → ℝ)
  /-- utility, which may depend on the state -/
  u : N → Ω → (G → ℝ) → ℝ
  /-- the allocation before the trade -/
  e : N → Ω → G → ℝ
  e_mem : ∀ i ω, e i ω ∈ cons i

variable (Y : Economy N Ω G)

/-- A trade is feasible: the sum of the net trades of each good is not positive in any state, and the agents can consume the result. -/
def Economy.Feasible (t : N → Ω → G → ℝ) : Prop :=
  (∀ ω g, ∑ i, t i ω g ≤ 0) ∧ ∀ i ω, Y.e i ω + t i ω ∈ Y.cons i

/-- The expected utility of agent `i` before any private information, if the trade `t` takes place. -/
def Economy.exAnte (t : N → Ω → G → ℝ) (i : N) : ℝ := ∑ ω, Y.prior ω * Y.u i ω (Y.e i ω + t i ω)

/-- The allocation `e` is Pareto efficient ex ante: no feasible trade makes some agent better off and nobody worse off. -/
def Economy.Efficient : Prop :=
  ¬ ∃ t, Y.Feasible t ∧ (∀ i, Y.exAnte 0 i ≤ Y.exAnte t i) ∧ ∃ i, Y.exAnte 0 i < Y.exAnte t i

/-- The event that every agent, with the private information, weakly prefers the trade `t` to no trade. -/
def Economy.Acceptable (t : N → Ω → G → ℝ) : Set Ω :=
  {ω | ∀ i, condExp Y.prior (Y.info i) (fun a => Y.u i a (Y.e i a)) ω ≤
    condExp Y.prior (Y.info i) (fun a => Y.u i a (Y.e i a + t i a)) ω}

open Classical in
/-- Sums over a set that is a union of cells. -/
theorem sum_cells {r : Setoid Ω} {M : Set Ω} (hM : ∀ a ∈ M, ∀ b, r a b → b ∈ M) (f : Ω → ℝ) :
    ∑ a with a ∈ M, f a = ∑ a with a ∈ M, (∑ b with r a b, f b) / #{b | r a b} := by
  have hc : ∀ a : Ω, (0 : ℝ) < #{b | r a b} := fun a => by
    exact_mod_cast card_pos.2 ⟨a, by simpa using r.refl a⟩
  have e : ∀ a b, r a b → #{c | r a c} = #{c | r b c} := fun a b h => by
    congr 1; ext c; simp only [mem_filter, mem_univ, true_and]; exact ⟨r.trans (r.symm h), r.trans h⟩
  calc ∑ a with a ∈ M, f a = ∑ b with b ∈ M, ∑ a with r b a, f b / #{c | r b c} := by
        refine sum_congr rfl fun b _ => ?_
        rw [sum_const, nsmul_eq_mul, mul_div_cancel₀ _ (hc b).ne']
    _ = ∑ a with a ∈ M, ∑ b with r a b, f b / #{c | r b c} := by
        simp only [sum_filter]
        have : ∀ b : Ω, (if b ∈ M then ∑ a, if r b a then f b / (#{c | r b c} : ℝ) else 0 else 0) =
            ∑ a, if b ∈ M ∧ r b a then f b / (#{c | r b c} : ℝ) else 0 := by
          intro b; by_cases h : b ∈ M <;> simp [h]
        simp_rw [this]
        rw [sum_comm]
        refine sum_congr rfl fun a _ => ?_
        by_cases h : a ∈ M
        · rw [if_pos h]
          refine sum_congr rfl fun b _ => ?_
          by_cases hb : r b a
          · rw [if_pos ⟨hM a h b (r.symm hb), hb⟩, if_pos (r.symm hb)]
          · rw [if_neg (fun h => hb h.2), if_neg (fun h => hb (r.symm h))]
        · rw [if_neg h]
          exact sum_eq_zero fun b _ => if_neg fun hb => h (hM b hb.1 a hb.2)
    _ = _ := by
        refine sum_congr rfl fun a _ => ?_
        rw [sum_div]
        refine sum_congr rfl fun b hb => ?_
        rw [e a b (mem_filter.1 hb).2]

open Classical in
/-- Q7042801, **No-trade theorem** (Milgrom and Stokey): agents with a common prior have an allocation `e` that is Pareto efficient ex ante.
Then they get private information. If it is common knowledge at the state `ω` that every agent weakly prefers a feasible trade `t` to
no trade, then, in every state that is possible according to the common knowledge, every agent is indifferent between `t` and no
trade: there is no trade that only rests on differences in information. If in addition all agents are strictly averse to risk, then
`t` is the null trade in these states. -/
theorem no_trade [Nonempty N] (hE : Y.Efficient) {t : N → Ω → G → ℝ} (ht : Y.Feasible t) {ω : Ω}
    (hck : CommonKnowledge Y.info (Y.Acceptable t) ω) :
    (∀ a ∈ reach Y.info ω, ∀ i, condExp Y.prior (Y.info i) (fun b => Y.u i b (Y.e i b + t i b)) a =
      condExp Y.prior (Y.info i) (fun b => Y.u i b (Y.e i b)) a) ∧
    ((∀ i b, StrictConcaveOn ℝ (Y.cons i) (Y.u i b)) → ∀ a ∈ reach Y.info ω, ∀ i, t i a = 0) := by
  set M := reach Y.info ω with hMdef
  have hM : ∀ i, ∀ a ∈ M, ∀ b, Y.info i a b → b ∈ M := fun i a ha b hab => ha.tail ⟨i, hab⟩
  have hacc := hck.reach_subset
  -- the gain of agent `i` in the state `a`, weighted with the prior
  let gain : N → Ω → ℝ := fun i a => Y.prior a * Y.u i a (Y.e i a + t i a) - Y.prior a * Y.u i a (Y.e i a)
  have hq : ∀ i a, 0 < ∑ b with Y.info i a b, Y.prior b := fun i a =>
    sum_pos (fun b _ => Y.prior_pos b) ⟨a, by simpa using (Y.info i).refl a⟩
  have hcell : ∀ i, ∀ a ∈ M, 0 ≤ ∑ b with Y.info i a b, gain i b := by
    intro i a ha
    have := hacc ha i
    rw [condExp, condExp, div_le_div_iff_of_pos_right (hq i a)] at this
    rw [sum_sub_distrib]; linarith
  have hcard : ∀ i a, (0 : ℝ) < #{b | Y.info i a b} := fun i a => by
    exact_mod_cast card_pos.2 ⟨a, by simpa using (Y.info i).refl a⟩
  have hsum : ∀ i, ∑ a with a ∈ M, gain i a = ∑ a with a ∈ M, (∑ b with Y.info i a b, gain i b) / #{b | Y.info i a b} :=
    fun i => sum_cells (hM i) _
  have hnn : ∀ i, 0 ≤ ∑ a with a ∈ M, gain i a := fun i => by
    rw [hsum]; exact sum_nonneg fun a ha => div_nonneg (hcell i a (mem_filter.1 ha).2) (hcard i a).le
  -- the gain ex ante of a trade that is made only in the states of `M`
  have hex : ∀ (s : N → Ω → G → ℝ) i, Y.exAnte (fun i a => if a ∈ M then s i a else 0) i - Y.exAnte 0 i =
      ∑ a with a ∈ M, (Y.prior a * Y.u i a (Y.e i a + s i a) - Y.prior a * Y.u i a (Y.e i a)) := by
    intro s i
    rw [Economy.exAnte, Economy.exAnte, ← sum_sub_distrib, sum_filter]
    refine sum_congr rfl fun a _ => ?_
    by_cases h : a ∈ M <;> simp [h]
  have hfeas : ∀ s, Y.Feasible s → Y.Feasible (fun i a => if a ∈ M then s i a else 0) := by
    intro s hs
    refine ⟨fun a g => ?_, fun i a => ?_⟩
    · by_cases h : a ∈ M
      · simpa [h] using hs.1 a g
      · simp [h]
    · by_cases h : a ∈ M
      · simpa [h] using hs.2 i a
      · simpa [h] using Y.e_mem i a
  have hzero : ∀ i, ∑ a with a ∈ M, gain i a = 0 := by
    intro i
    by_contra hne
    refine hE ⟨_, hfeas t ht, fun j => ?_, i, ?_⟩
    · have := hex t j; linarith [hnn j]
    · have := hex t i; linarith [lt_of_le_of_ne (hnn i) (Ne.symm hne)]
  refine ⟨fun a ha i => ?_, fun hconc a ha i => ?_⟩
  · have h1 := hzero i
    rw [hsum, sum_eq_zero_iff_of_nonneg fun b hb => div_nonneg (hcell i b (mem_filter.1 hb).2) (hcard i b).le] at h1
    have h2 := h1 a (by simpa using ha)
    rw [div_eq_zero_iff, or_iff_left (hcard i a).ne', sum_sub_distrib, sub_eq_zero] at h2
    rw [condExp, condExp, h2]
  · by_contra hne
    let s : N → Ω → G → ℝ := fun i a => (1 / 2 : ℝ) • t i a
    have mid : ∀ j b, Y.e j b + s j b = (1 / 2 : ℝ) • Y.e j b + (1 / 2 : ℝ) • (Y.e j b + t j b) := fun j b => by
      simp only [s]; module
    have hs : Y.Feasible s := by
      refine ⟨fun b g => ?_, fun j b => ?_⟩
      · simp only [s, Pi.smul_apply, smul_eq_mul, ← mul_sum]; linarith [ht.1 b g]
      · rw [mid]; exact (hconc j b).1 (Y.e_mem j b) (ht.2 j b) (by norm_num) (by norm_num) (by norm_num)
    have hge : ∀ j b, gain j b / 2 ≤ Y.prior b * Y.u j b (Y.e j b + s j b) - Y.prior b * Y.u j b (Y.e j b) := by
      intro j b
      have := (hconc j b).concaveOn.2 (Y.e_mem j b) (ht.2 j b) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2)
        (by norm_num)
      rw [← mid, smul_eq_mul, smul_eq_mul] at this
      have := mul_le_mul_of_nonneg_left this (Y.prior_pos b).le
      simp only [gain]; linarith
    have hgt : gain i a / 2 < Y.prior a * Y.u i a (Y.e i a + s i a) - Y.prior a * Y.u i a (Y.e i a) := by
      have := (hconc i a).2 (Y.e_mem i a) (ht.2 i a) (fun h => hne (by simpa using h)) (by norm_num : (0 : ℝ) < 1 / 2)
        (by norm_num : (0 : ℝ) < 1 / 2) (by norm_num)
      rw [← mid, smul_eq_mul, smul_eq_mul] at this
      have := mul_lt_mul_of_pos_left this (Y.prior_pos a)
      simp only [gain]; linarith
    refine hE ⟨_, hfeas s hs, fun j => ?_, i, ?_⟩
    · have h1 := hex s j
      have h2 : ∑ b with b ∈ M, gain j b / 2 ≤ _ := sum_le_sum fun b _ => hge j b
      rw [← sum_div, hzero, zero_div] at h2; linarith
    · have h1 := hex s i
      have h2 : ∑ b with b ∈ M, gain i b / 2 < _ := sum_lt_sum (fun b _ => hge i b) ⟨a, by simpa using ha, hgt⟩
      rw [← sum_div, hzero, zero_div] at h2; linarith

end NoTrade

end Thousand.Economics
