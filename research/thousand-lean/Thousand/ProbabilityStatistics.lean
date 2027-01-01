import Mathlib.Probability.Kernel.Composition.IntegralCompProd
import Mathlib.Probability.Kernel.Composition.MeasureCompProd
import Mathlib.MeasureTheory.Function.ConditionalExpectation.CondJensen
import Mathlib.MeasureTheory.Function.ConditionalExpectation.PullOut
import Mathlib.MeasureTheory.Function.ConditionalExpectation.Real
import Mathlib.Probability.Moments.Variance
import Mathlib.Probability.Independence.Basic
import Mathlib.Tactic

/-!
# Sufficient, complete and ancillary statistics

The theorems of Rao–Blackwell, Lehmann–Scheffé and Basu. A statistical model is a family
`P : Θ → Measure 𝓧` of probability measures on the sample space, and a statistic is a measurable map
on the sample space.
-/

open MeasureTheory ProbabilityTheory Set
open scoped ENNReal

namespace Thousand.Statistics

variable {Θ 𝓧 𝓣 𝓥 : Type*} [MeasurableSpace 𝓧] [MeasurableSpace 𝓣] [MeasurableSpace 𝓥]

/-- The Markov kernel `κ` is the conditional distribution of the sample `x` given `T x`, for every
parameter `θ`: the joint law of `(T x, x)` is obtained by drawing `t` from the law of `T` and then `x`
from `κ t`. -/
def IsCondLaw (P : Θ → Measure 𝓧) (T : 𝓧 → 𝓣) (κ : Kernel 𝓣 𝓧) : Prop :=
  ∀ θ, (P θ).map (fun x => (T x, x)) = (P θ).map T ⊗ₘ κ

/-- The statistic `T` is sufficient: the conditional distribution of the sample given `T` can be chosen
independently of the parameter. -/
def IsSufficient (P : Θ → Measure 𝓧) (T : 𝓧 → 𝓣) : Prop :=
  Measurable T ∧ ∃ κ : Kernel 𝓣 𝓧, IsMarkovKernel κ ∧ IsCondLaw P T κ

/-- The statistic `T` is complete: a function of `T` with expectation `0` for all parameters is
almost surely `0` for all parameters. -/
def IsComplete (P : Θ → Measure 𝓧) (T : 𝓧 → 𝓣) : Prop :=
  ∀ g : 𝓣 → ℝ, Measurable g → (∀ θ, Integrable (fun x => g (T x)) (P θ)) →
    (∀ θ, ∫ x, g (T x) ∂P θ = 0) → ∀ θ, ∀ᵐ x ∂P θ, g (T x) = 0

/-- The statistic `T` is boundedly complete: completeness for bounded functions of `T` only. -/
def IsBoundedlyComplete (P : Θ → Measure 𝓧) (T : 𝓧 → 𝓣) : Prop :=
  ∀ g : 𝓣 → ℝ, Measurable g → (∃ C, ∀ t, |g t| ≤ C) →
    (∀ θ, ∫ x, g (T x) ∂P θ = 0) → ∀ θ, ∀ᵐ x ∂P θ, g (T x) = 0

/-- The statistic `V` is ancillary: its distribution does not depend on the parameter. -/
def IsAncillary (P : Θ → Measure 𝓧) (V : 𝓧 → 𝓥) : Prop :=
  Measurable V ∧ ∀ θ θ', (P θ).map V = (P θ').map V

/-- The statistic `δ` is an unbiased estimator of the quantity `τ θ`. -/
def IsUnbiased (P : Θ → Measure 𝓧) (δ : 𝓧 → ℝ) (τ : Θ → ℝ) : Prop :=
  Measurable δ ∧ ∀ θ, Integrable δ (P θ) ∧ ∫ x, δ x ∂P θ = τ θ

variable {P : Θ → Measure 𝓧} [∀ θ, IsProbabilityMeasure (P θ)] {T : 𝓧 → 𝓣}

theorem IsComplete.isBoundedlyComplete (hT : Measurable T) (h : IsComplete P T) :
    IsBoundedlyComplete P T := fun g hg ⟨C, hC⟩ h0 =>
  h g hg (fun _ => .of_bound (hg.comp hT).aestronglyMeasurable C (ae_of_all _ fun _ => hC _)) h0

/-- The whole sample is a sufficient statistic. -/
theorem isSufficient_id : IsSufficient P (id : 𝓧 → 𝓧) :=
  ⟨measurable_id, Kernel.id, inferInstance, fun θ => by
    rw [Measure.compProd_id, Measure.map_id]; rfl⟩

section Kernel

variable {κ : Kernel 𝓣 𝓧} [IsMarkovKernel κ] {δ : 𝓧 → ℝ}

/-- The Rao–Blackwell improvement of `δ`: the conditional expectation of `δ` given `T = t`. -/
noncomputable def improve (κ : Kernel 𝓣 𝓧) (δ : 𝓧 → ℝ) (t : 𝓣) : ℝ := ∫ x, δ x ∂κ t

theorem measurable_improve (hδ : Measurable δ) : Measurable (improve κ δ) :=
  (StronglyMeasurable.integral_kernel (κ := κ) (f := δ) hδ.stronglyMeasurable).measurable

theorem measure_inter (hT : Measurable T) (hκ : IsCondLaw P T κ) (θ : Θ) {A : Set 𝓧} {B : Set 𝓣}
    (hA : MeasurableSet A) (hB : MeasurableSet B) :
    P θ (T ⁻¹' B ∩ A) = ∫⁻ x in T ⁻¹' B, κ (T x) A ∂P θ := by
  have h : (P θ).map (fun x => (T x, x)) (B ×ˢ A) = ((P θ).map T ⊗ₘ κ) (B ×ˢ A) := by rw [hκ θ]
  rw [Measure.map_apply (by fun_prop) (hB.prod hA), Measure.compProd_apply_prod hB hA,
    setLIntegral_map hB (κ.measurable_coe hA) hT] at h
  exact h

theorem integrable_compProd (hT : Measurable T) (hκ : IsCondLaw P T κ) (hδ : Measurable δ) {θ : Θ}
    (hi : Integrable δ (P θ)) :
    Integrable (fun p : 𝓣 × 𝓧 => δ p.2) ((P θ).map T ⊗ₘ κ) := by
  have hδ2 : Measurable fun p : 𝓣 × 𝓧 => δ p.2 := hδ.comp measurable_snd
  rw [← hκ θ, integrable_map_measure hδ2.aestronglyMeasurable (by fun_prop)]
  exact hi

theorem improve_ae_eq_condExp (hT : Measurable T) (hκ : IsCondLaw P T κ) (hδ : Measurable δ) {θ : Θ}
    (hi : Integrable δ (P θ)) :
    (fun x => improve κ δ (T x)) =ᵐ[P θ] (P θ)[δ | MeasurableSpace.comap T inferInstance] := by
  have hc := integrable_compProd hT hκ hδ hi
  have hm := measurable_improve (κ := κ) hδ
  have hδ2 : Measurable fun p : 𝓣 × 𝓧 => δ p.2 := hδ.comp measurable_snd
  have hint : Integrable (fun x => improve κ δ (T x)) (P θ) := by
    have : Integrable (improve κ δ) ((P θ).map T) := by
      rw [Measure.compProd] at hc
      exact Integrable.integral_compProd hc
    exact (integrable_map_measure hm.aestronglyMeasurable hT.aemeasurable).1 this
  refine ae_eq_condExp_of_forall_setIntegral_eq hT.comap_le hi (fun _ _ _ => hint.integrableOn) ?_
    (hm.comp (comap_measurable T)).stronglyMeasurable.aestronglyMeasurable
  rintro _ ⟨B, hB, rfl⟩ -
  have h1 := Measure.setIntegral_compProd (μ := (P θ).map T) (κ := κ) hB MeasurableSet.univ
    hc.integrableOn
  simp only [Measure.restrict_univ] at h1
  rw [← hκ θ, setIntegral_map (hB.prod MeasurableSet.univ)
    hδ2.aestronglyMeasurable (by fun_prop),
    show ∫ a in B, ∫ b, δ b ∂κ a ∂(P θ).map T = ∫ a in B, improve κ δ a ∂(P θ).map T from rfl,
    setIntegral_map hB hm.aestronglyMeasurable hT.aemeasurable] at h1
  rw [← h1]
  congr 2
  ext x; simp

theorem integral_improve (hT : Measurable T) (hκ : IsCondLaw P T κ) (hδ : Measurable δ) {θ : Θ}
    (hi : Integrable δ (P θ)) : ∫ x, improve κ δ (T x) ∂P θ = ∫ x, δ x ∂P θ := by
  rw [integral_congr_ae (improve_ae_eq_condExp hT hκ hδ hi), integral_condExp hT.comap_le]

theorem lintegral_loss_le (hT : Measurable T) (hκ : IsCondLaw P T κ) (hδ : Measurable δ) {θ : Θ}
    (hi : Integrable δ (P θ)) {L : ℝ → ℝ} (hL : ConvexOn ℝ univ L) (h0 : ∀ a, 0 ≤ L a) :
    ∫⁻ x, ENNReal.ofReal (L (improve κ δ (T x))) ∂P θ ≤ ∫⁻ x, ENNReal.ofReal (L (δ x)) ∂P θ := by
  have hcont : Continuous L := continuousOn_univ.1 (hL.continuousOn isOpen_univ)
  by_cases hfin : Integrable (L ∘ δ) (P θ)
  · have hJ := hL.map_condExp_le (μ := P θ) hT.comap_le hcont.continuousOn.lowerSemicontinuousOn
      (ae_of_all _ fun _ => mem_univ _) isClosed_univ hi hfin
    have hle : ∀ᵐ x ∂P θ, L (improve κ δ (T x)) ≤
        ((P θ)[L ∘ δ | MeasurableSpace.comap T inferInstance]) x := by
      filter_upwards [hJ, improve_ae_eq_condExp hT hκ hδ hi] with x h1 h2
      rw [h2]; exact h1
    calc _ ≤ ∫⁻ x, ENNReal.ofReal (((P θ)[L ∘ δ | MeasurableSpace.comap T inferInstance]) x) ∂P θ :=
          lintegral_mono_ae (hle.mono fun x hx => ENNReal.ofReal_le_ofReal hx)
      _ = ENNReal.ofReal (∫ x, ((P θ)[L ∘ δ | MeasurableSpace.comap T inferInstance]) x ∂P θ) := by
          refine (ofReal_integral_eq_lintegral_ofReal integrable_condExp ?_).symm
          exact hle.mono fun x hx => (h0 _).trans hx
      _ = ENNReal.ofReal (∫ x, L (δ x) ∂P θ) := by rw [integral_condExp hT.comap_le]; rfl
      _ = _ := ofReal_integral_eq_lintegral_ofReal hfin (ae_of_all _ fun _ => h0 _)
  · have : ∫⁻ x, ENNReal.ofReal (L (δ x)) ∂P θ = ∞ := by
      by_contra h
      refine hfin ⟨(hcont.measurable.comp hδ).aestronglyMeasurable, ?_⟩
      rw [hasFiniteIntegral_iff_ofReal (f := L ∘ δ) (ae_of_all _ fun _ => h0 _)]
      exact lt_top_iff_ne_top.2 h
    rw [this]; exact le_top

/-- Decomposition of the mean squared error: conditioning on `T` removes exactly `E (δ - E[δ | T])²`. -/
theorem integral_sq_eq (hT : Measurable T) (hκ : IsCondLaw P T κ) (hδ : Measurable δ) {θ : Θ}
    (hi : MemLp δ 2 (P θ)) (a : ℝ) :
    ∫ x, (δ x - a) ^ 2 ∂P θ = ∫ x, (improve κ δ (T x) - a) ^ 2 ∂P θ +
      ∫ x, (δ x - improve κ δ (T x)) ^ 2 ∂P θ := by
  have hi1 : Integrable δ (P θ) := hi.integrable (by norm_num)
  have he := improve_ae_eq_condExp hT hκ hδ hi1
  set g : 𝓧 → ℝ := fun x => improve κ δ (T x) with hg
  have hg2 : MemLp g 2 (P θ) := (memLp_congr_ae he).2 (MemLp.condExp one_le_two hi)
  have hgm : StronglyMeasurable[MeasurableSpace.comap T inferInstance] g :=
    ((measurable_improve (κ := κ) hδ).comp (comap_measurable T)).stronglyMeasurable
  have hga : MemLp (fun x => g x - a) 2 (P θ) := hg2.sub (memLp_const a)
  have hdg : MemLp (fun x => δ x - g x) 2 (P θ) := hi.sub hg2
  have hmul : Integrable (fun x => (g x - a) * (δ x - g x)) (P θ) := hga.integrable_mul hdg
  have hzero : ∫ x, (g x - a) * (δ x - g x) ∂P θ = 0 := by
    have h1 := condExp_mul_of_stronglyMeasurable_left (m := MeasurableSpace.comap T inferInstance) (μ := P θ)
      (f := fun x => g x - a) (g := fun x => δ x - g x)
      (hgm.sub stronglyMeasurable_const) hmul (hdg.integrable (by norm_num))
    have h2 : (P θ)[fun x => δ x - g x | MeasurableSpace.comap T inferInstance] =ᵐ[P θ] 0 := by
      have h3 := condExp_sub hi1 (hg2.integrable (by norm_num))
        (MeasurableSpace.comap T inferInstance)
      have h4 : (P θ)[g | MeasurableSpace.comap T inferInstance] = g :=
        condExp_of_stronglyMeasurable hT.comap_le hgm (hg2.integrable (by norm_num))
      filter_upwards [h3, he] with x h5 h6
      have : ((P θ)[δ - g | MeasurableSpace.comap T inferInstance]) x = 0 := by rw [h5, Pi.sub_apply, h4, ← h6, sub_self]
      exact this
    rw [← integral_condExp (m := MeasurableSpace.comap T inferInstance) hT.comap_le]
    refine (integral_congr_ae ?_).trans (integral_zero _ _)
    filter_upwards [h1, h2] with x h5 h6
    have h5' : ((P θ)[fun x => (g x - a) * (δ x - g x) | MeasurableSpace.comap T inferInstance]) x = _ := h5
    rw [h5', Pi.mul_apply, h6]; simp
  have hs1 := hga.integrable_sq
  have hs2 := hdg.integrable_sq
  calc _ = ∫ x, ((g x - a) ^ 2 + (δ x - g x) ^ 2) + 2 * ((g x - a) * (δ x - g x)) ∂P θ := by
        congr 1; ext x; ring
    _ = _ := by
        rw [integral_add (f := fun x => (g x - a) ^ 2 + (δ x - g x) ^ 2) (hs1.add hs2)
          (hmul.const_mul 2), integral_add hs1 hs2, integral_const_mul,
          hzero]
        ring

end Kernel

/-- Q579515, **Rao–Blackwell theorem**: let `T` be a sufficient statistic and let `δ` be an estimator
which is integrable for every parameter. Then the conditional expectation of `δ` given `T` is a
statistic `g (T x)` that does not depend on the unknown parameter; it has the same expectation as `δ`,
so the same bias; its risk `E L` is at most the risk of `δ` for every nonnegative convex loss function
`L` (values in `[0, ∞]`, no moment condition). Hence, with `L a = (a - τ)²`, its mean squared error is at
most that of `δ`; if `δ` is square integrable, the exact gain is `E (δ - g (T x))²`, so the improvement
is strict unless `δ` is already a function of `T`. -/
theorem rao_blackwell (hT : IsSufficient P T) {δ : 𝓧 → ℝ} (hδ : Measurable δ)
    (hi : ∀ θ, Integrable δ (P θ)) :
    ∃ g : 𝓣 → ℝ, Measurable g ∧
      (∀ θ, (fun x => g (T x)) =ᵐ[P θ] (P θ)[δ | MeasurableSpace.comap T inferInstance]) ∧
      (∀ θ, ∫ x, g (T x) ∂P θ = ∫ x, δ x ∂P θ) ∧
      (∀ θ (L : ℝ → ℝ), ConvexOn ℝ univ L → (∀ a, 0 ≤ L a) →
        ∫⁻ x, ENNReal.ofReal (L (g (T x))) ∂P θ ≤ ∫⁻ x, ENNReal.ofReal (L (δ x)) ∂P θ) ∧
      ∀ θ, MemLp δ 2 (P θ) → ∀ a : ℝ, ∫ x, (δ x - a) ^ 2 ∂P θ =
        ∫ x, (g (T x) - a) ^ 2 ∂P θ + ∫ x, (δ x - g (T x)) ^ 2 ∂P θ := by
  obtain ⟨hm, κ, _, hκ⟩ := hT
  exact ⟨improve κ δ, measurable_improve hδ, fun θ => improve_ae_eq_condExp hm hκ hδ (hi θ),
    fun θ => integral_improve hm hκ hδ (hi θ), fun θ L hL h0 => lintegral_loss_le hm hκ hδ (hi θ) hL h0,
    fun θ h2 a => integral_sq_eq hm hκ hδ h2 a⟩

/-- Q1129636, **Lehmann–Scheffé theorem**: let `T` be a complete sufficient statistic and let `g (T x)`
be an unbiased estimator of `τ θ`. Then `g (T x)` is a uniformly minimum variance unbiased estimator:
for every unbiased estimator `δ` of `τ` and every parameter `θ`, `Var_θ (g ∘ T) ≤ Var_θ δ` (in
`[0, ∞]`). It is the only one: an unbiased estimator of finite variance that is as good at `θ` is
`P θ`-almost surely equal to `g (T x)`. -/
theorem lehmann_scheffe (hT : IsSufficient P T) (hc : IsComplete P T) {τ : Θ → ℝ} {g : 𝓣 → ℝ}
    (hg : Measurable g) (hu : IsUnbiased P (fun x => g (T x)) τ) {δ : 𝓧 → ℝ}
    (hδ : IsUnbiased P δ τ) (θ : Θ) :
    eVar[fun x => g (T x); P θ] ≤ eVar[δ; P θ] ∧
      (MemLp δ 2 (P θ) → Var[δ; P θ] ≤ Var[fun x => g (T x); P θ] →
        δ =ᵐ[P θ] fun x => g (T x)) := by
  obtain ⟨g', hg', h1, h2, h3, h4⟩ := rao_blackwell hT hδ.1 fun θ => (hδ.2 θ).1
  have hint (θ : Θ) : Integrable (fun x => g' (T x)) (P θ) := integrable_condExp.congr (h1 θ).symm
  have he : ∀ᵐ x ∂P θ, g (T x) = g' (T x) := by
    have := hc (fun t => g t - g' t) (hg.sub hg') (fun θ => (hu.2 θ).1.sub (hint θ))
      (fun θ => by rw [integral_sub (hu.2 θ).1 (hint θ), (hu.2 θ).2, h2, (hδ.2 θ).2, sub_self]) θ
    filter_upwards [this] with x hx using sub_eq_zero.1 hx
  have key : eVar[fun x => g (T x); P θ] =
      ∫⁻ x, ENNReal.ofReal ((g' (T x) - τ θ) ^ 2) ∂P θ := by
    rw [evariance_eq_lintegral_ofReal, (hu.2 θ).2]
    exact lintegral_congr_ae (he.mono fun x hx => by simp only [hx])
  refine ⟨?_, fun h2' hv => ?_⟩
  · rw [key, evariance_eq_lintegral_ofReal, (hδ.2 θ).2]
    refine h3 θ (fun a => (a - τ θ) ^ 2) ?_ fun a => sq_nonneg _
    exact ((even_two.convexOn_pow (𝕜 := ℝ)).translate_left (-τ θ)).congr fun x _ => by
      simp [sub_eq_add_neg]
  · have hsq := h4 θ h2' (τ θ)
    have e1 : Var[δ; P θ] = ∫ x, (δ x - τ θ) ^ 2 ∂P θ := by
      rw [variance_eq_integral hδ.1.aemeasurable, (hδ.2 θ).2]
    have e2 : Var[fun x => g (T x); P θ] = ∫ x, (g' (T x) - τ θ) ^ 2 ∂P θ := by
      rw [variance_eq_integral hu.1.aemeasurable, (hu.2 θ).2]
      exact integral_congr_ae (he.mono fun x hx => by simp only [hx])
    have hg2 : MemLp (fun x => g' (T x)) 2 (P θ) :=
      (memLp_congr_ae (h1 θ)).2 (MemLp.condExp one_le_two h2')
    have h0 : ∫ x, (δ x - g' (T x)) ^ 2 ∂P θ = 0 :=
      le_antisymm (by linarith) (integral_nonneg fun _ => sq_nonneg _)
    have hi2 : Integrable (fun x => (δ x - g' (T x)) ^ 2) (P θ) := (h2'.sub hg2).integrable_sq
    rw [integral_eq_zero_iff_of_nonneg (fun _ => sq_nonneg _) hi2] at h0
    filter_upwards [h0, he] with x hx hx'
    rw [hx']
    exact sub_eq_zero.1 (pow_eq_zero_iff two_ne_zero |>.1 hx)

/-- Q791258, **Basu's theorem**: a boundedly complete sufficient statistic `T` is independent of every
ancillary statistic `V`, for every value of the parameter. -/
theorem basu (hT : IsSufficient P T) (hc : IsBoundedlyComplete P T) {V : 𝓧 → 𝓥}
    (hV : IsAncillary P V) (θ : Θ) : IndepFun T V (P θ) := by
  obtain ⟨hm, κ, _, hκ⟩ := hT
  rw [indepFun_iff_measure_inter_preimage_eq_mul]
  intro B A hB hA
  have hA' := hV.1 hA
  have hind : Measurable ((V ⁻¹' A).indicator fun _ => (1 : ℝ)) := measurable_const.indicator hA'
  have hindi (θ : Θ) : Integrable ((V ⁻¹' A).indicator fun _ => (1 : ℝ)) (P θ) :=
    (integrable_const 1).indicator hA'
  have hκA (t : 𝓣) : improve κ ((V ⁻¹' A).indicator fun _ => 1) t = (κ t).real (V ⁻¹' A) := by
    rw [improve, integral_indicator hA']; simp
  set c : ℝ := (P θ).real (V ⁻¹' A) with hcdef
  have h0 : ∀ᵐ x ∂P θ, (κ (T x)).real (V ⁻¹' A) - c = 0 := by
    refine hc (fun t => (κ t).real (V ⁻¹' A) - c) ?_ ⟨1, fun t => ?_⟩ (fun θ' => ?_) θ
    · exact (κ.measurable_coe hA').ennreal_toReal.sub_const c
    · have h1 : (κ t).real (V ⁻¹' A) ≤ 1 := measureReal_le_one
      have h2 : c ≤ 1 := measureReal_le_one
      have h3 : 0 ≤ (κ t).real (V ⁻¹' A) := measureReal_nonneg
      have h4 : 0 ≤ c := measureReal_nonneg
      rw [abs_le]; constructor <;> linarith
    · have h1 := integral_improve hm hκ hind (hindi θ')
      simp only [hκA] at h1
      have hi : Integrable (fun x => (κ (T x)).real (V ⁻¹' A)) (P θ') :=
        .of_bound ((κ.measurable_coe hA').ennreal_toReal.comp hm).aestronglyMeasurable 1
          (ae_of_all _ fun x => by
            rw [Real.norm_of_nonneg measureReal_nonneg]; exact measureReal_le_one)
      rw [integral_sub hi (integrable_const c), h1, integral_indicator hA']
      have h5 : (P θ').real (V ⁻¹' A) = c := by
        rw [hcdef, ← map_measureReal_apply hV.1 hA, ← map_measureReal_apply hV.1 hA, hV.2 θ' θ]
      simp [h5]
  rw [measure_inter hm hκ θ hA' hB]
  have h1 : ∀ᵐ x ∂P θ, κ (T x) (V ⁻¹' A) = P θ (V ⁻¹' A) := by
    filter_upwards [h0] with x hx
    exact (measureReal_eq_measureReal_iff).1 (sub_eq_zero.1 hx)
  rw [setLIntegral_congr_fun_ae (hm hB) (h1.mono fun x hx _ => hx), setLIntegral_const, mul_comm]

end Thousand.Statistics
