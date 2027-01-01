/-! Payment ledger over accounts `0 … n-1`. A transfer carries an id and may be submitted
any number of times. -/
namespace Ledger

structure Transfer where
  id : Nat
  src : Nat
  dst : Nat
  amount : Int

structure State where
  balance : Nat → Int
  done : List Nat

def accepts (n : Nat) (s : State) (t : Transfer) : Bool :=
  !s.done.contains t.id && decide (t.src < n) && decide (t.dst < n) && decide (t.src ≠ t.dst)
    && decide (0 < t.amount) && decide (t.amount ≤ s.balance t.src)

def submit (n : Nat) (s : State) (t : Transfer) : State :=
  if accepts n s t then
    { balance := fun a => if a = t.src then s.balance a - t.amount
                          else if a = t.dst then s.balance a + t.amount else s.balance a
      done := t.id :: s.done }
  else s

def run (n : Nat) (s : State) (ts : List Transfer) : State := ts.foldl (submit n) s

def total : Nat → (Nat → Int) → Int
  | 0, _ => 0
  | n + 1, b => total n b + b n

theorem total_move (b : Nat → Int) (src dst : Nat) (x : Int) (ne : src ≠ dst) (n : Nat) :
    total n (fun a => if a = src then b a - x else if a = dst then b a + x else b a)
      = total n b + (if src < n then -x else 0) + (if dst < n then x else 0) := by
  induction n with
  | zero => simp [total]
  | succ n ih => simp only [total, ih]; grind

theorem accepted {n : Nat} {s : State} {t : Transfer} (h : accepts n s t = true) :
    t.id ∉ s.done ∧ t.src < n ∧ t.dst < n ∧ t.src ≠ t.dst ∧ 0 < t.amount ∧ t.amount ≤ s.balance t.src := by
  simpa [accepts, and_assoc] using h

/-- Money is neither created nor destroyed. -/
theorem total_conserved (n : Nat) (ts : List Transfer) (s : State) :
    total n (run n s ts).balance = total n s.balance := by
  induction ts generalizing s with
  | nil => rfl
  | cons t ts ih =>
    rw [run, List.foldl_cons, ← run, ih]
    unfold submit; split
    · rename_i h
      obtain ⟨_, h1, h2, h3, _⟩ := accepted h
      simp only [total_move _ _ _ _ h3]; grind
    · rfl

/-- No account is ever overdrawn. -/
theorem never_overdrawn (n : Nat) (ts : List Transfer) (s : State) (h : ∀ a, 0 ≤ s.balance a) (a : Nat) :
    0 ≤ (run n s ts).balance a := by
  induction ts generalizing s with
  | nil => exact h a
  | cons t ts ih =>
    refine ih (submit n s t) fun b => ?_
    unfold submit; split
    · rename_i ok
      obtain ⟨_, _, _, _, _, _⟩ := accepted ok
      have := h b
      simp only; split
      · subst_vars; omega
      · split <;> omega
    · exact h b

theorem done_mono (n : Nat) (ts : List Transfer) (s : State) {i : Nat} (h : i ∈ s.done) :
    i ∈ (run n s ts).done := by
  induction ts generalizing s with
  | nil => exact h
  | cons t ts ih =>
    refine ih (submit n s t) ?_
    unfold submit; split <;> simp [h]

/-- **At most once.** After a transfer is accepted, submitting its id again has no effect,
however much happened in between and whatever else the resubmission says. -/
theorem at_most_once (n : Nat) (s : State) (t t' : Transfer) (between : List Transfer)
    (ok : accepts n s t = true) (same : t'.id = t.id) :
    submit n (run n (submit n s t) between) t' = run n (submit n s t) between := by
  have h : t.id ∈ (run n (submit n s t) between).done :=
    done_mono n between _ (by simp [submit, ok])
  have : accepts n (run n (submit n s t) between) t' = false := by
    simp [accepts, same, h]
  rw [submit, this]; simp

/-- `n`, `n` opening balances, then `id, src, dst, amount` per submission: closing balances. -/
def conform : List Int → List Int
  | n :: rest =>
    let n := n.toNat
    let rec transfers : List Int → List Transfer
      | i :: a :: b :: x :: r => ⟨i.toNat, a.toNat, b.toNat, x⟩ :: transfers r
      | _ => []
    let s := run n ⟨fun a => rest.getD a 0, []⟩ (transfers (rest.drop n))
    (List.range n).map s.balance
  | _ => []

end Ledger
