import Thousand.Complex2Hartogs
import Thousand.ComplexPompeiu
import Mathlib.Analysis.SpecialFunctions.Pow.Integral
import Mathlib.Analysis.Calculus.FDeriv.Symmetric
import Mathlib.Geometry.Manifold.PartitionOfUnity
import Mathlib.LinearAlgebra.Dual.Lemmas
import Mathlib.LinearAlgebra.Complex.FiniteDimensional

/-!
# Hartogs's extension theorem

The proof is the one of Ehrenpreis. The equation `∂̄u = η` with a smooth right side of compact support is solved by the
Cauchy transform in one complex direction (`cauchy`), and the solution vanishes outside a slab, because the dimension is
at least two.
-/

set_option autoImplicit false

open Filter Topology Set Metric Complex MeasureTheory Thousand.Pompeiu Thousand.SeveralVariables
open scoped Real ContDiff

namespace Thousand.Hartogs

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℂ E]

/-- Twice the derivative `∂̄` in the complex direction `v`. -/
noncomputable def dbarv (g : E → ℂ) (v p : E) : ℂ := fderiv ℝ g p v + I * fderiv ℝ g p (I • v)

theorem dbarv_eq_zero {g : E → ℂ} {p : E} (h : DifferentiableAt ℂ g p) (v : E) : dbarv g v p = 0 := by
  rw [dbarv, h.fderiv_restrictScalars ℝ]
  simp only [ContinuousLinearMap.coe_restrictScalars', map_smul, smul_eq_mul]
  rw [← mul_assoc, I_mul_I]; ring

theorem dbarv_congr {g k : E → ℂ} {p : E} (h : g =ᶠ[𝓝 p] k) (v : E) : dbarv g v p = dbarv k v p := by
  rw [dbarv, dbarv, h.fderiv_eq]

/-- A real differentiable function with `∂̄g = 0` at a point is complex differentiable there. -/
theorem differentiableAt_of_dbarv {g : E → ℂ} {p : E} (hg : DifferentiableAt ℝ g p) (h : ∀ v, dbarv g v p = 0) :
    DifferentiableAt ℂ g p := by
  set L := fderiv ℝ g p with hL
  have hI (v : E) : L (I • v) = I * L v := by
    have h1 := h v
    rw [dbarv, ← hL] at h1
    linear_combination (-I) * h1 + L (I • v) * I_mul_I
  let M : E →ₗ[ℂ] ℂ :=
    { toFun := L
      map_add' := L.map_add
      map_smul' := fun c v => by
        have h1 : c • v = c.re • v + c.im • (I • v) := by
          rw [← coe_smul c.re, ← coe_smul c.im, smul_smul, ← add_smul, re_add_im]
        rw [h1, map_add, map_smul, map_smul, hI, real_smul, real_smul, RingHom.id_apply, smul_eq_mul, ← mul_assoc,
          ← add_mul, re_add_im] }
  let M' : E →L[ℂ] ℂ := ⟨M, L.continuous⟩
  have h2 : HasFDerivAt g M' p := by
    refine hasFDerivAt_of_restrictScalars ℝ hg.hasFDerivAt ?_
    ext v; rfl
  exact h2.differentiableAt

/-! ### The Cauchy transform in one direction -/

theorem locallyIntegrable_inv : LocallyIntegrable fun ζ : ℂ => ζ⁻¹ := by
  refine locallyIntegrable_of_norm_le_rpow (C := 1) (α := 1) (by rw [Complex.finrank_real_complex]; norm_num)
    (by rw [Complex.finrank_real_complex]; norm_num) (.of_forall fun ζ => ?_)
    measurable_inv.aestronglyMeasurable
  rw [norm_inv, one_mul, Real.rpow_neg_one]

/-- The Cauchy transform in the direction `e`. -/
noncomputable def cauchy (φ : E → ℂ) (e p : E) : ℂ := ∫ ζ : ℂ, ζ⁻¹ • φ (p + ζ • e)

theorem exists_radius {F : Type*} [NormedAddCommGroup F] {φ : E → F} (hs : HasCompactSupport φ) {e : E} (he : e ≠ 0)
    (p₀ : E) : ∃ ρ : ℝ, 0 < ρ ∧ ∀ p ∈ ball p₀ 1, ∀ ζ : ℂ, ρ < ‖ζ‖ → p + ζ • e ∉ tsupport φ := by
  obtain ⟨R, hR0, hR⟩ := hs.isBounded.exists_pos_norm_le
  have he0 : 0 < ‖e‖ := norm_pos_iff.2 he
  refine ⟨(R + ‖p₀‖ + 1) / ‖e‖, by positivity, fun p hp ζ hζ hmem => ?_⟩
  have h1 := hR _ hmem
  rw [div_lt_iff₀ he0, ← norm_smul] at hζ
  have h2 : ‖p‖ ≤ ‖p₀‖ + 1 := by
    have := norm_sub_norm_le p p₀
    rw [mem_ball, dist_eq_norm] at hp; linarith
  have h3 := norm_sub_norm_le (ζ • e) (-p)
  rw [norm_neg, sub_neg_eq_add, add_comm (ζ • e)] at h3
  linarith

/-- The integrands are dominated by an integrable function. -/
theorem exists_dominating {F : Type*} [NormedAddCommGroup F] {φ : E → F} (hc : Continuous φ) (hs : HasCompactSupport φ)
    {e : E} (he : e ≠ 0) (p₀ : E) : ∃ b : ℂ → ℝ, Integrable b ∧ ∀ p ∈ ball p₀ 1, ∀ ζ : ℂ,
      ‖ζ⁻¹‖ * ‖φ (p + ζ • e)‖ ≤ b ζ := by
  obtain ⟨ρ, hρ, h⟩ := exists_radius hs he p₀
  obtain ⟨M, hM⟩ := hs.exists_bound_of_continuous hc
  refine ⟨(closedBall (0 : ℂ) ρ).indicator fun ζ => ‖ζ⁻¹‖ * M, ?_, fun p hp ζ => ?_⟩
  · rw [integrable_indicator_iff measurableSet_closedBall]
    exact ((locallyIntegrable_inv.integrableOn_isCompact (isCompact_closedBall 0 ρ)).norm).mul_const M
  · by_cases hζ : ζ ∈ closedBall (0 : ℂ) ρ
    · rw [indicator_of_mem hζ]
      exact mul_le_mul_of_nonneg_left (hM _) (norm_nonneg _)
    · rw [indicator_of_notMem hζ, image_eq_zero_of_notMem_tsupport (h p hp ζ (by simpa using hζ))]
      simp

theorem integrable_cauchy {F : Type*} [NormedAddCommGroup F] [NormedSpace ℂ F] {φ : E → F} (hc : Continuous φ)
    (hs : HasCompactSupport φ) {e : E} (he : e ≠ 0) (p : E) : Integrable fun ζ : ℂ => ζ⁻¹ • φ (p + ζ • e) := by
  obtain ⟨b, hb, h⟩ := exists_dominating hc hs he p
  refine hb.mono' ?_ (.of_forall fun ζ => by rw [norm_smul]; exact h p (mem_ball_self one_pos) ζ)
  exact measurable_inv.aestronglyMeasurable.smul (hc.comp (by fun_prop)).aestronglyMeasurable

theorem hasFDerivAt_cauchy {φ : E → ℂ} (hφ : ContDiff ℝ 1 φ) (hs : HasCompactSupport φ) {e : E} (he : e ≠ 0) (p : E) :
    HasFDerivAt (cauchy φ e) (∫ ζ : ℂ, ζ⁻¹ • fderiv ℝ φ (p + ζ • e)) p := by
  have hdc : Continuous (fderiv ℝ φ) := hφ.continuous_fderiv one_ne_zero
  have hds : HasCompactSupport (fderiv ℝ φ) := hs.fderiv ℝ
  obtain ⟨b, hb, h⟩ := exists_dominating hdc hds he p
  refine hasFDerivAt_integral_of_dominated_of_fderiv_le (𝕜 := ℝ) (F := fun p (ζ : ℂ) => ζ⁻¹ • φ (p + ζ • e))
    (F' := fun p (ζ : ℂ) => ζ⁻¹ • fderiv ℝ φ (p + ζ • e)) (s := ball p 1) (bound := b) (ball_mem_nhds p one_pos)
    (.of_forall fun q => (integrable_cauchy hφ.continuous hs he q).aestronglyMeasurable)
    (integrable_cauchy hφ.continuous hs he p) ?_ (.of_forall fun ζ q hq => ?_) hb (.of_forall fun ζ q _ => ?_)
  · exact measurable_inv.aestronglyMeasurable.smul (hdc.comp (by fun_prop)).aestronglyMeasurable
  · rw [norm_smul]; exact h q hq ζ
  · have h2 := (hφ.differentiable one_ne_zero (q + ζ • e)).hasFDerivAt
    have h3 := h2.comp q ((hasFDerivAt_id (𝕜 := ℝ) q).add_const (ζ • e))
    exact h3.const_smul ζ⁻¹

theorem dbarv_cauchy {φ : E → ℂ} (hφ : ContDiff ℝ 1 φ) (hs : HasCompactSupport φ) {e : E} (he : e ≠ 0) (v p : E) :
    dbarv (cauchy φ e) v p = ∫ ζ : ℂ, ζ⁻¹ • dbarv φ v (p + ζ • e) := by
  have hdc : Continuous (fderiv ℝ φ) := hφ.continuous_fderiv one_ne_zero
  have hds : HasCompactSupport (fderiv ℝ φ) := hs.fderiv ℝ
  have hint : Integrable fun ζ : ℂ => ζ⁻¹ • fderiv ℝ φ (p + ζ • e) := by
    obtain ⟨b, hb, h⟩ := exists_dominating hdc hds he p
    refine hb.mono' ?_ (.of_forall fun ζ => by rw [norm_smul]; exact h p (mem_ball_self one_pos) ζ)
    exact measurable_inv.aestronglyMeasurable.smul (hdc.comp (by fun_prop)).aestronglyMeasurable
  have h1 (w : E) : (∫ ζ : ℂ, ζ⁻¹ • fderiv ℝ φ (p + ζ • e)) w = ∫ ζ : ℂ, ζ⁻¹ * fderiv ℝ φ (p + ζ • e) w := by
    rw [ContinuousLinearMap.integral_apply hint]; rfl
  have h2 (w : E) : Integrable fun ζ : ℂ => ζ⁻¹ * fderiv ℝ φ (p + ζ • e) w :=
    (ContinuousLinearMap.apply ℝ ℂ w).integrable_comp hint
  rw [dbarv, (hasFDerivAt_cauchy hφ hs he p).fderiv, h1, h1, ← integral_const_mul,
    ← integral_add (h2 v) ((h2 _).const_mul I)]
  congr 1; ext ζ
  simp only [dbarv, smul_eq_mul]; ring

/-- The one dimensional Cauchy–Pompeiu formula on a line. -/
theorem integral_dbarv {φ : E → ℂ} (hφ : ContDiff ℝ 1 φ) (hs : HasCompactSupport φ) {e : E} (he : e ≠ 0) (p : E) :
    ∫ ζ : ℂ, ζ⁻¹ • dbarv φ e (p + ζ • e) = -(2 * π) * φ p := by
  have hl : ContDiff ℝ 1 fun ζ : ℂ => p + ζ • e := by fun_prop
  have h1 : ContDiff ℝ 1 fun ζ : ℂ => φ (p + ζ • e) := hφ.comp hl
  have h2 : HasCompactSupport fun ζ : ℂ => φ (p + ζ • e) := by
    obtain ⟨ρ, hρ, h⟩ := exists_radius hs he p
    refine HasCompactSupport.intro (isCompact_closedBall (0 : ℂ) ρ) fun ζ hζ => ?_
    exact image_eq_zero_of_notMem_tsupport (h p (mem_ball_self one_pos) ζ (by simpa using hζ))
  have h3 := integral_dbar h1 h2 0
  simp only [zero_smul, add_zero, sub_zero] at h3
  rw [← h3]
  congr 1; ext ζ
  have h4 : fderiv ℝ (fun ζ : ℂ => φ (p + ζ • e)) ζ = (fderiv ℝ φ (p + ζ • e)).comp
      ((ContinuousLinearMap.toSpanSingleton ℂ e).restrictScalars ℝ) := by
    have a1 : HasFDerivAt (fun ζ : ℂ => p + ζ • e) ((ContinuousLinearMap.toSpanSingleton ℂ e).restrictScalars ℝ) ζ :=
      (((ContinuousLinearMap.toSpanSingleton ℂ e).hasFDerivAt (x := ζ)).restrictScalars ℝ).const_add p
    exact ((hφ.differentiable one_ne_zero (p + ζ • e)).hasFDerivAt.comp ζ a1).fderiv
  rw [dbar, h4, dbarv]
  simp only [ContinuousLinearMap.comp_apply, ContinuousLinearMap.coe_restrictScalars',
    ContinuousLinearMap.toSpanSingleton_apply, one_smul, smul_eq_mul]
  rw [div_eq_inv_mul]

/-- Derivatives `∂̄` in two directions commute. -/
theorem dbarv_comm {g : E → ℂ} {p : E} (hg : ContDiffAt ℝ 2 g p) (v w : E) :
    dbarv (fun q => dbarv g v q) w p = dbarv (fun q => dbarv g w q) v p := by
  have hd : DifferentiableAt ℝ (fderiv ℝ g) p :=
    (hg.fderiv_right (m := 1) (by norm_num)).differentiableAt one_ne_zero
  have hsymm : ∀ a b, fderiv ℝ (fderiv ℝ g) p a b = fderiv ℝ (fderiv ℝ g) p b a := by
    refine second_derivative_symmetric_of_eventually (f := g) (f' := fderiv ℝ g) ?_ hd.hasFDerivAt
    filter_upwards [hg.eventually (by simp)] with q hq using (hq.differentiableAt (by simp)).hasFDerivAt
  have h1 (v w : E) : fderiv ℝ (fun q => dbarv g v q) p w =
      fderiv ℝ (fderiv ℝ g) p w v + I * fderiv ℝ (fderiv ℝ g) p w (I • v) := by
    have a1 (u : E) : HasFDerivAt (fun q => fderiv ℝ g q u)
        ((ContinuousLinearMap.apply ℝ ℂ u).comp (fderiv ℝ (fderiv ℝ g) p)) p :=
      (ContinuousLinearMap.apply ℝ ℂ u).hasFDerivAt.comp p hd.hasFDerivAt
    have a2 := (a1 v).add ((a1 (I • v)).const_mul I)
    have a3 := DFunLike.congr_fun a2.fderiv w
    exact a3
  rw [dbarv, dbarv, h1, h1, h1, h1, hsymm w v, hsymm w (I • v), hsymm (I • w) v, hsymm (I • w) (I • v)]
  ring

/-! ### The theorem -/

variable [FiniteDimensional ℂ E]

theorem exists_cutoff {K G : Set E} (hK : IsCompact K) (hG : IsOpen G) (hKG : K ⊆ G) :
    ∃ χ : E → ℝ, ContDiff ℝ ∞ χ ∧ HasCompactSupport χ ∧ tsupport χ ⊆ G ∧ ∀ᶠ x in 𝓝ˢ K, χ x = 1 := by
  haveI : FiniteDimensional ℝ E := Module.Finite.trans ℂ E
  haveI : ProperSpace E := FiniteDimensional.proper ℂ E
  obtain ⟨L, hL, hKL, hLG⟩ := exists_compact_between hK hG hKG
  obtain ⟨χ, h1, h2, -⟩ := exists_contMDiffMap_one_nhds_of_subset_interior (n := (⊤ : ℕ∞)) (modelWithCornersSelf ℝ E)
    hK.isClosed hKL
  have h3 : tsupport χ ⊆ L := closure_minimal (fun x hx => by
    by_contra hxL; exact hx (h2 x hxL)) hL.isClosed
  exact ⟨χ, contMDiff_iff_contDiff.1 χ.contMDiff, hL.of_isClosed_subset (isClosed_tsupport _) h3, h3.trans hLG, h1⟩

/-- Q383238, **Hartogs's extension theorem**: let `E` be a complex vector space of finite dimension at least two (for
example `ℂⁿ` with `n ≥ 2`), let `G` be an open subset of `E` and `K` a compact subset of `G` such that `G \ K` is
connected. Then every holomorphic function `f` on `G \ K` has an extension to a holomorphic function on `G`, and the
extension is unique. -/
theorem hartogs (hdim : 2 ≤ Module.finrank ℂ E) {G K : Set E} (hG : IsOpen G) (hK : IsCompact K) (hKG : K ⊆ G)
    (hconn : IsConnected (G \ K)) {f : E → ℂ} (hf : DifferentiableOn ℂ f (G \ K)) :
    ∃ F : E → ℂ, (DifferentiableOn ℂ F G ∧ EqOn F f (G \ K)) ∧
      ∀ F' : E → ℂ, DifferentiableOn ℂ F' G → EqOn F' f (G \ K) → EqOn F' F G := by
  classical
  haveI : FiniteDimensional ℝ E := Module.Finite.trans ℂ E
  haveI : ProperSpace E := FiniteDimensional.proper ℂ E
  have hGK : IsOpen (G \ K) := hG.sdiff hK.isClosed
  haveI : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℂ) (by omega)
  obtain ⟨e, he⟩ := exists_ne (0 : E)
  -- uniqueness
  have huniq (F F' : E → ℂ) (h1 : DifferentiableOn ℂ F G) (h2 : EqOn F f (G \ K)) (h1' : DifferentiableOn ℂ F' G)
      (h2' : EqOn F' f (G \ K)) : EqOn F' F G := by
    let Δ : E → ℂ := G.indicator fun x => F' x - F x
    have hΔ0 : ∀ x ∉ K, Δ x = 0 := fun x hx => by
      by_cases hxG : x ∈ G
      · simp only [Δ, indicator_of_mem hxG, h2 ⟨hxG, hx⟩, h2' ⟨hxG, hx⟩, sub_self]
      · simp only [Δ, indicator_of_notMem hxG]
    have hΔ : Differentiable ℂ Δ := fun x => by
      by_cases hxG : x ∈ G
      · have h3 : DifferentiableAt ℂ (fun x => F' x - F x) x :=
          (h1'.differentiableAt (hG.mem_nhds hxG)).sub (h1.differentiableAt (hG.mem_nhds hxG))
        refine h3.congr_of_eventuallyEq ?_
        filter_upwards [hG.mem_nhds hxG] with y hy using indicator_of_mem hy _
      · have h3 : Δ =ᶠ[𝓝 x] fun _ => 0 := by
          filter_upwards [hK.isClosed.isOpen_compl.mem_nhds fun h => hxG (hKG h)] with y hy using hΔ0 y hy
        exact (differentiableAt_const _).congr_of_eventuallyEq h3
    intro x hx
    obtain ⟨M, hM⟩ := (HasCompactSupport.intro hK hΔ0).exists_bound_of_continuous hΔ.continuous
    obtain ⟨y, hy⟩ : ∃ y, y ∉ K := by
      by_contra h; push Not at h
      exact noncompact_univ E (by rwa [← eq_univ_of_forall h])
    have h4 := hΔ.apply_eq_apply_of_bounded (isBounded_iff_forall_norm_le.2 ⟨M, by rintro _ ⟨z, rfl⟩; exact hM z⟩) x y
    rw [hΔ0 y hy] at h4
    simp only [Δ, indicator_of_mem hx] at h4
    exact sub_eq_zero.1 h4
  suffices h : ∃ F : E → ℂ, DifferentiableOn ℂ F G ∧ EqOn F f (G \ K) by
    obtain ⟨F, h1, h2⟩ := h
    exact ⟨F, ⟨h1, h2⟩, fun F' h1' h2' => huniq F F' h1 h2 h1' h2'⟩
  rcases K.eq_empty_or_nonempty with rfl | ⟨k₀, hk₀⟩
  · exact ⟨f, by simpa using hf, fun x _ => rfl⟩
  -- the cut-off function
  obtain ⟨χ, hχ, hχs, hχG, hχ1⟩ := exists_cutoff hK hG hKG
  set L := tsupport χ with hL
  have hLc : IsCompact L := hχs
  have hKL : K ⊆ L := fun x hx => subset_tsupport _ (by
    rw [Function.mem_support, hχ1.self_of_nhdsSet x hx]; exact one_ne_zero)
  let g : E → ℂ := fun x => ((1 - χ x : ℝ) : ℂ) * f x
  have hgK (x : E) (hx : x ∈ K) : g =ᶠ[𝓝 x] fun _ => 0 := by
    filter_upwards [hχ1.filter_mono (nhds_le_nhdsSet hx)] with y hy
    simp only [g, hy]; simp
  have hgL (x : E) (hx : x ∉ L) : g =ᶠ[𝓝 x] f := by
    filter_upwards [(isClosed_tsupport χ).isOpen_compl.mem_nhds hx] with y hy
    simp only [g, image_eq_zero_of_notMem_tsupport hy]; simp
  have hfr : ContDiffOn ℝ 3 f (G \ K) := (SeveralVariables.contDiffOn hGK hf 3).restrict_scalars ℝ
  have hgs (x : E) (hx : x ∈ G) : ContDiffAt ℝ 3 g x := by
    by_cases hxK : x ∈ K
    · exact contDiffAt_const.congr_of_eventuallyEq (hgK x hxK)
    · have a1 : ContDiffAt ℝ 3 (fun x => ((1 - χ x : ℝ) : ℂ)) x :=
        ofRealCLM.contDiff.contDiffAt.comp x
          (contDiffAt_const.sub ((hχ.of_le (WithTop.coe_le_coe.2 (le_top : (3 : ℕ∞) ≤ ⊤))).contDiffAt))
      exact a1.mul (hfr.contDiffAt (hGK.mem_nhds ⟨hx, hxK⟩))
  -- the right side of the equation
  let η : E → E → ℂ := fun v => G.indicator fun x => dbarv g v x
  have hηG (v x : E) (hx : x ∈ G) : η v =ᶠ[𝓝 x] fun y => dbarv g v y := by
    filter_upwards [hG.mem_nhds hx] with y hy using indicator_of_mem hy _
  have hη0 (v x : E) (hx : x ∉ L) : η v x = 0 := by
    by_cases hxG : x ∈ G
    · simp only [η, indicator_of_mem hxG]
      rw [dbarv_congr (hgL x hx)]
      exact dbarv_eq_zero (hf.differentiableAt (hGK.mem_nhds ⟨hxG, fun h => hx (hKL h)⟩)) v
    · exact indicator_of_notMem hxG _
  have hη0' (v x : E) (hx : x ∉ L) : η v =ᶠ[𝓝 x] fun _ => 0 := by
    filter_upwards [(isClosed_tsupport χ).isOpen_compl.mem_nhds hx] with y hy using hη0 v y hy
  have hηs (v : E) : HasCompactSupport (η v) := HasCompactSupport.intro hLc (hη0 v)
  have hηc (v : E) : ContDiff ℝ 1 (η v) := contDiff_iff_contDiffAt.2 fun x => by
    by_cases hxL : x ∈ L
    · refine ContDiffAt.congr_of_eventuallyEq ?_ (hηG v x (hχG hxL))
      have h1 : ContDiffAt ℝ 1 (fderiv ℝ g) x := ((hgs x (hχG hxL)).fderiv_right (m := 2) (by norm_num)).of_le (by norm_num)
      exact (h1.clm_apply contDiffAt_const).add (contDiffAt_const.mul (h1.clm_apply contDiffAt_const))
    · exact contDiffAt_const.congr_of_eventuallyEq (hη0' v x hxL)
  have hηcomm (v w x : E) : dbarv (η v) w x = dbarv (η w) v x := by
    by_cases hxL : x ∈ L
    · rw [dbarv_congr (hηG v x (hχG hxL)), dbarv_congr (hηG w x (hχG hxL))]
      exact dbarv_comm ((hgs x (hχG hxL)).of_le (by norm_num)) v w
    · rw [dbarv_congr (hη0' v x hxL), dbarv_congr (hη0' w x hxL)]
      rw [dbarv_eq_zero (differentiableAt_const _), dbarv_eq_zero (differentiableAt_const _)]
  -- the solution of the equation
  let u : E → ℂ := cauchy (η e) e
  have hud (x : E) : DifferentiableAt ℝ u x := (hasFDerivAt_cauchy (hηc e) (hηs e) he x).differentiableAt
  have hu (v x : E) : dbarv u v x = -(2 * π) * η v x := by
    rw [dbarv_cauchy (hηc e) (hηs e) he, ← integral_dbarv (hηc v) (hηs v) he x]
    congr 1; ext ζ; rw [hηcomm e v]
  let F : E → ℂ := fun x => g x + (2 * π : ℂ)⁻¹ * u x
  have hpi : (2 * π : ℂ) ≠ 0 := by exact_mod_cast Real.two_pi_pos.ne'
  have hF : DifferentiableOn ℂ F G := fun x hx => by
    have hgd : DifferentiableAt ℝ g x := (hgs x hx).differentiableAt (by simp)
    have h1 := hgd.hasFDerivAt.add ((hud x).hasFDerivAt.const_mul (2 * π : ℂ)⁻¹)
    refine (differentiableAt_of_dbarv h1.differentiableAt fun v => ?_).differentiableWithinAt
    have h2 : dbarv F v x = dbarv g v x + (2 * π : ℂ)⁻¹ * dbarv u v x := by
      have h3 (w : E) : fderiv ℝ F x w = fderiv ℝ g x w + (2 * π : ℂ)⁻¹ * fderiv ℝ u x w :=
        DFunLike.congr_fun h1.fderiv w
      simp only [dbarv, h3]; ring
    change dbarv F v x = 0
    rw [h2, hu]
    simp only [η, indicator_of_mem hx]
    field_simp; ring
  refine ⟨F, hF, ?_⟩
  -- a linear functional that vanishes in the direction `e`
  obtain ⟨ℓ₀, hℓ0, hℓe⟩ : ∃ ℓ : E →ₗ[ℂ] ℂ, ℓ ≠ 0 ∧ ℓ e = 0 := by
    have h1 : (ℂ ∙ e) < ⊤ := by
      refine lt_top_iff_ne_top.2 fun h => ?_
      have h2 := finrank_span_singleton (K := ℂ) he
      rw [h, finrank_top] at h2; omega
    obtain ⟨ℓ, h3, h4⟩ := Submodule.exists_le_ker_of_lt_top _ h1
    exact ⟨ℓ, h3, h4 (Submodule.mem_span_singleton_self e)⟩
  let ℓ : E →L[ℂ] ℂ := LinearMap.toContinuousLinearMap ℓ₀
  have hℓe' : ℓ e = 0 := hℓe
  obtain ⟨w, hw⟩ : ∃ w, ℓ w ≠ 0 := by
    by_contra h; push Not at h
    exact hℓ0 (LinearMap.ext h)
  obtain ⟨q, hqL, hq⟩ := hLc.exists_isMaxOn ⟨k₀, hKL hk₀⟩ (ℓ.continuous.norm.continuousOn)
  set V : Set E := {x | ‖ℓ q‖ < ‖ℓ x‖} with hV
  have hVo : IsOpen V := isOpen_lt continuous_const ℓ.continuous.norm
  have hVL (x : E) (hx : x ∈ V) : x ∉ L := fun h => not_lt.2 (show ‖ℓ x‖ ≤ ‖ℓ q‖ from hq h) hx
  have huV (x : E) (hx : x ∈ V) : u x = 0 := by
    have h1 (ζ : ℂ) : η e (x + ζ • e) = 0 := by
      refine hη0 e _ (hVL _ ?_)
      change ‖ℓ q‖ < ‖ℓ (x + ζ • e)‖
      rw [map_add, map_smul, hℓe', smul_zero, add_zero]; exact hx
    simp only [u, cauchy, h1, smul_zero, integral_zero]
  -- a point near `q` outside the slab
  obtain ⟨y, hyV, hyG⟩ : ∃ y, y ∈ V ∧ y ∈ G := by
    obtain ⟨c, hc⟩ : ∃ c : ℂ, ∀ t : ℝ, 0 < t → ‖ℓ q‖ < ‖ℓ q + t * c * ℓ w‖ := by
      by_cases h0 : ℓ q = 0
      · refine ⟨1, fun t ht => ?_⟩
        rw [h0, norm_zero, zero_add, norm_pos_iff, mul_one]
        exact mul_ne_zero (ofReal_ne_zero.2 ht.ne') hw
      · refine ⟨ℓ q / ℓ w, fun t ht => ?_⟩
        have h1 : ℓ q + t * (ℓ q / ℓ w) * ℓ w = ((1 + t : ℝ) : ℂ) * ℓ q := by field_simp; push_cast; ring
        rw [h1, norm_mul, norm_real, Real.norm_of_nonneg (by positivity)]
        have := norm_pos_iff.2 h0
        nlinarith
    have h1 : Tendsto (fun t : ℝ => q + ((t : ℂ) * c) • w) (𝓝[>] 0) (𝓝 q) := by
      have h2 : Continuous fun t : ℝ => q + ((t : ℂ) * c) • w := by fun_prop
      have h3 := (h2.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
      simpa using h3
    obtain ⟨t, ht, ht0⟩ := ((h1.eventually (hG.mem_nhds (hχG hqL))).and self_mem_nhdsWithin).exists
    refine ⟨_, ?_, ht⟩
    change ‖ℓ q‖ < ‖ℓ (q + ((t : ℂ) * c) • w)‖
    rw [map_add, map_smul, smul_eq_mul]
    exact hc t ht0
  have hyK : y ∉ K := fun h => hVL y hyV (hKL h)
  have hzero : EqOn (fun x => F x - f x) 0 (G \ K) := by
    refine SeveralVariables.eqOn_zero hGK hconn.isPreconnected ((hF.mono sdiff_subset).sub hf) ⟨hyG, hyK⟩ ?_
    filter_upwards [hVo.mem_nhds hyV, hgL y (hVL y hyV)] with x hx hgx
    simp only [F, huV x hx, hgx]; simp
  exact fun x hx => sub_eq_zero.1 (hzero hx)

end Thousand.Hartogs
