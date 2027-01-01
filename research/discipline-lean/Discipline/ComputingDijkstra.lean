import Mathlib

/-! # Correctness of Dijkstra's algorithm (72)

Weights live in a linearly ordered commutative monoid whose least element is `0` and which has a
greatest element `⊤`, such as `ℕ∞` or `ℝ≥0∞`; `w u v = ⊤` means that there is no edge from `u` to `v`. -/

namespace Discipline.Dijkstra

open scoped ENNReal NNReal

variable {V W : Type*} [DecidableEq V] [LinearOrder W] [AddCommMonoid W] [IsOrderedAddMonoid W]
  [CanonicallyOrderedAdd W] [OrderTop W]

/-- `Walk w s v c`: there is a walk from `s` to `v` of total weight `c`. -/
inductive Walk {V W : Type*} [AddCommMonoid W] (w : V → V → W) (s : V) : V → W → Prop
  | refl : Walk w s s 0
  | step {u v : V} {c : W} : Walk w s u c → Walk w s v (c + w u v)

/-- Delete every occurrence of `u` from the list `Q`. -/
def remove (u : V) (Q : List V) : List V := Q.filter (· ≠ u)

theorem mem_remove {u x : V} {Q : List V} : x ∈ remove u Q ↔ x ∈ Q ∧ x ≠ u := by simp [remove]

theorem length_remove_lt {u : V} {Q : List V} (h : u ∈ Q) : (remove u Q).length < Q.length :=
  List.length_filter_lt_length_iff_exists.2 ⟨u, h, by simp⟩

/-- The main loop. `Q` lists the vertices that are not settled yet and `d` holds the tentative
distances. As long as `Q` is not empty, an unsettled vertex `u` with least tentative distance is
removed from `Q`, and the edges leaving `u` towards unsettled vertices are relaxed. -/
def loop (w : V → V → W) (Q : List V) (d : V → W) : V → W :=
  match h : Q.argmin d with
  | none => d
  | some u =>
    have := length_remove_lt (List.argmin_mem h)
    loop w (remove u Q) fun v => if v ∈ Q then min (d v) (d u + w u v) else d v
  termination_by Q.length

/-- Dijkstra's algorithm from the source `s`, on the graph with vertex list `vs`. -/
def dijkstra (w : V → V → W) (vs : List V) (s : V) : V → W :=
  loop w vs fun v => if v = s then 0 else ⊤

/-- The loop invariant. -/
structure Inv (w : V → V → W) (s : V) (Q : List V) (d : V → W) : Prop where
  source : d s = 0
  attained : ∀ v, d v = ⊤ ∨ Walk w s v (d v)
  relaxed : ∀ u, u ∉ Q → ∀ v, d v ≤ d u + w u v
  settled : ∀ u, u ∉ Q → ∀ v ∈ Q, d u ≤ d v

theorem Inv.step {w : V → V → W} {s : V} {Q : List V} {d : V → W} (h : Inv w s Q d) {u : V}
    (hu : u ∈ Q) (hmin : ∀ v ∈ Q, d u ≤ d v) :
    Inv w s (remove u Q) fun v => if v ∈ Q then min (d v) (d u + w u v) else d v := by
  have hle : ∀ v, (if v ∈ Q then min (d v) (d u + w u v) else d v) ≤ d v := fun v => by
    split_ifs
    exacts [min_le_left _ _, le_rfl]
  have hsame : ∀ x, x ∉ remove u Q →
      (if x ∈ Q then min (d x) (d u + w u x) else d x) = d x := fun x hx => by
    split_ifs with hxQ
    · obtain rfl : x = u := by by_contra hne; exact hx (mem_remove.2 ⟨hxQ, hne⟩)
      exact min_eq_left le_self_add
    · rfl
  refine ⟨?_, fun v => ?_, fun x hx v => ?_, fun x hx v hv => ?_⟩
  · exact le_antisymm ((hle s).trans h.source.le) zero_le
  · split_ifs
    · rcases min_choice (d v) (d u + w u v) with e | e <;> rw [e]
      · exact h.attained v
      · rcases h.attained u with ht | hw
        · left; rw [ht]; exact top_unique le_self_add
        · exact .inr (.step hw)
    · exact h.attained v
  · simp only [hsame x hx]
    by_cases hxQ : x ∈ Q
    · obtain rfl : x = u := by by_contra hne; exact hx (mem_remove.2 ⟨hxQ, hne⟩)
      split_ifs with hv
      · exact min_le_right _ _
      · exact (h.settled v hv x hu).trans le_self_add
    · exact (hle v).trans (h.relaxed x hxQ v)
  · simp only [hsame x hx]
    have hvQ : v ∈ Q := (mem_remove.1 hv).1
    have hxu : d x ≤ d u := by
      by_cases hxQ : x ∈ Q
      · obtain rfl : x = u := by by_contra hne; exact hx (mem_remove.2 ⟨hxQ, hne⟩)
        exact le_rfl
      · exact h.settled x hxQ u hu
    rw [if_pos hvQ]
    exact le_min (hxu.trans (hmin v hvQ)) (hxu.trans le_self_add)

theorem Inv.loop {w : V → V → W} {s : V} (Q : List V) (d : V → W) (h : Inv w s Q d) :
    Inv w s [] (loop w Q d) := by
  induction hn : Q.length using Nat.strong_induction_on generalizing Q d with
  | _ n ih =>
    rw [Discipline.Dijkstra.loop]
    split
    · next he => rw [List.argmin_eq_none] at he; subst he; exact h
    · next u he =>
      subst hn
      exact ih _ (length_remove_lt (List.argmin_mem he)) _ _
        (h.step (List.argmin_mem he) fun v hv => List.le_of_mem_argmin hv he) rfl

theorem inv_init {w : V → V → W} {vs : List V} (hvs : ∀ v, v ∈ vs) (s : V) :
    Inv w s vs fun v => if v = s then 0 else ⊤ := by
  refine ⟨by simp, fun v => ?_, fun u hu => absurd (hvs u) hu, fun u hu => absurd (hvs u) hu⟩
  by_cases h : v = s
  · subst h; right; simpa using Walk.refl
  · simp [h]

/-- Entry 72, **Dijkstra's algorithm**: for nonnegative weights on a finite graph, the value computed
for each vertex `v` is a lower bound for the weight of every walk from the source to `v`, and it is
itself the weight of such a walk unless it is `⊤`. -/
theorem dijkstra_correct (w : V → V → W) {vs : List V} (hvs : ∀ v, v ∈ vs) (s v : V) :
    (∀ c, Walk w s v c → dijkstra w vs s v ≤ c) ∧
      (dijkstra w vs s v = ⊤ ∨ Walk w s v (dijkstra w vs s v)) := by
  have h := (inv_init (w := w) hvs s).loop
  refine ⟨fun c hc => ?_, h.attained v⟩
  induction hc with
  | refl => exact h.source.le
  | step _ ih => exact (h.relaxed _ List.not_mem_nil _).trans (add_le_add_left ih _)

/-! ### Real weights on a directed graph -/

/-- Walks that follow the edges of a directed graph, with their real weight. -/
inductive GraphWalk {V : Type*} (G : V → V → Prop) (c : V → V → ℝ≥0) (s : V) : V → ℝ≥0 → Prop
  | refl : GraphWalk G c s s 0
  | step {u v : V} {a : ℝ≥0} : GraphWalk G c s u a → G u v → GraphWalk G c s v (a + c u v)

open Classical in
/-- The weight function of a graph with edge relation `G` and edge weights `c`. -/
noncomputable def weight {V : Type*} (G : V → V → Prop) (c : V → V → ℝ≥0) (u v : V) : ℝ≥0∞ :=
  if G u v then c u v else ⊤

theorem walk_weight_iff {V : Type*} {G : V → V → Prop} {c : V → V → ℝ≥0} {s v : V} {a : ℝ≥0} :
    Walk (weight G c) s v a ↔ GraphWalk G c s v a := by
  constructor
  · intro h
    generalize hx : (a : ℝ≥0∞) = x at h
    induction h generalizing a with
    | refl => obtain rfl : a = 0 := by simpa using hx
              exact .refl
    | @step u v x _ ih =>
      by_cases hG : G u v
      · rw [weight, if_pos hG] at hx
        have hxt : x ≠ ⊤ := fun e => by simp [e] at hx
        lift x to ℝ≥0 using hxt
        rw [← ENNReal.coe_add, ENNReal.coe_inj] at hx
        subst hx
        exact .step (ih rfl) hG
      · simp [weight, hG] at hx
  · intro h
    induction h with
    | refl => simpa using Walk.refl
    | @step u v x _ hG ih =>
      have := ih.step (v := v)
      rwa [weight, if_pos hG, ← ENNReal.coe_add] at this

/-- Entry 72, **Dijkstra's algorithm** for a finite directed graph with nonnegative real edge weights:
if `v` can be reached from `s`, the output is the least weight of a walk from `s` to `v`; otherwise it
is `∞`. -/
theorem dijkstra_graph {V : Type*} [DecidableEq V] [Fintype V] (G : V → V → Prop) (c : V → V → ℝ≥0)
    (s v : V) :
    (∃ a : ℝ≥0, dijkstra (weight G c) Finset.univ.toList s v = a ∧
      IsLeast {b | GraphWalk G c s v b} a) ∨
    (dijkstra (weight G c) Finset.univ.toList s v = ⊤ ∧ ∀ b, ¬ GraphWalk G c s v b) := by
  obtain ⟨h1, h2⟩ := dijkstra_correct (weight G c) (vs := Finset.univ.toList) (by simp) s v
  by_cases ht : dijkstra (weight G c) Finset.univ.toList s v = ⊤
  · refine .inr ⟨ht, fun b hb => ?_⟩
    have := h1 b (walk_weight_iff.2 hb)
    simp [ht] at this
  · obtain ⟨a, ha⟩ := WithTop.ne_top_iff_exists.1 ht
    change (a : ℝ≥0∞) = _ at ha
    have hw := h2.resolve_left ht
    rw [← ha] at h1 hw
    exact .inl ⟨a, ha.symm, walk_weight_iff.1 hw, fun b hb => by
      exact_mod_cast h1 b (walk_weight_iff.2 hb)⟩

end Discipline.Dijkstra
