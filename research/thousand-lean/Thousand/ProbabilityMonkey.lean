import Mathlib.Probability.BorelCantelli
import Mathlib.Probability.IdentDistrib
import Mathlib.Probability.Independence.InfinitePi
import Mathlib.Tactic

/-!
# The infinite monkey theorem
-/

open MeasureTheory ProbabilityTheory Filter Set
open scoped ENNReal

namespace Thousand.Monkey

variable {Ω A : Type*} [MeasurableSpace Ω] {P : Measure Ω} [MeasurableSpace A]
  [MeasurableSingletonClass A] {X : ℕ → Ω → A}

/-- The word `w` is typed from position `k` on. -/
def TypedAt (X : ℕ → Ω → A) (w : List A) (k : ℕ) (ω : Ω) : Prop :=
  ∀ i : Fin w.length, X (k + i) ω = w.get i

/-- The infinite monkey theorem for one word. -/
theorem ae_frequently_typedAt (hm : ∀ n, Measurable (X n)) (hi : iIndepFun X P)
    (hd : ∀ n, IdentDistrib (X n) (X 0) P P) (w : List A) (hw : ∀ a ∈ w, P (X 0 ⁻¹' {a}) ≠ 0) :
    ∀ᵐ ω ∂P, ∃ᶠ k in atTop, TypedAt X w k ω := by
  have := hi.isProbabilityMeasure
  set L := w.length + 1
  -- the blocks `[L m, L m + length w)` are disjoint, so the block events are independent
  have hinj : Function.Injective fun q : ℕ × Fin w.length => L * q.1 + (q.2 : ℕ) := by
    rintro ⟨m, i⟩ ⟨n, j⟩ h
    have hi' : (i : ℕ) < L := i.2.trans (Nat.lt_succ_self _)
    have hj' : (j : ℕ) < L := j.2.trans (Nat.lt_succ_self _)
    have e1 := congrArg (· / L) h
    have e2 := congrArg (· % L) h
    have hL : 0 < L := Nat.succ_pos _
    simp only [Nat.mul_add_div hL, Nat.div_eq_of_lt hi', Nat.div_eq_of_lt hj', Nat.mul_add_mod,
      Nat.mod_eq_of_lt hi', Nat.mod_eq_of_lt hj', add_zero] at e1 e2
    exact Prod.ext e1 (Fin.ext e2)
  have hprod (T : Finset (ℕ × Fin w.length)) :
      P (⋂ q ∈ T, X (L * q.1 + q.2) ⁻¹' {w.get q.2}) = ∏ q ∈ T, P (X 0 ⁻¹' {w.get q.2}) := by
    refine ((hi.precomp hinj).measure_inter_preimage_eq_mul T
      (sets := fun q => {w.get q.2}) fun i _ => measurableSet_singleton _).trans
      (Finset.prod_congr rfl fun q _ => ?_)
    exact (hd _).measure_mem_eq (measurableSet_singleton _)
  let E : ℕ → Set Ω := fun m => {ω | TypedAt X w (L * m) ω}
  have hE (m : ℕ) : E m = ⋂ i : Fin w.length, X (L * m + i) ⁻¹' {w.get i} := by
    ext ω; simp [E, TypedAt]
  have hmeas (m : ℕ) : MeasurableSet (E m) := by
    rw [hE]; exact MeasurableSet.iInter fun i => hm _ (measurableSet_singleton _)
  have hprob (m : ℕ) : P (E m) = ∏ i : Fin w.length, P (X 0 ⁻¹' {w.get i}) := by
    have h := hprod ({m} ×ˢ Finset.univ)
    rw [Finset.prod_product, Finset.prod_singleton] at h
    rw [hE, ← h]
    congr 1; ext ω; simp
  have hpos : ∏ i : Fin w.length, P (X 0 ⁻¹' {w.get i}) ≠ 0 :=
    Finset.prod_ne_zero_iff.2 fun i _ => hw _ (List.get_mem _ _)
  have hind : iIndepSet E P := by
    rw [iIndepSet_iff_meas_biInter hmeas]
    intro S
    have h := hprod (S ×ˢ Finset.univ)
    rw [Finset.prod_product] at h
    rw [Finset.prod_congr rfl fun m _ => hprob m, ← h]
    congr 1; ext ω; simp only [hE]; simp; tauto
  have hlim := measure_limsup_eq_one hmeas hind (by
    simp only [hprob]; exact ENNReal.tsum_const_eq_top_of_ne_zero hpos)
  have hae : ∀ᵐ ω ∂P, ω ∈ limsup E atTop :=
    (prob_compl_eq_zero_iff (MeasurableSet.measurableSet_limsup hmeas)).2 hlim
  filter_upwards [hae] with ω hω
  rw [mem_limsup_iff_frequently_mem] at hω
  rw [frequently_atTop] at hω ⊢
  intro a
  obtain ⟨b, hb, h⟩ := hω a
  exact ⟨L * b, hb.trans (by simp only [L]; nlinarith), h⟩

/-- Q487132, **Infinite monkey theorem**: let `X 0, X 1, …` be independent, identically distributed
random letters from a countable alphabet `A`, in which every letter has positive probability (a monkey
hitting typewriter keys at random). Then almost surely every finite word `w` is typed, and even at
infinitely many positions. -/
theorem infinite_monkey [Countable A] (hm : ∀ n, Measurable (X n)) (hi : iIndepFun X P)
    (hd : ∀ n, IdentDistrib (X n) (X 0) P P) (hpos : ∀ a, P (X 0 ⁻¹' {a}) ≠ 0) :
    ∀ᵐ ω ∂P, ∀ w : List A, ∃ᶠ k in atTop, TypedAt X w k ω :=
  ae_all_iff.2 fun w => ae_frequently_typedAt hm hi hd w fun a _ => hpos a

end Thousand.Monkey
