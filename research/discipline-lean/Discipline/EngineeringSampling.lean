import Mathlib

/-! # The sampling theorem (53) -/

namespace Discipline.Sampling

open MeasureTheory Complex Set FourierTransform ComplexConjugate AddCircle

/-- `f` is band-limited to `[-W, W]`: it is a superposition `∫ F(ξ) e^{2πixξ} dξ` of frequencies `|ξ| ≤ W`
with a square integrable spectrum `F`. -/
def BandLimited (W : ℝ) (f : ℝ → ℂ) : Prop :=
  ∃ F : ℝ → ℂ, MemLp F 2 (volume.restrict (Icc (-W) W)) ∧
    ∀ x : ℝ, f x = ∫ ξ in (-W)..W, F ξ * exp (2 * Real.pi * I * x * ξ)

/-- A continuous integrable function whose Fourier transform vanishes outside `[-W, W]` is band-limited
in this sense. -/
theorem bandLimited_of_fourier {W : ℝ} (hW : 0 < W) {f : ℝ → ℂ} (hc : Continuous f)
    (hi : Integrable f) (h : ∀ ξ, ξ ∉ Icc (-W) W → 𝓕 f ξ = 0) : BandLimited W f := by
  have hFc : Continuous (𝓕 f) := VectorFourier.fourierIntegral_continuous Real.continuous_fourierChar
    (by exact continuous_inner) hi
  have hsupp : Function.support (𝓕 f) ⊆ Icc (-W) W := fun ξ hξ => by
    by_contra hn; exact hξ (h ξ hn)
  have hcs : HasCompactSupport (𝓕 f) := HasCompactSupport.of_support_subset_isCompact isCompact_Icc hsupp
  refine ⟨𝓕 f, (hFc.memLp_of_hasCompactSupport hcs).restrict _, fun x => ?_⟩
  have h1 := congrFun (hc.fourierInv_fourier_eq hi (hFc.integrable_of_hasCompactSupport hcs)) x
  rw [← h1, Real.fourierInv_eq', intervalIntegral.integral_of_le (by linarith),
    ← integral_Icc_eq_integral_Ioc, ← setIntegral_eq_integral_of_forall_compl_eq_zero (s := Icc (-W) W)]
  · refine integral_congr_ae (.of_forall fun ξ => ?_)
    simp only [smul_eq_mul]
    rw [mul_comm]
    congr 2
    simp; ring
  · intro ξ hξ; rw [h ξ hξ, smul_zero]

section Parseval

variable {T : ℝ} [hT : Fact (0 < T)]

/-- The element of `L²` of the circle of length `T` that is given by `g` on `(a, a + T]`. -/
noncomputable def toCirc (a : ℝ) (g : ℝ → ℂ) (hg : MemLp g 2 (volume.restrict (Ioc a (a + T)))) :
    Lp ℂ 2 (@AddCircle.haarAddCircle T hT) :=
  (memLp_haarAddCircle_iff.2 hg.memLp_liftIoc).toLp

theorem inner_toCirc (a : ℝ) {g h : ℝ → ℂ} (hg : MemLp g 2 (volume.restrict (Ioc a (a + T))))
    (hh : MemLp h 2 (volume.restrict (Ioc a (a + T)))) :
    inner ℂ (toCirc a g hg) (toCirc a h hh) = (T : ℂ)⁻¹ * ∫ ξ in a..a + T, conj (g ξ) * h ξ := by
  have h1 : inner ℂ (toCirc a g hg) (toCirc a h hh) = ∫ x : AddCircle T,
      AddCircle.liftIoc T a (fun ξ => conj (g ξ) * h ξ) x ∂AddCircle.haarAddCircle := by
    rw [L2.inner_def]
    refine integral_congr_ae ?_
    filter_upwards [MemLp.coeFn_toLp (memLp_haarAddCircle_iff.2 hg.memLp_liftIoc),
      MemLp.coeFn_toLp (memLp_haarAddCircle_iff.2 hh.memLp_liftIoc)] with x hx hy
    simp only [toCirc]
    rw [hx, hy, RCLike.inner_apply, mul_comm]
    rfl
  rw [h1, AddCircle.integral_haarAddCircle, AddCircle.integral_liftIoc_eq_intervalIntegral, real_smul]
  push_cast; rfl

theorem exp_memLp (a c : ℝ) :
    MemLp (fun ξ : ℝ => exp (2 * Real.pi * I * c * ξ)) 2 (volume.restrict (Ioc a (a + T))) := by
  have hc : Continuous fun ξ : ℝ => exp (2 * Real.pi * I * c * ξ) := by fun_prop
  refine MemLp.of_bound hc.aestronglyMeasurable 1 (.of_forall fun ξ => ?_)
  have : 2 * Real.pi * I * c * ξ = ((2 * Real.pi * c * ξ : ℝ) : ℂ) * I := by push_cast; ring
  rw [this, norm_exp_ofReal_mul_I]

theorem basis_eq (a : ℝ) (n : ℤ) :
    (@AddCircle.fourierBasis T hT) n = toCirc a (fun ξ : ℝ => exp (2 * Real.pi * I * (n / T : ℝ) * ξ))
      (exp_memLp a (n / T)) := by
  refine (congrFun AddCircle.coe_fourierBasis n).trans (Lp.ext ?_)
  filter_upwards [AddCircle.coeFn_fourierLp (T := T) 2 n,
    MemLp.coeFn_toLp (memLp_haarAddCircle_iff.2
      (exp_memLp (T := T) a (n / T)).memLp_liftIoc)] with x h1 h2
  rw [h1]
  refine Eq.trans ?_ h2.symm
  obtain ⟨ξ, hξ, rfl⟩ : ∃ ξ ∈ Ioc a (a + T), (ξ : AddCircle T) = x := by
    have := AddCircle.coe_image_Ioc_eq T a
    have hx : x ∈ ((↑) : ℝ → AddCircle T) '' Ioc a (a + T) := this ▸ mem_univ x
    exact hx
  rw [AddCircle.liftIoc_coe_apply hξ, AddCircle.fourier_coe_apply]
  congr 1
  push_cast; ring

end Parseval

/-- The integral of a pure frequency over the band. -/
theorem integral_freq {W : ℝ} (c : ℝ) :
    ∫ ξ in (-W)..W, exp (2 * Real.pi * I * c * ξ) = 2 * W * Real.sinc (2 * Real.pi * c * W) := by
  rcases eq_or_ne c 0 with rfl | hc
  · simp; ring
  · have h1 := integral_exp_mul_I_eq_sinc (2 * Real.pi * c * W)
    have hk : 2 * Real.pi * c ≠ 0 := by positivity
    have h2 := intervalIntegral.integral_comp_mul_left (a := -W) (b := W)
      (fun t : ℝ => exp (t * I)) hk
    rw [show 2 * Real.pi * c * -W = -(2 * Real.pi * c * W) by ring, h1] at h2
    calc _ = ∫ ξ in (-W)..W, exp ((2 * Real.pi * c * ξ : ℝ) * I) := by
          refine intervalIntegral.integral_congr fun ξ _ => ?_
          congr 1; push_cast; ring
      _ = _ := by
          rw [h2, real_smul]
          have : ((2 * Real.pi * c : ℝ) : ℂ) ≠ 0 := by exact_mod_cast hk
          push_cast at this ⊢
          field_simp

/-- Entry 53, **sampling theorem** (Whittaker, Kotelnikov, Shannon): a function band-limited to
`[-W, W]` is reconstructed from its samples at the rate `2W` by the cardinal series
`f(x) = ∑ₙ f(n / 2W) sinc(π (2W x - n))`, where `sinc t = sin t / t`. The series converges
(unconditionally) for every `x`. -/
theorem sampling {W : ℝ} (hW : 0 < W) {f : ℝ → ℂ} (hf : BandLimited W f) (x : ℝ) :
    HasSum (fun n : ℤ => f (n / (2 * W)) * Real.sinc (Real.pi * (2 * W * x - n))) (f x) := by
  obtain ⟨F, hF, hf⟩ := hf
  haveI hT : Fact (0 < 2 * W) := ⟨by linarith⟩
  have hend : -W + 2 * W = W := by ring
  have hF' : MemLp F 2 (volume.restrict (Ioc (-W) (-W + 2 * W))) := by
    rw [hend, Measure.restrict_congr_set Ioc_ae_eq_Icc]; exact hF
  have hW0 : (W : ℂ) ≠ 0 := by exact_mod_cast hW.ne'
  have hconj : ∀ c ξ : ℝ, conj (exp (2 * Real.pi * I * c * ξ)) = exp (2 * Real.pi * I * (-c : ℝ) * ξ) :=
    fun c ξ => by
      rw [← exp_conj]; congr 1
      simp only [map_mul, conj_ofReal, conj_I, Complex.conj_ofNat]; push_cast; ring
  have hinner : ∀ c : ℝ, inner ℂ (toCirc (-W) _ (exp_memLp (T := 2 * W) (-W) c)) (toCirc (-W) F hF') =
      (2 * W : ℂ)⁻¹ * f (-c) := fun c => by
    rw [inner_toCirc, hend, hf]
    push_cast
    congr 1
    refine intervalIntegral.integral_congr fun ξ _ => ?_
    change conj (exp (2 * Real.pi * I * c * ξ)) * F ξ = _
    rw [hconj, mul_comm]; push_cast; rfl
  have h1 := (@AddCircle.fourierBasis (2 * W) hT).hasSum_inner_mul_inner
    (toCirc (-W) _ (exp_memLp (T := 2 * W) (-W) (-x))) (toCirc (-W) F hF')
  rw [hinner, neg_neg] at h1
  have h2 := (h1.mul_left (2 * W : ℂ))
  rw [mul_inv_cancel_left₀ (by simpa using hW0)] at h2
  rw [← (Equiv.neg ℤ).hasSum_iff] at h2
  refine (congrArg (fun g : ℤ → ℂ => HasSum g (f x)) (funext fun n => ?_)).mpr h2
  have h3 : inner ℂ (toCirc (-W) _ (exp_memLp (T := 2 * W) (-W) (-x)))
      (toCirc (-W) _ (exp_memLp (T := 2 * W) (-W) ((-n : ℤ) / (2 * W)))) =
      ((Real.sinc (Real.pi * (2 * W * x - n)) : ℝ) : ℂ) := by
    rw [inner_toCirc, hend]
    have h4 : ∀ ξ : ℝ, conj (exp (2 * Real.pi * I * (-x : ℝ) * ξ)) *
        exp (2 * Real.pi * I * ((-n : ℤ) / (2 * W) : ℝ) * ξ) =
        exp (2 * Real.pi * I * (x - n / (2 * W) : ℝ) * ξ) := fun ξ => by
      rw [hconj, ← exp_add]; congr 1; push_cast; ring
    simp_rw [h4]
    rw [integral_freq]
    have h5 : 2 * Real.pi * (x - n / (2 * W)) * W = Real.pi * (2 * W * x - n) := by field_simp
    rw [h5]; push_cast; field_simp
  have h6 := hinner ((-n : ℤ) / (2 * W))
  have h7 : -(((-n : ℤ) : ℝ) / (2 * W)) = n / (2 * W) := by push_cast; ring
  rw [h7] at h6
  change _ = 2 * (W : ℂ) * (inner ℂ _ ((@AddCircle.fourierBasis (2 * W) hT) (-n)) *
    inner ℂ ((@AddCircle.fourierBasis (2 * W) hT) (-n)) _)
  rw [basis_eq (-W) (-n), h3, h6]
  push_cast
  field_simp

/-- Entry 53, a band-limited function is determined by its samples at the rate `2W`. -/
theorem determined {W : ℝ} (hW : 0 < W) {f g : ℝ → ℂ} (hf : BandLimited W f) (hg : BandLimited W g)
    (h : ∀ n : ℤ, f (n / (2 * W)) = g (n / (2 * W))) : f = g := by
  funext x
  have h1 := sampling hW hf x
  simp_rw [h] at h1
  exact h1.unique (sampling hW hg x)

end Discipline.Sampling
