import Discipline.PhysicsMaxwell

/-! # Poynting's theorem -/

open MeasureTheory Set Discipline.Maxwell Discipline.Fields

namespace Thousand.Poynting

/-- The energy density `u = (ε₀ |E|² + |B|² / μ₀) / 2` of the electromagnetic field. -/
noncomputable def energyDensity (ε₀ μ₀ : ℝ) (E B : Fin 3 → ST → ℝ) (p : ST) : ℝ :=
  (ε₀ * ∑ i, E i p ^ 2 + 1 / μ₀ * ∑ i, B i p ^ 2) / 2

/-- The Poynting vector `S = E × B / μ₀`, the density of the energy flow. -/
noncomputable def poynting (μ₀ : ℝ) (E B : Fin 3 → ST → ℝ) : Fin 3 → ST → ℝ :=
  ![fun p => 1 / μ₀ * (E 1 p * B 2 p - E 2 p * B 1 p), fun p => 1 / μ₀ * (E 2 p * B 0 p - E 0 p * B 2 p),
    fun p => 1 / μ₀ * (E 0 p * B 1 p - E 1 p * B 0 p)]

/-- The work `J · E` done by the field on the charges, per unit of volume and time. -/
noncomputable def work (J E : Fin 3 → ST → ℝ) (p : ST) : ℝ := ∑ i, J i p * E i p

variable {ε₀ μ₀ : ℝ} {ρ : ST → ℝ} {J E B : Fin 3 → ST → ℝ}

lemma contDiff_energyDensity (hE : ∀ i, ContDiff ℝ 1 (E i)) (hB : ∀ i, ContDiff ℝ 1 (B i)) :
    ContDiff ℝ 1 (energyDensity ε₀ μ₀ E B) := by
  unfold energyDensity
  exact ((contDiff_const.mul (ContDiff.sum fun i _ => (hE i).pow 2)).add
    (contDiff_const.mul (ContDiff.sum fun i _ => (hB i).pow 2))).div_const 2

lemma contDiff_poynting (hE : ∀ i, ContDiff ℝ 1 (E i)) (hB : ∀ i, ContDiff ℝ 1 (B i)) (i : Fin 3) :
    ContDiff ℝ 1 (poynting μ₀ E B i) := by
  fin_cases i <;> exact contDiff_const.mul (((hE _).mul (hB _)).sub ((hE _).mul (hB _)))

/-- Q1637085, **Poynting's theorem**, local form: for a `C¹` solution of Maxwell's equations with charge density `ρ` and current density
`J`, with the energy density `u = (ε₀ |E|² + |B|² / μ₀) / 2` and the Poynting vector `S = E × B / μ₀`,
`-∂u/∂t = div S + J · E`. -/
theorem poynting_local (hε : 0 < ε₀) (hμ : 0 < μ₀) (hE : ∀ i, ContDiff ℝ 1 (E i)) (hB : ∀ i, ContDiff ℝ 1 (B i))
    (h : Maxwell ε₀ μ₀ ρ J E B) (p : ST) :
    -dt (energyDensity ε₀ μ₀ E B) p = div (poynting μ₀ E B) p + work J E p := by
  have dE : ∀ i, Differentiable ℝ (E i) := fun i => (hE i).differentiable one_ne_zero
  have dB : ∀ i, Differentiable ℝ (B i) := fun i => (hB i).differentiable one_ne_zero
  have hu : dt (energyDensity ε₀ μ₀ E B) p = ε₀ * ∑ i, E i p * dt (E i) p + 1 / μ₀ * ∑ i, B i p * dt (B i) p := by
    have h1 : ∀ {F : Fin 3 → ST → ℝ}, (∀ i, Differentiable ℝ (F i)) →
        HasFDerivAt (fun p => ∑ i, F i p ^ 2) (∑ i, (2 * F i p) • fderiv ℝ (F i) p) p := fun {F} hF =>
      HasFDerivAt.fun_sum fun i _ => by simpa using (hF i p).hasFDerivAt.pow 2
    have h2 := (((h1 dE).const_mul ε₀).add ((h1 dB).const_mul (1 / μ₀))).mul_const (1 / 2 : ℝ)
    have h3 : energyDensity ε₀ μ₀ E B =
        fun y => (((fun p => ε₀ * ∑ i, E i p ^ 2) + fun p => 1 / μ₀ * ∑ i, B i p ^ 2) y) * (1 / 2 : ℝ) := by
      funext y; simp only [energyDensity, Pi.add_apply]; ring
    rw [dt, D, h3, h2.fderiv]
    simp [Fin.sum_univ_three, D]; ring
  have hS : ∀ (c : ℝ) (a b a' b' : Fin 3) (v : ST), D v (fun p => c * (E a p * B b p - E a' p * B b' p)) p =
      c * (D v (E a) p * B b p + E a p * D v (B b) p - (D v (E a') p * B b' p + E a' p * D v (B b') p)) := fun c a b a' b' v => by
    have e1 : Differentiable ℝ fun p => E a p * B b p := (dE a).mul (dB b)
    have e2 : Differentiable ℝ fun p => E a' p * B b' p := (dE a').mul (dB b')
    rw [D_const_mul (f := fun p => E a p * B b p - E a' p * B b' p) (e1.sub e2), D_sub e1 e2, D_mul (dE a) (dB b), D_mul (dE a') (dB b')]
  have hdiv : div (poynting μ₀ E B) p = 1 / μ₀ * (∑ i, B i p * curl E i p - ∑ i, E i p * curl B i p) := by
    simp only [div, poynting, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, dx, hS, Fin.sum_univ_three, curl]
    ring
  rw [hu, hdiv, work]
  have h1 : ∀ i, dt (B i) p = -curl E i p := fun i => by rw [h.faraday]; ring
  have h2 : ∀ i, curl B i p = μ₀ * J i p + μ₀ * ε₀ * dt (E i) p := fun i => h.ampere i p
  simp only [h1, h2, Fin.sum_univ_three]
  field_simp
  ring

/-- Q1637085, **Poynting's theorem**, integral form on a box: the energy of the field in the box `V = [a, b]` decreases at the rate given by the
flux of the Poynting vector out of `V` (the sum over the three pairs of opposite faces) plus the work done by the field on the
charges in `V`: `-d/dt ∫_V u = ∮_{∂V} S · dA + ∫_V J · E`. -/
theorem poynting_integral (hε : 0 < ε₀) (hμ : 0 < μ₀) (hE : ∀ i, ContDiff ℝ 1 (E i)) (hB : ∀ i, ContDiff ℝ 1 (B i))
    (hJ : ∀ i, Continuous (J i)) (h : Maxwell ε₀ μ₀ ρ J E B) {a b : Fin 3 → ℝ} (hab : a ≤ b) (t : ℝ) :
    HasDerivAt (fun t => ∫ x in Icc a b, energyDensity ε₀ μ₀ E B (t, x))
      (-(∑ i : Fin 3, ((∫ y in Icc (a ∘ i.succAbove) (b ∘ i.succAbove), poynting μ₀ E B i (t, i.insertNth (b i) y)) -
          ∫ y in Icc (a ∘ i.succAbove) (b ∘ i.succAbove), poynting μ₀ E B i (t, i.insertNth (a i) y)) +
        ∫ x in Icc a b, work J E (t, x))) t := by
  have hu := contDiff_energyDensity (ε₀ := ε₀) (μ₀ := μ₀) hE hB
  have hS := contDiff_poynting (μ₀ := μ₀) hE hB
  have hdu : Continuous (dt (energyDensity ε₀ μ₀ E B)) := (hu.continuous_fderiv one_ne_zero).clm_apply continuous_const
  have hw : Continuous (work J E) := continuous_finsetSum _ fun i _ => (hJ i).mul (hE i).continuous
  have hdS : ∀ i, Continuous (dx i (poynting μ₀ E B i)) := fun i => ((hS i).continuous_fderiv one_ne_zero).clm_apply continuous_const
  have hsl : ∀ {f : ST → ℝ}, Continuous f → ∀ s, IntegrableOn (fun x => f (s, x)) (Icc a b) := fun hf s =>
    (hf.comp (Continuous.prodMk_right s)).continuousOn.integrableOn_compact isCompact_Icc
  obtain ⟨C, hC⟩ := ((isCompact_closedBall t 1).prod (isCompact_Icc (a := a) (b := b))).exists_bound_of_continuousOn hdu.continuousOn
  have h1 := hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := volume.restrict (Icc a b)) (bound := fun _ => C)
    (F := fun t x => energyDensity ε₀ μ₀ E B (t, x)) (F' := fun t x => dt (energyDensity ε₀ μ₀ E B) (t, x))
    (Metric.closedBall_mem_nhds t one_pos) (.of_forall fun s => (hsl hu.continuous s).aestronglyMeasurable) (hsl hu.continuous t)
    (hsl hdu t).aestronglyMeasurable
    ((ae_restrict_iff' measurableSet_Icc).2 (.of_forall fun x hx s hs => hC (s, x) ⟨hs, hx⟩))
    (continuousOn_const.integrableOn_compact (isCompact_Icc (a := a) (b := b))) (.of_forall fun x s _ => by
      have h2 := ((hu.differentiable one_ne_zero) (s, x)).hasFDerivAt.comp_hasDerivAt s
        ((hasDerivAt_id s).prodMk (hasDerivAt_const s x))
      exact h2)
  refine h1.2.congr_deriv ?_
  have h3 := integral_divergence_of_hasFDerivAt_off_countable' a b hab (fun i x => poynting μ₀ E B i (t, x))
    (fun i x => (fderiv ℝ (poynting μ₀ E B i) (t, x)).comp (ContinuousLinearMap.inr ℝ ℝ (Fin 3 → ℝ))) ∅ countable_empty
    (fun i => ((hS i).continuous.comp (Continuous.prodMk_right t)).continuousOn)
    (fun x _ i => (((hS i).differentiable one_ne_zero) (t, x)).hasFDerivAt.comp x (hasFDerivAt_prodMk_right t x))
    (by
      refine integrable_finsetSum _ fun i _ => ?_
      exact hsl (hdS i) t)
  rw [← h3, ← integral_add, ← integral_neg]
  · refine integral_congr_ae (.of_forall fun x => ?_)
    have h4 := poynting_local hε hμ hE hB h (t, x)
    simp only [Fin.sum_univ_three]
    have h5 : div (poynting μ₀ E B) (t, x) = fderiv ℝ (poynting μ₀ E B 0) (t, x) (0, Pi.single 0 1) +
      fderiv ℝ (poynting μ₀ E B 1) (t, x) (0, Pi.single 1 1) + fderiv ℝ (poynting μ₀ E B 2) (t, x) (0, Pi.single 2 1) := rfl
    rw [h5] at h4
    have h6 : dt (energyDensity ε₀ μ₀ E B) (t, x) = -(fderiv ℝ (poynting μ₀ E B 0) (t, x) (0, Pi.single 0 1) +
      fderiv ℝ (poynting μ₀ E B 1) (t, x) (0, Pi.single 1 1) + fderiv ℝ (poynting μ₀ E B 2) (t, x) (0, Pi.single 2 1) + work J E (t, x)) := by
      linarith
    refine h6.trans ?_
    rw [Fin.sum_univ_three]; rfl
  · exact integrable_finsetSum _ fun i _ => hsl (hdS i) t
  · exact hsl hw t

end Thousand.Poynting
