/-!
# Appending lists

Two facts about `++` proved by induction on the first list.
-/

/-- Appending the empty list on the right changes nothing. -/
theorem append_nil' (xs : List Nat) : xs ++ [] = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [List.cons_append, ih]

/-- The length of an appended list is the sum of the lengths. -/
theorem length_append' (xs ys : List Nat) : (xs ++ ys).length = xs.length + ys.length := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    simp [List.length_cons, ih]
    omega
