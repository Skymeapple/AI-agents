/-! Bonferroni correction on a finite probability space: a list of outcomes with weights.
`p i ω` is the p-value of test `i` in outcome `ω`. Nothing is assumed about dependence. -/
namespace MultipleTesting

/-- Probability of an event: total weight of its outcomes. -/
def prob {Ω : Type} (space : List (Rat × Ω)) (E : Ω → Bool) : Rat :=
  space.foldr (fun o acc => (if E o.2 then o.1 else 0) + acc) 0

def Weights {Ω : Type} (space : List (Rat × Ω)) : Prop := ∀ o ∈ space, 0 ≤ o.1

/-- Is some true null hypothesis among the first `m` rejected at level `t`? -/
def falseRejection {Ω : Type} (null : Nat → Bool) (p : Nat → Ω → Rat) (t : Rat) (m : Nat) (ω : Ω) : Bool :=
  (List.range m).any fun i => null i && decide (p i ω ≤ t)

theorem prob_nonneg {Ω : Type} {space : List (Rat × Ω)} (hw : Weights space) (E : Ω → Bool) :
    0 ≤ prob space E := by
  induction space with
  | nil => simp [prob]
  | cons o os ih =>
    have h1 := hw o (by simp)
    have h2 := ih fun o h => hw o (by simp [h])
    simp only [prob, List.foldr_cons] at *
    split <;> grind

theorem prob_or {Ω : Type} {space : List (Rat × Ω)} (hw : Weights space) (E F : Ω → Bool) :
    prob space (fun ω => E ω || F ω) ≤ prob space E + prob space F := by
  induction space with
  | nil => simp only [prob, List.foldr_nil]; grind
  | cons o os ih =>
    have h1 := hw o (by simp)
    have h2 := ih fun o h => hw o (by simp [h])
    simp only [prob, List.foldr_cons] at *
    rcases Bool.eq_false_or_eq_true (E o.2) with e | e <;>
      rcases Bool.eq_false_or_eq_true (F o.2) with f | f <;> simp [e, f] <;> grind

/-- Union bound over the true nulls, whatever the dependence between tests. -/
theorem union_bound {Ω : Type} {space : List (Rat × Ω)} (hw : Weights space) (null : Nat → Bool)
    (p : Nat → Ω → Rat) (t : Rat) (ht : 0 ≤ t)
    (valid : ∀ i, null i = true → prob space (fun ω => decide (p i ω ≤ t)) ≤ t) (m : Nat) :
    prob space (falseRejection null p t m) ≤ m * t := by
  induction m with
  | zero =>
    have : prob space (falseRejection null p t 0) = 0 := by
      clear hw valid
      induction space with
      | nil => rfl
      | cons o os ih => simp only [prob, List.foldr_cons] at *; rw [ih]; simp [falseRejection]; grind
    rw [this]; simp
  | succ m ih =>
    have split : falseRejection null p t (m + 1) =
        fun ω => falseRejection null p t m ω || (null m && decide (p m ω ≤ t)) := by
      funext ω; simp [falseRejection, List.range_succ]
    have one : prob space (fun ω => null m && decide (p m ω ≤ t)) ≤ t := by
      cases h : null m with
      | true => simpa using valid m h
      | false =>
        have : prob space (fun _ => false) = 0 := by
          clear hw valid ih split
          induction space with
          | nil => rfl
          | cons o os ih => simp only [prob, List.foldr_cons] at *; rw [ih]; simp; grind
        simpa [this] using ht
    have := prob_or hw (falseRejection null p t m) (fun ω => null m && decide (p m ω ≤ t))
    rw [split]; push_cast; grind

/-- **Bonferroni.** Testing `m > 0` hypotheses at `α / m` keeps the chance of any false
rejection at or below `α`. -/
theorem bonferroni {Ω : Type} {space : List (Rat × Ω)} (hw : Weights space) (null : Nat → Bool)
    (p : Nat → Ω → Rat) (α : Rat) (hα : 0 ≤ α) (m : Nat) (hm : 0 < m)
    (valid : ∀ i, null i = true → prob space (fun ω => decide (p i ω ≤ α / m)) ≤ α / m) :
    prob space (falseRejection null p (α / m) m) ≤ α := by
  have hm' : (0 : Rat) < m := by exact_mod_cast hm
  have hq : 0 ≤ α / (m : Rat) := by
    rw [Rat.div_def]; exact Rat.mul_nonneg hα (Rat.le_of_lt (Rat.inv_pos.mpr hm'))
  have h := union_bound hw null p (α / m) hq valid m
  have e : (m : Rat) * (α / m) = α := by
    rw [Rat.mul_comm]; exact Rat.div_mul_cancel (by grind)
  rwa [e] at h

/-- Two independent tests of true nulls, each rejecting with chance 1/20. -/
def twoTests : List (Rat × (Bool × Bool)) :=
  [(1/400, (true, true)), (19/400, (true, false)), (19/400, (false, true)), (361/400, (false, false))]

/-- Without the correction the error rate is exceeded: 39/400 instead of 1/20. -/
theorem uncorrected_fails :
    prob twoTests (fun ω => ω.1) = 1/20 ∧ prob twoTests (fun ω => ω.2) = 1/20 ∧
      prob twoTests (fun ω => ω.1 || ω.2) = 39/400 := by
  decide +kernel

/-- `m`, `α` as a fraction, then per outcome a weight and `m` p-values, all in units of 1/1000,
every hypothesis a true null: the family-wise error rate of the corrected procedure. -/
def conform : List Int → List Int
  | m :: an :: ad :: rest =>
    let m := m.toNat
    let k := rest.length / (m + 1)
    let space : List (Rat × Nat) :=
      (List.range k).map fun o => ((rest.getD (o * (m + 1)) 0 : Rat) / 1000, o)
    let p := fun i o => ((rest.getD (o * (m + 1) + 1 + i) 0 : Int) : Rat) / 1000
    let r := prob space (falseRejection (fun _ => true) p ((an / ad : Rat) / m) m)
    [r.num, r.den]
  | _ => []

end MultipleTesting
