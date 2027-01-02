import Thousand.Complex2SokhotskiCurve
import Undergrad.ODEDifferentiable
import Undergrad.ODEDependence
import Undergrad.ODELiouville

/-!
# The Bendixson–Dulac theorem

The plane is `ℂ` with its real structure. The proof does not use Green's theorem. Let `γ` be a periodic orbit
and let `W` be the set of points off `γ` with nonzero winding number. It is a bounded nonempty open set, it
lies in the simply connected region `Ω`, and it is invariant under the flow. The flow expands the density
`φ` on `W` strictly if `div (φ f)` is positive, but the integral of `φ` over the invariant set `W` is
constant.
-/

set_option autoImplicit false

open Filter Topology Set MeasureTheory Undergrad.ODE Undergrad.Contour

namespace Thousand.BendixsonDulac

/-- The divergence `∂P/∂x + ∂Q/∂y` of the plane vector field `G = P + i Q`. -/
noncomputable def divergence (G : ℂ → ℂ) (z : ℂ) : ℝ :=
  (fderiv ℝ G z 1).re + (fderiv ℝ G z Complex.I).im

/-- The matrix of a real linear map of `ℂ` in the basis `1, i`. -/
noncomputable def mat (L : ℂ →L[ℝ] ℂ) : Matrix (Fin 2) (Fin 2) ℝ :=
  !![(L 1).re, (L Complex.I).re; (L 1).im, (L Complex.I).im]

theorem apply_eq (L : ℂ →L[ℝ] ℂ) (z : ℂ) : L z = z.re • L 1 + z.im • L Complex.I := by
  conv_lhs => rw [show z = z.re • (1 : ℂ) + z.im • Complex.I by simp]
  rw [map_add, map_smul, map_smul]

theorem mat_comp (A B : ℂ →L[ℝ] ℂ) : mat (A.comp B) = mat A * mat B := by
  have h (z : ℂ) := apply_eq A z
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [mat, Matrix.mul_apply, Fin.sum_univ_two, h (B 1), h (B Complex.I), mul_comm]

theorem det_mat (L : ℂ →L[ℝ] ℂ) : L.det = (mat L).det := by
  have h : LinearMap.toMatrix Complex.basisOneI Complex.basisOneI (L : ℂ →ₗ[ℝ] ℂ) = mat L := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [mat, LinearMap.toMatrix_apply]
  rw [← h, LinearMap.det_toMatrix]

variable {f : ℂ → ℂ} {φ : ℂ → ℝ} {Ω : Set ℂ} {I : ℂ → Set ℝ} {Φ : ℂ → ℝ → ℂ}

/-- Product rule for the divergence. -/
theorem divergence_smul {z : ℂ} (hφ : DifferentiableAt ℝ φ z) (hf : DifferentiableAt ℝ f z) :
    divergence (fun w => φ w • f w) z = φ z * (mat (fderiv ℝ f z)).trace + fderiv ℝ φ z (f z) := by
  have h := apply_eq (Complex.ofRealCLM.comp (fderiv ℝ φ z)) (f z)
  have h1 := congrArg Complex.re h
  simp at h1
  rw [divergence, fderiv_fun_smul hφ hf, h1]
  simp [mat, Matrix.trace, Fin.sum_univ_two]
  ring

/-- Liouville's formula with a density: along the flow, `φ · det DΦ` has derivative
`div (φ f) · det DΦ`, and `det DΦ > 0`. -/
theorem density (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω) (hφ : ContDiffOn ℝ 1 φ Ω)
    (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) {x : ℂ} (hx : x ∈ Ω) :
    ∃ W : ℝ → ℂ →L[ℝ] ℂ, W 0 = 1 ∧ (∀ t ∈ I x, HasFDerivAt (fun y => Φ y t) (W t) x) ∧
      (∀ t ∈ I x, 0 < (W t).det) ∧
      ∀ t ∈ I x, HasDerivAt (fun s => φ (Φ x s) * (W s).det)
        (divergence (fun w => φ w • f w) (Φ x t) * (W t).det) t := by
  obtain ⟨W, hW0, hW, hWd⟩ := flow_hasFDerivAt hΩ hf hΦ hx
  have h := (hΦ x hx).1
  have hmem : ∀ t ∈ I x, Φ x t ∈ Ω := fun t ht => (h.graph t ht).2
  have hm : ∀ t ∈ I x, ∀ i j, HasDerivAt (fun s => mat (W s) i j)
      ((mat (fderiv ℝ f (Φ x t)) * mat (W t)) i j) t := by
    intro t ht i j
    rw [← mat_comp]
    have h1 (v : ℂ) : HasDerivAt (fun s => W s v) ((fderiv ℝ f (Φ x t)).comp (W t) v) t := by
      simpa using (hW t ht).clm_apply (hasDerivAt_const t v)
    have hre (v : ℂ) := Complex.reCLM.hasFDerivAt.comp_hasDerivAt t (h1 v)
    have him (v : ℂ) := Complex.imCLM.hasFDerivAt.comp_hasDerivAt t (h1 v)
    fin_cases i <;> fin_cases j
    exacts [hre 1, hre Complex.I, him 1, him Complex.I]
  have hcf : ContinuousOn (fun s => fderiv ℝ f (Φ x s)) (I x) :=
    (hf.continuousOn_fderiv_of_isOpen hΩ le_rfl).comp
      (fun t ht => (h.continuousAt ht).continuousWithinAt) hmem
  have hA : ∀ i j, ContinuousOn (fun s => mat (fderiv ℝ f (Φ x s)) i j) (I x) := by
    intro i j
    have h1 (v : ℂ) : ContinuousOn (fun s => fderiv ℝ f (Φ x s) v) (I x) :=
      hcf.clm_apply continuousOn_const
    have hre (v : ℂ) := Complex.continuous_re.comp_continuousOn (h1 v)
    have him (v : ℂ) := Complex.continuous_im.comp_continuousOn (h1 v)
    fin_cases i <;> fin_cases j
    exacts [hre 1, hre Complex.I, him 1, him Complex.I]
  refine ⟨W, hW0, hWd, fun t ht => ?_, fun t ht => ?_⟩
  · rw [det_mat, liouville h.isOpen h.conn hA hm h.mem ht, hW0]
    have : (mat 1).det = 1 := by simp [mat, Matrix.det_fin_two]
    rw [this, one_mul]; exact Real.exp_pos _
  · have hd := hasDerivAt_wronskian (hm t ht)
    have hφ' := (hφ.contDiffAt (hΩ.mem_nhds (hmem t ht))).differentiableAt one_ne_zero
    have hf' := (hf.contDiffAt (hΩ.mem_nhds (hmem t ht))).differentiableAt one_ne_zero
    have h1 := hφ'.hasFDerivAt.comp_hasDerivAt t (h.deriv t ht)
    have h2 := h1.mul hd
    simp only [det_mat]
    rw [divergence_smul hφ' hf']
    refine h2.congr_deriv ?_
    simp only [Function.comp]
    ring

/-- A nonempty open set `W` with `closure W` compact in `Ω` is not invariant under the flow if the divergence of
`φ f` is almost everywhere positive. -/
theorem not_invariant (hΩ : IsOpen Ω) (hf : ContDiffOn ℝ 1 f Ω) (hφ : ContDiffOn ℝ 1 φ Ω)
    (hΦ : ∀ x ∈ Ω, AMax f Ω 0 x (I x) (Φ x)) (hdiv : ∀ᵐ z, z ∈ Ω → 0 < divergence (fun w => φ w • f w) z)
    {W K : Set ℂ} (hW : IsOpen W) (hne : W.Nonempty) (hK : IsCompact K) (hKΩ : K ⊆ Ω) (hWK : W ⊆ K)
    (hinv : ∀ x ∈ W, I x = univ ∧ ∀ t, Φ x t ∈ W) : False := by
  have hF := Field.of_contDiffOn hΩ hf
  have hWΩ := hWK.trans hKΩ
  set d := divergence (fun w => φ w • f w) with hd
  have hdc : ContinuousOn d Ω := by
    have h1 := (hφ.smul hf).continuousOn_fderiv_of_isOpen hΩ le_rfl
    exact (Complex.continuous_re.comp_continuousOn (h1.clm_apply continuousOn_const)).add
      (Complex.continuous_im.comp_continuousOn (h1.clm_apply continuousOn_const))
  have hdense : ∀ U : Set ℂ, IsOpen U → U.Nonempty → U ⊆ Ω → ∃ z ∈ U, 0 < d z := by
    intro U hU hUn hUΩ
    by_contra! hcon
    have h1 : volume U = 0 := by
      refine measure_mono_null ?_ (ae_iff.1 hdiv)
      intro z hz
      rw [mem_ofPred_eq]
      exact fun h => absurd (h (hUΩ hz)) (not_lt.2 (hcon z hz))
    exact (hU.measure_pos volume hUn).ne' h1
  have hd0 : ∀ z ∈ Ω, 0 ≤ d z := by
    intro z hz
    by_contra! hneg
    obtain ⟨u, hu, hu'⟩ := hdense (Ω ∩ d ⁻¹' Iio 0) (hdc.isOpen_inter_preimage hΩ isOpen_Iio)
      ⟨z, hz, hneg⟩ inter_subset_left
    exact lt_asymm hu' hu.2
  choose! V hV0 hVd hVpos hVder using fun x (hx : x ∈ Ω) => density hΩ hf hφ hΦ hx
  have h1I : ∀ x ∈ W, ∀ t, t ∈ I x := fun x hx t => by rw [(hinv x hx).1]; trivial
  have hinit : ∀ x ∈ W, Φ x 0 = x := fun x hx => (hΦ x (hWΩ hx)).1.init
  have hadd : ∀ x ∈ W, ∀ s t, Φ (Φ x s) t = Φ x (t + s) := fun x hx s t =>
    ((flow_add hF (hΦ x (hWΩ hx)) (h1I x hx s) (hΦ _ (hWΩ ((hinv x hx).2 s))) t).2 (h1I x hx _)).symm
  have himg : (fun x => Φ x 1) '' W = W := by
    refine Subset.antisymm (image_subset_iff.2 fun x hx => (hinv x hx).2 1) fun x hx => ?_
    exact ⟨Φ x (-1), (hinv x hx).2 _, by simp only [hadd x hx, add_neg_cancel, hinit x hx]⟩
  have hinj : InjOn (fun x => Φ x 1) W := by
    intro x hx y hy hxy
    have := congrArg (fun z => Φ z (-1)) hxy
    simpa only [hadd x hx, hadd y hy, neg_add_cancel, hinit x hx, hinit y hy] using this
  have hder : ∀ x ∈ W, HasFDerivWithinAt (fun x => Φ x 1) (V x 1) W x := fun x hx =>
    (hVd x (hWΩ hx) 1 (h1I x hx 1)).hasFDerivWithinAt
  have hint : IntegrableOn φ W :=
    ((hφ.continuousOn.mono hKΩ).integrableOn_compact hK).mono_set hWK
  have hint' : IntegrableOn (fun x => |(V x 1).det| • φ (Φ x 1)) W := by
    rw [← integrableOn_image_iff_integrableOn_abs_det_fderiv_smul volume hW.measurableSet hder hinj, himg]
    exact hint
  have heq : ∫ x in W, φ x = ∫ x in W, |(V x 1).det| • φ (Φ x 1) := by
    conv_lhs => rw [← himg]
    exact integral_image_eq_integral_abs_det_fderiv_smul volume hW.measurableSet hder hinj φ
  -- along each orbit the density increases
  have hmono : ∀ x ∈ W, Monotone fun s => φ (Φ x s) * (V x s).det := fun x hx =>
    monotone_of_deriv_nonneg (fun s => (hVder x (hWΩ hx) s (h1I x hx s)).differentiableAt) fun s => by
      rw [(hVder x (hWΩ hx) s (h1I x hx s)).deriv]
      exact mul_nonneg (hd0 _ (hWΩ ((hinv x hx).2 s))) (hVpos x (hWΩ hx) s (h1I x hx s)).le
  have h00 : ∀ x ∈ W, φ (Φ x 0) * (V x 0).det = φ x := fun x hx => by
    rw [hinit x hx, hV0 x (hWΩ hx)]; simp [ContinuousLinearMap.det]
  have hg : ∀ x ∈ W, 0 ≤ |(V x 1).det| • φ (Φ x 1) - φ x := fun x hx => by
    have h1 := hmono x hx zero_le_one
    simp only [h00 x hx] at h1
    rw [abs_of_pos (hVpos x (hWΩ hx) 1 (h1I x hx 1)), smul_eq_mul, mul_comm]; linarith
  have hzero : ∫ x in W, (|(V x 1).det| • φ (Φ x 1) - φ x) = 0 := by
    rw [integral_sub hint' hint, heq, sub_self]
  have hae := (setIntegral_eq_zero_iff_of_nonneg_ae
    (ae_restrict_of_forall_mem hW.measurableSet hg) (hint'.sub hint)).1 hzero
  -- but strictly where the divergence is positive
  set U := W ∩ d ⁻¹' Ioi 0 with hU
  have hUo : IsOpen U := (hdc.mono hWΩ).isOpen_inter_preimage hW isOpen_Ioi
  obtain ⟨u, huW, hu⟩ := hdense W hW hne hWΩ
  have hpos : ∀ x ∈ U, 0 < |(V x 1).det| • φ (Φ x 1) - φ x := by
    intro x hx
    refine lt_of_le_of_ne (hg x hx.1) fun h0 => ?_
    have hx' := hWΩ hx.1
    rw [abs_of_pos (hVpos x hx' 1 (h1I x hx.1 1)), smul_eq_mul, mul_comm] at h0
    have hcst : ∀ s ∈ Icc (0 : ℝ) 1, φ (Φ x s) * (V x s).det = φ x := fun s hs => by
      have h1 := hmono x hx.1 hs.1
      have h2 := hmono x hx.1 hs.2
      simp only [h00 x hx.1] at h1 h2
      linarith
    have h1 := (hVder x hx' 0 (h1I x hx.1 0)).hasDerivWithinAt (s := Icc 0 1)
    have h2 : HasDerivWithinAt (fun s => φ (Φ x s) * (V x s).det) 0 (Icc 0 1) 0 :=
      (hasDerivWithinAt_const (0 : ℝ) (Icc 0 1) (φ x)).congr hcst (hcst 0 (by simp))
    have h3 := (uniqueDiffOn_Icc (zero_lt_one' ℝ) 0 (by simp)).eq_deriv _ h1 h2
    rw [hV0 x hx', hinit x hx.1] at h3
    simp [ContinuousLinearMap.det] at h3
    exact (ne_of_gt hx.2) h3
  have hnull : volume U = 0 := by
    have h1 : ∀ᵐ x, x ∈ W → |(V x 1).det| • φ (Φ x 1) - φ x = 0 :=
      (ae_restrict_iff' hW.measurableSet).1 hae
    refine measure_mono_null ?_ (ae_iff.1 h1)
    intro x hx
    rw [mem_ofPred_eq]
    exact fun h => (hpos x hx).ne' (h hx.1)
  exact (hUo.measure_pos volume ⟨u, huW, hu⟩).ne' hnull

/-- The set of points off a regular simple closed curve with nonzero winding number is not empty. -/
theorem exists_winding {γ : ℝ → ℂ} {T : ℝ} (hγ : Sokhotski.SimpleClosedCurve γ T) :
    ∃ z ∉ range γ, windingNumber γ 0 T z ≠ 0 := by
  by_contra! h
  obtain ⟨-, h1, -⟩ := Sokhotski.local_analysis hγ (fun z hz => Or.inl (h z hz)) 0
  obtain ⟨z, hz, hz1⟩ := closure_nonempty_iff.1 ⟨_, h1⟩
  rw [h z hz] at hz1
  exact zero_ne_one hz1

/-- The points with nonzero winding number about a nonconstant periodic orbit in a simply connected region
form a bounded open set, invariant under the flow. -/
theorem not_periodic_of_pos (hΩ : IsOpen Ω) (hs : IsSimplyConnected Ω) (hf : ContDiffOn ℝ 1 f Ω)
    (hφ : ContDiffOn ℝ 1 φ Ω) (hdiv : ∀ᵐ z, z ∈ Ω → 0 < divergence (fun w => φ w • f w) z)
    {γ : ℝ → ℂ} {T : ℝ} (hT : 0 < T) (hper : Function.Periodic γ T)
    (hsol : ∀ t, γ t ∈ Ω ∧ HasDerivAt γ (f (γ t)) t) : ∀ t, γ t = γ 0 := by
  have hF := Field.of_contDiffOn hΩ hf
  have hγmax : AMax f Ω 0 (γ 0) univ γ := by
    have h : Sol (fun _ => f) (univ ×ˢ Ω) 0 (γ 0) univ γ :=
      ⟨isOpen_univ, ordConnected_univ, trivial, rfl, fun t _ => ⟨trivial, (hsol t).1⟩, fun t _ => (hsol t).2⟩
    exact ⟨h, fun J' γ' h' => ⟨subset_univ _, fun t ht => h'.eqOn hF h ⟨ht, trivial⟩⟩⟩
  rcases orbit_trichotomy hF hγmax with h | ⟨-, S, hS, hperS, hinjS⟩ | h
  · exact h.2.2
  swap
  · exact absurd (h (mem_univ T) (mem_univ 0) (by simpa using hper 0)) hT.ne'
  by_contra hnc
  have hreg : ∀ t, f (γ t) ≠ 0 := fun t h0 => hnc (equilibrium_const hF hγmax (mem_univ t) h0).2
  have hderiv : deriv γ = fun t => f (γ t) := funext fun t => (hsol t).2.deriv
  have hcγ : Continuous γ := continuous_iff_continuousAt.2 fun t => (hsol t).2.continuousAt
  have hcurve : Sokhotski.SimpleClosedCurve γ S := by
    refine ⟨hS, ?_, hperS, fun t => by rw [hderiv]; exact hreg t, fun s t hst => ?_⟩
    · rw [contDiff_one_iff_deriv, hderiv]
      exact ⟨fun t => (hsol t).2.differentiableAt,
        hf.continuousOn.comp_continuous hcγ fun t => (hsol t).1⟩
    · have h1 (r : ℝ) : γ (toIcoMod hS 0 r) = γ r := by
        rw [toIcoMod]; exact hperS.sub_zsmul_eq _
      have h2 (r : ℝ) : toIcoMod hS 0 r ∈ Ico 0 S := by simpa using toIcoMod_mem_Ico hS 0 r
      have h3 := hinjS (h2 s) (h2 t) (by rw [h1, h1, hst])
      refine ⟨toIcoDiv hS 0 t - toIcoDiv hS 0 s, ?_⟩
      simp only [toIcoMod, zsmul_eq_mul] at h3
      push_cast; linarith
  have hC := Sokhotski.isCurve hcurve
  have himg := Sokhotski.image_eq hcurve
  have hcl : γ 0 = γ S := by simpa using (hperS 0).symm
  have hΓ : IsCompact (range γ) := himg ▸ hC.isCompact_image
  have hγΩ : range γ ⊆ Ω := range_subset_iff.2 fun t => (hsol t).1
  set n := windingNumber γ 0 S with hn
  set W : Set ℂ := {z | z ∉ range γ ∧ n z ≠ 0} with hWdef
  have hnc : ContinuousOn n (range γ)ᶜ := himg ▸ (differentiableOn_windingNumber hC).continuousOn
  have hWo : IsOpen W := hnc.isOpen_inter_preimage hΓ.isClosed.isOpen_compl isOpen_ne
  have hWΩ : W ⊆ Ω := fun z hz => by
    by_contra h
    exact hz.2 (Undergrad.Residue.windingNumber_eq_zero_of_isSimplyConnected hΩ hs hC hcl (himg ▸ hγΩ) h)
  -- `W` is bounded
  obtain ⟨R, hR⟩ := hΓ.isBounded.subset_closedBall 0
  have hWb : W ⊆ Metric.closedBall 0 R := by
    intro z hz
    by_contra hzR
    have hzR : R < ‖z‖ := by simpa using hzR
    have hR0 : 0 ≤ R := (norm_nonneg _).trans (by simpa using hR (mem_range_self 0))
    have hz0 : 0 < ‖z‖ := hR0.trans_lt hzR
    refine hz.2 (windingNumber_eq_zero_of_unbounded hC hcl (C := (fun r : ℝ => (r : ℂ) * z) '' Ici 1)
      ((isPreconnected_Ici).image _ (by fun_prop)) ?_ ?_ ⟨1, by simp, by simp⟩)
    · rintro _ ⟨r, hr, rfl⟩ h
      have h1 : ‖(r : ℂ) * z‖ ≤ R := by
        rw [himg] at h
        exact mem_closedBall_zero_iff.1 (hR h)
      have hr : (1 : ℝ) ≤ r := hr
      rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (by linarith)] at h1
      nlinarith
    · intro hb
      obtain ⟨M, hM⟩ := hb.subset_closedBall 0
      have hr : (1 : ℝ) ≤ max 1 ((|M| + 1) / ‖z‖) := le_max_left _ _
      have h1 : ‖((max 1 ((|M| + 1) / ‖z‖) : ℝ) : ℂ) * z‖ ≤ M := by
        simpa only [mem_closedBall_zero_iff] using hM ⟨_, hr, rfl⟩
      rw [norm_mul, Complex.norm_real, Real.norm_of_nonneg (by linarith)] at h1
      have h2 := mul_le_mul_of_nonneg_right (le_max_right 1 ((|M| + 1) / ‖z‖)) hz0.le
      rw [div_mul_cancel₀ _ hz0.ne'] at h2
      linarith [le_abs_self M]
  -- `W ∪ γ` is compact
  have hKc : IsCompact (W ∪ range γ) := by
    refine Metric.isCompact_of_isClosed_isBounded ?_
      ((Metric.isBounded_closedBall.subset hWb).union hΓ.isBounded)
    rw [← isOpen_compl_iff]
    have : (W ∪ range γ)ᶜ = {z | z ∉ range γ ∧ n z = 0} := by
      ext z
      simp only [hWdef, mem_compl_iff, mem_union, mem_ofPred_eq]
      tauto
    rw [this, isOpen_iff_mem_nhds]
    intro z hz
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.1 hΓ.isClosed.isOpen_compl z hz.1
    filter_upwards [Metric.ball_mem_nhds z hε] with y hy
    refine ⟨hball hy, ?_⟩
    have hsub : Metric.ball z ε ⊆ (γ '' Icc 0 S)ᶜ := by rw [himg]; exact hball
    exact (windingNumber_eq_of_isPreconnected hC hcl (convex_ball z ε).isPreconnected hsub hy
      (Metric.mem_ball_self hε)).trans hz.2
  have hKΩ : W ∪ range γ ⊆ Ω := union_subset hWΩ hγΩ
  choose! J Ψ hΨ using fun x (hx : x ∈ Ω) =>
    exists_maximal hF (t₀ := 0) (x₀ := x) (show ((0 : ℝ), x) ∈ univ ×ˢ Ω from ⟨trivial, hx⟩)
  have hstay : ∀ x ∈ W, ∀ t ∈ J x, Ψ x t ∈ W := by
    intro x hx t ht
    have h := (hΨ x (hWΩ hx)).1
    have hoff : ∀ s ∈ J x, Ψ x s ∉ range γ := by
      rintro s hs ⟨r, hr⟩
      have h1 := orbit_translate hF (hΨ x (hWΩ hx)) hγmax hs (mem_univ r) hr.symm (-s)
      rw [neg_add_cancel] at h1
      have h2 := h1.2 h.mem
      rw [h.init] at h2
      exact hx.1 ⟨_, h2.symm⟩
    refine ⟨hoff t ht, ?_⟩
    have hcon : IsPreconnected (Ψ x '' J x) :=
      h.conn.isPreconnected.image _ fun s hs => (h.continuousAt hs).continuousWithinAt
    have hsub : Ψ x '' J x ⊆ (γ '' Icc 0 S)ᶜ := by
      rw [himg]; rintro _ ⟨s, hs, rfl⟩; exact hoff s hs
    rw [hn, windingNumber_eq_of_isPreconnected hC hcl hcon hsub (mem_image_of_mem _ ht)
      (mem_image_of_mem _ h.mem), h.init]
    exact hx.2
  refine not_invariant hΩ hf hφ hΨ hdiv hWo ?_ hKc hKΩ subset_union_left fun x hx => ?_
  · obtain ⟨z, hz, hz1⟩ := exists_winding hcurve
    exact ⟨z, hz, hz1⟩
  · have hxΩ := hWΩ hx
    have h1 : Ici 0 ⊆ J x := global_of_compact hF (hΨ x hxΩ) hKc hKΩ
      fun t ht _ => Or.inl (hstay x hx t ht)
    have h2 : Iic 0 ⊆ J x := by
      have h3 := (hΨ x hxΩ).rev
      have hF' : Field (fun _ => -f) (univ ×ˢ Ω) := Field.of_contDiffOn hΩ hf.neg
      have e : ((fun p : ℝ × ℂ => (-p.1, p.2)) ⁻¹' (univ ×ˢ Ω)) = univ ×ˢ Ω := by ext; simp
      rw [e, neg_zero] at h3
      have h4 := global_of_compact hF' h3 hKc hKΩ fun t ht _ => Or.inl (hstay x hx _ ht)
      intro t ht
      have := h4 (show -t ∈ Ici 0 by simpa using ht)
      simpa using this
    have h3 : J x = univ := by rw [← univ_subset_iff, ← Iic_union_Ici (a := (0 : ℝ))]; exact union_subset h2 h1
    exact ⟨h3, fun t => hstay x hx t (h3 ▸ trivial)⟩

/-- Q737892, **Bendixson–Dulac theorem**: let `f` be a `C¹` vector field on a simply connected open region `Ω` of
the plane, and let `φ` be a `C¹` function on `Ω` (a Dulac function) such that the divergence of `φ f` is
positive almost everywhere in `Ω`, or negative almost everywhere in `Ω`. Then the system `x' = f x` has no
nonconstant periodic solution in `Ω`. -/
theorem bendixson_dulac (hΩ : IsOpen Ω) (hs : IsSimplyConnected Ω) (hf : ContDiffOn ℝ 1 f Ω)
    (hφ : ContDiffOn ℝ 1 φ Ω)
    (hdiv : (∀ᵐ z, z ∈ Ω → 0 < divergence (fun w => φ w • f w) z) ∨
      (∀ᵐ z, z ∈ Ω → divergence (fun w => φ w • f w) z < 0))
    {γ : ℝ → ℂ} {T : ℝ} (hT : 0 < T) (hper : Function.Periodic γ T)
    (hsol : ∀ t, γ t ∈ Ω ∧ HasDerivAt γ (f (γ t)) t) : ∀ t, γ t = γ 0 := by
  rcases hdiv with h | h
  · exact not_periodic_of_pos hΩ hs hf hφ h hT hper hsol
  · refine not_periodic_of_pos hΩ hs hf hφ.neg ?_ hT hper hsol
    filter_upwards [h] with z hz hzΩ
    have e : (fun w => -φ w • f w) = -fun w => φ w • f w := by funext w; simp
    have h1 := hz hzΩ
    rw [e, divergence, fderiv_neg]
    rw [divergence] at h1
    change 0 < (-(fderiv ℝ (fun w => φ w • f w) z 1)).re + (-(fderiv ℝ (fun w => φ w • f w) z Complex.I)).im
    rw [Complex.neg_re, Complex.neg_im]
    linarith

/-- **Bendixson's criterion**, the case `φ = 1`. -/
theorem bendixson (hΩ : IsOpen Ω) (hs : IsSimplyConnected Ω) (hf : ContDiffOn ℝ 1 f Ω)
    (hdiv : (∀ᵐ z, z ∈ Ω → 0 < divergence f z) ∨ (∀ᵐ z, z ∈ Ω → divergence f z < 0))
    {γ : ℝ → ℂ} {T : ℝ} (hT : 0 < T) (hper : Function.Periodic γ T)
    (hsol : ∀ t, γ t ∈ Ω ∧ HasDerivAt γ (f (γ t)) t) : ∀ t, γ t = γ 0 :=
  bendixson_dulac (φ := fun _ => 1) hΩ hs hf contDiffOn_const (by simpa using hdiv) hT hper hsol

end Thousand.BendixsonDulac
