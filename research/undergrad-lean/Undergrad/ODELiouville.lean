import Undergrad.ODELinear

/-! # Liouville's formula for the Wronskian (entry 83) -/

namespace Undergrad.ODE

open Set Matrix

variable {n : Type*} [Fintype n] [DecidableEq n]

/-- Derivative of a determinant, row by row. -/
theorem hasDerivAt_det {W : ℝ → Matrix n n ℝ} {W' : Matrix n n ℝ} {t : ℝ}
    (h : ∀ i j, HasDerivAt (fun s => W s i j) (W' i j) t) :
    HasDerivAt (fun s => (W s).det) (∑ i, ((W t).updateRow i (W' i)).det) t := by
  have h1 : ∀ σ : Equiv.Perm n, HasDerivAt (fun s => ∏ i, W s (σ i) i)
      (∑ i, (∏ j ∈ Finset.univ.erase i, W t (σ j) j) * W' (σ i) i) t := fun σ => by
    simpa [smul_eq_mul] using HasDerivAt.fun_finsetProd (u := Finset.univ) fun i _ => h (σ i) i
  have h2 : HasDerivAt (fun s => (W s).det) (∑ σ : Equiv.Perm n, (Equiv.Perm.sign σ : ℝ) *
      ∑ i, (∏ j ∈ Finset.univ.erase i, W t (σ j) j) * W' (σ i) i) t := by
    simp only [det_apply']
    exact HasDerivAt.fun_sum fun σ _ => (h1 σ).const_mul _
  refine h2.congr_deriv ?_
  simp only [det_apply', Finset.mul_sum]
  conv_rhs => rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun σ _ => ?_
  refine Eq.trans ?_ (Equiv.sum_comp σ fun i => (Equiv.Perm.sign σ : ℝ) *
    ∏ x, (W t).updateRow i (W' i) (σ x) x)
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [← Finset.mul_prod_erase Finset.univ _ (Finset.mem_univ i), updateRow_self, mul_comm (W' _ _)]
  congr 2
  refine Finset.prod_congr rfl fun j hj => ?_
  rw [updateRow_ne (σ.injective.ne (Finset.ne_of_mem_erase hj))]

/-- The **Wronskian satisfies `w' = tr(A) w`** when the columns of `W` solve `x' = A(t) x`, that is
`W' = A W`. -/
theorem hasDerivAt_wronskian {A : Matrix n n ℝ} {W : ℝ → Matrix n n ℝ} {t : ℝ}
    (h : ∀ i j, HasDerivAt (fun s => W s i j) ((A * W t) i j) t) :
    HasDerivAt (fun s => (W s).det) (A.trace * (W t).det) t := by
  refine (hasDerivAt_det h).congr_deriv ?_
  rw [trace, Finset.sum_mul]
  refine Finset.sum_congr rfl fun i _ => ?_
  have : (A * W t) i = ∑ k, A i k • W t k := by
    ext j; rw [Matrix.mul_apply, Finset.sum_apply]; rfl
  rw [this, det_updateRow_sum]; rfl

/-- Entry 83, **Liouville's formula**: if the columns of `W` solve `x' = A(t) x` on an open interval
`I`, with `A` continuous, then `det W(t) = det W(t₀) exp (∫_{t₀}^t tr A)`. -/
theorem liouville {I : Set ℝ} (hI : IsOpen I) (hIc : I.OrdConnected) {A W : ℝ → Matrix n n ℝ}
    (hA : ∀ i j, ContinuousOn (fun s => A s i j) I)
    (h : ∀ t ∈ I, ∀ i j, HasDerivAt (fun s => W s i j) ((A t * W t) i j) t) {t₀ t : ℝ}
    (ht₀ : t₀ ∈ I) (ht : t ∈ I) :
    (W t).det = (W t₀).det * Real.exp (∫ s in t₀..t, (A s).trace) := by
  have htr : ContinuousOn (fun s => (A s).trace) I := by
    simp only [trace, diag]; exact continuousOn_finsetSum _ fun i _ => hA i i
  let P : ℝ → ℝ := fun t => ∫ s in t₀..t, (A s).trace
  have hP : ∀ t ∈ I, HasDerivAt P (A t).trace t := fun t ht =>
    intervalIntegral.integral_hasDerivAt_right
      ((htr.mono (hIc.uIcc_subset ht₀ ht)).intervalIntegrable)
      (htr.stronglyMeasurableAtFilter hI t ht) (htr.continuousAt (hI.mem_nhds ht))
  have hg : ∀ t ∈ I, HasDerivAt (fun s => (W s).det * Real.exp (-P s)) 0 t := fun t ht => by
    refine ((hasDerivAt_wronskian (h t ht)).mul (hP t ht).neg.exp).congr_deriv ?_
    ring
  have hc := hI.is_const_of_deriv_eq_zero hIc.isPreconnected
    (fun t ht => (hg t ht).differentiableAt.differentiableWithinAt) (fun t ht => (hg t ht).deriv)
    ht ht₀
  have h0 : P t₀ = 0 := intervalIntegral.integral_same
  simp only [h0, neg_zero, Real.exp_zero, mul_one] at hc
  rw [← hc, mul_assoc, ← Real.exp_add]
  simp [P]

/-- The Wronskian vanishes everywhere or nowhere. -/
theorem wronskian_ne_zero_iff {I : Set ℝ} (hI : IsOpen I) (hIc : I.OrdConnected)
    {A W : ℝ → Matrix n n ℝ} (hA : ∀ i j, ContinuousOn (fun s => A s i j) I)
    (h : ∀ t ∈ I, ∀ i j, HasDerivAt (fun s => W s i j) ((A t * W t) i j) t) {t₀ t : ℝ}
    (ht₀ : t₀ ∈ I) (ht : t ∈ I) : (W t).det ≠ 0 ↔ (W t₀).det ≠ 0 := by
  rw [liouville hI hIc hA h ht₀ ht]; simp [Real.exp_ne_zero]

end Undergrad.ODE
