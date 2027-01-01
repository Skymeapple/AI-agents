import Mathlib.Probability.ConditionalProbability
import Mathlib.Data.Setoid.Partition
import Mathlib.Order.Hom.Lattice
import Mathlib.Tactic

/-! # Aumann's agreement theorem and Topkis's theorem -/

namespace Thousand.Decision

/-! ### Topkis's theorem -/

section Topkis

variable {X T : Type*} [Lattice X] [PartialOrder T]

/-- The maximizers of `g` on `S`. -/
def argmax (S : Set X) (g : X → ℝ) : Set X := {x | x ∈ S ∧ ∀ y ∈ S, g y ≤ g x}

/-- The strong set order (Veinott): `x ∈ A`, `y ∈ B` implies `x ⊓ y ∈ A` and `x ⊔ y ∈ B`. -/
def StrongLE (A B : Set X) : Prop := ∀ x ∈ A, ∀ y ∈ B, x ⊓ y ∈ A ∧ x ⊔ y ∈ B

/-- `g` is supermodular. -/
def Supermodular (g : X → ℝ) : Prop := ∀ x y, g x + g y ≤ g (x ⊓ y) + g (x ⊔ y)

/-- `f` has increasing differences in `(x, t)`. -/
def IncreasingDifferences (f : X → T → ℝ) : Prop :=
  ∀ x x' t t', x ≤ x' → t ≤ t' → f x' t - f x t ≤ f x' t' - f x t'

/-- Q7824894, **Topkis's theorem**: let `X` be a lattice and `T` a partially ordered set of parameters. If `f` is
supermodular in `x` and has increasing differences in `(x, t)`, and the set of feasible points `S t` increases with `t`
in the strong set order (for example, a fixed sublattice), then the set of maximizers of `f(·, t)` on `S t` increases
with `t` in the strong set order. -/
theorem topkis {f : X → T → ℝ} (hs : ∀ t, Supermodular fun x => f x t) (hd : IncreasingDifferences f) {S : T → Set X}
    (hS : ∀ t t', t ≤ t' → StrongLE (S t) (S t')) {t t' : T} (h : t ≤ t') :
    StrongLE (argmax (S t) fun x => f x t) (argmax (S t') fun x => f x t') := by
  rintro x ⟨hx, hx'⟩ y ⟨hy, hy'⟩
  obtain ⟨h1, h2⟩ := hS t t' h x hx y hy
  have h3 := hx' _ h1
  have h4 := hy' _ h2
  have h5 := hs t x y
  have h6 := hd y (x ⊔ y) t t' le_sup_right h
  dsimp only at h3 h4 h5
  exact ⟨⟨h1, fun z hz => (hx' z hz).trans (by dsimp only; linarith)⟩,
    ⟨h2, fun z hz => (hy' z hz).trans (by dsimp only; linarith)⟩⟩

/-- **Topkis's theorem** for a fixed feasible sublattice. -/
theorem topkis_sublattice {f : X → T → ℝ} (hs : ∀ t, Supermodular fun x => f x t) (hd : IncreasingDifferences f)
    (S : Sublattice X) {t t' : T} (h : t ≤ t') :
    StrongLE (argmax S fun x => f x t) (argmax S fun x => f x t') :=
  topkis hs hd (fun _ _ _ _ hx _ hy => ⟨S.infClosed hx hy, S.supClosed hx hy⟩) h

/-- **Topkis's theorem**, monotone selections: the greatest maximizer and the least maximizer, if they exist, increase
with the parameter. -/
theorem topkis_greatest {f : X → T → ℝ} (hs : ∀ t, Supermodular fun x => f x t) (hd : IncreasingDifferences f)
    {S : T → Set X} (hS : ∀ t t', t ≤ t' → StrongLE (S t) (S t')) {t t' : T} (h : t ≤ t') {x y : X}
    (hx : IsGreatest (argmax (S t) fun x => f x t) x) (hy : IsGreatest (argmax (S t') fun x => f x t') y) : x ≤ y :=
  le_sup_left.trans (hy.2 (topkis hs hd hS h x hx.1 y hy.1).2)

theorem topkis_least {f : X → T → ℝ} (hs : ∀ t, Supermodular fun x => f x t) (hd : IncreasingDifferences f)
    {S : T → Set X} (hS : ∀ t t', t ≤ t' → StrongLE (S t) (S t')) {t t' : T} (h : t ≤ t') {x y : X}
    (hx : IsLeast (argmax (S t) fun x => f x t) x) (hy : IsLeast (argmax (S t') fun x => f x t') y) : x ≤ y :=
  (hx.2 (topkis hs hd hS h x hx.1 y hy.1).1).trans inf_le_right

end Topkis

/-! ### Aumann's agreement theorem -/

section Aumann

open MeasureTheory ProbabilityTheory

variable {Ω : Type*}

/-- The cell of `ω` in the partition given by `r`. -/
def cell (r : Setoid Ω) (ω : Ω) : Set Ω := {ω' | r ω ω'}

/-- The event that the agent with information partition `r` knows the event `F`. -/
def knows (r : Setoid Ω) (F : Set Ω) : Set Ω := {ω | cell r ω ⊆ F}

/-- The event `F` is common knowledge at `ω`: both agents know `F`, both know that both know `F`, and so on. -/
def CommonKnowledge (r₁ r₂ : Setoid Ω) (F : Set Ω) (ω : Ω) : Prop :=
  ∀ n : ℕ, ω ∈ (fun G => knows r₁ G ∩ knows r₂ G)^[n + 1] F

/-- Aumann's characterization: `F` is common knowledge at `ω` iff it contains the cell of `ω` in the finest common
coarsening of the two partitions. -/
theorem commonKnowledge_iff {r₁ r₂ : Setoid Ω} {F : Set Ω} {ω : Ω} :
    CommonKnowledge r₁ r₂ F ω ↔ cell (r₁ ⊔ r₂) ω ⊆ F := by
  set K : Set Ω → Set Ω := fun G => knows r₁ G ∩ knows r₂ G with hK
  constructor
  · intro h
    -- the set of states where all iterates hold
    have h1 : ∀ {a b}, (r₁ ⊔ r₂) a b → ((∀ n, a ∈ K^[n + 1] F) ↔ ∀ n, b ∈ K^[n + 1] F) := by
      let s : Setoid Ω := Setoid.comap (fun a => ∀ n, a ∈ K^[n + 1] F) ⊥
      have step : ∀ {a b}, r₁ a b ∨ r₂ a b → (∀ n, a ∈ K^[n + 1] F) → ∀ n, b ∈ K^[n + 1] F := by
        intro a b hab ha n
        have h2 := ha (n + 1)
        rw [Function.iterate_succ_apply'] at h2
        rcases hab with h' | h'
        · exact h2.1 h'
        · exact h2.2 h'
      have hle : r₁ ⊔ r₂ ≤ s := by
        refine sup_le ?_ ?_
        · intro a b hab
          exact propext ⟨step (.inl hab), step (.inl (r₁.symm hab))⟩
        · intro a b hab
          exact propext ⟨step (.inr hab), step (.inr (r₂.symm hab))⟩
      intro a b hab
      exact iff_of_eq (hle hab)
    intro ω' hω'
    have h2 := (h1 hω').1 h 0
    exact h2.1 (r₁.refl ω')
  · intro h n
    have h1 : ∀ n, cell (r₁ ⊔ r₂) ω ⊆ K^[n] F := by
      intro n
      induction n with
      | zero => exact h
      | succ n ih =>
        rw [Function.iterate_succ_apply']
        intro a ha
        exact ⟨fun b hb => ih ((r₁ ⊔ r₂).trans ha ((le_sup_left : r₁ ≤ r₁ ⊔ r₂) hb)),
          fun b hb => ih ((r₁ ⊔ r₂).trans ha ((le_sup_right : r₂ ≤ r₁ ⊔ r₂) hb))⟩
    exact h1 (n + 1) ((r₁ ⊔ r₂).refl ω)

variable [MeasurableSpace Ω]

/-- The posterior probability of `E` for an agent with partition `r` in the state `ω`. -/
noncomputable def posterior (μ : Measure Ω) (r : Setoid Ω) (E : Set Ω) (ω : Ω) : ENNReal := μ[E | cell r ω]

/-- If the posterior is `q` on a set that is a union of cells, the probability of `E` given this set is `q`. -/
theorem measure_inter_eq {μ : Measure Ω} [IsFiniteMeasure μ] {r : Setoid Ω} [Countable (Quotient r)]
    (hm : ∀ ω, MeasurableSet (cell r ω)) (h0 : ∀ ω, μ (cell r ω) ≠ 0) {E M : Set Ω} {q : ENNReal}
    (hM : ∀ ω ∈ M, cell r ω ⊆ M) (hq : ∀ ω ∈ M, posterior μ r E ω = q) :
    μ (M ∩ E) = q * μ M := by
  have h1 : ∀ x : Quotient r, MeasurableSet {ω | Quotient.mk r ω = x} := by
    intro x
    induction x using Quotient.inductionOn with | h a =>
    convert hm a using 1
    ext b
    exact ⟨fun h => r.symm (Quotient.exact h), fun h => (Quotient.sound h).symm⟩
  have h2 : ∀ S : Set Ω, μ S = ∑' x : Quotient r, μ (S ∩ {ω | Quotient.mk r ω = x}) := by
    intro S
    have h3 : (Set.univ : Set Ω) = ⋃ x : Quotient r, {ω | Quotient.mk r ω = x} := by ext ω; simp
    rw [← Measure.restrict_apply_univ S, h3, measure_iUnion ?_ h1]
    · exact tsum_congr fun x => by rw [Measure.restrict_apply (h1 x), Set.inter_comm]
    · intro x y hxy
      exact Set.disjoint_left.2 fun ω h4 h5 => hxy (h4.symm.trans h5)
  rw [h2 (M ∩ E), h2 M, ← ENNReal.tsum_mul_left]
  refine tsum_congr fun x => ?_
  induction x using Quotient.inductionOn with | h a =>
  have hcell : {ω | Quotient.mk r ω = Quotient.mk r a} = cell r a := by
    ext b
    exact ⟨fun h => r.symm (Quotient.exact h), fun h => (Quotient.sound h).symm⟩
  rw [hcell]
  by_cases ha : a ∈ M
  · have h3 := hq a ha
    rw [posterior, cond_apply (hm a)] at h3
    have h4 : M ∩ E ∩ cell r a = cell r a ∩ E := by
      ext b; exact ⟨fun h => ⟨h.2, h.1.2⟩, fun h => ⟨⟨hM a ha h.1, h.2⟩, h.1⟩⟩
    have h5 : M ∩ cell r a = cell r a := Set.inter_eq_right.2 (hM a ha)
    rw [h4, h5, ← h3, mul_comm, ← mul_assoc, ENNReal.mul_inv_cancel (h0 a) (measure_ne_top _ _), one_mul]
  · have h3 : M ∩ cell r a = ∅ := by
      ext b
      simp only [Set.mem_inter_iff, Set.mem_empty_iff_false, iff_false, not_and]
      exact fun hb hab => ha (hM b hb (r.symm hab))
    have h4 : M ∩ E ∩ cell r a = ∅ := by
      rw [← Set.subset_empty_iff, ← h3]; exact fun b hb => ⟨hb.1.1, hb.2⟩
    rw [h3, h4]; simp

/-- Q4454919, **Aumann's agreement theorem**: two agents have the same prior `μ` and information partitions with
countably many measurable cells of positive probability. If at the state `ω` it is common knowledge that the posterior
probability of the event `E` is `q₁` for the first agent and `q₂` for the second agent, then `q₁ = q₂`. -/
theorem aumann {μ : Measure Ω} [IsProbabilityMeasure μ] {r₁ r₂ : Setoid Ω} [Countable (Quotient r₁)]
    [Countable (Quotient r₂)] (hm₁ : ∀ ω, MeasurableSet (cell r₁ ω)) (hm₂ : ∀ ω, MeasurableSet (cell r₂ ω))
    (h₁ : ∀ ω, μ (cell r₁ ω) ≠ 0) (h₂ : ∀ ω, μ (cell r₂ ω) ≠ 0) {E : Set Ω} {q₁ q₂ : ENNReal} {ω : Ω}
    (h : CommonKnowledge r₁ r₂ {ω' | posterior μ r₁ E ω' = q₁ ∧ posterior μ r₂ E ω' = q₂} ω) : q₁ = q₂ := by
  rw [commonKnowledge_iff] at h
  have e1 := measure_inter_eq (M := cell (r₁ ⊔ r₂) ω) hm₁ h₁
    (fun a ha b hb => (r₁ ⊔ r₂).trans ha ((le_sup_left : r₁ ≤ r₁ ⊔ r₂) hb)) fun a ha => (h ha).1
  have e2 := measure_inter_eq (M := cell (r₁ ⊔ r₂) ω) hm₂ h₂
    (fun a ha b hb => (r₁ ⊔ r₂).trans ha ((le_sup_right : r₂ ≤ r₁ ⊔ r₂) hb)) fun a ha => (h ha).2
  have h3 : μ (cell (r₁ ⊔ r₂) ω) ≠ 0 := fun h0 =>
    h₁ ω (measure_mono_null (fun b hb => (le_sup_left : r₁ ≤ r₁ ⊔ r₂) hb) h0)
  exact (ENNReal.mul_left_inj h3 (measure_ne_top _ _)).1 (e1.symm.trans e2)

end Aumann

end Thousand.Decision
