import Mathlib.Analysis.Convex.Deriv
import Mathlib.Analysis.Convex.Continuous
import Mathlib.Analysis.Calculus.Rademacher
import Mathlib.Analysis.LocallyConvex.Separation
import Mathlib.Analysis.Convex.Caratheodory
import Mathlib.Topology.Order.Compact
import Thousand.Geometry2PointSets

/-! # Danskin's theorem -/

open Filter Topology Set Function

namespace Thousand.Danskin

variable {E Z : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [TopologicalSpace Z]

/-- The set `Z₀(x)` of maximizing points. -/
def maximizers (φ : E → Z → ℝ) (x : E) : Set Z := {z | ∀ z', φ x z' ≤ φ x z}

/-- The function `f(x) = max_z φ(x, z)`. -/
noncomputable def maxFun (φ : E → Z → ℝ) (x : E) : ℝ := ⨆ z, φ x z

/-- The subdifferential of a real function at a point. -/
def subdifferential (f : E → ℝ) (x : E) : Set (E →L[ℝ] ℝ) := {p | ∀ y, f x + p (y - x) ≤ f y}

section
variable [CompactSpace Z] [Nonempty Z] {φ : E → Z → ℝ}

lemma cont_right (hφ : Continuous (uncurry φ)) (x : E) : Continuous (φ x) := hφ.comp (by fun_prop : Continuous fun z => (x, z))

lemma exists_maximizer (hφ : Continuous (uncurry φ)) (x : E) : ∃ z, z ∈ maximizers φ x := by
  obtain ⟨z, -, hz⟩ := isCompact_univ.exists_isMaxOn univ_nonempty (cont_right hφ x).continuousOn
  exact ⟨z, fun z' => hz (mem_univ z')⟩

lemma le_maxFun (hφ : Continuous (uncurry φ)) (x : E) (z : Z) : φ x z ≤ maxFun φ x :=
  le_ciSup (isCompact_range (cont_right hφ x)).bddAbove z

lemma maxFun_eq (hφ : Continuous (uncurry φ)) {x : E} {z : Z} (hz : z ∈ maximizers φ x) : maxFun φ x = φ x z :=
  le_antisymm (ciSup_le hz) (le_maxFun hφ x z)

/-- The maximum of convex functions is convex. -/
theorem convex_maxFun (hφ : Continuous (uncurry φ)) (hc : ∀ z, ConvexOn ℝ univ fun x => φ x z) :
    ConvexOn ℝ univ (maxFun φ) := by
  refine ⟨convex_univ, fun x _ y _ a b ha hb hab => ciSup_le fun z => ?_⟩
  refine ((hc z).2 trivial trivial ha hb hab).trans ?_
  exact add_le_add (mul_le_mul_of_nonneg_left (le_maxFun hφ x z) ha) (mul_le_mul_of_nonneg_left (le_maxFun hφ y z) hb)

lemma convex_line {f : E → ℝ} (hf : ConvexOn ℝ univ f) (x y : E) : ConvexOn ℝ univ fun t : ℝ => f (x + t • y) := by
  refine ⟨convex_univ, fun s _ t _ a b ha hb hab => ?_⟩
  have h := hf.2 (mem_univ (x + s • y)) (mem_univ (x + t • y)) ha hb hab
  rw [show a • (x + s • y) + b • (x + t • y) = (a + b) • x + (a • s + b • t) • y by
    simp only [smul_eq_mul]; module, hab, one_smul] at h
  exact h

lemma slope_le {g : ℝ → ℝ} (hg : ConvexOn ℝ univ g) {s t : ℝ} (hs : 0 < s) (hst : s ≤ t) :
    (g s - g 0) * t ≤ (g t - g 0) * s := by
  have ht : 0 < t := hs.trans_le hst
  have h := hg.2 (mem_univ 0) (mem_univ t) (sub_nonneg.2 ((div_le_one ht).2 hst)) (div_nonneg hs.le ht.le) (by ring)
  rw [smul_zero, zero_add, smul_eq_mul, smul_eq_mul, smul_eq_mul, div_mul_cancel₀ _ ht.ne'] at h
  have h2 := mul_le_mul_of_nonneg_right h ht.le
  have h3 : ((1 - s / t) * g 0 + s / t * g t) * t = (t - s) * g 0 + s * g t := by field_simp
  rw [h3] at h2
  linarith

/-- A right derivative of a convex function at `0` is a lower bound for the difference quotients. -/
lemma deriv_le {g : ℝ → ℝ} (hg : ConvexOn ℝ univ g) {L : ℝ} (hL : HasDerivWithinAt g L (Ioi 0) 0) {t : ℝ} (ht : 0 < t) :
    L * t ≤ g t - g 0 := by
  have h := (hasDerivWithinAt_iff_tendsto_slope' (by simp)).1 hL
  rw [← le_div_iff₀ ht]
  refine le_of_tendsto h ?_
  filter_upwards [Ioc_mem_nhdsGT ht] with s hs
  rw [slope_def_field, sub_zero, div_le_div_iff₀ hs.1 ht]
  exact slope_le hg hs.1 hs.2

lemma le_deriv {g : ℝ → ℝ} {L c : ℝ} (hL : HasDerivWithinAt g L (Ioi 0) 0) (h : ∀ t, 0 < t → c * t ≤ g t - g 0) :
    c ≤ L := by
  refine ge_of_tendsto ((hasDerivWithinAt_iff_tendsto_slope' (by simp)).1 hL) ?_
  filter_upwards [self_mem_nhdsWithin] with s hs
  rw [slope_def_field, sub_zero, le_div_iff₀ hs]
  exact h s hs

/-- **Danskin's theorem, directional derivatives.** -/
theorem directional (hφ : Continuous (uncurry φ)) (hc : ∀ z, ConvexOn ℝ univ fun x => φ x z) (x y : E) {d : Z → ℝ}
    (hd : ∀ z ∈ maximizers φ x, HasDerivWithinAt (fun t : ℝ => φ (x + t • y) z) (d z) (Ioi 0) 0) :
    ∃ z ∈ maximizers φ x, (∀ z' ∈ maximizers φ x, d z' ≤ d z) ∧
      HasDerivWithinAt (fun t : ℝ => maxFun φ (x + t • y)) (d z) (Ioi 0) 0 := by
  set v : ℝ → ℝ := fun t => maxFun φ (x + t • y) with hv
  have hvc : ConvexOn ℝ univ v := convex_line (convex_maxFun hφ hc) x y
  obtain ⟨L, hL⟩ : ∃ L, HasDerivWithinAt v L (Ioi 0) 0 :=
    ⟨_, (hvc.differentiableWithinAt_Ioi_of_mem_interior (x := 0) (by simp)).hasDerivWithinAt⟩
  have hv0 : v 0 = maxFun φ x := by simp [hv]
  have hle : ∀ z ∈ maximizers φ x, d z ≤ L := by
    intro z hz
    refine le_deriv hL fun t ht => ?_
    have h1 := deriv_le (convex_line (hc z) x y) (hd z hz) ht
    have h2 := le_maxFun hφ (x + t • y) z
    rw [hv0, maxFun_eq hφ hz]
    simp only [zero_smul, add_zero] at h1
    exact h1.trans (by linarith)
  choose u hu using fun t : ℝ => exists_maximizer hφ (x + t • y)
  let F : Ultrafilter ℝ := Ultrafilter.of (𝓝[>] (0 : ℝ))
  have hF : (F : Filter ℝ) ≤ 𝓝[>] 0 := Ultrafilter.of_le _
  obtain ⟨z, -, hz⟩ := isCompact_univ.ultrafilter_le_nhds (F.map u) (by simp)
  have hut : Tendsto u F (𝓝 z) := hz
  have hlim (s : ℝ) : Tendsto (fun t => φ (x + s • y) (u t)) F (𝓝 (φ (x + s • y) z)) :=
    ((cont_right hφ _).tendsto z).comp hut
  have hlim0 : Tendsto (fun t => φ x (u t)) F (𝓝 (φ x z)) := by simpa using hlim 0
  have hzm : z ∈ maximizers φ x := by
    intro z'
    have ht0 : Tendsto (fun t : ℝ => t) F (𝓝 0) := tendsto_id'.2 (hF.trans nhdsWithin_le_nhds)
    have h1 : Tendsto (fun t : ℝ => φ (x + t • y) z') F (𝓝 (φ x z')) := by
      have : Continuous fun t : ℝ => φ (x + t • y) z' :=
        hφ.comp (by fun_prop : Continuous fun t : ℝ => (x + t • y, z'))
      have h := (this.tendsto 0).comp ht0
      simp only [zero_smul, add_zero] at h
      exact h
    have h2 : Tendsto (fun t : ℝ => φ (x + t • y) (u t)) F (𝓝 (φ x z)) := by
      have h3 : Continuous fun p : ℝ × Z => φ (x + p.1 • y) p.2 :=
        hφ.comp (by fun_prop : Continuous fun p : ℝ × Z => (x + p.1 • y, p.2))
      have h := (h3.tendsto (0, z)).comp (ht0.prodMk_nhds hut)
      simp only [zero_smul, add_zero] at h
      exact h
    exact le_of_tendsto_of_tendsto' h1 h2 fun t => hu t z'
  have hge : L ≤ d z := by
    refine le_deriv (hd z hzm) fun s hs => ?_
    simp only [zero_smul, add_zero]
    refine ge_of_tendsto ((hlim s).sub hlim0) ?_
    have hev : ∀ᶠ t in (F : Filter ℝ), t ∈ Ioc 0 s := hF (Ioc_mem_nhdsGT hs)
    filter_upwards [hev] with t ht
    have h1 := deriv_le hvc hL ht.1
    have h2 := slope_le (convex_line (hc (u t)) x y) ht.1 ht.2
    simp only [zero_smul, add_zero] at h2
    have h3 : v t - v 0 ≤ φ (x + t • y) (u t) - φ x (u t) := by
      rw [hv0]
      have := maxFun_eq hφ (hu t)
      have := le_maxFun hφ x (u t)
      simp only [hv]; linarith
    have h4 := mul_le_mul_of_nonneg_right (h1.trans h3) hs.le
    nlinarith [ht.1]
  have e : d z = L := le_antisymm (hle z hzm) hge
  exact ⟨z, hzm, fun z' hz' => (hle z' hz').trans hge, e ▸ hL⟩

variable [FiniteDimensional ℝ E]

/-- A convex function on a finite-dimensional space with a linear Gateaux derivative is Fréchet differentiable. -/
lemma hasFDerivAt_of_gateaux {f : E → ℝ} (hf : ConvexOn ℝ univ f) {x : E} {D : E →L[ℝ] ℝ}
    (h : ∀ y, HasDerivWithinAt (fun t : ℝ => f (x + t • y)) (D y) (Ioi 0) 0) : HasFDerivAt f D x := by
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  obtain ⟨K, U, hU, hK⟩ := hf.locallyLipschitz x
  obtain ⟨g, hg, hfg⟩ := hK.extend_real
  have hev : f =ᶠ[𝓝 x] g := by filter_upwards [hU] with y hy using hfg hy
  refine HasFDerivAt.congr_of_eventuallyEq ?_ hev
  refine hg.hasFDerivAt_of_hasLineDerivAt_of_closure (s := univ) (by simp) fun y _ => ?_
  have h1 : HasDerivAt (fun t : ℝ => f (x + t • y)) (D y) 0 := by
    have h2 := h (-y)
    have h3 : HasDerivWithinAt (fun t : ℝ => f (x + t • y)) (D y) (Iio 0) 0 := by
      have h4 : HasDerivWithinAt (fun t : ℝ => f (x + (-t) • (-y))) (D (-y) * (-1)) (Iio 0) 0 := by
        have h5 : HasDerivWithinAt (fun t : ℝ => -t) (-1) (Iio 0) 0 := (hasDerivAt_neg 0).hasDerivWithinAt
        exact HasDerivWithinAt.comp (0 : ℝ) (h₂ := fun t : ℝ => f (x + t • -y)) (s' := Ioi 0)
          (by rw [neg_zero]; exact h2) h5 fun t ht => neg_pos.2 (show t < 0 from ht)
      simpa using h4
    have h6 := h3.union (h y)
    rw [Iio_union_Ioi] at h6
    rw [← hasDerivWithinAt_univ, ← hasDerivWithinAt_sdiff_singleton, ← compl_eq_univ_sdiff]
    exact h6
  refine HasDerivAt.congr_of_eventuallyEq h1 ?_
  have hc : Tendsto (fun t : ℝ => x + t • y) (𝓝 0) (𝓝 x) := by
    have : Continuous fun t : ℝ => x + t • y := by fun_prop
    simpa using this.tendsto 0
  filter_upwards [hc.eventually hev] with t ht using ht.symm

/-- Q5221089, **Danskin's theorem**: let `Z` be a nonempty compact space, `E` a finite-dimensional real normed space and
`φ : E × Z → ℝ` a continuous function that is convex in the first variable. Let `f(x) = max_z φ(x, z)` and let `Z₀(x)` be
the set of maximizing points. Then `f` is convex and:
* the one-sided directional derivative of `f` at `x` in the direction `y` exists and is the maximum over `z ∈ Z₀(x)` of the
  directional derivatives of `φ(·, z)` (which exist by convexity);
* if `Z₀(x) = {z}` and `φ(·, z)` is differentiable at `x`, then `f` is differentiable at `x` with the same derivative;
* if `φ(·, z)` is differentiable at `x` for all `z`, with a derivative that depends continuously on `z`, then the
  subdifferential of `f` at `x` is the convex hull of the derivatives of `φ(·, z)`, `z ∈ Z₀(x)`. -/
theorem danskin (hφ : Continuous (uncurry φ)) (hc : ∀ z, ConvexOn ℝ univ fun x => φ x z) :
    ConvexOn ℝ univ (maxFun φ) ∧
    (∀ x y, ∃ d : Z → ℝ, (∀ z, HasDerivWithinAt (fun t : ℝ => φ (x + t • y) z) (d z) (Ioi 0) 0) ∧
      ∃ z ∈ maximizers φ x, (∀ z' ∈ maximizers φ x, d z' ≤ d z) ∧
        HasDerivWithinAt (fun t : ℝ => maxFun φ (x + t • y)) (d z) (Ioi 0) 0) ∧
    (∀ (x : E) (z : Z) (D : E →L[ℝ] ℝ), maximizers φ x = {z} → HasFDerivAt (fun x => φ x z) D x → HasFDerivAt (maxFun φ) D x) ∧
    (∀ (x : E) (D : Z → E →L[ℝ] ℝ), (∀ z, HasFDerivAt (fun x => φ x z) (D z) x) → Continuous D →
      subdifferential (maxFun φ) x = convexHull ℝ (D '' maximizers φ x)) := by
  have hline : ∀ (z : Z) (x y : E) (D : E →L[ℝ] ℝ), HasFDerivAt (fun x => φ x z) D x →
      HasDerivWithinAt (fun t : ℝ => φ (x + t • y) z) (D y) (Ioi 0) 0 := by
    intro z x y D hD
    have h1 : HasDerivAt (fun t : ℝ => x + t • y) y 0 := by
      have := ((hasDerivAt_id (0 : ℝ)).smul_const y).const_add x
      rw [one_smul] at this; exact this
    have h2 : HasFDerivAt (fun x => φ x z) D (x + (0 : ℝ) • y) := by simpa using hD
    exact (h2.comp_hasDerivAt (0 : ℝ) h1).hasDerivWithinAt
  refine ⟨convex_maxFun hφ hc, fun x y => ?_, fun x z D hz hD => ?_, fun x D hD hDc => ?_⟩
  · choose d hd using fun z => (show ∃ L, HasDerivWithinAt (fun t : ℝ => φ (x + t • y) z) L (Ioi 0) 0 from
      ⟨_, ((convex_line (hc z) x y).differentiableWithinAt_Ioi_of_mem_interior (x := 0) (by simp)).hasDerivWithinAt⟩)
    exact ⟨d, hd, directional hφ hc x y fun z _ => hd z⟩
  · refine hasFDerivAt_of_gateaux (convex_maxFun hφ hc) fun y => ?_
    obtain ⟨z', hz', -, h⟩ := directional hφ hc x y (d := fun _ => D y) fun z' hz' => by
      rw [hz] at hz'; rw [mem_singleton_iff.1 hz']; exact hline z x y D hD
    exact h
  · haveI : ProperSpace E := FiniteDimensional.proper ℝ E
    refine Subset.antisymm (fun p hp => ?_) (convexHull_min ?_ ?_)
    · by_contra hcon
      have hZc : IsCompact (maximizers φ x) := by
        have : maximizers φ x = ⋂ z', {z | φ x z' ≤ φ x z} := by ext; simp [maximizers]
        rw [this]
        exact (isClosed_iInter fun z' => isClosed_le continuous_const (cont_right hφ x)).isCompact
      have hcl : IsClosed (convexHull ℝ (D '' maximizers φ x)) := (PointSets.compact_hull (hZc.image hDc)).isClosed
      obtain ⟨F, s, h1, h2⟩ := geometric_hahn_banach_closed_point (convex_convexHull ℝ _) hcl hcon
      -- the separating functional is the evaluation at a vector
      obtain ⟨y, hy⟩ : ∃ y : E, ∀ q : E →L[ℝ] ℝ, F q = q y := by
        let T : Module.Dual ℝ (Module.Dual ℝ E) :=
          F.toLinearMap ∘ₗ (LinearMap.toContinuousLinearMap : (E →ₗ[ℝ] ℝ) ≃ₗ[ℝ] (E →L[ℝ] ℝ)).toLinearMap
        refine ⟨(Module.evalEquiv ℝ E).symm T, fun q => ?_⟩
        have h3 := Module.apply_evalEquiv_symm_apply ℝ E q.toLinearMap T
        change _ = q.toLinearMap _
        rw [h3]; rfl
      obtain ⟨z, hz, -, hzd⟩ := directional hφ hc x y (d := fun z => D z y) fun z _ => hline z x y _ (hD z)
      have h4 : p y ≤ D z y := by
        refine le_deriv hzd fun t ht => ?_
        have h5 := hp (x + t • y)
        rw [add_sub_cancel_left, map_smul, smul_eq_mul] at h5
        simp only [zero_smul, add_zero]
        linarith
      have h6 := h1 _ (subset_convexHull ℝ _ (mem_image_of_mem D hz))
      rw [hy] at h2 h6
      linarith
    · rintro _ ⟨z, hz, rfl⟩ y
      have h1 := deriv_le (convex_line (hc z) x (y - x)) (hline z x (y - x) _ (hD z)) one_pos
      simp only [one_smul, zero_smul, add_zero, mul_one, add_sub_cancel] at h1
      have h2 := le_maxFun hφ y z
      rw [maxFun_eq hφ hz]; linarith
    · intro p hp q hq a b ha hb hab y
      have h1 := mul_le_mul_of_nonneg_left (hp y) ha
      have h2 := mul_le_mul_of_nonneg_left (hq y) hb
      have h3 : maxFun φ x = a * maxFun φ x + b * maxFun φ x := by rw [← add_mul, hab, one_mul]
      have h4 : maxFun φ y = a * maxFun φ y + b * maxFun φ y := by rw [← add_mul, hab, one_mul]
      change maxFun φ x + (a * p (y - x) + b * q (y - x)) ≤ _
      linarith

end

end Thousand.Danskin
