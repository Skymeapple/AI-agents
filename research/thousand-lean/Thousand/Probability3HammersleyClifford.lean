import Mathlib.Combinatorics.SimpleGraph.Clique
import Mathlib.Combinatorics.SimpleGraph.Walk.Basic
import Mathlib.Combinatorics.SimpleGraph.Connectivity.Connected
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Finset.Piecewise
import Mathlib.Tactic

/-!
# The Hammersley–Clifford theorem

`V` is the finite vertex set of a graph, the variable at the vertex `v` takes values in a finite set `S v`, and `p` is
the joint probability mass function.
-/

set_option autoImplicit false

open Finset

namespace Thousand.HammersleyClifford

variable {V : Type*} [Fintype V] [DecidableEq V] {S : V → Type*} [∀ v, Fintype (S v)] [∀ v, DecidableEq (S v)]

/-- The marginal probability `P(X_A = x_A)`. -/
def marg (p : (∀ v, S v) → ℝ) (A : Finset V) (x : ∀ v, S v) : ℝ := ∑ y with ∀ v ∈ A, y v = x v, p y

/-- Conditional independence of `X_A` and `X_B` given `X_C`:
`P(x_A, x_B, x_C) P(x_C) = P(x_A, x_C) P(x_B, x_C)` for all values. -/
def CondIndep (p : (∀ v, S v) → ℝ) (A B C : Finset V) : Prop :=
  ∀ x, marg p (A ∪ B ∪ C) x * marg p C x = marg p (A ∪ C) x * marg p (B ∪ C) x

/-- `C` separates `A` from `B`: every walk from `A` to `B` meets `C`. -/
def Separates (G : SimpleGraph V) (A B C : Finset V) : Prop :=
  ∀ a ∈ A, ∀ b ∈ B, ∀ w : G.Walk a b, ∃ c ∈ w.support, c ∈ C

/-- The global Markov property: `X_A` and `X_B` are independent given `X_C` if `C` separates `A` from `B`. -/
def GlobalMarkov (G : SimpleGraph V) (p : (∀ v, S v) → ℝ) : Prop :=
  ∀ A B C : Finset V, Disjoint A B → Disjoint A C → Disjoint B C → Separates G A B C → CondIndep p A B C

/-- The local Markov property: `X_v` is independent of the other variables given the variables at the neighbours. -/
def LocalMarkov (G : SimpleGraph V) [DecidableRel G.Adj] (p : (∀ v, S v) → ℝ) : Prop :=
  ∀ v, CondIndep p {v} ({u | u ≠ v ∧ ¬ G.Adj v u} : Finset V) ({u | G.Adj v u} : Finset V)

/-- The pairwise Markov property: the variables at two vertices that are not adjacent are independent given all other
variables. -/
def PairwiseMarkov (G : SimpleGraph V) (p : (∀ v, S v) → ℝ) : Prop :=
  ∀ u v, u ≠ v → ¬ G.Adj u v → CondIndep p {u} {v} (univ \ {u, v})

/-- `p` is a product of positive functions of the variables in the cliques of `G`. -/
def Factorizes (G : SimpleGraph V) [DecidableRel G.Adj] (p : (∀ v, S v) → ℝ) : Prop :=
  ∃ φ : Finset V → (∀ v, S v) → ℝ, (∀ K x, 0 < φ K x) ∧ (∀ K x y, (∀ v ∈ K, x v = y v) → φ K x = φ K y) ∧
    ∀ x, p x = ∏ K ∈ univ.filter (fun K : Finset V => G.IsClique (K : Set V)), φ K x

theorem marg_congr (p : (∀ v, S v) → ℝ) {A : Finset V} {x y : ∀ v, S v} (h : ∀ v ∈ A, x v = y v) :
    marg p A x = marg p A y := by
  unfold marg
  congr 1; ext z; simp only [mem_filter, mem_univ, true_and]
  exact forall₂_congr fun v hv => by rw [h v hv]

theorem marg_pos {p : (∀ v, S v) → ℝ} (hp : ∀ x, 0 < p x) (A : Finset V) (x : ∀ v, S v) : 0 < marg p A x :=
  sum_pos (fun y _ => hp y) ⟨x, by simp⟩

theorem marg_univ (p : (∀ v, S v) → ℝ) (x : ∀ v, S v) : marg p univ x = p x := by
  have : (univ.filter fun y : ∀ v, S v => ∀ v ∈ (univ : Finset V), y v = x v) = {x} := by
    ext y; simp [funext_iff]
  rw [marg, this, sum_singleton]

/-! ### Factorization implies the global Markov property -/

theorem condIndep_of_mul {p f g : (∀ v, S v) → ℝ} {A B C A' : Finset V} (hp : ∀ x, p x = f x * g x)
    (hA : A ⊆ A') (hB : Disjoint B A') (hC : Disjoint C A')
    (hf : ∀ x y, (∀ v ∈ A' ∪ C, x v = y v) → f x = f y) (hg : ∀ x y, (∀ v ∉ A', x v = y v) → g x = g y) :
    CondIndep p A B C := by
  intro x
  unfold marg
  rw [sum_mul_sum, sum_mul_sum, ← sum_product', ← sum_product']
  set e : (∀ v, S v) × (∀ v, S v) → (∀ v, S v) × (∀ v, S v) :=
    fun q => ((A' ∪ C).piecewise q.1 q.2, (A' ∪ C).piecewise q.2 q.1) with he
  have hee (q) : e (e q) = q := by
    rw [he]; ext v <;> by_cases hv : v ∈ A' ∪ C <;> simp [Finset.piecewise, hv]
  refine sum_nbij' e e ?_ ?_ (fun q _ => hee q) (fun q _ => hee q) ?_
  · rintro ⟨y, z⟩ h
    simp only [mem_product, mem_filter, mem_univ, true_and, he] at h ⊢
    refine ⟨fun v hv => ?_, fun v hv => ?_⟩
    · have h1 : v ∈ A' ∪ C := by
        rcases mem_union.1 hv with h1 | h1
        · exact mem_union_left _ (hA h1)
        · exact mem_union_right _ h1
      rw [piecewise_eq_of_mem _ _ _ h1]
      exact h.1 v (by rcases mem_union.1 hv with h2 | h2 <;> simp [h2])
    · rcases mem_union.1 hv with h1 | h1
      · have h2 : v ∉ A' ∪ C ∨ v ∈ C := by
          by_cases h3 : v ∈ C
          · exact .inr h3
          · left; simp [h3, disjoint_left.1 hB h1]
        rcases h2 with h2 | h2
        · rw [piecewise_eq_of_notMem _ _ _ h2]; exact h.1 v (by simp [h1])
        · rw [piecewise_eq_of_mem _ _ _ (mem_union_right _ h2)]; exact h.2 v h2
      · rw [piecewise_eq_of_mem _ _ _ (mem_union_right _ h1)]; exact h.2 v h1
  · rintro ⟨y, z⟩ h
    simp only [mem_product, mem_filter, mem_univ, true_and, he] at h ⊢
    refine ⟨fun v hv => ?_, fun v hv => ?_⟩
    · by_cases h1 : v ∈ A' ∪ C
      · rw [piecewise_eq_of_mem _ _ _ h1]
        refine h.1 v ?_
        rcases mem_union.1 h1 with h2 | h2
        · have h3 : v ∉ B := fun h3 => disjoint_left.1 hB h3 h2
          have h4 : v ∉ C := fun h3 => disjoint_left.1 hC h3 h2
          have : v ∈ A := by simpa [h3, h4] using hv
          exact mem_union_left _ this
        · exact mem_union_right _ h2
      · rw [piecewise_eq_of_notMem _ _ _ h1]
        have h2 : v ∉ A := fun h2 => h1 (mem_union_left _ (hA h2))
        have h3 : v ∉ C := fun h2 => h1 (mem_union_right _ h2)
        have : v ∈ B := by simpa [h2, h3] using hv
        exact h.2 v (mem_union_left _ this)
    · rw [piecewise_eq_of_mem _ _ _ (mem_union_right _ hv)]
      exact h.2 v (mem_union_right _ hv)
  · rintro ⟨y, z⟩ h
    simp only [mem_product, mem_filter, mem_univ, true_and] at h
    have hyz : ∀ v ∈ C, y v = z v := fun v hv =>
      (h.1 v (mem_union_right _ hv)).trans (h.2 v hv).symm
    have a1 : f ((A' ∪ C).piecewise y z) = f y := hf _ _ fun v hv => piecewise_eq_of_mem _ _ _ hv
    have a2 : f ((A' ∪ C).piecewise z y) = f z := hf _ _ fun v hv => piecewise_eq_of_mem _ _ _ hv
    have a3 : g ((A' ∪ C).piecewise y z) = g z := hg _ _ fun v hv => by
      by_cases h1 : v ∈ C
      · rw [piecewise_eq_of_mem _ _ _ (mem_union_right _ h1), hyz v h1]
      · exact piecewise_eq_of_notMem _ _ _ (by simp [hv, h1])
    have a4 : g ((A' ∪ C).piecewise z y) = g y := hg _ _ fun v hv => by
      by_cases h1 : v ∈ C
      · rw [piecewise_eq_of_mem _ _ _ (mem_union_right _ h1), hyz v h1]
      · exact piecewise_eq_of_notMem _ _ _ (by simp [hv, h1])
    simp only [he, hp, a1, a2, a3, a4]; ring

theorem globalMarkov_of_factorizes {G : SimpleGraph V} [DecidableRel G.Adj] {p : (∀ v, S v) → ℝ}
    (h : Factorizes G p) : GlobalMarkov G p := by
  classical
  obtain ⟨φ, -, hφ, hp⟩ := h
  intro A B C hAB hAC hBC hsep
  -- the vertices that can be reached from `A` without meeting `C`
  set A' : Finset V := {v | ∃ a ∈ A, ∃ w : G.Walk a v, ∀ c ∈ w.support, c ∉ C} with hA'
  have hmem (v : V) : v ∈ A' ↔ ∃ a ∈ A, ∃ w : G.Walk a v, ∀ c ∈ w.support, c ∉ C := by simp [hA']
  have hstep {u v : V} (hu : u ∈ A') (huv : G.Adj u v) (hv : v ∉ C) : v ∈ A' := by
    obtain ⟨a, ha, w, hw⟩ := (hmem u).1 hu
    refine (hmem v).2 ⟨a, ha, w.concat huv, fun c hc => ?_⟩
    rw [SimpleGraph.Walk.support_concat, List.mem_append, List.mem_singleton] at hc
    rcases hc with hc | rfl
    · exact hw c hc
    · exact hv
  refine condIndep_of_mul (A' := A')
    (f := fun x => ∏ K ∈ univ.filter (fun K : Finset V => G.IsClique (K : Set V) ∧ K ⊆ A' ∪ C), φ K x)
    (g := fun x => ∏ K ∈ univ.filter (fun K : Finset V => G.IsClique (K : Set V) ∧ ¬ K ⊆ A' ∪ C), φ K x) (fun x => ?_)
    (fun a ha => (hmem a).2 ⟨a, ha, .nil, fun c hc => ?_⟩) (disjoint_left.2 fun b hb hb' => ?_)
    (disjoint_left.2 fun c hc hc' => ?_) (fun x y hxy => ?_) (fun x y hxy => ?_)
  · rw [hp, ← prod_filter_mul_prod_filter_not _ (fun K : Finset V => K ⊆ A' ∪ C), filter_filter, filter_filter]
  · rw [SimpleGraph.Walk.support_nil, List.mem_singleton] at hc
    rw [hc]; exact disjoint_left.1 hAC ha
  · obtain ⟨a, ha, w, hw⟩ := (hmem b).1 hb'
    obtain ⟨c, hc, hc'⟩ := hsep a ha b hb w
    exact hw c hc hc'
  · obtain ⟨a, ha, w, hw⟩ := (hmem c).1 hc'
    exact hw c w.end_mem_support hc
  · refine prod_congr rfl fun K hK => hφ K x y fun v hv => hxy v ((mem_filter.1 hK).2.2 hv)
  · refine prod_congr rfl fun K hK => hφ K x y fun v hv => hxy v fun hvA => ?_
    obtain ⟨-, hK, hK'⟩ := mem_filter.1 hK
    refine hK' fun u hu => ?_
    by_contra hcon
    rw [mem_union, not_or] at hcon
    have huv : v ≠ u := by rintro rfl; exact hcon.1 hvA
    exact hcon.1 (hstep hvA (hK hv hu huv) hcon.2)

/-! ### The Markov properties -/

theorem localMarkov_of_globalMarkov {G : SimpleGraph V} [DecidableRel G.Adj] {p : (∀ v, S v) → ℝ}
    (h : GlobalMarkov G p) : LocalMarkov G p := by
  intro v
  refine h _ _ _ ?_ ?_ ?_ fun a ha b hb w => ?_
  · simp
  · simp
  · rw [disjoint_left]; simp
  · rw [mem_singleton] at ha; subst ha
    simp only [mem_filter, mem_univ, true_and] at hb ⊢
    cases w with
    | nil => exact absurd rfl hb.1
    | cons hadj w' => exact ⟨_, by simp, hadj⟩

/-- If `X_A` and `X_{B ∪ D}` are independent given `X_C`, then `X_A` and `X_B` are independent given `X_{C ∪ D}`. -/
theorem condIndep_weak_union {p : (∀ v, S v) → ℝ} (hp : ∀ x, 0 < p x) {A B C D : Finset V}
    (h : CondIndep p A (B ∪ D) C) (hABC : Disjoint (A ∪ C) (B ∪ D)) (hBD : Disjoint B D) : CondIndep p A B (C ∪ D) := by
  have hdec : CondIndep p A D C := by
    intro x
    -- sum the identity over the values of `X_B`
    have key (E : Finset V) (hE : Disjoint E B) :
        marg p E x = ∑ b : ∀ v : {v // v ∈ B}, S v, marg p (E ∪ B) fun v => if hv : v ∈ B then b ⟨v, hv⟩ else x v := by
      unfold marg
      rw [← sum_fiberwise (univ.filter fun y : ∀ v, S v => ∀ v ∈ E, y v = x v)
        (fun y => fun v : {v // v ∈ B} => y v)]
      refine sum_congr rfl fun b _ => ?_
      congr 1; ext y
      simp only [mem_filter, mem_univ, true_and, mem_union, funext_iff, Subtype.forall]
      constructor
      · rintro ⟨h1, h2⟩ v (hv | hv)
        · rw [dite_eq_right (disjoint_left.1 hE hv)]; exact h1 v hv
        · rw [dite_eq_left hv]; exact h2 v hv
      · intro h1
        refine ⟨fun v hv => ?_, fun v hv => ?_⟩
        · have := h1 v (.inl hv); rwa [dite_eq_right (disjoint_left.1 hE hv)] at this
        · have := h1 v (.inr hv); rwa [dite_eq_left hv] at this
    have hAB : Disjoint A B := (hABC.mono_left subset_union_left).mono_right subset_union_left
    have hCB : Disjoint C B := (hABC.mono_left subset_union_right).mono_right subset_union_left
    have h1 := key (A ∪ D ∪ C) (by
      rw [disjoint_union_left, disjoint_union_left]; exact ⟨⟨hAB, hBD.symm⟩, hCB⟩)
    have h2 := key (D ∪ C) (by rw [disjoint_union_left]; exact ⟨hBD.symm, hCB⟩)
    rw [h1, h2, sum_mul, mul_sum]
    refine sum_congr rfl fun b _ => ?_
    have h3 := h fun v => if hv : v ∈ B then b ⟨v, hv⟩ else x v
    rw [show A ∪ (B ∪ D) ∪ C = A ∪ D ∪ C ∪ B by ext; simp; tauto, show B ∪ D ∪ C = D ∪ C ∪ B by ext; simp; tauto] at h3
    rw [marg_congr p (A := C) (x := x) (y := fun v => if hv : v ∈ B then b ⟨v, hv⟩ else x v)
        fun v hv => by rw [dite_eq_right (disjoint_left.1 hCB hv)],
      marg_congr p (A := A ∪ C) (x := x) (y := fun v => if hv : v ∈ B then b ⟨v, hv⟩ else x v)
        fun v hv => by
          rw [dite_eq_right]; rcases mem_union.1 hv with hv | hv
          · exact disjoint_left.1 hAB hv
          · exact disjoint_left.1 hCB hv]
    exact h3
  intro x
  have h1 := h x
  have h2 := hdec x
  rw [show A ∪ B ∪ (C ∪ D) = A ∪ (B ∪ D) ∪ C by ext; simp; tauto, show A ∪ (C ∪ D) = A ∪ D ∪ C by ext; simp; tauto,
    show B ∪ (C ∪ D) = B ∪ D ∪ C by ext; simp; tauto, show C ∪ D = D ∪ C from union_comm _ _]
  have hC := marg_pos hp C x
  refine mul_right_cancel₀ hC.ne' ?_
  linear_combination marg p (D ∪ C) x * h1 - marg p (B ∪ D ∪ C) x * h2

theorem pairwiseMarkov_of_localMarkov {G : SimpleGraph V} [DecidableRel G.Adj] {p : (∀ v, S v) → ℝ}
    (hp : ∀ x, 0 < p x) (h : LocalMarkov G p) : PairwiseMarkov G p := by
  intro u v huv hadj
  have hN : ({w | w ≠ u ∧ ¬ G.Adj u w} : Finset V) = {v} ∪ ({w | w ≠ u ∧ w ≠ v ∧ ¬ G.Adj u w} : Finset V) := by
    ext w; simp only [mem_filter, mem_univ, true_and, mem_union, mem_singleton]
    by_cases hw : w = v
    · subst hw; simp [huv.symm, hadj]
    · simp [hw]
  have h1 := h u
  rw [hN] at h1
  have h2 := condIndep_weak_union hp h1 (by
    rw [disjoint_left]; intro w; simp only [mem_union, mem_singleton, mem_filter, mem_univ, true_and]
    rintro (rfl | h3) (rfl | h4)
    · exact huv rfl
    · exact h4.1 rfl
    · exact hadj h3
    · exact h4.2.2 h3) (by simp)
  convert h2 using 1
  ext w; simp only [mem_sdiff, mem_univ, true_and, mem_insert, mem_singleton, mem_union, mem_filter]
  constructor
  · intro h3; rw [not_or] at h3
    by_cases h4 : G.Adj u w
    · exact .inl h4
    · exact .inr ⟨h3.1, h3.2, h4⟩
  · rintro (h3 | h3)
    · rintro (rfl | rfl)
      · exact G.irrefl h3
      · exact hadj h3
    · exact not_or.2 ⟨h3.1, h3.2.1⟩

/-! ### Möbius inversion -/

/-- The Möbius transform `∑_{B ⊆ A} (-1)^{|A| + |B|} h(B)`. -/
def moebius (h : Finset V → ℝ) (A : Finset V) : ℝ := ∑ B ∈ A.powerset, (-1) ^ (#A + #B) * h B

theorem moebius_insert (h : Finset V → ℝ) {a : V} {A : Finset V} (ha : a ∉ A) :
    moebius h (insert a A) = moebius (fun B => h (insert a B) - h B) A := by
  unfold moebius
  rw [sum_powerset_insert ha, ← sum_add_distrib]
  refine sum_congr rfl fun B hB => ?_
  have haB : a ∉ B := fun h1 => ha (mem_powerset.1 hB h1)
  rw [card_insert_of_notMem ha, card_insert_of_notMem haB]; ring

theorem moebius_sub (h g : Finset V → ℝ) (A : Finset V) :
    moebius (fun B => h B - g B) A = moebius h A - moebius g A := by
  simp only [moebius, mul_sub, sum_sub_distrib]

theorem sum_moebius (h : Finset V → ℝ) (s : Finset V) : ∑ A ∈ s.powerset, moebius h A = h s := by
  induction s using Finset.induction_on generalizing h with
  | empty => simp [moebius]
  | insert a s ha ih =>
    rw [sum_powerset_insert ha, ← sum_add_distrib]
    rw [← ih fun B => h (insert a B)]
    refine sum_congr rfl fun A hA => ?_
    rw [moebius_insert h fun h1 => ha (mem_powerset.1 hA h1), moebius_sub]; ring

theorem moebius_eq_zero (h : Finset V → ℝ) {u v : V} {K : Finset V} (huv : u ≠ v) (hu : u ∈ K) (hv : v ∈ K)
    (hh : ∀ B, u ∉ B → v ∉ B → h (insert u (insert v B)) + h B = h (insert u B) + h (insert v B)) :
    moebius h K = 0 := by
  have hK : K = insert u (insert v ((K.erase u).erase v)) := by
    rw [insert_erase (mem_erase.2 ⟨huv.symm, hv⟩), insert_erase hu]
  rw [hK, moebius_insert _ (by simp [huv]), moebius_insert _ (by simp)]
  refine sum_eq_zero fun B hB => ?_
  have h1 := mem_powerset.1 hB
  have h2 : u ∉ B := fun h3 => by have := h1 h3; simp at this
  have h3 : v ∉ B := fun h3 => by have := h1 h3; simp at this
  have := hh B h2 h3
  change _ * (h (insert u (insert v B)) - h (insert v B) - (h (insert u B) - h B)) = 0
  rw [show h (insert u (insert v B)) - h (insert v B) - (h (insert u B) - h B) = 0 by linarith, mul_zero]

theorem factorizes_of_pairwiseMarkov (o : ∀ v, S v) {G : SimpleGraph V} [DecidableRel G.Adj]
    {p : (∀ v, S v) → ℝ} (hp : ∀ x, 0 < p x) (h : PairwiseMarkov G p) : Factorizes G p := by
  classical
  let H : (∀ v, S v) → Finset V → ℝ := fun x B => Real.log (p (B.piecewise x o))
  refine ⟨fun K x => Real.exp (moebius (H x) K), fun K x => Real.exp_pos _, fun K x y hxy => ?_, fun x => ?_⟩
  · refine congrArg _ (sum_congr rfl fun B hB => ?_)
    have : B.piecewise x o = B.piecewise y o := by
      ext v; by_cases hv : v ∈ B
      · rw [piecewise_eq_of_mem _ _ _ hv, piecewise_eq_of_mem _ _ _ hv, hxy v (mem_powerset.1 hB hv)]
      · rw [piecewise_eq_of_notMem _ _ _ hv, piecewise_eq_of_notMem _ _ _ hv]
    simp only [H, this]
  · rw [← Real.exp_sum]
    have h1 : ∑ K ∈ univ.filter (fun K : Finset V => G.IsClique (K : Set V)), moebius (H x) K = ∑ K : Finset V, moebius (H x) K := by
      refine sum_subset (filter_subset _ _) fun K _ hK => ?_
      simp only [mem_filter, mem_univ, true_and] at hK
      rw [SimpleGraph.isClique_iff, Set.Pairwise] at hK
      push Not at hK
      obtain ⟨u, hu, v, hv, huv, hadj⟩ := hK
      refine moebius_eq_zero _ huv hu hv fun B hB hB' => ?_
      have hci := h u v huv hadj
      have huniv : ({u} ∪ {v} ∪ (univ \ {u, v}) : Finset V) = univ := by
        ext w; simp only [mem_union, mem_singleton, mem_sdiff, mem_univ, true_and, mem_insert, iff_true]; tauto
      -- the four configurations
      set x₁ := (insert u (insert v B)).piecewise x o with hx₁
      set x₂ := B.piecewise x o with hx₂
      set x₃ := (insert u B).piecewise x o with hx₃
      set x₄ := (insert v B).piecewise x o with hx₄
      have ew {w : V} (h1 : w ≠ u) (h2 : w ≠ v) : x₁ w = x₂ w ∧ x₃ w = x₂ w ∧ x₄ w = x₂ w := by
        simp [hx₁, hx₂, hx₃, hx₄, Finset.piecewise, h1, h2]
      have eu : x₁ u = x₃ u ∧ x₂ u = x₄ u := by simp [hx₁, hx₂, hx₃, hx₄, Finset.piecewise, huv, hB]
      have ev : x₁ v = x₄ v ∧ x₂ v = x₃ v := by simp [hx₁, hx₂, hx₃, hx₄, Finset.piecewise, huv.symm, hB']
      have c₁ := hci x₁
      have c₂ := hci x₂
      have c₃ := hci x₃
      have c₄ := hci x₄
      simp only [huniv, marg_univ] at c₁ c₂ c₃ c₄
      have hw {w : V} (hw : w ∈ (univ \ {u, v} : Finset V)) : w ≠ u ∧ w ≠ v := by simpa using hw
      have m₁ : marg p (univ \ {u, v}) x₁ = marg p (univ \ {u, v}) x₂ :=
        marg_congr p fun w h => (ew (hw h).1 (hw h).2).1
      have m₃ : marg p (univ \ {u, v}) x₃ = marg p (univ \ {u, v}) x₂ :=
        marg_congr p fun w h => (ew (hw h).1 (hw h).2).2.1
      have m₄ : marg p (univ \ {u, v}) x₄ = marg p (univ \ {u, v}) x₂ :=
        marg_congr p fun w h => (ew (hw h).1 (hw h).2).2.2
      have a₁ : marg p ({u} ∪ (univ \ {u, v})) x₁ = marg p ({u} ∪ (univ \ {u, v})) x₃ :=
        marg_congr p fun w h => by
          rcases mem_union.1 h with h | h
          · rw [mem_singleton.1 h]; exact eu.1
          · rw [(ew (hw h).1 (hw h).2).1, (ew (hw h).1 (hw h).2).2.1]
      have a₂ : marg p ({u} ∪ (univ \ {u, v})) x₂ = marg p ({u} ∪ (univ \ {u, v})) x₄ :=
        marg_congr p fun w h => by
          rcases mem_union.1 h with h | h
          · rw [mem_singleton.1 h]; exact eu.2
          · rw [(ew (hw h).1 (hw h).2).2.2]
      have b₁ : marg p ({v} ∪ (univ \ {u, v})) x₁ = marg p ({v} ∪ (univ \ {u, v})) x₄ :=
        marg_congr p fun w h => by
          rcases mem_union.1 h with h | h
          · rw [mem_singleton.1 h]; exact ev.1
          · rw [(ew (hw h).1 (hw h).2).1, (ew (hw h).1 (hw h).2).2.2]
      have b₂ : marg p ({v} ∪ (univ \ {u, v})) x₂ = marg p ({v} ∪ (univ \ {u, v})) x₃ :=
        marg_congr p fun w h => by
          rcases mem_union.1 h with h | h
          · rw [mem_singleton.1 h]; exact ev.2
          · rw [(ew (hw h).1 (hw h).2).2.1]
      have hM := marg_pos hp (univ \ {u, v}) x₂
      rw [m₁, a₁, b₁] at c₁; rw [a₂, b₂] at c₂; rw [m₃] at c₃; rw [m₄] at c₄
      have hprod : p x₁ * p x₂ = p x₃ * p x₄ := by
        refine mul_right_cancel₀ (pow_pos hM 2).ne' ?_
        calc p x₁ * p x₂ * marg p (univ \ {u, v}) x₂ ^ 2
            = (p x₁ * marg p (univ \ {u, v}) x₂) * (p x₂ * marg p (univ \ {u, v}) x₂) := by ring
          _ = (p x₃ * marg p (univ \ {u, v}) x₂) * (p x₄ * marg p (univ \ {u, v}) x₂) := by rw [c₁, c₂, c₃, c₄]; ring
          _ = _ := by ring
      change Real.log (p x₁) + Real.log (p x₂) = Real.log (p x₃) + Real.log (p x₄)
      rw [← Real.log_mul (hp _).ne' (hp _).ne', ← Real.log_mul (hp _).ne' (hp _).ne', hprod]
    have h2 := sum_moebius (H x) univ
    rw [powerset_univ] at h2
    rw [h1, h2]
    simp only [H, piecewise_univ]
    exact (Real.exp_log (hp x)).symm

/-- Q5645731, **Hammersley–Clifford theorem**: let `X = (X_v)` be random variables at the vertices of a finite graph `G`,
with values in finite sets, and let their joint probability mass function `p` be strictly positive. The following
conditions are equivalent: `p` is a product of positive functions of the variables in the cliques of `G` (`X` is a Gibbs
random field); `X` has the global Markov property; it has the local Markov property; it has the pairwise Markov
property. -/
theorem hammersley_clifford (G : SimpleGraph V) [DecidableRel G.Adj] (p : (∀ v, S v) → ℝ)
    (hp : ∀ x, 0 < p x) (hp1 : ∑ x, p x = 1) :
    List.TFAE [Factorizes G p, GlobalMarkov G p, LocalMarkov G p, PairwiseMarkov G p] := by
  obtain ⟨o⟩ : Nonempty (∀ v, S v) := by
    by_contra h
    rw [not_nonempty_iff] at h
    simp at hp1
  tfae_have 1 → 2 := globalMarkov_of_factorizes
  tfae_have 2 → 3 := localMarkov_of_globalMarkov
  tfae_have 3 → 4 := pairwiseMarkov_of_localMarkov hp
  tfae_have 4 → 1 := factorizes_of_pairwiseMarkov o hp
  tfae_finish

end Thousand.HammersleyClifford
