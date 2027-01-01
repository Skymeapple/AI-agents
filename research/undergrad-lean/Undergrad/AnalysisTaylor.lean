import Mathlib
import Undergrad.AnalysisMultivar

/-!
# Taylor's theorem with little-o remainder in several variables (entry 76)
-/

open Filter Topology Set Metric Matrix Asymptotics
open scoped Nat

namespace Undergrad.Taylor

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  [NormedAddCommGroup F] [NormedSpace ℝ F] [CompleteSpace F]

/-- Entry 76. **Taylor's theorem with little-o remainder (Taylor-Young) in several variables**. If `f`
is `C^n` at `x` (i.e. in a neighbourhood of `x`), then
`f (x + h) = ∑_{k ≤ n} (1/k!) D^k f(x)(h, ..., h) + o(‖h‖^n)` as `h → 0`. -/
theorem taylor_isLittleO {f : E → F} {x : E} {n : ℕ} (hf : ContDiffAt ℝ n f x) :
    (fun h ↦ f (x + h) - ∑ k ∈ Finset.range (n + 1),
      (k ! : ℝ)⁻¹ • iteratedFDeriv ℝ k f x fun _ ↦ h) =o[𝓝 0] fun h ↦ ‖h‖ ^ n := by
  rw [isLittleO_iff]
  intro c hc
  have hD : ContinuousAt (iteratedFDeriv ℝ n f) x := hf.continuousAt_iteratedFDeriv le_rfl
  have hev := (hf.eventually (by simp)).and (hD.eventually (closedBall_mem_nhds _ hc))
  obtain ⟨δ, hδ, hball⟩ := Metric.eventually_nhds_iff_ball.1 hev
  filter_upwards [ball_mem_nhds 0 hδ] with h hh
  rw [mem_ball_zero_iff] at hh
  have hmem : ∀ t ∈ Icc (0 : ℝ) 1, x + t • h ∈ ball x δ := fun t ht ↦ by
    rw [mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, Real.norm_of_nonneg ht.1]
    exact (mul_le_of_le_one_left (norm_nonneg _) ht.2).trans_lt hh
  have hdiff : ∀ t ∈ Icc (0 : ℝ) 1, ‖iteratedFDeriv ℝ n f (x + t • h) (fun _ ↦ h) -
      iteratedFDeriv ℝ n f x (fun _ ↦ h)‖ ≤ c * ‖h‖ ^ n := fun t ht ↦ by
    have h1 : ‖iteratedFDeriv ℝ n f (x + t • h) - iteratedFDeriv ℝ n f x‖ ≤ c := by
      rw [← dist_eq_norm]; exact (hball _ (hmem t ht)).2
    have h2 := (iteratedFDeriv ℝ n f (x + t • h) - iteratedFDeriv ℝ n f x).le_opNorm fun _ ↦ h
    rw [Finset.prod_const, Finset.card_univ, Fintype.card_fin] at h2
    exact h2.trans (by gcongr)
  rw [Real.norm_of_nonneg (by positivity : 0 ≤ ‖h‖ ^ n)]
  cases n with
  | zero => simpa using hdiff 1 (by simp)
  | succ m =>
    have hT := map_add_eq_sum_add_integral_iteratedFDeriv (f := f) (x := x) (y := h) (n := m)
      fun t ht ↦ by exact_mod_cast (hball _ (hmem t ht)).1
    have hcont : ContinuousOn (fun t : ℝ ↦ iteratedFDeriv ℝ (m + 1) f (x + t • h) fun _ ↦ h)
        (Icc 0 1) := fun t ht ↦ by
      have h1 : ContinuousAt (iteratedFDeriv ℝ (m + 1) f) (x + t • h) :=
        (hball _ (hmem t ht)).1.continuousAt_iteratedFDeriv le_rfl
      have h2 : ContinuousAt (fun t : ℝ ↦ iteratedFDeriv ℝ (m + 1) f (x + t • h)) t :=
        ContinuousAt.comp (f := fun t : ℝ ↦ x + t • h) h1 (by fun_prop)
      have h3 : Continuous fun L : E [×(m + 1)]→L[ℝ] F ↦ L fun _ ↦ h :=
        (ContinuousMultilinearMap.apply ℝ (fun _ : Fin (m + 1) ↦ E) F fun _ ↦ h).continuous
      exact (h3.continuousAt.comp h2).continuousWithinAt
    have hpow : ∫ t in (0 : ℝ)..1, (1 - t) ^ m = ((m + 1 : ℕ) : ℝ)⁻¹ := by
      rw [intervalIntegral.integral_comp_sub_left (fun t ↦ t ^ m) 1]
      simp [integral_pow]
    have hi1 : IntervalIntegrable (fun t : ℝ ↦ (1 - t) ^ m •
        iteratedFDeriv ℝ (m + 1) f (x + t • h) fun _ ↦ h) MeasureTheory.volume 0 1 := by
      refine ContinuousOn.intervalIntegrable ?_
      rw [uIcc_of_le zero_le_one]
      exact ContinuousOn.smul (by fun_prop) hcont
    have hi2 : IntervalIntegrable (fun t : ℝ ↦ (1 - t) ^ m •
        iteratedFDeriv ℝ (m + 1) f x fun _ ↦ h) MeasureTheory.volume 0 1 :=
      Continuous.intervalIntegrable (by fun_prop) _ _
    have hlast : ((m + 1) ! : ℝ)⁻¹ • (iteratedFDeriv ℝ (m + 1) f x fun _ ↦ h) =
        (m ! : ℝ)⁻¹ • ∫ t in (0 : ℝ)..1, (1 - t) ^ m • iteratedFDeriv ℝ (m + 1) f x fun _ ↦ h := by
      rw [intervalIntegral.integral_smul_const, hpow, smul_smul, ← mul_inv, Nat.factorial_succ]
      push_cast
      rw [mul_comm]
    rw [Finset.sum_range_succ, hT, hlast, add_sub_add_left_eq_sub, ← smul_sub,
      ← intervalIntegral.integral_sub hi1 hi2, norm_smul]
    have hbd : ‖∫ t in (0 : ℝ)..1, ((1 - t) ^ m • (iteratedFDeriv ℝ (m + 1) f (x + t • h) fun _ ↦ h) -
        (1 - t) ^ m • iteratedFDeriv ℝ (m + 1) f x fun _ ↦ h)‖ ≤ c * ‖h‖ ^ (m + 1) * |1 - 0| := by
      refine intervalIntegral.norm_integral_le_of_norm_le_const fun t ht ↦ ?_
      rw [uIoc_of_le zero_le_one] at ht
      rw [← smul_sub, norm_smul, norm_pow, Real.norm_of_nonneg (by linarith [ht.2])]
      exact (mul_le_of_le_one_left (norm_nonneg _)
        (pow_le_one₀ (by linarith [ht.2]) (by linarith [ht.1]))).trans
          (hdiff t (Ioc_subset_Icc_self ht))
    rw [sub_zero, abs_one, mul_one] at hbd
    refine le_trans ?_ hbd
    refine mul_le_of_le_one_left (norm_nonneg _) ?_
    rw [norm_inv, Real.norm_natCast]
    exact inv_le_one_of_one_le₀ (by exact_mod_cast Nat.one_le_iff_ne_zero.2 (Nat.factorial_ne_zero m))

/-- Second order Taylor formula with the first and second differentials. -/
theorem taylor_two {f : E → F} {x : E} (hf : ContDiffAt ℝ 2 f x) :
    (fun h ↦ f (x + h) - (f x + fderiv ℝ f x h + (2 : ℝ)⁻¹ • fderiv ℝ (fderiv ℝ f) x h h))
      =o[𝓝 0] fun h ↦ ‖h‖ ^ 2 := by
  refine (taylor_isLittleO (n := 2) (by exact_mod_cast hf)).congr_left fun h ↦ ?_
  simp only [Finset.sum_range_succ, Finset.range_zero, Finset.sum_empty, iteratedFDeriv_zero_apply,
    iteratedFDeriv_one_apply, iteratedFDeriv_two_apply]
  norm_num

/-- Entry 76. Second order Taylor formula in coordinates: if `f : ℝ^n → ℝ` is `C^2` at `x`, then
`f (x + h) = f x + ∑ i, h i ∂f/∂x_i (x) + (1/2) hᵀ H h + o(‖h‖^2)`, where `H` is the Hessian matrix. -/
theorem taylor_two_coord {ι : Type*} [Fintype ι] [DecidableEq ι] {f : (ι → ℝ) → ℝ} {x : ι → ℝ}
    (hf : ContDiffAt ℝ 2 f x) :
    (fun h ↦ f (x + h) - (f x + ∑ i, h i * Multivar.partialDeriv i f x +
      2⁻¹ * (h ⬝ᵥ Multivar.hessianMatrix f x *ᵥ h))) =o[𝓝 0] fun h ↦ ‖h‖ ^ 2 := by
  refine (taylor_two hf).congr_left fun h ↦ ?_
  rw [Multivar.fderiv_fderiv_eq_dotProduct hf,
    Multivar.fderiv_apply_eq_sum (hf.differentiableAt (by simp))]
  rfl

end Undergrad.Taylor
