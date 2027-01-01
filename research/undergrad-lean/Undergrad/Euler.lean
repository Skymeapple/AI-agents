import Mathlib

/-! # Euler's method for `y' = v t y` (160-165) -/

namespace Undergrad.Euler

open Set Filter Topology Finset

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- Entry 161, the explicit Euler scheme `yₖ₊₁ = yₖ + h v(t₀ + k h, yₖ)`. -/
def euler (v : ℝ → E → E) (t₀ h : ℝ) (y₀ : E) : ℕ → E
  | 0 => y₀
  | k + 1 => euler v t₀ h y₀ k + h • v (t₀ + k * h) (euler v t₀ h y₀ k)

/-- The local truncation error at step `k`: what the exact solution `y` misses the scheme by. -/
def truncation (v : ℝ → E → E) (y : ℝ → E) (t₀ h : ℝ) (k : ℕ) : E :=
  y (t₀ + (k + 1) * h) - (y (t₀ + k * h) + h • v (t₀ + k * h) (y (t₀ + k * h)))

/-- Entry 162, **consistency (of order one)**. If the exact solution `y` on `[t₀, T]` has a
derivative `v t (y t)` that is `M`-Lipschitz in time (for instance `|y''| ≤ M`), each local
truncation error is at most `M h² / 2`. -/
theorem consistency {v : ℝ → E → E} {y : ℝ → E} {t₀ T M h : ℝ} (hh : 0 ≤ h)
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hM : ∀ s ∈ Icc t₀ T, ∀ t ∈ Icc t₀ T, ‖v s (y s) - v t (y t)‖ ≤ M * |s - t|)
    {k : ℕ} (hk : t₀ + (k + 1) * h ≤ T) :
    ‖truncation v y t₀ h k‖ ≤ M * h ^ 2 / 2 := by
  set c := t₀ + k * h with hc
  have hkh : 0 ≤ (k : ℝ) * h := by positivity
  have hch : t₀ + (k + 1) * h = c + h := by rw [hc]; ring
  rw [hch] at hk
  have hsub : Icc c (c + h) ⊆ Icc t₀ T := Icc_subset_Icc (by linarith) hk
  have hcm : c ∈ Icc c (c + h) := ⟨le_refl _, by linarith⟩
  let g : ℝ → E := fun t => y t - y c - (t - c) • v c (y c)
  have hg : ∀ t ∈ Icc c (c + h), HasDerivWithinAt g (v t (y t) - v c (y c)) (Icc c (c + h)) t := by
    intro t ht
    have h1 := ((hy t (hsub ht)).mono hsub).sub_const (y c)
    have h2 : HasDerivWithinAt (fun t : ℝ => (t - c) • v c (y c)) (v c (y c)) (Icc c (c + h)) t := by
      simpa using (((hasDerivAt_id t).sub_const c).smul_const (v c (y c))).hasDerivWithinAt
    exact h1.sub h2
  have hB : ∀ t : ℝ, HasDerivAt (fun t => M * (t - c) ^ 2 / 2) (M * (t - c)) t := fun t => by
    have := ((((hasDerivAt_id t).sub_const c).pow 2).const_mul M).div_const 2
    refine HasDerivAt.congr_deriv this ?_
    simp only [id]; push_cast; ring
  have := image_norm_le_of_norm_deriv_right_le_deriv_boundary (f := g)
    (f' := fun t => v t (y t) - v c (y c)) (B := fun t => M * (t - c) ^ 2 / 2)
    (B' := fun t => M * (t - c)) (a := c) (b := c + h)
    (fun t ht => (hg t ht).continuousWithinAt)
    (fun t ht => (hg t (Ico_subset_Icc_self ht)).mono_of_mem_nhdsWithin
      (Icc_mem_nhdsGE_of_mem ht))
    (by simp [g]) hB
    (fun t ht => by
      have := hM t (hsub (Ico_subset_Icc_self ht)) c (hsub hcm)
      rwa [abs_of_nonneg (sub_nonneg.2 ht.1)] at this)
    (right_mem_Icc.2 (by linarith : c ≤ c + h))
  simp only [g, add_sub_cancel_left] at this
  rw [truncation, hch, ← hc, ← sub_sub]
  exact this

/-- Entry 163, **stability**. If `v` is `K`-Lipschitz in space at the nodes, two sequences that follow the
Euler scheme up to perturbations `ε k` and `0` stay within
`(‖initial gap‖ + ∑ ‖ε k‖) exp (n h K)` of each other. -/
theorem stability {v : ℝ → E → E} {K : NNReal} {t₀ h : ℝ} {N : ℕ}
    (hv : ∀ k < N, LipschitzWith K (v (t₀ + k * h)))
    (hh : 0 ≤ h) {y₀ : E} {z ε : ℕ → E}
    (hz : ∀ k < N, z (k + 1) = z k + h • v (t₀ + k * h) (z k) + ε k) {n : ℕ} (hn : n ≤ N) :
    ‖z n - euler v t₀ h y₀ n‖ ≤
      (‖z 0 - y₀‖ + ∑ k ∈ range n, ‖ε k‖) * Real.exp (n * (h * K)) := by
  induction n with
  | zero => simp [euler]
  | succ n ih =>
    have ih := ih (by omega)
    set e := ‖z n - euler v t₀ h y₀ n‖
    have hhK : 0 ≤ h * K := by positivity
    have h1 : ‖z (n + 1) - euler v t₀ h y₀ (n + 1)‖ ≤ (1 + h * K) * e + ‖ε n‖ := by
      rw [hz n (by omega), euler]
      have : z n + h • v (t₀ + n * h) (z n) + ε n -
          (euler v t₀ h y₀ n + h • v (t₀ + n * h) (euler v t₀ h y₀ n)) =
          (z n - euler v t₀ h y₀ n) +
            h • (v (t₀ + n * h) (z n) - v (t₀ + n * h) (euler v t₀ h y₀ n)) + ε n := by
        rw [smul_sub]; abel
      rw [this]
      refine (norm_add_le _ _).trans (add_le_add_left ((norm_add_le _ _).trans ?_) _)
      rw [norm_smul, Real.norm_of_nonneg hh, add_mul, one_mul, mul_assoc]
      exact add_le_add_right (mul_le_mul_of_nonneg_left ((hv n (by omega)).norm_sub_le _ _) hh) _
    have h2 : 1 + h * K ≤ Real.exp (h * K) := by linarith [Real.add_one_le_exp (h * (K : ℝ))]
    have h3 : Real.exp ((n + 1 : ℕ) * (h * K)) = Real.exp (n * (h * K)) * Real.exp (h * K) := by
      rw [← Real.exp_add]; congr 1; push_cast; ring
    have h4 : 1 ≤ Real.exp (n * (h * K)) * Real.exp (h * K) := by
      rw [← Real.exp_add]; exact Real.one_le_exp (by positivity)
    rw [Finset.sum_range_succ, ← add_assoc, h3]
    set S := ‖z 0 - y₀‖ + ∑ k ∈ range n, ‖ε k‖
    have hS : 0 ≤ S := by positivity
    calc _ ≤ _ := h1
      _ ≤ Real.exp (h * K) * (S * Real.exp (n * (h * K))) +
          ‖ε n‖ * (Real.exp (n * (h * K)) * Real.exp (h * K)) :=
        add_le_add (mul_le_mul h2 ih (norm_nonneg _) (Real.exp_pos _).le)
          (le_mul_of_one_le_right (norm_nonneg _) h4)
      _ = _ := by ring

/-- Entries 164 and 165, **the Euler method converges with order one**. Let `y` solve
`y' = v t y`, `y t₀ = y₀` on `[t₀, T]`, with `v t` `K`-Lipschitz in space for `t ∈ [t₀, T]` and `t ↦ v t (y t)`
`M`-Lipschitz. With step `h`, the global error at every node in `[t₀, T]` is at most
`(T - t₀) exp (K (T - t₀)) M / 2 · h`. -/
theorem convergence {v : ℝ → E → E} {y : ℝ → E} {K : NNReal} {t₀ T M h : ℝ} (hh : 0 ≤ h)
    (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t))
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hM0 : 0 ≤ M) (hM : ∀ s ∈ Icc t₀ T, ∀ t ∈ Icc t₀ T, ‖v s (y s) - v t (y t)‖ ≤ M * |s - t|)
    {n : ℕ} (hn : t₀ + n * h ≤ T) :
    ‖y (t₀ + n * h) - euler v t₀ h (y t₀) n‖ ≤
      (T - t₀) * Real.exp (K * (T - t₀)) * M / 2 * h := by
  have hnode : ∀ k < n, LipschitzWith K (v (t₀ + k * h)) := fun k hk => by
    have h1 : 0 ≤ (k : ℝ) * h := by positivity
    have h2 : (k : ℝ) ≤ n := by exact_mod_cast hk.le
    exact hv _ ⟨by linarith, by nlinarith⟩
  have hs := stability (v := v) (t₀ := t₀) (y₀ := y t₀) (N := n)
    hnode hh
    (z := fun k => y (t₀ + k * h)) (ε := truncation v y t₀ h)
    (fun k _ => by simp only [truncation]; push_cast; abel) le_rfl
  have hsum : ∑ k ∈ range n, ‖truncation v y t₀ h k‖ ≤ n * (M * h ^ 2 / 2) := by
    refine (Finset.sum_le_sum fun k hk => consistency hh hy hM ?_).trans_eq (by simp)
    have : (k : ℝ) + 1 ≤ n := by exact_mod_cast Finset.mem_range.1 hk
    nlinarith
  simp only [Nat.cast_zero, zero_mul, add_zero, sub_self, norm_zero, zero_add] at hs
  have hnh : n * h ≤ T - t₀ := by linarith
  have hnh0 : 0 ≤ n * h := by positivity
  have hexp : Real.exp (n * (h * K)) ≤ Real.exp (K * (T - t₀)) :=
    Real.exp_le_exp.2 (by nlinarith [K.coe_nonneg])
  calc _ ≤ _ := hs
    _ ≤ (n * (M * h ^ 2 / 2)) * Real.exp (K * (T - t₀)) :=
      mul_le_mul hsum hexp (Real.exp_pos _).le (by positivity)
    _ = (n * h) * (M * h / 2 * Real.exp (K * (T - t₀))) := by ring
    _ ≤ (T - t₀) * (M * h / 2 * Real.exp (K * (T - t₀))) :=
      mul_le_mul_of_nonneg_right hnh (by positivity)
    _ = _ := by ring

/-- Entry 164, convergence at the final time as the number of steps tends to infinity. -/
theorem euler_tendsto {v : ℝ → E → E} {y : ℝ → E} {K : NNReal} {t₀ T M : ℝ} (hT : t₀ ≤ T)
    (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t))
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hM0 : 0 ≤ M) (hM : ∀ s ∈ Icc t₀ T, ∀ t ∈ Icc t₀ T, ‖v s (y s) - v t (y t)‖ ≤ M * |s - t|) :
    Tendsto (fun n : ℕ => euler v t₀ ((T - t₀) / n) (y t₀) n) atTop (𝓝 (y T)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero]
  have hlim : Tendsto (fun n : ℕ => (T - t₀) * Real.exp (K * (T - t₀)) * M / 2 * ((T - t₀) / n))
      atTop (𝓝 0) := by
    simpa using (tendsto_const_div_atTop_nhds_zero_nat (T - t₀)).const_mul
      ((T - t₀) * Real.exp (K * (T - t₀)) * M / 2)
  refine squeeze_zero' (Eventually.of_forall fun _ => norm_nonneg _) ?_ hlim
  filter_upwards [eventually_gt_atTop 0] with n hn
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  have e : t₀ + n * ((T - t₀) / n) = T := by field_simp; ring
  have := convergence (n := n) (h := (T - t₀) / n) (div_nonneg (by linarith) (Nat.cast_nonneg n))
    hv hy hM0 hM e.le
  rwa [e, norm_sub_rev] at this

/-- Entry 165, the order is **exactly** one: for `y' = 2 t` on `[0, 1]` the global error with
`n` steps equals `1 / n`, so no bound of higher order in `h` can hold. -/
theorem order_sharp {n : ℕ} (hn : 0 < n) :
    (∀ t : ℝ, HasDerivAt (fun t : ℝ => t ^ 2) (2 * t) t) ∧
    (1 : ℝ) ^ 2 - euler (fun t _ => 2 * t) 0 (1 / (n : ℝ)) (0 : ℝ) n = 1 / n := by
  refine ⟨fun t => by simpa using hasDerivAt_pow 2 t, ?_⟩
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  have key : ∀ (h : ℝ) (k : ℕ), euler (fun t _ => 2 * t) 0 h (0 : ℝ) k = h ^ 2 * (k * (k - 1)) := by
    intro h k
    induction k with
    | zero => simp [euler]
    | succ k ih => rw [euler, ih]; push_cast; simp only [smul_eq_mul]; ring
  rw [key]; field_simp; ring

end Undergrad.Euler
