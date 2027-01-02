import Mathlib.Computability.RE
import Mathlib.Computability.PartrecCode
import Mathlib.Tactic

/-! # Blum's speedup theorem -/

open Nat.Partrec Encodable Denumerable

namespace Thousand.Logic3BlumSpeedup

/-- A Blum complexity measure: to every program `c` belongs a partial function `Φ c` with the same domain as the function
computed by `c`, and the graph of `Φ` is decidable. -/
structure BlumMeasure where
  /-- The cost of running the program `c` on the input `x`. -/
  Φ : Code → ℕ →. ℕ
  dom : ∀ c x, (Φ c x).Dom ↔ (c.eval x).Dom
  dec : ComputablePred fun p : (Code × ℕ) × ℕ => p.2 ∈ Φ p.1.1 p.1.2

theorem BlumMeasure.partrec (M : BlumMeasure) : Partrec₂ M.Φ := by
  classical
  have h : Partrec fun p : Code × ℕ => Nat.rfind fun n => Part.some (decide (n ∈ M.Φ p.1 p.2)) :=
    Partrec.rfind M.dec.decide.partrec
  refine h.of_eq fun p => Part.ext fun n => ?_
  refine Nat.mem_rfind.trans ⟨fun h => by simpa using h.1, fun h => ⟨by simpa using h, fun {m} hm => ?_⟩⟩
  rw [Part.mem_some_iff, eq_comm, decide_eq_false_iff_not]
  exact fun h' => hm.ne (Part.mem_unique h' h)

/-- The measure "number of steps of the bounded evaluator" shows that Blum measures exist. -/
def steps : BlumMeasure where
  Φ c x := Nat.rfind fun k => Part.some (Code.evaln k c x).isSome
  dom c x := by
    refine Nat.rfind_dom'.trans ?_
    rw [Part.dom_iff_mem]
    constructor
    · rintro ⟨n, hn, -⟩
      obtain ⟨v, hv⟩ := Option.isSome_iff_exists.1 (Part.mem_some_iff.1 hn).symm
      exact ⟨v, Code.evaln_sound hv⟩
    · rintro ⟨v, hv⟩
      obtain ⟨k, hk⟩ := Code.evaln_complete.1 hv
      exact ⟨k, by rw [Part.mem_some_iff, Option.mem_def.1 hk]; rfl, fun _ => trivial⟩
  dec := by
    have h1 : PrimrecRel fun (p : Code × ℕ) (k : ℕ) => (Code.evaln k p.1 p.2).isSome = true := by
      refine Primrec.eq.comp (Primrec.option_isSome.comp (Code.primrec_evaln.comp ((Primrec.snd.pair ?_).pair ?_))) (Primrec.const _)
      · exact Primrec.fst.comp Primrec.fst
      · exact Primrec.snd.comp Primrec.fst
    have h2 : PrimrecPred fun p : (Code × ℕ) × ℕ => (Code.evaln p.2 p.1.1 p.1.2).isSome = true ∧
        ∀ k < p.2, ¬ (Code.evaln k p.1.1 p.1.2).isSome = true := by
      refine PrimrecPred.and (h1.comp Primrec.fst Primrec.snd) ?_
      have h3 : PrimrecRel fun (k : ℕ) (p : Code × ℕ) => ¬ (Code.evaln k p.1 p.2).isSome = true :=
        PrimrecPred.not (h1.comp Primrec.snd Primrec.fst)
      exact ((PrimrecRel.forall_mem_list h3).comp (Primrec.list_range.comp Primrec.snd) Primrec.fst).of_eq fun p => by simp
    refine h2.computablePred.of_eq fun p => ?_
    refine Iff.symm (Nat.mem_rfind.trans (and_congr ?_ ⟨fun h k hk h' => ?_, fun h {k} hk => ?_⟩))
    · rw [Part.mem_some_iff]; exact eq_comm
    · rw [← Part.mem_some_iff.1 (h hk)] at h'; exact Bool.false_ne_true h'
    · rw [Part.mem_some_iff]; exact (Bool.not_eq_true _ ▸ h k hk).symm

/-! ### The cancellation process -/

/-- The least index `i` with `u ≤ i < y` that is not in the list `L` and for which `E i y` holds. -/
noncomputable def sel (E : ℕ → ℕ → Prop) (u : ℕ) (L : List ℕ) (y : ℕ) : Option ℕ := open Classical in
  ((List.range y).filter fun i => decide (u ≤ i ∧ i ∉ L ∧ E i y)).head?

theorem sel_some {E : ℕ → ℕ → Prop} {u : ℕ} {L : List ℕ} {y i : ℕ} :
    sel E u L y = some i ↔ i < y ∧ (u ≤ i ∧ i ∉ L ∧ E i y) ∧ ∀ j < i, ¬ (u ≤ j ∧ j ∉ L ∧ E j y) := by
  classical
  rw [sel, List.head?_filter, List.find?_range_eq_some]
  simp only [decide_eq_true_iff, List.mem_range, Bool.not_eq_true', decide_eq_false_iff_not]
  tauto

theorem sel_none {E : ℕ → ℕ → Prop} {u : ℕ} {L : List ℕ} {y : ℕ} :
    sel E u L y = Option.none ↔ ∀ j < y, ¬ (u ≤ j ∧ j ∉ L ∧ E j y) := by
  classical
  rw [sel, List.head?_filter, List.find?_eq_none]
  simp only [List.mem_range, decide_eq_true_iff]

/-- Add a selected index to the list. -/
def upd (L : List ℕ) (o : Option ℕ) : List ℕ := Option.casesOn o L fun i => i :: L

/-- The list of the cancelled indices after `n` steps that start at the input `x₀` with the list `L₀`. -/
noncomputable def run (E : ℕ → ℕ → Prop) (u x₀ : ℕ) (L₀ : List ℕ) (n : ℕ) : List ℕ :=
  Nat.rec L₀ (fun n L => upd L (sel E u L (x₀ + n))) n

theorem run_succ (E : ℕ → ℕ → Prop) (u x₀ : ℕ) (L₀ : List ℕ) (n : ℕ) :
    run E u x₀ L₀ (n + 1) = upd (run E u x₀ L₀ n) (sel E u (run E u x₀ L₀ n) (x₀ + n)) := rfl

theorem sel_congr {E E' : ℕ → ℕ → Prop} {u y : ℕ} (h : ∀ i, u ≤ i → i < y → (E i y ↔ E' i y)) (L : List ℕ) :
    sel E u L y = sel E' u L y := by
  classical
  rw [sel, sel]
  congr 1
  refine List.filter_congr fun i hi => ?_
  rw [decide_eq_decide]
  have hi := List.mem_range.1 hi
  constructor
  · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h2, (h i h1 hi).1 h3⟩
  · rintro ⟨h1, h2, h3⟩; exact ⟨h1, h2, (h i h1 hi).2 h3⟩

theorem run_congr {E E' : ℕ → ℕ → Prop} {u x₀ : ℕ} (L₀ : List ℕ) {n : ℕ}
    (h : ∀ i y, u ≤ i → i < y → y < x₀ + n → (E i y ↔ E' i y)) : run E u x₀ L₀ n = run E' u x₀ L₀ n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [run_succ, run_succ, ih fun i y h1 h2 h3 => h i y h1 h2 (by omega),
      sel_congr fun i h1 h2 => h i _ h1 h2 (by omega)]

/-- An index that is selected once is never selected again, so the small indices are selected only finitely often. -/
theorem finite_sel (E : ℕ → ℕ → Prop) (u : ℕ) : ∃ X, ∀ x ≥ X, ∀ i < u, sel E 0 (run E 0 0 [] x) x ≠ some i := by
  have hmono {x y i : ℕ} (hxy : x ≤ y) (h : i ∈ run E 0 0 [] x) : i ∈ run E 0 0 [] y := by
    induction y, hxy using Nat.le_induction with
    | base => exact h
    | succ y _ ih =>
      rw [run_succ, upd]
      cases sel E 0 (run E 0 0 [] y) (0 + y) with
      | none => exact ih
      | some j => exact List.mem_cons_of_mem _ ih
  induction u with
  | zero => exact ⟨0, fun _ _ i hi => absurd hi (Nat.not_lt_zero i)⟩
  | succ u ih =>
    obtain ⟨X, hX⟩ := ih
    by_cases h : ∃ x, sel E 0 (run E 0 0 [] x) x = some u
    · obtain ⟨x, hx⟩ := h
      refine ⟨max X (x + 1), fun y hy i hi hyi => ?_⟩
      rcases Nat.lt_succ_iff_lt_or_eq.1 hi with hi | rfl
      · exact hX y (by omega) i hi hyi
      · refine (sel_some.1 hyi).2.1.2.1 (hmono (show x + 1 ≤ y by omega) ?_)
        rw [run_succ, Nat.zero_add, hx]
        exact List.mem_cons_self
    · push Not at h
      refine ⟨X, fun y hy i hi => ?_⟩
      rcases Nat.lt_succ_iff_lt_or_eq.1 hi with hi | rfl
      · exact hX y hy i hi
      · exact h y

theorem primrec_sel : Primrec fun p : (List ℕ × ℕ) × (List ℕ × ℕ) => sel (fun i y => Nat.pair i y ∈ p.1.1) p.1.2 p.2.1 p.2.2 := by
  classical
  have hmem : PrimrecRel fun (L : List ℕ) (b : ℕ) => b ∈ L :=
    (PrimrecRel.exists_mem_list Primrec.eq).of_eq fun L b => by simp
  have h1 : PrimrecRel fun (i : ℕ) (p : (List ℕ × ℕ) × (List ℕ × ℕ)) => p.1.2 ≤ i ∧ i ∉ p.2.1 ∧ Nat.pair i p.2.2 ∈ p.1.1 := by
    refine PrimrecPred.and ?_ (PrimrecPred.and (PrimrecPred.not ?_) ?_)
    · exact Primrec.nat_le.comp (Primrec.snd.comp (Primrec.fst.comp Primrec.snd)) Primrec.fst
    · exact hmem.comp (Primrec.fst.comp (Primrec.snd.comp Primrec.snd)) Primrec.fst
    · exact hmem.comp (Primrec.fst.comp (Primrec.fst.comp Primrec.snd))
        (Primrec₂.natPair.comp Primrec.fst (Primrec.snd.comp (Primrec.snd.comp Primrec.snd)))
  have h2 : Primrec fun p : (List ℕ × ℕ) × (List ℕ × ℕ) => ((List.range p.2.2).filter fun i =>
      decide (p.1.2 ≤ i ∧ i ∉ p.2.1 ∧ Nat.pair i p.2.2 ∈ p.1.1)).head? :=
    Primrec.list_head?.comp ((PrimrecRel.listFilter h1).comp
      (Primrec.list_range.comp (Primrec.snd.comp Primrec.snd)) Primrec.id)
  refine h2.of_eq fun p => ?_
  rw [sel]
  congr 1
  exact List.filter_congr fun i _ => decide_eq_decide.2 Iff.rfl

theorem primrec_upd : Primrec₂ upd :=
  Primrec.option_casesOn Primrec.snd Primrec.fst
    (Primrec.list_cons.comp Primrec.snd (Primrec.fst.comp Primrec.fst)).to₂

theorem primrec_run : Primrec fun p : (List ℕ × ℕ) × (ℕ × List ℕ) × ℕ =>
    run (fun i y => Nat.pair i y ∈ p.1.1) p.1.2 p.2.1.1 p.2.1.2 p.2.2 := by
  refine Primrec.nat_rec' (f := fun p : (List ℕ × ℕ) × (ℕ × List ℕ) × ℕ => p.2.2) (g := fun p => p.2.1.2)
    (h := fun p q => upd q.2 (sel (fun i y => Nat.pair i y ∈ p.1.1) p.1.2 q.2 (p.2.1.1 + q.1)))
    (Primrec.snd.comp Primrec.snd) (Primrec.snd.comp (Primrec.fst.comp Primrec.snd)) ?_
  have hL : Primrec fun q : ((List ℕ × ℕ) × (ℕ × List ℕ) × ℕ) × ℕ × List ℕ => q.2.2 := Primrec.snd.comp Primrec.snd
  refine primrec_upd.comp hL (primrec_sel.comp ((Primrec.fst.comp Primrec.fst).pair (hL.pair ?_)))
  exact Primrec.nat_add.comp (Primrec.fst.comp (Primrec.fst.comp (Primrec.snd.comp Primrec.fst))) (Primrec.fst.comp Primrec.snd)

/-- The advice coded by `a`: a starting point, a list of cancelled indices, and a table of values. -/
def adv (a : ℕ) : ℕ × List ℕ × List ℕ := ofNat _ a

theorem primrec_adv : Primrec adv := Primrec.ofNat _

theorem adv_encode (q : ℕ × List ℕ × List ℕ) : adv (encode q) = q := ofNat_encode q

attribute [local irreducible] adv Nat.unpair

/-- The index that is diagonalised against at the input `x`. -/
noncomputable def pick (E : ℕ → ℕ → Prop) (u a x : ℕ) : Option ℕ :=
  if x < (adv a).1 then Option.none else sel E u (run E u (adv a).1 (adv a).2.1 (x - (adv a).1)) x

theorem primrec_pick : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => pick (fun i y => Nat.pair i y ∈ p.1) p.2.1.1 p.2.1.2 p.2.2 := by
  have hu : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => (p.1, p.2.1.1) :=
    Primrec.fst.pair (Primrec.fst.comp (Primrec.fst.comp Primrec.snd))
  have ha : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => adv p.2.1.2 :=
    primrec_adv.comp (Primrec.snd.comp (Primrec.fst.comp Primrec.snd))
  have hx : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => p.2.2 := Primrec.snd.comp Primrec.snd
  have h0 : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => (adv p.2.1.2).1 := Primrec.fst.comp ha
  refine Primrec.ite (Primrec.nat_lt.comp hx h0) (Primrec.const _) ?_
  have h1 : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => run (fun i y => Nat.pair i y ∈ p.1) p.2.1.1 (adv p.2.1.2).1 (adv p.2.1.2).2.1
      (p.2.2 - (adv p.2.1.2).1) :=
    primrec_run.comp (hu.pair ((h0.pair (Primrec.fst.comp (Primrec.snd.comp ha))).pair (Primrec.nat_sub.comp hx h0)))
  exact primrec_sel.comp (hu.pair (h1.pair hx))

/-! ### The programs -/

variable (M : BlumMeasure) (r : ℕ → ℕ → ℕ)

/-- The program for the parameter `u` and the advice `a` that is obtained from `c`. -/
def prog (c : Code) (u a : ℕ) : Code := Code.curry c (Nat.pair u a)

/-- The largest value of `r y (Φ (prog c (i + 1) a) y)` for `a < k`. -/
def bound (c : Code) (i y k : ℕ) : Part ℕ :=
  Nat.rec (Part.some 0) (fun a IH => IH.bind fun N => (M.Φ (prog c (i + 1) a) y).map fun m => max N (r y m)) k

/-- The index `i` is eligible at the input `y`: its cost is at most that bound. -/
def Elig (c : Code) (i y : ℕ) : Prop := ∃ N ∈ bound M r c i y (y + 1), ∃ n ≤ N, n ∈ M.Φ (ofNat Code i) y

/-- The cost of the program with the number `i` on the input `y` is at most `N`. -/
noncomputable def cheap (i y N : ℕ) : Bool := @decide (∃ n < N + 1, n ∈ M.Φ (ofNat Code i) y) (Classical.propDecidable _)

/-- The list of the eligible pairs with codes below `k`. -/
noncomputable def table (c : Code) (u x k : ℕ) : Part (List ℕ) :=
  Nat.rec (Part.some []) (fun p IH => IH.bind fun t =>
    bif decide (u ≤ (Nat.unpair p).1 ∧ (Nat.unpair p).1 < (Nat.unpair p).2 ∧ (Nat.unpair p).2 ≤ x) then
      (bound M r c (Nat.unpair p).1 (Nat.unpair p).2 ((Nat.unpair p).2 + 1)).map fun N =>
        bif cheap M (Nat.unpair p).1 (Nat.unpair p).2 N then p :: t else t
    else Part.some t) k

/-- The value at `x`, computed from the list `t` of the eligible pairs. -/
noncomputable def body (t : List ℕ) (u a x : ℕ) : Part ℕ :=
  Option.casesOn (pick (fun i y => Nat.pair i y ∈ t) u a x) (Part.some ((adv a).2.2.getD x 0))
    fun j => ((ofNat Code j).eval x).map fun v => 1 - v

/-- The function that the fixed point computes. -/
noncomputable def G (c : Code) (n : ℕ) : Part ℕ :=
  (table M r c (Nat.unpair (Nat.unpair n).1).1 (Nat.unpair n).2 (Nat.pair (Nat.unpair n).2 (Nat.unpair n).2)).bind fun t =>
    body t (Nat.unpair (Nat.unpair n).1).1 (Nat.unpair (Nat.unpair n).1).2 (Nat.unpair n).2

theorem partrec_bound (hr : Computable₂ r) : Partrec fun p : Code × ℕ × ℕ × ℕ => bound M r p.1 p.2.1 p.2.2.1 p.2.2.2 := by
  have hc : Computable fun q : (Code × ℕ × ℕ × ℕ) × ℕ × ℕ => q.1.1 := Computable.fst.comp Computable.fst
  have hi : Computable fun q : (Code × ℕ × ℕ × ℕ) × ℕ × ℕ => q.1.2.1 :=
    Computable.fst.comp (Computable.snd.comp Computable.fst)
  have hy : Computable fun q : (Code × ℕ × ℕ × ℕ) × ℕ × ℕ => q.1.2.2.1 :=
    Computable.fst.comp (Computable.snd.comp (Computable.snd.comp Computable.fst))
  refine Partrec.nat_rec (f := fun p : Code × ℕ × ℕ × ℕ => p.2.2.2) (g := fun _ => Part.some 0)
    (h := fun p q => (M.Φ (prog p.1 (p.2.1 + 1) q.1) p.2.2.1).map fun m => max q.2 (r p.2.2.1 m))
    (Computable.snd.comp (Computable.snd.comp Computable.snd)) (Computable.const 0) ?_
  refine Partrec.map (M.partrec.comp ?_ hy) ?_
  · exact Code.primrec₂_curry.to_comp.comp hc
      (Primrec₂.natPair.to_comp.comp (Computable.succ.comp hi) (Computable.fst.comp Computable.snd))
  · exact (Primrec.nat_max.to_comp.comp (Computable.snd.comp (Computable.snd.comp Computable.fst))
      (hr.comp (hy.comp Computable.fst) Computable.snd)).to₂

theorem computable_le : ComputablePred fun p : (Code × ℕ) × ℕ => ∃ n < p.2, n ∈ M.Φ p.1.1 p.1.2 := by
  classical
  have h1 : Computable fun p : (Code × ℕ) × ℕ => (Nat.rec false (fun n b => b || decide (n ∈ M.Φ p.1.1 p.1.2)) p.2 : Bool) := by
    refine Computable.nat_rec (f := fun p : (Code × ℕ) × ℕ => p.2) (g := fun _ => false)
      (h := fun p q => q.2 || decide (q.1 ∈ M.Φ p.1.1 p.1.2)) Computable.snd (Computable.const false) ?_
    have h2 : Computable fun q : ((Code × ℕ) × ℕ) × ℕ × Bool => (q.1.1, q.2.1) :=
      (Computable.fst.comp Computable.fst).pair (Computable.fst.comp Computable.snd)
    have h3 : Computable fun q : ((Code × ℕ) × ℕ) × ℕ × Bool => q.2.2 := Computable.snd.comp Computable.snd
    exact (Primrec.or.to_comp.comp h3 (M.dec.decide.comp h2)).to₂
  refine ComputablePred.computable_iff.2 ⟨_, h1, funext fun p => propext ?_⟩
  obtain ⟨q, k⟩ := p
  induction k with
  | zero => simp
  | succ k ih =>
    dsimp only at ih ⊢
    rw [Bool.or_eq_true, ← ih, decide_eq_true_iff]
    constructor
    · rintro ⟨n, hn, h⟩
      rcases Nat.lt_succ_iff_lt_or_eq.1 hn with h' | rfl
      · exact Or.inl ⟨n, h', h⟩
      · exact Or.inr h
    · rintro (⟨n, hn, h⟩ | h)
      · exact ⟨n, by omega, h⟩
      · exact ⟨k, by omega, h⟩

theorem computable_cheap : Computable fun p : (ℕ × ℕ) × ℕ => cheap M p.1.1 p.1.2 p.2 := by
  classical
  refine ((computable_le M).decide.comp (((Primrec.ofNat Code).comp (Primrec.fst.comp Primrec.fst)).pair
    (Primrec.snd.comp Primrec.fst) |>.pair (Primrec.succ.comp Primrec.snd)).to_comp).of_eq fun p => ?_
  exact decide_eq_decide.2 Iff.rfl

theorem partrec_table (hr : Computable₂ r) : Partrec fun p : Code × ℕ × ℕ × ℕ => table M r p.1 p.2.1 p.2.2.1 p.2.2.2 := by
  classical
  refine Partrec.nat_rec (f := fun p : Code × ℕ × ℕ × ℕ => p.2.2.2) (g := fun _ => Part.some [])
    (h := fun p q => bif decide (p.2.1 ≤ (Nat.unpair q.1).1 ∧ (Nat.unpair q.1).1 < (Nat.unpair q.1).2 ∧ (Nat.unpair q.1).2 ≤ p.2.2.1) then
      (bound M r p.1 (Nat.unpair q.1).1 (Nat.unpair q.1).2 ((Nat.unpair q.1).2 + 1)).map fun N =>
        bif cheap M (Nat.unpair q.1).1 (Nat.unpair q.1).2 N then q.1 :: q.2 else q.2
      else Part.some q.2)
    (Computable.snd.comp (Computable.snd.comp Computable.snd)) (Computable.const _) ?_
  have hi : Primrec fun q : (Code × ℕ × ℕ × ℕ) × ℕ × List ℕ => (Nat.unpair q.2.1).1 :=
    Primrec.fst.comp (Primrec.unpair.comp (Primrec.fst.comp Primrec.snd))
  have hy : Primrec fun q : (Code × ℕ × ℕ × ℕ) × ℕ × List ℕ => (Nat.unpair q.2.1).2 :=
    Primrec.snd.comp (Primrec.unpair.comp (Primrec.fst.comp Primrec.snd))
  have hu : Primrec fun q : (Code × ℕ × ℕ × ℕ) × ℕ × List ℕ => q.1.2.1 := Primrec.fst.comp (Primrec.snd.comp Primrec.fst)
  have hx : Primrec fun q : (Code × ℕ × ℕ × ℕ) × ℕ × List ℕ => q.1.2.2.1 :=
    Primrec.fst.comp (Primrec.snd.comp (Primrec.snd.comp Primrec.fst))
  have ht : Primrec fun q : (Code × ℕ × ℕ × ℕ) × ℕ × List ℕ => q.2.2 := Primrec.snd.comp Primrec.snd
  refine Partrec.cond ?_ ?_ ht.to_comp
  · exact (PrimrecPred.and (Primrec.nat_le.comp hu hi) (PrimrecPred.and (Primrec.nat_lt.comp hi hy)
      (Primrec.nat_le.comp hy hx))).decide.to_comp
  · have h0 : Primrec fun q : (Code × ℕ × ℕ × ℕ) × ℕ × List ℕ =>
        (q.1.1, (Nat.unpair q.2.1).1, (Nat.unpair q.2.1).2, (Nat.unpair q.2.1).2 + 1) :=
      (Primrec.fst.comp Primrec.fst).pair (hi.pair (hy.pair (Primrec.succ.comp hy)))
    have h0' : Partrec fun q : (Code × ℕ × ℕ × ℕ) × ℕ × List ℕ =>
        bound M r q.1.1 (Nat.unpair q.2.1).1 (Nat.unpair q.2.1).2 ((Nat.unpair q.2.1).2 + 1) :=
      (partrec_bound M r hr).comp h0.to_comp
    refine Partrec.map h0' ?_
    have h1 : Primrec fun q : ((Code × ℕ × ℕ × ℕ) × ℕ × List ℕ) × ℕ =>
        (((Nat.unpair q.1.2.1).1, (Nat.unpair q.1.2.1).2), q.2) :=
      ((hi.comp Primrec.fst).pair (hy.comp Primrec.fst)).pair Primrec.snd
    have h2 : Primrec fun q : ((Code × ℕ × ℕ × ℕ) × ℕ × List ℕ) × ℕ => q.1.2.2 := ht.comp Primrec.fst
    have h3 : Primrec fun q : ((Code × ℕ × ℕ × ℕ) × ℕ × List ℕ) × ℕ => q.1.2.1 :=
      Primrec.fst.comp (Primrec.snd.comp Primrec.fst)
    have h4 : Primrec fun q : ((Code × ℕ × ℕ × ℕ) × ℕ × List ℕ) × ℕ => q.1.2.1 :: q.1.2.2 := Primrec.list_cons.comp h3 h2
    exact Computable.cond ((computable_cheap M).comp h1.to_comp) h4.to_comp h2.to_comp

theorem partrec_body : Partrec fun p : List ℕ × (ℕ × ℕ) × ℕ => body p.1 p.2.1.1 p.2.1.2 p.2.2 := by
  have ha : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => (adv p.2.1.2).2.2 :=
    Primrec.snd.comp (Primrec.snd.comp (primrec_adv.comp (Primrec.snd.comp (Primrec.fst.comp Primrec.snd))))
  have hx : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => p.2.2 := Primrec.snd.comp Primrec.snd
  have h1 : Primrec fun p : List ℕ × (ℕ × ℕ) × ℕ => (adv p.2.1.2).2.2.getD p.2.2 0 := (Primrec.list_getD 0).comp ha hx
  have h2 : Primrec fun q : (List ℕ × (ℕ × ℕ) × ℕ) × ℕ => ofNat Code q.2 := (Primrec.ofNat Code).comp Primrec.snd
  have h3 : Primrec fun q : (List ℕ × (ℕ × ℕ) × ℕ) × ℕ => q.1.2.2 := hx.comp Primrec.fst
  have h4 : Primrec fun q : ((List ℕ × (ℕ × ℕ) × ℕ) × ℕ) × ℕ => 1 - q.2 := Primrec.nat_sub.comp (Primrec.const 1) Primrec.snd
  have h5 : Partrec fun q : (List ℕ × (ℕ × ℕ) × ℕ) × ℕ => ((ofNat Code q.2).eval q.1.2.2).map fun v => 1 - v :=
    Partrec.map (Code.eval_part.comp h2.to_comp h3.to_comp) h4.to_comp.to₂
  exact Partrec.optionCasesOn_right (g := fun (p : List ℕ × (ℕ × ℕ) × ℕ) (j : ℕ) => ((ofNat Code j).eval p.2.2).map fun v => 1 - v)
    primrec_pick.to_comp h1.to_comp h5

theorem partrec_G (hr : Computable₂ r) : Partrec₂ (G M r) := by
  have hn : Primrec fun p : Code × ℕ => Nat.unpair p.2 := Primrec.unpair.comp Primrec.snd
  have hx : Primrec fun p : Code × ℕ => (Nat.unpair p.2).2 := Primrec.snd.comp hn
  have hua : Primrec fun p : Code × ℕ => Nat.unpair (Nat.unpair p.2).1 := Primrec.unpair.comp (Primrec.fst.comp hn)
  have h1 : Primrec fun p : Code × ℕ => (p.1, (Nat.unpair (Nat.unpair p.2).1).1, (Nat.unpair p.2).2,
      Nat.pair (Nat.unpair p.2).2 (Nat.unpair p.2).2) :=
    Primrec.fst.pair ((Primrec.fst.comp hua).pair (hx.pair (Primrec₂.natPair.comp hx hx)))
  have h2 : Primrec fun q : (Code × ℕ) × List ℕ => (q.2, Nat.unpair (Nat.unpair q.1.2).1, (Nat.unpair q.1.2).2) :=
    Primrec.snd.pair ((hua.comp Primrec.fst).pair (hx.comp Primrec.fst))
  have h3 : Partrec fun p : Code × ℕ => table M r p.1 (Nat.unpair (Nat.unpair p.2).1).1 (Nat.unpair p.2).2
      (Nat.pair (Nat.unpair p.2).2 (Nat.unpair p.2).2) := (partrec_table M r hr).comp h1.to_comp
  have h4 : Partrec fun q : (Code × ℕ) × List ℕ => body q.2 (Nat.unpair (Nat.unpair q.1.2).1).1
      (Nat.unpair (Nat.unpair q.1.2).1).2 (Nat.unpair q.1.2).2 := partrec_body.comp h2.to_comp
  exact Partrec.bind h3 h4

/-! ### The verification -/

/-- The value at `x`, given the index that is diagonalised against. -/
noncomputable def value (o : Option ℕ) (a x : ℕ) : Part ℕ :=
  Option.casesOn o (Part.some ((adv a).2.2.getD x 0)) fun j => ((ofNat Code j).eval x).map fun v => 1 - v

variable {M r}

theorem exists_bound {c : Code} {i y : ℕ} (k : ℕ) (h : ∀ a < k, (M.Φ (prog c (i + 1) a) y).Dom) :
    ∃ N ∈ bound M r c i y k, ∀ a < k, ∀ m ∈ M.Φ (prog c (i + 1) a) y, r y m ≤ N := by
  induction k with
  | zero => exact ⟨0, Part.mem_some _, fun a ha => absurd ha (Nat.not_lt_zero a)⟩
  | succ k ih =>
    obtain ⟨N, hN, hN'⟩ := ih fun a ha => h a (by omega)
    obtain ⟨m, hm⟩ := Part.dom_iff_mem.1 (h k (by omega))
    refine ⟨max N (r y m), Part.mem_bind hN (Part.mem_map _ hm), fun a ha m' hm' => ?_⟩
    rcases Nat.lt_succ_iff_lt_or_eq.1 ha with ha | rfl
    · exact (hN' a ha m' hm').trans (le_max_left _ _)
    · rw [Part.mem_unique hm' hm]; exact le_max_right _ _

theorem exists_table {c : Code} {u x : ℕ} (h : ∀ i y, u ≤ i → i < y → y ≤ x → ∃ N, N ∈ bound M r c i y (y + 1)) (k : ℕ) :
    ∃ t ∈ table M r c u x k, ∀ i y, u ≤ i → i < y → y ≤ x → (Nat.pair i y ∈ t ↔ Nat.pair i y < k ∧ Elig M r c i y) := by
  induction k with
  | zero => exact ⟨[], Part.mem_some _, fun i y _ _ _ => by simp⟩
  | succ k ih =>
    obtain ⟨t, ht, hspec⟩ := ih
    by_cases hk : u ≤ (Nat.unpair k).1 ∧ (Nat.unpair k).1 < (Nat.unpair k).2 ∧ (Nat.unpair k).2 ≤ x
    · obtain ⟨N, hN⟩ := h _ _ hk.1 hk.2.1 hk.2.2
      refine ⟨bif cheap M (Nat.unpair k).1 (Nat.unpair k).2 N then k :: t else t, Part.mem_bind ht ?_, fun i y h1 h2 h3 => ?_⟩
      · rw [decide_eq_true hk]
        exact Part.mem_map _ hN
      · have hE : cheap M (Nat.unpair k).1 (Nat.unpair k).2 N = true ↔ Elig M r c (Nat.unpair k).1 (Nat.unpair k).2 := by
          rw [cheap, @decide_eq_true_iff _ (Classical.propDecidable _)]
          constructor
          · rintro ⟨n, hn, h⟩; exact ⟨N, hN, n, by omega, h⟩
          · rintro ⟨N', hN', n, hn, h⟩
            rw [Part.mem_unique hN' hN] at hn
            exact ⟨n, by omega, h⟩
        by_cases hb : cheap M (Nat.unpair k).1 (Nat.unpair k).2 N = true
        · rw [hb, cond_true, List.mem_cons, hspec i y h1 h2 h3]
          constructor
          · rintro (rfl | h)
            · rw [Nat.unpair_pair] at hE hb; exact ⟨by omega, hE.1 hb⟩
            · exact ⟨by omega, h.2⟩
          · rintro ⟨h4, h5⟩
            rcases Nat.lt_succ_iff_lt_or_eq.1 h4 with h4 | h4
            · exact Or.inr ⟨h4, h5⟩
            · exact Or.inl h4
        · rw [Bool.not_eq_true] at hb
          rw [hb, cond_false, hspec i y h1 h2 h3]
          refine ⟨fun h => ⟨by omega, h.2⟩, fun h => ⟨?_, h.2⟩⟩
          rcases Nat.lt_succ_iff_lt_or_eq.1 h.1 with h4 | rfl
          · exact h4
          · rw [Nat.unpair_pair] at hE hb
            rw [hE.2 h.2] at hb; exact absurd hb (by decide)
    · refine ⟨t, Part.mem_bind ht ?_, fun i y h1 h2 h3 => ?_⟩
      · rw [decide_eq_false hk]; exact Part.mem_some _
      · rw [hspec i y h1 h2 h3]
        refine ⟨fun h => ⟨by omega, h.2⟩, fun h => ⟨?_, h.2⟩⟩
        rcases Nat.lt_succ_iff_lt_or_eq.1 h.1 with h4 | rfl
        · exact h4
        · rw [Nat.unpair_pair] at hk; exact absurd ⟨h1, h2, h3⟩ hk

theorem pick_congr {E E' : ℕ → ℕ → Prop} {u a x : ℕ} (h : ∀ i y, u ≤ i → i < y → y ≤ x → (E i y ↔ E' i y)) :
    pick E u a x = pick E' u a x := by
  rw [pick, pick]
  split_ifs with hx
  · rfl
  · rw [run_congr (E' := E') _ fun i y h1 h2 h3 => h i y h1 h2 (by omega), sel_congr fun i h1 h2 => h i x h1 h2 le_rfl]

theorem eval_prog {c : Code} (hc : c.eval = G M r c) {u a x : ℕ}
    (h : ∀ i y, u ≤ i → i < y → y ≤ x → ∃ N, N ∈ bound M r c i y (y + 1)) :
    (prog c u a).eval x = value (pick (Elig M r c) u a x) a x := by
  obtain ⟨t, ht, hspec⟩ := exists_table h (Nat.pair x x)
  rw [prog, Code.eval_curry, hc, G]
  simp only [Nat.unpair_pair]
  rw [Part.eq_some_iff.2 ht, Part.bind_some]
  have h1 : pick (fun i y => Nat.pair i y ∈ t) u a x = pick (Elig M r c) u a x := by
    refine pick_congr fun i y h1 h2 h3 => ?_
    rw [hspec i y h1 h2 h3, and_iff_right]
    refine (Nat.pair_lt_pair_left y (show i < x by omega)).trans_le ?_
    rcases h3.eq_or_lt with rfl | h3
    · exact le_rfl
    · exact (Nat.pair_lt_pair_right x h3).le
  rw [body, h1]
  rfl

theorem pick_elig {E : ℕ → ℕ → Prop} {u a x j : ℕ} (h : pick E u a x = some j) : E j x := by
  rw [pick] at h
  split_ifs at h
  exact (sel_some.1 h).2.1.2.2

theorem prog_dom {c : Code} (hc : c.eval = G M r c) (d : ℕ) : ∀ u a x, x ≤ u + d → ((prog c u a).eval x).Dom := by
  induction d with
  | zero =>
    intro u a x hx
    rw [eval_prog hc fun i y h1 h2 h3 => by omega]
    cases hp : pick (Elig M r c) u a x with
    | none => trivial
    | some j =>
      obtain ⟨N, -, n, -, hn⟩ := pick_elig hp
      exact (M.dom _ _).1 (Part.dom_iff_mem.2 ⟨n, hn⟩)
  | succ d ih =>
    intro u a x hx
    rw [eval_prog hc fun i y h1 h2 h3 => by
      obtain ⟨N, hN, -⟩ := exists_bound (M := M) (r := r) (c := c) (i := i) (y := y) (y + 1) fun a _ =>
        (M.dom _ _).2 (ih (i + 1) a y (by omega))
      exact ⟨N, hN⟩]
    cases hp : pick (Elig M r c) u a x with
    | none => trivial
    | some j =>
      obtain ⟨N, -, n, -, hn⟩ := pick_elig hp
      exact (M.dom _ _).1 (Part.dom_iff_mem.2 ⟨n, hn⟩)

theorem sel_eq_of {E : ℕ → ℕ → Prop} {u y : ℕ} {L : List ℕ} (h : ∀ i < u, sel E 0 L y ≠ some i) : sel E u L y = sel E 0 L y := by
  cases h0 : sel E 0 L y with
  | none =>
    rw [sel_none] at h0 ⊢
    exact fun j hj hj' => h0 j hj ⟨Nat.zero_le _, hj'.2⟩
  | some i =>
    have hi : u ≤ i := by
      by_contra h'
      exact h i (by omega) h0
    rw [sel_some] at h0 ⊢
    exact ⟨h0.1, ⟨hi, h0.2.1.2⟩, fun j hj hj' => h0.2.2 j hj ⟨Nat.zero_le _, hj'.2⟩⟩

theorem mem_run {E : ℕ → ℕ → Prop} {i x : ℕ} (h : i ∈ run E 0 0 [] x) : ∃ y, sel E 0 (run E 0 0 [] y) y = some i := by
  induction x with
  | zero => exact absurd h List.not_mem_nil
  | succ x ih =>
    rw [run_succ, Nat.zero_add] at h
    cases hs : sel E 0 (run E 0 0 [] x) x with
    | none => rw [hs] at h; exact ih h
    | some j =>
      rw [hs] at h
      rcases List.mem_cons.1 h with rfl | h
      · exact ⟨x, hs⟩
      · exact ih h

/-- Q1751105, **Blum's speedup theorem**: let `Φ` be a Blum complexity measure and `r` a total computable function of two
variables. Then there is a total computable function `f` with the values `0` and `1` such that for every program `i` for `f`
there is a program `j` for `f` with `r x (Φ j x) ≤ Φ i x` for all but finitely many `x`. -/
theorem blum_speedup (M : BlumMeasure) (r : ℕ → ℕ → ℕ) (hr : Computable₂ r) :
    ∃ f : ℕ → ℕ, Computable f ∧ (∀ x, f x = 0 ∨ f x = 1) ∧
      ∀ i : Code, (∀ x, i.eval x = Part.some (f x)) →
        ∃ j : Code, (∀ x, j.eval x = Part.some (f x)) ∧
          ∃ X, ∀ x ≥ X, ∃ m ∈ M.Φ j x, ∃ n ∈ M.Φ i x, r x m ≤ n := by
  obtain ⟨c, hc⟩ := Code.fixed_point₂ (partrec_G M r hr)
  have hdom (u a x) : ((prog c u a).eval x).Dom := prog_dom hc x u a x (by omega)
  have hbd (i y) := exists_bound (M := M) (r := r) (c := c) (i := i) (y := y) (y + 1) fun a _ => (M.dom _ _).2 (hdom (i + 1) a y)
  have hev (u a x) : (prog c u a).eval x = value (pick (Elig M r c) u a x) a x :=
    eval_prog hc fun i y _ _ _ => (hbd i y).imp fun _ h => h.1
  set E := Elig M r c with hE
  set a₀ : ℕ := encode ((0, [], []) : ℕ × List ℕ × List ℕ) with ha₀
  have hadv₀ : adv a₀ = (0, [], []) := adv_encode _
  have hpick₀ (x) : pick E 0 a₀ x = sel E 0 (run E 0 0 [] x) x := by
    rw [pick, hadv₀]; simp
  let f : ℕ → ℕ := fun x => ((prog c 0 a₀).eval x).get (hdom 0 a₀ x)
  have hf (x) : (prog c 0 a₀).eval x = Part.some (f x) := (Part.some_get _).symm
  have hfv (x) : value (sel E 0 (run E 0 0 [] x) x) a₀ x = Part.some (f x) := by rw [← hpick₀, ← hev, hf]
  have hnone (x) (h : sel E 0 (run E 0 0 [] x) x = Option.none) : f x = 0 := by
    have h1 := hfv x
    rw [h, value, hadv₀] at h1
    exact (Part.some_inj.1 h1).symm
  have hsome (x j) (h : sel E 0 (run E 0 0 [] x) x = some j) : ∃ v ∈ (ofNat Code j).eval x, 1 - v = f x := by
    have h1 := hfv x
    rw [h] at h1
    have h2 : f x ∈ value (some j) a₀ x := by rw [h1]; exact Part.mem_some _
    exact (Part.mem_map_iff _).1 h2
  refine ⟨f, ?_, fun x => ?_, fun i hi => ?_⟩
  · have h1 : Partrec (prog c 0 a₀).eval := Partrec.nat_iff.2 (Code.exists_code.2 ⟨_, rfl⟩)
    exact h1.of_eq hf
  · cases h : sel E 0 (run E 0 0 [] x) x with
    | none => exact Or.inl (hnone x h)
    | some j => obtain ⟨v, -, hv⟩ := hsome x j h; omega
  · set u := encode i + 1 with hu
    obtain ⟨X, hX⟩ := finite_sel E u
    set a := encode ((X, run E 0 0 [] X, (List.range X).map f) : ℕ × List ℕ × List ℕ) with ha
    have hadv : adv a = (X, run E 0 0 [] X, (List.range X).map f) := adv_encode _
    have hrun (n) : run E u X (run E 0 0 [] X) n = run E 0 0 [] (X + n) := by
      induction n with
      | zero => rfl
      | succ n ih =>
        rw [run_succ, ih, ← Nat.add_assoc, run_succ, Nat.zero_add, sel_eq_of (hX _ (by omega))]
    have hj (x) : (prog c u a).eval x = Part.some (f x) := by
      rw [hev, pick, hadv]
      dsimp only
      split_ifs with hx
      · rw [value, hadv]
        simp [hx]
      · rw [hrun, show X + (x - X) = x by omega, sel_eq_of (hX x (by omega)), ← hfv x]
        cases sel E 0 (run E 0 0 [] x) x with
        | none =>
          rw [value, value, hadv, hadv₀]
          simp [not_lt.1 hx]
        | some j => rfl
    have hdiag (x) : sel E 0 (run E 0 0 [] x) x ≠ some (encode i) := by
      intro h
      obtain ⟨v, hv, hv'⟩ := hsome x _ h
      rw [ofNat_encode, hi] at hv
      have := Part.mem_some_iff.1 hv
      omega
    refine ⟨prog c u a, hj, max X (max u a), fun x hx => ?_⟩
    obtain ⟨m, hm⟩ := Part.dom_iff_mem.1 ((M.dom (prog c u a) x).2 (hdom u a x))
    obtain ⟨n, hn⟩ := Part.dom_iff_mem.1 ((M.dom i x).2 (by rw [hi]; trivial))
    refine ⟨m, hm, n, hn, ?_⟩
    by_contra hlt
    obtain ⟨N, hN, hN'⟩ := hbd (encode i) x
    have h1 : r x m ≤ N := hN' a (by omega) m hm
    have hel : E (encode i) x := ⟨N, hN, n, by omega, by rw [ofNat_encode]; exact hn⟩
    have hni : encode i ∉ run E 0 0 [] x := fun h => by
      obtain ⟨y, hy⟩ := mem_run h
      exact hdiag y hy
    cases hs : sel E 0 (run E 0 0 [] x) x with
    | none => exact sel_none.1 hs (encode i) (by omega) ⟨Nat.zero_le _, hni, hel⟩
    | some k =>
      have hk : u ≤ k := by
        by_contra h'
        exact hX x (by omega) k (by omega) hs
      exact (sel_some.1 hs).2.2 (encode i) (by omega) ⟨Nat.zero_le _, hni, hel⟩

end Thousand.Logic3BlumSpeedup
