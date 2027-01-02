import Undergrad.AnalysisOrthogonalPolynomials

/-! # The quantum harmonic oscillator and the Hermite functions -/

namespace Discipline.QuantumOscillator

open MeasureTheory Polynomial ProbabilityTheory Undergrad.OrthogonalPolynomials Filter
open scoped Nat Real ENNReal InnerProductSpace ComplexConjugate

/-- The Hermite function with scale `s`:
`x ↦ √(s / (√(2π) n!)) He_n(s x) exp (-(s x)² / 4)`, where `He_n` is the probabilists' Hermite polynomial.
For `s = √2` this is the usual `(2ⁿ n! √π)^(-1/2) H_n(x) exp (-x² / 2)`, because
`H_n(x) = 2^(n/2) He_n(√2 x)`. -/
noncomputable def hermiteFun (s : ℝ) (n : ℕ) (x : ℝ) : ℝ :=
  √(s / (√(2 * π) * n !)) * ((hermiteReal n).eval (s * x) * Real.exp (-(s * x) ^ 2 / 4))

theorem hermiteReal_succ (n : ℕ) :
    hermiteReal (n + 1) = X * hermiteReal n - derivative (hermiteReal n) := by
  simp [hermiteReal, hermite_succ, derivative_map]

theorem derivative_hermiteReal_succ (n : ℕ) :
    derivative (hermiteReal (n + 1)) = (n + 1 : ℝ[X]) * hermiteReal n := by
  induction n with
  | zero => simp [hermiteReal]
  | succ n ih =>
    rw [hermiteReal_succ (n + 1), derivative_sub, derivative_mul, ih]
    have : derivative ((n + 1 : ℝ[X]) * hermiteReal n) = (n + 1 : ℝ[X]) * derivative (hermiteReal n) := by
      rw [derivative_mul]; simp
    rw [this, derivative_X, hermiteReal_succ n]; push_cast; ring

/-- Hermite's differential equation `He_n'' - x He_n' + n He_n = 0`. -/
theorem hermite_ode (n : ℕ) : derivative (derivative (hermiteReal n)) =
    X * derivative (hermiteReal n) - (n : ℝ[X]) * hermiteReal n := by
  have h := derivative_hermiteReal_succ n
  rw [hermiteReal_succ, derivative_sub, derivative_mul, derivative_X] at h
  linear_combination -h

/-- Entry 11, **energies of the quantum harmonic oscillator**: for a particle of mass `m` in the potential
`½ m ω² x²`, the Hermite function `φ_n` with scale `s = √(2 m ω / ħ)` satisfies the stationary Schrödinger
equation `-(ħ² / 2m) φ_n'' + ½ m ω² x² φ_n = ħ ω (n + ½) φ_n`. -/
theorem schrodinger {ħ m ω : ℝ} (hħ : 0 < ħ) (hm : 0 < m) (hω : 0 < ω) (n : ℕ) (x : ℝ) :
    -(ħ ^ 2 / (2 * m)) * deriv (deriv (hermiteFun √(2 * m * ω / ħ) n)) x +
        1 / 2 * m * ω ^ 2 * x ^ 2 * hermiteFun √(2 * m * ω / ħ) n x =
      ħ * ω * (n + 1 / 2) * hermiteFun √(2 * m * ω / ħ) n x := by
  set s := √(2 * m * ω / ħ) with hs
  have hs2 : s ^ 2 = 2 * m * ω / ħ := Real.sq_sqrt (by positivity)
  set C := √(s / (√(2 * π) * n !))
  have hlin : ∀ y, HasDerivAt (fun y => s * y) s y := fun y => by
    simpa using (hasDerivAt_id y).const_mul s
  have hP : ∀ (P : ℝ[X]) y, HasDerivAt (fun y => P.eval (s * y)) (s * (derivative P).eval (s * y)) y :=
    fun P y => ((P.hasDerivAt (s * y)).comp y (hlin y)).congr_deriv (mul_comm _ _)
  have hE : ∀ y, HasDerivAt (fun y => Real.exp (-(s * y) ^ 2 / 4))
      (-(s ^ 2 * y / 2) * Real.exp (-(s * y) ^ 2 / 4)) y := fun y => by
    have h1 := ((((hlin y).fun_pow 2).fun_neg).div_const 4).exp
    exact h1.congr_deriv (by push_cast; ring)
  have h1 : ∀ y, HasDerivAt (hermiteFun s n) (C * ((s * (derivative (hermiteReal n)).eval (s * y) -
      s ^ 2 * y / 2 * (hermiteReal n).eval (s * y)) * Real.exp (-(s * y) ^ 2 / 4))) y := fun y =>
    (((hP _ y).fun_mul (hE y)).const_mul C).congr_deriv (by ring)
  have h2 : HasDerivAt (deriv (hermiteFun s n)) (C * ((s ^ 2 * (derivative (derivative
      (hermiteReal n))).eval (s * x) - s ^ 2 / 2 * (hermiteReal n).eval (s * x) -
      s ^ 3 * x * (derivative (hermiteReal n)).eval (s * x) +
      s ^ 4 * x ^ 2 / 4 * (hermiteReal n).eval (s * x)) * Real.exp (-(s * x) ^ 2 / 4))) x := by
    rw [show deriv (hermiteFun s n) = _ from funext fun y => (h1 y).deriv]
    have hq : HasDerivAt (fun y => s ^ 2 * y / 2) (s ^ 2 / 2) x := by
      simpa using ((hasDerivAt_id x).const_mul (s ^ 2)).div_const 2
    exact (((((hP _ x).const_mul s).fun_sub (hq.fun_mul (hP _ x))).fun_mul (hE x)).const_mul
      C).congr_deriv (by ring)
  have hval : hermiteFun s n x = C * ((hermiteReal n).eval (s * x) * Real.exp (-(s * x) ^ 2 / 4)) := rfl
  rw [h2.deriv, hval, hermite_ode]
  simp only [eval_sub, eval_mul, eval_X, eval_natCast]
  have e4 : s ^ 4 = (2 * m * ω / ħ) ^ 2 := by rw [← hs2]; ring
  rw [e4, hs2, show s ^ 3 = (2 * m * ω / ħ) * s by rw [← hs2]; ring]
  field_simp
  ring

/-- Entry 11 in the units `ħ = m = ω = 1`: `-½ ψ_n'' + ½ x² ψ_n = (n + ½) ψ_n`. -/
theorem schrodinger_units (n : ℕ) (x : ℝ) :
    -(1 / 2) * deriv (deriv (hermiteFun √2 n)) x + 1 / 2 * x ^ 2 * hermiteFun √2 n x =
      (n + 1 / 2) * hermiteFun √2 n x := by
  have := schrodinger one_pos one_pos one_pos n x
  norm_num at this ⊢
  exact this

theorem gaussianPDF_eq (y : ℝ) : gaussianPDFReal 0 1 y = (√(2 * π))⁻¹ * Real.exp (-y ^ 2 / 2) := by
  simp [gaussianPDFReal_def]

theorem hermiteFun_mul {s : ℝ} (hs : 0 < s) (m n : ℕ) (x : ℝ) :
    hermiteFun s m x * hermiteFun s n x = s / (√(m !) * √(n !)) *
      (gaussianPDFReal 0 1 (s * x) * (hermiteReal m * hermiteReal n).eval (s * x)) := by
  have hexp : Real.exp (-(s * x) ^ 2 / 2) = Real.exp (-(s * x) ^ 2 / 4) * Real.exp (-(s * x) ^ 2 / 4) := by
    rw [← Real.exp_add]; congr 1; ring
  have hc : √(s / (√(2 * π) * m !)) * √(s / (√(2 * π) * n !)) =
      s / (√(m !) * √(n !)) * (√(2 * π))⁻¹ := by
    have h1 : 0 < √(2 * π) := by positivity
    have h2 : √(√(2 * π)) * √(√(2 * π)) = √(2 * π) := Real.mul_self_sqrt h1.le
    have h3 : √s * √s = s := Real.mul_self_sqrt hs.le
    rw [Real.sqrt_div hs.le, Real.sqrt_div hs.le, Real.sqrt_mul h1.le, Real.sqrt_mul h1.le,
      div_mul_div_comm, h3, mul_mul_mul_comm, h2]
    have : √(m ! : ℝ) ≠ 0 := by positivity
    have : √(n ! : ℝ) ≠ 0 := by positivity
    field_simp
  rw [gaussianPDF_eq, hexp, eval_mul, hermiteFun, hermiteFun]
  linear_combination (eval (s * x) (hermiteReal m) * eval (s * x) (hermiteReal n) *
    Real.exp (-(s * x) ^ 2 / 4) * Real.exp (-(s * x) ^ 2 / 4)) * hc

theorem continuous_hermiteFun (s : ℝ) (n : ℕ) : Continuous (hermiteFun s n) := by
  unfold hermiteFun; fun_prop

theorem memLp_hermiteFun {s : ℝ} (hs : 0 < s) (n : ℕ) : MemLp (hermiteFun s n) 2 := by
  rw [memLp_two_iff_integrable_sq (continuous_hermiteFun s n).aestronglyMeasurable]
  simp only [pow_two, hermiteFun_mul hs]
  exact ((integrable_gaussianPDFReal_mul (hermiteReal n * hermiteReal n)).comp_mul_left' hs.ne').const_mul _

/-- Orthonormality of the Hermite functions in `L²(ℝ)`. -/
theorem integral_hermiteFun_mul {s : ℝ} (hs : 0 < s) (m n : ℕ) :
    ∫ x, hermiteFun s m x * hermiteFun s n x = if m = n then 1 else 0 := by
  have key : ∫ x, hermiteFun s m x * hermiteFun s n x = 1 / (√(m !) * √(n !)) *
      ∫ y, (hermiteReal m).eval y * (hermiteReal n).eval y ∂gaussianReal 0 1 := by
    rw [integral_gaussianReal_eq_integral_smul one_ne_zero]
    simp only [hermiteFun_mul hs, integral_const_mul, smul_eq_mul, ← eval_mul]
    rw [Measure.integral_comp_mul_left (fun y => gaussianPDFReal 0 1 y *
      eval y (hermiteReal m * hermiteReal n)) s, abs_of_pos (inv_pos.2 hs), smul_eq_mul]
    field_simp
  have horth : ∀ m n, m < n →
      ∫ x, (hermiteReal m).eval x * (hermiteReal n).eval x ∂gaussianReal 0 1 = 0 := fun m n hmn => by
    simp only [mul_comm ((hermiteReal m).eval _)]
    rw [integral_hermite_mul, iterate_derivative_eq_zero (by rwa [natDegree_hermiteReal])]
    simp
  rw [key]
  split_ifs with h
  · subst h
    simp only [← pow_two, integral_hermite_sq]
    rw [Real.sq_sqrt (by positivity)]
    field_simp
  · rcases lt_or_gt_of_ne h with h | h
    · rw [horth m n h, mul_zero]
    · simp only [mul_comm ((hermiteReal m).eval _)]
      rw [horth n m h, mul_zero]

/-- A function in `L²(γ)` orthogonal to all Hermite polynomials is zero. -/
theorem ae_zero_of_gaussian {G : ℝ → ℝ} (hGL : MemLp G 2 (gaussianReal 0 1))
    (hzero : ∀ n, ∫ y, G y * (hermiteReal n).eval y ∂gaussianReal 0 1 = 0) : G =ᵐ[volume] 0 := by
  obtain ⟨b, hb⟩ := hermite_hilbertBasis
  have hG0 : hGL.toLp G = 0 := by
    have hrep : b.repr (hGL.toLp G) = 0 := by
      ext n
      rw [b.repr_apply_apply, L2.inner_def]
      have h1 : ∫ y, G y * (hermiteReal n).eval y * (√(n !))⁻¹ ∂gaussianReal 0 1 = 0 := by
        rw [integral_mul_const, hzero, zero_mul]
      refine (integral_congr_ae ?_).trans h1
      filter_upwards [hb n, hGL.coeFn_toLp] with y h2 h3
      rw [h2, h3]; simp; ring
    simpa using hrep
  exact (gaussianReal_absolutelyContinuous' 0 one_ne_zero).ae_eq
      (hGL.coeFn_toLp.symm.trans (by rw [hG0]; exact Lp.coeFn_zero ℝ 2 _))

theorem memLp_gaussian {s : ℝ} (hs : 0 < s) {g : ℝ → ℝ} (hg : MemLp g 2)
    (hGm : AEStronglyMeasurable (fun y => g (s⁻¹ * y) * Real.exp (y ^ 2 / 4)) (gaussianReal 0 1)) :
    MemLp (fun y => g (s⁻¹ * y) * Real.exp (y ^ 2 / 4)) 2 (gaussianReal 0 1) := by
  rw [memLp_two_iff_integrable_sq hGm, gaussianReal_of_var_ne_zero _ one_ne_zero,
    integrable_withDensity_iff_integrable_smul' (measurable_gaussianPDF _ _)
    (.of_forall fun x => gaussianPDF_lt_top)]
  have h1 := ((hg.integrable_sq).comp_mul_left' (inv_ne_zero hs.ne')).const_mul (√(2 * π))⁻¹
  refine h1.congr (.of_forall fun y => ?_)
  simp only [toReal_gaussianPDF, smul_eq_mul, gaussianPDF_eq, mul_pow]
  have : Real.exp (-y ^ 2 / 2) * Real.exp (y ^ 2 / 4) ^ 2 = 1 := by
    rw [← Real.exp_nat_mul, ← Real.exp_add]; simp; ring
  linear_combination (-((√(2 * π))⁻¹ * g (s⁻¹ * y) ^ 2)) * this

/-- The change of variables `y = s x` between the gaussian and the Lebesgue measure. -/
theorem integral_transfer {s : ℝ} (hs : 0 < s) (g : ℝ → ℝ) (n : ℕ) :
    ∫ y, g (s⁻¹ * y) * Real.exp (y ^ 2 / 4) * (hermiteReal n).eval y ∂gaussianReal 0 1 =
      (√(2 * π))⁻¹ * (√(s / (√(2 * π) * n !)))⁻¹ * |s| * ∫ x, hermiteFun s n x * g x := by
  rw [integral_gaussianReal_eq_integral_smul one_ne_zero]
  have hc0 : √(s / (√(2 * π) * n !)) ≠ 0 := by positivity
  have h1 : ∀ y, gaussianPDFReal 0 1 y • (g (s⁻¹ * y) * Real.exp (y ^ 2 / 4) * (hermiteReal n).eval y) =
      ((√(2 * π))⁻¹ * (√(s / (√(2 * π) * n !)))⁻¹) * (hermiteFun s n (s⁻¹ * y) * g (s⁻¹ * y)) :=
    fun y => by
      have h2 : s * (s⁻¹ * y) = y := by field_simp
      have h3 : Real.exp (-y ^ 2 / 2) * Real.exp (y ^ 2 / 4) = Real.exp (-y ^ 2 / 4) := by
        rw [← Real.exp_add]; congr 1; ring
      rw [hermiteFun, h2, smul_eq_mul, gaussianPDF_eq, ← h3]
      generalize √(s / (√(2 * π) * n !)) = c at hc0 ⊢
      field_simp
  simp only [h1, integral_const_mul]
  rw [Measure.integral_comp_mul_left (fun x => hermiteFun s n x * g x) s⁻¹, inv_inv, smul_eq_mul,
    mul_assoc _ |s|]

/-- Completeness, real form: a square integrable function orthogonal to all Hermite functions is zero. -/
theorem ae_zero_of_orthogonal {s : ℝ} (hs : 0 < s) {g : ℝ → ℝ} (hg : MemLp g 2)
    (h : ∀ n, ∫ x, hermiteFun s n x * g x = 0) : g =ᵐ[volume] 0 := by
  have hs' : s⁻¹ ≠ 0 := inv_ne_zero hs.ne'
  -- transfer to the gaussian measure
  obtain ⟨G, hG⟩ : ∃ G : ℝ → ℝ, G = fun y => g (s⁻¹ * y) * Real.exp (y ^ 2 / 4) := ⟨_, rfl⟩
  have hqmp : ∀ {c : ℝ}, c ≠ 0 → QuasiMeasurePreserving (fun y : ℝ => c * y) volume volume :=
    fun {c} hc => ⟨(measurable_const_mul c).aemeasurable, by
      rw [Real.map_volume_mul_left hc]; exact Measure.smul_absolutelyContinuous⟩
  have hGm : AEStronglyMeasurable G (gaussianReal 0 1) := by
    rw [hG]
    exact ((hg.aestronglyMeasurable.comp_quasiMeasurePreserving (hqmp hs')).mul
      (by fun_prop : Continuous fun y : ℝ => Real.exp (y ^ 2 / 4)).aestronglyMeasurable).mono_ac
      (gaussianReal_absolutelyContinuous 0 one_ne_zero)
  have hGL : MemLp G 2 (gaussianReal 0 1) := by
    rw [hG] at hGm ⊢; exact memLp_gaussian hs hg hGm
  have hzero : ∀ n, ∫ y, G y * (hermiteReal n).eval y ∂gaussianReal 0 1 = 0 := fun n => by
    simp only [hG, integral_transfer hs g n, h n, mul_zero]
  have h1 : ∀ᵐ x ∂(volume : Measure ℝ), G x = 0 := ae_zero_of_gaussian hGL hzero
  have h2 : ∀ᵐ x ∂(volume : Measure ℝ), G (s * x) = 0 :=
    (hqmp hs.ne').ae (p := fun y => G y = 0) h1
  filter_upwards [h2] with x hx
  have h3 : s⁻¹ * (s * x) = x := by field_simp
  simpa [hG, h3] using hx

/-- Entry 11, **the Hermite functions form a Hilbert basis of `L²(ℝ)`** (complex valued functions, Lebesgue
measure), for each scale `s > 0`. With `s = √(2 m ω / ħ)` these are the eigenfunctions of `schrodinger`, so
that the energies `ħ ω (n + ½)` belong to a complete orthonormal system of stationary states. -/
theorem hermiteFun_hilbertBasis {s : ℝ} (hs : 0 < s) : ∃ b : HilbertBasis ℕ ℂ (Lp ℂ 2 (volume : Measure ℝ)),
    ∀ n, b n =ᵐ[volume] fun x => (hermiteFun s n x : ℂ) := by
  have hm : ∀ n, MemLp (fun x => (hermiteFun s n x : ℂ)) 2 (volume : Measure ℝ) := fun n =>
    (memLp_hermiteFun hs n).ofReal
  have hin : ∀ (f : Lp ℂ 2 (volume : Measure ℝ)) n,
      ⟪(hm n).toLp _, f⟫_ℂ = ∫ x, (hermiteFun s n x : ℂ) * f x := fun f n => by
    rw [L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [(hm n).coeFn_toLp] with x hx
    rw [hx, RCLike.inner_apply]
    simp [mul_comm]
  have hon : Orthonormal ℂ fun n => (hm n).toLp _ := by
    rw [orthonormal_iff_ite]
    intro m n
    rw [hin]
    have h1 : ∫ x, (hermiteFun s m x : ℂ) * ((hm n).toLp _ : ℝ → ℂ) x =
        ∫ x, ((hermiteFun s m x * hermiteFun s n x : ℝ) : ℂ) := by
      refine integral_congr_ae ?_
      filter_upwards [(hm n).coeFn_toLp] with x hx
      rw [hx]; push_cast; rfl
    rw [h1, integral_complex_ofReal, integral_hermiteFun_mul hs]
    split_ifs <;> simp
  have hbot : (Submodule.span ℂ (Set.range fun n => (hm n).toLp _))ᗮ = ⊥ := by
    refine (Submodule.eq_bot_iff _).2 fun f hf => ?_
    have hfm : MemLp f 2 (volume : Measure ℝ) := Lp.memLp f
    have hf0 : ∀ n, ∫ x, (hermiteFun s n x : ℂ) * f x = 0 := fun n => by
      rw [← hin]; exact (Submodule.mem_orthogonal _ _).1 hf _ (Submodule.subset_span ⟨n, rfl⟩)
    have hint : ∀ n, Integrable fun x => (hermiteFun s n x : ℂ) * f x := fun n =>
      (hm n).integrable_mul hfm
    have hre := ae_zero_of_orthogonal hs (g := fun x => (f x).re) hfm.re fun n => by
      have h1 := integral_re (hint n)
      rw [hf0 n] at h1
      simpa using h1
    have him := ae_zero_of_orthogonal hs (g := fun x => (f x).im) hfm.im fun n => by
      have h1 := integral_im (hint n)
      rw [hf0 n] at h1
      simpa using h1
    refine Lp.ext (EventuallyEq.trans ?_ (Lp.coeFn_zero ℂ 2 volume).symm)
    filter_upwards [hre, him] with x h1 h2
    exact Complex.ext h1 h2
  refine ⟨HilbertBasis.mkOfOrthogonalEqBot hon hbot, fun n => ?_⟩
  rw [HilbertBasis.coe_mkOfOrthogonalEqBot]
  exact (hm n).coeFn_toLp

end Discipline.QuantumOscillator
