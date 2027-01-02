import Undergrad.ODELiouville
import Mathlib.Analysis.Calculus.ParametricIntegral
import Mathlib.Analysis.Calculus.FDeriv.Symmetric
import Mathlib.MeasureTheory.Function.Jacobian

/-! # The Reynolds transport theorem -/

set_option autoImplicit false

open MeasureTheory Set Filter Topology Metric Module

namespace Thousand.Reynolds

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [FiniteDimensional ℝ E]

/-- The divergence of a vector field is the trace of its derivative. -/
noncomputable def divergence (w : E → E) (y : E) : ℝ := LinearMap.trace ℝ E (fderiv ℝ w y : E →ₗ[ℝ] E)

/-- The derivative of `φ (t, x)` with respect to `x` (the deformation gradient). -/
noncomputable def gradient (φ : ℝ × E → E) (p : ℝ × E) : E →L[ℝ] E :=
  (fderiv ℝ φ p).comp (ContinuousLinearMap.inr ℝ ℝ E)

theorem contDiff_det : ContDiff ℝ 1 fun A : E →L[ℝ] E => A.det := by
  let b := finBasis ℝ E
  have : (fun A : E →L[ℝ] E => A.det) = fun A => ∑ σ : Equiv.Perm (Fin (finrank ℝ E)),
      (Equiv.Perm.sign σ : ℝ) * ∏ i, b.repr (A (b i)) (σ i) := by
    ext A
    rw [ContinuousLinearMap.det, ← LinearMap.det_toMatrix b, Matrix.det_apply']
    simp [LinearMap.toMatrix_apply]
  rw [this]
  refine ContDiff.sum fun σ _ => contDiff_const.mul (contDiff_prod fun i _ => ?_)
  let c : E →L[ℝ] ℝ := LinearMap.toContinuousLinearMap (b.coord (σ i))
  exact c.contDiff.comp (contDiff_id.clm_apply contDiff_const)

/-- Jacobi's formula: if `A' = B A` then `(det A)' = tr B det A`. -/
theorem hasDerivAt_det {A : ℝ → E →L[ℝ] E} {B : E →L[ℝ] E} {t : ℝ} (h : HasDerivAt A (B.comp (A t)) t) :
    HasDerivAt (fun s => (A s).det) (LinearMap.trace ℝ E (B : E →ₗ[ℝ] E) * (A t).det) t := by
  let b := finBasis ℝ E
  have key := Undergrad.ODE.hasDerivAt_wronskian (A := LinearMap.toMatrix b b (B : E →ₗ[ℝ] E))
    (W := fun s => LinearMap.toMatrix b b (A s : E →ₗ[ℝ] E)) (t := t) fun i j => by
      rw [← LinearMap.toMatrix_comp]
      simp only [LinearMap.toMatrix_apply]
      let c : E →L[ℝ] ℝ := LinearMap.toContinuousLinearMap (b.coord i)
      have := c.hasFDerivAt.comp_hasDerivAt t (h.clm_apply (hasDerivAt_const t (b j)))
      simpa [c, Function.comp_def] using this
  rw [LinearMap.trace_eq_matrix_trace ℝ b]
  simpa [ContinuousLinearMap.det] using key

section
variable {φ : ℝ × E → E} {v : ℝ × E → E} {f : ℝ × E → ℝ} {D W : Set (ℝ × E)}

/-- The deformation gradient satisfies `∂F/∂t = (∇v) F`. -/
theorem hasDerivAt_gradient (hD : IsOpen D) (hφ : ContDiffOn ℝ 2 φ D) (hW : IsOpen W) (hv : ContDiffOn ℝ 1 v W)
    (hDW : ∀ p ∈ D, (p.1, φ p) ∈ W) (hφv : ∀ p ∈ D, HasDerivAt (fun s => φ (s, p.2)) (v (p.1, φ p)) p.1) {p : ℝ × E} (hp : p ∈ D) :
    HasDerivAt (fun s => gradient φ (s, p.2)) ((fderiv ℝ (fun y => v (p.1, y)) (φ p)).comp (gradient φ p)) p.1 := by
  have hφp := hφ.contDiffAt (hD.mem_nhds hp)
  have h1 : ContDiffAt ℝ 1 (fderiv ℝ φ) p := hφp.fderiv_right (by norm_num)
  have h2 := (h1.differentiableAt one_ne_zero).hasFDerivAt
  have hl : HasDerivAt (fun s : ℝ => (s, p.2)) ((1 : ℝ), (0 : E)) p.1 := (hasDerivAt_id _).prodMk (hasDerivAt_const _ _)
  have h3 : HasDerivAt (fun s => fderiv ℝ φ (s, p.2)) (fderiv ℝ (fderiv ℝ φ) p (1, 0)) p.1 :=
    HasFDerivAt.comp_hasDerivAt (f := fun s : ℝ => (s, p.2)) p.1 h2 hl
  have h4 : HasDerivAt (fun s => gradient φ (s, p.2))
      ((fderiv ℝ (fderiv ℝ φ) p (1, 0)).comp (ContinuousLinearMap.inr ℝ ℝ E)) p.1 :=
    (((ContinuousLinearMap.compL ℝ E (ℝ × E) E).flip (ContinuousLinearMap.inr ℝ ℝ E)).hasFDerivAt.comp_hasDerivAt p.1 h3)
  refine h4.congr_deriv ?_
  ext w
  have hs := (hφp.isSymmSndFDerivAt (by simp)).eq (1, 0) (0, w)
  simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.inr_apply]
  rw [hs]
  -- the time derivative of `φ` is `v ∘ φ` near `p`
  have h5 : (fun q => fderiv ℝ φ q (1, 0)) =ᶠ[𝓝 p] fun q => v (q.1, φ q) := by
    filter_upwards [hD.mem_nhds hp] with q hq
    have hl : HasDerivAt (fun s : ℝ => (s, q.2)) ((1 : ℝ), (0 : E)) q.1 := (hasDerivAt_id _).prodMk (hasDerivAt_const _ _)
    have := HasFDerivAt.comp_hasDerivAt (f := fun s : ℝ => (s, q.2)) q.1
      (((hφ.contDiffAt (hD.mem_nhds hq)).differentiableAt two_ne_zero).hasFDerivAt) hl
    exact this.unique (hφv q hq)
  have h6 := h2.clm_apply (hasFDerivAt_const ((1 : ℝ), (0 : E)) p)
  have h7 := ((hv.contDiffAt (hW.mem_nhds (hDW p hp))).differentiableAt one_ne_zero).hasFDerivAt
  have h8 := h7.comp p (hasFDerivAt_fst.prodMk (hφp.differentiableAt two_ne_zero).hasFDerivAt)
  have h9 := (h6.congr_of_eventuallyEq h5.symm).unique h8
  have h10 := congrArg (fun L => L ((0 : ℝ), w)) h9
  have h11 : HasFDerivAt (fun y => v (p.1, y)) ((fderiv ℝ v (p.1, φ p)).comp (ContinuousLinearMap.inr ℝ ℝ E)) (φ p) :=
    HasFDerivAt.comp (f := fun y => (p.1, y)) (φ p) h7 (hasFDerivAt_prodMk_right p.1 (φ p))
  rw [h11.fderiv]
  simpa [gradient] using h10

theorem time_deriv (hW : IsOpen W) (hf : ContDiffOn ℝ 1 f W) {t : ℝ} {y : E} (hy : (t, y) ∈ W) :
    HasDerivAt (fun s => f (s, y)) (fderiv ℝ f (t, y) (1, 0)) t :=
    HasFDerivAt.comp_hasDerivAt (f := fun s : ℝ => (s, y)) t
      (((hf.contDiffAt (hW.mem_nhds hy)).differentiableAt one_ne_zero).hasFDerivAt) ((hasDerivAt_id _).prodMk (hasDerivAt_const _ _))

theorem space_deriv {V : Type*} [NormedAddCommGroup V] [NormedSpace ℝ V] {f : ℝ × E → V} (hW : IsOpen W) (hf : ContDiffOn ℝ 1 f W) {t : ℝ} {y : E} (hy : (t, y) ∈ W) :
    HasFDerivAt (fun y => f (t, y)) ((fderiv ℝ f (t, y)).comp (ContinuousLinearMap.inr ℝ ℝ E)) y :=
    HasFDerivAt.comp (f := fun y => (t, y)) y
      (((hf.contDiffAt (hW.mem_nhds hy)).differentiableAt one_ne_zero).hasFDerivAt) (hasFDerivAt_prodMk_right t y)

theorem divergence_eq (hW : IsOpen W) (hv : ContDiffOn ℝ 1 v W) (hf : ContDiffOn ℝ 1 f W) {t : ℝ} {y : E} (hy : (t, y) ∈ W) :
    divergence (fun y => f (t, y) • v (t, y)) y =
      f (t, y) * LinearMap.trace ℝ E (((fderiv ℝ v (t, y)).comp (ContinuousLinearMap.inr ℝ ℝ E) : E →L[ℝ] E) : E →ₗ[ℝ] E) +
        fderiv ℝ f (t, y) (0, v (t, y)) := by
  rw [divergence, ((space_deriv hW hf hy).fun_smul (space_deriv hW hv hy)).fderiv]
  simp [LinearMap.trace_smulRight]

theorem integrable_parts [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure] (hW : IsOpen W) (hv : ContDiffOn ℝ 1 v W)
    (hf : ContDiffOn ℝ 1 f W) {t : ℝ} {C : Set E} (hKt : IsCompact C) (hKtW : ∀ y ∈ C, (t, y) ∈ W) :
    IntegrableOn (fun y => deriv (fun s => f (s, y)) t) C μ ∧ IntegrableOn (divergence fun y => f (t, y) • v (t, y)) C μ := by
  have hc0 : Continuous fun y : E => (t, y) := by fun_prop
  have i1 : IntegrableOn (fun y => deriv (fun s => f (s, y)) t) C μ := by
    refine ContinuousOn.integrableOn_compact hKt ?_
    refine ContinuousOn.congr (f := fun y => fderiv ℝ f (t, y) (1, 0)) ?_ fun y hy => (time_deriv hW hf (hKtW y hy)).deriv
    exact ((hf.continuousOn_fderiv_of_isOpen hW le_rfl).comp hc0.continuousOn hKtW).clm_apply continuousOn_const
  have i2 : IntegrableOn (divergence fun y => f (t, y) • v (t, y)) C μ := by
    refine ContinuousOn.integrableOn_compact hKt ?_
    refine ContinuousOn.congr ?_ fun y hy => divergence_eq hW hv hf (hKtW y hy)
    let Tr : (E →L[ℝ] E) →ₗ[ℝ] ℝ := (LinearMap.trace ℝ E).comp (ContinuousLinearMap.coeLM ℝ)
    have hTr : Continuous Tr := Tr.continuous_of_finiteDimensional
    have c1 := hf.continuousOn.comp hc0.continuousOn hKtW
    have c2 := hv.continuousOn.comp hc0.continuousOn hKtW
    have c3 := (hf.continuousOn_fderiv_of_isOpen hW le_rfl).comp hc0.continuousOn hKtW
    have c4 := ((hv.continuousOn_fderiv_of_isOpen hW le_rfl).comp hc0.continuousOn hKtW).clm_comp
      (continuousOn_const (c := ContinuousLinearMap.inr ℝ ℝ E))
    exact (c1.mul (hTr.comp_continuousOn c4)).add (c3.clm_apply (continuousOn_const.prodMk c2))
  exact ⟨i1, i2⟩

/-- The time derivative of the pulled back integrand. -/
theorem pointwise (hD : IsOpen D) (hφ : ContDiffOn ℝ 2 φ D)
    (hW : IsOpen W) (hv : ContDiffOn ℝ 1 v W) (hf : ContDiffOn ℝ 1 f W)
    (hDW : ∀ p ∈ D, (p.1, φ p) ∈ W) (hφv : ∀ p ∈ D, HasDerivAt (fun s => φ (s, p.2)) (v (p.1, φ p)) p.1)
    {t : ℝ} {x : E} (hpD : (t, x) ∈ D) (hdet : (gradient φ (t, x)).det ≠ 0) :
    HasDerivAt (fun s => |(gradient φ (s, x)).det| * f (s, φ (s, x)))
      (|(gradient φ (t, x)).det| • (deriv (fun s => f (s, φ (t, x))) t + divergence (fun y => f (t, y) • v (t, y)) (φ (t, x)))) t := by
  have hyW : (t, φ (t, x)) ∈ W := hDW _ hpD
  have hgrad : HasDerivAt (fun s => gradient φ (s, x)) ((fderiv ℝ (fun y => v (t, y)) (φ (t, x))).comp (gradient φ (t, x))) t := by
    have := hasDerivAt_gradient hD hφ hW hv hDW hφv hpD
    dsimp only at this
    exact this
  have d1 := hasDerivAt_det hgrad
  have d2 := HasDerivAt.comp (h₂ := fun r : ℝ => |r|) (h := fun s => (gradient φ (s, x)).det) t (hasDerivAt_abs hdet) d1
  simp only [Function.comp_def] at d2
  have d0 : HasDerivAt (fun s => (s, φ (s, x))) ((1 : ℝ), v (t, φ (t, x))) t := (hasDerivAt_id t).prodMk (hφv _ hpD)
  have d3 : HasDerivAt (fun s => f (s, φ (s, x))) (fderiv ℝ f (t, φ (t, x)) (1, v (t, φ (t, x)))) t :=
    HasFDerivAt.comp_hasDerivAt (f := fun s : ℝ => (s, φ (s, x))) t
      (((hf.contDiffAt (hW.mem_nhds hyW)).differentiableAt one_ne_zero).hasFDerivAt) d0
  refine (d2.fun_mul d3).congr_deriv ?_
  rw [smul_eq_mul, (time_deriv hW hf hyW).deriv, divergence_eq hW hv hf hyW, (space_deriv hW hv hyW).fderiv]
  have e1 : fderiv ℝ f (t, φ (t, x)) (1, v (t, φ (t, x))) =
      fderiv ℝ f (t, φ (t, x)) (1, 0) + fderiv ℝ f (t, φ (t, x)) (0, v (t, φ (t, x))) := by rw [← map_add]; simp
  have e2 := sign_mul_self (gradient φ (t, x)).det
  rw [e1, ← e2]
  ring

/-- Q953062, **Reynolds transport theorem**: a body occupies at the time `s` the region `φ(s, S)`, where `S` is a measurable subset of a compact
set `K` and the motion `φ` is `C²` near `{t} × K`, injective on `S` at the times near `t`, with invertible deformation gradient on `K` at the time `t`.
Let `v` be the velocity field, `∂φ/∂t (s, x) = v(s, φ(s, x))`, and `f(s, y)` a function; both are `C¹`. Then at the time `t`
`d/dt ∫_{φ(t,S)} f dy = ∫_{φ(t,S)} ∂f/∂t dy + ∫_{φ(t,S)} div(f v) dy`, where both integrals converge. -/
theorem reynolds [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure] (hD : IsOpen D) (hφ : ContDiffOn ℝ 2 φ D)
    (hW : IsOpen W) (hv : ContDiffOn ℝ 1 v W) (hf : ContDiffOn ℝ 1 f W)
    (hDW : ∀ p ∈ D, (p.1, φ p) ∈ W) (hφv : ∀ p ∈ D, HasDerivAt (fun s => φ (s, p.2)) (v (p.1, φ p)) p.1)
    {t : ℝ} {K S : Set E} (hK : IsCompact K) (hS : MeasurableSet S) (hSK : S ⊆ K) (hKD : ∀ x ∈ K, (t, x) ∈ D)
    (hinj : ∀ᶠ s in 𝓝 t, InjOn (fun x => φ (s, x)) S) (hdet : ∀ x ∈ K, (gradient φ (t, x)).det ≠ 0) :
    IntegrableOn (fun y => deriv (fun s => f (s, y)) t) ((fun x => φ (t, x)) '' S) μ ∧
    IntegrableOn (divergence fun y => f (t, y) • v (t, y)) ((fun x => φ (t, x)) '' S) μ ∧
    HasDerivAt (fun s => ∫ y in (fun x => φ (s, x)) '' S, f (s, y) ∂μ)
      ((∫ y in (fun x => φ (t, x)) '' S, deriv (fun s => f (s, y)) t ∂μ) +
        ∫ y in (fun x => φ (t, x)) '' S, divergence (fun y => f (t, y) • v (t, y)) y ∂μ) t := by
  have hgr : ContDiffOn ℝ 1 (gradient φ) D := (hφ.fderiv_of_isOpen hD (by norm_num)).clm_comp contDiffOn_const
  have hdetC : ContDiffOn ℝ 1 (fun p => (gradient φ p).det) D := contDiff_det.comp_contDiffOn hgr
  set D' : Set (ℝ × E) := D ∩ (fun p => (gradient φ p).det) ⁻¹' {0}ᶜ
  have hD' : IsOpen D' := hdetC.continuousOn.isOpen_inter_preimage hD isOpen_compl_singleton
  set G : ℝ × E → ℝ := fun p => |(gradient φ p).det| * f (p.1, φ p)
  have hG : ContDiffOn ℝ 1 G D' := by
    intro p hp
    have h1 := (hdetC.contDiffAt (hD.mem_nhds hp.1)).abs hp.2
    have h2 : ContDiffAt ℝ 1 (fun p : ℝ × E => f (p.1, φ p)) p :=
      (hf.contDiffAt (hW.mem_nhds (hDW p hp.1))).comp p
        (contDiffAt_fst.prodMk ((hφ.contDiffAt (hD.mem_nhds hp.1)).of_le one_le_two))
    exact (h1.mul h2).contDiffWithinAt
  have hKD' : {t} ×ˢ K ⊆ D' := by rintro ⟨s, x⟩ ⟨hs, hx⟩; obtain rfl : s = t := hs; exact ⟨hKD x hx, hdet x hx⟩
  obtain ⟨A, B, hA, -, htA, hKB, hAB⟩ := generalized_tube_lemma isCompact_singleton hK hD' hKD'
  obtain ⟨ε, hε, hεA⟩ := Metric.isOpen_iff.1 hA t (htA rfl)
  have hcyl : closedBall t (ε / 2) ×ˢ K ⊆ D' :=
    (Set.prod_mono ((closedBall_subset_ball (by linarith)).trans hεA) hKB).trans hAB
  have hμK : μ K ≠ ⊤ := hK.measure_ne_top
  have hμS : μ S ≠ ⊤ := measure_ne_top_of_subset hSK hμK
  set G' : ℝ → E → ℝ := fun s x => fderiv ℝ G (s, x) (1, 0)
  have hG'c : ContinuousOn (fun p : ℝ × E => fderiv ℝ G p (1, 0)) D' :=
    (hG.continuousOn_fderiv_of_isOpen hD' le_rfl).clm_apply continuousOn_const
  obtain ⟨C, hC⟩ := ((isCompact_closedBall t (ε / 2)).prod hK).exists_bound_of_continuousOn (hG'c.mono hcyl)
  have hslice : ∀ s ∈ closedBall t (ε / 2), ∀ {g : ℝ × E → ℝ}, ContinuousOn g D' → ContinuousOn (fun x => g (s, x)) K :=
    fun s hs g hg => hg.comp (by fun_prop) fun x hx => hcyl ⟨hs, hx⟩
  have hnb : closedBall t (ε / 2) ∈ 𝓝 t := closedBall_mem_nhds t (by linarith)
  have htm : t ∈ closedBall t (ε / 2) := mem_of_mem_nhds hnb
  have hint : ∀ s ∈ closedBall t (ε / 2), ∀ {g : ℝ × E → ℝ}, ContinuousOn g D' → IntegrableOn (fun x => g (s, x)) S μ :=
    fun s hs g hg => ((hslice s hs hg).integrableOn_compact hK).mono_set hSK
  have hGd : ∀ s ∈ closedBall t (ε / 2), ∀ x ∈ K, HasDerivAt (fun s => G (s, x)) (G' s x) s := by
    intro s hs x hx
    exact HasFDerivAt.comp_hasDerivAt (f := fun s : ℝ => (s, x)) s
      (((hG.contDiffAt (hD'.mem_nhds (hcyl ⟨hs, hx⟩))).differentiableAt one_ne_zero).hasFDerivAt)
      ((hasDerivAt_id _).prodMk (hasDerivAt_const _ _))
  have key := (hasDerivAt_integral_of_dominated_loc_of_deriv_le (μ := μ.restrict S) (F := fun s x => G (s, x)) (F' := G') (bound := fun _ => C)
    hnb (by filter_upwards [hnb] with s hs using (hint s hs hG.continuousOn).aestronglyMeasurable) (hint t htm hG.continuousOn)
    (hint t htm hG'c).aestronglyMeasurable
    (by filter_upwards [ae_restrict_mem hS] with x hx s hs using hC (s, x) ⟨hs, hSK hx⟩)
    (integrableOn_const hμS)
    (by filter_upwards [ae_restrict_mem hS] with x hx s hs using hGd s hs x (hSK hx))).2
  -- change of variables
  have hφd : ∀ p ∈ D, HasFDerivAt (fun x => φ (p.1, x)) (gradient φ p) p.2 := fun p hp =>
    HasFDerivAt.comp (f := fun x => (p.1, x)) p.2
      (((hφ.contDiffAt (hD.mem_nhds hp)).differentiableAt two_ne_zero).hasFDerivAt) (hasFDerivAt_prodMk_right p.1 p.2)
  have hcv : ∀ s ∈ closedBall t (ε / 2), InjOn (fun x => φ (s, x)) S → ∀ g : E → ℝ,
      ∫ y in (fun x => φ (s, x)) '' S, g y ∂μ = ∫ x in S, |(gradient φ (s, x)).det| • g (φ (s, x)) ∂μ := fun s hs hi g =>
    integral_image_eq_integral_abs_det_fderiv_smul μ hS
      (fun x hx => (hφd (s, x) (hcyl ⟨hs, hSK hx⟩).1).hasFDerivWithinAt) hi g
  have hit := hinj.self_of_nhds
  have hL : (fun s => ∫ y in (fun x => φ (s, x)) '' S, f (s, y) ∂μ) =ᶠ[𝓝 t] fun s => ∫ x in S, G (s, x) ∂μ := by
    filter_upwards [hnb, hinj] with s hs hi
    rw [hcv s hs hi]; rfl
  -- integrability
  have hKt : IsCompact ((fun x => φ (t, x)) '' K) := hK.image_of_continuousOn
    fun x hx => (hφd (t, x) (hKD x hx)).continuousAt.continuousWithinAt
  have hKtW : ∀ y ∈ (fun x => φ (t, x)) '' K, (t, y) ∈ W := by rintro _ ⟨x, hx, rfl⟩; exact hDW _ (hKD x hx)
  obtain ⟨i1, i2⟩ := integrable_parts μ hW hv hf hKt hKtW
  have j1 := i1.mono_set (image_mono hSK)
  have j2 := i2.mono_set (image_mono hSK)
  refine ⟨j1, j2, (key.congr_of_eventuallyEq hL).congr_deriv ?_⟩
  rw [← integral_add j1 j2, hcv t htm hit]
  refine setIntegral_congr_fun hS fun x hx => ?_
  have hxK := hSK hx
  have hpD := hKD x hxK
  exact (hGd t htm x hxK).unique (pointwise hD hφ hW hv hf hDW hφv hpD (hdet x hxK))

end

open scoped InnerProductSpace in
/-- The Reynolds transport theorem with the flux through the boundary. Suppose that the region `Ω = φ(t, S)` is one for which the divergence
theorem holds, with the surface measure `σ` and the outward normal `n`: `∫_Ω div F = ∫ ⟪F, n⟫ dσ` for the `C¹` vector fields `F` near `Ω`.
Then `d/dt ∫_{φ(t,S)} f dy = ∫_{φ(t,S)} ∂f/∂t dy + ∫ f ⟪v, n⟫ dσ`. -/
theorem reynolds_flux {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
    {φ : ℝ × E → E} {v : ℝ × E → E} {f : ℝ × E → ℝ} {D W : Set (ℝ × E)}
    [MeasurableSpace E] [BorelSpace E] (μ : Measure E) [μ.IsAddHaarMeasure] (hD : IsOpen D) (hφ : ContDiffOn ℝ 2 φ D)
    (hW : IsOpen W) (hv : ContDiffOn ℝ 1 v W) (hf : ContDiffOn ℝ 1 f W)
    (hDW : ∀ p ∈ D, (p.1, φ p) ∈ W) (hφv : ∀ p ∈ D, HasDerivAt (fun s => φ (s, p.2)) (v (p.1, φ p)) p.1)
    {t : ℝ} {K S : Set E} (hK : IsCompact K) (hS : MeasurableSet S) (hSK : S ⊆ K) (hKD : ∀ x ∈ K, (t, x) ∈ D)
    (hinj : ∀ᶠ s in 𝓝 t, InjOn (fun x => φ (s, x)) S) (hdet : ∀ x ∈ K, (gradient φ (t, x)).det ≠ 0)
    {σ : Measure E} {n : E → E} (hσ : ∀ F : E → E, ContDiffOn ℝ 1 F {y | (t, y) ∈ W} →
      ∫ y in (fun x => φ (t, x)) '' S, divergence F y ∂μ = ∫ y, ⟪F y, n y⟫_ℝ ∂σ) :
    HasDerivAt (fun s => ∫ y in (fun x => φ (s, x)) '' S, f (s, y) ∂μ)
      ((∫ y in (fun x => φ (t, x)) '' S, deriv (fun s => f (s, y)) t ∂μ) + ∫ y, f (t, y) * ⟪v (t, y), n y⟫_ℝ ∂σ) t := by
  have h := (reynolds μ hD hφ hW hv hf hDW hφv hK hS hSK hKD hinj hdet).2.2
  have hc : ContDiff ℝ 1 fun y : E => (t, y) := contDiff_const.prodMk contDiff_id
  rw [hσ (fun y => f (t, y) • v (t, y)) ((hf.comp hc.contDiffOn fun y hy => hy).smul (hv.comp hc.contDiffOn fun y hy => hy))] at h
  simpa only [real_inner_smul_left] using h

end Thousand.Reynolds
