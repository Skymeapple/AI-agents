/-! Patient-controlled analgesia pump: doses on request, at most `cap` in any window of `W`
time units. Requests are arbitrary. Their times are readings of the pump's clock, which may
even jump backwards. -/
namespace InfusionPump

/-- A delivered or requested dose. -/
structure Dose where
  time : Nat
  amount : Nat

/-- Delivered doses, newest first. -/
abbrev History := List Dose

/-- Total delivered within the last `W` time units before `now`. Doses stamped later than `now`
count too: that is what keeps the limit when the clock has been set back. -/
def recent (W now : Nat) (h : History) : Nat :=
  ((h.filter fun d => now < d.time + W).map Dose.amount).sum

/-- Deliver in full, or not at all. -/
def request (W cap : Nat) (h : History) (d : Dose) : History :=
  if recent W d.time h + d.amount ≤ cap then d :: h else h

def runAll (W cap : Nat) (rs : List Dose) : History := rs.foldl (request W cap) []

/-- Total delivered in the window `[a, a + W)`. -/
def window (W a : Nat) (h : History) : Nat :=
  ((h.filter fun d => decide (a ≤ d.time) && decide (d.time < a + W)).map Dose.amount).sum

theorem window_le_recent (W a now : Nat) (h : History) (hn : now < a + W) :
    window W a h ≤ recent W now h := by
  induction h with
  | nil => simp [window, recent]
  | cons d h ih =>
    simp only [window, recent, List.filter_cons] at *
    split <;> split <;> simp_all <;> omega

theorem request_safe {W cap : Nat} {h : History} (s : ∀ a, window W a h ≤ cap) (d : Dose) (a : Nat) :
    window W a (request W cap h d) ≤ cap := by
  unfold request
  split
  case isFalse => exact s a
  case isTrue fits =>
    have old := s a
    simp only [window, List.filter_cons] at *
    split
    case isFalse => exact old
    case isTrue inside =>
      simp only [Bool.and_eq_true, decide_eq_true_eq] at inside
      have := window_le_recent W a d.time h inside.2
      simp only [window] at this
      simp only [List.map_cons, List.sum_cons]; omega

/-- **No overdose.** Whatever is requested, no window of length `W` ever holds more than `cap`. -/
theorem never_exceeds_cap (W cap : Nat) (rs : List Dose) (a : Nat) :
    window W a (runAll W cap rs) ≤ cap := by
  have : ∀ h, (∀ a, window W a h ≤ cap) → ∀ a, window W a (rs.foldl (request W cap) h) ≤ cap := by
    induction rs with
    | nil => exact fun _ s => s
    | cons r rs ih => exact fun h s => ih _ (request_safe s r)
  exact this [] (fun a => by simp [window]) a

/-- The pump is not safe by never delivering: a dose that fits is given. -/
theorem delivers_when_safe (W cap : Nat) (h : History) (d : Dose)
    (fits : recent W d.time h + d.amount ≤ cap) : request W cap h d = d :: h := by
  simp [request, fits]

/-- `W, cap`, then `time, amount` pairs: the delivered doses, oldest first. -/
def conform : List Int → List Int
  | W :: cap :: rest =>
    let rec pairs : List Int → List Dose
      | t :: a :: r => ⟨t.toNat, a.toNat⟩ :: pairs r
      | _ => []
    (runAll W.toNat cap.toNat (pairs rest)).reverse.flatMap fun d => [(d.time : Int), (d.amount : Int)]
  | _ => []

end InfusionPump
