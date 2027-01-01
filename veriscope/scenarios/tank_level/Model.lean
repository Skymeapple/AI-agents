/-! Tank filled by an on/off pump under hysteresis control, drained by an unpredictable demand
and read by a sensor with bounded error. Levels in millimetres, one control period per step. -/
namespace TankLevel

structure Plant where
  lo : Int      -- switch on at or below this reading
  hi : Int      -- switch off at or above this reading
  inflow : Int  -- rise per step while the pump runs
  demand : Int  -- largest fall per step
  err : Int     -- largest sensor error

structure State where
  level : Int
  on : Bool

/-- What the world does in one step: the true outflow and the sensor error. -/
structure Env where
  out : Int
  err : Int

def Env.Ok (P : Plant) (e : Env) : Prop :=
  0 ≤ e.out ∧ e.out ≤ P.demand ∧ -P.err ≤ e.err ∧ e.err ≤ P.err

def control (P : Plant) (on : Bool) (reading : Int) : Bool :=
  if reading ≤ P.lo then true else if P.hi ≤ reading then false else on

def step (P : Plant) (s : State) (e : Env) : State :=
  let on := control P s.on (s.level + e.err)
  ⟨s.level + (if on then P.inflow else 0) - e.out, on⟩

def run (P : Plant) (s : State) (es : List Env) : State := es.foldl (step P) s

def Safe (P : Plant) (s : State) : Prop :=
  P.lo - P.err - P.demand ≤ s.level ∧ s.level ≤ P.hi + P.err + P.inflow

theorem step_safe {P : Plant} (pump : P.demand ≤ P.inflow) (band : P.lo ≤ P.hi)
    {s : State} {e : Env} (he : e.Ok P) (h : Safe P s) : Safe P (step P s e) := by
  obtain ⟨_, _, _, _⟩ := he
  obtain ⟨_, _⟩ := h
  simp only [Safe, step, control]
  by_cases h1 : s.level + e.err ≤ P.lo
  · simp only [h1, ite_true]; omega
  · by_cases h2 : P.hi ≤ s.level + e.err
    · simp only [h1, h2, ite_true, ite_false]; constructor <;> simp <;> omega
    · simp only [h1, h2, ite_false]; cases s.on <;> simp <;> omega

/-- **Always in range**, for any length of time and any demand and sensor error within bounds. -/
theorem always_safe {P : Plant} (pump : P.demand ≤ P.inflow) (band : P.lo ≤ P.hi)
    (es : List Env) (ok : ∀ e ∈ es, e.Ok P) {s : State} (h : Safe P s) : Safe P (run P s es) := by
  induction es generalizing s with
  | nil => exact h
  | cons e es ih =>
    exact ih (fun e h => ok e (by simp [h])) (step_safe pump band (ok e (by simp)) h)

/-- The pump condition is necessary: if demand can exceed inflow, no lower limit holds. -/
theorem undersized_pump_fails {P : Plant} (small : P.inflow < P.demand) (pos : 0 ≤ P.inflow)
    (err : 0 ≤ P.err) (s : State) (limit : Int) :
    ∃ es, (∀ e ∈ es, e.Ok P) ∧ (run P s es).level < limit := by
  have fall : ∀ (n : Nat) (s : State),
      (run P s (List.replicate n ⟨P.demand, 0⟩)).level ≤ s.level - n := by
    intro n
    induction n with
    | zero => intro s; simp [run]
    | succ n ih =>
      intro s
      have h1 := ih (step P s ⟨P.demand, 0⟩)
      have h2 : (step P s ⟨P.demand, 0⟩).level ≤ s.level - 1 := by
        simp only [step]; split <;> omega
      simp only [run, List.replicate_succ, List.foldl_cons] at *
      omega
  refine ⟨List.replicate (s.level - limit + 1).toNat ⟨P.demand, 0⟩, fun e he => ?_, ?_⟩
  · rw [(List.mem_replicate.mp he).2]; simp only [Env.Ok]; omega
  · have := fall (s.level - limit + 1).toNat s; omega

/-- `lo, hi, inflow, level, on`, then `out, err` pairs: the level after each step. -/
def conform : List Int → List Int
  | lo :: hi :: inflow :: level :: on :: rest =>
    let P : Plant := ⟨lo, hi, inflow, 0, 0⟩
    let rec go (s : State) : List Int → List Int
      | o :: e :: r => let s' := step P s ⟨o, e⟩; s'.level :: go s' r
      | _ => []
    go ⟨level, on == 1⟩ rest
  | _ => []

end TankLevel
