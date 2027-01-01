import Discipline.FlowTools

/-! # Repeated dosing in a one-compartment model (40) -/

namespace Discipline.Dosing

open Set Filter Topology Discipline.Flow Finset

/-- A regimen of equal intravenous bolus doses every `τ` time units in a one-compartment model:
`c n s` is the concentration at time `s ∈ [0, τ]` after dose number `n` (`n = 0, 1, …`). Between doses
the drug is eliminated with rate constant `k`, and each dose raises the concentration by
`C₀ = dose / volume`. -/
structure Regimen (k τ C₀ : ℝ) (c : ℕ → ℝ → ℝ) : Prop where
  elimination : ∀ n, ∀ s ∈ Set.Icc 0 τ, HasDerivWithinAt (c n) (-k * c n s) (Set.Icc 0 τ) s
  first : c 0 0 = C₀
  dose : ∀ n, c (n + 1) 0 = c n τ + C₀

variable {k τ C₀ : ℝ} {c : ℕ → ℝ → ℝ}

theorem Regimen.decay (h : Regimen k τ C₀ c) (n : ℕ) {s : ℝ} (hs : s ∈ Set.Icc 0 τ) :
    c n s = c n 0 * Real.exp (-k * s) := by
  have key := constant_of_has_deriv_right_zero (a := 0) (b := τ)
    (f := fun s => c n s * Real.exp (k * s))
    (fun s hs => (h.elimination n s hs).continuousWithinAt.mul (by fun_prop))
    (fun s hs => by
      have h1 := (h.elimination n s (Ico_subset_Icc_self hs)).mono_of_mem_nhdsWithin
        (mem_of_superset (Icc_mem_nhdsGE hs.2) (Icc_subset_Icc_left hs.1))
      exact (h1.mul ((hasDerivAt_id s).const_mul k).exp.hasDerivWithinAt).congr_deriv
        (by simp only [id]; ring)) s hs
  simp only [mul_zero, Real.exp_zero, mul_one] at key
  rw [← key, mul_assoc, ← Real.exp_add]; simp

/-- Entry 40, **repeated dosing, superposition**: the concentration is the sum of the contributions
`C₀ e^{-k u}` of all doses given so far, `u` being the time since the respective dose. -/
theorem superposition (h : Regimen k τ C₀ c) (hτ : 0 ≤ τ) (n : ℕ) {s : ℝ} (hs : s ∈ Set.Icc 0 τ) :
    c n s = ∑ j ∈ range (n + 1), C₀ * Real.exp (-k * (s + (n - j : ℕ) * τ)) := by
  induction n generalizing s with
  | zero => rw [h.decay 0 hs, h.first]; simp
  | succ n ih =>
    rw [h.decay _ hs, h.dose, ih ⟨hτ, le_rfl⟩, sum_range_succ _ (n + 1), add_mul, sum_mul]
    congr 1
    · refine sum_congr rfl fun j hj => ?_
      rw [Finset.mem_range] at hj
      rw [mul_assoc, ← Real.exp_add, show n + 1 - j = n - j + 1 by omega]
      push_cast; ring_nf
    · simp

/-- Such a regimen exists, for all parameter values. -/
theorem exists_regimen (k τ C₀ : ℝ) : ∃ c, Regimen k τ C₀ c := by
  let a : ℕ → ℝ := fun n => Nat.rec C₀ (fun _ x => x * Real.exp (-k * τ) + C₀) n
  refine ⟨fun n s => a n * Real.exp (-k * s), fun n s _ => ?_, by simp [a], fun n => by simp [a]⟩
  exact (((hasDerivAt_id s).const_mul (-k)).exp.const_mul (a n)).hasDerivWithinAt.congr_deriv
    (by simp only [id]; ring)

/-- Closed form of the concentration, with `r = e^{-k τ}`. -/
theorem closed_form (hk : 0 < k) (hτ : 0 < τ) (h : Regimen k τ C₀ c) (n : ℕ) {s : ℝ}
    (hs : s ∈ Set.Icc 0 τ) :
    c n s = C₀ * (1 - Real.exp (-k * τ) ^ (n + 1)) / (1 - Real.exp (-k * τ)) * Real.exp (-k * s) := by
  have hr : Real.exp (-k * τ) < 1 := Real.exp_lt_one_iff.2 (by nlinarith [mul_pos hk hτ])
  have hr' : 1 - Real.exp (-k * τ) ≠ 0 := by linarith
  rw [h.decay n hs]
  congr 1
  induction n with
  | zero => rw [h.first, zero_add, pow_one, mul_div_cancel_right₀ _ hr']
  | succ n ih =>
    rw [h.dose, h.decay n ⟨hτ.le, le_rfl⟩, ih]
    generalize Real.exp (-k * τ) = r at hr'
    field_simp
    ring

/-- Entry 40, **repeated dosing, steady state**: the concentration at time `s` after the dose converges
to `C₀ e^{-k s} / (1 - e^{-k τ})` as the number of doses grows. In particular the peak (right after a
dose) converges to `C₀ / (1 - e^{-k τ})` and the trough (right before the next dose) to
`C₀ e^{-k τ} / (1 - e^{-k τ})`. -/
theorem steady_state (hk : 0 < k) (hτ : 0 < τ) (h : Regimen k τ C₀ c) :
    (∀ s ∈ Set.Icc 0 τ, Tendsto (fun n => c n s) atTop
      (𝓝 (C₀ / (1 - Real.exp (-k * τ)) * Real.exp (-k * s)))) ∧
    Tendsto (fun n => c n 0) atTop (𝓝 (C₀ / (1 - Real.exp (-k * τ)))) ∧
    Tendsto (fun n => c n τ) atTop
      (𝓝 (C₀ * Real.exp (-k * τ) / (1 - Real.exp (-k * τ)))) := by
  have hr : Real.exp (-k * τ) < 1 := Real.exp_lt_one_iff.2 (by nlinarith [mul_pos hk hτ])
  have key : ∀ s ∈ Set.Icc 0 τ, Tendsto (fun n => c n s) atTop
      (𝓝 (C₀ / (1 - Real.exp (-k * τ)) * Real.exp (-k * s))) := fun s hs => by
    have h1 := (tendsto_pow_atTop_nhds_zero_of_lt_one (Real.exp_pos (-k * τ)).le hr).comp
      (tendsto_add_atTop_nat 1)
    have h2 := (((h1.const_sub 1).const_mul C₀).div_const (1 - Real.exp (-k * τ))).mul_const
      (Real.exp (-k * s))
    rw [sub_zero, mul_one] at h2
    exact h2.congr fun n => (closed_form hk hτ h n hs).symm
  refine ⟨key, by simpa using key 0 ⟨le_rfl, hτ.le⟩, ?_⟩
  have := key τ ⟨hτ.le, le_rfl⟩
  rwa [div_mul_eq_mul_div] at this

/-- Entry 40, **repeated dosing, the steady state is self-consistent and periodic**: peak times
`e^{-k τ}` is the trough, and trough plus `C₀` is the peak. -/
theorem steady_peak_trough (hk : 0 < k) (hτ : 0 < τ) :
    C₀ / (1 - Real.exp (-k * τ)) * Real.exp (-k * τ) =
      C₀ * Real.exp (-k * τ) / (1 - Real.exp (-k * τ)) ∧
    C₀ * Real.exp (-k * τ) / (1 - Real.exp (-k * τ)) + C₀ = C₀ / (1 - Real.exp (-k * τ)) := by
  have hr : Real.exp (-k * τ) < 1 := Real.exp_lt_one_iff.2 (by nlinarith [mul_pos hk hτ])
  have hr' : 1 - Real.exp (-k * τ) ≠ 0 := by linarith
  generalize Real.exp (-k * τ) = r at hr'
  constructor <;> field_simp
  ring

/-- Entry 40, **repeated dosing, accumulation ratio**: at every time `s` of the dosing interval, the
ratio of the concentration after dose `n` to that after the first dose tends to
`1 / (1 - e^{-k τ})`. -/
theorem accumulation_ratio (hk : 0 < k) (hτ : 0 < τ) (hC : 0 < C₀) (h : Regimen k τ C₀ c) {s : ℝ}
    (hs : s ∈ Set.Icc 0 τ) :
    Tendsto (fun n => c n s / c 0 s) atTop (𝓝 (1 / (1 - Real.exp (-k * τ)))) := by
  have h1 := ((steady_state hk hτ h).1 s hs).div_const (c 0 s)
  have h2 : c 0 s = C₀ * Real.exp (-k * s) := by rw [h.decay 0 hs, h.first]
  have hr : Real.exp (-k * τ) < 1 := Real.exp_lt_one_iff.2 (by nlinarith [mul_pos hk hτ])
  have hr' : 1 - Real.exp (-k * τ) ≠ 0 := by linarith
  convert h1 using 2
  rw [h2]
  have := (Real.exp_pos (-k * s)).ne'
  field_simp

end Discipline.Dosing
