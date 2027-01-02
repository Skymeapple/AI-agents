import Thousand.Logic3BlumSpeedup
import Thousand.Logic3RiceShapiro

/-! # Blum's compression theorem -/

open Nat.Partrec Thousand.Logic3BlumSpeedup

namespace Thousand.Logic4Compression

/-- The complexity class of the (possibly partial) bound `f`: all total functions that have a program whose cost is at
most `f x` for almost all `x` (where `f x` is undefined there is no condition). -/
def Class (M : BlumMeasure) (f : ℕ →. ℕ) : Set (ℕ → ℕ) :=
  {g | ∃ c : Code, c.eval = (g : ℕ →. ℕ) ∧ ∀ᶠ x in Filter.atTop, ∀ y ∈ f x, ∃ n ∈ M.Φ c x, n ≤ y}

/-- Bounded search for a decidable condition. -/
theorem search {α : Type*} [Primcodable α] {d : α × ℕ → Bool} (hd : Computable d) :
    Computable fun p : α × ℕ => Nat.rec (motive := fun _ => Bool) (d (p.1, 0)) (fun n b => b || d (p.1, n + 1)) p.2 := by
  have h3 : Computable fun p : α × ℕ => d (p.1, 0) := hd.comp (Computable.fst.pair (Computable.const 0))
  have h4 : Computable₂ fun (p : α × ℕ) (q : ℕ × Bool) => q.2 || d (p.1, q.1 + 1) :=
    Primrec.or.to_comp.comp (Computable.snd.comp Computable.snd)
      (hd.comp ((Computable.fst.comp Computable.fst).pair (Computable.succ.comp (Computable.fst.comp Computable.snd))))
  exact Computable.nat_rec Computable.snd h3 h4

theorem search_eq {α : Type*} (d : α × ℕ → Bool) (a : α) (k : ℕ) :
    Nat.rec (motive := fun _ => Bool) (d (a, 0)) (fun n b => b || d (a, n + 1)) k = true ↔ ∃ n, d (a, n) = true ∧ n ≤ k := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [Bool.or_eq_true, ih]
    constructor
    · rintro (⟨n, hn, h⟩ | h)
      · exact ⟨n, hn, by omega⟩
      · exact ⟨k + 1, h, le_rfl⟩
    · rintro ⟨n, hn, hk⟩
      rcases Nat.lt_or_ge k n with h | h
      · rw [show k + 1 = n by omega]; exact .inr hn
      · exact .inl ⟨n, hn, h⟩

/-- The decision whether the cost of `c` on `x` is at most `y`. -/
theorem le_dec (M : BlumMeasure) : ComputablePred fun p : (Code × ℕ) × ℕ => ∃ n ∈ M.Φ p.1.1 p.1.2, n ≤ p.2 := by
  classical
  refine ComputablePred.computable_iff.2 ⟨_, search M.dec.decide, funext fun p => propext ?_⟩
  refine Iff.trans ?_ (search_eq (fun p : (Code × ℕ) × ℕ => decide (p.2 ∈ M.Φ p.1.1 p.1.2)) p.1 p.2).symm
  simp only [decide_eq_true_iff]

open Classical in
/-- The diagonal function: on `x = ⟨j, n⟩` it differs from the program `j` if the cost of `j` on `x` is within the bound. -/
noncomputable def diag (M : BlumMeasure) (i : Code) (x : ℕ) : Part ℕ :=
  (i.eval x).bind fun y => if ∃ n ∈ M.Φ (Denumerable.ofNat Code x.unpair.1) x, n ≤ y then
    ((Denumerable.ofNat Code x.unpair.1).eval x).map Nat.succ else Part.some 0

theorem diag_partrec (M : BlumMeasure) : Partrec₂ (diag M) := by
  classical
  have hj : Computable fun q : (Code × ℕ) × ℕ => Denumerable.ofNat Code q.1.2.unpair.1 :=
    (Computable.ofNat Code).comp (Computable.fst.comp (Computable.unpair.comp (Computable.snd.comp Computable.fst)))
  have hx : Computable fun q : (Code × ℕ) × ℕ => q.1.2 := Computable.snd.comp Computable.fst
  have h1 : Partrec fun q : (Code × ℕ) × ℕ =>
      cond (decide (∃ n ∈ M.Φ (Denumerable.ofNat Code q.1.2.unpair.1) q.1.2, n ≤ q.2))
        (((Denumerable.ofNat Code q.1.2.unpair.1).eval q.1.2).map Nat.succ) (Part.some 0) := by
    refine Partrec.cond ((le_dec M).decide.comp ((hj.pair hx).pair Computable.snd)) ?_ (Computable.const 0)
    exact (Code.eval_part.comp hj hx).map (Computable.succ.comp Computable.snd).to₂
  have h2 : Partrec fun p : Code × ℕ => p.1.eval p.2 := Code.eval_part
  refine (h2.bind h1.to₂).of_eq fun p => ?_
  rw [diag]
  congr 1
  funext y
  rw [Bool.cond_decide]

theorem diag_dom (M : BlumMeasure) (i : Code) (x : ℕ) : (diag M i x).Dom ↔ (i.eval x).Dom := by
  rw [diag, Part.bind_dom]
  refine ⟨fun h => h.1, fun h => ⟨h, ?_⟩⟩
  split_ifs with h'
  · obtain ⟨n, hn, -⟩ := h'
    exact (M.dom _ _).1 (Part.dom_iff_mem.2 ⟨n, hn⟩)
  · trivial

/-- Q5157054, **compression theorem** (Blum): for every Blum complexity measure there is a computable function `f` on programs
such that `f i` computes a function with the same domain as the function computed by `i`, and, if this function is total,
then the complexity class of the bound computed by `i` is strictly smaller than that of the bound computed by `f i`. -/
theorem compression (M : BlumMeasure) : ∃ f : Code → Code, Computable f ∧
    (∀ i x, ((f i).eval x).Dom ↔ (i.eval x).Dom) ∧
    ∀ i, (∀ x, (i.eval x).Dom) → Class M i.eval ⊂ Class M (f i).eval := by
  classical
  obtain ⟨h, hh, hd⟩ := Logic3RiceShapiro.smn (diag_partrec M)
  have hG : Partrec₂ fun (i : Code) (x : ℕ) => (i.eval x).bind fun y => (M.Φ (h i) x).map fun n => y + n := by
    have h1 : Partrec fun p : Code × ℕ => p.1.eval p.2 := Code.eval_part
    have h2 : Partrec fun q : (Code × ℕ) × ℕ => (M.Φ (h q.1.1) q.1.2).map fun n => q.2 + n := by
      have h3 : Partrec fun q : (Code × ℕ) × ℕ => M.Φ (h q.1.1) q.1.2 :=
        M.partrec.comp (hh.comp (Computable.fst.comp Computable.fst)) (Computable.snd.comp Computable.fst)
      exact h3.map (Primrec.nat_add.to_comp.comp (Computable.snd.comp Computable.fst) Computable.snd).to₂
    exact h1.bind h2.to₂
  obtain ⟨f, hf, hfe⟩ := Logic3RiceShapiro.smn hG
  have hdom (i x) : ((f i).eval x).Dom ↔ (i.eval x).Dom := by
    rw [hfe]
    refine ⟨fun h => h.1, fun h' => ⟨h', ?_⟩⟩
    change (M.Φ (h i) x).Dom
    rw [M.dom, hd, diag_dom]; exact h'
  refine ⟨f, hf, hdom, fun i hi => ⟨?_, ?_⟩⟩
  · rintro g ⟨c, hc, hb⟩
    refine ⟨c, hc, hb.mono fun x hx y hy => ?_⟩
    rw [hfe] at hy
    obtain ⟨a, ha, hy⟩ := Part.mem_bind_iff.1 hy
    obtain ⟨b, hb, rfl⟩ := (Part.mem_map_iff _).1 hy
    obtain ⟨n, hn, hna⟩ := hx a ha
    exact ⟨n, hn, by omega⟩
  · intro hsub
    have ht (x) : (diag M i x).Dom := (diag_dom M i x).2 (hi x)
    let g : ℕ → ℕ := fun x => (diag M i x).get (ht x)
    have hg : diag M i = (g : ℕ →. ℕ) := funext fun x => (Part.some_get (ht x)).symm
    have h1 : g ∈ Class M (f i).eval := by
      refine ⟨h i, by rw [hd, hg], .of_forall fun x y hy => ?_⟩
      rw [hfe] at hy
      obtain ⟨a, ha, hy⟩ := Part.mem_bind_iff.1 hy
      obtain ⟨b, hb, rfl⟩ := (Part.mem_map_iff _).1 hy
      exact ⟨b, hb, by omega⟩
    obtain ⟨c, hc, hb⟩ := hsub h1
    obtain ⟨N, hN⟩ := Filter.eventually_atTop.1 hb
    let x := Nat.pair (Encodable.encode c) N
    have hx : Denumerable.ofNat Code x.unpair.1 = c := by simp [x]
    have h2 := hN x (Nat.right_le_pair _ _) ((i.eval x).get (hi x)) (Part.get_mem _)
    have h3 : diag M i x = (c.eval x).map Nat.succ := by
      rw [diag, ← Part.some_get (hi x), Part.bind_some, hx, if_pos h2]
    rw [hg, hc] at h3
    have h4 : Part.some (g x) = Part.some (g x + 1) := by simpa using h3
    have := Part.some_inj.1 h4
    omega

end Thousand.Logic4Compression
