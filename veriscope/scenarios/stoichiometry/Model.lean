/-! Reaction balancing. Species `s < n` contains `A s e` atoms of element `e`; charge is treated
as one more element. A reaction is its net coefficients: negative consumed, positive produced. -/
namespace Stoichiometry

/-- `f 0 + … + f (n-1)` -/
def sum : Nat → (Nat → Int) → Int
  | 0, _ => 0
  | n + 1, f => sum n f + f n

theorem sum_add_mul (n : Nat) (f g : Nat → Int) (k : Int) :
    sum n (fun s => f s + k * g s) = sum n f + k * sum n g := by
  induction n with
  | zero => simp [sum]
  | succ n ih => simp only [sum, ih]; grind

/-- Amount of element `e` in a mixture. -/
def total (n : Nat) (A : Nat → Nat → Int) (x : Nat → Int) (e : Nat) : Int :=
  sum n fun s => x s * A s e

/-- The checker: every one of the `m` elements nets to zero. -/
def balanced (n m : Nat) (A : Nat → Nat → Int) (ν : Nat → Int) : Bool :=
  (List.range m).all fun e => total n A ν e == 0

/-- The reaction advances by `k` (backwards if negative). -/
def fire (x ν : Nat → Int) (k : Int) : Nat → Int := fun s => x s + k * ν s

theorem total_fire (n : Nat) (A : Nat → Nat → Int) (x ν : Nat → Int) (k : Int) (e : Nat) :
    total n A (fire x ν k) e = total n A x e + k * total n A ν e := by
  simp only [total, fire, ← sum_add_mul]; congr; funext s; grind

theorem balanced_iff (n m : Nat) (A : Nat → Nat → Int) (ν : Nat → Int) :
    balanced n m A ν = true ↔ ∀ e, e < m → total n A ν e = 0 := by
  simp [balanced]

/-- Any sequence of accepted reactions, to any extents, conserves every element and the charge. -/
theorem conserved (n m : Nat) (A : Nat → Nat → Int) (steps : List ((Nat → Int) × Int))
    (ok : ∀ r ∈ steps, balanced n m A r.1 = true) (x : Nat → Int) (e : Nat) (he : e < m) :
    total n A (steps.foldl (fun x r => fire x r.1 r.2) x) e = total n A x e := by
  induction steps generalizing x with
  | nil => rfl
  | cons r rs ih =>
    rw [List.foldl_cons, ih (fun r h => ok r (by simp [h])), total_fire,
      (balanced_iff n m A r.1).mp (ok r (by simp)) e he]
    simp

/-- Nothing is rejected without cause: a rejected reaction changes some element. -/
theorem rejected_changes (n m : Nat) (A : Nat → Nat → Int) (ν : Nat → Int)
    (bad : balanced n m A ν = false) (x : Nat → Int) :
    ∃ e, e < m ∧ total n A (fire x ν 1) e ≠ total n A x e := by
  have h : ¬ ∀ e, e < m → total n A ν e = 0 := by
    rw [← balanced_iff]; simp [bad]
  simp only [Classical.not_forall] at h
  obtain ⟨e, he, h⟩ := h
  exact ⟨e, he, by rw [total_fire]; omega⟩

/-- `n, m`, the `n × m` matrix by rows, then `ν`: the verdict, then the net of each element. -/
def conform : List Int → List Int
  | n :: m :: rest =>
    let n := n.toNat
    let m := m.toNat
    let A := fun s e => rest.getD (s * m + e) 0
    let ν := fun s => rest.getD (n * m + s) 0
    (if balanced n m A ν then 1 else 0) :: (List.range m).map (total n A ν)
  | _ => []

end Stoichiometry
