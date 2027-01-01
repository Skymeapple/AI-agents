import Discipline.FlowTools
import Undergrad.ODEInstability

/-! # The threshold of the SEIR model with demography (30)

`S, E, I, R` are fractions of a population with birth and death rate `μ`; `β` is the transmission
rate, `1/σ` the mean latent period and `1/g` the mean infectious period. -/

namespace Discipline.SEIR

open Set Filter Topology Matrix Undergrad.ODE

/-- The SEIR vector field, coordinates in the order `S, E, I, R`. -/
def field (μ β σ g : ℝ) (x : Fin 4 → ℝ) : Fin 4 → ℝ :=
  ![μ - β * x 0 * x 2 - μ * x 0, β * x 0 * x 2 - (σ + μ) * x 1, σ * x 1 - (g + μ) * x 2,
    g * x 2 - μ * x 3]

/-- The disease-free equilibrium. -/
def dfe : Fin 4 → ℝ := ![1, 0, 0, 0]

/-- The Jacobian matrix at the disease-free equilibrium, see `hasFDerivAt_field`. -/
def jacobian (μ β σ g : ℝ) : Matrix (Fin 4) (Fin 4) ℝ :=
  !![-μ, 0, -β, 0; 0, -(σ + μ), β, 0; 0, σ, -(g + μ), 0; 0, 0, g, -μ]

/-- New infections in the infected compartments `E, I`, linearised at the disease-free equilibrium. -/
def newInfections (β : ℝ) : Matrix (Fin 2) (Fin 2) ℝ := !![0, β; 0, 0]

/-- Transitions out of (positive) and between the infected compartments `E, I`. -/
def transitions (μ σ g : ℝ) : Matrix (Fin 2) (Fin 2) ℝ := !![σ + μ, 0; -σ, g + μ]

/-- The next-generation matrix `F V⁻¹`. -/
noncomputable def nextGeneration (μ β σ g : ℝ) : Matrix (Fin 2) (Fin 2) ℝ :=
  newInfections β * (transitions μ σ g)⁻¹

/-- The basic reproduction number: the spectral radius of the next-generation matrix. -/
noncomputable def R0 (μ β σ g : ℝ) : ℝ :=
  (spectralRadius ℂ ((nextGeneration μ β σ g).map (algebraMap ℝ ℂ))).toReal

variable {μ β σ g : ℝ}

theorem field_dfe (μ β σ g : ℝ) : field μ β σ g dfe = 0 := by
  ext i; fin_cases i <;> simp [field, dfe]

/-- `F - V` is the infected block of the Jacobian, so the splitting into new infections and
transitions is that of the model. -/
theorem jacobian_infected (μ β σ g : ℝ) :
    (jacobian μ β σ g).submatrix ![1, 2] ![1, 2] = newInfections β - transitions μ σ g := by
  ext i j; fin_cases i <;> fin_cases j <;> simp [jacobian, newInfections, transitions]

/-- The Jacobian matrix, as a continuous linear map. -/
noncomputable def jacobianL (μ β σ g : ℝ) : (Fin 4 → ℝ) →L[ℝ] (Fin 4 → ℝ) :=
  LinearMap.toContinuousLinearMap (Matrix.toLin' (jacobian μ β σ g))

theorem hasFDerivAt_field (μ β σ g : ℝ) :
    HasFDerivAt (field μ β σ g) (jacobianL μ β σ g) dfe := by
  rw [hasFDerivAt_pi']
  have p : ∀ i : Fin 4, HasFDerivAt (fun x : Fin 4 → ℝ => x i)
      (ContinuousLinearMap.proj (R := ℝ) (φ := fun _ : Fin 4 => ℝ) i) dfe := fun i => hasFDerivAt_apply i _
  have q := ((p 0).const_mul β).mul (p 2)
  intro i
  fin_cases i
  · refine ((q.const_sub μ).sub ((p 0).const_mul μ)).congr_fderiv ?_
    ext v
    simp [jacobianL, jacobian, dfe, Matrix.toLin'_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_four]
    try ring
  · refine (q.sub ((p 1).const_mul (σ + μ))).congr_fderiv ?_
    ext v
    simp [jacobianL, jacobian, dfe, Matrix.toLin'_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_four]
    try ring
  · refine (((p 1).const_mul σ).sub ((p 2).const_mul (g + μ))).congr_fderiv ?_
    ext v
    simp [jacobianL, jacobian, Matrix.toLin'_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_four]
    try ring
  · refine (((p 2).const_mul g).sub ((p 3).const_mul μ)).congr_fderiv ?_
    ext v
    simp [jacobianL, jacobian, Matrix.toLin'_apply, Matrix.mulVec, dotProduct, Fin.sum_univ_four]
    try ring

theorem nextGeneration_eq (hμ : 0 < μ) (hσ : 0 < σ) (hg : 0 < g) :
    nextGeneration μ β σ g =
      !![β * σ / ((σ + μ) * (g + μ)), β / (g + μ); 0, 0] := by
  have h1 : σ + μ ≠ 0 := by positivity
  have h2 : g + μ ≠ 0 := by positivity
  have hinv : (transitions μ σ g)⁻¹ = !![1 / (σ + μ), 0; σ / ((σ + μ) * (g + μ)), 1 / (g + μ)] := by
    refine Matrix.inv_eq_right_inv ?_
    ext i j
    fin_cases i <;> fin_cases j <;> simp [transitions, Matrix.mul_apply, Fin.sum_univ_two] <;>
      field_simp <;> ring
  rw [nextGeneration, hinv]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [newInfections, Matrix.mul_apply, Fin.sum_univ_two] <;> ring

/-- Entry 30, the basic reproduction number in closed form: the spectral radius of the
next-generation matrix is `β σ / ((σ + μ) (g + μ))`. -/
theorem R0_eq (hμ : 0 < μ) (hβ : 0 < β) (hσ : 0 < σ) (hg : 0 < g) :
    R0 μ β σ g = β * σ / ((σ + μ) * (g + μ)) := by
  set r := β * σ / ((σ + μ) * (g + μ)) with hr
  have hr0 : 0 < r := by positivity
  have hspec : spectrum ℂ ((nextGeneration μ β σ g).map (algebraMap ℝ ℂ)) = {0, (r : ℂ)} := by
    ext z
    rw [nextGeneration_eq hμ hσ hg, spectrum.mem_iff, Matrix.isUnit_iff_isUnit_det, isUnit_iff_ne_zero,
      not_not, Matrix.det_fin_two]
    simp only [Matrix.algebraMap_eq_diagonal, Matrix.sub_apply, Matrix.diagonal_apply, Matrix.map_apply,
      ← hr, Matrix.of_apply, Matrix.cons_val', Matrix.cons_val_zero, Matrix.cons_val_one,
      Matrix.cons_val_fin_one, mem_insert_iff, mem_singleton_iff]
    simp [sub_eq_zero, or_comm]
  rw [R0, spectralRadius, quasispectrum_eq_spectrum_union_zero, hspec, iSup_union, iSup_insert,
    iSup_singleton, iSup_singleton]
  simp [abs_of_pos hr0]

/-- The characteristic polynomial of the Jacobian, evaluated at a complex number. -/
theorem aeval_charpoly (μ β σ g : ℝ) (z : ℂ) :
    Polynomial.aeval z (jacobianL μ β σ g : (Fin 4 → ℝ) →ₗ[ℝ] (Fin 4 → ℝ)).charpoly =
      (z + μ) ^ 2 * (z ^ 2 + (σ + g + 2 * μ) * z + ((σ + μ) * (g + μ) - β * σ)) := by
  have h1 : (jacobianL μ β σ g : (Fin 4 → ℝ) →ₗ[ℝ] (Fin 4 → ℝ)).charpoly =
      (jacobian μ β σ g).charpoly := by
    rw [← Matrix.charpoly_toLin']; rfl
  rw [h1, Polynomial.aeval_def, ← Polynomial.eval_map, ← Matrix.charpoly_map, Matrix.eval_charpoly]
  simp [jacobian, Matrix.det_succ_row_zero, Fin.sum_univ_succ, Fin.succAbove, Matrix.scalar_apply,
    Matrix.diagonal_apply]
  ring

/-- Routh-Hurwitz in degree 2: with `p > 0`, all roots of `z² + p z + q` have negative real part
exactly when `q > 0`. -/
theorem quadratic_stable {p q : ℝ} (hp : 0 < p) :
    (∀ z : ℂ, z ^ 2 + p * z + q = 0 → z.re < 0) ↔ 0 < q := by
  constructor
  · intro h
    by_contra hq
    push Not at hq
    have hD : 0 ≤ p ^ 2 - 4 * q := by nlinarith [sq_nonneg p]
    have hs := Real.sq_sqrt hD
    have := h (((-p + √(p ^ 2 - 4 * q)) / 2 : ℝ) : ℂ) (by
      norm_cast
      nlinarith)
    rw [Complex.ofReal_re] at this
    have h2 : p ≤ √(p ^ 2 - 4 * q) := Real.le_sqrt_of_sq_le (by linarith)
    linarith
  · intro hq z hz
    have h1 := congrArg Complex.re hz
    have h2 := congrArg Complex.im hz
    simp [pow_two] at h1 h2
    have h3 : z.im * (2 * z.re + p) = 0 := by linarith
    rcases mul_eq_zero.1 h3 with h | h
    · rw [h] at h1
      by_contra hre
      push Not at hre
      nlinarith [mul_nonneg hp.le hre, mul_self_nonneg z.re]
    · linarith

/-- Entry 30, **SEIR threshold**: the disease-free equilibrium of the SEIR model with demography is
linearly stable, that is all complex eigenvalues of the Jacobian there (`hasFDerivAt_field`) have
negative real part, exactly when `R₀ < 1`, where `R₀` is the spectral radius of the next-generation
matrix. -/
theorem threshold (hμ : 0 < μ) (hβ : 0 < β) (hσ : 0 < σ) (hg : 0 < g) :
    (∀ z ∈ spectrum ℂ ((jacobian μ β σ g).map (algebraMap ℝ ℂ)), z.re < 0) ↔ R0 μ β σ g < 1 := by
  have hq : 0 < (σ + μ) * (g + μ) - β * σ ↔ R0 μ β σ g < 1 := by
    rw [R0_eq hμ hβ hσ hg, div_lt_one (by positivity), sub_pos]
  rw [← hq, ← quadratic_stable (show 0 < σ + g + 2 * μ by positivity)]
  have hmem : ∀ z : ℂ, z ∈ spectrum ℂ ((jacobian μ β σ g).map (algebraMap ℝ ℂ)) ↔
      (z + μ) ^ 2 * (z ^ 2 + (σ + g + 2 * μ) * z + ((σ + μ) * (g + μ) - β * σ)) = 0 := fun z => by
    rw [← aeval_charpoly, Matrix.mem_spectrum_iff_isRoot_charpoly, Polynomial.IsRoot,
      Matrix.charpoly_map, Polynomial.eval_map, ← Polynomial.aeval_def]
    rw [show (jacobianL μ β σ g : (Fin 4 → ℝ) →ₗ[ℝ] (Fin 4 → ℝ)).charpoly =
      (jacobian μ β σ g).charpoly by rw [← Matrix.charpoly_toLin']; rfl]
  constructor
  · intro h z hz
    refine h z ((hmem z).2 ?_)
    push_cast at hz
    rw [hz, mul_zero]
  · intro h z hz
    rcases mul_eq_zero.1 ((hmem z).1 hz) with h1 | h1
    · have := congrArg Complex.re (pow_eq_zero_iff two_ne_zero |>.1 h1)
      simp at this
      linarith
    · exact h z (by push_cast; exact h1)

/-- Solutions with `S ≥ 0` that start with `E, I > 0` keep `E, I > 0`. -/
theorem infected_pos (hβ : 0 < β) (hσ : 0 < σ) {γ : ℝ → Fin 4 → ℝ}
    (hγ : ∀ t, 0 ≤ t → HasDerivAt γ (field μ β σ g (γ t)) t) (hS : ∀ t, 0 ≤ t → 0 ≤ γ t 0)
    (e0 : 0 < γ 0 1) (i0 : 0 < γ 0 2) : ∀ t, 0 ≤ t → 0 < γ t 1 ∧ 0 < γ t 2 := by
  have dE : ∀ t, 0 ≤ t → HasDerivAt (fun t => γ t 1) (β * γ t 0 * γ t 2 - (σ + μ) * γ t 1) t :=
    fun t ht => hasDerivAt_pi.1 (hγ t ht) 1
  have dI : ∀ t, 0 ≤ t → HasDerivAt (fun t => γ t 2) (σ * γ t 1 - (g + μ) * γ t 2) t :=
    fun t ht => hasDerivAt_pi.1 (hγ t ht) 2
  have cE : ContinuousOn (fun t => γ t 1) (Ici 0) := fun t ht =>
    (dE t ht).continuousAt.continuousWithinAt
  have cI : ContinuousOn (fun t => γ t 2) (Ici 0) := fun t ht =>
    (dI t ht).continuousAt.continuousWithinAt
  intro t₁ ht₁
  by_contra hcon
  rw [← lt_min_iff, not_lt] at hcon
  -- the first time `T` at which one of them vanishes
  have cm : ContinuousOn (fun t => min (γ t 1) (γ t 2)) (Icc 0 t₁) :=
    (cE.inf cI).mono Icc_subset_Ici_self
  have hZ : IsCompact (Icc 0 t₁ ∩ (fun t => min (γ t 1) (γ t 2)) ⁻¹' Iic 0) :=
    isCompact_Icc.of_isClosed_subset (cm.preimage_isClosed_of_isClosed isClosed_Icc isClosed_Iic)
      inter_subset_left
  obtain ⟨T, ⟨hT, hT0⟩, hmin⟩ := hZ.exists_isLeast ⟨t₁, ⟨ht₁, le_rfl⟩, hcon⟩
  have hT0 : min (γ T 1) (γ T 2) ≤ 0 := hT0
  have hpos : ∀ t ∈ Ico 0 T, 0 < γ t 1 ∧ 0 < γ t 2 := fun t ht => by
    by_contra hj
    rw [← lt_min_iff, not_lt] at hj
    exact absurd (hmin ⟨⟨ht.1, ht.2.le.trans hT.2⟩, hj⟩) ht.2.not_ge
  -- up to `T`, both grow after removing the decay
  have grow : ∀ (u u' : ℝ → ℝ) (r : ℝ), (∀ t, 0 ≤ t → HasDerivAt u (u' t - r * u t) t) →
      (∀ t ∈ Ico 0 T, 0 ≤ u' t) → 0 < u 0 → 0 < u T := by
    intro u u' r hu hu' u0
    have hd : ∀ t, 0 ≤ t → HasDerivAt (fun t => u t * Real.exp (r * t)) (u' t * Real.exp (r * t)) t :=
      fun t ht => ((hu t ht).mul ((hasDerivAt_id t).const_mul r).exp).congr_deriv
        (by simp only [id]; ring)
    have mono : MonotoneOn (fun t => u t * Real.exp (r * t)) (Icc 0 T) := by
      refine monotoneOn_of_deriv_nonneg (convex_Icc _ _)
        (fun t ht => (hd t ht.1).continuousAt.continuousWithinAt)
        (fun t ht => (hd t (interior_subset ht).1).differentiableAt.differentiableWithinAt)
        (fun t ht => ?_)
      rw [interior_Icc] at ht
      rw [(hd t ht.1.le).deriv]
      exact mul_nonneg (hu' t (Ioo_subset_Ico_self ht)) (Real.exp_pos _).le
    have := mono ⟨le_rfl, hT.1⟩ ⟨hT.1, le_rfl⟩ hT.1
    simp only [mul_zero, Real.exp_zero, mul_one] at this
    exact pos_of_mul_pos_left (u0.trans_le this) (Real.exp_pos _).le
  have h1 := grow (fun t => γ t 1) (fun t => β * γ t 0 * γ t 2) (σ + μ) dE
    (fun t ht => mul_nonneg (mul_nonneg hβ.le (hS t ht.1)) (hpos t ht).2.le) e0
  have h2 := grow (fun t => γ t 2) (fun t => σ * γ t 1) (g + μ) dI
    (fun t ht => mul_nonneg hσ.le (hpos t ht).1.le) i0
  exact absurd hT0 (not_le.2 (lt_min h1 h2))

/-- Entry 30, **invasion above the threshold**: if `R₀ > 1`, there is an `ε > 0` such that no solution
with exposed and infectious individuals present at time `0` stays `ε`-close to the disease-free
equilibrium. -/
theorem invasion (hμ : 0 < μ) (hβ : 0 < β) (hσ : 0 < σ) (hg : 0 < g) (h : 1 < R0 μ β σ g) :
    ∃ ε > 0, ∀ x₀ : Fin 4 → ℝ, 0 < x₀ 1 → 0 < x₀ 2 → ∀ J γ, AMax (field μ β σ g) univ 0 x₀ J γ →
      ¬ (Ici 0 ⊆ J ∧ ∀ t, 0 ≤ t → ‖γ t - dfe‖ ≤ ε) := by
  have hq : (σ + μ) * (g + μ) < β * σ := by
    rwa [R0_eq hμ hβ hσ hg, one_lt_div (by positivity)] at h
  obtain ⟨κ, hκ, ε, hε, hε1, hκε⟩ : ∃ κ > 0, ∃ ε > 0, ε ≤ 1 ∧
      (σ + μ + κ) * (g + μ + κ) ≤ β * (1 - ε) * σ := by
    set d := β * σ - (σ + μ) * (g + μ) with hd
    have hd0 : 0 < d := by linarith
    have hw : 0 < σ + μ + (g + μ) + 1 := by positivity
    have hκ : 0 < min 1 (d / (2 * (σ + μ + (g + μ) + 1))) := by positivity
    have hε : 0 < min 1 (d / (2 * (β * σ))) := by positivity
    refine ⟨_, hκ, _, hε, min_le_left _ _, ?_⟩
    have a1 := min_le_left 1 (d / (2 * (σ + μ + (g + μ) + 1)))
    have a2 := min_le_right 1 (d / (2 * (σ + μ + (g + μ) + 1)))
    have a3 := min_le_right 1 (d / (2 * (β * σ)))
    generalize min 1 (d / (2 * (σ + μ + (g + μ) + 1))) = κ at *
    generalize min 1 (d / (2 * (β * σ))) = ε at *
    rw [le_div_iff₀ (by positivity)] at a2 a3
    nlinarith [mul_le_mul_of_nonneg_left a1 hκ.le]
  refine ⟨ε, hε, fun x₀ e0 i0 J γ hm ⟨hJ, hstay⟩ => ?_⟩
  have hγ : ∀ t, 0 ≤ t → HasDerivAt γ (field μ β σ g (γ t)) t := fun t ht => hm.1.deriv t (hJ ht)
  have hc : ∀ t, 0 ≤ t → ∀ i, |γ t i - dfe i| ≤ ε := fun t ht i =>
    (norm_le_pi_norm (γ t - dfe) i).trans (hstay t ht)
  have hS : ∀ t, 0 ≤ t → 1 - ε ≤ γ t 0 := fun t ht => by
    have := (abs_le.1 (hc t ht 0)).1
    simp only [dfe, Matrix.cons_val_zero] at this
    linarith
  have hE : ∀ t, 0 ≤ t → γ t 1 ≤ ε := fun t ht => by
    simpa [dfe] using (abs_le.1 (hc t ht 1)).2
  have hI : ∀ t, 0 ≤ t → γ t 2 ≤ ε := fun t ht => by
    simpa [dfe] using (abs_le.1 (hc t ht 2)).2
  have hp := infected_pos hβ hσ hγ (fun t ht => by linarith [hS t ht]) (by rwa [hm.1.init])
    (by rwa [hm.1.init])
  -- a weighted number of infected individuals grows exponentially
  have hV : ∀ t, 0 ≤ t → 0 < σ * γ t 1 + (σ + μ + κ) * γ t 2 := fun t ht => by
    obtain ⟨a, b⟩ := hp t ht; positivity
  have hlog : Tendsto (fun t => Real.log (σ * γ t 1 + (σ + μ + κ) * γ t 2)) atTop atTop := by
    refine Discipline.Flow.tendsto_atTop_of_deriv_ge (T := 0) hκ (fun t ht =>
      (((hasDerivAt_pi.1 (hγ t ht) 1).const_mul σ).add
        ((hasDerivAt_pi.1 (hγ t ht) 2).const_mul (σ + μ + κ))).log (hV t ht).ne') fun t ht => ?_
    change κ ≤ _ / (σ * γ t 1 + (σ + μ + κ) * γ t 2)
    rw [le_div_iff₀ (hV t ht)]
    obtain ⟨a, b⟩ := hp t ht
    have h1 := mul_le_mul_of_nonneg_right hκε b.le
    have h2 := mul_le_mul_of_nonneg_left (hS t ht) (mul_pos (mul_pos hβ hσ) b).le
    simp only [field, Matrix.cons_val_one, Matrix.cons_val_zero, Matrix.cons_val]
    nlinarith
  obtain ⟨t, ht, ht0⟩ := ((hlog.eventually_gt_atTop
    (Real.log (σ * ε + (σ + μ + κ) * ε))).and (eventually_ge_atTop 0)).exists
  have h1 := mul_le_mul_of_nonneg_left (hE t ht0) hσ.le
  have h2 := mul_le_mul_of_nonneg_left (hI t ht0) (show 0 ≤ σ + μ + κ by positivity)
  exact absurd (Real.log_le_log (hV t ht0) (add_le_add h1 h2)) (not_le.2 ht)

/-- Entry 30, the threshold for the nonlinear system: if `R₀ < 1` the disease-free equilibrium is
exponentially stable, and if `R₀ > 1` it is unstable, already with respect to perturbations within the
biologically meaningful states (nonnegative fractions that sum to `1`). -/
theorem nonlinear_threshold (hμ : 0 < μ) (hβ : 0 < β) (hσ : 0 < σ) (hg : 0 < g) :
    (R0 μ β σ g < 1 → ∃ δ > 0, ∃ C > 0, ∃ a > 0, ∀ t₀ x₀ J γ, ‖x₀ - dfe‖ < δ →
      AMax (field μ β σ g) univ t₀ x₀ J γ →
      Ici t₀ ⊆ J ∧ ∀ t, t₀ ≤ t → ‖γ t - dfe‖ ≤ C * Real.exp (-a * (t - t₀)) * ‖x₀ - dfe‖) ∧
    (1 < R0 μ β σ g → ∃ ε > 0, ∀ δ > 0, ∃ x₀ : Fin 4 → ℝ, (∀ i, 0 ≤ x₀ i) ∧ ∑ i, x₀ i = 1 ∧
      ‖x₀ - dfe‖ < δ ∧ ∃ J γ, AMax (field μ β σ g) univ 0 x₀ J γ ∧
        ¬ (Ici 0 ⊆ J ∧ ∀ t, 0 ≤ t → ‖γ t - dfe‖ ≤ ε)) := by
  have hc : ContDiff ℝ 1 (field μ β σ g) := by
    rw [contDiff_pi]
    intro i
    fin_cases i <;> simp [field] <;> fun_prop
  have hF : Field (fun _ => field μ β σ g) (univ ×ˢ univ) :=
    Field.of_contDiffOn isOpen_univ hc.contDiffOn
  constructor
  · intro h
    refine linearisation_stable hF isOpen_univ (mem_univ _) (field_dfe μ β σ g)
      (hasFDerivAt_field μ β σ g) fun z hz => ?_
    refine (threshold hμ hβ hσ hg).2 h z ?_
    rw [Matrix.mem_spectrum_iff_isRoot_charpoly, Polynomial.IsRoot, Matrix.charpoly_map,
      Polynomial.eval_map, ← Polynomial.aeval_def, ← hz,
      show (jacobianL μ β σ g : (Fin 4 → ℝ) →ₗ[ℝ] (Fin 4 → ℝ)).charpoly =
      (jacobian μ β σ g).charpoly by rw [← Matrix.charpoly_toLin']; rfl]
  · intro h
    obtain ⟨ε, hε, H⟩ := invasion hμ hβ hσ hg h
    refine ⟨ε, hε, fun δ hδ => ?_⟩
    obtain ⟨s, hs, hs1, hsδ⟩ : ∃ s > 0, 2 * s ≤ 1 ∧ 2 * s < δ :=
      ⟨min (1 / 2) (δ / 3), by positivity, by linarith [min_le_left (1 / 2) (δ / 3)],
        by linarith [min_le_right (1 / 2) (δ / 3)]⟩
    obtain ⟨J, γ, hm⟩ := exists_maximal (t₀ := 0) (x₀ := ![1 - 2 * s, s, s, 0]) hF (by simp)
    refine ⟨![1 - 2 * s, s, s, 0], ?_, ?_, ?_, J, γ, hm, H _ (by simpa) (by simpa) J γ hm⟩
    · intro i; fin_cases i <;> simp <;> linarith
    · simp [Fin.sum_univ_four]; ring
    · rw [pi_norm_lt_iff hδ]
      intro i
      fin_cases i <;> simp [dfe, abs_of_pos hs] <;> linarith

end Discipline.SEIR
