import Mathlib

/-! # Carnot's bound on the efficiency of heat engines -/

namespace Discipline.Carnot

/-- A cycle of a heat engine working between two reservoirs at absolute temperatures `Tc < Th`. It takes
the heat `Qh > 0` from the hot reservoir, gives the heat `Qc` to the cold one and delivers the work `W`.
The fields state the first law for a cycle (the internal energy returns to its value) and the second law
as Clausius' inequality `∑ Q / T ≤ 0`, where heat received by the engine counts positively. -/
structure Cycle (Th Tc : ℝ) where
  /-- Heat taken from the hot reservoir. -/
  Qh : ℝ
  /-- Heat given to the cold reservoir. -/
  Qc : ℝ
  /-- Work delivered. -/
  W : ℝ
  heat_pos : 0 < Qh
  first_law : W = Qh - Qc
  clausius : Qh / Th + -Qc / Tc ≤ 0

variable {Th Tc : ℝ}

/-- Efficiency: work delivered per heat taken from the hot reservoir. -/
noncomputable def Cycle.efficiency (c : Cycle Th Tc) : ℝ := c.W / c.Qh

/-- A cycle is reversible if there is equality in Clausius' inequality (no entropy is produced). -/
def Cycle.Reversible (c : Cycle Th Tc) : Prop := c.Qh / Th + -c.Qc / Tc = 0

/-- Entry 9, **Carnot's bound**: the efficiency of a cycle between two reservoirs is at most
`1 - Tc / Th`, with equality if and only if the cycle is reversible. -/
theorem carnot_bound (hc : 0 < Tc) (hh : 0 < Th) (c : Cycle Th Tc) :
    c.efficiency ≤ 1 - Tc / Th ∧ (c.efficiency = 1 - Tc / Th ↔ c.Reversible) := by
  have hQ := c.heat_pos
  have key : c.efficiency - (1 - Tc / Th) = Tc / c.Qh * (c.Qh / Th + -c.Qc / Tc) := by
    rw [Cycle.efficiency, c.first_law]; field_simp; ring
  have hp : 0 < Tc / c.Qh := by positivity
  constructor
  · have := mul_nonpos_of_nonneg_of_nonpos hp.le c.clausius
    linarith
  · rw [← sub_eq_zero, key, Cycle.Reversible, mul_eq_zero]
    exact or_iff_right hp.ne'

/-- The bound is attained: for all temperatures `0 < Tc < Th` there is a reversible cycle that delivers
positive work. -/
theorem exists_reversible (hc : 0 < Tc) (h : Tc < Th) : ∃ c : Cycle Th Tc, c.Reversible ∧ 0 < c.W :=
  have hh : 0 < Th := hc.trans h
  ⟨⟨Th, Tc, Th - Tc, hh, rfl, by field_simp; norm_num⟩, by simp [Cycle.Reversible, hh.ne', hc.ne', neg_div],
    sub_pos.2 h⟩

end Discipline.Carnot
