import Undergrad.ODEAutonomous
import Undergrad.ODELinear
import Undergrad.ODEExp

/-! # Stability of equilibria: the linearisation theorem (82) -/

namespace Undergrad.ODE

open Set Filter Topology Metric NormedSpace

/-! ## Complexification of a real endomorphism -/

section Complexify

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- Coordinates, seen in `ℂⁿ`. -/
noncomputable def toC (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E]
    [FiniteDimensional ℝ E] : E →ₗ[ℝ] (Fin (Module.finrank ℝ E) → ℂ) where
  toFun x i := ((Module.finBasis ℝ E).repr x i : ℂ)
  map_add' x y := by funext i; simp
  map_smul' c x := by funext i; simp

/-- The matrix of a real endomorphism, acting on `ℂⁿ`. -/
noncomputable def cplx (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E]
    [FiniteDimensional ℝ E] : (E →L[ℝ] E) →ₐ[ℝ]
      ((Fin (Module.finrank ℝ E) → ℂ) →L[ℂ] (Fin (Module.finrank ℝ E) → ℂ)) :=
  ((((Module.End.toContinuousLinearMap (Fin (Module.finrank ℝ E) → ℂ)).toAlgHom.comp
    (Matrix.toLinAlgEquiv' (R := ℂ)).toAlgHom).restrictScalars ℝ).comp
    (Complex.ofRealAm.mapMatrix (m := Fin (Module.finrank ℝ E)))).comp
    ((LinearMap.toMatrixAlgEquiv (Module.finBasis ℝ E)).toAlgHom.comp
      (Module.End.toContinuousLinearMap E).symm.toAlgHom)

theorem cplx_apply (A : E →L[ℝ] E) (w : Fin (Module.finrank ℝ E) → ℂ) :
    cplx E A w = ((LinearMap.toMatrix (Module.finBasis ℝ E) (Module.finBasis ℝ E)
      (A : E →ₗ[ℝ] E)).map (algebraMap ℝ ℂ)).mulVec w := rfl

theorem cplx_toC (A : E →L[ℝ] E) (x : E) : cplx E A (toC E x) = toC E (A x) := by
  rw [cplx_apply]
  funext i
  have h := congrFun (LinearMap.toMatrix_mulVec_repr (Module.finBasis ℝ E) (Module.finBasis ℝ E)
    (A : E →ₗ[ℝ] E) x) i
  change _ = (((Module.finBasis ℝ E).repr (A x) i : ℝ) : ℂ)
  rw [← ContinuousLinearMap.coe_coe A, ← h]
  simp [Matrix.mulVec, dotProduct, toC]

theorem toC_injective : Function.Injective (toC E) := fun x y h =>
  (Module.finBasis ℝ E).repr.injective (Finsupp.ext fun i => by
    have := congrFun h i
    exact Complex.ofReal_injective this)

theorem cplx_exp (A : E →L[ℝ] E) (t : ℝ) : cplx E (exp (t • A)) = exp ((t : ℂ) • cplx E A) := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  letI : NormedAlgebra ℚ (E →L[ℝ] E) := NormedAlgebra.restrictScalars ℚ ℝ _
  have hc : Continuous (cplx E) := (cplx E).toLinearMap.continuous_of_finiteDimensional
  rw [map_exp (cplx E) hc, map_smul]
  rfl

/-- The eigenvalues of the complexification are the complex roots of the characteristic polynomial. -/
theorem cplx_eigenvalue (A : E →L[ℝ] E) {μ : ℂ} :
    Module.End.HasEigenvalue (cplx E A).toLinearMap μ ↔
      Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0 := by
  have h2 : (cplx E A).toLinearMap = Matrix.toLin'
      ((LinearMap.toMatrix (Module.finBasis ℝ E) (Module.finBasis ℝ E)
        (A : E →ₗ[ℝ] E)).map (algebraMap ℝ ℂ)) := rfl
  rw [Module.End.hasEigenvalue_iff_isRoot_charpoly, h2,
    ← LinearMap.charpoly_toMatrix _ (Pi.basisFun ℂ _), LinearMap.toMatrix_eq_toMatrix',
    LinearMap.toMatrix'_toLin', Matrix.charpoly_map, LinearMap.charpoly_toMatrix,
    Polynomial.IsRoot, Polynomial.eval_map_algebraMap]

/-- If all complex roots of the characteristic polynomial of `A` have negative real part, then
`‖exp (t A)‖ ≤ C e^{-a t}` for `t ≥ 0`, for some `a > 0`. -/
theorem exp_decay (A : E →L[ℝ] E)
    (h : ∀ μ : ℂ, Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0 → μ.re < 0) :
    ∃ C a : ℝ, 0 < C ∧ 0 < a ∧ ∀ t : ℝ, 0 ≤ t → ‖exp (t • A)‖ ≤ C * Real.exp (-a * t) := by
  obtain ⟨a, ha, haμ⟩ : ∃ a > 0, ∀ μ : ℂ, Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0 →
      μ.re < -a := by
    have hfin : {μ : ℂ | Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0}.Finite := by
      refine ((A : E →ₗ[ℝ] E).charpoly.rootSet_finite ℂ).subset fun μ hμ => ?_
      rw [Polynomial.mem_rootSet]
      exact ⟨(LinearMap.charpoly_monic _).ne_zero, hμ⟩
    have h1 : ∀ᶠ a : ℝ in 𝓝[>] 0, ∀ μ ∈ {μ : ℂ | Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0},
        μ.re < -a := by
      rw [eventually_all_finite hfin]
      intro μ hμ
      have : ∀ᶠ a : ℝ in 𝓝 0, a < -μ.re := gt_mem_nhds (by linarith [h μ hμ])
      filter_upwards [nhdsWithin_le_nhds this] with a ha
      linarith
    obtain ⟨a, h2, h3⟩ := (h1.and self_mem_nhdsWithin).exists
    exact ⟨a, h3, h2⟩
  obtain ⟨C, hC, h1⟩ := exp_growth (cplx E A) fun μ hμ => haμ μ ((cplx_eigenvalue A).1 hμ)
  have hinj : Function.Injective (cplx E).toLinearMap := fun S T hST => by
    ext x
    have : cplx E S (toC E x) = cplx E T (toC E x) := by
      rw [show cplx E S = cplx E T from hST]
    rw [cplx_toC, cplx_toC] at this
    exact toC_injective this
  obtain ⟨K, hK, hK'⟩ := (cplx E).toLinearMap.exists_antilipschitzWith (LinearMap.ker_eq_bot.2 hinj)
  refine ⟨K * C, a, by positivity, ha, fun t ht => ?_⟩
  have h2 := hK'.le_mul_dist (exp (t • A)) 0
  rw [dist_zero_right, map_zero, dist_zero_right] at h2
  refine h2.trans ?_
  rw [mul_assoc]
  refine mul_le_mul_of_nonneg_left ?_ K.2
  change ‖cplx E (exp (t • A))‖ ≤ _
  rw [cplx_exp]
  exact h1 t ht

end Complexify

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- Gronwall's lemma in integral form, with the constant used below. -/
theorem integral_gronwall {φ : ℝ → ℝ} {J : Set ℝ} (hJ : IsOpen J) (hφ : ContinuousOn φ J)
    {t₀ T K c : ℝ} (hT : t₀ ≤ T) (hsub : Icc t₀ T ⊆ J) (hK : 0 ≤ K) (h0 : ∀ t ∈ Icc t₀ T, 0 ≤ φ t)
    (hc : 0 ≤ c) (h : ∀ t ∈ Icc t₀ T, φ t ≤ c + K * ∫ s in t₀..t, φ s) :
    φ T ≤ c * Real.exp (K * (T - t₀)) := by
  have hint : ∀ t ∈ Icc t₀ T, 0 ≤ ∫ s in t₀..t, φ s := fun t ht =>
    intervalIntegral.integral_nonneg ht.1 fun s hs => h0 s ⟨hs.1, hs.2.trans ht.2⟩
  have hd : ∀ t ∈ Icc t₀ T, HasDerivAt (fun t => c + K * ∫ s in t₀..t, φ s) (K * φ t) t :=
    fun t ht => ((intervalIntegral.integral_hasDerivAt_right
      ((hφ.mono (by rw [uIcc_of_le ht.1]; exact (Icc_subset_Icc_right ht.2).trans hsub)
        ).intervalIntegrable)
      (hφ.stronglyMeasurableAtFilter hJ t (hsub ht))
      (hφ.continuousAt (hJ.mem_nhds (hsub ht)))).const_mul K).const_add c
  have h1 := norm_le_gronwallBound_of_norm_deriv_right_le (E := ℝ)
    (f := fun t => c + K * ∫ s in t₀..t, φ s) (f' := fun t => K * φ t) (δ := c) (K := K) (ε := 0)
    (a := t₀) (b := T) (fun t ht => (hd t ht).continuousAt.continuousWithinAt)
    (fun t ht => (hd t (Ico_subset_Icc_self ht)).hasDerivWithinAt)
    (by simp [abs_of_nonneg hc])
    (fun t ht => by
      have ht' := Ico_subset_Icc_self ht
      have h2 := h0 t ht'
      have h3 := hint t ht'
      rw [Real.norm_of_nonneg (by positivity), Real.norm_of_nonneg (by positivity), add_zero]
      exact mul_le_mul_of_nonneg_left (h t ht') hK) T (right_mem_Icc.2 hT)
  rw [gronwallBound_ε0] at h1
  exact (h T (right_mem_Icc.2 hT)).trans ((le_abs_self _).trans h1)

/-- Entry 82, **the linearisation theorem for stability**. Let `p ∈ Ω` be an equilibrium of `x' = f x`
at which `f` is differentiable with derivative `A`, and suppose that all complex eigenvalues of `A`
(roots of its characteristic polynomial) have negative real part. Then `p` is exponentially stable:
maximal solutions starting close to `p` exist for all future times and satisfy
`‖γ t - p‖ ≤ C e^{-a (t - t₀)} ‖x₀ - p‖`. -/
theorem linearisation_stable {f : E → E} {Ω : Set E} (hf : Field (fun _ => f) (univ ×ˢ Ω))
    (hΩ : IsOpen Ω) {p : E} (hp : p ∈ Ω) (hfp : f p = 0) {A : E →L[ℝ] E} (hA : HasFDerivAt f A p)
    (hspec : ∀ μ : ℂ, Polynomial.aeval μ (A : E →ₗ[ℝ] E).charpoly = 0 → μ.re < 0) :
    ∃ δ > 0, ∃ C > 0, ∃ a > 0, ∀ t₀ x₀ J γ, ‖x₀ - p‖ < δ → AMax f Ω t₀ x₀ J γ →
      Ici t₀ ⊆ J ∧ ∀ t, t₀ ≤ t → ‖γ t - p‖ ≤ C * Real.exp (-a * (t - t₀)) * ‖x₀ - p‖ := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  obtain ⟨C₀, a, hC₀, ha, hexp₀⟩ := exp_decay A hspec
  set C := max C₀ 1 with hCdef
  have hC1 : 1 ≤ C := le_max_right _ _
  have hC : 0 < C := by linarith
  have hexp : ∀ t : ℝ, 0 ≤ t → ‖exp (t • A)‖ ≤ C * Real.exp (-a * t) := fun t ht =>
    (hexp₀ t ht).trans (by gcongr; exact le_max_left _ _)
  set η := a / (2 * C) with hη
  have hη0 : 0 < η := by positivity
  have hCη : C * η = a / 2 := by rw [hη]; field_simp
  -- a ball in which the remainder is at most `η ‖y‖`
  obtain ⟨r₁, hr₁, hrem⟩ : ∃ r > 0, ∀ x ∈ ball p r, ‖f x - A (x - p)‖ ≤ η * ‖x - p‖ := by
    have h1 := (hasFDerivAt_iff_isLittleO.1 hA).def hη0
    obtain ⟨r, hr, h2⟩ := Metric.eventually_nhds_iff_ball.1 h1
    exact ⟨r, hr, fun x hx => by simpa [hfp] using h2 x hx⟩
  obtain ⟨r₂, hr₂, hball⟩ := Metric.isOpen_iff.1 hΩ p hp
  set r := min r₁ r₂ / 2 with hr
  have hr0 : 0 < r := by positivity
  have hrr₁ : r < r₁ := by have := min_le_left r₁ r₂; linarith
  have hrr₂ : r < r₂ := by have := min_le_right r₁ r₂; linarith
  refine ⟨r / C, by positivity, C, hC, a / 2, by positivity, fun t₀ x₀ J γ hx₀ h => ?_⟩
  have hx₀' : C * ‖x₀ - p‖ < r := by rw [lt_div_iff₀ hC] at hx₀; linarith
  have hγc : ContinuousOn γ J := fun t ht => (h.1.continuousAt ht).continuousWithinAt
  have hfc : ContinuousOn f Ω := by
    have := hf.cont.comp (f := fun x : E => ((0 : ℝ), x)) (s := Ω) (by fun_prop)
      fun x hx => ⟨mem_univ _, hx⟩
    exact this
  have hgc : ContinuousOn (fun t => f (γ t) - A (γ t - p)) J :=
    (hfc.comp hγc fun t ht => (h.1.graph t ht).2).sub
      (A.continuous.comp_continuousOn (hγc.sub continuousOn_const))
  -- Duhamel's formula for `y = γ - p`
  have hduh := (constant_coeff A h.1.isOpen h.1.conn hgc h.1.mem (x₀ - p) (fun t => γ t - p)).1
    ⟨by rw [h.1.init], fun t ht => by
      have := (h.1.deriv t ht).sub_const p
      refine this.congr_deriv ?_
      abel⟩
  -- the estimate, as long as the solution stays in the ball of radius `r`
  have hest : ∀ T ∈ J, t₀ ≤ T → (∀ t ∈ Icc t₀ T, ‖γ t - p‖ ≤ r) →
      ‖γ T - p‖ ≤ C * Real.exp (-(a / 2) * (T - t₀)) * ‖x₀ - p‖ := by
    intro T hT hT0 hstay
    have hsub : Icc t₀ T ⊆ J := h.1.conn.out h.1.mem hT
    have hφc : ContinuousOn (fun t => Real.exp (a * (t - t₀)) * ‖γ t - p‖) J :=
      (by fun_prop : Continuous fun t : ℝ => Real.exp (a * (t - t₀))).continuousOn.mul
        (hγc.sub continuousOn_const).norm
    have hg := integral_gronwall h.1.isOpen hφc hT0 hsub (K := a / 2) (c := C * ‖x₀ - p‖)
      (by positivity) (fun t _ => by positivity) (by positivity) fun t ht => by
        have htJ := hsub ht
        have hI : uIcc t₀ t ⊆ J := by
          rw [uIcc_of_le ht.1]; exact (Icc_subset_Icc_right ht.2).trans hsub
        have h1 : ‖∫ s in t₀..t, exp ((t - s) • A) (f (γ s) - A (γ s - p))‖ ≤
            ∫ s in t₀..t, (a / 2) * Real.exp (-a * (t - t₀)) *
              (Real.exp (a * (s - t₀)) * ‖γ s - p‖) := by
          refine intervalIntegral.norm_integral_le_of_norm_le ht.1 ?_
            (((hφc.mono hI).const_smul ((a / 2) * Real.exp (-a * (t - t₀)))).intervalIntegrable)
          refine Filter.Eventually.of_forall fun s hs => ?_
          have hs' : s ∈ Icc t₀ T := ⟨hs.1.le, hs.2.trans ht.2⟩
          have h2 := hrem (γ s) (by
            rw [mem_ball, dist_eq_norm]; exact (hstay s hs').trans_lt hrr₁)
          calc _ ≤ ‖exp ((t - s) • A)‖ * ‖f (γ s) - A (γ s - p)‖ :=
                ContinuousLinearMap.le_opNorm _ _
            _ ≤ (C * Real.exp (-a * (t - s))) * (η * ‖γ s - p‖) := by
                gcongr
                exact hexp _ (by linarith [hs.2])
            _ = (C * η) * (Real.exp (-a * (t - t₀)) * Real.exp (a * (s - t₀))) * ‖γ s - p‖ := by
                rw [← Real.exp_add, show -a * (t - t₀) + a * (s - t₀) = -a * (t - s) by ring]
                ring
            _ = _ := by rw [hCη]; ring
        rw [intervalIntegral.integral_const_mul] at h1
        have h3 : ‖γ t - p‖ ≤ C * Real.exp (-a * (t - t₀)) * ‖x₀ - p‖ +
            (a / 2) * Real.exp (-a * (t - t₀)) *
              ∫ s in t₀..t, Real.exp (a * (s - t₀)) * ‖γ s - p‖ := by
          rw [show γ t - p = _ from hduh t htJ]
          refine (norm_add_le _ _).trans (add_le_add ?_ h1)
          exact ContinuousLinearMap.le_of_opNorm_le _ (hexp _ (by linarith [ht.1])) _
        have h4 : Real.exp (a * (t - t₀)) * Real.exp (-a * (t - t₀)) = 1 := by
          rw [← Real.exp_add, show a * (t - t₀) + -a * (t - t₀) = 0 by ring, Real.exp_zero]
        calc _ ≤ Real.exp (a * (t - t₀)) * (C * Real.exp (-a * (t - t₀)) * ‖x₀ - p‖ +
              (a / 2) * Real.exp (-a * (t - t₀)) *
                ∫ s in t₀..t, Real.exp (a * (s - t₀)) * ‖γ s - p‖) := by gcongr
          _ = (Real.exp (a * (t - t₀)) * Real.exp (-a * (t - t₀))) * (C * ‖x₀ - p‖ +
              (a / 2) * ∫ s in t₀..t, Real.exp (a * (s - t₀)) * ‖γ s - p‖) := by ring
          _ = _ := by rw [h4, one_mul]
    have h5 : Real.exp (-a * (T - t₀)) * Real.exp (a * (T - t₀)) = 1 := by
      rw [← Real.exp_add, show -a * (T - t₀) + a * (T - t₀) = 0 by ring, Real.exp_zero]
    calc ‖γ T - p‖ = Real.exp (-a * (T - t₀)) * (Real.exp (a * (T - t₀)) * ‖γ T - p‖) := by
          rw [← mul_assoc, h5, one_mul]
      _ ≤ Real.exp (-a * (T - t₀)) * (C * ‖x₀ - p‖ * Real.exp (a / 2 * (T - t₀))) := by gcongr
      _ = C * (Real.exp (-a * (T - t₀)) * Real.exp (a / 2 * (T - t₀))) * ‖x₀ - p‖ := by ring
      _ = _ := by rw [← Real.exp_add]; congr 3; ring
  -- the solution never reaches the sphere of radius `r`
  have hlt : ∀ T ∈ J, t₀ ≤ T → ‖γ T - p‖ < r := by
    intro T hT hT0
    by_contra hcon
    push Not at hcon
    have hsub : Icc t₀ T ⊆ J := h.1.conn.out h.1.mem hT
    have hn : ContinuousOn (fun t => ‖γ t - p‖) (Icc t₀ T) :=
      ((hγc.mono hsub).sub continuousOn_const).norm
    have hstart : ‖γ t₀ - p‖ < r := by
      rw [h.1.init]; nlinarith [norm_nonneg (x₀ - p)]
    set S := {t | t ∈ Icc t₀ T ∧ ‖γ t - p‖ = r}
    have hSc : IsCompact S := by
      have := hn.preimage_isClosed_of_isClosed isClosed_Icc (isClosed_singleton (x := r))
      exact isCompact_Icc.of_isClosed_subset this fun t ht => ht.1
    have hSne : S.Nonempty := by
      obtain ⟨s, hs, hsr⟩ := intermediate_value_Icc hT0 hn ⟨hstart.le, hcon⟩
      exact ⟨s, hs, hsr⟩
    obtain ⟨s, ⟨hs, hsr⟩, hmin⟩ := hSc.exists_isLeast hSne
    have hbefore : ∀ t ∈ Icc t₀ s, ‖γ t - p‖ ≤ r := by
      intro t ht
      by_contra hgt
      push Not at hgt
      obtain ⟨u, hu, hur⟩ := intermediate_value_Icc ht.1
        (hn.mono (Icc_subset_Icc_right (ht.2.trans hs.2))) ⟨hstart.le, hgt.le⟩
      have h1 : s ≤ u := hmin ⟨⟨hu.1, hu.2.trans (ht.2.trans hs.2)⟩, hur⟩
      have h2 : t = s := le_antisymm ht.2 (h1.trans hu.2)
      rw [h2, hsr] at hgt
      exact lt_irrefl _ hgt
    have h3 := hest s (hsub hs) hs.1 hbefore
    rw [hsr] at h3
    have h4 : Real.exp (-(a / 2) * (s - t₀)) ≤ 1 := by
      rw [Real.exp_le_one_iff]; nlinarith [hs.1]
    have h5 : C * Real.exp (-(a / 2) * (s - t₀)) * ‖x₀ - p‖ ≤ C * 1 * ‖x₀ - p‖ := by gcongr
    linarith
  have hglob := global_of_compact hf h (isCompact_closedBall p r)
    ((closedBall_subset_ball hrr₂).trans hball) fun t ht ht0 => by
      rw [mem_closedBall, dist_eq_norm]; exact (hlt t ht ht0).le
  exact ⟨hglob, fun t ht => hest t (hglob ht) ht fun s hs => (hlt s (hglob hs.1) hs.1).le⟩

end Undergrad.ODE
