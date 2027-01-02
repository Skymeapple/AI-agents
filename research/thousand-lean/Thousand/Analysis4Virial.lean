import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.SpecialFunctions.Pow.Deriv
import Mathlib.Analysis.InnerProductSpace.PiL2

/-! # The virial theorem -/

open Filter Topology MeasureTheory
open scoped InnerProductSpace

namespace Thousand.Virial

variable {ι : Type*} [Fintype ι] {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The kinetic energy of particles with masses `m i` and trajectories `q i`. -/
noncomputable def kinetic (m : ι → ℝ) (q : ι → ℝ → E) (t : ℝ) : ℝ := ∑ i, m i / 2 * ‖deriv (q i) t‖ ^ 2

/-- The virial `∑ F_i · q_i` of the forces. -/
noncomputable def virial (F q : ι → ℝ → E) (t : ℝ) : ℝ := ∑ i, ⟪F i t, q i t⟫_ℝ

/-- The time average of `f` over `[0, τ]`. -/
noncomputable def average (f : ℝ → ℝ) (τ : ℝ) : ℝ := τ⁻¹ * ∫ t in (0 : ℝ)..τ, f t

/-- The scalar virial `G = ∑ p_i · q_i`, the derivative of half the moment of inertia. -/
noncomputable def scalarVirial (m : ι → ℝ) (q : ι → ℝ → E) (t : ℝ) : ℝ := ∑ i, ⟪m i • deriv (q i) t, q i t⟫_ℝ

/-- `dG/dt = 2 T + ∑ F_i · q_i`. -/
lemma hasDerivAt_scalarVirial {m : ι → ℝ} {q F : ι → ℝ → E} {t : ℝ} (hq : ∀ i, DifferentiableAt ℝ (q i) t)
    (hN : ∀ i, HasDerivAt (fun t => m i • deriv (q i) t) (F i t) t) :
    HasDerivAt (scalarVirial m q) (2 * kinetic m q t + virial F q t) t := by
  have h1 : HasDerivAt (scalarVirial m q) (∑ i, (⟪m i • deriv (q i) t, deriv (q i) t⟫_ℝ + ⟪F i t, q i t⟫_ℝ)) t :=
    HasDerivAt.fun_sum fun i _ => (hN i).inner ℝ (hq i).hasDerivAt
  refine h1.congr_deriv ?_
  rw [kinetic, virial, Finset.sum_add_distrib, Finset.mul_sum]
  congr 1
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [real_inner_smul_left, real_inner_self_eq_norm_sq]; ring

/-- Q620602, **virial theorem**: let finitely many particles with masses `m i` move by Newton's equations `(m_i q_i')' = F_i` for all times
`t ≥ 0`, the forces along the motion being continuous in time, and let positions and momenta remain bounded. Then the time average over `[0, τ]` of
`2 T + ∑ F_i · q_i`, with the kinetic energy `T`, tends to zero for `τ → ∞`; in particular, if the average of the kinetic energy
converges to `T̄`, then the average of the virial `∑ F_i · q_i` converges to `-2 T̄`. -/
theorem virial_theorem {m : ι → ℝ} {q F : ι → ℝ → E} (hq : ∀ i, ∀ t, 0 ≤ t → DifferentiableAt ℝ (q i) t)
    (hN : ∀ i, ∀ t, 0 ≤ t → HasDerivAt (fun t => m i • deriv (q i) t) (F i t) t) (hF : ∀ i, ContinuousOn (F i) (Set.Ici 0))
    {C : ℝ} (hbq : ∀ i, ∀ t, 0 ≤ t → ‖q i t‖ ≤ C) (hbp : ∀ i, ∀ t, 0 ≤ t → ‖m i • deriv (q i) t‖ ≤ C) :
    Tendsto (average fun t => 2 * kinetic m q t + virial F q t) atTop (𝓝 0) ∧
    ∀ K, Tendsto (average (kinetic m q)) atTop (𝓝 K) → Tendsto (average (virial F q)) atTop (𝓝 (-(2 * K))) := by
  have hqc : ∀ i, ContinuousOn (q i) (Set.Ici 0) := fun i t ht => (hq i t ht).continuousAt.continuousWithinAt
  have hkc : ContinuousOn (kinetic m q) (Set.Ici 0) := by
    refine continuousOn_finsetSum _ fun i _ => ?_
    by_cases hm : m i = 0
    · simp only [hm, zero_div, zero_mul]; exact continuousOn_const
    · have h1 : ContinuousOn (fun t => (m i)⁻¹ • m i • deriv (q i) t) (Set.Ici 0) :=
        ContinuousOn.const_smul (fun t ht => (hN i t ht).continuousAt.continuousWithinAt) _
      simp only [inv_smul_smul₀ hm] at h1
      exact (h1.norm.pow 2).const_mul _
  have hvc : ContinuousOn (virial F q) (Set.Ici 0) := continuousOn_finsetSum _ fun i _ => (hF i).inner (hqc i)
  have hsub : ∀ {τ : ℝ}, 0 ≤ τ → Set.uIcc 0 τ ⊆ Set.Ici 0 := fun {τ} h => by rw [Set.uIcc_of_le h]; exact Set.Icc_subset_Ici_self
  have h1 : Tendsto (average fun t => 2 * kinetic m q t + virial F q t) atTop (𝓝 0) := by
    have hbound : ∀ t, 0 ≤ t → |scalarVirial m q t| ≤ Fintype.card ι * (C * C) := fun t ht => by
      refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
      rw [← nsmul_eq_mul, ← Finset.card_univ]
      refine Finset.sum_le_card_nsmul _ _ _ fun i _ => (abs_real_inner_le_norm _ _).trans ?_
      have := (norm_nonneg _).trans (hbq i t ht)
      exact mul_le_mul (hbp i t ht) (hbq i t ht) (norm_nonneg _) this
    have h2 : Tendsto (fun τ : ℝ => τ⁻¹ * (2 * (Fintype.card ι * (C * C)))) atTop (𝓝 0) := by
      simpa using tendsto_inv_atTop_zero.mul_const (2 * (Fintype.card ι * (C * C)))
    refine squeeze_zero_norm' ?_ h2
    filter_upwards [eventually_gt_atTop 0] with τ hτ
    have h3 : ∫ t in (0 : ℝ)..τ, (2 * kinetic m q t + virial F q t) = scalarVirial m q τ - scalarVirial m q 0 :=
      intervalIntegral.integral_eq_sub_of_hasDerivAt
        (fun t ht => hasDerivAt_scalarVirial (fun i => hq i t (hsub hτ.le ht)) fun i => hN i t (hsub hτ.le ht))
        (((hkc.const_mul 2).add hvc).mono (hsub hτ.le)).intervalIntegrable
    rw [average, h3, norm_mul, Real.norm_eq_abs, Real.norm_eq_abs, abs_of_pos (inv_pos.2 hτ)]
    gcongr
    exact (abs_sub _ _).trans (by linarith [hbound τ hτ.le, hbound 0 le_rfl])
  refine ⟨h1, fun K hK => ?_⟩
  have h2 := h1.sub (hK.const_mul 2)
  rw [zero_sub] at h2
  refine h2.congr' ?_
  filter_upwards [eventually_ge_atTop 0] with τ hτ
  have i1 := ((hkc.mono (hsub hτ)).intervalIntegrable (μ := volume)).const_mul 2
  have i2 := (hvc.mono (hsub hτ)).intervalIntegrable (μ := volume)
  rw [average, average, average, intervalIntegral.integral_add i1 i2, intervalIntegral.integral_const_mul]
  ring

/-- Euler's identity: for a potential `V` that is positively homogeneous of degree `n`, `∇V(q) · q = n V(q)`. -/
lemma euler_homogeneous {W : Type*} [NormedAddCommGroup W] [NormedSpace ℝ W] {V : W → ℝ} {n : ℝ} {q : W}
    (hV : ∀ l : ℝ, 0 < l → V (l • q) = l ^ n * V q) (hd : DifferentiableAt ℝ V q) : fderiv ℝ V q q = n * V q := by
  have h1 : HasDerivAt (fun l : ℝ => V (l • q)) (fderiv ℝ V q q) 1 := by
    have h2 : HasDerivAt (fun l : ℝ => l • q) q 1 := by simpa using (hasDerivAt_id (1 : ℝ)).smul_const q
    exact HasFDerivAt.comp_hasDerivAt (f := fun l : ℝ => l • q) (1 : ℝ) (by rw [one_smul]; exact hd.hasFDerivAt) h2
  have h3 : HasDerivAt (fun l : ℝ => l ^ n * V q) (n * V q) 1 := by
    simpa using (Real.hasDerivAt_rpow_const (p := n) (Or.inl (one_ne_zero (α := ℝ)))).mul_const (V q)
  refine h1.unique (h3.congr_of_eventuallyEq ?_)
  filter_upwards [lt_mem_nhds one_pos] with l hl using hV l hl

/-- The **virial theorem** (Q620602) for a homogeneous potential: let the forces be `F_i = -∂V/∂q_i` for a potential energy `V` that is positively
homogeneous of degree `n` and differentiable along the motion (for example `n = -1` for gravitation as long as the particles do not
collide, `n = 2` for harmonic forces). Then the time average of `2 T - n V` tends to zero; if the averages of `T` and `V`
converge to `T̄` and `V̄`, then `2 T̄ = n V̄`. -/
theorem virial_homogeneous {m : ι → ℝ} {q : ι → ℝ → E} {V : (ι → E) → ℝ} {n : ℝ}
    (hV : ∀ t, 0 ≤ t → ∀ l : ℝ, 0 < l → V (l • fun i => q i t) = l ^ n * V fun i => q i t)
    (hVd : ∀ t, 0 ≤ t → DifferentiableAt ℝ V fun i => q i t) {F : ι → ℝ → E}
    (hVF : ∀ t, 0 ≤ t → ∀ w : ι → E, fderiv ℝ V (fun i => q i t) w = -∑ i, ⟪F i t, w i⟫_ℝ)
    (hq : ∀ i, ∀ t, 0 ≤ t → DifferentiableAt ℝ (q i) t)
    (hN : ∀ i, ∀ t, 0 ≤ t → HasDerivAt (fun t => m i • deriv (q i) t) (F i t) t) (hF : ∀ i, ContinuousOn (F i) (Set.Ici 0))
    {C : ℝ} (hbq : ∀ i, ∀ t, 0 ≤ t → ‖q i t‖ ≤ C) (hbp : ∀ i, ∀ t, 0 ≤ t → ‖m i • deriv (q i) t‖ ≤ C) :
    Tendsto (average fun t => 2 * kinetic m q t - n * V fun i => q i t) atTop (𝓝 0) ∧
    ∀ K U, Tendsto (average (kinetic m q)) atTop (𝓝 K) → Tendsto (average fun t => V fun i => q i t) atTop (𝓝 U) → 2 * K = n * U := by
  have h1 := virial_theorem hq hN hF hbq hbp
  have h2 : ∀ t, 0 ≤ t → virial F q t = -(n * V fun i => q i t) := fun t ht => by
    rw [← euler_homogeneous (hV t ht) (hVd t ht), hVF t ht, neg_neg]; rfl
  have hav : ∀ {f g : ℝ → ℝ}, (∀ t, 0 ≤ t → f t = g t) → average f =ᶠ[atTop] average g := fun {f g} h => by
    filter_upwards [eventually_ge_atTop 0] with τ hτ
    rw [average, average]; congr 1
    exact intervalIntegral.integral_congr fun t ht => h t (by rw [Set.uIcc_of_le hτ] at ht; exact ht.1)
  refine ⟨h1.1.congr' (hav fun t ht => by rw [h2 t ht]; ring), fun K U hK hU => ?_⟩
  have h3 := (h1.2 K hK).congr' (hav h2)
  have h4 : average (fun t => -(n * V fun i => q i t)) = fun τ => -(n * average (fun t => V fun i => q i t) τ) := by
    funext τ; simp only [average, intervalIntegral.integral_neg, intervalIntegral.integral_const_mul]; ring
  rw [h4] at h3
  have := tendsto_nhds_unique h3 (hU.const_mul n).neg
  linarith

end Thousand.Virial
