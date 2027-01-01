/-! Discrete-time SIR over the rationals. `b = Δt·β/N` and `g = Δt·γ` are the per-step rates. -/
namespace Epidemic

structure State where
  s : Rat
  i : Rat
  r : Rat

def step (b g : Rat) (x : State) : State :=
  let new := b * x.s * x.i
  let out := g * x.i
  ⟨x.s - new, x.i + new - out, x.r + out⟩

def iterate (b g : Rat) : Nat → State → State
  | 0, x => x
  | n + 1, x => iterate b g n (step b g x)

def total (x : State) : Rat := x.s + x.i + x.r

def Valid (N : Rat) (x : State) : Prop := 0 ≤ x.s ∧ 0 ≤ x.i ∧ 0 ≤ x.r ∧ total x = N

/-- Population is conserved for every rate, sensible or not. -/
theorem population_conserved (b g : Rat) (n : Nat) (x : State) : total (iterate b g n x) = total x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih => rw [iterate, ih]; simp only [total, step]; grind

theorem step_valid {b g N : Rat} (hb : 0 ≤ b) (hbN : b * N ≤ 1) (hg : 0 ≤ g) (hg1 : g ≤ 1)
    {x : State} (h : Valid N x) : Valid N (step b g x) := by
  obtain ⟨hs, hi, hr, ht⟩ := h
  have hiN : x.i ≤ N := by simp only [total] at ht; grind
  have h1 : b * x.i ≤ b * N := Rat.mul_le_mul_of_nonneg_left hiN hb
  have h2 : 0 ≤ x.s * (1 - b * x.i) := Rat.mul_nonneg hs (by grind)
  have h3 : 0 ≤ b * x.s * x.i := Rat.mul_nonneg (Rat.mul_nonneg hb hs) hi
  have h4 : 0 ≤ (1 - g) * x.i := Rat.mul_nonneg (by grind) hi
  have h5 : 0 ≤ g * x.i := Rat.mul_nonneg hg hi
  refine ⟨?_, ?_, ?_, ?_⟩ <;> simp only [step, total] at * <;> grind

/-- If the step is small enough, no compartment is ever negative. -/
theorem stays_valid {b g N : Rat} (hb : 0 ≤ b) (hbN : b * N ≤ 1) (hg : 0 ≤ g) (hg1 : g ≤ 1)
    (n : Nat) {x : State} (h : Valid N x) : Valid N (iterate b g n x) := by
  induction n generalizing x with
  | zero => exact h
  | succ n ih => exact ih (step_valid hb hbN hg hg1 h)

/-- The condition `b N ≤ 1` cannot be weakened: beyond it some valid state goes negative at once. -/
theorem step_condition_tight {b N : Rat} (hN : 0 < N) (hbN : 1 < b * N) (g : Rat) :
    ∃ x, Valid N x ∧ (step b g x).s < 0 := by
  have hb : 0 < b := by
    rcases Classical.em (0 < b) with h | h
    · exact h
    · have := Rat.mul_nonneg (a := -b) (b := N) (by grind) (Rat.le_of_lt hN)
      grind
  have hinv : 0 < b⁻¹ := Rat.inv_pos.mpr hb
  have hbi : b * b⁻¹ = 1 := Rat.mul_inv_cancel b (by grind)
  have hlt : b⁻¹ < N := by
    rcases Classical.em (b⁻¹ < N) with h | h
    · exact h
    · have := Rat.mul_le_mul_of_nonneg_left (Rat.not_lt.mp h) (Rat.le_of_lt hb)
      grind
  obtain ⟨i, hi1, hi2⟩ : ∃ i, b⁻¹ < i ∧ i < N := ⟨(N + b⁻¹) / 2, by grind, by grind⟩
  refine ⟨⟨N - i, i, 0⟩, ⟨by grind, by grind, by grind, by simp only [total]; grind⟩, ?_⟩
  have h1 : 0 < b * (i - b⁻¹) := Rat.mul_pos hb (by grind)
  have h2 : 0 < (N - i) * (b * (i - b⁻¹)) := Rat.mul_pos (by grind) h1
  have h3 : (N - i) * (b * (i - b⁻¹)) = b * (N - i) * i - (N - i) * (b * b⁻¹) := by grind
  rw [h3, hbi] at h2
  simp only [step]; grind

/-- `s, i, r` whole people, then `b, g` as fractions and `n` steps: the state, as fractions. -/
def conform : List Int → List Int
  | [s, i, r, bn, bd, gn, gd, n] =>
    let x := iterate (bn / bd) (gn / gd) n.toNat ⟨s, i, r⟩
    [x.s, x.i, x.r].flatMap fun q => [q.num, q.den]
  | _ => []

end Epidemic
