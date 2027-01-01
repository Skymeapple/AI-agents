import Mathlib

/-!
# Density of `𝓓(ℝᵈ)` in the usual function spaces (entry 112)

`𝓓` is dense in the space of `C^k` functions for uniform convergence on compact sets of all
derivatives up to order `k`, and in the space of continuous functions vanishing at infinity for the
uniform norm. For `L^p`, `p < ∞`, see `MeasureTheory.Lp.dense_hasCompactSupport_contDiff`.
The approximations are constructed by truncation and convolution with a mollifier.
-/

open MeasureTheory Filter Topology Set TopologicalSpace Metric
open scoped Distributions ContDiff Convolution ZeroAtInfty
open ContinuousLinearMap

namespace Undergrad.Density

-- `E` lives in `Type`, which contains all `EuclideanSpace ℝ (Fin d)`
variable {E : Type} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- Mollification approximates a compactly supported `C^k` function, with its derivative of order
`k`, uniformly on the whole space. -/
theorem mollify (k : ℕ) : ∀ {F : Type} [NormedAddCommGroup F] [NormedSpace ℝ F] [CompleteSpace F]
    {f : E → F}, ContDiff ℝ k f → HasCompactSupport f → ∀ ε > 0, ∀ᶠ δ : ℝ in 𝓝[>] 0,
      ∀ φ : ContDiffBump (0 : E), φ.rOut < δ → ∀ x,
        ‖iteratedFDeriv ℝ k ((φ.normed volume ⋆[lsmul ℝ ℝ, volume] f) - f) x‖ ≤ ε := by
  induction k with
  | zero =>
    intro F _ _ _ f hf hc ε hε
    obtain ⟨δ, hδ, h⟩ := Metric.uniformContinuous_iff.1
      (hc.uniformContinuous_of_continuous hf.continuous) ε hε
    filter_upwards [Ioo_mem_nhdsGT hδ] with δ' hδ' φ hφ x
    rw [norm_iteratedFDeriv_zero, Pi.sub_apply, ← dist_eq_norm]
    exact φ.dist_normed_convolution_le hf.continuous.aestronglyMeasurable fun y hy =>
      (h ((mem_ball.1 hy).trans (hφ.trans hδ'.2))).le
  | succ k ih =>
    intro F _ _ _ f hf hc ε hε
    have hf1 : ContDiff ℝ 1 f := hf.of_le (by exact_mod_cast Nat.le_add_left 1 k)
    have hf' : ContDiff ℝ k (fderiv ℝ f) := hf.fderiv_right (by norm_cast)
    filter_upwards [ih hf' (hc.fderiv ℝ) ε hε] with δ h φ hφ x
    rw [← norm_iteratedFDeriv_fderiv]
    have hL : (lsmul ℝ ℝ : ℝ →L[ℝ] F →L[ℝ] F).precompR E = lsmul ℝ ℝ := by
      ext c T v; rfl
    have hd : fderiv ℝ ((φ.normed volume ⋆[lsmul ℝ ℝ, volume] f) - f) =
        (φ.normed volume ⋆[lsmul ℝ ℝ, volume] fderiv ℝ f) - fderiv ℝ f := by
      funext y
      have h1 := hc.hasFDerivAt_convolution_right (μ := volume) (f := φ.normed volume) (lsmul ℝ ℝ)
        φ.continuous_normed.locallyIntegrable hf1 y
      rw [hL] at h1
      exact (h1.sub ((hf1.differentiable one_ne_zero) y).hasFDerivAt).fderiv
    rw [hd]
    exact h φ hφ x

/-- The mollification of a compactly supported continuous function, as an element of `𝓓(ℝᵈ)`. -/
noncomputable def mollified (φ : ContDiffBump (0 : E)) (g : E → ℝ) (hg : Continuous g)
    (hc : HasCompactSupport g) : 𝓓((⊤ : Opens E), ℝ) :=
  ⟨φ.normed volume ⋆[lsmul ℝ ℝ, volume] g,
    φ.hasCompactSupport_normed.contDiff_convolution_left (lsmul ℝ ℝ) φ.contDiff_normed
      hg.locallyIntegrable,
    φ.hasCompactSupport_normed.convolution (lsmul ℝ ℝ) hc, subset_univ _⟩

theorem exists_bump (R : ℝ) : ∃ χ : ContDiffBump (0 : E), R ≤ χ.rIn :=
  ⟨⟨max R 1, max R 1 + 1, by positivity, by linarith⟩, le_max_left _ _⟩

theorem exists_small (δ : ℝ) (hδ : 0 < δ) : ∃ φ : ContDiffBump (0 : E), φ.rOut < δ :=
  ⟨⟨δ / 4, δ / 2, by positivity, by linarith⟩, by change δ / 2 < δ; linarith⟩

/-- Entry 112, **`𝓓(ℝᵈ)` is dense in `C^k(ℝᵈ)`**, for the uniform convergence on compact sets of the
derivatives of order `≤ k`. Since `k` is arbitrary this also gives the density in `C^∞(ℝᵈ)`. -/
theorem dense_Ck {k : ℕ} {f : E → ℝ} (hf : ContDiff ℝ k f) {K : Set E} (hK : IsCompact K) {ε : ℝ}
    (hε : 0 < ε) : ∃ φ : 𝓓((⊤ : Opens E), ℝ), ∀ x ∈ K, ∀ m ≤ k,
      ‖iteratedFDeriv ℝ m φ x - iteratedFDeriv ℝ m f x‖ ≤ ε := by
  obtain ⟨R, hR⟩ := hK.isBounded.subset_ball (0 : E)
  obtain ⟨χ, hχ⟩ := exists_bump (E := E) R
  let g : E → ℝ := fun x => χ x * f x
  have hg : ContDiff ℝ k g := χ.contDiff.mul hf
  have hgc : HasCompactSupport g := χ.hasCompactSupport.mul_right
  have hev : ∀ᶠ δ : ℝ in 𝓝[>] 0, ∀ m ∈ Iic k, ∀ φ : ContDiffBump (0 : E), φ.rOut < δ → ∀ x,
      ‖iteratedFDeriv ℝ m ((φ.normed volume ⋆[lsmul ℝ ℝ, volume] g) - g) x‖ ≤ ε :=
    (eventually_all_finite (finite_Iic k)).2 fun m hm =>
      mollify m (hg.of_le (by exact_mod_cast hm)) hgc ε hε
  obtain ⟨δ, h, hδ⟩ := (hev.and self_mem_nhdsWithin).exists
  obtain ⟨φ, hφ⟩ := exists_small (E := E) δ hδ
  refine ⟨mollified φ g hg.continuous hgc, fun x hx m hm => ?_⟩
  have h1 := h m hm φ hφ x
  have hgf : g =ᶠ[𝓝 x] f := by
    filter_upwards [isOpen_ball.mem_nhds (hR hx)] with y hy
    change χ y * f y = f y
    rw [χ.one_of_mem_closedBall (ball_subset_closedBall (ball_subset_ball hχ hy)), one_mul]
  have hsm : ContDiff ℝ m (φ.normed volume ⋆[lsmul ℝ ℝ, volume] g) :=
    (mollified φ g hg.continuous hgc).contDiff.of_le (by exact_mod_cast le_top)
  rw [iteratedFDeriv_sub_apply hsm.contDiffAt (hg.of_le (by exact_mod_cast hm)).contDiffAt,
    (hgf.iteratedFDeriv ℝ m).eq_of_nhds] at h1
  exact h1

/-- Entry 112, **`𝓓(ℝᵈ)` is dense in `C₀(ℝᵈ)`**, the continuous functions that tend to `0` at infinity,
for the uniform norm. -/
theorem dense_C0 : Dense {f : C₀(E, ℝ) | ∃ φ : 𝓓((⊤ : Opens E), ℝ), ∀ x, f x = φ x} := by
  intro f
  refine Metric.mem_closure_iff.2 fun ε hε => ?_
  obtain ⟨R, hR⟩ : ∃ R : ℝ, ∀ x, R < ‖x‖ → |f x| ≤ ε / 4 := by
    have h1 := f.zero_at_infty'.eventually (ball_mem_nhds (0 : ℝ) (by positivity : 0 < ε / 4))
    obtain ⟨K, hK, h2⟩ := mem_cocompact.1 h1
    obtain ⟨R, hR⟩ := hK.isBounded.subset_closedBall (0 : E)
    refine ⟨R, fun x hx => ?_⟩
    have : x ∈ Kᶜ := fun hxK => by
      have := hR hxK
      rw [mem_closedBall_zero_iff] at this; linarith
    have h3 := h2 this
    simpa using (mem_ball_zero_iff.1 h3).le
  obtain ⟨χ, hχ⟩ := exists_bump (E := E) R
  let g : E → ℝ := fun x => χ x * f x
  have hg : Continuous g := χ.continuous.mul f.continuous
  have hgc : HasCompactSupport g := χ.hasCompactSupport.mul_right
  obtain ⟨δ, h, hδ⟩ := ((mollify 0 (contDiff_zero.2 hg) hgc (ε / 4) (by positivity)).and
    self_mem_nhdsWithin).exists
  obtain ⟨φ, hφ⟩ := exists_small (E := E) δ hδ
  let ψ := mollified φ g hg hgc
  let u : C₀(E, ℝ) := ⟨⟨ψ, ψ.contDiff.continuous⟩, ψ.hasCompactSupport.is_zero_at_infty⟩
  refine ⟨u, ⟨ψ, fun _ => rfl⟩, ?_⟩
  have h1 : ∀ x, dist (f x) (u x) ≤ ε / 2 := fun x => by
    have h2 := h φ hφ x
    rw [norm_iteratedFDeriv_zero, Pi.sub_apply, Real.norm_eq_abs] at h2
    have h3 : |f x - g x| ≤ ε / 4 := by
      by_cases hx : ‖x‖ ≤ R
      · have : g x = f x := by
          change χ x * f x = f x
          rw [χ.one_of_mem_closedBall (mem_closedBall_zero_iff.2 (hx.trans hχ)), one_mul]
        rw [this, sub_self, abs_zero]; positivity
      · have h4 := hR x (not_le.1 hx)
        have h5 : f x - g x = (1 - χ x) * f x := by change f x - χ x * f x = _; ring
        rw [h5, abs_mul, abs_of_nonneg (by linarith [χ.le_one (x := x)])]
        calc _ ≤ 1 * |f x| := by gcongr; linarith [χ.nonneg (x := x)]
          _ ≤ _ := by linarith
    rw [Real.dist_eq, abs_sub_comm]
    change |(φ.normed volume ⋆[lsmul ℝ ℝ, volume] g) x - f x| ≤ _
    calc _ = |((φ.normed volume ⋆[lsmul ℝ ℝ, volume] g) x - g x) - (f x - g x)| := by congr 1; ring
      _ ≤ _ := (abs_sub _ _).trans (by linarith)
  have h6 : dist f u ≤ ε / 2 := by
    rw [← ZeroAtInftyContinuousMap.dist_toBCF_eq_dist]
    exact (BoundedContinuousFunction.dist_le (by positivity)).2 h1
  linarith

end Undergrad.Density
