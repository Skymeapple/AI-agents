import Thousand.Complex3L2
import Mathlib.MeasureTheory.Function.LpSpace.ContinuousCompMeasurePreserving
import Mathlib.Analysis.Calculus.BumpFunction.FiniteDimension
import Mathlib.Analysis.Calculus.BumpFunction.InnerProduct

/-!
# Wiener's tauberian theorem

The linear combinations of the translates of `f ∈ L¹(ℝ)` are dense in `L¹(ℝ)` if and only if the Fourier transform of `f` has no real
zeros; the linear combinations of the translates of `f ∈ L²(ℝ)` are dense in `L²(ℝ)` if and only if the real zeros of the Fourier
transform of `f` form a null set.

For the sufficiency in `L¹` the convolution `k * f` is written as the integral of `y ↦ k(y) f(· - y)` with values in `L¹`. It belongs to
the closed span of the translates of `f`, and its Fourier transform is the product.
-/

set_option autoImplicit false

open MeasureTheory Set Filter Topology FourierTransform
open scoped ENNReal Real InnerProductSpace SchwartzMap

namespace Thousand.Wiener

open Thousand.L2Line (ch norm_ch continuous_ch integral_fourier_mul H tr tr_ae mo mo_ae inner_ae fourier_tr)

theorem ch_add (b x y : ℝ) : ch b (x + y) = ch b x * ch b y := by
  rw [ch, ch, ch, ← Complex.exp_add]; congr 1; push_cast; ring

/-- The Banach space `L¹(ℝ)`. -/
noncomputable abbrev L1 := Lp ℂ 1 (volume : Measure ℝ)

theorem integrable (f : L1) : Integrable f := L1.integrable_coeFn f

/-- The translation `f ↦ f(· + h)`. -/
noncomputable def t (h : ℝ) : L1 →ₗᵢ[ℂ] L1 :=
  Lp.compMeasurePreservingₗᵢ ℂ (fun x : ℝ => x + h) (measurePreserving_add_right volume h)

theorem t_ae (h : ℝ) (f : L1) : t h f =ᵐ[volume] fun x => f (x + h) :=
  Lp.coeFn_compMeasurePreserving f (measurePreserving_add_right volume h)

theorem shift_ae {u v : ℝ → ℂ} (h : u =ᵐ[volume] v) (s : ℝ) : (fun x => u (x + s)) =ᵐ[volume] fun x => v (x + s) :=
  (measurePreserving_add_right volume s).quasiMeasurePreserving.ae_eq_comp h

theorem t_zero (f : L1) : t 0 f = f := by
  refine Lp.ext ?_
  filter_upwards [t_ae 0 f] with x a
  rw [a, add_zero]

theorem t_t (r s : ℝ) (f : L1) : t r (t s f) = t (r + s) f := by
  refine Lp.ext ?_
  filter_upwards [t_ae r (t s f), shift_ae (t_ae s f) r, t_ae (r + s) f] with x a b c
  rw [a, b, c, add_assoc]

/-- The translation of the line, as a continuous function. -/
def shiftMap (h : ℝ) : C(ℝ, ℝ) := ⟨fun x => x + h, by fun_prop⟩

theorem continuous_shiftMap : Continuous shiftMap :=
  ContinuousMap.continuous_of_continuous_uncurry _ (by change Continuous fun p : ℝ × ℝ => p.2 + p.1; fun_prop)

theorem continuous_t (f : L1) : Continuous fun h => t h f := by
  have hgm (h : ℝ) : MeasurePreserving (shiftMap h) volume volume := measurePreserving_add_right volume h
  have h1 := Continuous.compMeasurePreservingLp (f := fun _ : ℝ => f) (g := shiftMap) (p := 1) continuous_const continuous_shiftMap
    hgm ENNReal.one_ne_top
  refine h1.congr fun h => ?_
  refine Lp.ext ?_
  exact (Lp.coeFn_compMeasurePreserving f (hgm h)).trans (t_ae h f).symm

/-! ### The Fourier transform on `L¹` -/

theorem integrable_ch_mul (ξ : ℝ) {u : ℝ → ℂ} (hu : Integrable u) : Integrable fun x => ch (-ξ) x * u x :=
  hu.bdd_mul (c := 1) (continuous_ch _).aestronglyMeasurable (.of_forall fun x => (norm_ch _ x).le)

theorem fourier_eq (u : ℝ → ℂ) (ξ : ℝ) : 𝓕 u ξ = ∫ x, ch (-ξ) x * u x := by
  rw [Real.fourier_real_eq_integral_exp_smul]
  have h (x : ℝ) : Complex.exp (((-2 * π * x * ξ : ℝ) : ℂ) * Complex.I) = ch (-ξ) x := by
    rw [ch]; congr 1; push_cast; ring
  exact integral_congr_ae (.of_forall fun x => by simp only [h, smul_eq_mul])

/-- The value of the Fourier transform at `ξ`, a continuous functional on `L¹`. -/
noncomputable def ev (ξ : ℝ) : L1 →L[ℂ] ℂ := LinearMap.mkContinuous
  { toFun := fun f => ∫ x, ch (-ξ) x * f x
    map_add' := fun f g => by
      rw [← integral_add (integrable_ch_mul ξ (integrable f)) (integrable_ch_mul ξ (integrable g))]
      refine integral_congr_ae ?_
      filter_upwards [Lp.coeFn_add f g] with x hx
      rw [hx, Pi.add_apply, mul_add]
    map_smul' := fun c f => by
      rw [RingHom.id_apply, smul_eq_mul, ← integral_const_mul]
      refine integral_congr_ae ?_
      filter_upwards [Lp.coeFn_smul c f] with x hx
      rw [hx, Pi.smul_apply, smul_eq_mul]; ring } 1 fun f => by
    rw [one_mul, L1.norm_eq_integral_norm]
    refine (norm_integral_le_integral_norm _).trans (le_of_eq ?_)
    congr 1; ext x; rw [norm_mul, norm_ch, one_mul]

theorem ev_apply (ξ : ℝ) (f : L1) : ev ξ f = ∫ x, ch (-ξ) x * f x := rfl

theorem ev_eq (ξ : ℝ) (f : L1) : ev ξ f = 𝓕 (f : ℝ → ℂ) ξ := (fourier_eq f ξ).symm

theorem ev_ae {f : L1} {u : ℝ → ℂ} (h : f =ᵐ[volume] u) (ξ : ℝ) : ev ξ f = 𝓕 u ξ := by
  rw [fourier_eq, ev_apply]
  refine integral_congr_ae ?_
  filter_upwards [h] with x hx
  rw [hx]

theorem ev_t (ξ h : ℝ) (f : L1) : ev ξ (t h f) = ch ξ h * ev ξ f := by
  have h1 : ev ξ (t h f) = ∫ x, ch (-ξ) x * f (x + h) := by
    rw [ev_apply]; refine integral_congr_ae ?_
    filter_upwards [t_ae h f] with x hx
    rw [hx]
  have h2 := integral_add_right_eq_self (μ := (volume : Measure ℝ)) (fun x => ch (-ξ) (x - h) * f x) h
  simp only [add_sub_cancel_right] at h2
  rw [h1, h2, ev_apply, ← integral_const_mul]
  refine integral_congr_ae (.of_forall fun x => ?_)
  have h3 : ch (-ξ) (x - h) = ch ξ h * ch (-ξ) x := by
    rw [ch, ch, ch, ← Complex.exp_add]; congr 1; push_cast; ring
  change ch (-ξ) (x - h) * f x = ch ξ h * (ch (-ξ) x * f x)
  rw [h3, mul_assoc]

/-- The Fourier transform is injective on `L¹`. -/
theorem eq_zero_of_ev {f : L1} (h : ∀ ξ, ev ξ f = 0) : f = 0 := by
  have h0 : (f : ℝ → ℂ) =ᵐ[volume] fun _ => 0 := by
    refine ae_eq_of_integral_contDiff_smul_eq (integrable f).locallyIntegrable locallyIntegrable_zero fun g hg hgc => ?_
    let ψ : 𝓢(ℝ, ℂ) := (hgc.comp_left (g := fun t : ℝ => (t : ℂ)) Complex.ofReal_zero).toSchwartzMap
      (Complex.ofRealCLM.contDiff.comp hg)
    have hψ (x : ℝ) : ψ x = (g x : ℂ) := rfl
    have h1 := integral_fourier_mul (𝓕⁻ ψ : 𝓢(ℝ, ℂ)).integrable (integrable f)
    rw [← SchwartzMap.fourier_coe, FourierTransform.fourier_fourierInv_eq] at h1
    have h2 : 𝓕 (f : ℝ → ℂ) = fun _ => 0 := by ext ξ; rw [← ev_eq, h]
    rw [h2] at h1
    simpa [hψ] using h1
  refine Lp.ext ?_
  filter_upwards [h0, Lp.coeFn_zero ℂ 1 (volume : Measure ℝ)] with x a b
  rw [a, b]; rfl

/-! ### Convolution -/

theorem integrable_conv (k f : L1) : Integrable fun y => k y • t (-y) f := by
  have h1 : AEStronglyMeasurable (fun y => t (-y) f) (volume : Measure ℝ) :=
    ((continuous_t f).comp continuous_neg).aestronglyMeasurable
  exact (integrable k).smul_of_top_left (memLp_top_of_bound h1 ‖f‖ (.of_forall fun y => ((t (-y)).norm_map f).le))

/-- The convolution `k * f`, as an integral of translates of `f`. -/
noncomputable def conv (k f : L1) : L1 := ∫ y, k y • t (-y) f

theorem ev_conv (ξ : ℝ) (k f : L1) : ev ξ (conv k f) = ev ξ k * ev ξ f := by
  rw [conv, ← ContinuousLinearMap.integral_comp_comm _ (integrable_conv k f), ev_apply ξ k, ← integral_mul_const]
  congr 1; ext y
  rw [map_smul, ev_t, smul_eq_mul]
  have : ch ξ (-y) = ch (-ξ) y := by rw [ch, ch]; congr 1; push_cast; ring
  rw [this]; ring

theorem norm_conv_le (k f : L1) : ‖conv k f‖ ≤ ‖k‖ * ‖f‖ := by
  refine (norm_integral_le_integral_norm _).trans (le_of_eq ?_)
  rw [L1.norm_eq_integral_norm, ← integral_mul_const]
  congr 1; ext y
  rw [norm_smul, (t (-y)).norm_map]

/-- The closed linear span of the translates of `f`. -/
noncomputable def span (f : L1) : Submodule ℂ L1 := (Submodule.span ℂ (range fun h => t h f)).topologicalClosure

theorem isClosed_span (f : L1) : IsClosed (span f : Set L1) := Submodule.isClosed_topologicalClosure _

theorem t_mem (f : L1) (h : ℝ) : t h f ∈ span f :=
  Submodule.le_topologicalClosure _ (Submodule.subset_span ⟨h, rfl⟩)

/-- The integral of a function with values in a closed subspace. -/
theorem integral_mem {M : Submodule ℂ L1} (hM : IsClosed (M : Set L1)) {u : ℝ → L1} (hu : Integrable u) (h : ∀ y, u y ∈ M) :
    ∫ y, u y ∈ M := by
  haveI : CompleteSpace M := hM.completeSpace_coe
  let u' : ℝ → M := fun y => ⟨u y, h y⟩
  have hu' : Integrable u' := by
    refine ⟨?_, hu.2⟩
    exact (Topology.IsEmbedding.subtypeVal (p := fun x => x ∈ M)).aestronglyMeasurable_comp_iff.1 hu.1
  have := M.subtypeL.integral_comp_comm hu'
  change ∫ y, u y = _ at this
  rw [this]; exact (∫ y, u' y).2

theorem conv_mem (k f : L1) : conv k f ∈ span f :=
  integral_mem (isClosed_span f) (integrable_conv k f) fun y => (span f).smul_mem _ (t_mem f _)

theorem conv_mem' {M : Submodule ℂ L1} (hM : IsClosed (M : Set L1)) {f : L1} (hf : ∀ h, t h f ∈ M) (k : L1) : conv k f ∈ M :=
  integral_mem hM (integrable_conv k f) fun _ => M.smul_mem _ (hf _)

/-! ### Kernels with prescribed Fourier transform -/

theorem integrable_dil (v : 𝓢(ℝ, ℂ)) (ξ₀ : ℝ) {ε : ℝ} (hε : 0 < ε) :
    Integrable fun x => ch ξ₀ x * (ε * v (ε * x)) := by
  have h1 : Integrable fun x => (ε : ℂ) * v (ε * x) := (v.integrable.comp_mul_left' hε.ne').const_mul _
  exact h1.bdd_mul (c := 1) (continuous_ch _).aestronglyMeasurable (.of_forall fun x => (norm_ch _ x).le)

open Classical in
/-- The function `e^{2πi ξ₀ x} ε v(ε x)`. Its Fourier transform is `v̂((ξ - ξ₀)/ε)`. -/
noncomputable def V (v : 𝓢(ℝ, ℂ)) (ξ₀ ε : ℝ) : L1 :=
  if hε : 0 < ε then (integrable_dil v ξ₀ hε).toL1 else 0

theorem V_ae (v : 𝓢(ℝ, ℂ)) (ξ₀ : ℝ) {ε : ℝ} (hε : 0 < ε) : V v ξ₀ ε =ᵐ[volume] fun x => ch ξ₀ x * (ε * v (ε * x)) := by
  rw [V, dif_pos hε]; exact Integrable.coeFn_toL1 _

theorem ev_V (v : 𝓢(ℝ, ℂ)) (ξ₀ : ℝ) {ε : ℝ} (hε : 0 < ε) (ξ : ℝ) : ev ξ (V v ξ₀ ε) = 𝓕 v ((ξ - ξ₀) / ε) := by
  rw [ev_ae (V_ae v ξ₀ hε), fourier_eq, SchwartzMap.fourier_coe, fourier_eq]
  have h1 := Measure.integral_comp_mul_left (fun x => ch (-((ξ - ξ₀) / ε)) x * v x) ε
  have h2 : ∫ x, ch (-ξ) x * (ch ξ₀ x * (ε * v (ε * x))) = ε * ∫ x, ch (-((ξ - ξ₀) / ε)) (ε * x) * v (ε * x) := by
    rw [← integral_const_mul]
    refine integral_congr_ae (.of_forall fun x => ?_)
    have h3 : ch (-((ξ - ξ₀) / ε)) (ε * x) = ch (-ξ) x * ch ξ₀ x := by
      have : (ε : ℂ) ≠ 0 := by exact_mod_cast hε.ne'
      rw [ch, ch, ch, ← Complex.exp_add]; congr 1; push_cast; field_simp; ring
    change ch (-ξ) x * (ch ξ₀ x * (ε * v (ε * x))) = ε * (ch (-((ξ - ξ₀) / ε)) (ε * x) * v (ε * x))
    rw [h3]; ring
  have : (ε : ℂ) ≠ 0 := by exact_mod_cast hε.ne'
  rw [h2, h1, abs_of_pos (inv_pos.2 hε), Complex.real_smul, ← mul_assoc]
  push_cast
  rw [mul_inv_cancel₀ this, one_mul]

/-- A Schwartz function as an element of `L¹`. -/
noncomputable def emb (v : 𝓢(ℝ, ℂ)) : L1 := v.integrable.toL1

theorem emb_ae (v : 𝓢(ℝ, ℂ)) : emb v =ᵐ[volume] v := Integrable.coeFn_toL1 _

theorem norm_eq_of_ae {f : L1} {u : ℝ → ℂ} (h : f =ᵐ[volume] u) : ‖f‖ = ∫ x, ‖u x‖ := by
  rw [L1.norm_eq_integral_norm]
  refine integral_congr_ae ?_
  filter_upwards [h] with x hx
  rw [hx]

theorem norm_t_V (v : 𝓢(ℝ, ℂ)) (ξ₀ : ℝ) {ε : ℝ} (hε : 0 < ε) (y : ℝ) :
    ‖t (-y) (V v ξ₀ ε) - ch ξ₀ (-y) • V v ξ₀ ε‖ = ‖t (ε * -y) (emb v) - emb v‖ := by
  have h1 : (t (-y) (V v ξ₀ ε) - ch ξ₀ (-y) • V v ξ₀ ε : L1) =ᵐ[volume]
      fun x => ch ξ₀ (x + -y) * (ε * (v (ε * x + ε * -y) - v (ε * x))) := by
    filter_upwards [Lp.coeFn_sub (t (-y) (V v ξ₀ ε)) (ch ξ₀ (-y) • V v ξ₀ ε), t_ae (-y) (V v ξ₀ ε), shift_ae (V_ae v ξ₀ hε) (-y),
      Lp.coeFn_smul (ch ξ₀ (-y)) (V v ξ₀ ε), V_ae v ξ₀ hε] with x a b c d e
    rw [a, Pi.sub_apply, b, c, d, Pi.smul_apply, e, ch_add, smul_eq_mul, mul_add]; ring
  have h2 : (t (ε * -y) (emb v) - emb v : L1) =ᵐ[volume] fun x => v (x + ε * -y) - v x := by
    filter_upwards [Lp.coeFn_sub (t (ε * -y) (emb v)) (emb v), t_ae (ε * -y) (emb v), shift_ae (emb_ae v) (ε * -y), emb_ae v]
      with x a b c d
    rw [a, Pi.sub_apply, b, c, d]
  rw [norm_eq_of_ae h1, norm_eq_of_ae h2]
  have h3 := Measure.integral_comp_mul_left (fun x => ‖v (x + ε * -y) - v x‖) ε
  simp only [norm_mul, norm_ch, one_mul, Complex.norm_real, Real.norm_of_nonneg hε.le]
  rw [integral_const_mul, h3, abs_of_pos (inv_pos.2 hε), smul_eq_mul, mul_inv_cancel_left₀ hε.ne']

theorem norm_t_sub_le (h : ℝ) (f : L1) : ‖t h f - f‖ ≤ 2 * ‖f‖ := by
  refine (norm_sub_le _ _).trans ?_
  rw [(t h).norm_map]; linarith

theorem tendsto_t (f : L1) : Tendsto (fun h => ‖t h f - f‖) (𝓝 0) (𝓝 0) := by
  have := ((continuous_t f).sub (continuous_const (y := f))).norm.tendsto 0
  simpa [t_zero] using this

/-- For small `ε` the convolution of `k` with the kernel `V ξ₀ ε` is close to `k̂(ξ₀) V ξ₀ ε`. -/
theorem tendsto_local (k : L1) (v : 𝓢(ℝ, ℂ)) (ξ₀ : ℝ) :
    Tendsto (fun ε => ‖conv k (V v ξ₀ ε) - ev ξ₀ k • V v ξ₀ ε‖) (𝓝[>] 0) (𝓝 0) := by
  have h1 : Tendsto (fun ε : ℝ => ∫ y, ‖k y‖ * ‖t (ε * -y) (emb v) - emb v‖) (𝓝[>] 0) (𝓝 (∫ _ : ℝ, 0)) := by
    refine tendsto_integral_filter_of_dominated_convergence (fun y => ‖k y‖ * (2 * ‖emb v‖)) (.of_forall fun ε => ?_)
      (.of_forall fun ε => .of_forall fun y => ?_) ((integrable k).norm.mul_const _) (.of_forall fun y => ?_)
    · have : Continuous fun y : ℝ => ‖t (ε * -y) (emb v) - emb v‖ :=
        (((continuous_t (emb v)).comp (by fun_prop : Continuous fun y : ℝ => ε * -y)).sub continuous_const).norm
      exact (integrable k).aestronglyMeasurable.norm.mul this.aestronglyMeasurable
    · rw [norm_mul, norm_norm, norm_norm]
      exact mul_le_mul_of_nonneg_left (norm_t_sub_le _ _) (norm_nonneg _)
    · have h2 : Tendsto (fun ε : ℝ => ε * -y) (𝓝[>] 0) (𝓝 0) := by
        have : Continuous fun ε : ℝ => ε * -y := by fun_prop
        have := (this.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
        rwa [zero_mul] at this
      have := ((tendsto_t (emb v)).comp h2).const_mul ‖k y‖
      rwa [mul_zero] at this
  rw [integral_zero] at h1
  refine squeeze_zero' (.of_forall fun _ => norm_nonneg _) ?_ h1
  filter_upwards [self_mem_nhdsWithin] with ε hε
  have hε' : 0 < ε := hε
  have i2 : Integrable fun y => (ch (-ξ₀) y * k y) • V v ξ₀ ε := (integrable_ch_mul ξ₀ (integrable k)).smul_const _
  have e1 : conv k (V v ξ₀ ε) - ev ξ₀ k • V v ξ₀ ε = ∫ y, k y • (t (-y) (V v ξ₀ ε) - ch ξ₀ (-y) • V v ξ₀ ε) := by
    rw [conv, ev_apply, ← integral_smul_const, ← integral_sub (integrable_conv k _) i2]
    refine integral_congr_ae (.of_forall fun y => ?_)
    have h3 : ch ξ₀ (-y) = ch (-ξ₀) y := by rw [ch, ch]; congr 1; push_cast; ring
    change k y • t (-y) (V v ξ₀ ε) - (ch (-ξ₀) y * k y) • V v ξ₀ ε = k y • (t (-y) (V v ξ₀ ε) - ch ξ₀ (-y) • V v ξ₀ ε)
    rw [h3, smul_sub, smul_smul, mul_comm (k y)]
  rw [e1]
  refine (norm_integral_le_integral_norm _).trans (le_of_eq ?_)
  refine integral_congr_ae (.of_forall fun y => ?_)
  change ‖k y • (t (-y) (V v ξ₀ ε) - ch ξ₀ (-y) • V v ξ₀ ε)‖ = ‖k y‖ * ‖t (ε * -y) (emb v) - emb v‖
  rw [norm_smul, norm_t_V v ξ₀ hε']

/-- The kernels `V 0 R`, `R → ∞`, form an approximate identity. -/
theorem tendsto_global (h : L1) (v : 𝓢(ℝ, ℂ)) (hv : 𝓕 v 0 = 1) :
    Tendsto (fun R => ‖conv (V v 0 R) h - h‖) atTop (𝓝 0) := by
  have h1 : Tendsto (fun R : ℝ => ∫ y, ‖v y‖ * ‖t (-(R⁻¹ * y)) h - h‖) atTop (𝓝 (∫ _ : ℝ, 0)) := by
    refine tendsto_integral_filter_of_dominated_convergence (fun y => ‖v y‖ * (2 * ‖h‖)) (.of_forall fun ε => ?_)
      (.of_forall fun ε => .of_forall fun y => ?_) (v.integrable.norm.mul_const _) (.of_forall fun y => ?_)
    · have : Continuous fun y : ℝ => ‖t (-(ε⁻¹ * y)) h - h‖ :=
        (((continuous_t h).comp (by fun_prop : Continuous fun y : ℝ => -(ε⁻¹ * y))).sub continuous_const).norm
      exact (v.continuous.norm.mul this).aestronglyMeasurable
    · rw [norm_mul, norm_norm, norm_norm]
      exact mul_le_mul_of_nonneg_left (norm_t_sub_le _ _) (norm_nonneg _)
    · have h2 : Tendsto (fun R : ℝ => -(R⁻¹ * y)) atTop (𝓝 0) := by
        have := (tendsto_inv_atTop_zero (𝕜 := ℝ)).mul_const y |>.neg
        simpa using this
      have := ((tendsto_t h).comp h2).const_mul ‖v y‖
      rwa [mul_zero] at this
  rw [integral_zero] at h1
  refine squeeze_zero' (.of_forall fun _ => norm_nonneg _) ?_ h1
  filter_upwards [eventually_gt_atTop 0] with R hR
  have hone : ∫ y, V v 0 R y = 1 := by
    have h2 := ev_V v 0 hR 0
    rw [sub_zero, zero_div, hv, ev_apply] at h2
    rw [← h2]; refine integral_congr_ae (.of_forall fun y => ?_)
    simp [ch]
  have i2 : Integrable fun y => V v 0 R y • h := (integrable _).smul_const _
  have e1 : conv (V v 0 R) h - h = ∫ y, V v 0 R y • (t (-y) h - h) := by
    have e2 : h = ∫ y, V v 0 R y • h := by rw [integral_smul_const, hone, one_smul]
    have e3 : conv (V v 0 R) h - h = (∫ y, V v 0 R y • t (-y) h) - ∫ y, V v 0 R y • h := by rw [← e2]; rfl
    rw [e3]
    refine (integral_sub (integrable_conv _ h) i2).symm.trans ?_
    refine integral_congr_ae (.of_forall fun y => ?_)
    exact (smul_sub _ _ _).symm
  rw [e1]
  refine (norm_integral_le_integral_norm _).trans (le_of_eq ?_)
  have h3 := Measure.integral_comp_mul_left (fun x => ‖v x‖ * ‖t (-(R⁻¹ * x)) h - h‖) R
  rw [abs_of_pos (inv_pos.2 hR), smul_eq_mul] at h3
  have h4 : ∫ y, ‖v y‖ * ‖t (-(R⁻¹ * y)) h - h‖ = ∫ x, R * (‖v (R * x)‖ * ‖t (-(R⁻¹ * (R * x))) h - h‖) := by
    rw [integral_const_mul, h3, mul_inv_cancel_left₀ hR.ne']
  rw [h4]
  refine integral_congr_ae ?_
  filter_upwards [V_ae v 0 hR] with y hy
  rw [hy, inv_mul_cancel_left₀ hR.ne', norm_smul, norm_mul, norm_ch, one_mul, norm_mul, Complex.norm_real, Real.norm_of_nonneg hR.le,
    mul_assoc]

/-- There is a Schwartz function whose Fourier transform is `1` on `[-1, 1]` and vanishes outside of `(-2, 2)`. -/
theorem exists_bump : ∃ v : 𝓢(ℝ, ℂ), (∀ ξ, |ξ| ≤ 1 → 𝓕 v ξ = 1) ∧ ∀ ξ, 2 ≤ |ξ| → 𝓕 v ξ = 0 := by
  let β : ContDiffBump (0 : ℝ) := ⟨1, 2, one_pos, one_lt_two⟩
  let B : 𝓢(ℝ, ℂ) := (β.hasCompactSupport.comp_left (g := fun t : ℝ => (t : ℂ)) Complex.ofReal_zero).toSchwartzMap
    (Complex.ofRealCLM.contDiff.comp β.contDiff)
  have hB (x : ℝ) : B x = (β x : ℂ) := rfl
  refine ⟨𝓕⁻ B, fun ξ hξ => ?_, fun ξ hξ => ?_⟩
  · rw [FourierTransform.fourier_fourierInv_eq, hB, β.one_of_mem_closedBall (by simpa using hξ), Complex.ofReal_one]
  · rw [FourierTransform.fourier_fourierInv_eq, hB, β.zero_of_le_dist (by simpa using hξ), Complex.ofReal_zero]

/-! ### The theorem for `L¹` -/

/-- Near a point where the Fourier transform of `f` does not vanish: functions with Fourier transform supported near the point belong to
the closed span of the translates of `f`. -/
theorem local_mem {f : L1} {ξ₀ : ℝ} (hf : ev ξ₀ f ≠ 0) :
    ∃ ε > 0, ∀ h : L1, (∀ ξ, ε < |ξ - ξ₀| → ev ξ h = 0) → h ∈ span f := by
  obtain ⟨v, hv1, -⟩ := exists_bump
  set c := ev ξ₀ f with hc
  have h1 : Tendsto (fun ε => ‖c⁻¹‖ * ‖conv f (V v ξ₀ ε) - c • V v ξ₀ ε‖) (𝓝[>] 0) (𝓝 0) := by
    simpa using (tendsto_local f v ξ₀).const_mul ‖c⁻¹‖
  obtain ⟨ε, hε1, hε⟩ := ((h1.eventually (gt_mem_nhds (show (0 : ℝ) < 1 / 2 by norm_num))).and self_mem_nhdsWithin).exists
  have hε0 : 0 < ε := hε
  refine ⟨ε, hε0, ?_⟩
  set W := V v ξ₀ ε
  set g : L1 := W - c⁻¹ • conv f W with hg
  have hgn : ‖g‖ ≤ 1 / 2 := by
    have : g = -(c⁻¹ • (conv f W - c • W)) := by
      rw [hg, smul_sub, smul_smul, inv_mul_cancel₀ hf, one_smul, neg_sub]
    rw [this, norm_neg, norm_smul]; exact hε1.le
  have key (n : ℕ) : ∀ h : L1, (∀ ξ, ε < |ξ - ξ₀| → ev ξ h = 0) → ∃ i ∈ span f, ‖h - i‖ ≤ (1 / 2) ^ n * ‖h‖ := by
    induction n with
    | zero => exact fun h _ => ⟨0, (span f).zero_mem, by simp⟩
    | succ n ih =>
      intro h hh
      obtain ⟨i, hi, hin⟩ := ih (conv g h) fun ξ hξ => by rw [ev_conv, hh ξ hξ, mul_zero]
      have e1 : h - conv g h = c⁻¹ • conv h f := by
        rw [← sub_eq_zero]
        refine eq_zero_of_ev fun ξ => ?_
        rw [map_sub, map_sub, map_smul, ev_conv, ev_conv, hg, map_sub, map_smul, ev_conv, smul_eq_mul, smul_eq_mul]
        by_cases hξ : ε < |ξ - ξ₀|
        · rw [hh ξ hξ]; ring
        · have : ev ξ W = 1 := by
            rw [ev_V v ξ₀ hε0]; refine hv1 _ ?_
            rw [abs_div, abs_of_pos hε0, div_le_one hε0]; exact not_lt.1 hξ
          rw [this]; ring
      refine ⟨i + (h - conv g h), (span f).add_mem hi ?_, ?_⟩
      · rw [e1]; exact (span f).smul_mem _ (conv_mem h f)
      · have : h - (i + (h - conv g h)) = conv g h - i := by abel
        rw [this]
        refine hin.trans ?_
        have := (norm_conv_le g h).trans (mul_le_mul_of_nonneg_right hgn (norm_nonneg _))
        calc _ ≤ (1 / 2 : ℝ) ^ n * (1 / 2 * ‖h‖) := by gcongr
          _ = _ := by ring
  intro h hh
  choose i hi hin using fun n => key n h hh
  refine (isClosed_span f).mem_of_tendsto (b := atTop) (f := i) ?_ (.of_forall hi)
  refine tendsto_iff_norm_sub_tendsto_zero.2 (squeeze_zero (fun _ => norm_nonneg _) (fun n => (norm_sub_rev _ _).trans_le (hin n)) ?_)
  simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one (show (0 : ℝ) ≤ 1 / 2 by norm_num) (by norm_num)).mul_const ‖h‖

/-- Functions whose Fourier transform has compact support belong to the closed span of the translates. -/
theorem compact_mem {f : L1} (hf : ∀ ξ, ev ξ f ≠ 0) {K : Set ℝ} (hK : IsCompact K) :
    ∀ h : L1, ∃ h' : L1, h - h' ∈ span f ∧ (∀ ξ ∈ K, ev ξ h' = 0) ∧ ∀ ξ, ev ξ h = 0 → ev ξ h' = 0 := by
  refine hK.induction_on (p := fun S => ∀ h : L1, ∃ h' : L1, h - h' ∈ span f ∧ (∀ ξ ∈ S, ev ξ h' = 0) ∧
    ∀ ξ, ev ξ h = 0 → ev ξ h' = 0) ?_ ?_ ?_ ?_
  · exact fun h => ⟨h, by rw [sub_self]; exact (span f).zero_mem, by simp, fun _ h => h⟩
  · intro S T hST hT h
    obtain ⟨h', a, b, c⟩ := hT h
    exact ⟨h', a, fun ξ hξ => b ξ (hST hξ), c⟩
  · intro S T hS hT h
    obtain ⟨h₁, a, b, c⟩ := hS h
    obtain ⟨h₂, a', b', c'⟩ := hT h₁
    refine ⟨h₂, ?_, fun ξ hξ => hξ.elim (fun h => c' ξ (b ξ h)) (b' ξ), fun ξ h => c' ξ (c ξ h)⟩
    have := (span f).add_mem a a'
    rwa [sub_add_sub_cancel] at this
  · intro ξ₀ _
    obtain ⟨ε, hε, hloc⟩ := local_mem (hf ξ₀)
    obtain ⟨v, hv1, hv2⟩ := exists_bump
    refine ⟨Metric.closedBall ξ₀ (ε / 2), mem_nhdsWithin_of_mem_nhds (Metric.closedBall_mem_nhds _ (by positivity)), fun h => ?_⟩
    have h0 : 0 < ε / 2 := by positivity
    refine ⟨h - conv (V v ξ₀ (ε / 2)) h, ?_, fun ξ hξ => ?_, fun ξ hξ => ?_⟩
    · rw [sub_sub_cancel]
      refine hloc _ fun ξ hξ => ?_
      rw [ev_conv, ev_V v ξ₀ h0, hv2, zero_mul]
      rw [abs_div, abs_of_pos h0, le_div_iff₀ h0]; linarith
    · rw [map_sub, ev_conv, ev_V v ξ₀ h0, hv1, one_mul, sub_self]
      rw [abs_div, abs_of_pos h0, div_le_one h0]
      simpa [Real.dist_eq] using hξ
    · rw [map_sub, ev_conv, hξ, mul_zero, sub_self]

/-- Q3527279, **Wiener's tauberian theorem** in `L¹`: the linear combinations of the translates of `f ∈ L¹(ℝ)` are dense in `L¹(ℝ)` if and
only if the Fourier transform of `f` has no real zeros. -/
theorem wiener_L1 (f : L1) :
    (Submodule.span ℂ (range fun h => t h f)).topologicalClosure = ⊤ ↔ ∀ ξ : ℝ, 𝓕 (f : ℝ → ℂ) ξ ≠ 0 := by
  constructor
  · intro h ξ hξ
    obtain ⟨v, hv1, -⟩ := exists_bump
    have h1 : V v ξ 1 ∈ span f := by change _ ∈ (Submodule.span ℂ (range fun h => t h f)).topologicalClosure; rw [h]; trivial
    have h2 : span f ≤ (ev ξ).toLinearMap.ker := by
      refine Submodule.topologicalClosure_minimal _ (Submodule.span_le.2 ?_) (ev ξ).isClosed_ker
      rintro _ ⟨s, rfl⟩
      change ev ξ (t s f) = 0
      rw [ev_t, ev_eq, hξ, mul_zero]
    have h3 : ev ξ (V v ξ 1) = 0 := h2 h1
    rw [ev_V v ξ one_pos, sub_self, zero_div, hv1 0 (by simp)] at h3
    exact one_ne_zero h3
  · intro hf
    have hf' : ∀ ξ, ev ξ f ≠ 0 := fun ξ => by rw [ev_eq]; exact hf ξ
    obtain ⟨v, hv1, hv2⟩ := exists_bump
    refine (Submodule.eq_top_iff').2 fun h => ?_
    change h ∈ (span f : Set L1)
    refine (isClosed_span f).mem_of_tendsto (b := atTop) (f := fun R => conv (V v 0 R) h)
      (tendsto_iff_norm_sub_tendsto_zero.2 (tendsto_global h v (hv1 0 (by simp)))) ?_
    filter_upwards [eventually_gt_atTop 0] with R hR
    obtain ⟨h', a, b, c⟩ := compact_mem hf' (isCompact_Icc (a := -(2 * R)) (b := 2 * R)) (conv (V v 0 R) h)
    have h0 : h' = 0 := eq_zero_of_ev fun ξ => by
      by_cases hξ : ξ ∈ Icc (-(2 * R)) (2 * R)
      · exact b ξ hξ
      · refine c ξ ?_
        rw [ev_conv, ev_V v 0 hR, hv2, zero_mul]
        rw [sub_zero, abs_div, abs_of_pos hR, le_div_iff₀ hR]
        rw [mem_Icc, ← abs_le, not_le] at hξ; exact hξ.le
    rw [h0, sub_zero] at a; exact a

/-- The tauberian form of Wiener's theorem: let `f ∈ L¹(ℝ)` have a Fourier transform without real zeros and let `h` be a bounded
measurable function with `(f * h)(x) → A ∫ f` as `x → ∞`. Then `(g * h)(x) → A ∫ g` for every `g ∈ L¹(ℝ)`. -/
theorem wiener_tauberian {f : L1} (hf : ∀ ξ : ℝ, 𝓕 (f : ℝ → ℂ) ξ ≠ 0) {h : ℝ → ℂ} (hm : AEStronglyMeasurable h volume) {C : ℝ}
    (hC : ∀ x, ‖h x‖ ≤ C) {A : ℂ} (hA : Tendsto (fun x => ∫ y, f y * h (x - y)) atTop (𝓝 (A * ∫ y, f y))) (g : L1) :
    Tendsto (fun x => ∫ y, g y * h (x - y)) atTop (𝓝 (A * ∫ y, g y)) := by
  have hC0 : 0 ≤ C := (norm_nonneg _).trans (hC 0)
  have hi (g : L1) (x : ℝ) : Integrable fun y => g y * h (x - y) := by
    have h1 : AEStronglyMeasurable (fun y => h (x - y)) volume :=
      hm.comp_quasiMeasurePreserving (quasiMeasurePreserving_sub_left volume x)
    simpa only [mul_comm] using (integrable g).bdd_mul (c := C) h1 (.of_forall fun y => hC _)
  have hadd (g k : L1) (x : ℝ) : ∫ y, (g + k : L1) y * h (x - y) = (∫ y, g y * h (x - y)) + ∫ y, k y * h (x - y) := by
    rw [← integral_add (hi g x) (hi k x)]
    refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_add g k] with y hy
    rw [hy, Pi.add_apply, add_mul]
  have hadd' (g k : L1) : ∫ y, (g + k : L1) y = (∫ y, g y) + ∫ y, k y := by
    rw [← integral_add (integrable g) (integrable k)]
    exact integral_congr_ae (Lp.coeFn_add g k)
  have hsmul (c : ℂ) (k : L1) (x : ℝ) : ∫ y, (c • k : L1) y * h (x - y) = c * ∫ y, k y * h (x - y) := by
    rw [← integral_const_mul]
    refine integral_congr_ae ?_
    filter_upwards [Lp.coeFn_smul c k] with y hy
    rw [hy, Pi.smul_apply, smul_eq_mul, mul_assoc]
  have hsmul' (c : ℂ) (k : L1) : ∫ y, (c • k : L1) y = c * ∫ y, k y := by
    rw [← integral_const_mul]
    exact integral_congr_ae (Lp.coeFn_smul c k)
  have hb (g : L1) (x : ℝ) : ‖∫ y, g y * h (x - y)‖ ≤ C * ‖g‖ := by
    refine (norm_integral_le_of_norm_le ((integrable g).norm.mul_const C) (.of_forall fun y => ?_)).trans (le_of_eq ?_)
    · rw [norm_mul]; exact mul_le_mul_of_nonneg_left (hC _) (norm_nonneg _)
    · rw [integral_mul_const, L1.norm_eq_integral_norm, mul_comm]
  have hb' (g : L1) : ‖∫ y, g y‖ ≤ ‖g‖ := by
    rw [L1.norm_eq_integral_norm]; exact norm_integral_le_integral_norm _
  let M : Submodule ℂ L1 :=
    { carrier := {g | Tendsto (fun x => ∫ y, g y * h (x - y)) atTop (𝓝 (A * ∫ y, g y))}
      zero_mem' := by
        have h1 (x : ℝ) : ∫ y, (0 : L1) y * h (x - y) = 0 := by have := hsmul 0 0 x; rwa [zero_smul, zero_mul] at this
        have h2 : ∫ y, (0 : L1) y = 0 := by have := hsmul' 0 0; rwa [zero_smul, zero_mul] at this
        simp only [mem_ofPred_eq, h1, h2, mul_zero]; exact tendsto_const_nhds
      add_mem' := fun {g k} hg hk => by
        simp only [mem_ofPred_eq, hadd, hadd', mul_add] at hg hk ⊢; exact hg.add hk
      smul_mem' := fun c g hg => by
        simp only [mem_ofPred_eq, hsmul, hsmul', mul_left_comm A c] at hg ⊢; exact hg.const_mul c }
  have hM : IsClosed (M : Set L1) := by
    refine isClosed_of_closure_subset fun g hg => ?_
    change Tendsto _ _ _
    rw [Metric.tendsto_nhds]
    intro ε hε
    obtain ⟨k, hk, hgk⟩ := Metric.mem_closure_iff.1 hg (ε / (2 * (C + ‖A‖ + 1))) (by positivity)
    have hk' : Tendsto (fun x => ∫ y, k y * h (x - y)) atTop (𝓝 (A * ∫ y, k y)) := hk
    filter_upwards [Metric.tendsto_nhds.1 hk' (ε / 2) (by positivity)] with x hx
    have e1 : g = (g - k) + k := by abel
    rw [dist_eq_norm] at hx hgk ⊢
    have e2 : (∫ y, g y * h (x - y)) - A * ∫ y, g y = (∫ y, (g - k : L1) y * h (x - y)) - A * (∫ y, (g - k : L1) y) +
        ((∫ y, k y * h (x - y)) - A * ∫ y, k y) := by
      conv_lhs => rw [e1, hadd, hadd']
      ring
    rw [lt_div_iff₀ (by positivity)] at hgk
    calc _ ≤ ‖∫ y, (g - k : L1) y * h (x - y)‖ + ‖A * ∫ y, (g - k : L1) y‖ + ‖(∫ y, k y * h (x - y)) - A * ∫ y, k y‖ := by
          rw [e2]; exact (norm_add_le _ _).trans (add_le_add_left (norm_sub_le _ _) _)
      _ ≤ C * ‖g - k‖ + ‖A‖ * ‖g - k‖ + ‖(∫ y, k y * h (x - y)) - A * ∫ y, k y‖ := by
          rw [norm_mul]; gcongr
          · exact hb _ x
          · exact hb' _
      _ < ε := by nlinarith [norm_nonneg (g - k)]
  have hfM (s : ℝ) : t s f ∈ M := by
    change Tendsto _ _ _
    have h1 (x : ℝ) : ∫ y, t s f y * h (x - y) = ∫ y, f y * h (x + s - y) := by
      rw [← integral_add_right_eq_self (fun y => f y * h (x + s - y)) s]
      refine integral_congr_ae ?_
      filter_upwards [t_ae s f] with y hy
      rw [hy, add_sub_add_right_eq_sub]
    have h2 : ∫ y, t s f y = ∫ y, f y := by
      rw [← integral_add_right_eq_self (fun y => f y) s]; exact integral_congr_ae (t_ae s f)
    simp only [h1, h2]
    exact hA.comp (tendsto_atTop_add_const_right _ s tendsto_id)
  have h0 : Submodule.span ℂ (range fun h => t h f) ≤ M := Submodule.span_le.2 (range_subset_iff.2 hfM)
  have h1 := Submodule.topologicalClosure_minimal _ h0 hM
  rw [(wiener_L1 f).2 hf] at h1
  exact h1 (Submodule.mem_top (x := g))

/-! ### The theorem for `L²` -/

/-- Wiener's theorem in `L²`: the linear combinations of the translates of `f ∈ L²(ℝ)` are dense in `L²(ℝ)` if and only if the real zeros of
the Fourier transform of `f` form a null set. -/
theorem wiener_L2 (f : H) :
    (Submodule.span ℂ (range fun h => tr h f)).topologicalClosure = ⊤ ↔ volume {ξ : ℝ | (𝓕 f : H) ξ = 0} = 0 := by
  have hint (g : H) (h : ℝ) : ⟪tr h f, g⟫_ℂ = ∫ x, ch (-x) h * (starRingEnd ℂ ((𝓕 f : H) x) * (𝓕 g : H) x) := by
    rw [← Lp.inner_fourier_eq, fourier_tr, inner_ae (mo_ae h (𝓕 f)) (EventuallyEq.refl _ _)]
    refine integral_congr_ae (.of_forall fun x => ?_)
    have h1 : starRingEnd ℂ (ch h x) = ch (-x) h := by
      rw [ch, ch, ← Complex.exp_conj]; congr 1; simp [Complex.conj_ofNat]; ring
    change starRingEnd ℂ (ch h x * (𝓕 f : H) x) * (𝓕 g : H) x = _
    rw [map_mul, h1, mul_assoc]
  rw [Submodule.topologicalClosure_eq_top_iff, Submodule.eq_bot_iff]
  constructor
  · intro horth
    by_contra hne
    have hms : NullMeasurableSet {ξ : ℝ | (𝓕 f : H) ξ = 0} volume :=
      (Lp.aestronglyMeasurable (𝓕 f : H)).nullMeasurableSet_eq_fun aestronglyMeasurable_const
    obtain ⟨S, hS, hSm, hSe⟩ := hms.exists_measurable_subset_ae_eq
    have hS0 : 0 < volume S := by rw [measure_congr hSe]; exact pos_iff_ne_zero.2 hne
    obtain ⟨T, hT, hTS, hT0, hTf⟩ := Measure.exists_subset_measure_lt_top hSm hS0
    let g : H := 𝓕⁻ (indicatorConstLp 2 hT hTf.ne (1 : ℂ))
    have hg : 𝓕 g = indicatorConstLp 2 hT hTf.ne (1 : ℂ) := FourierTransform.fourier_fourierInv_eq _
    have h1 : g = 0 := by
      refine horth g ((Submodule.mem_orthogonal _ _).2 fun u hu => ?_)
      refine Submodule.span_induction (p := fun u _ => ⟪u, g⟫_ℂ = 0) ?_ (inner_zero_left _) (fun a b _ _ ha hb => by
        rw [inner_add_left, ha, hb, add_zero]) (fun c a _ ha => by rw [inner_smul_left, ha, mul_zero]) hu
      rintro _ ⟨s, rfl⟩
      rw [hint]
      refine integral_eq_zero_of_ae ?_
      rw [hg]
      filter_upwards [indicatorConstLp_coeFn (p := 2) (hs := hT) (hμs := hTf.ne) (c := (1 : ℂ))] with x hx
      rw [hx]
      by_cases hxT : x ∈ T
      · have : (𝓕 f : H) x = 0 := hS (hTS hxT)
        rw [this]; simp
      · simp [hxT]
    have h2 : ‖𝓕 g‖ = 0 := by rw [Lp.norm_fourier_eq, h1, norm_zero]
    rw [hg, norm_indicatorConstLp (by norm_num) (by norm_num), norm_one, one_mul,
      Real.rpow_eq_zero measureReal_nonneg (by norm_num), measureReal_eq_zero_iff hTf.ne] at h2
    exact hT0.ne' h2
  · intro hnull g hg
    have h1 : ∀ h, ⟪tr h f, g⟫_ℂ = 0 := fun h => (Submodule.mem_orthogonal _ _).1 hg _ (Submodule.subset_span ⟨h, rfl⟩)
    have hi : Integrable fun x => starRingEnd ℂ ((𝓕 f : H) x) * (𝓕 g : H) x := by
      simpa only [RCLike.inner_apply, mul_comm] using L2.integrable_inner (𝕜 := ℂ) (𝓕 f : H) (𝓕 g : H)
    have h2 : hi.toL1 = 0 := eq_zero_of_ev fun ξ => by
      rw [ev_ae (Integrable.coeFn_toL1 hi), fourier_eq, ← h1 ξ, hint]
      refine integral_congr_ae (.of_forall fun x => ?_)
      have h3 : ch (-ξ) x = ch (-x) ξ := by rw [ch, ch]; congr 1; push_cast; ring
      simp only [h3]
    have h4 : 𝓕 g = 0 := by
      refine Lp.ext ?_
      have h5 := Integrable.coeFn_toL1 hi
      rw [h2] at h5
      filter_upwards [h5, Lp.coeFn_zero ℂ 1 (volume : Measure ℝ), Lp.coeFn_zero ℂ 2 (volume : Measure ℝ),
        measure_eq_zero_iff_ae_notMem.1 hnull] with x a b c d
      rw [b] at a
      rw [c]
      rcases mul_eq_zero.1 a.symm with h | h
      · exact absurd ((map_eq_zero _).1 h) d
      · exact h
    have h6 : ‖g‖ = 0 := by rw [← Lp.norm_fourier_eq, h4, norm_zero]
    exact norm_eq_zero.1 h6

end Thousand.Wiener
