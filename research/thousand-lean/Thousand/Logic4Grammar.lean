import Mathlib.Computability.ContextFreeGrammar
import Mathlib.Computability.MyhillNerode
import Mathlib.Data.List.Infix
import Mathlib.Tactic

/-! # Derivations of context-free grammars and the representation theorem of Chomsky and Schützenberger -/

namespace Thousand.Logic4Grammar

universe u

variable {T : Type u}

/-- The word `w` arises from the list `s` of symbols: every non-terminal symbol is replaced by a word that arises from the output of one of its rules. -/
inductive Der (g : ContextFreeGrammar T) : List (Symbol T g.NT) → List T → Prop
  | nil : Der g [] []
  | terminal (c : T) {s w} (h : Der g s w) : Der g (.terminal c :: s) (c :: w)
  | rule (r : ContextFreeRule T g.NT) (hr : r ∈ g.rules) {s u v} (h₁ : Der g r.output u) (h₂ : Der g s v) : Der g (.nonterminal r.input :: s) (u ++ v)

variable {g : ContextFreeGrammar T}

theorem Der.append {s t : List (Symbol T g.NT)} {u v : List T} (h : Der g s u) (h' : Der g t v) : Der g (s ++ t) (u ++ v) := by
  induction h with
  | nil => exact h'
  | terminal c _ ih => exact .terminal c ih
  | rule r hr h₁ _ _ ih => rw [List.cons_append, List.append_assoc]; exact .rule r hr h₁ ih

theorem Der.split {s t : List (Symbol T g.NT)} {w : List T} (h : Der g (s ++ t) w) : ∃ u v, w = u ++ v ∧ Der g s u ∧ Der g t v := by
  induction s generalizing w with
  | nil => exact ⟨[], w, rfl, .nil, h⟩
  | cons x s ih =>
    cases h with
    | terminal c h => obtain ⟨u, v, rfl, h1, h2⟩ := ih h; exact ⟨c :: u, v, rfl, .terminal c h1, h2⟩
    | rule r hr h₁ h =>
      obtain ⟨u, v, rfl, h1, h2⟩ := ih h
      exact ⟨_, v, (List.append_assoc _ _ _).symm, .rule r hr h₁ h1, h2⟩

theorem der_terminals (w : List T) : Der g (w.map .terminal) w := by
  induction w with
  | nil => exact .nil
  | cons c w ih => exact .terminal c ih

theorem derives_of_der {s : List (Symbol T g.NT)} {w : List T} (h : Der g s w) : g.Derives s (w.map .terminal) := by
  induction h with
  | nil => exact .refl _
  | terminal c _ ih => exact ih.append_left [.terminal c]
  | @rule r hr s u v _ _ ih₁ ih₂ =>
    have h1 : g.Produces (.nonterminal r.input :: s) (r.output ++ s) := ⟨r, hr, .head s⟩
    refine h1.trans_derives ?_
    rw [List.map_append]
    exact (ih₁.append_right s).trans (ih₂.append_left _)

theorem der_iff {s : List (Symbol T g.NT)} {w : List T} : g.Derives s (w.map .terminal) ↔ Der g s w := by
  refine ⟨fun h => ?_, derives_of_der⟩
  induction h using Relation.ReflTransGen.head_induction_on with
  | refl => exact der_terminals w
  | head h _ ih =>
    obtain ⟨r, hr, h⟩ := h
    obtain ⟨p, q, rfl, rfl⟩ := h.exists_parts
    obtain ⟨u, v, rfl, h1, h2⟩ := ih.split
    obtain ⟨u, u', rfl, h1, h3⟩ := h1.split
    refine Der.append (h1.append ?_) h2
    have := Der.rule r hr h3 .nil
    rwa [List.append_nil] at this

theorem mem_language {w : List T} : w ∈ g.language ↔ Der g [.nonterminal g.initial] w := der_iff

/-- The words that belong to a list of symbols if every non-terminal symbol stands for a language. -/
def sem {N : Type*} (S : N → Set (List T)) : List (Symbol T N) → Set (List T)
  | [] => {[]}
  | .terminal c :: s => {w | ∃ v ∈ sem S s, w = c :: v}
  | .nonterminal A :: s => {w | ∃ u ∈ S A, ∃ v ∈ sem S s, w = u ++ v}

theorem Der.sound (S : g.NT → Set (List T)) (hS : ∀ r ∈ g.rules, sem S r.output ⊆ S r.input) {s : List (Symbol T g.NT)} {w : List T}
    (h : Der g s w) : w ∈ sem S s := by
  induction h with
  | nil => rfl
  | terminal c _ ih => exact ⟨_, ih, rfl⟩
  | rule r hr _ _ ih₁ ih₂ => exact ⟨_, hS r hr ih₁, _, ih₂, rfl⟩

/-! ### The Dyck languages -/

/-- The Dyck language: the correctly matched words in the brackets of the kinds `B`; `(b, true)` is the opening and `(b, false)` the closing
bracket of the kind `b`. -/
inductive Dyck {B : Type*} : List (B × Bool) → Prop
  | nil : Dyck []
  | cons (b : B) {u v : List (B × Bool)} (hu : Dyck u) (hv : Dyck v) : Dyck ((b, true) :: u ++ (b, false) :: v)

/-- A deterministic automaton with finitely many reachable states accepts a regular language. -/
theorem regular_of_closed {α σ : Type*} (M : DFA α σ) (F : Set σ) (hF : F.Finite) (h0 : M.start ∈ F) (h1 : ∀ s ∈ F, ∀ a, M.step s a ∈ F) :
    M.accepts.IsRegular := by
  refine Language.IsRegular.of_finite_range_leftQuotient ((hF.image M.acceptsFrom).subset ?_)
  rintro _ ⟨x, rfl⟩
  refine ⟨M.eval x, ?_, (Language.leftQuotient_accepts_apply M x).symm⟩
  induction x using List.reverseRecOn with
  | nil => exact h0
  | append_singleton x a ih => rw [DFA.eval_append_singleton]; exact h1 _ ih a

/-! ### A context-free language comes from a Dyck language -/

section forward

variable (g)

/-- The suffixes of the right sides of the rules and of the initial symbol. -/
def Suf : Set (List (Symbol T g.NT)) := {s | s <:+ [.nonterminal g.initial] ∨ ∃ r ∈ g.rules, s <:+ r.output}

theorem finite_suf : (Suf g).Finite := by
  have h (l : List (Symbol T g.NT)) : {s | s <:+ l}.Finite := (List.finite_toSet l.tails).subset fun s hs => (List.mem_tails _ _).2 hs
  have : Suf g = {s | s <:+ [.nonterminal g.initial]} ∪ ⋃ r ∈ g.rules, {s | s <:+ r.output} := by ext; simp [Suf]
  rw [this]
  exact (h _).union (Set.Finite.biUnion g.rules.finite_toSet fun r _ => h _)

/-- The symbol `x` can be replaced by `o`; terminal symbols are replaced by nothing. -/
def Repl (x : Symbol T g.NT) (o : List (Symbol T g.NT)) : Prop := (∃ c, x = .terminal c ∧ o = []) ∨ ∃ r ∈ g.rules, x = .nonterminal r.input ∧ o = r.output

/-- The kinds of brackets: a symbol `x`, the list `s` of symbols behind it and a replacement `o`. -/
def Br : Type u := {b : Symbol T g.NT × List (Symbol T g.NT) × List (Symbol T g.NT) // b.1 :: b.2.1 ∈ Suf g ∧ Repl g b.1 b.2.2}

instance : Finite (Br g) := by
  have h1 : ({[]} ∪ (fun r : ContextFreeRule T g.NT => r.output) '' (g.rules : Set _)).Finite := (Set.finite_singleton _).union (g.rules.finite_toSet.image _)
  have h3 : {b : Symbol T g.NT × List (Symbol T g.NT) × List (Symbol T g.NT) | b.1 :: b.2.1 ∈ Suf g ∧ Repl g b.1 b.2.2}.Finite := by
   refine (((finite_suf g).prod h1).preimage (f := fun b : Symbol T g.NT × List (Symbol T g.NT) × List (Symbol T g.NT) =>
    (b.1 :: b.2.1, b.2.2)) ?_).subset ?_
   · rintro ⟨x, s, o⟩ _ ⟨x', s', o'⟩ _ h
     simp only [Prod.mk.injEq, List.cons.injEq] at h ⊢; tauto
   · rintro ⟨x, s, o⟩ ⟨h1, h2⟩
     refine ⟨h1, ?_⟩
     rcases h2 with ⟨c, -, h⟩ | ⟨r, hr, -, h⟩
     · exact .inl h
     · exact .inr ⟨r, hr, h.symm⟩
  exact h3.to_subtype

/-- The automaton whose state is the list of the symbols that still have to be treated in the current rule. -/
noncomputable def aut : DFA (Br g × Bool) (Option (List (Symbol T g.NT))) := open Classical in
  { step := fun q a => if a.2 then (if q = some (a.1.1.1 :: a.1.1.2.1) then some a.1.1.2.2 else none)
      else if q = some [] then some a.1.1.2.1 else none
    start := some [.nonterminal g.initial]
    accept := {some []} }

theorem regular_aut : (aut g).accepts.IsRegular := by
  refine regular_of_closed _ ({none, some [.nonterminal g.initial]} ∪ (Set.range fun b : Br g => some b.1.2.2) ∪ Set.range fun b : Br g => some b.1.2.1)
    (((Set.toFinite _).union (Set.finite_range _)).union (Set.finite_range _)) (.inl (.inl (.inr (Set.mem_singleton _)))) ?_
  rintro s - ⟨b, c⟩
  simp only [aut]
  split_ifs
  · exact .inl (.inr ⟨b, rfl⟩)
  · exact .inl (.inl (.inl rfl))
  · exact .inr ⟨b, rfl⟩
  · exact .inl (.inl (.inl rfl))

/-- The homomorphism: an opening bracket of a terminal symbol gives this symbol, all other brackets disappear. -/
def hom (a : Br g × Bool) : List T := match a with
  | (⟨(.terminal c, _), _⟩, true) => [c]
  | _ => []

theorem eval_none (u : List (Br g × Bool)) : (aut g).evalFrom none u = none := by
  induction u with
  | nil => rfl
  | cons a u ih =>
    rw [DFA.evalFrom_cons]
    have : (aut g).step none a = none := by simp [aut]
    rw [this, ih]

theorem step_open (q) (b : Br g) : (aut g).step (some q) (b, true) = some b.1.2.2 ∧ q = b.1.1 :: b.1.2.1 ∨ (aut g).step (some q) (b, true) = none := by
  by_cases h : q = b.1.1 :: b.1.2.1
  · left; simp [aut, h]
  · right; simp [aut, h]

theorem step_close (q) (b : Br g) : (aut g).step (some q) (b, false) = some b.1.2.1 ∧ q = [] ∨ (aut g).step (some q) (b, false) = none := by
  by_cases h : q = []
  · left; simp [aut, h]
  · right; simp [aut, h]

theorem der_bracket (b : Br g) {u v : List T} {p} (hu : Der g b.1.2.2 u) (hv : Der g p v) :
    Der g (b.1.1 :: p) (hom g (b, true) ++ u ++ (hom g (b, false) ++ v)) := by
  obtain ⟨⟨x, s, o⟩, hb, hr⟩ := b
  rcases hr with ⟨c, hx, ho⟩ | ⟨r, hr, hx, ho⟩
  · simp only at hx ho hu
    subst hx ho
    cases hu
    exact .terminal c hv
  · simp only at hx ho hu
    subst hx ho
    exact .rule r hr hu hv

theorem sound {u : List (Br g × Bool)} (hu : Dyck u) : ∀ s s', (aut g).evalFrom (some s) u = some s' → ∃ p, s = p ++ s' ∧ Der g p (u.flatMap (hom g)) := by
  induction hu with
  | nil => intro s s' h; exact ⟨[], by simpa using h, .nil⟩
  | @cons b u v _ _ ihu ihv =>
    intro s s' h
    rw [DFA.evalFrom_of_append, DFA.evalFrom_cons, DFA.evalFrom_cons] at h
    rcases step_open g s b with ⟨h1, rfl⟩ | h1
    · rw [h1] at h
      cases h2 : (aut g).evalFrom (some b.1.2.2) u with
      | none => rw [h2, show (aut g).step none (b, false) = none by simp [aut], eval_none] at h; exact absurd h (by simp)
      | some q =>
        rw [h2] at h
        rcases step_close g q b with ⟨h3, rfl⟩ | h3
        · rw [h3] at h
          obtain ⟨p, hp, hd⟩ := ihu _ _ h2
          rw [List.append_nil] at hp; subst hp
          obtain ⟨p', hp', hd'⟩ := ihv _ _ h
          refine ⟨b.1.1 :: p', by rw [hp']; rfl, ?_⟩
          rw [List.flatMap_append, List.flatMap_cons, List.flatMap_cons]
          exact der_bracket g b hd hd'
        · rw [h3, eval_none] at h; exact absurd h (by simp)
    · rw [h1, eval_none, show (aut g).step none (b, false) = none by simp [aut], eval_none] at h; exact absurd h (by simp)

theorem suf_of_cons {x} {s : List (Symbol T g.NT)} (h : x :: s ∈ Suf g) : s ∈ Suf g := by
  rcases h with h | ⟨r, hr, h⟩
  · exact .inl ((List.suffix_cons x s).trans h)
  · exact .inr ⟨r, hr, (List.suffix_cons x s).trans h⟩

theorem complete {p : List (Symbol T g.NT)} {w : List T} (h : Der g p w) :
    ∀ s, p ++ s ∈ Suf g → ∃ u : List (Br g × Bool), Dyck u ∧ (aut g).evalFrom (some (p ++ s)) u = some s ∧ u.flatMap (hom g) = w := by
  have key (b : Br g) (u v) (s) (h1 : (aut g).evalFrom (some b.1.2.2) u = some []) (h2 : (aut g).evalFrom (some b.1.2.1) v = some s) :
      (aut g).evalFrom (some (b.1.1 :: b.1.2.1)) ((b, true) :: u ++ (b, false) :: v) = some s := by
    rw [DFA.evalFrom_of_append, DFA.evalFrom_cons, DFA.evalFrom_cons, show (aut g).step (some (b.1.1 :: b.1.2.1)) (b, true) = some b.1.2.2 by simp [aut], h1,
      show (aut g).step (some []) (b, false) = some b.1.2.1 by simp [aut], h2]
  induction h with
  | nil => intro s _; exact ⟨[], .nil, rfl, rfl⟩
  | @terminal c p w _ ih =>
    intro s hs
    obtain ⟨v, hv, hv', rfl⟩ := ih s (suf_of_cons g hs)
    let b : Br g := ⟨(.terminal c, p ++ s, []), hs, .inl ⟨c, rfl, rfl⟩⟩
    exact ⟨_, .cons b .nil hv, key b [] v s rfl hv', rfl⟩
  | @rule r hr p u v _ _ ih₁ ih₂ =>
    intro s hs
    obtain ⟨u', hu, hu', rfl⟩ := ih₁ [] (by rw [List.append_nil]; exact .inr ⟨r, hr, List.suffix_rfl⟩)
    rw [List.append_nil] at hu'
    obtain ⟨v', hv, hv', rfl⟩ := ih₂ s (suf_of_cons g hs)
    let b : Br g := ⟨(.nonterminal r.input, p ++ s, r.output), hs, .inr ⟨r, hr, rfl, rfl⟩⟩
    refine ⟨_, .cons b hu hv, key b u' v' s hu' hv', ?_⟩
    rw [List.flatMap_append, List.flatMap_cons, List.flatMap_cons]; rfl

theorem language_eq : g.language = {w | ∃ u : List (Br g × Bool), Dyck u ∧ u ∈ (aut g).accepts ∧ u.flatMap (hom g) = w} := by
  refine Set.ext fun w => (mem_language).trans ⟨fun h => ?_, ?_⟩
  · obtain ⟨u, hu, hu', rfl⟩ := complete g h [] (.inl List.suffix_rfl)
    exact ⟨u, hu, hu', rfl⟩
  · rintro ⟨u, hu, hu', rfl⟩
    obtain ⟨p, hp, hd⟩ := sound g hu [.nonterminal g.initial] [] hu'
    rw [List.append_nil] at hp; rwa [hp]

end forward

/-! ### The image of a Dyck language cut with a regular language is context-free -/

section backward

variable {B : Type u} {σ : Type} (M : DFA (B × Bool) σ) (f : B × Bool → List T)

/-- The rules of the grammar whose symbol `some (p, q)` stands for the matched words that lead from the state `p` to the state `q`. -/
def rules : Set (ContextFreeRule T (Option (σ × σ))) :=
  {r | (∃ q ∈ M.accept, r = ⟨none, [.nonterminal (some (M.start, q))]⟩) ∨ (∃ p, r = ⟨some (p, p), []⟩) ∨
    ∃ (b : B) (p q q' : σ), r = ⟨some (p, q), (f (b, true)).map .terminal ++ (.nonterminal (some (M.step p (b, true), q')) ::
      ((f (b, false)).map .terminal ++ [.nonterminal (some (M.step q' (b, false), q))]))⟩}

theorem finite_rules [Finite B] [Finite σ] : (rules M f).Finite := by
  have h1 : (Set.range fun q : σ => (⟨none, [.nonterminal (some (M.start, q))]⟩ : ContextFreeRule T (Option (σ × σ)))).Finite := Set.finite_range _
  have h2 : (Set.range fun p : σ => (⟨some (p, p), []⟩ : ContextFreeRule T (Option (σ × σ)))).Finite := Set.finite_range _
  have h3 : (Set.range fun x : B × σ × σ × σ => (⟨some (x.2.1, x.2.2.1), (f (x.1, true)).map .terminal ++ (.nonterminal (some (M.step x.2.1 (x.1, true), x.2.2.2)) ::
      ((f (x.1, false)).map .terminal ++ [.nonterminal (some (M.step x.2.2.2 (x.1, false), x.2.2.1))]))⟩ : ContextFreeRule T (Option (σ × σ)))).Finite := Set.finite_range _
  refine ((h1.union h2).union h3).subset ?_
  rintro r (⟨q, -, rfl⟩ | ⟨p, rfl⟩ | ⟨b, p, q, q', rfl⟩)
  · exact .inl (.inl ⟨q, rfl⟩)
  · exact .inl (.inr ⟨p, rfl⟩)
  · exact .inr ⟨(b, p, q, q'), rfl⟩

theorem sem_terminals {N : Type*} (S : N → Set (List T)) (l : List T) (s : List (Symbol T N)) (w : List T) :
    w ∈ sem S (l.map .terminal ++ s) ↔ ∃ v ∈ sem S s, w = l ++ v := by
  induction l generalizing w with
  | nil => simp
  | cons c l ih =>
    rw [List.map_cons, List.cons_append]
    constructor
    · rintro ⟨v, hv, rfl⟩
      obtain ⟨v, hv', rfl⟩ := (ih v).1 hv
      exact ⟨v, hv', rfl⟩
    · rintro ⟨v, hv, rfl⟩
      exact ⟨l ++ v, (ih _).2 ⟨v, hv, rfl⟩, rfl⟩

theorem isContextFree [Finite B] [Finite σ] :
    Language.IsContextFree ({w | ∃ u : List (B × Bool), Dyck u ∧ u ∈ M.accepts ∧ u.flatMap f = w} : Language T) := by
  let g : ContextFreeGrammar T := ⟨Option (σ × σ), none, (finite_rules M f).toFinset⟩
  have hg (r) : r ∈ g.rules ↔ r ∈ rules M f := (finite_rules M f).mem_toFinset
  let S : Option (σ × σ) → Set (List T) := fun A => match A with
    | none => {w | ∃ u : List (B × Bool), Dyck u ∧ u ∈ M.accepts ∧ u.flatMap f = w}
    | some (p, q) => {w | ∃ u : List (B × Bool), Dyck u ∧ M.evalFrom p u = q ∧ u.flatMap f = w}
  have hS : ∀ r ∈ g.rules, sem S r.output ⊆ S r.input := by
    intro r hr w hw
    rcases (hg r).1 hr with ⟨q, hq, rfl⟩ | ⟨p, rfl⟩ | ⟨b, p, q, q', rfl⟩
    · obtain ⟨_, ⟨u, h1, h2, rfl⟩, _, rfl, rfl⟩ := hw
      exact ⟨u, h1, by rw [DFA.mem_accepts, DFA.eval, h2]; exact hq, (List.append_nil _).symm⟩
    · obtain rfl : w = [] := hw
      exact ⟨[], .nil, rfl, rfl⟩
    · obtain ⟨w, hw1, rfl⟩ := (sem_terminals S _ _ _).1 hw
      obtain ⟨_, ⟨u, h1, h2, rfl⟩, w, hw2, rfl⟩ := hw1
      obtain ⟨w, hw3, rfl⟩ := (sem_terminals S _ _ _).1 hw2
      obtain ⟨_, ⟨v, h3, h4, rfl⟩, _, rfl, rfl⟩ := hw3
      refine ⟨_, .cons b h1 h3, ?_, ?_⟩
      · rw [DFA.evalFrom_of_append, DFA.evalFrom_cons, DFA.evalFrom_cons, h2, h4]
      · simp [List.flatMap_append, List.flatMap_cons]
  have hD {u : List (B × Bool)} (hu : Dyck u) : ∀ p, Der g [.nonterminal (some (p, M.evalFrom p u))] (u.flatMap f) := by
    induction hu with
    | nil =>
      intro p
      exact Der.rule (g := g) ⟨some (p, p), []⟩ ((hg _).2 (.inr (.inl ⟨p, rfl⟩))) .nil .nil
    | @cons b u v _ _ ihu ihv =>
      intro p
      have h1 := Der.rule (g := g) _ ((hg _).2 (.inr (.inr ⟨b, p, M.evalFrom p ((b, true) :: u ++ (b, false) :: v), M.evalFrom (M.step p (b, true)) u, rfl⟩)))
        ((der_terminals (f (b, true))).append ((ihu (M.step p (b, true))).append ((der_terminals (f (b, false))).append
          (by have := ihv (M.step (M.evalFrom (M.step p (b, true)) u) (b, false))
              rwa [show M.evalFrom p ((b, true) :: u ++ (b, false) :: v) = M.evalFrom (M.step (M.evalFrom (M.step p (b, true)) u) (b, false)) v by
                rw [DFA.evalFrom_of_append, DFA.evalFrom_cons, DFA.evalFrom_cons]])))) .nil
      convert h1 using 1
      simp [List.flatMap_append, List.flatMap_cons]
  refine ⟨g, Set.ext fun w => mem_language.trans ⟨fun h => ?_, ?_⟩⟩
  · obtain ⟨u, hu, _, rfl, rfl⟩ := h.sound S hS
    rw [List.append_nil]; exact hu
  · rintro ⟨u, hu, hu', rfl⟩
    have := Der.rule (g := g) _ ((hg _).2 (.inl ⟨_, hu', rfl⟩)) (hD hu M.start) .nil
    rwa [List.append_nil] at this

end backward

/-- Q3527040, **Chomsky–Schützenberger representation theorem**: a language `L` over `T` is context-free iff there are a finite set `B` of kinds of
brackets, a regular language `R` over the brackets and a homomorphism `h` from the words in the brackets to the words over `T` (given by the
images `h a` of the brackets) such that `L` is the image under `h` of the intersection of the Dyck language with `R`. -/
theorem chomsky_schutzenberger (L : Language T) : L.IsContextFree ↔ ∃ (B : Type u) (_ : Finite B) (R : Language (B × Bool)) (h : B × Bool → List T),
    R.IsRegular ∧ L = {w | ∃ u : List (B × Bool), Dyck u ∧ u ∈ R ∧ u.flatMap h = w} := by
  constructor
  · rintro ⟨g, rfl⟩
    exact ⟨Br g, inferInstance, (aut g).accepts, hom g, regular_aut g, language_eq g⟩
  · rintro ⟨B, _, R, h, ⟨σ, _, M, rfl⟩, rfl⟩
    exact isContextFree M h

end Thousand.Logic4Grammar
