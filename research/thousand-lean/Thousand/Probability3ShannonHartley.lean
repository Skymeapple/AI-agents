import Mathlib.InformationTheory.KullbackLeibler.ChainRule
import Mathlib.InformationTheory.KullbackLeibler.DataProcessing
import Mathlib.Probability.Distributions.Gaussian.Real
import Mathlib.Probability.Kernel.Disintegration.StandardBorel
import Mathlib.Probability.Independence.Integration
import Mathlib.Analysis.SpecialFunctions.Log.Base
import Mathlib.Tactic

/-!
# The Shannon-Hartley theorem

A channel of bandwidth `W` with Gaussian noise is used `2W` times per second; each use turns the input `X` into `X + Z`, where `Z` is an
independent Gaussian variable of variance `N`, and the input is subject to the power constraint `E[X²] ≤ S`. The capacity, the largest
mutual information between input and output, is `(1/2) log₂ (1 + S/N)` bits for each use.

Write `π` for the law of the output and `q` for the normal law of variance `S + N`. By the chain rule for the Kullback-Leibler divergence,
the mutual information is at most the divergence of the joint law from `P_X ⊗ q`, which is computed explicitly.
-/

set_option autoImplicit false

open MeasureTheory ProbabilityTheory InformationTheory Set Filter Topology
open scoped ENNReal NNReal Real

namespace Thousand.ShannonHartley

variable {Ω α β : Type*} [MeasurableSpace Ω] [MeasurableSpace α] [MeasurableSpace β]

/-- The mutual information of two random variables, in nats: the Kullback-Leibler divergence of the joint law from the product of the
marginal laws. -/
noncomputable def mutualInfo (P : Measure Ω) (X : Ω → α) (Y : Ω → β) : ℝ≥0∞ :=
  klDiv (P.map fun ω => (X ω, Y ω)) ((P.map X).prod (P.map Y))

theorem klDiv_swap_le (μ ν : Measure (α × β)) [IsFiniteMeasure μ] [IsFiniteMeasure ν] : klDiv (μ.map Prod.swap) (ν.map Prod.swap) ≤ klDiv μ ν :=
  klDiv_map_le _ _ measurable_swap

/-- The mutual information is at most the divergence from a product in which the law of the output is replaced by any other law. -/
theorem mutualInfo_le [StandardBorelSpace α] [Nonempty α] {P : Measure Ω} [IsProbabilityMeasure P] {X : Ω → α} {Y : Ω → β} (hX : Measurable X)
    (hY : Measurable Y) (q : Measure β) [IsProbabilityMeasure q] :
    mutualInfo P X Y ≤ klDiv (P.map fun ω => (X ω, Y ω)) ((P.map X).prod q) := by
  haveI : IsProbabilityMeasure (P.map X) := inferInstance
  set J' : Measure (β × α) := P.map fun ω => (Y ω, X ω) with hJ'
  have hs1 : P.map (fun ω => (X ω, Y ω)) = J'.map Prod.swap := by rw [hJ', Measure.map_map measurable_swap (hY.prodMk hX)]; rfl
  have hs2 : J' = (P.map fun ω => (X ω, Y ω)).map Prod.swap := by rw [Measure.map_map measurable_swap (hX.prodMk hY)]; rfl
  have hp (ν : Measure β) [IsProbabilityMeasure ν] : ((P.map X).prod ν) = (ν.prod (P.map X)).map Prod.swap := Measure.prod_swap.symm
  have hp' (ν : Measure β) [IsProbabilityMeasure ν] : (ν.prod (P.map X)) = ((P.map X).prod ν).map Prod.swap := Measure.prod_swap.symm
  have hfst : J'.fst = P.map Y := by rw [hJ', Measure.fst, Measure.map_map measurable_fst (hY.prodMk hX)]; rfl
  have hdis : P.map Y ⊗ₘ J'.condKernel = J' := by rw [← hfst]; exact J'.disintegrate J'.condKernel
  have hc (ν : Measure β) [IsProbabilityMeasure ν] : ν.prod (P.map X) = ν ⊗ₘ Kernel.const β (P.map X) := Measure.compProd_const.symm
  calc mutualInfo P X Y = klDiv (J'.map Prod.swap) (((P.map Y).prod (P.map X)).map Prod.swap) := by rw [mutualInfo, hs1, hp]
    _ ≤ klDiv J' ((P.map Y).prod (P.map X)) := klDiv_swap_le _ _
    _ ≤ klDiv J' (q.prod (P.map X)) := by
        have h1 := klDiv_compProd_eq_add (P.map Y) q J'.condKernel (Kernel.const β (P.map X))
        rw [hdis, ← hc, ← hc] at h1
        rw [h1]; exact le_add_self
    _ ≤ _ := by rw [hp' q, hs2]; exact klDiv_swap_le _ _

/-! ### The Gaussian channel -/

/-- The logarithm of the quotient of the densities of `N(x, N)` and `N(0, T)` at `y`. -/
noncomputable def L (T N : ℝ≥0) (x y : ℝ) : ℝ := Real.log (T / N) / 2 - (y - x) ^ 2 / (2 * N) + y ^ 2 / (2 * T)

theorem measurable_L (T N : ℝ≥0) : Measurable fun p : ℝ × ℝ => L T N p.1 p.2 := by unfold L; fun_prop

theorem pdf_eq {T N : ℝ≥0} (hT : T ≠ 0) (hN : N ≠ 0) (x y : ℝ) :
    gaussianPDF 0 T y * ENNReal.ofReal (Real.exp (L T N x y)) = gaussianPDF x N y := by
  have hT' : (0 : ℝ) < T := NNReal.coe_pos.2 (pos_iff_ne_zero.2 hT)
  have hN' : (0 : ℝ) < N := NNReal.coe_pos.2 (pos_iff_ne_zero.2 hN)
  rw [gaussianPDF, gaussianPDF, ← ENNReal.ofReal_mul (gaussianPDFReal_nonneg _ _ _)]
  congr 1
  rw [gaussianPDFReal_def, gaussianPDFReal_def]
  have h1 : Real.exp (L T N x y) = √(T / N) * (Real.exp (-(y - x) ^ 2 / (2 * N)) * Real.exp (y ^ 2 / (2 * T))) := by
    rw [← Real.exp_add, Real.sqrt_eq_rpow, Real.rpow_def_of_pos (by positivity), ← Real.exp_add, L]
    congr 1; ring
  have h2 : Real.exp (-(y - 0) ^ 2 / (2 * T)) * Real.exp (y ^ 2 / (2 * T)) = 1 := by
    rw [← Real.exp_add, ← Real.exp_zero]; congr 1; ring
  have h3 : (√(2 * π * T))⁻¹ * √(T / N) = (√(2 * π * N))⁻¹ := by
    rw [← Real.sqrt_inv, ← Real.sqrt_inv, ← Real.sqrt_mul (by positivity)]
    congr 1; field_simp
  simp only
  rw [h1, ← h3]
  linear_combination (√(2 * π * T))⁻¹ * √(T / N) * Real.exp (-(y - x) ^ 2 / (2 * N)) * h2

/-- The normal law `N(x, N)` as a density with respect to `N(0, T)`. -/
theorem gaussian_density {T N : ℝ≥0} (hT : T ≠ 0) (hN : N ≠ 0) (x : ℝ) :
    gaussianReal x N = (gaussianReal 0 T).withDensity fun y => ENNReal.ofReal (Real.exp (L T N x y)) := by
  have hm : Measurable fun y => ENNReal.ofReal (Real.exp (L T N x y)) :=
    (((measurable_L T N).comp (measurable_const.prodMk measurable_id)).exp).ennreal_ofReal
  rw [gaussianReal_of_var_ne_zero _ hN, gaussianReal_of_var_ne_zero _ hT, ← withDensity_mul _ (measurable_gaussianPDF _ _) hm]
  congr 1; ext y
  exact (pdf_eq hT hN x y).symm

theorem lintegral_shift {T N : ℝ≥0} (hT : T ≠ 0) (hN : N ≠ 0) (x : ℝ) {g : ℝ → ℝ≥0∞} (hg : Measurable g) :
    ∫⁻ z, g (x + z) ∂gaussianReal 0 N = ∫⁻ y, ENNReal.ofReal (Real.exp (L T N x y)) * g y ∂gaussianReal 0 T := by
  have h1 := gaussianReal_map_const_add (μ := 0) (v := N) x
  rw [zero_add] at h1
  have hm1 : Measurable fun y => ENNReal.ofReal (Real.exp (L T N x y)) :=
    (((measurable_L T N).comp (measurable_const.prodMk measurable_id)).exp).ennreal_ofReal
  rw [← lintegral_map hg (measurable_const_add x), h1, gaussian_density hT hN x, lintegral_withDensity_eq_lintegral_mul _ hm1 hg]
  rfl

/-- The joint law of an input and the output, for abstract noise. -/
theorem joint_aux {μ ν q : Measure ℝ} [IsProbabilityMeasure μ] [IsProbabilityMeasure ν] [IsProbabilityMeasure q] {r : ℝ × ℝ → ℝ≥0∞}
    (hr : Measurable r) (h : ∀ x (g : ℝ → ℝ≥0∞), Measurable g → ∫⁻ z, g (x + z) ∂ν = ∫⁻ y, r (x, y) * g y ∂q) :
    (μ.prod ν).map (fun p => (p.1, p.1 + p.2)) = (μ.prod q).withDensity r := by
  refine Measure.ext_of_lintegral _ fun f hf => ?_
  have hf1 : Measurable fun p : ℝ × ℝ => f (p.1, p.1 + p.2) := hf.comp (by fun_prop)
  rw [lintegral_map hf (by fun_prop), lintegral_withDensity_eq_lintegral_mul _ hr hf, lintegral_prod _ hf1.aemeasurable,
    lintegral_prod _ (hr.mul hf).aemeasurable]
  exact lintegral_congr fun x => h x (fun y => f (x, y)) (hf.comp (measurable_const.prodMk measurable_id))

/-- The joint law of the input and the output. -/
theorem joint_density {T N : ℝ≥0} (hT : T ≠ 0) (hN : N ≠ 0) (μ : Measure ℝ) [IsProbabilityMeasure μ] :
    (μ.prod (gaussianReal 0 N)).map (fun p => (p.1, p.1 + p.2)) =
      (μ.prod (gaussianReal 0 T)).withDensity fun p => ENNReal.ofReal (Real.exp (L T N p.1 p.2)) :=
  joint_aux (measurable_L T N).exp.ennreal_ofReal fun x _ hg => lintegral_shift hT hN x hg

theorem integral_sq_gaussian (N : ℝ≥0) : ∫ z, z ^ 2 ∂gaussianReal 0 N = N := by
  have h1 := variance_fun_id_gaussianReal (μ := 0) (v := N)
  rwa [variance_of_integral_eq_zero (by fun_prop) (by simp)] at h1

/-- The divergence of the joint law from `μ ⊗ N(0, T)`. -/
theorem klDiv_joint {T N : ℝ≥0} (hT : T ≠ 0) (hN : N ≠ 0) (μ : Measure ℝ) [IsProbabilityMeasure μ] (hμ : MemLp id 2 μ) :
    klDiv ((μ.prod (gaussianReal 0 N)).map (fun p => (p.1, p.1 + p.2))) (μ.prod (gaussianReal 0 T)) =
      ENNReal.ofReal (Real.log (T / N) / 2 - 1 / 2 + ((∫ x, x ^ 2 ∂μ) + N) / (2 * T)) := by
  have hT' : (0 : ℝ) < T := NNReal.coe_pos.2 (pos_iff_ne_zero.2 hT)
  have hN' : (0 : ℝ) < N := NNReal.coe_pos.2 (pos_iff_ne_zero.2 hN)
  have hm : Measurable fun p : ℝ × ℝ => ENNReal.ofReal (Real.exp (L T N p.1 p.2)) := (measurable_L T N).exp.ennreal_ofReal
  set J := (μ.prod (gaussianReal 0 N)).map (fun p : ℝ × ℝ => (p.1, p.1 + p.2)) with hJ
  have hφ : Measurable fun p : ℝ × ℝ => (p.1, p.1 + p.2) := by fun_prop
  haveI : IsProbabilityMeasure J := by rw [hJ]; infer_instance
  have hd := joint_density hT hN μ
  rw [← hJ] at hd
  have hac : J ≪ μ.prod (gaussianReal 0 T) := by rw [hd]; exact withDensity_absolutelyContinuous _ _
  have hllr : llr J (μ.prod (gaussianReal 0 T)) =ᵐ[J] fun p => L T N p.1 p.2 := by
    refine hac.ae_le ?_
    have := Measure.rnDeriv_withDensity (μ.prod (gaussianReal 0 T)) hm
    rw [← hd] at this
    filter_upwards [this] with p hp
    rw [llr, hp, ENNReal.toReal_ofReal (Real.exp_pos _).le, Real.log_exp]
  -- the integral of `L`
  have i1 : Integrable (fun p : ℝ × ℝ => p.1 ^ 2) (μ.prod (gaussianReal 0 N)) := hμ.integrable_sq.comp_fst _
  have hz : MemLp id 2 (gaussianReal 0 N) := memLp_id_gaussianReal 2
  have i2 : Integrable (fun p : ℝ × ℝ => p.2 ^ 2) (μ.prod (gaussianReal 0 N)) := hz.integrable_sq.comp_snd _
  have i3 : Integrable (fun p : ℝ × ℝ => p.1 * p.2) (μ.prod (gaussianReal 0 N)) :=
    (hμ.integrable one_le_two).mul_prod (hz.integrable one_le_two)
  have e1 : ∫ p, p.1 ^ 2 ∂μ.prod (gaussianReal 0 N) = ∫ x, x ^ 2 ∂μ := by
    have := integral_prod_mul (μ := μ) (ν := gaussianReal 0 N) (fun x => x ^ 2) fun _ => (1 : ℝ)
    simpa using this
  have e2 : ∫ p, p.2 ^ 2 ∂μ.prod (gaussianReal 0 N) = N := by
    have := integral_prod_mul (μ := μ) (ν := gaussianReal 0 N) (fun _ => (1 : ℝ)) fun x => x ^ 2
    rw [integral_sq_gaussian] at this
    simpa using this
  have e3 : ∫ p, p.1 * p.2 ∂μ.prod (gaussianReal 0 N) = 0 := by
    have := integral_prod_mul (μ := μ) (ν := gaussianReal 0 N) (fun x => x) fun x => x
    rw [integral_id_gaussianReal, mul_zero] at this
    exact this
  have hL (p : ℝ × ℝ) : L T N p.1 (p.1 + p.2) = Real.log (T / N) / 2 + (-(1 / (2 * N)) + 1 / (2 * T)) * p.2 ^ 2 + 1 / (2 * T) * p.1 ^ 2 +
      1 / T * (p.1 * p.2) := by rw [L]; field_simp; ring
  have iL : Integrable (fun p : ℝ × ℝ => L T N p.1 (p.1 + p.2)) (μ.prod (gaussianReal 0 N)) := by
    simp only [hL]
    exact (((integrable_const _).add (i2.const_mul _)).add (i1.const_mul _)).add (i3.const_mul _)
  have eL : ∫ p, L T N p.1 (p.1 + p.2) ∂μ.prod (gaussianReal 0 N) = Real.log (T / N) / 2 - 1 / 2 + ((∫ x, x ^ 2 ∂μ) + N) / (2 * T) := by
    simp only [hL]
    have j1 : Integrable (fun p : ℝ × ℝ => Real.log (T / N) / 2 + (-(1 / (2 * N)) + 1 / (2 * T)) * p.2 ^ 2) (μ.prod (gaussianReal 0 N)) :=
      (integrable_const _).add (i2.const_mul _)
    have j2 : Integrable (fun p : ℝ × ℝ => Real.log (T / N) / 2 + (-(1 / (2 * N)) + 1 / (2 * T)) * p.2 ^ 2 + 1 / (2 * T) * p.1 ^ 2)
      (μ.prod (gaussianReal 0 N)) := j1.add (i1.const_mul _)
    rw [integral_add j2 (i3.const_mul _), integral_add j1 (i1.const_mul _), integral_add (integrable_const _) (i2.const_mul _),
      integral_const_mul, integral_const_mul, integral_const_mul, e1, e2, e3]
    simp only [integral_const, probReal_univ, one_smul]
    field_simp; ring
  have iJ : Integrable (fun p : ℝ × ℝ => L T N p.1 p.2) J := (integrable_map_measure (measurable_L T N).aestronglyMeasurable hφ.aemeasurable).2 iL
  have eJ : ∫ p, L T N p.1 p.2 ∂J = ∫ p, L T N p.1 (p.1 + p.2) ∂μ.prod (gaussianReal 0 N) :=
    integral_map hφ.aemeasurable (measurable_L T N).aestronglyMeasurable
  rw [klDiv_of_ac_of_integrable hac ((integrable_congr hllr).2 iJ), integral_congr_ae hllr, eJ, eL]
  simp

/-- The value in the capacity formula: `(1/2) log (1 + S/N)`. -/
theorem half_log (S N : ℝ≥0) (hN : N ≠ 0) : Real.log ((S + N : ℝ≥0) / N) / 2 = Real.log (1 + S / N) / 2 := by
  have hN' : (N : ℝ) ≠ 0 := NNReal.coe_ne_zero.2 hN
  congr 2; push_cast; field_simp; ring

section
variable {P : Measure Ω} [IsProbabilityMeasure P] {X Z : Ω → ℝ} {S N : ℝ≥0}

theorem joint_eq (hX : Measurable X) (hZ : Measurable Z) (hXZ : IndepFun X Z P) (hZN : P.map Z = gaussianReal 0 N) :
    P.map (fun ω => (X ω, X ω + Z ω)) = ((P.map X).prod (gaussianReal 0 N)).map fun p => (p.1, p.1 + p.2) := by
  rw [← hZN, ← (indepFun_iff_map_prod_eq_prod_map_map hX.aemeasurable hZ.aemeasurable).1 hXZ, Measure.map_map (by fun_prop) (hX.prodMk hZ)]
  rfl

/-- The mutual information between the input and the output is at most `(1/2) log (1 + S/N)`. -/
theorem info_le (hN : N ≠ 0) (hX : Measurable X) (hZ : Measurable Z) (hXZ : IndepFun X Z P) (hZN : P.map Z = gaussianReal 0 N)
    (hX2 : MemLp X 2 P) (hS : ∫ ω, X ω ^ 2 ∂P ≤ S) :
    mutualInfo P X (fun ω => X ω + Z ω) ≤ ENNReal.ofReal (Real.log (1 + S / N) / 2) := by
  have hT : S + N ≠ 0 := fun h => hN (add_eq_zero.1 h).2
  have hT' : (0 : ℝ) < (S + N : ℝ≥0) := NNReal.coe_pos.2 (pos_iff_ne_zero.2 hT)
  have hY : Measurable fun ω => X ω + Z ω := hX.add hZ
  refine (mutualInfo_le hX hY (gaussianReal 0 (S + N))).trans ?_
  have h2 : MemLp id 2 (P.map X) := (memLp_map_measure_iff aestronglyMeasurable_id hX.aemeasurable).2 hX2
  rw [joint_eq hX hZ hXZ hZN, klDiv_joint hT hN _ h2, integral_map hX.aemeasurable (by fun_prop), half_log S N hN]
  refine ENNReal.ofReal_le_ofReal ?_
  have : ((∫ ω, X ω ^ 2 ∂P) + N) / (2 * (S + N : ℝ≥0)) ≤ 1 / 2 := by
    rw [div_le_div_iff₀ (by positivity) two_pos]; push_cast; linarith
  linarith

/-- For a normal input the bound is attained. -/
theorem info_eq (hN : N ≠ 0) (hX : Measurable X) (hZ : Measurable Z) (hXZ : IndepFun X Z P) (hZN : P.map Z = gaussianReal 0 N)
    (hXS : P.map X = gaussianReal 0 S) : mutualInfo P X (fun ω => X ω + Z ω) = ENNReal.ofReal (Real.log (1 + S / N) / 2) := by
  have hT : S + N ≠ 0 := fun h => hN (add_eq_zero.1 h).2
  have hT' : (0 : ℝ) < (S + N : ℝ≥0) := NNReal.coe_pos.2 (pos_iff_ne_zero.2 hT)
  have hsum : P.map (fun ω => X ω + Z ω) = gaussianReal 0 (S + N) := by
    have := gaussianReal_add_gaussianReal_of_indepFun hXZ ⟨hX.aemeasurable, hXS⟩ ⟨hZ.aemeasurable, hZN⟩
    rw [add_zero] at this; exact this
  rw [mutualInfo, hsum, joint_eq hX hZ hXZ hZN, hXS, klDiv_joint hT hN _ (memLp_id_gaussianReal 2), integral_sq_gaussian, half_log S N hN]
  congr 1
  have : ((S : ℝ) + N) / (2 * (S + N : ℝ≥0)) = 1 / 2 := by push_cast at hT' ⊢; field_simp
  linarith

end

/-- The capacity, in nats, of the channel that adds independent normal noise of variance `N`, under the power constraint `S`: the supremum
of the mutual information between the input and the output over all input distributions of second moment at most `S`. -/
noncomputable def capacity (S N : ℝ≥0) : ℝ≥0∞ :=
  ⨆ (μ : Measure ℝ) (_ : IsProbabilityMeasure μ ∧ MemLp id 2 μ ∧ ∫ x, x ^ 2 ∂μ ≤ S),
    mutualInfo (μ.prod (gaussianReal 0 N)) Prod.fst fun p => p.1 + p.2

theorem capacity_eq (S : ℝ≥0) {N : ℝ≥0} (hN : N ≠ 0) : capacity S N = ENNReal.ofReal (Real.log (1 + S / N) / 2) := by
  have hi (μ : Measure ℝ) [IsProbabilityMeasure μ] : IndepFun Prod.fst Prod.snd (μ.prod (gaussianReal 0 N)) := indepFun_prod measurable_id measurable_id
  have h1 (μ : Measure ℝ) [IsProbabilityMeasure μ] : (μ.prod (gaussianReal 0 N)).map Prod.fst = μ := by simp
  have h2 (μ : Measure ℝ) [IsProbabilityMeasure μ] : (μ.prod (gaussianReal 0 N)).map Prod.snd = gaussianReal 0 N := by simp
  refine le_antisymm (iSup₂_le fun μ hμ => ?_) ?_
  · haveI := hμ.1
    refine info_le hN measurable_fst measurable_snd (hi μ) (h2 μ) ?_ ?_
    · refine (memLp_map_measure_iff (f := Prod.fst) aestronglyMeasurable_id measurable_fst.aemeasurable).1 ?_
      rw [h1]; exact hμ.2.1
    · have := integral_map (μ := μ.prod (gaussianReal 0 N)) measurable_fst.aemeasurable (f := fun x : ℝ => x ^ 2) (by fun_prop)
      rw [h1] at this
      rw [← this]; exact hμ.2.2
  · rw [← info_eq hN measurable_fst measurable_snd (hi (gaussianReal 0 S)) (h2 _) (h1 _)]
    exact le_iSup₂_of_le (gaussianReal 0 S) ⟨inferInstance, memLp_id_gaussianReal 2, (integral_sq_gaussian S).le⟩ le_rfl

/-- Q1756194, **Shannon-Hartley theorem** (information capacity): a channel of bandwidth `W` with additive Gaussian noise of power `N` is
used `2W` times per second under the power constraint `S`. Its capacity in bits per second, that is, `2W` times the largest mutual
information between input and output divided by `log 2`, equals `W log₂ (1 + S/N)`. -/
theorem shannon_hartley (W : ℝ) (S : ℝ≥0) {N : ℝ≥0} (hN : N ≠ 0) :
    2 * W * ((capacity S N).toReal / Real.log 2) = W * Real.logb 2 (1 + S / N) := by
  have h : 0 ≤ Real.log (1 + S / N) / 2 := div_nonneg (Real.log_nonneg (by linarith [show (0 : ℝ) ≤ S / N by positivity])) two_pos.le
  rw [capacity_eq S hN, ENNReal.toReal_ofReal h, Real.logb]; ring

end Thousand.ShannonHartley
