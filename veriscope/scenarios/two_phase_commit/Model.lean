/-! Two-phase commit for `n` participants. An action that is not enabled changes nothing, so a
list of actions is any interleaving, with any delay, loss (the action never comes), duplication
or crash (a party takes no further action) of messages and parties. -/
namespace TwoPhaseCommit

inductive Phase
  | working | prepared | committed | aborted
deriving DecidableEq, Repr

structure State where
  phase : Nat → Phase
  vote : Nat → Bool               -- "prepared" messages sent
  decision : Option Bool          -- the coordinator's broadcast, if any

inductive Action
  | prepare (i : Nat)             -- participant votes yes
  | refuse (i : Nat)              -- participant aborts on its own, before voting
  | decideCommit                  -- coordinator, once all have voted yes
  | decideAbort                   -- coordinator, at any time before deciding
  | learn (i : Nat)               -- participant receives the decision

def init : State := ⟨fun _ => .working, fun _ => false, none⟩

def set (f : Nat → α) (i : Nat) (v : α) : Nat → α := fun j => if j = i then v else f j

def step (n : Nat) (s : State) : Action → State
  | .prepare i =>
    if s.phase i = .working then { s with phase := set s.phase i .prepared, vote := set s.vote i true } else s
  | .refuse i =>
    if s.phase i = .working then { s with phase := set s.phase i .aborted } else s
  | .decideCommit =>
    if s.decision = none ∧ (List.range n).all s.vote = true then { s with decision := some true } else s
  | .decideAbort =>
    if s.decision = none then { s with decision := some false } else s
  | .learn i =>
    match s.decision with
    | some true => if s.phase i = .prepared then { s with phase := set s.phase i .committed } else s
    | some false => if s.phase i = .committed then s else { s with phase := set s.phase i .aborted }
    | none => s

def run (n : Nat) (s : State) (as : List Action) : State := as.foldl (step n) s

theorem run_append (n : Nat) (s : State) (as bs : List Action) :
    run n s (as ++ bs) = run n (run n s as) bs := List.foldl_append

structure Inv (n : Nat) (s : State) : Prop where
  commit_votes : s.decision = some true → ∀ i, i < n → s.vote i = true
  vote_phase : ∀ i, s.vote i = true → s.phase i ≠ .working
  voter_abort : ∀ i, s.vote i = true → s.phase i = .aborted → s.decision = some false
  committed : ∀ i, s.phase i = .committed → s.decision = some true

theorem step_inv {n : Nat} {s : State} (h : Inv n s) (a : Action) : Inv n (step n s a) := by
  obtain ⟨h1, h2, h3, h4⟩ := h
  cases a <;> simp only [step] <;> (repeat' split) <;>
    (constructor <;> grind [set])

theorem run_inv (n : Nat) (as : List Action) : Inv n (run n init as) := by
  have : ∀ s, Inv n s → Inv n (run n s as) := by
    induction as with
    | nil => exact fun _ h => h
    | cons a as ih => exact fun s h => ih _ (step_inv h a)
  exact this _ ⟨by simp [init], by simp [init], by simp [init], by simp [init]⟩

/-- **Agreement**, for any number of participants and any interleaving, loss or crash:
never one committed and another aborted. -/
theorem agreement (n : Nat) (as : List Action) (i j : Nat) (hj : j < n)
    (ci : (run n init as).phase i = .committed) : (run n init as).phase j ≠ .aborted := by
  intro aj
  have h := run_inv n as
  have d := h.committed i ci
  have := h.voter_abort j (h.commit_votes d j hj) aj
  simp [d] at this

/-- Commit is reachable, so agreement does not hold merely because nothing ever commits. -/
theorem can_commit :
    let s := run 2 init [.prepare 0, .prepare 1, .decideCommit, .learn 0, .learn 1]
    s.phase 0 = .committed ∧ s.phase 1 = .committed := by decide

def isParticipant : Action → Bool
  | .decideCommit | .decideAbort => false
  | _ => true

/-- **Blocking**: if the coordinator crashes after all have voted, nothing the participants do
ever takes them out of `prepared`. This is a limit of the protocol, not of the proof. -/
theorem blocks_without_coordinator (n : Nat) :
    ∃ as, ∀ bs, bs.all isParticipant = true → ∀ i, i < n →
      (run n init (as ++ bs)).phase i = .prepared := by
  refine ⟨(List.range n).map .prepare, fun bs hb i hi => ?_⟩
  have voted : ∀ m, (∀ i, i < m → (run n init ((List.range m).map .prepare)).phase i = .prepared) ∧
      (∀ i, m ≤ i → (run n init ((List.range m).map .prepare)).phase i = .working) ∧
      (run n init ((List.range m).map .prepare)).decision = none := by
    intro m
    induction m with
    | zero => simp [run, init]
    | succ m ih =>
      obtain ⟨a, b, c⟩ := ih
      rw [List.range_succ, List.map_append, run_append]
      generalize run n init ((List.range m).map .prepare) = s at *
      simp only [List.map_cons, List.map_nil, run, List.foldl_cons, List.foldl_nil, step,
        b m (Nat.le_refl m), ite_true, set]
      refine ⟨fun i h => ?_, fun i h => ?_, c⟩
      · split
        · rfl
        · exact a i (by omega)
      · rw [ite_eq_right (by omega)]; exact b i (by omega)
  have stuck : ∀ bs s, bs.all isParticipant = true → s.phase i = .prepared → s.decision = none →
      (run n s bs).phase i = .prepared := by
    intro bs
    induction bs with
    | nil => exact fun _ _ h _ => h
    | cons b bs ih =>
      intro s hb hp hd
      simp only [List.all_cons, Bool.and_eq_true] at hb
      refine ih (step n s b) hb.2 ?_ ?_ <;>
        (cases b <;> simp_all [step, isParticipant] <;> (repeat' split) <;> simp_all [set] <;> grind)
  rw [run_append]
  exact stuck bs _ hb ((voted n).1 i hi) (voted n).2.2

/-- `n`, then `kind, i` pairs (0 prepare, 1 refuse, 2 commit, 3 abort, 4 learn): each
participant's phase (0 working … 3 aborted). -/
def conform : List Int → List Int
  | n :: rest =>
    let n := n.toNat
    let rec actions : List Int → List Action
      | k :: i :: r =>
        (match k with
          | 0 => .prepare i.toNat | 1 => .refuse i.toNat | 2 => .decideCommit
          | 3 => .decideAbort | _ => .learn i.toNat) :: actions r
      | _ => []
    let s := run n init (actions rest)
    (List.range n).map fun i => match s.phase i with
      | .working => 0 | .prepared => 1 | .committed => 2 | .aborted => 3
  | _ => []

end TwoPhaseCommit
