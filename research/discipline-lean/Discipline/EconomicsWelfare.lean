import Mathlib

/-! # The two welfare theorems (59, 60)

A private ownership economy with finitely many consumers `I`, firms `J` and goods `ι`. An exchange
economy is the case without firms (`J` empty). -/

namespace Discipline.Welfare

open Finset Set

variable {I J ι : Type*} [Fintype I] [Fintype J] [Fintype ι]

/-- A private ownership economy. `pref i x y` is read "`i` finds `x` at least as good as `y`". -/
structure Economy (I J ι : Type*) where
  /-- consumption sets -/
  X : I → Set (ι → ℝ)
  /-- preferences -/
  pref : I → (ι → ℝ) → (ι → ℝ) → Prop
  /-- endowments -/
  endow : I → ι → ℝ
  /-- production sets -/
  Y : J → Set (ι → ℝ)
  /-- the share of consumer `i` in the profit of firm `j` -/
  share : I → J → ℝ

variable (e : Economy I J ι)

/-- Strict preference of consumer `i`. -/
def Economy.Better (i : I) (x y : ι → ℝ) : Prop := e.pref i x y ∧ ¬ e.pref i y x

/-- On each consumption set the preferences are complete and transitive. -/
structure Economy.Rational : Prop where
  total : ∀ i, ∀ x ∈ e.X i, ∀ y ∈ e.X i, e.pref i x y ∨ e.pref i y x
  trans : ∀ i, ∀ x ∈ e.X i, ∀ y ∈ e.X i, ∀ z ∈ e.X i, e.pref i x y → e.pref i y z → e.pref i x z

/-- Local non-satiation: near every consumption bundle there is a strictly better one. -/
def Economy.LocallyNonsatiated : Prop :=
  ∀ i, ∀ x ∈ e.X i, ∀ ε > 0, ∃ y ∈ e.X i, dist y x < ε ∧ e.Better i y x

/-- An allocation is feasible if all plans are possible and demand equals endowment plus production. -/
structure Economy.Feasible (x : I → ι → ℝ) (y : J → ι → ℝ) : Prop where
  consumption : ∀ i, x i ∈ e.X i
  production : ∀ j, y j ∈ e.Y j
  balance : ∑ i, x i = ∑ i, e.endow i + ∑ j, y j

/-- Pareto optimality: feasible, and no feasible allocation is at least as good for everybody and better
for somebody. -/
def Economy.ParetoOptimal (x : I → ι → ℝ) (y : J → ι → ℝ) : Prop :=
  e.Feasible x y ∧ ¬ ∃ x' y', e.Feasible x' y' ∧ (∀ i, e.pref i (x' i) (x i)) ∧
    ∃ i, e.Better i (x' i) (x i)

/-- The wealth of consumer `i`: the value of the endowment and the shares of profits. -/
def Economy.wealth (p : ι → ℝ) (y : J → ι → ℝ) (i : I) : ℝ :=
  p ⬝ᵥ e.endow i + ∑ j, e.share i j * (p ⬝ᵥ y j)

/-- Competitive (Walrasian) equilibrium: firms maximise profit, each consumer has a best affordable
bundle, and markets clear. -/
structure Economy.Equilibrium (p : ι → ℝ) (x : I → ι → ℝ) (y : J → ι → ℝ) : Prop where
  feasible : e.Feasible x y
  profit : ∀ j, ∀ y' ∈ e.Y j, p ⬝ᵥ y' ≤ p ⬝ᵥ y j
  budget : ∀ i, p ⬝ᵥ x i ≤ e.wealth p y i
  optimal : ∀ i, ∀ x' ∈ e.X i, p ⬝ᵥ x' ≤ e.wealth p y i → e.pref i (x i) x'

variable {e}

/-- Entry 59, **first welfare theorem**: if preferences are complete, transitive and locally
non-satiated and the shares in every firm add up to one, a competitive equilibrium allocation is Pareto
optimal. -/
theorem first_welfare (hr : e.Rational) (hn : e.LocallyNonsatiated)
    (hs : ∀ j, ∑ i, e.share i j = 1) {p : ι → ℝ} {x : I → ι → ℝ} {y : J → ι → ℝ}
    (h : e.Equilibrium p x y) : e.ParetoOptimal x y := by
  refine ⟨h.feasible, ?_⟩
  rintro ⟨x', y', hf, hw, k, hk⟩
  -- better bundles are not affordable, and bundles as good cost at least the wealth
  have h1 : ∀ i, ∀ z ∈ e.X i, e.Better i z (x i) → e.wealth p y i < p ⬝ᵥ z := fun i z hz hb => by
    by_contra hle
    exact hb.2 (h.optimal i z hz (not_lt.1 hle))
  have h2 : ∀ i, e.wealth p y i ≤ p ⬝ᵥ x' i := fun i => by
    by_contra hlt
    rw [not_le] at hlt
    have hc : Continuous fun z : ι → ℝ => p ⬝ᵥ z := by unfold dotProduct; fun_prop
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 (isOpen_Iio.preimage hc) (x' i) hlt
    obtain ⟨z, hz, hzd, hzb⟩ := hn i (x' i) (hf.consumption i) ε hε
    have hzb' : e.Better i z (x i) := ⟨hr.trans i _ hz _ (hf.consumption i) _
      (h.feasible.consumption i) hzb.1 (hw i), fun hc => hzb.2 (hr.trans i _ (hf.consumption i) _
      (h.feasible.consumption i) _ hz (hw i) hc)⟩
    exact absurd (h1 i z hz hzb') (not_lt.2 (le_of_lt (hball hzd)))
  have h3 : ∑ i, e.wealth p y i < ∑ i, p ⬝ᵥ x' i :=
    sum_lt_sum (fun i _ => h2 i) ⟨k, mem_univ _, h1 k _ (hf.consumption k) hk⟩
  have h4 : ∑ i, e.wealth p y i = p ⬝ᵥ ∑ i, e.endow i + ∑ j, p ⬝ᵥ y j := by
    unfold Economy.wealth
    rw [sum_add_distrib, dotProduct_sum, sum_comm]
    congr 1
    exact sum_congr rfl fun j _ => by rw [← sum_mul, hs, one_mul]
  have h5 : ∑ j, p ⬝ᵥ y' j ≤ ∑ j, p ⬝ᵥ y j :=
    sum_le_sum fun j _ => h.profit j _ (hf.production j)
  rw [← dotProduct_sum, hf.balance, dotProduct_add, h4, dotProduct_sum p univ y'] at h3
  linarith

/-! ## The second welfare theorem -/

omit [Fintype ι] in
/-- Supporting hyperplane: a convex set of a finite-dimensional space that does not contain `0` lies in
a closed half space bounded by a hyperplane through `0`. -/
theorem exists_support {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]
    {C : Set E} (hC : Convex ℝ C) (hne : C.Nonempty) (h0 : (0 : E) ∉ C) :
    ∃ f : StrongDual ℝ E, f ≠ 0 ∧ ∀ c ∈ C, 0 ≤ f c := by
  by_cases hi : (interior C).Nonempty
  · obtain ⟨f, hf, h⟩ := geometric_hahn_banach_of_nonempty_interior_point hC
      (fun h => h0 (interior_subset h)) hi
    exact ⟨-f, neg_ne_zero.2 hf, fun c hc => by simpa using h c hc⟩
  · rw [hC.interior_nonempty_iff_affineSpan_eq_top] at hi
    have h1 : (affineSpan ℝ C).direction < ⊤ := by
      rw [lt_top_iff_ne_top]
      intro h
      exact hi ((AffineSubspace.direction_eq_top_iff_of_nonempty
        ((affineSpan_nonempty ℝ).2 hne)).1 h)
    obtain ⟨f, hf, hk⟩ := Submodule.exists_le_ker_of_lt_top _ h1
    obtain ⟨c₀, hc₀⟩ := hne
    have hconst : ∀ c ∈ C, f c = f c₀ := fun c hc => by
      have := hk (AffineSubspace.vsub_mem_direction (subset_affineSpan ℝ C hc)
        (subset_affineSpan ℝ C hc₀))
      rw [LinearMap.mem_ker, vsub_eq_sub, map_sub, sub_eq_zero] at this
      exact this
    have hf' : LinearMap.toContinuousLinearMap f ≠ 0 := by simpa using hf
    rcases le_total 0 (f c₀) with h | h
    · exact ⟨LinearMap.toContinuousLinearMap f, hf', fun c hc => by simpa [hconst c hc] using h⟩
    · exact ⟨-LinearMap.toContinuousLinearMap f, neg_ne_zero.2 hf', fun c hc => by
        simpa [hconst c hc] using h⟩

theorem exists_price (f : StrongDual ℝ (ι → ℝ)) : ∃ p : ι → ℝ, ∀ x, f x = p ⬝ᵥ x := by
  classical
  refine ⟨fun i => f (Pi.single i 1), fun x => ?_⟩
  have := LinearMap.pi_apply_eq_sum_univ (f : (ι → ℝ) →ₗ[ℝ] ℝ) x
  simp only [ContinuousLinearMap.coe_coe, smul_eq_mul] at this
  rw [this, dotProduct]
  refine sum_congr rfl fun i _ => ?_
  rw [mul_comm]
  congr 2
  funext j; simp [Pi.single_apply, eq_comm]

variable (e) in
/-- Convexity: consumption sets are convex, and so is the set of bundles at least as good as a given
one. -/
structure Economy.ConvexPreferences : Prop where
  consumption : ∀ i, Convex ℝ (e.X i)
  upper : ∀ i, ∀ x ∈ e.X i, Convex ℝ {z ∈ e.X i | e.pref i z x}

/-- The set of strictly better bundles is convex as well. -/
theorem convex_better (hr : e.Rational) (hc : e.ConvexPreferences) {i : I} {x : ι → ℝ}
    (hx : x ∈ e.X i) : Convex ℝ {z ∈ e.X i | e.Better i z x} := by
  have key : ∀ z ∈ e.X i, ∀ w ∈ e.X i, e.pref i z w → e.Better i w x →
      ∀ v, v ∈ {v ∈ e.X i | e.pref i v w} → e.Better i v x := fun z _ w hw _ hb v hv =>
    ⟨hr.trans i _ hv.1 _ hw _ hx hv.2 hb.1, fun h =>
      hb.2 (hr.trans i _ hx _ hv.1 _ hw h hv.2)⟩
  intro z hz w hw a b ha hb hab
  refine ⟨hc.consumption i hz.1 hw.1 ha hb hab, ?_⟩
  rcases hr.total i z hz.1 w hw.1 with h | h
  · exact key z hz.1 w hw.1 h hw.2 _ (hc.upper i w hw.1 ⟨hz.1, h⟩
      ⟨hw.1, or_self_iff.1 (hr.total i w hw.1 w hw.1)⟩ ha hb hab)
  · exact key w hw.1 z hz.1 h hz.2 _ (hc.upper i z hz.1
      ⟨hz.1, or_self_iff.1 (hr.total i z hz.1 z hz.1)⟩ ⟨hw.1, h⟩ ha hb hab)

/-- Entry 60, **second welfare theorem**: let preferences be complete, transitive, convex and locally
non-satiated and let the production sets be convex. For every Pareto optimal allocation `(x, y)` there
is a price vector `p ≠ 0` such that `(x, y, p)` is a quasi-equilibrium with transfers: every firm
maximises profit at `y j`, and any bundle that `i` finds at least as good as `x i` (in particular any
better one) costs at least as much as `x i`. With the wealth `p · x i` as income, the incomes add up to
the value of endowments plus profits. -/
theorem second_welfare [Nonempty I] (hr : e.Rational) (hc : e.ConvexPreferences)
    (hn : e.LocallyNonsatiated) (hY : ∀ j, Convex ℝ (e.Y j)) {x : I → ι → ℝ} {y : J → ι → ℝ}
    (h : e.ParetoOptimal x y) :
    ∃ p : ι → ℝ, p ≠ 0 ∧ (∀ j, ∀ y' ∈ e.Y j, p ⬝ᵥ y' ≤ p ⬝ᵥ y j) ∧
      (∀ i, ∀ x' ∈ e.X i, e.pref i x' (x i) → p ⬝ᵥ x i ≤ p ⬝ᵥ x') ∧
      ∑ i, p ⬝ᵥ x i = p ⬝ᵥ ∑ i, e.endow i + ∑ j, p ⬝ᵥ y j := by
  classical
  obtain ⟨hf, hpo⟩ := h
  let B : I → Set (ι → ℝ) := fun i => {z ∈ e.X i | e.Better i z (x i)}
  let C : Set (ι → ℝ) := {c | ∃ x' ∈ Set.pi Set.univ B, ∃ y' ∈ Set.pi Set.univ e.Y,
    c = ∑ i, x' i - (∑ i, e.endow i + ∑ j, y' j)}
  have hB : ∀ i, Convex ℝ (B i) := fun i => convex_better hr hc (hf.consumption i)
  have hCconv : Convex ℝ C := by
    rintro _ ⟨x₁, hx₁, y₁, hy₁, rfl⟩ _ ⟨x₂, hx₂, y₂, hy₂, rfl⟩ a b ha hb hab
    refine ⟨a • x₁ + b • x₂, convex_pi (fun i _ => hB i) hx₁ hx₂ ha hb hab,
      a • y₁ + b • y₂, convex_pi (fun j _ => hY j) hy₁ hy₂ ha hb hab, ?_⟩
    simp only [Pi.add_apply, Pi.smul_apply, sum_add_distrib, ← smul_sum]
    have h1 : ∑ i, e.endow i = a • ∑ i, e.endow i + b • ∑ i, e.endow i := by
      rw [← add_smul, hab, one_smul]
    conv_rhs => rw [h1]
    simp only [smul_sub, smul_add]; abel
  have hBne : ∀ i, x i ∈ closure (B i) := fun i => Metric.mem_closure_iff.2 fun ε hε => by
    obtain ⟨z, hz, hd, hb⟩ := hn i (x i) (hf.consumption i) ε hε
    exact ⟨z, ⟨hz, hb⟩, by rwa [dist_comm]⟩
  have hCne : C.Nonempty := by
    choose x' hx' using fun i => (closure_nonempty_iff.1 ⟨_, hBne i⟩)
    exact ⟨_, x', fun i _ => hx' i, y, fun j _ => hf.production j, rfl⟩
  have h0 : (0 : ι → ℝ) ∉ C := by
    rintro ⟨x', hx', y', hy', heq⟩
    obtain ⟨k⟩ := ‹Nonempty I›
    exact hpo ⟨x', y', ⟨fun i => (hx' i trivial).1, fun j => hy' j trivial,
      sub_eq_zero.1 heq.symm⟩, fun i => (hx' i trivial).2.1, k, (hx' k trivial).2⟩
  obtain ⟨f, hf0, hfC⟩ := exists_support hCconv hCne h0
  obtain ⟨p, hp⟩ := exists_price f
  -- pass to bundles that are at least as good
  have key : ∀ x' : I → ι → ℝ, (∀ i, x' i ∈ e.X i ∧ e.pref i (x' i) (x i)) →
      ∀ y' : J → ι → ℝ, (∀ j, y' j ∈ e.Y j) →
      p ⬝ᵥ (∑ i, e.endow i + ∑ j, y' j) ≤ p ⬝ᵥ ∑ i, x' i := by
    intro x' hx' y' hy'
    have hclosed : IsClosed {z : I → ι → ℝ |
        p ⬝ᵥ (∑ i, e.endow i + ∑ j, y' j) ≤ p ⬝ᵥ ∑ i, z i} := by
      refine isClosed_le continuous_const ?_
      simp only [dotProduct, sum_apply]; fun_prop
    have hsub : Set.pi Set.univ B ⊆ {z : I → ι → ℝ |
        p ⬝ᵥ (∑ i, e.endow i + ∑ j, y' j) ≤ p ⬝ᵥ ∑ i, z i} := fun z hz => by
      have := hfC _ ⟨z, hz, y', fun j _ => hy' j, rfl⟩
      rw [hp, dotProduct_sub] at this
      exact sub_nonneg.1 this
    have hmem : x' ∈ closure (Set.pi Set.univ B) := by
      rw [closure_pi_set]
      refine fun i _ => Metric.mem_closure_iff.2 fun ε hε => ?_
      obtain ⟨z, hz, hd, hb⟩ := hn i (x' i) (hx' i).1 ε hε
      exact ⟨z, ⟨hz, hr.trans i _ hz _ (hx' i).1 _ (hf.consumption i) hb.1 (hx' i).2,
        fun hcon => hb.2 (hr.trans i _ (hx' i).1 _ (hf.consumption i) _ hz (hx' i).2 hcon)⟩,
        by rwa [dist_comm]⟩
    exact closure_minimal hsub hclosed hmem
  have hself : ∀ i, x i ∈ e.X i ∧ e.pref i (x i) (x i) := fun i =>
    ⟨hf.consumption i, or_self_iff.1 (hr.total i _ (hf.consumption i) _ (hf.consumption i))⟩
  refine ⟨p, ?_, fun j y' hy' => ?_, fun i x' hx' hw => ?_, ?_⟩
  · rintro rfl
    exact hf0 (by ext z; simp [hp])
  · have := key x hself (Function.update y j y') fun k => by
      by_cases hk : k = j
      · subst hk; simpa using hy'
      · simpa [hk] using hf.production k
    rw [hf.balance, dotProduct_add, dotProduct_add, add_le_add_iff_left, dotProduct_sum,
      dotProduct_sum, ← add_sum_erase _ _ (mem_univ j), ← add_sum_erase _ _ (mem_univ j),
      Function.update_self] at this
    have h2 : ∑ k ∈ univ.erase j, p ⬝ᵥ Function.update y j y' k = ∑ k ∈ univ.erase j, p ⬝ᵥ y k :=
      sum_congr rfl fun k hk => by rw [Function.update_of_ne (ne_of_mem_erase hk)]
    linarith
  · have := key (Function.update x i x') (fun k => by
      by_cases hk : k = i
      · subst hk; simpa using ⟨hx', hw⟩
      · simpa [hk] using hself k) y hf.production
    rw [← hf.balance, dotProduct_sum, dotProduct_sum, ← add_sum_erase _ _ (mem_univ i),
      ← add_sum_erase _ _ (mem_univ i), Function.update_self] at this
    have h2 : ∑ k ∈ univ.erase i, p ⬝ᵥ Function.update x i x' k = ∑ k ∈ univ.erase i, p ⬝ᵥ x k :=
      sum_congr rfl fun k hk => by rw [Function.update_of_ne (ne_of_mem_erase hk)]
    linarith
  · rw [← dotProduct_sum, hf.balance, dotProduct_add, dotProduct_sum p univ y]

end Discipline.Welfare
