import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Real.Basic
import Mathlib.Data.Fintype.Pi
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Tactic

/-! # Kuhn's theorem on mixed and behavioural strategies

`N` is the type of players (chance is one of them), `I` the type of information sets, `own i` the player that moves at the
information set `i`, `A i` the actions that are available there and `Z` the type of outcomes. -/

namespace Thousand.Kuhn

open Finset

/-- A finite game tree: a leaf with an outcome, or a node in the information set `i` with a subtree for every action. -/
inductive Tree (I : Type) (A : I → Type) (Z : Type) : Type
  | leaf (z : Z) : Tree I A Z
  | node (i : I) (next : A i → Tree I A Z) : Tree I A Z

variable {N I Z : Type} {A : I → Type} [Fintype N] [DecidableEq N] [Fintype I] [DecidableEq I] [DecidableEq Z]
  [∀ i, Fintype (A i)] [∀ i, DecidableEq (A i)]

/-- The outcome when the action `s i` is taken at each node of the information set `i`. -/
def play (s : ∀ i, A i) : Tree I A Z → Z
  | .leaf z => z
  | .node i next => play s (next (s i))

/-- The probability of the outcome `z` when at each node of the information set `i` the action is drawn, independently of
the past, with the probabilities `β i`. -/
def outcome (β : ∀ i, A i → ℝ) (z : Z) : Tree I A Z → ℝ
  | .leaf z' => if z' = z then 1 else 0
  | .node i next => ∑ a, β i a * outcome β z (next a)

/-- The history `h` (the list of the information sets passed and the actions taken) leads from the root of the tree to a
node in the information set `j`. -/
def Reach : Tree I A Z → List (Σ i, A i) → I → Prop
  | .leaf _, _, _ => False
  | .node i next, h, j => (h = [] ∧ i = j) ∨ ∃ a h', h = ⟨i, a⟩ :: h' ∧ Reach (next a) h' j

/-- Player `p` has perfect recall: histories that lead to the same information set of `p` contain the same sequence of
information sets and actions of `p`. -/
def PerfectRecall (own : I → N) (t : Tree I A Z) (p : N) : Prop :=
  ∀ i, own i = p → ∀ h h', Reach t h i → Reach t h' i →
    h.filter (fun x => own x.1 = p) = h'.filter (fun x => own x.1 = p)

/-- A probability distribution on a finite type. -/
structure IsDist {α : Type} [Fintype α] (w : α → ℝ) : Prop where
  nonneg : ∀ a, 0 ≤ w a
  sum : ∑ a, w a = 1

/-- The pure strategies of player `p`. -/
abbrev Pure (own : I → N) (A : I → Type) (p : N) : Type := ∀ i : {i // own i = p}, A i

/-- Player `p` uses `s`, the others use `τ`. -/
def combine {own : I → N} {p : N} (s : Pure own A p) (τ : ∀ i, A i) : ∀ i, A i :=
  fun i => if h : own i = p then s ⟨i, h⟩ else τ i

/-- The strategy for everybody given by strategies of the players. -/
def profile {own : I → N} (s : ∀ p, Pure own A p) : ∀ i, A i := fun i => s (own i) ⟨i, rfl⟩

/-- The choices of `s` agree with the history `h`. -/
def Agree (s : ∀ i, A i) (h : List (Σ i, A i)) : Prop := ∀ x ∈ h, s x.1 = x.2

instance (s : ∀ i, A i) (h : List (Σ i, A i)) : Decidable (Agree s h) := by unfold Agree; infer_instance

omit [Fintype I] [DecidableEq I] [∀ i, Fintype (A i)] [∀ i, DecidableEq (A i)] in
theorem agree_append (s : ∀ i, A i) (h : List (Σ i, A i)) (i : I) (a : A i) :
    Agree s (h ++ [⟨i, a⟩]) ↔ Agree s h ∧ s i = a := by
  simp [Agree, or_imp, forall_and]

/-- The general principle: a random pure strategy for everybody with the conditional probabilities `β` has the same
outcomes as `β`. -/
theorem outcome_eq {Ω : Type} [Fintype Ω] (w : Ω → ℝ) (g : Ω → ∀ i, A i) (β : ∀ i, A i → ℝ) (z : Z) :
    ∀ (t : Tree I A Z) (h₀ : List (Σ i, A i)),
      (∀ h i a, Reach t h i → (∑ ω, if Agree (g ω) (h₀ ++ h ++ [⟨i, a⟩]) then w ω else 0) =
        (∑ ω, if Agree (g ω) (h₀ ++ h) then w ω else 0) * β i a) →
      (∑ ω, if Agree (g ω) h₀ ∧ play (g ω) t = z then w ω else 0) =
        (∑ ω, if Agree (g ω) h₀ then w ω else 0) * outcome β z t
  | .leaf z', h₀, _ => by
    by_cases h : z' = z <;> simp [play, outcome, h]
  | .node i next, h₀, hyp => by
    have h1 : ∀ a, (∑ ω, if Agree (g ω) (h₀ ++ [⟨i, a⟩]) ∧ play (g ω) (next a) = z then w ω else 0) =
        (∑ ω, if Agree (g ω) h₀ then w ω else 0) * β i a * outcome β z (next a) := by
      intro a
      have e := outcome_eq w g β z (next a) (h₀ ++ [⟨i, a⟩]) fun h j b hr => by
        have := hyp (⟨i, a⟩ :: h) j b (.inr ⟨a, h, rfl, hr⟩)
        simpa using this
      have e2 := hyp [] i a (.inl ⟨rfl, rfl⟩)
      rw [List.append_nil] at e2
      rw [← e2]; convert e
    rw [outcome, mul_sum]
    simp only [← mul_assoc, ← h1]
    rw [sum_comm]
    refine sum_congr rfl fun ω _ => ?_
    simp only [agree_append, play]
    by_cases h : Agree (g ω) h₀
    · simp only [h, true_and]
      rw [sum_eq_single (g ω i) (fun b _ hb => if_neg fun h => hb h.1.symm) (by simp)]
      simp
    · simp [h]

/-! ### One player -/

variable {own : I → N} {p : N}

/-- The choices of the pure strategy `s` of player `p` agree with the history `h`. -/
def AgreeP (s : Pure own A p) (h : List (Σ i, A i)) : Prop := ∀ x ∈ h, ∀ hx : own x.1 = p, s ⟨x.1, hx⟩ = x.2

instance (s : Pure own A p) (h : List (Σ i, A i)) : Decidable (AgreeP s h) := by unfold AgreeP; infer_instance

/-- The probability that the strategy drawn from `μ` agrees with the history `h`. -/
def weight (μ : Pure own A p → ℝ) (h : List (Σ i, A i)) : ℝ := ∑ s, if AgreeP s h then μ s else 0

theorem weight_append (μ : Pure own A p → ℝ) (h : List (Σ i, A i)) (i : {i // own i = p}) (a : A i) :
    weight μ (h ++ [⟨i, a⟩]) = ∑ s, if AgreeP s h ∧ s i = a then μ s else 0 := by
  refine sum_congr rfl fun s _ => ?_
  have : AgreeP s (h ++ [⟨i, a⟩]) ↔ AgreeP s h ∧ s i = a := by
    simp only [AgreeP, List.mem_append, List.mem_singleton, or_imp, forall_and, forall_eq]
    exact and_congr_right fun _ => ⟨fun h => h i.2, fun h _ => h⟩
  simp only [this]

theorem weight_append_other (μ : Pure own A p → ℝ) (h : List (Σ i, A i)) {i : I} (hi : own i ≠ p) (a : A i) :
    weight μ (h ++ [⟨i, a⟩]) = weight μ h := by
  refine sum_congr rfl fun s _ => ?_
  have : AgreeP s (h ++ [⟨i, a⟩]) ↔ AgreeP s h := by
    simp only [AgreeP, List.mem_append, List.mem_singleton, or_imp, forall_and, forall_eq]
    exact and_iff_left fun h => absurd h hi
  simp only [this]

theorem weight_sum (μ : Pure own A p → ℝ) (h : List (Σ i, A i)) (i : {i // own i = p}) :
    ∑ a, weight μ (h ++ [⟨i, a⟩]) = weight μ h := by
  simp only [weight_append]
  rw [sum_comm]
  refine sum_congr rfl fun s _ => ?_
  by_cases h : AgreeP s h <;> simp [h]

theorem weight_nonneg {μ : Pure own A p → ℝ} (hμ : ∀ s, 0 ≤ μ s) (h : List (Σ i, A i)) : 0 ≤ weight μ h :=
  sum_nonneg fun s _ => by split_ifs; exacts [hμ s, le_rfl]

theorem weight_append_le {μ : Pure own A p → ℝ} (hμ : ∀ s, 0 ≤ μ s) (h : List (Σ i, A i)) (i : {i // own i = p})
    (a : A i) : weight μ (h ++ [⟨i, a⟩]) ≤ weight μ h := by
  rw [weight_append]
  refine sum_le_sum fun s _ => ?_
  by_cases h1 : AgreeP s h
  · rw [if_pos h1]; split_ifs; exacts [le_rfl, hμ s]
  · rw [if_neg h1, if_neg fun h => h1 h.1]

theorem weight_congr (μ : Pure own A p → ℝ) {h h' : List (Σ i, A i)}
    (e : h.filter (fun x => own x.1 = p) = h'.filter (fun x => own x.1 = p)) : weight μ h = weight μ h' := by
  have key : ∀ (s : Pure own A p) h, AgreeP s h ↔ AgreeP s (h.filter fun x => own x.1 = p) := by
    intro s h; unfold AgreeP
    exact ⟨fun H x hx => H x (List.mem_of_mem_filter hx), fun H x hx hp =>
      H x (List.mem_filter.2 ⟨hx, by simpa using hp⟩) hp⟩
  refine sum_congr rfl fun s _ => ?_
  simp only [key s h, key s h', e]

/-- The behavioural strategy `β` of player `p` has the conditional probabilities of the mixed strategy `μ`. -/
def Conditional (t : Tree I A Z) (μ : Pure own A p → ℝ) (β : ∀ i : {i // own i = p}, A i → ℝ) : Prop :=
  ∀ h (i : {i // own i = p}) a, Reach t h i → weight μ (h ++ [⟨i, a⟩]) = weight μ h * β i a

theorem exists_behavioural [∀ i, Nonempty (A i)] {t : Tree I A Z} (hr : PerfectRecall own t p)
    {μ : Pure own A p → ℝ} (hμ : IsDist μ) :
    ∃ β : ∀ i : {i // own i = p}, A i → ℝ, (∀ i, IsDist (β i)) ∧ Conditional t μ β := by
  have key : ∀ i : {i // own i = p}, ∃ b : A i → ℝ, IsDist b ∧
      ∀ h a, Reach t h i → weight μ (h ++ [⟨i, a⟩]) = weight μ h * b a := by
    intro i
    have unif : IsDist fun _ : A i => (1 : ℝ) / Fintype.card (A i) :=
      ⟨fun _ => by positivity, by rw [sum_const, card_univ, nsmul_eq_mul]; field_simp⟩
    by_cases hex : ∃ h, Reach t h i
    · obtain ⟨h₀, h₀r⟩ := hex
      have hw : ∀ h, Reach t h i → weight μ h = weight μ h₀ := fun h hh => weight_congr μ (hr i i.2 _ _ hh h₀r)
      have hwa : ∀ h a, Reach t h i → weight μ (h ++ [⟨i, a⟩]) = weight μ (h₀ ++ [⟨i, a⟩]) := fun h a hh =>
        weight_congr μ (by rw [List.filter_append, List.filter_append, hr i i.2 _ _ hh h₀r])
      rcases (weight_nonneg hμ.nonneg h₀).eq_or_lt with h0 | h0
      · refine ⟨_, unif, fun h a hh => ?_⟩
        rw [hw h hh, hwa h a hh, ← h0, zero_mul]
        have h3 := weight_append_le hμ.nonneg h₀ i a
        have h5 := weight_nonneg hμ.nonneg (h₀ ++ [⟨i, a⟩])
        linarith
      · refine ⟨fun a => weight μ (h₀ ++ [⟨i, a⟩]) / weight μ h₀, ⟨fun a => div_nonneg (weight_nonneg hμ.nonneg _) h0.le, ?_⟩,
          fun h a hh => ?_⟩
        · rw [← sum_div, weight_sum, div_self h0.ne']
        · rw [hw h hh, hwa h a hh]; field_simp
    · exact ⟨_, unif, fun h a hh => absurd ⟨h, hh⟩ hex⟩
  choose β h1 h2 using key
  exact ⟨β, h1, fun h i a hh => h2 i h a hh⟩

/-- A history that passes the information set `i` has a part that leads to `i`. -/
theorem reach_prefix {i : I} {a : A i} : ∀ {t : Tree I A Z} {h₁ h₂ : List (Σ i, A i)} {j : I},
    Reach t (h₁ ++ ⟨i, a⟩ :: h₂) j → Reach t h₁ i
  | .leaf _, _, _, _, h => h
  | .node k next, [], h₂, j, h => by
    rcases h with h | ⟨b, h', e, -⟩
    · simp at h
    · rw [List.nil_append, List.cons.injEq] at e
      exact .inl ⟨rfl, (congrArg Sigma.fst e.1).symm⟩
  | .node k next, x :: h₁, h₂, j, h => by
    rcases h with h | ⟨b, h', e, hr⟩
    · simp at h
    · rw [List.cons_append, List.cons.injEq] at e
      obtain ⟨rfl, rfl⟩ := e
      exact .inr ⟨b, h₁, rfl, reach_prefix hr⟩

/-- The mixed strategy in which the actions at the information sets are drawn independently. -/
def toMixed (β : ∀ i : {i // own i = p}, A i → ℝ) : Pure own A p → ℝ := fun s => ∏ i, β i (s i)

theorem toMixed_isDist {β : ∀ i : {i // own i = p}, A i → ℝ} (hβ : ∀ i, IsDist (β i)) : IsDist (toMixed β) := by
  refine ⟨fun s => prod_nonneg fun i _ => (hβ i).nonneg _, ?_⟩
  unfold toMixed
  rw [← Fintype.piFinset_univ, ← prod_univ_sum]
  exact prod_eq_one fun i _ => (hβ i).sum

theorem toMixed_conditional {t : Tree I A Z} (hr : PerfectRecall own t p) {β : ∀ i : {i // own i = p}, A i → ℝ}
    (hβ : ∀ i, IsDist (β i)) : Conditional t (toMixed β) β := by
  have hw : ∀ h, weight (toMixed β) h = ∏ i, ∑ b, if ∀ x ∈ h, ∀ e : x.1 = i.1, e ▸ x.2 = b then β i b else 0 := by
    intro h
    rw [prod_univ_sum, Fintype.piFinset_univ]
    refine sum_congr rfl fun s _ => ?_
    rw [prod_ite_zero]
    have : AgreeP s h ↔ ∀ i ∈ (univ : Finset {i // own i = p}), ∀ x ∈ h, ∀ e : x.1 = i.1, e ▸ x.2 = s i := by
      constructor
      · rintro H ⟨i, hi⟩ - ⟨j, a⟩ hx e
        obtain rfl : j = i := e
        exact (H _ hx hi).symm
      · intro H x hx hp
        exact (H ⟨x.1, hp⟩ (mem_univ _) x hx rfl).symm
    simp only [this]; unfold toMixed; congr
  intro h i a hh
  have hnot : ∀ x ∈ h, x.1 ≠ i.1 := by
    rintro ⟨j, b⟩ hx e
    obtain rfl : j = i.1 := e
    obtain ⟨h₁, h₂, rfl⟩ := List.append_of_mem hx
    have := congrArg List.length (hr i i.2 _ _ hh (reach_prefix hh))
    rw [List.filter_append, List.filter_cons_of_pos (by simpa using i.2)] at this
    simp at this
  rw [hw, hw, ← mul_prod_erase _ _ (mem_univ i), ← mul_prod_erase _ _ (mem_univ i), mul_right_comm]
  congr 1
  · have e1 : ∀ b, (∀ x ∈ h ++ [(⟨i, a⟩ : Σ i, A i)], ∀ e : x.1 = i.1, e ▸ x.2 = b) ↔ a = b := by
      intro b
      refine ⟨fun H => H ⟨i, a⟩ (by simp) rfl, ?_⟩
      rintro rfl x hx e
      rcases List.mem_append.1 hx with hx | hx
      · exact absurd e (hnot x hx)
      · rw [List.mem_singleton] at hx; subst hx; rfl
    have e2 : ∀ b, (∀ x ∈ h, ∀ e : x.1 = i.1, e ▸ x.2 = b) ↔ True := fun b =>
      iff_true_intro fun x hx e => absurd e (hnot x hx)
    simp only [e1, e2, if_true, (hβ i).sum, one_mul]
    simp
  · refine prod_congr rfl fun j hj => sum_congr rfl fun b _ => ?_
    have : (∀ x ∈ h ++ [(⟨i, a⟩ : Σ i, A i)], ∀ e : x.1 = j.1, e ▸ x.2 = b) ↔ ∀ x ∈ h, ∀ e : x.1 = j.1, e ▸ x.2 = b := by
      refine ⟨fun H x hx => H x (by simp [hx]), fun H x hx e => ?_⟩
      rcases List.mem_append.1 hx with hx | hx
      · exact H x hx e
      · rw [List.mem_singleton] at hx; subst hx
        exact absurd (Subtype.ext e).symm (ne_of_mem_erase hj)
    simp only [this]

/-! ### The theorem -/

/-- Everybody except `p` uses the pure strategy `τ`, and `p` uses the behavioural strategy `β`. -/
def against (β : ∀ i : {i // own i = p}, A i → ℝ) (τ : ∀ i, A i) : ∀ i, A i → ℝ :=
  fun i a => if h : own i = p then β ⟨i, h⟩ a else if τ i = a then 1 else 0

theorem one_player {t : Tree I A Z} {μ : Pure own A p → ℝ} (hμ : IsDist μ) {β : ∀ i : {i // own i = p}, A i → ℝ}
    (hc : Conditional t μ β) (τ : ∀ i, A i) (z : Z) :
    (∑ s, if play (combine s τ) t = z then μ s else 0) = outcome (against β τ) z t := by
  have hA : ∀ (s : Pure own A p) h, Agree (combine s τ) h ↔ AgreeP s h ∧ ∀ x ∈ h, own x.1 ≠ p → τ x.1 = x.2 := by
    intro s h
    constructor
    · intro H
      refine ⟨fun x hx hp => ?_, fun x hx hp => ?_⟩
      · have := H x hx; rwa [combine, dif_pos hp] at this
      · have := H x hx; rwa [combine, dif_neg hp] at this
    · rintro ⟨H1, H2⟩ x hx
      unfold combine
      split_ifs with hp
      · exact H1 x hx hp
      · exact H2 x hx hp
  have hW : ∀ h, (∑ s, if Agree (combine s τ) h then μ s else 0) =
      if ∀ x ∈ h, own x.1 ≠ p → τ x.1 = x.2 then weight μ h else 0 := by
    intro h
    split_ifs with H
    · exact sum_congr rfl fun s _ => if_congr ((hA s h).trans (and_iff_left H)) rfl rfl
    · exact sum_eq_zero fun s _ => if_neg fun h' => H ((hA s h).1 h').2
  have := outcome_eq μ (fun s => combine s τ) (against β τ) z t [] fun h i a hh => by
    rw [List.nil_append, hW, hW]
    have e1 : (∀ x ∈ h ++ [(⟨i, a⟩ : Σ i, A i)], own x.1 ≠ p → τ x.1 = x.2) ↔
        (∀ x ∈ h, own x.1 ≠ p → τ x.1 = x.2) ∧ (own i ≠ p → τ i = a) := by
      simp only [List.mem_append, List.mem_singleton, or_imp, forall_and, forall_eq]
    simp only [e1]
    by_cases H : ∀ x ∈ h, own x.1 ≠ p → τ x.1 = x.2
    · rw [if_pos H, if_congr (and_iff_right H) rfl rfl]
      unfold against
      by_cases hi : own i = p
      · rw [if_pos (fun h => absurd hi h), dif_pos hi]; exact hc h ⟨i, hi⟩ a hh
      · rw [dif_neg hi]
        by_cases ha : τ i = a
        · rw [if_pos (fun _ => ha), if_pos ha, weight_append_other μ h hi, mul_one]
        · rw [if_neg (fun h => ha (h hi)), if_neg ha, mul_zero]
    · simp only [H, false_and, if_false, zero_mul]
  simpa [Agree, hμ.sum] using this

/-- Q7043732, **Kuhn's theorem**: let player `p` have perfect recall in a finite extensive game `t`. Then every mixed
strategy `μ` of `p` (a distribution on the pure strategies) has an equivalent behavioural strategy `β` (a distribution on
the actions for every information set of `p`), and conversely: whatever pure strategies `τ` the other players use, and
therefore also if they use mixed strategies, every outcome has the same probability with `μ` and with `β`. -/
theorem kuhn [∀ i, Nonempty (A i)] (own : I → N) (t : Tree I A Z) (p : N) (hr : PerfectRecall own t p) :
    (∀ μ : Pure own A p → ℝ, IsDist μ → ∃ β : ∀ i : {i // own i = p}, A i → ℝ, (∀ i, IsDist (β i)) ∧
      ∀ τ z, (∑ s, if play (combine s τ) t = z then μ s else 0) = outcome (against β τ) z t) ∧
    (∀ β : ∀ i : {i // own i = p}, A i → ℝ, (∀ i, IsDist (β i)) → ∃ μ : Pure own A p → ℝ, IsDist μ ∧
      ∀ τ z, (∑ s, if play (combine s τ) t = z then μ s else 0) = outcome (against β τ) z t) := by
  constructor
  · intro μ hμ
    obtain ⟨β, h1, h2⟩ := exists_behavioural hr hμ
    exact ⟨β, h1, fun τ z => one_player hμ h2 τ z⟩
  · intro β hβ
    exact ⟨toMixed β, toMixed_isDist hβ, fun τ z => one_player (toMixed_isDist hβ) (toMixed_conditional hr hβ) τ z⟩

theorem all_players {t : Tree I A Z} {σ : ∀ p, Pure own A p → ℝ} (hσ : ∀ p, IsDist (σ p))
    {β : ∀ i, A i → ℝ} (hc : ∀ p, Conditional t (σ p) fun i => β i) (z : Z) :
    (∑ s : ∀ p, Pure own A p, if play (profile s) t = z then ∏ p, σ p (s p) else 0) = outcome β z t := by
  have hA : ∀ (s : ∀ p, Pure own A p) h, Agree (profile s) h ↔ ∀ p ∈ (univ : Finset N), AgreeP (s p) h := by
    intro s h
    refine ⟨fun H p _ x hx hp => ?_, fun H x hx => H (own x.1) (mem_univ _) x hx rfl⟩
    subst hp; exact H x hx
  have hW : ∀ h, (∑ s : ∀ p, Pure own A p, if Agree (profile s) h then ∏ p, σ p (s p) else 0) = ∏ p, weight (σ p) h := by
    intro h
    unfold weight
    rw [prod_univ_sum, Fintype.piFinset_univ]
    refine sum_congr rfl fun s _ => ?_
    rw [prod_ite_zero]
    by_cases e : Agree (profile s) h
    · rw [if_pos e, if_pos ((hA s h).1 e)]
    · rw [if_neg e, if_neg fun h' => e ((hA s h).2 h')]
  have := outcome_eq (fun s : ∀ p, Pure own A p => ∏ p, σ p (s p)) profile β z t [] fun h i a hh => by
    rw [List.nil_append, hW, hW, ← mul_prod_erase _ _ (mem_univ (own i)), ← mul_prod_erase _ _ (mem_univ (own i)),
      hc (own i) h ⟨i, rfl⟩ a hh, prod_congr rfl fun p hp => weight_append_other (σ p) h (ne_of_mem_erase hp).symm a]
    ring
  have h1 : (∑ s : ∀ p, Pure own A p, ∏ p, σ p (s p)) = 1 := by
    rw [← Fintype.piFinset_univ, ← prod_univ_sum]; exact prod_eq_one fun p _ => (hσ p).sum
  simpa [Agree, h1] using this

/-- Q7043732, **Kuhn's theorem** for all players together: in a finite extensive game where every player has perfect recall,
for every profile `σ` of mixed strategies there is a profile `β` of behavioural strategies with the same distribution of
the outcomes, and conversely. -/
theorem kuhn_profile [∀ i, Nonempty (A i)] (own : I → N) (t : Tree I A Z) (hr : ∀ p, PerfectRecall own t p) :
    (∀ σ : ∀ p, Pure own A p → ℝ, (∀ p, IsDist (σ p)) → ∃ β : ∀ i, A i → ℝ, (∀ i, IsDist (β i)) ∧
      ∀ z, (∑ s : ∀ p, Pure own A p, if play (profile s) t = z then ∏ p, σ p (s p) else 0) = outcome β z t) ∧
    (∀ β : ∀ i, A i → ℝ, (∀ i, IsDist (β i)) → ∃ σ : ∀ p, Pure own A p → ℝ, (∀ p, IsDist (σ p)) ∧
      ∀ z, (∑ s : ∀ p, Pure own A p, if play (profile s) t = z then ∏ p, σ p (s p) else 0) = outcome β z t) := by
  constructor
  · intro σ hσ
    choose β h1 h2 using fun p => exists_behavioural (hr p) (hσ p)
    refine ⟨fun i => β (own i) ⟨i, rfl⟩, fun i => h1 _ _, fun z => all_players hσ (fun p => ?_) z⟩
    rintro h ⟨i, rfl⟩ a hh
    exact h2 (own i) h ⟨i, rfl⟩ a hh
  · intro β hβ
    exact ⟨fun p => toMixed fun i => β i, fun p => toMixed_isDist fun i => hβ i, fun z =>
      all_players (fun p => toMixed_isDist fun i => hβ i) (fun p => toMixed_conditional (hr p) fun i => hβ i) z⟩

end Thousand.Kuhn
