import Mathlib
import Undergrad.AnalysisExtraLineIntegral

/-!
# Closed 1-forms: homotopy invariance and exactness on simply connected open sets (entry 93)

A closed 1-form `ω` on an open set `U` has primitives on the balls contained in `U`, and two primitives on two
balls differ by a constant on their intersection. These constants are the changes of charts of a covering of
`U` with discrete fibre: its points are the germs of primitives of `ω`. The results follow from the lifting
theorems for coverings.
-/

open Filter Topology Set MeasureTheory
open scoped unitInterval

namespace Undergrad.ClosedForm

variable {E F : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedAddCommGroup F]
  [NormedSpace ℝ F]

/-- `F` with the discrete topology. -/
def Disc (F : Type*) : Type _ := F

instance : TopologicalSpace (Disc F) := ⊥
instance : DiscreteTopology (Disc F) := ⟨rfl⟩

/-- The identity from `F` with the discrete topology to `F`. -/
def Disc.out (v : Disc F) : F := v

/-- The identity from `F` to `F` with the discrete topology. -/
def Disc.mk (v : F) : Disc F := v

/-- Entry 93. `ω` is a closed differentiable 1-form on `U`: `Dω_x (u, v) = Dω_x (v, u)`. -/
structure IsClosedOn (ω : E → E →L[ℝ] F) (U : Set E) : Prop where
  differentiableOn : DifferentiableOn ℝ ω U
  symm : ∀ x ∈ U, ∀ u v, fderiv ℝ ω x u v = fderiv ℝ ω x v u

/-- Primitives on balls. -/
structure Charts (ω : E → E →L[ℝ] F) (U : Set E) where
  r : U → ℝ
  P : U → E → F
  r_pos : ∀ i, 0 < r i
  subset : ∀ i : U, Metric.ball (i : E) (r i) ⊆ U
  deriv : ∀ i : U, ∀ y ∈ Metric.ball (i : E) (r i), HasFDerivAt (P i) (ω y) y

theorem IsClosedOn.exists_charts [CompleteSpace F] {ω : E → E →L[ℝ] F} {U : Set E} (hU : IsOpen U)
    (h : IsClosedOn ω U) : Nonempty (Charts ω U) := by
  have key : ∀ i : U, ∃ r > 0, Metric.ball (i : E) r ⊆ U ∧ ∃ P : E → F,
      ∀ y ∈ Metric.ball (i : E) r, HasFDerivAt P (ω y) y := fun i ↦ by
    obtain ⟨r, hr, hrU⟩ := Metric.isOpen_iff.1 hU i i.2
    exact ⟨r, hr, hrU, (convex_ball _ _).exists_forall_hasFDerivAt_of_fderiv_symmetric
      Metric.isOpen_ball (h.differentiableOn.mono hrU) fun a ha ↦ h.symm a (hrU ha)⟩
  choose r hr hrU P hP using key
  exact ⟨⟨r, P, hr, hrU, hP⟩⟩

namespace Charts

variable {ω : E → E →L[ℝ] F} {U : Set E} (c : Charts ω U)

/-- Domain of a chart, as a subset of `U`. -/
def dom (i : U) : Set U := {y | (y : E) ∈ Metric.ball (i : E) (c.r i)}

theorem isOpen_dom (i : U) : IsOpen (c.dom i) := Metric.isOpen_ball.preimage continuous_subtypeVal

theorem mem_dom (i : U) : i ∈ c.dom i := Metric.mem_ball_self (c.r_pos i)

/-- Two primitives differ by a constant on the intersection of two balls. -/
theorem sub_eq {i j y z : U} (hyi : y ∈ c.dom i) (hyj : y ∈ c.dom j) (hzi : z ∈ c.dom i)
    (hzj : z ∈ c.dom j) : c.P i y - c.P j y = c.P i z - c.P j z := by
  have hconv := (convex_ball (i : E) (c.r i)).inter (convex_ball (j : E) (c.r j))
  refine hconv.is_const_of_fderivWithin_eq_zero (𝕜 := ℝ) (f := fun y ↦ c.P i y - c.P j y)
    (fun u hu ↦ ((c.deriv i u hu.1).fun_sub
      (c.deriv j u hu.2)).differentiableAt.differentiableWithinAt) (fun u hu ↦ ?_) ⟨hyi, hyj⟩ ⟨hzi, hzj⟩
  have h1 := ((c.deriv i u hu.1).fun_sub (c.deriv j u hu.2)).hasFDerivWithinAt
    (s := Metric.ball (i : E) (c.r i) ∩ Metric.ball (j : E) (c.r j))
  rw [h1.fderivWithin ((Metric.isOpen_ball.inter Metric.isOpen_ball).uniqueDiffWithinAt hu), sub_self]

/-- The covering of `U` by the germs of primitives of `ω`. In the chart `i`, the coordinate `v` of a point
over `y` represents the primitive `P i + v`. -/
def core : FiberBundleCore U U (Disc F) where
  baseSet := c.dom
  isOpen_baseSet := c.isOpen_dom
  indexAt := id
  mem_baseSet_at := c.mem_dom
  coordChange i j y v := Disc.mk (v.out + (c.P i y - c.P j y))
  coordChange_self i y _ v := by
    rw [sub_self, add_zero]; rfl
  continuousOn_coordChange i j := by
    rintro ⟨y, v⟩ ⟨⟨hi, hj⟩, -⟩
    refine ContinuousAt.continuousWithinAt ?_
    have h1 : (fun p : U × Disc F ↦ Disc.mk (p.2.out + (c.P i p.1 - c.P j p.1))) =ᶠ[𝓝 (y, v)]
        fun _ ↦ Disc.mk (v.out + (c.P i y - c.P j y)) := by
      have h2 : (c.dom i ∩ c.dom j) ×ˢ {v} ∈ 𝓝 (y, v) :=
        prod_mem_nhds (((c.isOpen_dom i).inter (c.isOpen_dom j)).mem_nhds ⟨hi, hj⟩)
          (isOpen_discrete _ |>.mem_nhds rfl)
      filter_upwards [h2] with p hp
      rw [show p.2 = v from hp.2, c.sub_eq hp.1.1 hp.1.2 hi hj]
    exact (continuousAt_const (y := Disc.mk (v.out + (c.P i y - c.P j y)))).congr h1.symm
  coordChange_comp i j k y _ v := by
    change (v.out + (c.P i y - c.P j y)) + (c.P j y - c.P k y) = v.out + (c.P i y - c.P k y)
    abel

theorem isCoveringMap : IsCoveringMap c.core.proj :=
  IsFiberBundle.isCoveringMap fun y ↦ ⟨c.core.localTriv y, c.mem_dom y⟩

/-- The value at `y` of the primitive represented by a point over `y`. -/
def val (e : c.core.TotalSpace) : F := Disc.out e.2 + c.P e.1 e.1

theorem localTriv_snd (i : U) (e : c.core.TotalSpace) :
    Disc.out (c.core.localTriv i e).2 = c.val e - c.P i e.1 := by
  change Disc.out e.2 + (c.P e.1 e.1 - c.P i e.1) = Disc.out e.2 + c.P e.1 e.1 - c.P i e.1
  abel

/-- The point over `y` with value `v`. -/
def point (y : U) (v : F) : c.core.TotalSpace := ⟨y, Disc.mk (v - c.P y y)⟩

theorem proj_point (y : U) (v : F) : c.core.proj (c.point y v) = y := rfl

theorem val_point (y : U) (v : F) : c.val (c.point y v) = v := by
  change (v - c.P y y) + c.P y y = v
  abel

/-- A continuous family of points of the covering is, near every parameter, the restriction of a primitive. -/
theorem val_eventually {X : Type*} [TopologicalSpace X] {s : X → c.core.TotalSpace} {x₀ : X}
    (hs : ContinuousAt s x₀) {i : U} (hi : c.core.proj (s x₀) ∈ c.dom i) :
    ∀ᶠ x in 𝓝 x₀, c.val (s x) - c.P i (c.core.proj (s x)) =
      c.val (s x₀) - c.P i (c.core.proj (s x₀)) := by
  have h0 : ContinuousAt (c.core.localTriv i) (s x₀) :=
    (c.core.localTriv i).continuousAt ((c.core.mem_localTriv_source i _).2 hi)
  have h1 : ContinuousAt (fun x ↦ (c.core.localTriv i (s x)).2) x₀ :=
    continuous_snd.continuousAt.comp (h0.comp hs)
  filter_upwards [h1.eventually ((isOpen_discrete {(c.core.localTriv i (s x₀)).2}).mem_nhds rfl)]
    with x hx
  exact ((c.localTriv_snd i (s x)).symm.trans (congrArg Disc.out hx)).trans (c.localTriv_snd i (s x₀))

/-- Conversely, a family of points which is locally the restriction of a primitive is continuous. -/
theorem continuousAt_of_val {X : Type*} [TopologicalSpace X] {s : X → c.core.TotalSpace} {x₀ : X}
    (hp : ContinuousAt (fun x ↦ c.core.proj (s x)) x₀) {i : U} (hi : c.core.proj (s x₀) ∈ c.dom i)
    (hv : ∀ᶠ x in 𝓝 x₀, c.val (s x) - c.P i (c.core.proj (s x)) =
      c.val (s x₀) - c.P i (c.core.proj (s x₀))) : ContinuousAt s x₀ := by
  refine (c.core.localTriv i).continuousAt_of_comp_left hp hi ?_
  refine (hp.prodMk (continuousAt_const (y := (c.core.localTriv i (s x₀)).2))).congr ?_
  filter_upwards [hv] with x hx
  refine Prod.ext rfl ?_
  exact ((c.localTriv_snd i (s x₀)).trans hx.symm).trans (c.localTriv_snd i (s x)).symm

end Charts

/-- Entry 93. **A closed 1-form on a simply connected open set is exact**: it is the differential of a function
on this set. -/
theorem IsClosedOn.exists_primitive [CompleteSpace F] {ω : E → E →L[ℝ] F} {U : Set E} (hU : IsOpen U)
    (hs : IsSimplyConnected U) (h : IsClosedOn ω U) : ∃ f : E → F, ∀ x ∈ U, HasFDerivAt f (ω x) x := by
  classical
  obtain ⟨c⟩ := h.exists_charts hU
  have := hs.simplyConnectedSpace
  have := hU.locallyPathConnectedSpace
  obtain ⟨x₀, hx₀⟩ := hs.nonempty
  obtain ⟨s, ⟨-, hs'⟩, -⟩ := c.isCoveringMap.existsUnique_continuousMap_lifts (ContinuousMap.id U) ⟨x₀, hx₀⟩
    (c.point ⟨x₀, hx₀⟩ 0) rfl
  have hproj : ∀ y : U, c.core.proj (s y) = y := fun y ↦ congrFun hs' y
  refine ⟨fun y ↦ if hy : y ∈ U then c.val (s ⟨y, hy⟩) else 0, fun x hx ↦ ?_⟩
  have h1 := c.val_eventually (i := ⟨x, hx⟩) (s.continuous.continuousAt (x := ⟨x, hx⟩))
    (by rw [hproj]; exact c.mem_dom _)
  simp only [hproj] at h1
  have h2 := c.deriv ⟨x, hx⟩ x (Metric.mem_ball_self (c.r_pos _))
  refine (h2.add_const (c.val (s ⟨x, hx⟩) - c.P ⟨x, hx⟩ x)).congr_of_eventuallyEq ?_
  rw [nhds_subtype_eq_comap, eventually_comap] at h1
  filter_upwards [h1, hU.mem_nhds hx] with y hy hyU
  simp only [hyU, dite_true]
  rw [← hy ⟨y, hyU⟩ rfl]
  abel

/-- The lift to the covering of a `C^1` path: its values are the integrals of `ω` along the path. -/
theorem Charts.exists_lift [CompleteSpace F] {ω : E → E →L[ℝ] F} {U : Set E} (c : Charts ω U)
    (hω : ContinuousOn ω U) {a b : E} (γ : Path a b) (hγ : ContDiffOn ℝ 1 γ.extend I)
    (hγU : ∀ t, γ t ∈ U) : ∃ Γ : I → c.core.TotalSpace, Continuous Γ ∧
      (∀ t, c.core.proj (Γ t) = ⟨γ t, hγU t⟩) ∧ Γ 0 = c.point ⟨γ 0, hγU 0⟩ 0 ∧
      c.val (Γ 1) = ∫ᶜ x in γ, ω x := by
  have hg : ContinuousOn (curveIntegralFun ω γ) I := by
    simp only [funext (curveIntegralFun_def ω γ)]
    refine ContinuousOn.clm_apply (hω.comp γ.continuous_extend.continuousOn fun t ht ↦ ?_)
      (hγ.continuousOn_derivWithin uniqueDiffOn_Icc_zero_one le_rfl)
    rw [γ.extend_apply ht]; exact hγU _
  let u : ℝ → F := IccExtend zero_le_one (Set.domRestrict I (curveIntegralFun ω γ))
  have hu : Continuous u := hg.domRestrict.Icc_extend'
  have hue : ∀ t ∈ I, u t = curveIntegralFun ω γ t := fun t ht ↦ by
    simp only [u]; rw [IccExtend_of_mem _ _ ht]; rfl
  let g : ℝ → F := fun t ↦ ∫ s in (0 : ℝ)..t, u s
  have hgd : ∀ t, HasDerivAt g (u t) t := fun t ↦ (hu.integral_hasStrictDerivAt 0 t).hasDerivAt
  refine ⟨fun t ↦ c.point ⟨γ t, hγU t⟩ (g t), ?_, fun t ↦ rfl, ?_, ?_⟩
  · rw [continuous_iff_continuousAt]
    intro t₀
    have hcγ : Continuous fun t : I ↦ (⟨γ t, hγU t⟩ : U) := γ.continuous.subtype_mk _
    refine c.continuousAt_of_val (i := ⟨γ t₀, hγU t₀⟩) hcγ.continuousAt (c.mem_dom _) ?_
    simp only [Charts.val_point, Charts.proj_point]
    set P := c.P ⟨γ t₀, hγU t₀⟩
    set r := c.r ⟨γ t₀, hγU t₀⟩
    have h1 : ∀ᶠ t in 𝓝 (t₀ : ℝ), γ.extend t ∈ Metric.ball (γ t₀) r := by
      refine γ.continuous_extend.continuousAt.eventually ?_
      rw [γ.extend_apply t₀.2]
      exact Metric.ball_mem_nhds _ (c.r_pos _)
    obtain ⟨ε, hε, hball⟩ := Metric.eventually_nhds_iff_ball.1 h1
    filter_upwards [continuous_subtypeVal.continuousAt.eventually (Metric.ball_mem_nhds (t₀ : ℝ) hε)]
      with t ht
    have h2 := ((convex_Icc (0 : ℝ) 1).inter (convex_ball (t₀ : ℝ) ε)).norm_image_sub_le_of_norm_hasDerivWithin_le
      (f := fun t ↦ g t - P (γ.extend t)) (f' := fun _ ↦ 0) (C := 0) (fun s hs ↦ ?_) (by simp)
      (x := t₀) (y := t) ⟨t₀.2, Metric.mem_ball_self hε⟩ ⟨t.2, ht⟩
    · rw [zero_mul, norm_le_zero_iff, sub_eq_zero, γ.extend_apply t.2, γ.extend_apply t₀.2] at h2
      exact h2
    · have h3 := (c.deriv ⟨γ t₀, hγU t₀⟩ (γ.extend s) (hball s hs.2)).comp_hasDerivWithinAt s
        (hγ.differentiableOn one_ne_zero s hs.1).hasDerivWithinAt
      refine (((hgd s).hasDerivWithinAt.sub h3).congr_deriv ?_).mono inter_subset_left
      rw [hue s hs.1, curveIntegralFun_def, sub_self]
  · simp [g]
  · rw [Charts.val_point, curveIntegral_def]
    simp only [g]
    refine intervalIntegral.integral_congr fun t ht ↦ hue t ?_
    have h01 : uIcc (0 : ℝ) ((1 : I) : ℝ) = I := uIcc_of_le zero_le_one
    rwa [h01] at ht

/-- Entry 93. **Homotopy invariance of the integral of a closed 1-form.** Let `γ₀` and `γ₁` be two `C^1` paths
from `a` to `b` which are homotopic in the open set `U`, by a continuous homotopy with fixed ends. Then a closed
1-form on `U` has the same integral along `γ₀` and along `γ₁`. -/
theorem IsClosedOn.curveIntegral_eq_of_homotopy [CompleteSpace F] {ω : E → E →L[ℝ] F} {U : Set E}
    (hU : IsOpen U) (h : IsClosedOn ω U) {a b : E} {γ₀ γ₁ : Path a b} (H : γ₀.Homotopy γ₁)
    (hH : ∀ p, H p ∈ U) (h₀ : ContDiffOn ℝ 1 γ₀.extend I) (h₁ : ContDiffOn ℝ 1 γ₁.extend I) :
    ∫ᶜ x in γ₀, ω x = ∫ᶜ x in γ₁, ω x := by
  obtain ⟨c⟩ := h.exists_charts hU
  have hU₀ : ∀ t, γ₀ t ∈ U := fun t ↦ by have := hH (0, t); rwa [H.apply_zero] at this
  have hU₁ : ∀ t, γ₁ t ∈ U := fun t ↦ by have := hH (1, t); rwa [H.apply_one] at this
  obtain ⟨Γ₀, k1, k2, k3, k4⟩ := c.exists_lift h.differentiableOn.continuousOn γ₀ h₀ hU₀
  obtain ⟨Γ₁, l1, l2, l3, l4⟩ := c.exists_lift h.differentiableOn.continuousOn γ₁ h₁ hU₁
  let δ₀ : C(I, U) := ⟨fun t ↦ ⟨γ₀ t, hU₀ t⟩, γ₀.continuous.subtype_mk _⟩
  let δ₁ : C(I, U) := ⟨fun t ↦ ⟨γ₁ t, hU₁ t⟩, γ₁.continuous.subtype_mk _⟩
  have hhom : δ₀.HomotopicRel δ₁ {0, 1} := ⟨{
    toFun := fun p ↦ ⟨H p, hH p⟩
    continuous_toFun := H.continuous.subtype_mk _
    map_zero_left := fun t ↦ Subtype.ext (H.apply_zero t)
    map_one_left := fun t ↦ Subtype.ext (H.apply_one t)
    prop' := fun t x hx ↦ Subtype.ext (H.eq_fst t hx) }⟩
  have e0 : Γ₁ 0 = Γ₀ 0 := by
    rw [k3, l3]
    have : (⟨γ₁ 0, hU₁ 0⟩ : U) = ⟨γ₀ 0, hU₀ 0⟩ := Subtype.ext (γ₁.source.trans γ₀.source.symm)
    rw [this]
  have p0 : δ₀ 0 = c.core.proj (Γ₀ 0) := (k2 0).symm
  have p1 : δ₁ 0 = c.core.proj (Γ₀ 0) := by rw [← e0]; exact (l2 0).symm
  have q0 : Γ₀ = c.isCoveringMap.liftPath δ₀ (Γ₀ 0) p0 :=
    (c.isCoveringMap.eq_liftPath_iff p0).2 ⟨k1, funext k2, rfl⟩
  have q1 : Γ₁ = c.isCoveringMap.liftPath δ₁ (Γ₀ 0) p1 :=
    (c.isCoveringMap.eq_liftPath_iff p1).2 ⟨l1, funext l2, e0⟩
  have key := c.isCoveringMap.liftPath_apply_one_eq_of_homotopicRel hhom (Γ₀ 0) p0 p1
  rw [← k4, ← l4, congrFun q0 1, congrFun q1 1, key]

end Undergrad.ClosedForm
