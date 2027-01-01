import Mathlib

/-! # The exponential of a matrix on generalized eigenspaces (82, 85) -/

namespace Undergrad.ODE

open Set Filter Topology NormedSpace

variable {W : Type*} [NormedAddCommGroup W] [NormedSpace ℂ W] [FiniteDimensional ℂ W]

theorem exp_apply_of_pow_eq_zero (N : W →L[ℂ] W) {v : W} {n : ℕ} (h : (N ^ n) v = 0) :
    exp N v = ∑ k ∈ Finset.range n, ((k.factorial : ℂ)⁻¹) • (N ^ k) v := by
  haveI : CompleteSpace W := FiniteDimensional.complete ℂ W
  have h1 := (ContinuousLinearMap.apply ℂ W v).hasSum (exp_series_hasSum_exp' (𝕂 := ℂ) N)
  refine h1.unique (hasSum_sum_of_ne_finset_zero fun k hk => ?_)
  rw [Finset.mem_range, not_lt] at hk
  obtain ⟨m, rfl⟩ := Nat.exists_eq_add_of_le hk
  have h2 : (N ^ (n + m)) v = 0 := by
    rw [add_comm, pow_add]
    change (N ^ m) ((N ^ n) v) = 0
    rw [h, map_zero]
  simp [h2]

/-- Entry 85, **explicit solutions for constant coefficients**. If `(B - μ)ⁿ v = 0`, the solution of
`x' = B x`, `x(0) = v` is `exp (t B) v = e^{μ t} ∑_{k < n} (tᵏ / k!) (B - μ)ᵏ v`. Over `ℂ` such vectors
span the space, so this describes all solutions. -/
theorem exp_smul_apply_of_genEigen (B : W →L[ℂ] W) {μ : ℂ} {v : W} {n : ℕ}
    (h : ((B - μ • 1) ^ n) v = 0) (t : ℂ) :
    exp (t • B) v =
      Complex.exp (t * μ) • ∑ k ∈ Finset.range n, (t ^ k / k.factorial) • ((B - μ • 1) ^ k) v := by
  haveI : CompleteSpace W := FiniteDimensional.complete ℂ W
  have h1 : t • B = (t * μ) • (1 : W →L[ℂ] W) + t • (B - μ • 1) := by
    rw [smul_sub, smul_smul]; abel
  have h2 : Commute ((t * μ) • (1 : W →L[ℂ] W)) (t • (B - μ • 1)) :=
    ((Commute.one_left _).smul_left _).smul_right _ |>.symm.symm
  have h3 : exp ((t * μ) • (1 : W →L[ℂ] W)) = Complex.exp (t * μ) • 1 := by
    rw [← Algebra.algebraMap_eq_smul_one, ← algebraMap_exp_comm, Algebra.algebraMap_eq_smul_one,
      Complex.exp_eq_exp_ℂ]
  have h4 : ((t • (B - μ • 1)) ^ n) v = 0 := by
    rw [smul_pow]; change t ^ n • ((B - μ • 1) ^ n) v = 0; rw [h, smul_zero]
  letI : NormedAlgebra ℚ (W →L[ℂ] W) := NormedAlgebra.restrictScalars ℚ ℂ _
  rw [h1, exp_add_of_commute h2, h3]
  change Complex.exp (t * μ) • exp (t • (B - μ • 1)) v = _
  rw [exp_apply_of_pow_eq_zero _ h4]
  congr 1
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [smul_pow]
  change _ • t ^ k • ((B - μ • 1) ^ k) v = _
  rw [smul_smul]; congr 1; ring

/-- On a generalized eigenspace for `μ`, `exp (t B)` grows at most like `e^{ρ t}` for any `ρ > Re μ`. -/
theorem exp_growth_genEigen (B : W →L[ℂ] W) {μ : ℂ} {v : W} {n : ℕ} {ρ : ℝ}
    (h : ((B - μ • 1) ^ n) v = 0) (hρ : μ.re < ρ) :
    ∃ C, ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • B) v‖ ≤ C * Real.exp (ρ * t) := by
  set δ := ρ - μ.re with hδ
  have hδ0 : 0 < δ := sub_pos.2 hρ
  refine ⟨∑ k ∈ Finset.range n, (δ ^ k)⁻¹ * ‖((B - μ • 1) ^ k) v‖, fun t ht => ?_⟩
  rw [exp_smul_apply_of_genEigen B h, norm_smul, Complex.norm_exp]
  have h1 : ((t : ℂ) * μ).re = t * μ.re := by simp
  have h2 : ∀ k : ℕ, t ^ k / k.factorial ≤ (δ ^ k)⁻¹ * Real.exp (δ * t) := fun k => by
    have := Real.pow_div_factorial_le_exp (δ * t) (by positivity) k
    calc t ^ k / k.factorial = (δ ^ k)⁻¹ * ((δ * t) ^ k / k.factorial) := by
          rw [mul_pow]; field_simp
      _ ≤ _ := by gcongr
  have h3 : ‖∑ k ∈ Finset.range n, ((t : ℂ) ^ k / k.factorial) • ((B - μ • 1) ^ k) v‖ ≤
      (∑ k ∈ Finset.range n, (δ ^ k)⁻¹ * ‖((B - μ • 1) ^ k) v‖) * Real.exp (δ * t) := by
    rw [Finset.sum_mul]
    refine norm_sum_le_of_le _ fun k _ => ?_
    rw [norm_smul, norm_div, norm_pow, Complex.norm_real, Real.norm_of_nonneg ht,
      Complex.norm_natCast]
    calc _ ≤ ((δ ^ k)⁻¹ * Real.exp (δ * t)) * ‖((B - μ • 1) ^ k) v‖ := by gcongr; exact h2 k
      _ = _ := by ring
  rw [h1]
  calc _ ≤ Real.exp (t * μ.re) * ((∑ k ∈ Finset.range n, (δ ^ k)⁻¹ * ‖((B - μ • 1) ^ k) v‖) *
        Real.exp (δ * t)) := by gcongr
    _ = (∑ k ∈ Finset.range n, (δ ^ k)⁻¹ * ‖((B - μ • 1) ^ k) v‖) *
        (Real.exp (t * μ.re) * Real.exp (δ * t)) := by ring
    _ = _ := by rw [← Real.exp_add]; congr 2; rw [hδ]; ring

/-- Uniform version: if every vector in the range of `P` has growth at most `e^{ρ t}`, then so does
`exp (t B) P` in operator norm. -/
theorem exp_growth_uniform (B P : W →L[ℂ] W) {ρ : ℝ}
    (h : ∀ v, ∃ C, ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • B) (P v)‖ ≤ C * Real.exp (ρ * t)) :
    ∃ C, 0 < C ∧ ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • B) * P‖ ≤ C * Real.exp (ρ * t) := by
  haveI : CompleteSpace W := FiniteDimensional.complete ℂ W
  have h1 := banach_steinhaus (g := fun t : Ici (0 : ℝ) =>
    ((Real.exp (-(ρ * t)) : ℝ) : ℂ) • (exp (((t : ℝ) : ℂ) • B) * P)) fun v => by
      obtain ⟨C, hC⟩ := h v
      refine ⟨C, fun t => ?_⟩
      change ‖((Real.exp (-(ρ * t)) : ℝ) : ℂ) • exp (((t : ℝ) : ℂ) • B) (P v)‖ ≤ C
      rw [norm_smul, Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_neg,
        inv_mul_le_iff₀ (Real.exp_pos _), mul_comm]
      exact hC t t.2
  obtain ⟨C, hC⟩ := h1
  refine ⟨max C 1, by positivity, fun t ht => ?_⟩
  have h2 := hC ⟨t, ht⟩
  rw [norm_smul, Complex.norm_real, Real.norm_of_nonneg (Real.exp_pos _).le, Real.exp_neg,
    inv_mul_le_iff₀ (Real.exp_pos _), mul_comm] at h2
  exact h2.trans (by gcongr; exact le_max_left _ _)

/-- Vectors with growth at most `e^{ρ t}` form a subspace. -/
def growthSpace (B : W →L[ℂ] W) (ρ : ℝ) : Submodule ℂ W where
  carrier := {v | ∃ C, ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • B) v‖ ≤ C * Real.exp (ρ * t)}
  add_mem' := by
    rintro v w ⟨C, hC⟩ ⟨D, hD⟩
    refine ⟨C + D, fun t ht => ?_⟩
    rw [map_add, add_mul]
    exact (norm_add_le _ _).trans (add_le_add (hC t ht) (hD t ht))
  zero_mem' := ⟨0, fun t _ => by simp⟩
  smul_mem' := by
    rintro c v ⟨C, hC⟩
    refine ⟨‖c‖ * C, fun t ht => ?_⟩
    rw [map_smul, norm_smul, mul_assoc]
    exact mul_le_mul_of_nonneg_left (hC t ht) (norm_nonneg _)

theorem maxGen_pow (B : W →L[ℂ] W) {μ : ℂ} {v : W}
    (hv : v ∈ Module.End.maxGenEigenspace (B : W →ₗ[ℂ] W) μ) :
    ∃ n : ℕ, ((B - μ • 1) ^ n) v = 0 := by
  obtain ⟨n, hn⟩ := (Module.End.mem_maxGenEigenspace _ _ _).1 hv
  refine ⟨n, ?_⟩
  rw [← hn]
  have : ∀ (n : ℕ) (w : W), ((B - μ • 1) ^ n) w =
      (((B : W →ₗ[ℂ] W) - μ • (1 : Module.End ℂ W)) ^ n) w := fun n => by
    induction n with
    | zero => intro w; rfl
    | succ n ih => intro w; rw [pow_succ, pow_succ]; exact ih _
  exact this n v

theorem eigenvalue_of_pow (B : W →L[ℂ] W) {μ : ℂ} {v : W} {n : ℕ} (hv0 : v ≠ 0)
    (hn : ((B - μ • 1) ^ n) v = 0) : Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ := by
  by_contra hμ
  -- without an eigenvector, `B - μ` is injective and so are its powers
  have hinj : ∀ w, (B - μ • 1) w = 0 → w = 0 := fun w hw => by
    by_contra hw0
    refine hμ (Module.End.hasEigenvalue_of_hasEigenvector (x := w)
      ⟨Module.End.mem_eigenspace_iff.2 ?_, hw0⟩)
    exact sub_eq_zero.1 hw
  have : ∀ (n : ℕ) (w : W), ((B - μ • 1) ^ n) w = 0 → w = 0 := fun n => by
    induction n with
    | zero => exact fun w hw => hw
    | succ n ih => intro w hw; rw [pow_succ] at hw; exact hinj w (ih _ hw)
  exact hv0 (this n v hn)

/-- If all eigenvalues satisfy `Re μ < ρ`, then `‖exp (t B)‖ ≤ C e^{ρ t}` for `t ≥ 0`. -/
theorem exp_growth (B : W →L[ℂ] W) {ρ : ℝ}
    (h : ∀ μ, Module.End.HasEigenvalue (B : W →ₗ[ℂ] W) μ → μ.re < ρ) :
    ∃ C, 0 < C ∧ ∀ t : ℝ, 0 ≤ t → ‖exp ((t : ℂ) • B)‖ ≤ C * Real.exp (ρ * t) := by
  have htop : growthSpace B ρ = ⊤ := by
    rw [eq_top_iff, ← Module.End.iSup_maxGenEigenspace_eq_top (B : W →ₗ[ℂ] W)]
    refine iSup_le fun μ v hv => ?_
    by_cases hv0 : v = 0
    · rw [hv0]; exact zero_mem _
    obtain ⟨n, hn⟩ := maxGen_pow B hv
    exact exp_growth_genEigen B hn (h μ (eigenvalue_of_pow B hv0 hn))
  obtain ⟨C, hC, h1⟩ := exp_growth_uniform B 1 (ρ := ρ) fun v => by
    have : v ∈ growthSpace B ρ := htop ▸ Submodule.mem_top
    exact this
  exact ⟨C, hC, by simpa using h1⟩

end Undergrad.ODE
