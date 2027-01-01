/-! Harmonic oscillator `q'' = -w q` (unit mass), two integrators with step `h`, over the rationals. -/
namespace Oscillator

structure State where
  q : Rat
  p : Rat

/-- Symplectic Euler: the new momentum is used to move the position. -/
def symplectic (w h : Rat) (s : State) : State :=
  let p := s.p - h * w * s.q
  ⟨s.q + h * p, p⟩

/-- Explicit Euler: both updates use the old state. -/
def explicit (w h : Rat) (s : State) : State :=
  ⟨s.q + h * s.p, s.p - h * w * s.q⟩

def iterate (f : State → State) : Nat → State → State
  | 0, s => s
  | n + 1, s => iterate f n (f s)

/-- Twice the physical energy. -/
def energy (w : Rat) (s : State) : Rat := s.p * s.p + w * (s.q * s.q)

/-- The quantity symplectic Euler really conserves; it tends to `energy` as `h → 0`. -/
def shadow (w h : Rat) (s : State) : Rat := energy w s - h * w * (s.q * s.p)

theorem symplectic_step (w h : Rat) (s : State) : shadow w h (symplectic w h s) = shadow w h s := by
  simp only [shadow, energy, symplectic]; grind

theorem shadow_conserved (w h : Rat) (n : Nat) (s : State) :
    shadow w h (iterate (symplectic w h) n s) = shadow w h s := by
  induction n generalizing s with
  | zero => rfl
  | succ n ih => rw [iterate, ih, symplectic_step]

theorem sq_nonneg (a : Rat) : 0 ≤ a * a := by
  rcases Rat.le_total (a := 0) (b := a) with h | h
  · exact Rat.mul_nonneg h h
  · have := Rat.mul_nonneg (a := -a) (b := -a) (by grind) (by grind)
    grind

/-- With `h² w < 4` the position stays bounded for ever, by a bound fixed at the start. -/
theorem position_bounded (w h : Rat) (n : Nat) (s : State) :
    w * (1 - h * h * w / 4) * ((iterate (symplectic w h) n s).q * (iterate (symplectic w h) n s).q)
      ≤ shadow w h s := by
  rw [← shadow_conserved w h n s]
  generalize iterate (symplectic w h) n s = t
  have := sq_nonneg (t.p - h * w * t.q / 2)
  simp only [shadow, energy]; grind

theorem explicit_step (w h : Rat) (s : State) :
    energy w (explicit w h s) = (1 + h * h * w) * energy w s := by
  simp only [energy, explicit]; grind

/-- Explicit Euler gains energy on every step from every state but rest. -/
theorem explicit_gains (w h : Rat) (s : State) (hw : 0 < w) (hh : h ≠ 0)
    (hs : s.q ≠ 0 ∨ s.p ≠ 0) : energy w s < energy w (explicit w h s) := by
  have pos : ∀ a : Rat, a ≠ 0 → 0 < a * a := fun a ha => by
    have h1 := sq_nonneg a
    have h2 : a * a ≠ 0 := by intro h; rcases Rat.mul_eq_zero.mp h with h | h <;> exact ha h
    grind
  have he : 0 < energy w s := by
    have hq := Rat.mul_nonneg (Rat.le_of_lt hw) (sq_nonneg s.q)
    have hp := sq_nonneg s.p
    rcases hs with hs | hs
    · have := Rat.mul_pos hw (pos _ hs); simp only [energy]; grind
    · have := pos _ hs; simp only [energy]; grind
  have := Rat.mul_pos (Rat.mul_pos (pos h hh) hw) he
  rw [explicit_step]; grind

/-- `[q, p, w, h]` as numerator/denominator pairs, then `n`: both integrators after `n` steps. -/
def conform : List Int → List Int
  | [qn, qd, pn, pd, wn, wd, hn, hd, n] =>
    let w : Rat := wn / wd
    let h : Rat := hn / hd
    let s : State := ⟨qn / qd, pn / pd⟩
    let a := iterate (symplectic w h) n.toNat s
    let b := iterate (explicit w h) n.toNat s
    [a.q, a.p, b.q, b.p, shadow w h a, energy w b].flatMap fun r => [r.num, r.den]
  | _ => []

end Oscillator
