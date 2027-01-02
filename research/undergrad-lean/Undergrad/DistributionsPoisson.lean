import Mathlib
import Undergrad.DistributionsLaplace

/-!
# Uniqueness for the Poisson equation

Entry 131 of the undergraduate list.
-/

open MeasureTheory Filter Topology Set Module Metric
open InnerProductSpace Laplacian

set_option linter.unusedSectionVars false

namespace Undergrad.Laplace

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- At a local maximum the second derivative in every direction is `≤ 0`. -/
lemma second_deriv_nonpos {v : E → ℝ} (hv : ContDiff ℝ 2 v) {z : E} (hz : IsLocalMax v z) (e : E) :
    fderiv ℝ (fun y => fderiv ℝ v y e) z e ≤ 0 := by
  by_contra hcon
  push Not at hcon
  have hl : ∀ s : ℝ, HasDerivAt (fun s : ℝ => z + s • e) e s := fun s => by
    simpa using ((hasDerivAt_id s).smul_const e).const_add z
  have h1 : ∀ s : ℝ, HasDerivAt (fun s : ℝ => v (z + s • e)) (fderiv ℝ v (z + s • e) e) s :=
    fun s => ((hv.differentiable (by simp) _).hasFDerivAt).comp_hasDerivAt s (hl s)
  have h2 : HasDerivAt (fun s : ℝ => fderiv ℝ v (z + s • e) e)
      (fderiv ℝ (fun y => fderiv ℝ v y e) z e) 0 := by
    have := (((contDiff_partial hv e).differentiable (by simp) (z + (0 : ℝ) • e)).hasFDerivAt
      ).comp_hasDerivAt (0 : ℝ) (hl 0)
    rw [zero_smul, add_zero] at this
    exact this
  have hd : deriv (fun s : ℝ => v (z + s • e)) = fun s : ℝ => fderiv ℝ v (z + s • e) e :=
    funext fun s => (h1 s).deriv
  have hmax : IsLocalMax (fun s : ℝ => v (z + s • e)) 0 := by
    have hc : Tendsto (fun s : ℝ => z + s • e) (𝓝 0) (𝓝 z) := by
      simpa using (hl 0).continuousAt.tendsto
    have := hc.eventually hz
    simpa [IsLocalMax, IsMaxFilter] using this
  have hmin : IsLocalMin (fun s : ℝ => v (z + s • e)) 0 := by
    refine isLocalMin_of_deriv_deriv_pos ?_ hmax.deriv_eq_zero (h1 0).continuousAt
    rw [hd, h2.deriv]; exact hcon
  have hconst : (fun s : ℝ => v (z + s • e)) =ᶠ[𝓝 0] fun _ => v (z + (0 : ℝ) • e) := by
    filter_upwards [hmax, hmin] with s h3 h4 using le_antisymm h3 h4
  have h5 := hconst.deriv.deriv_eq
  rw [hd, h2.deriv] at h5
  simp at h5
  exact hcon.ne' h5

/-- **Maximum principle**: a harmonic `C²` function on `E`, `dim E ≥ 1`, that tends to `0` at
infinity is `≤ 0`. -/
lemma harmonic_nonpos (hd : 1 ≤ finrank ℝ E) {w : E → ℝ} (hw : ContDiff ℝ 2 w)
    (hΔ : ∀ x, (Δ w) x = 0) (h0 : Tendsto w (cocompact E) (𝓝 0)) (x₀ : E) : w x₀ ≤ 0 := by
  by_contra hcon
  push Not at hcon
  set m := w x₀ with hm
  obtain ⟨R₀, hR₀⟩ : ∃ R, ∀ x : E, R ≤ ‖x‖ → w x < m / 2 := by
    have h1 := h0.eventually (gt_mem_nhds (show (0 : ℝ) < m / 2 by positivity))
    rw [← cobounded_eq_cocompact, ← comap_norm_atTop, eventually_comap] at h1
    obtain ⟨R, hR⟩ := eventually_atTop.1 h1
    exact ⟨R, fun x hx => hR _ hx x rfl⟩
  set R := max R₀ (‖x₀‖ + 1)
  have hR1 : 1 ≤ R := le_trans (by linarith [norm_nonneg x₀]) (le_max_right _ _)
  set ε := m / (2 * R ^ 2) with hε
  have hεp : 0 < ε := by positivity
  have hεR : ε * R ^ 2 = m / 2 := by rw [hε]; field_simp
  have hq : ContDiff ℝ 2 fun x : E => ε * ‖x‖ ^ 2 := contDiff_const.mul (contDiff_norm_sq ℝ)
  set v : E → ℝ := fun x => w x + ε * ‖x‖ ^ 2 with hv
  have hvc : ContDiff ℝ 2 v := hw.add hq
  have hx₀ : x₀ ∈ closedBall (0 : E) R := by
    rw [mem_closedBall_zero_iff]; exact le_trans (by linarith) (le_max_right R₀ _)
  obtain ⟨z, hz, hzmax⟩ := (isCompact_closedBall (0 : E) R).exists_isMaxOn ⟨x₀, hx₀⟩
    hvc.continuous.continuousOn
  have hvz : m ≤ v z := le_trans (by simp only [hv]; nlinarith [sq_nonneg ‖x₀‖]) (hzmax hx₀)
  have hzR : ‖z‖ < R := by
    refine lt_of_le_of_ne (mem_closedBall_zero_iff.1 hz) fun h => ?_
    have h1 := hR₀ z (h ▸ le_max_left _ _)
    simp only [hv, h, hεR] at hvz
    linarith
  have hloc : IsLocalMax v z :=
    hzmax.isLocalMax (mem_of_superset (isOpen_ball.mem_nhds (mem_ball_zero_iff.2 hzR))
      ball_subset_closedBall)
  set b := stdOrthonormalBasis ℝ E
  have hsum : ∑ i, fderiv ℝ (fun y => fderiv ℝ v y (b i)) z (b i) ≤ 0 :=
    Finset.sum_nonpos fun i _ => second_deriv_nonpos hvc hloc _
  have hone : ∀ i, fderiv ℝ (fun y => fderiv ℝ v y (b i)) z (b i) =
      fderiv ℝ (fun y => fderiv ℝ w y (b i)) z (b i) + 2 * ε := fun i => by
    have e1 : (fun y => fderiv ℝ v y (b i)) =
        fun y => fderiv ℝ w y (b i) + 2 * ε * inner ℝ y (b i) := funext fun y => by
      have h1 : HasFDerivAt v (fderiv ℝ w y + ε • (2 • innerSL ℝ y)) y :=
        (hw.differentiable (by simp) y).hasFDerivAt.add
          ((hasStrictFDerivAt_norm_sq y).hasFDerivAt.const_mul ε)
      rw [h1.fderiv]; simp; ring
    have h2 : HasFDerivAt (fun y : E => 2 * ε * inner ℝ y (b i))
        ((2 * ε) • innerSL ℝ (b i)) z := by
      have := ((innerSL ℝ (b i)).hasFDerivAt (x := z)).const_mul (2 * ε)
      refine this.congr_of_eventuallyEq (Eventually.of_forall fun y => ?_)
      simp [real_inner_comm]
    have h3 := ((contDiff_partial hw (b i)).differentiable (by simp) z).hasFDerivAt.add h2
    rw [e1]
    refine (congrArg (fun L : E →L[ℝ] ℝ => L (b i)) h3.fderiv).trans ?_
    simp [b.orthonormal.1 i]
  rw [Finset.sum_congr rfl fun i _ => hone i, Finset.sum_add_distrib, ← laplacian_eq_sum hw, hΔ]
    at hsum
  have hdR : (1 : ℝ) ≤ finrank ℝ E := by exact_mod_cast hd
  simp at hsum
  nlinarith

/-- Entry 131, **uniqueness**: on a Euclidean space of dimension `≥ 1`, two `C²` solutions of the
Poisson equation `Δu = f` whose difference tends to `0` at infinity are equal. In particular there
is at most one solution that tends to `0` at infinity. Without a condition at infinity, uniqueness
fails, since any harmonic function can be added. -/
theorem poisson_unique (hd : 1 ≤ finrank ℝ E) {u v f : E → ℝ} (hu : ContDiff ℝ 2 u)
    (hv : ContDiff ℝ 2 v) (hΔu : ∀ x, (Δ u) x = f x) (hΔv : ∀ x, (Δ v) x = f x)
    (h : Tendsto (fun x => u x - v x) (cocompact E) (𝓝 0)) : u = v := by
  have key : ∀ {a b : E → ℝ}, ContDiff ℝ 2 a → ContDiff ℝ 2 b → (∀ x, (Δ a) x = f x) →
      (∀ x, (Δ b) x = f x) → ∀ x, (Δ (a - b)) x = 0 := fun {a b} ha hb h1 h2 x => by
    rw [ha.contDiffAt.laplacian_sub hb.contDiffAt, h1, h2, sub_self]
  funext x
  have h1 := harmonic_nonpos hd (hu.sub hv) (key hu hv hΔu hΔv) h x
  have h' : Tendsto (v - u) (cocompact E) (𝓝 0) := by
    have := h.neg
    rw [neg_zero] at this
    exact this.congr fun x => neg_sub _ _
  have h2 := harmonic_nonpos hd (hv.sub hu) (key hv hu hΔv hΔu) h' x
  linarith

/-- In dimension `≥ 3` the fundamental solution tends to `0` at infinity. -/
lemma tendsto_newton (hd : 3 ≤ finrank ℝ E) :
    Tendsto (newton (E := E)) (cocompact E) (𝓝 0) := by
  have h2 : finrank ℝ E ≠ 2 := by omega
  have h3 : (3 : ℝ) ≤ finrank ℝ E := by exact_mod_cast hd
  have h := ((tendsto_rpow_neg_atTop (y := (finrank ℝ E - 2 : ℝ)) (by linarith)).comp
    (tendsto_norm_cocompact_atTop (E := E))).const_mul (-((finrank ℝ E - 2) * sphereArea E)⁻¹)
  rw [mul_zero] at h
  refine h.congr fun x => ?_
  simp [newton, h2, neg_sub]

/-- In dimension `≥ 3` the Newtonian potential of a continuous compactly supported function tends
to `0` at infinity. -/
lemma tendsto_potential (hd : 3 ≤ finrank ℝ E) {f : E → ℝ} (hf : Continuous f)
    (hc : HasCompactSupport f) : Tendsto (potential f) (cocompact E) (𝓝 0) := by
  obtain ⟨R, hR⟩ := hc.isCompact.isBounded.subset_closedBall (0 : E)
  have hfi : Integrable f := hf.integrable_of_hasCompactSupport hc
  set I := ∫ y, ‖f y‖ with hI
  have hI0 : 0 ≤ I := integral_nonneg fun _ => norm_nonneg _
  rw [Metric.tendsto_nhds]
  intro ε hε
  have hδ : 0 < ε / (I + 1) := by positivity
  obtain ⟨M, hM⟩ : ∃ M, ∀ y : E, M ≤ ‖y‖ → ‖newton y‖ < ε / (I + 1) := by
    have h1 := (Metric.tendsto_nhds.1 (tendsto_newton hd)) _ hδ
    rw [← cobounded_eq_cocompact, ← comap_norm_atTop, eventually_comap] at h1
    obtain ⟨R, hR⟩ := eventually_atTop.1 h1
    exact ⟨R, fun x hx => by simpa using hR _ hx x rfl⟩
  filter_upwards [(tendsto_norm_cocompact_atTop (E := E)).eventually_ge_atTop (M + R)] with x hx
  rw [dist_zero_right]
  have hb : ∀ y, ‖newton y * f (x - y)‖ ≤ ε / (I + 1) * ‖f (x - y)‖ := fun y => by
    by_cases h0 : f (x - y) = 0
    · simp [h0]
    · rw [norm_mul]
      have h1 : ‖x - y‖ ≤ R := mem_closedBall_zero_iff.1 (hR (subset_tsupport _ h0))
      have h2 : M ≤ ‖y‖ := by
        have := norm_sub_norm_le x y
        linarith
      gcongr
      exact (hM y h2).le
  have hi2 : Integrable fun y => ε / (I + 1) * ‖f (x - y)‖ :=
    ((hfi.comp_sub_left x).norm).const_mul _
  calc ‖potential f x‖ ≤ ∫ y, ε / (I + 1) * ‖f (x - y)‖ :=
        norm_integral_le_of_norm_le hi2 (ae_of_all _ hb)
    _ = ε / (I + 1) * I := by
        rw [integral_const_mul, integral_sub_left_eq_self (fun y => ‖f y‖) volume x]
    _ < ε := by rw [div_mul_eq_mul_div, div_lt_iff₀ (by positivity)]; nlinarith

/-- Entry 131, **existence and uniqueness for the Poisson equation in dimension `≥ 3`**: for `f` of
class `C²` with compact support, the Newtonian potential of `f` is the unique `C²` function `u` on
`E` such that `Δu = f` and `u → 0` at infinity. -/
theorem poisson_existsUnique (hd : 3 ≤ finrank ℝ E) {f : E → ℝ} (hf : ContDiff ℝ 2 f)
    (hc : HasCompactSupport f) :
    (ContDiff ℝ 2 (potential f) ∧ (∀ x, (Δ (potential f)) x = f x) ∧
      Tendsto (potential f) (cocompact E) (𝓝 0)) ∧
    ∀ u : E → ℝ, ContDiff ℝ 2 u → (∀ x, (Δ u) x = f x) → Tendsto u (cocompact E) (𝓝 0) →
      u = potential f := by
  obtain ⟨h1, h2'⟩ := laplacian_potential (by omega) hf hc
  have h2 := congrFun h2'
  have h3 := tendsto_potential hd hf.continuous hc
  refine ⟨⟨h1, h2, h3⟩, fun u hu hΔ h0 => poisson_unique (by omega) hu h1 hΔ h2 ?_⟩
  simpa using h0.sub h3

end Undergrad.Laplace
