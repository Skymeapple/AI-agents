import Undergrad.Euler

/-! # General one-step methods `yₖ₊₁ = yₖ + h Φ(tₖ, yₖ, h)` (entries 162-165)

Consistency, stability, convergence and order for an arbitrary increment function `Φ`, and the
explicit midpoint (second order Runge-Kutta) method as an example of order two. -/

namespace Undergrad.Euler

open Set Filter Topology Finset

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The one-step method with increment function `Φ` and step `h`. -/
def oneStep (Φ : ℝ → E → ℝ → E) (t₀ h : ℝ) (y₀ : E) : ℕ → E
  | 0 => y₀
  | k + 1 => oneStep Φ t₀ h y₀ k + h • Φ (t₀ + k * h) (oneStep Φ t₀ h y₀ k) h

/-- The local truncation error of the method along `y`. -/
def localError (Φ : ℝ → E → ℝ → E) (y : ℝ → E) (t₀ h : ℝ) (k : ℕ) : E :=
  y (t₀ + (k + 1) * h) - (y (t₀ + k * h) + h • Φ (t₀ + k * h) (y (t₀ + k * h)) h)

theorem oneStep_eq_euler (Φ : ℝ → E → ℝ → E) (t₀ h : ℝ) (y₀ : E) (n : ℕ) :
    oneStep Φ t₀ h y₀ n = euler (fun t x => Φ t x h) t₀ h y₀ n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [oneStep, euler, ih]

/-- Entry 163, **stability of a one-step method** whose increment function is Lipschitz in space:
a perturbation `ε k` at each step and of the initial value is amplified at most by
`exp (n h K)`. -/
theorem oneStep_stability {Φ : ℝ → E → ℝ → E} {K : NNReal} {t₀ h : ℝ} {N : ℕ}
    (hΦ : ∀ k < N, LipschitzWith K fun x => Φ (t₀ + k * h) x h) (hh : 0 ≤ h) {y₀ : E} {z ε : ℕ → E}
    (hz : ∀ k < N, z (k + 1) = z k + h • Φ (t₀ + k * h) (z k) h + ε k) {n : ℕ} (hn : n ≤ N) :
    ‖z n - oneStep Φ t₀ h y₀ n‖ ≤
      (‖z 0 - y₀‖ + ∑ k ∈ range n, ‖ε k‖) * Real.exp (n * (h * K)) := by
  rw [oneStep_eq_euler]
  exact stability (v := fun t x => Φ t x h) hΦ hh hz hn

/-- **Stability and consistency give convergence**, quantitatively: if each local error is at most
`h δ`, the global error is at most `(T - t₀) exp (K (T - t₀)) δ`.
The Lipschitz condition is only needed at the nodes where a step starts. -/
theorem oneStep_error {Φ : ℝ → E → ℝ → E} {y : ℝ → E} {K : NNReal} {t₀ T h δ : ℝ} (hh : 0 ≤ h)
    (hδ : 0 ≤ δ)
    (hΦ : ∀ k : ℕ, t₀ + (k + 1) * h ≤ T → LipschitzWith K fun x => Φ (t₀ + k * h) x h)
    (hloc : ∀ k : ℕ, t₀ + (k + 1) * h ≤ T → ‖localError Φ y t₀ h k‖ ≤ h * δ)
    {n : ℕ} (hn : t₀ + n * h ≤ T) :
    ‖y (t₀ + n * h) - oneStep Φ t₀ h (y t₀) n‖ ≤ (T - t₀) * Real.exp (K * (T - t₀)) * δ := by
  have hle : ∀ k : ℕ, k ≤ n → (k : ℝ) * h ≤ n * h := fun k hk =>
    mul_le_mul_of_nonneg_right (by exact_mod_cast hk) hh
  have hs := oneStep_stability (Φ := Φ) (t₀ := t₀) (y₀ := y t₀) (N := n) (K := K)
    (fun k hk => hΦ k (by
      have := hle (k + 1) hk
      push_cast at this; linarith)) hh
    (z := fun k => y (t₀ + k * h)) (ε := localError Φ y t₀ h)
    (fun k _ => by simp only [localError]; push_cast; abel) le_rfl
  have hsum : ∑ k ∈ range n, ‖localError Φ y t₀ h k‖ ≤ n * (h * δ) := by
    refine (Finset.sum_le_sum fun k hk => hloc k ?_).trans_eq (by simp)
    have := hle (k + 1) (Finset.mem_range.1 hk)
    push_cast at this; linarith
  simp only [Nat.cast_zero, zero_mul, add_zero, sub_self, norm_zero, zero_add] at hs
  have hnh : n * h ≤ T - t₀ := by linarith
  have hnh0 : 0 ≤ n * h := by positivity
  have hexp : Real.exp (n * (h * K)) ≤ Real.exp (K * (T - t₀)) :=
    Real.exp_le_exp.2 (by nlinarith [K.coe_nonneg])
  calc _ ≤ _ := hs
    _ ≤ (n * (h * δ)) * Real.exp (K * (T - t₀)) :=
      mul_le_mul hsum hexp (Real.exp_pos _).le (by positivity)
    _ = (n * h) * (δ * Real.exp (K * (T - t₀))) := by ring
    _ ≤ (T - t₀) * (δ * Real.exp (K * (T - t₀))) :=
      mul_le_mul_of_nonneg_right hnh (by positivity)
    _ = _ := by ring

/-- Entries 164 and 165: a one-step method whose local error is `≤ C h^(p+1)` **converges with order
`p`**. -/
theorem oneStep_order {Φ : ℝ → E → ℝ → E} {y : ℝ → E} {K : NNReal} {t₀ T h C : ℝ} {p : ℕ}
    (hh : 0 ≤ h) (hC : 0 ≤ C)
    (hΦ : ∀ k : ℕ, t₀ + (k + 1) * h ≤ T → LipschitzWith K fun x => Φ (t₀ + k * h) x h)
    (hloc : ∀ k : ℕ, t₀ + (k + 1) * h ≤ T → ‖localError Φ y t₀ h k‖ ≤ C * h ^ (p + 1))
    {n : ℕ} (hn : t₀ + n * h ≤ T) :
    ‖y (t₀ + n * h) - oneStep Φ t₀ h (y t₀) n‖ ≤
      (T - t₀) * Real.exp (K * (T - t₀)) * C * h ^ p := by
  rw [mul_assoc _ C]
  exact oneStep_error hh (by positivity) hΦ (fun k hk => (hloc k hk).trans_eq (by ring)) hn

/-- Integration of a bound `‖F'(s)‖ ≤ A (s - c)^n`. -/
theorem integrate_bound {F F' : ℝ → E} {c d A : ℝ} (n : ℕ) (h0 : F c = 0)
    (hF : ∀ s ∈ Icc c d, HasDerivWithinAt F (F' s) (Icc c d) s)
    (hb : ∀ s ∈ Icc c d, ‖F' s‖ ≤ A * (s - c) ^ n) :
    ∀ s ∈ Icc c d, ‖F s‖ ≤ A * (s - c) ^ (n + 1) / (n + 1) := by
  have hB : ∀ t : ℝ, HasDerivAt (fun t => A * (t - c) ^ (n + 1) / (n + 1)) (A * (t - c) ^ n) t :=
    fun t => by
    have := ((((hasDerivAt_id t).sub_const c).pow (n + 1)).const_mul A).div_const ((n : ℝ) + 1)
    refine HasDerivAt.congr_deriv this ?_
    have : (n : ℝ) + 1 ≠ 0 := by positivity
    simp only [id, Nat.add_sub_cancel]; push_cast; field_simp
  intro s hs
  exact image_norm_le_of_norm_deriv_right_le_deriv_boundary
    (fun t ht => (hF t ht).continuousWithinAt)
    (fun t ht => (hF t (Ico_subset_Icc_self ht)).mono_of_mem_nhdsWithin (Icc_mem_nhdsGE_of_mem ht))
    (by simp [h0]) hB (fun t ht => hb t (Ico_subset_Icc_self ht)) hs

/-- Entry 162, **consistency criterion**: if `Φ` is continuous and `Φ(t, x, 0) = v(t, x)`, the local
error along a solution of `y' = v t y` is `o(h)`, uniformly in the step number. -/
theorem consistent_of_continuous {v : ℝ → E → E} {Φ : ℝ → E → ℝ → E} {y : ℝ → E} {t₀ T : ℝ}
    (hΦ : Continuous fun q : ℝ × E × ℝ => Φ q.1 q.2.1 q.2.2) (h0 : ∀ t x, Φ t x 0 = v t x)
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ h, 0 ≤ h → h < δ → ∀ k : ℕ, t₀ + (k + 1) * h ≤ T →
      ‖localError Φ y t₀ h k‖ ≤ h * ε := by
  have hcy : ContinuousOn y (Icc t₀ T) := fun t ht => (hy t ht).continuousWithinAt
  have hG : ContinuousOn (fun q : ℝ × ℝ => Φ q.1 (y q.1) q.2) (Icc t₀ T ×ˢ (Set.Icc (0 : ℝ) 1)) :=
    hΦ.comp_continuousOn (continuousOn_fst.prodMk
      ((hcy.comp continuousOn_fst fun (q : ℝ × ℝ) (hq : q ∈ Icc t₀ T ×ˢ (Set.Icc (0 : ℝ) 1)) => hq.1).prodMk continuousOn_snd))
  obtain ⟨δ, hδ, hu⟩ := Metric.uniformContinuousOn_iff.1
    ((isCompact_Icc.prod isCompact_Icc).uniformContinuousOn_of_continuous hG) ε hε
  refine ⟨min δ 1, by positivity, fun h hh hlt k hk => ?_⟩
  have h1 : h < δ := hlt.trans_le (min_le_left _ _)
  have h2 : h ≤ 1 := (hlt.trans_le (min_le_right _ _)).le
  set c := t₀ + k * h with hc
  have hkh : 0 ≤ (k : ℝ) * h := by positivity
  have hch : t₀ + (k + 1) * h = c + h := by rw [hc]; ring
  rw [hch] at hk
  have hsub : Icc c (c + h) ⊆ Icc t₀ T := Icc_subset_Icc (by linarith) hk
  have hcm : c ∈ Icc c (c + h) := ⟨le_refl _, by linarith⟩
  have := integrate_bound (F := fun t => y t - y c - (t - c) • Φ c (y c) h)
    (F' := fun t => v t (y t) - Φ c (y c) h) (A := ε) (c := c) (d := c + h) 0 (by simp)
    (fun s hs => by
      have h3 := ((hy s (hsub hs)).mono hsub).sub_const (y c)
      have h4 : HasDerivWithinAt (fun t : ℝ => (t - c) • Φ c (y c) h) (Φ c (y c) h)
          (Icc c (c + h)) s := by
        simpa using (((hasDerivAt_id s).sub_const c).smul_const (Φ c (y c) h)).hasDerivWithinAt
      exact h3.sub h4)
    (fun s hs => by
      have h3 := hu (s, 0) ⟨hsub hs, by simp⟩ (c, h) ⟨hsub hcm, hh, h2⟩ (by
        rw [Prod.dist_eq, max_lt_iff]
        constructor
        · rw [Real.dist_eq, abs_of_nonneg (by linarith [hs.1])]; change s - c < δ; linarith [hs.2]
        · rw [Real.dist_eq]; simpa [abs_of_nonneg hh] using h1)
      rw [dist_eq_norm] at h3
      simpa [h0] using h3.le) (c + h) ⟨by linarith, le_rfl⟩
  rw [localError, hch, ← hc, ← sub_sub]
  simpa [mul_comm] using this

/-- Entry 164, **convergence theorem for one-step methods**: if `Φ` is continuous, Lipschitz in space
(stability) and `Φ(t, x, 0) = v(t, x)` (consistency), the values at the final time converge to the
solution of `y' = v t y` as the number of steps tends to infinity. -/
theorem oneStep_tendsto {v : ℝ → E → E} {Φ : ℝ → E → ℝ → E} {y : ℝ → E} {K : NNReal} {t₀ T h₀ : ℝ}
    (hT : t₀ ≤ T) (hh₀ : 0 < h₀) (hΦ : Continuous fun q : ℝ × E × ℝ => Φ q.1 q.2.1 q.2.2)
    (hL : ∀ t ∈ Icc t₀ T, ∀ h ∈ Icc 0 h₀, LipschitzWith K fun x => Φ t x h)
    (h0 : ∀ t x, Φ t x 0 = v t x)
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t) :
    Tendsto (fun n : ℕ => oneStep Φ t₀ ((T - t₀) / n) (y t₀) n) atTop (𝓝 (y T)) := by
  rw [Metric.tendsto_nhds]
  intro ε hε
  set B := (T - t₀) * Real.exp (K * (T - t₀))
  have hB : 0 ≤ B := mul_nonneg (by linarith) (Real.exp_pos _).le
  obtain ⟨δ, hδ, hc⟩ := consistent_of_continuous hΦ h0 hy (ε := ε / (B + 1)) (by positivity)
  have hl := tendsto_const_div_atTop_nhds_zero_nat (T - t₀)
  filter_upwards [eventually_gt_atTop 0, hl.eventually (gt_mem_nhds hδ),
    hl.eventually (gt_mem_nhds hh₀)] with n hn h1 h2
  have hn' : (n : ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  have e : t₀ + n * ((T - t₀) / n) = T := by field_simp; ring
  have h3 : 0 ≤ (T - t₀) / n := div_nonneg (by linarith) (Nat.cast_nonneg n)
  have := oneStep_error h3 (by positivity) (fun k hk =>
    hL _ ⟨by have : 0 ≤ (k : ℝ) * ((T - t₀) / n) := by positivity
             linarith, by linarith⟩ _ ⟨h3, h2.le⟩) (hc _ h3 h1) e.le
  rw [e] at this
  rw [dist_comm, dist_eq_norm]
  refine this.trans_lt ?_
  change B * (ε / (B + 1)) < ε
  rw [← mul_div_assoc, div_lt_iff₀ (by positivity)]; nlinarith

/-- The increment function of the **explicit midpoint method** (Runge-Kutta of order two). -/
noncomputable def midpoint (v : ℝ → E → E) (t : ℝ) (x : E) (h : ℝ) : E :=
  v (t + h / 2) (x + (h / 2) • v t x)

theorem midpoint_lipschitz {v : ℝ → E → E} {K : NNReal} {t h : ℝ} (hh : 0 ≤ h)
    (h1 : LipschitzWith K (v t)) (h2 : LipschitzWith K (v (t + h / 2))) :
    LipschitzWith (K * (1 + (h / 2).toNNReal * K)) fun x => midpoint v t x h := by
  refine h2.comp (LipschitzWith.id.add ?_)
  refine LipschitzWith.of_dist_le_mul fun x z => ?_
  rw [dist_smul₀, Real.norm_of_nonneg (by positivity), NNReal.coe_mul,
    Real.coe_toNNReal _ (by positivity), mul_assoc]
  exact mul_le_mul_of_nonneg_left (h1.dist_le_mul x z) (by positivity)

/-- Entry 165, **local error of the midpoint method**: if `y' = v t y` on `[t₀, T]`, the function
`t ↦ v t (y t)` has a derivative `w` that is bounded by `M₂` and `M₃`-Lipschitz (for instance `y`
of class `C³`), the local error is at most `(M₃ / 6 + M₃ / 8 + K M₂ / 8) h³`. -/
theorem midpoint_localError {v : ℝ → E → E} {y w : ℝ → E} {K : NNReal} {t₀ T M₂ M₃ h : ℝ}
    (hh : 0 ≤ h) (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t))
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hw : ∀ t ∈ Icc t₀ T, HasDerivWithinAt (fun t => v t (y t)) (w t) (Icc t₀ T) t)
    (h₂ : ∀ t ∈ Icc t₀ T, ‖w t‖ ≤ M₂)
    (h₃ : ∀ s ∈ Icc t₀ T, ∀ t ∈ Icc t₀ T, ‖w s - w t‖ ≤ M₃ * |s - t|)
    {k : ℕ} (hk : t₀ + (k + 1) * h ≤ T) :
    ‖localError (midpoint v) y t₀ h k‖ ≤ (M₃ / 6 + M₃ / 8 + K * M₂ / 8) * h ^ 3 := by
  set c := t₀ + k * h with hc
  have hkh : 0 ≤ (k : ℝ) * h := by positivity
  have hch : t₀ + (k + 1) * h = c + h := by rw [hc]; ring
  rw [hch] at hk
  have hsub : Icc c (c + h) ⊆ Icc t₀ T := Icc_subset_Icc (by linarith) hk
  have hcm : c ∈ Icc c (c + h) := ⟨le_refl _, by linarith⟩
  have hem : c + h ∈ Icc c (c + h) := ⟨by linarith, le_rfl⟩
  have hmm : c + h / 2 ∈ Icc c (c + h) := ⟨by linarith, by linarith⟩
  set g : ℝ → E := fun t => v t (y t)
  have hlin : ∀ (a : E) (s : ℝ), HasDerivWithinAt (fun t : ℝ => (t - c) • a) a (Icc c (c + h)) s :=
    fun a s => by simpa using (((hasDerivAt_id s).sub_const c).smul_const a).hasDerivWithinAt
  have hquad : ∀ (a : E) (s : ℝ),
      HasDerivWithinAt (fun t : ℝ => ((t - c) ^ 2 / 2) • a) ((s - c) • a) (Icc c (c + h)) s :=
    fun a s => by
    have h1 := (((hasDerivAt_id s).sub_const c).pow 2).div_const 2
    have h2 : HasDerivAt (fun t : ℝ => (t - c) ^ 2 / 2) (s - c) s := by
      refine HasDerivAt.congr_deriv h1 ?_
      simp only [id]; push_cast; ring
    exact (h2.smul_const a).hasDerivWithinAt
  have hy' := fun s hs => (hy s (hsub hs)).mono hsub
  have hw' := fun s hs => (hw s (hsub hs)).mono hsub
  have b1 := integrate_bound (F := fun t => g t - g c - (t - c) • w c) (F' := fun t => w t - w c)
    (A := M₃) (d := c + h) 1 (by simp) (fun s hs => ((hw' s hs).sub_const _).sub (hlin _ s))
    (fun s hs => by
      have := h₃ s (hsub hs) c (hsub hcm)
      rwa [abs_of_nonneg (by linarith [hs.1]), ← pow_one (s - c)] at this)
  have b2 := integrate_bound (F := fun t => y t - y c - (t - c) • g c - ((t - c) ^ 2 / 2) • w c)
    (F' := fun t => g t - g c - (t - c) • w c) (A := M₃ / 2) (d := c + h) 2 (by simp)
    (fun s hs => ((((hy' s hs).sub_const _).sub (hlin _ s)).sub (hquad _ s)))
    (fun s hs => (b1 s hs).trans_eq (by push_cast; ring))
  have b3 := integrate_bound (F := fun t => g t - g c) (F' := w) (A := M₂) (d := c + h) 0 (by simp)
    (fun s hs => (hw' s hs).sub_const _) (fun s hs => by simpa using h₂ s (hsub hs))
  have b4 := integrate_bound (F := fun t => y t - y c - (t - c) • g c)
    (F' := fun t => g t - g c) (A := M₂) (d := c + h) 1 (by simp)
    (fun s hs => ((hy' s hs).sub_const _).sub (hlin _ s))
    (fun s hs => (b3 s hs).trans_eq (by push_cast; ring))
  have b1 := b1 _ hmm
  have b2 := b2 _ hem
  have b4 := b4 _ hmm
  simp only [add_sub_cancel_left] at b1 b2 b4
  have b5 := (hv _ (hsub hmm)).norm_sub_le (y (c + h / 2)) (y c + (h / 2) • g c)
  rw [← sub_sub] at b5
  have b6 := b5.trans (mul_le_mul_of_nonneg_left b4 K.coe_nonneg)
  have e : localError (midpoint v) y t₀ h k =
      (y (c + h) - y c - h • g c - (h ^ 2 / 2) • w c) -
        h • (g (c + h / 2) - g c - (h / 2) • w c) +
        h • (v (c + h / 2) (y (c + h / 2)) - v (c + h / 2) (y c + (h / 2) • g c)) := by
    rw [localError, hch, ← hc]
    simp only [midpoint, g]
    module
  rw [e]
  refine (norm_add_le _ _).trans ((add_le_add_left (norm_sub_le _ _) _).trans ?_)
  rw [norm_smul, norm_smul, Real.norm_of_nonneg hh]
  have c1 := mul_le_mul_of_nonneg_left b1 hh
  have c2 := mul_le_mul_of_nonneg_left b6 hh
  refine (add_le_add (add_le_add b2 c1) c2).trans_eq ?_
  push_cast; ring

/-- Entry 165, the **midpoint method converges with order two**: under the conditions of
`midpoint_localError`, the error at every node in `[t₀, T]` is at most `h²` times a factor which stays
bounded for bounded `h`. -/
theorem midpoint_order {v : ℝ → E → E} {y w : ℝ → E} {K : NNReal} {t₀ T M₂ M₃ h : ℝ}
    (hh : 0 ≤ h) (hM₃ : 0 ≤ M₃) (hv : ∀ t ∈ Icc t₀ T, LipschitzWith K (v t))
    (hy : ∀ t ∈ Icc t₀ T, HasDerivWithinAt y (v t (y t)) (Icc t₀ T) t)
    (hw : ∀ t ∈ Icc t₀ T, HasDerivWithinAt (fun t => v t (y t)) (w t) (Icc t₀ T) t)
    (h₂ : ∀ t ∈ Icc t₀ T, ‖w t‖ ≤ M₂)
    (h₃ : ∀ s ∈ Icc t₀ T, ∀ t ∈ Icc t₀ T, ‖w s - w t‖ ≤ M₃ * |s - t|)
    {n : ℕ} (hn : t₀ + n * h ≤ T) :
    ‖y (t₀ + n * h) - oneStep (midpoint v) t₀ h (y t₀) n‖ ≤
      (T - t₀) * Real.exp ((K * (1 + (h / 2).toNNReal * K) : NNReal) * (T - t₀)) *
        (M₃ / 6 + M₃ / 8 + K * M₂ / 8) * h ^ 2 := by
  have hnh : 0 ≤ (n : ℝ) * h := by positivity
  have hM₂ : 0 ≤ M₂ := (norm_nonneg _).trans (h₂ t₀ ⟨le_rfl, by linarith⟩)
  refine oneStep_order hh (by positivity) (fun k hk => ?_)
    (fun k hk => midpoint_localError hh hv hy hw h₂ h₃ hk) hn
  have hkh : 0 ≤ (k : ℝ) * h := by positivity
  exact midpoint_lipschitz hh (hv _ ⟨by linarith, by linarith⟩) (hv _ ⟨by linarith, by linarith⟩)

end Undergrad.Euler
