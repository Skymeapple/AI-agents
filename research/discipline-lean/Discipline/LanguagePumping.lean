import Mathlib

/-! # Pumping lemmas, and a language that is not context-free (82) -/

namespace Discipline.Pumping

open Language

variable {T : Type*}

/-! ### Regular languages -/

/-- Entry 82, **pumping lemma for regular languages**: for a regular language `L` there is a `p` such that
each word of `L` of length at least `p` splits as `x ++ y ++ z` with `y` not empty and `x ++ y` of length
at most `p`, where all words `x ++ y ^ n ++ z` are in `L`. -/
theorem regular_pumping {L : Language T} (hL : L.IsRegular) :
    ∃ p : ℕ, ∀ w ∈ L, p ≤ w.length → ∃ x y z : List T, w = x ++ y ++ z ∧ (x ++ y).length ≤ p ∧
      y ≠ [] ∧ ∀ n : ℕ, x ++ (List.replicate n y).flatten ++ z ∈ L := by
  obtain ⟨σ, _, M, rfl⟩ := hL
  refine ⟨Fintype.card σ, fun w hw hlen => ?_⟩
  obtain ⟨x, y, z, h1, h2, h3, h4⟩ := M.pumping_lemma hw hlen
  refine ⟨x, y, z, h1, by simpa using h2, h3, fun n => h4 ?_⟩
  refine Language.append_mem_mul (Language.append_mem_mul rfl ?_) rfl
  exact Language.join_mem_kstar fun u hu => (List.eq_of_mem_replicate hu)

/-! ### Derivation trees of a context-free grammar -/

/-- Derivation trees for a list of symbols: a terminal yields itself, and a nonterminal is expanded by a
rule. -/
inductive Tree (g : ContextFreeGrammar T) : List (Symbol T g.NT) → Type _
  | nil : Tree g []
  | terminal (a : T) {s : List (Symbol T g.NT)} (t : Tree g s) : Tree g (.terminal a :: s)
  | rule (r : ContextFreeRule T g.NT) (hr : r ∈ g.rules) {s : List (Symbol T g.NT)}
      (c : Tree g r.output) (t : Tree g s) : Tree g (.nonterminal r.input :: s)

namespace Tree

variable {g : ContextFreeGrammar T}

/-- The word at the leaves. -/
def yield : ∀ {s : List (Symbol T g.NT)}, Tree g s → List T
  | _, nil => []
  | _, terminal a t => a :: t.yield
  | _, rule _ _ c t => c.yield ++ t.yield

/-- The number of rule applications. -/
def size : ∀ {s : List (Symbol T g.NT)}, Tree g s → ℕ
  | _, nil => 0
  | _, terminal _ t => t.size
  | _, rule _ _ c t => 1 + c.size + t.size

/-- The nonterminal `B` is expanded somewhere in the tree. -/
def Occurs (B : g.NT) : ∀ {s : List (Symbol T g.NT)}, Tree g s → Prop
  | _, nil => False
  | _, terminal _ t => t.Occurs B
  | _, rule r _ c t => B = r.input ∨ c.Occurs B ∨ t.Occurs B

/-- No nonterminal is expanded again below itself. -/
def NoRepeat : ∀ {s : List (Symbol T g.NT)}, Tree g s → Prop
  | _, nil => True
  | _, terminal _ t => t.NoRepeat
  | _, rule r _ c t => ¬ c.Occurs r.input ∧ c.NoRepeat ∧ t.NoRepeat

theorem split (s₁ : List (Symbol T g.NT)) {s₂ : List (Symbol T g.NT)} (t : Tree g (s₁ ++ s₂)) :
    ∃ (t₁ : Tree g s₁) (t₂ : Tree g s₂), t.yield = t₁.yield ++ t₂.yield := by
  induction s₁ with
  | nil => exact ⟨nil, t, rfl⟩
  | cons x s₁ ih =>
    cases t with
    | terminal a t =>
      obtain ⟨t₁, t₂, h⟩ := ih t
      exact ⟨terminal a t₁, t₂, by simp [yield, h]⟩
    | rule r hr c t =>
      obtain ⟨t₁, t₂, h⟩ := ih t
      exact ⟨rule r hr c t₁, t₂, by simp [yield, h]⟩

theorem join {s₁ s₂ : List (Symbol T g.NT)} (t₁ : Tree g s₁) (t₂ : Tree g s₂) :
    ∃ t : Tree g (s₁ ++ s₂), t.yield = t₁.yield ++ t₂.yield ∧ t.size = t₁.size + t₂.size := by
  induction t₁ with
  | nil => exact ⟨t₂, rfl, by simp [size]⟩
  | terminal a t ih =>
    obtain ⟨t', h, h'⟩ := ih
    exact ⟨terminal a t', by simp [yield, h], h'⟩
  | rule r hr c t _ ih =>
    obtain ⟨t', h, h'⟩ := ih
    exact ⟨rule r hr c t', by simp [yield, h], by simp only [size]; omega⟩

theorem derives {s : List (Symbol T g.NT)} (t : Tree g s) :
    g.Derives s (t.yield.map Symbol.terminal) := by
  induction t with
  | nil => exact Relation.ReflTransGen.refl
  | terminal a t ih => exact ih.append_left [Symbol.terminal a]
  | @rule r hr s c t ih1 ih2 =>
    have h1 : g.Produces (.nonterminal r.input :: s) (r.output ++ s) := ⟨r, hr, .head s⟩
    rw [yield, List.map_append]
    exact (h1.single.trans (ih1.append_right s)).trans (ih2.append_left _)

theorem exists_of_derives {s : List (Symbol T g.NT)} {w : List T}
    (h : g.Derives s (w.map Symbol.terminal)) : ∃ t : Tree g s, t.yield = w := by
  induction h using Relation.ReflTransGen.head_induction_on with
  | refl =>
    induction w with
    | nil => exact ⟨nil, rfl⟩
    | cons a w ih => obtain ⟨t, h⟩ := ih; exact ⟨terminal a t, by simp [yield, h]⟩
  | head h _ ih =>
    obtain ⟨t, ht⟩ := ih
    obtain ⟨r, hr, h⟩ := h
    obtain ⟨p, q, rfl, rfl⟩ := h.exists_parts
    obtain ⟨t₁, t₂, h1⟩ := split _ t
    obtain ⟨t₃, t₄, h2⟩ := split _ t₁
    obtain ⟨t₅, h3, -⟩ := join t₃ (rule r hr t₄ nil)
    obtain ⟨t₆, h4, -⟩ := join t₅ t₂
    exact ⟨t₆, by rw [h4, h3, ← ht, h1, h2]; simp [yield]⟩

theorem mem_language_iff {w : List T} :
    w ∈ g.language ↔ ∃ t : Tree g [.nonterminal g.initial], t.yield = w :=
  ⟨fun h => exists_of_derives h, fun ⟨t, h⟩ => h ▸ t.derives⟩

/-- Without repetition on a path, the yield is short. -/
theorem length_yield_le [DecidableEq g.NT] {m : ℕ} (hm : 1 ≤ m) (hg : ∀ r ∈ g.rules, r.output.length ≤ m)
    {s : List (Symbol T g.NT)} (t : Tree g s) : ∀ N : Finset g.NT, (∀ B, t.Occurs B → B ∈ N) →
      t.NoRepeat → t.yield.length ≤ s.length * m ^ N.card := by
  induction t with
  | nil => simp [yield]
  | @terminal a s t ih =>
    intro N hN ht
    have := ih N hN ht
    have h1 : 1 ≤ m ^ N.card := Nat.one_le_pow _ _ hm
    simp only [yield, List.length_cons]
    nlinarith
  | @rule r hr s c t ihc iht =>
    intro N hN ht
    have h1 := iht N (fun B hB => hN B (.inr (.inr hB))) ht.2.2
    have hrN : r.input ∈ N := hN _ (.inl rfl)
    have h2 := ihc (N.erase r.input) (fun B hB => Finset.mem_erase.2
      ⟨fun e => ht.1 (e ▸ hB), hN B (.inr (.inl hB))⟩) ht.2.1
    have h3 : m ^ N.card = m * m ^ (N.erase r.input).card := by
      rw [← Finset.card_erase_add_one hrN, pow_succ']
    have h4 : r.output.length * m ^ (N.erase r.input).card ≤ m ^ N.card :=
      h3 ▸ Nat.mul_le_mul_right _ (hg r hr)
    simp only [yield, List.length_append, List.length_cons]
    nlinarith

/-- A subtree for an occurring nonterminal can be cut out and replaced. -/
theorem exists_subtree {B : g.NT} {s : List (Symbol T g.NT)} (t : Tree g s) (h : t.Occurs B) :
    ∃ (d : Tree g [.nonterminal B]) (v y : List T), t.yield = v ++ d.yield ++ y ∧ d.size ≤ t.size ∧
      ∀ d' : Tree g [.nonterminal B], ∃ t' : Tree g s, t'.yield = v ++ d'.yield ++ y ∧
        t'.size + d.size = t.size + d'.size := by
  induction t with
  | nil => exact h.elim
  | terminal a t ih =>
    obtain ⟨d, v, y, h1, hs, h2⟩ := ih h
    refine ⟨d, a :: v, y, by simp [yield, h1], hs, fun d' => ?_⟩
    obtain ⟨t', h3, h4⟩ := h2 d'
    exact ⟨terminal a t', by simp [yield, h3], h4⟩
  | rule r hr c t ihc iht =>
    by_cases hc : c.Occurs B
    · obtain ⟨d, v, y, h1, hs, h2⟩ := ihc hc
      refine ⟨d, v, y ++ t.yield, by simp [yield, h1], by simp only [size]; omega, fun d' => ?_⟩
      obtain ⟨c', h3, h4⟩ := h2 d'
      exact ⟨rule r hr c' t, by simp [yield, h3], by simp only [size]; omega⟩
    by_cases ht : t.Occurs B
    · obtain ⟨d, v, y, h1, hs, h2⟩ := iht ht
      refine ⟨d, c.yield ++ v, y, by simp [yield, h1], by simp only [size]; omega, fun d' => ?_⟩
      obtain ⟨t', h3, h4⟩ := h2 d'
      exact ⟨rule r hr c t', by simp [yield, h3], by simp only [size]; omega⟩
    obtain rfl : B = r.input := h.resolve_right (by tauto)
    refine ⟨rule r hr c nil, [], t.yield, by simp [yield], by simp [size], fun d' => ?_⟩
    obtain ⟨t', h1, h2⟩ := join d' t
    exact ⟨t', by simp [h1], by simp only [size]; omega⟩

/-- In a tree with a repetition there is a lowest one: a rule for `B` whose own subtree `c` contains `B`
and has no repetition. -/
theorem exists_repeat {s : List (Symbol T g.NT)} (t : Tree g s) (h : ¬ t.NoRepeat) :
    ∃ r ∈ g.rules, ∃ c : Tree g r.output, c.NoRepeat ∧ c.Occurs r.input ∧
      ∃ u z : List T, t.yield = u ++ c.yield ++ z ∧
        ∀ d : Tree g [.nonterminal r.input], ∃ t' : Tree g s, t'.yield = u ++ d.yield ++ z ∧
          t'.size + (1 + c.size) = t.size + d.size := by
  induction t with
  | nil => exact absurd trivial h
  | terminal a t ih =>
    obtain ⟨r, hr, c, h1, h2, u, z, h3, h4⟩ := ih h
    refine ⟨r, hr, c, h1, h2, a :: u, z, by simp [yield, h3], fun d => ?_⟩
    obtain ⟨t', h5, h6⟩ := h4 d
    exact ⟨terminal a t', by simp [yield, h5], h6⟩
  | rule r hr c t ihc iht =>
    by_cases hc : c.NoRepeat
    · by_cases ht : t.NoRepeat
      · have ho : c.Occurs r.input := by
          by_contra ho
          exact h ⟨ho, hc, ht⟩
        refine ⟨r, hr, c, hc, ho, [], t.yield, by simp [yield], fun d => ?_⟩
        obtain ⟨t', h1, h2⟩ := join d t
        exact ⟨t', by simp [h1], by simp only [size]; omega⟩
      · obtain ⟨r', hr', c', h1, h2, u, z, h3, h4⟩ := iht ht
        refine ⟨r', hr', c', h1, h2, c.yield ++ u, z, by simp [yield, h3], fun d => ?_⟩
        obtain ⟨t', h5, h6⟩ := h4 d
        exact ⟨rule r hr c t', by simp [yield, h5], by simp only [size]; omega⟩
    · obtain ⟨r', hr', c', h1, h2, u, z, h3, h4⟩ := ihc hc
      refine ⟨r', hr', c', h1, h2, u, z ++ t.yield, by simp [yield, h3], fun d => ?_⟩
      obtain ⟨t', h5, h6⟩ := h4 d
      exact ⟨rule r hr t' t, by simp [yield, h5], by simp only [size]; omega⟩

theorem Occurs.mem [DecidableEq g.NT] {B : g.NT} {s : List (Symbol T g.NT)} {t : Tree g s}
    (h : t.Occurs B) : B ∈ g.rules.image ContextFreeRule.input := by
  induction t with
  | nil => exact h.elim
  | terminal a t ih => exact ih h
  | rule r hr c t ihc iht =>
    rcases h with rfl | h | h
    exacts [Finset.mem_image_of_mem _ hr, ihc h, iht h]

end Tree

open Tree

/-- Entry 82, **pumping lemma for context-free languages**: for a context-free language `L` there is a `p`
such that each word of `L` of length at least `p` splits as `u ++ v ++ x ++ y ++ z` with `v ++ x ++ y` of
length at most `p` and `v ++ y` not empty, where all words `u ++ v ^ n ++ x ++ y ^ n ++ z` are in `L`. -/
theorem contextFree_pumping {L : Language T} (hL : L.IsContextFree) :
    ∃ p : ℕ, ∀ w ∈ L, p ≤ w.length → ∃ u v x y z : List T, w = u ++ v ++ x ++ y ++ z ∧
      (v ++ x ++ y).length ≤ p ∧ v ++ y ≠ [] ∧
      ∀ n : ℕ, u ++ (List.replicate n v).flatten ++ x ++ (List.replicate n y).flatten ++ z ∈ L := by
  classical
  obtain ⟨g, rfl⟩ := hL
  set m := max 1 (g.rules.sup fun r => r.output.length)
  set N := g.rules.image ContextFreeRule.input
  have hm : 1 ≤ m := le_max_left _ _
  have hg : ∀ r ∈ g.rules, r.output.length ≤ m := fun r hr =>
    (Finset.le_sup (f := fun r : ContextFreeRule T g.NT => r.output.length) hr).trans (le_max_right _ _)
  have hbound : ∀ {s : List (Symbol T g.NT)} (t : Tree g s), t.NoRepeat →
      t.yield.length ≤ s.length * m ^ N.card := fun t ht =>
    t.length_yield_le hm hg N (fun B hB => hB.mem) ht
  refine ⟨m * m ^ N.card + 1, fun w hw hlen => ?_⟩
  -- a smallest derivation tree of `w`
  have hex : ∃ k, ∃ t : Tree g [.nonterminal g.initial], t.yield = w ∧ t.size = k := by
    obtain ⟨t, ht⟩ := Tree.mem_language_iff.1 hw
    exact ⟨_, t, ht, rfl⟩
  obtain ⟨t, ht, hsize⟩ := Nat.find_spec hex
  have hmin : ∀ t' : Tree g [.nonterminal g.initial], t'.yield = w → t.size ≤ t'.size := fun t' ht' =>
    hsize ▸ Nat.find_min' hex ⟨t', ht', rfl⟩
  have hrep : ¬ t.NoRepeat := fun h => by
    have h1 := hbound t h
    rw [ht, List.length_singleton, one_mul] at h1
    have : m ^ N.card ≤ m * m ^ N.card := Nat.le_mul_of_pos_left _ hm
    omega
  obtain ⟨r, hr, c, hc, ho, u, z, h1, h2⟩ := t.exists_repeat hrep
  obtain ⟨d, v, y, h3, hdc, h4⟩ := c.exists_subtree ho
  have hpump : ∀ n : ℕ, ∃ e : Tree g [.nonterminal r.input],
      e.yield = (List.replicate n v).flatten ++ d.yield ++ (List.replicate n y).flatten := by
    intro n
    induction n with
    | zero => exact ⟨d, by simp⟩
    | succ n ih =>
      obtain ⟨e, he⟩ := ih
      obtain ⟨c', hc', -⟩ := h4 e
      refine ⟨rule r hr c' nil, ?_⟩
      rw [List.replicate_succ, List.replicate_succ' (a := y)]
      simp [yield, hc', he]
  refine ⟨u, v, d.yield, y, z, ?_, ?_, ?_, fun n => ?_⟩
  · rw [← ht, h1, h3]; simp
  · rw [← h3]
    have := hbound c hc
    have h5 := Nat.mul_le_mul_right (m ^ N.card) (hg r hr)
    omega
  · intro hnil
    obtain ⟨rfl, rfl⟩ := List.append_eq_nil_iff.1 hnil
    obtain ⟨t', h5, h6⟩ := h2 d
    have h7 := hmin t' (by rw [h5, ← ht, h1, h3]; simp)
    omega
  · obtain ⟨e, he⟩ := hpump n
    obtain ⟨t', h5, -⟩ := h2 e
    exact Tree.mem_language_iff.2 ⟨t', by rw [h5, he]; simp⟩

/-! ### The language `aⁿbⁿcⁿ` -/

/-- The language `{aⁿbⁿcⁿ | n ∈ ℕ}` over the alphabet `a = 0`, `b = 1`, `c = 2`. -/
def abc : Language (Fin 3) :=
  {w | ∃ n : ℕ, w = List.replicate n 0 ++ List.replicate n 1 ++ List.replicate n 2}

theorem count_abc (n : ℕ) (i : Fin 3) :
    (List.replicate n (0 : Fin 3) ++ List.replicate n 1 ++ List.replicate n 2).count i = n := by
  fin_cases i <;> simp [List.count_replicate]

/-- Entry 82, **`{aⁿbⁿcⁿ}` is not context-free**. -/
theorem abc_not_contextFree : ¬ abc.IsContextFree := by
  intro h
  obtain ⟨p, hp⟩ := contextFree_pumping h
  obtain ⟨u, v, x, y, z, hw, hlen, hne, hpump⟩ :=
    hp (List.replicate p 0 ++ List.replicate p 1 ++ List.replicate p 2) ⟨p, rfl⟩ (by simp)
  obtain ⟨k, hk⟩ := hpump 0
  have hcount : ∀ i : Fin 3, (v ++ y).count i + k = p := by
    intro i
    have h1 := congrArg (List.count i) hw
    have h2 := congrArg (List.count i) hk
    rw [count_abc] at h1 h2
    simp only [List.count_append, List.replicate_zero, List.flatten_nil, List.count_nil] at h1 h2 ⊢
    omega
  have hlt : k < p := by
    obtain ⟨i, hi⟩ := List.exists_mem_of_ne_nil _ hne
    have := List.count_pos_iff.2 hi
    have := hcount i
    omega
  have hmem : ∀ i : Fin 3, i ∈ v ++ x ++ y := by
    intro i
    have : i ∈ v ++ y := List.count_pos_iff.1 (by have := hcount i; omega)
    simp only [List.mem_append] at this ⊢
    tauto
  have hw' : List.replicate p 0 ++ List.replicate p 1 ++ List.replicate p 2 = u ++ (v ++ x ++ y) ++ z := by
    rw [hw]; simp
  have hpos : ∀ i : Fin 3, ∃ j < p, (List.replicate p (0 : Fin 3) ++ List.replicate p 1 ++
      List.replicate p 2)[u.length + j]? = some i := by
    intro i
    obtain ⟨j, hj, e⟩ := List.getElem_of_mem (hmem i)
    refine ⟨j, by omega, ?_⟩
    rw [hw', List.append_assoc u, List.getElem?_append_right (by omega), Nat.add_sub_cancel_left,
      List.getElem?_append_left hj, List.getElem?_eq_getElem hj, e]
  obtain ⟨j₀, -, h0⟩ := hpos 0
  obtain ⟨j₂, hj₂, h2⟩ := hpos 2
  have h0' : u.length + j₀ < p := by
    by_contra hcon
    simp only [List.getElem?_append, List.getElem?_replicate, List.length_append,
      List.length_replicate] at h0
    split_ifs at h0 <;> simp_all
  have h2' : 2 * p ≤ u.length + j₂ := by
    by_contra hcon
    simp only [List.getElem?_append, List.getElem?_replicate, List.length_append,
      List.length_replicate] at h2
    split_ifs at h2 <;> simp_all
    omega
  omega

end Discipline.Pumping
