import Mathlib
import Undergrad.AnalysisSubmanifold
import Undergrad.AnalysisTaylor

/-!
# Tangent plane and gradient (entries 91, 92)
-/

open Filter Topology Set Module Matrix InnerProductSpace Asymptotics

namespace Undergrad.TangentPlane

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

/-- The graph `{(y, f y)}` of `f`. -/
def graph (f : E → ℝ) : Set (E × ℝ) := {z | z.2 = f z.1}

/-- Entry 91. The tangent space at `(a, f a)` of the graph of a `C^1` function `f : ℝ^p → ℝ` is the graph
of `df_a`. So the tangent plane at this point is the graph of `y ↦ f a + df_a (y - a)`. -/
theorem tangentSpace_graph {p : ℕ} {f : (Fin p → ℝ) → ℝ} {a : Fin p → ℝ} (hf : ContDiffAt ℝ 1 f a) :
    Submanifold.tangentSpace (graph f) (a, f a) = {v | v.2 = fderiv ℝ f a v.1} := by
  obtain ⟨A, hA, haA, hfA⟩ : ∃ A, IsOpen A ∧ a ∈ A ∧ ContDiffOn ℝ 1 f A := by
    obtain ⟨u, hu, hfu⟩ := hf.contDiffOn le_rfl (by simp)
    obtain ⟨t, htu, ht, hat⟩ := mem_nhds_iff.1 (by simpa using hu)
    exact ⟨t, ht, hat, hfu.mono htu⟩
  let L : ((Fin p → ℝ) × ℝ) ≃L[ℝ] (Fin p → ℝ) × (Fin 1 → ℝ) :=
    (ContinuousLinearEquiv.refl ℝ _).prodCongr (ContinuousLinearEquiv.funUnique (Fin 1) ℝ ℝ).symm
  have hL : ∀ z, L z = (z.1, fun _ ↦ z.2) := fun z ↦ rfl
  have H : Submanifold.IsLocalGraph 1 L (fun u _ ↦ f u) (graph f) (a, f a) := by
    refine ⟨A, univ, hA, isOpen_univ, haA, mem_univ _, contDiffOn_pi.2 fun _ ↦ hfA,
      fun _ _ ↦ mem_univ _, fun y _ _ ↦ ?_⟩
    rw [hL]
    exact ⟨fun h ↦ funext fun _ ↦ h, fun h ↦ congrFun h 0⟩
  rw [H.tangentSpace_eq one_ne_zero (show (a, f a) ∈ graph f from rfl)]
  ext v
  have hd : fderiv ℝ (fun u (_ : Fin 1) ↦ f u) a v.1 = fun _ ↦ fderiv ℝ f a v.1 := by
    have := (hasFDerivAt_pi.2 fun _ : Fin 1 ↦
      (hf.differentiableAt one_ne_zero).hasFDerivAt).fderiv
    rw [this]; rfl
  simp only [mem_ofPred_eq, hL, hd]
  exact ⟨fun h ↦ congrFun h 0, fun h ↦ funext fun _ ↦ h⟩

theorem taylor_sub {f : E → ℝ} {a : E} (hf : ContDiffAt ℝ 2 f a) {c : ℝ} (hc : 0 < c) :
    ∀ᶠ y in 𝓝 a, |f y - (f a + fderiv ℝ f a (y - a)) -
      2⁻¹ * fderiv ℝ (fderiv ℝ f) a (y - a) (y - a)| ≤ c * ‖y - a‖ ^ 2 := by
  have h1 := (isLittleO_iff.1 (Taylor.taylor_two hf)) hc
  have h2 : Tendsto (fun y ↦ y - a) (𝓝 a) (𝓝 0) := by
    simpa using (tendsto_id (x := 𝓝 a)).sub_const a
  filter_upwards [h2.eventually h1] with y hy
  rw [add_sub_cancel, Real.norm_eq_abs, Real.norm_of_nonneg (by positivity)] at hy
  convert! hy using 2
  rw [smul_eq_mul]; ring

/-- Entry 91. If the second differential of `f` at `a` is positive definite, then near `(a, f a)` the
graph of `f` is strictly above its tangent plane, except at the point of contact. -/
theorem above_tangentPlane [FiniteDimensional ℝ E] {f : E → ℝ} {a : E} (hf : ContDiffAt ℝ 2 f a)
    (hpos : ∀ v ≠ 0, 0 < fderiv ℝ (fderiv ℝ f) a v v) :
    ∀ᶠ y in 𝓝[≠] a, f a + fderiv ℝ f a (y - a) < f y := by
  set B := fderiv ℝ (fderiv ℝ f) a
  obtain ⟨c, hc, hcB⟩ : ∃ c > 0, ∀ v, c * ‖v‖ ^ 2 ≤ B v v := by
    rcases subsingleton_or_nontrivial E with hE | hE
    · exact ⟨1, one_pos, fun v ↦ by rw [Subsingleton.elim v 0]; simp⟩
    have := FiniteDimensional.proper ℝ E
    obtain ⟨v₀, hv₀, hmin⟩ := (isCompact_sphere (0 : E) 1).exists_isMinOn
      (NormedSpace.sphere_nonempty.2 zero_le_one) (f := fun v ↦ B v v)
      (by fun_prop)
    have hv₀0 : v₀ ≠ 0 := ne_zero_of_mem_unit_sphere ⟨v₀, hv₀⟩
    refine ⟨B v₀ v₀, hpos v₀ hv₀0, fun v ↦ ?_⟩
    rcases eq_or_ne v 0 with rfl | hv
    · simp
    have hnv : 0 < ‖v‖ := norm_pos_iff.2 hv
    have h1 : B v₀ v₀ ≤ B (‖v‖⁻¹ • v) (‖v‖⁻¹ • v) := hmin (by simp [norm_smul, hnv.ne'])
    rw [map_smul, map_smul, _root_.smul_apply, smul_eq_mul, smul_eq_mul, ← mul_assoc, ← mul_inv,
      inv_mul_eq_div, le_div_iff₀ (by positivity)] at h1
    rwa [pow_two]
  have h1 := taylor_sub hf (show 0 < c / 4 by positivity)
  filter_upwards [nhdsWithin_le_nhds h1, self_mem_nhdsWithin] with y hy hya
  have h2 := hcB (y - a)
  have h3 : 0 < ‖y - a‖ := norm_pos_iff.2 (sub_ne_zero.2 hya)
  have h4 : 0 < c * ‖y - a‖ ^ 2 := by positivity
  have h5 := (abs_le.1 hy).1
  linarith

/-- Entry 91. If the second differential of `f` at `a` is negative definite, then near `(a, f a)` the
graph of `f` is strictly below its tangent plane, except at the point of contact. -/
theorem below_tangentPlane [FiniteDimensional ℝ E] {f : E → ℝ} {a : E} (hf : ContDiffAt ℝ 2 f a)
    (hneg : ∀ v ≠ 0, fderiv ℝ (fderiv ℝ f) a v v < 0) :
    ∀ᶠ y in 𝓝[≠] a, f y < f a + fderiv ℝ f a (y - a) := by
  have e1 : fderiv ℝ (fun x ↦ -f x) = fun x ↦ -fderiv ℝ f x := by
    ext1 x; exact fderiv_fun_neg
  have h1 := above_tangentPlane (show ContDiffAt ℝ 2 (fun x ↦ -f x) a from ContDiffAt.neg hf) fun v hv ↦ by
    rw [e1, fderiv_fun_neg]
    simpa using hneg v hv
  filter_upwards [h1] with y hy
  rw [e1] at hy
  simp only [_root_.neg_apply] at hy
  linarith

/-- If the second differential of `f` at `a` is positive in the direction `v`, there are points of the
graph strictly above the tangent plane arbitrarily close to the point of contact. -/
theorem frequently_above {f : E → ℝ} {a v : E} (hf : ContDiffAt ℝ 2 f a)
    (hv : 0 < fderiv ℝ (fderiv ℝ f) a v v) :
    ∃ᶠ y in 𝓝[≠] a, f a + fderiv ℝ f a (y - a) < f y := by
  have hv0 : v ≠ 0 := by rintro rfl; simp at hv
  have hnv : 0 < ‖v‖ := norm_pos_iff.2 hv0
  set b := fderiv ℝ (fderiv ℝ f) a v v
  have h1 := taylor_sub hf (show 0 < b / (4 * ‖v‖ ^ 2) by positivity)
  have hl : Tendsto (fun t : ℝ ↦ a + t • v) (𝓝[≠] 0) (𝓝[≠] a) := by
    refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
    · have : ContinuousAt (fun t : ℝ ↦ a + t • v) 0 := by fun_prop
      have h2 : Tendsto (fun t : ℝ ↦ a + t • v) (𝓝 0) (𝓝 a) := by simpa [ContinuousAt] using this
      exact h2.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with t ht
      have ht : t ≠ 0 := ht
      simp [ht, hv0]
  refine hl.frequently (Eventually.frequently ?_)
  filter_upwards [hl.eventually (nhdsWithin_le_nhds h1), self_mem_nhdsWithin] with t ht ht0
  have ht0 : t ≠ 0 := ht0
  rw [add_sub_cancel_left] at ht ⊢
  simp only [map_smul, _root_.smul_apply, smul_eq_mul, norm_smul, mul_pow, Real.norm_eq_abs,
    sq_abs] at ht ⊢
  have h3 : b / (4 * ‖v‖ ^ 2) * (t ^ 2 * ‖v‖ ^ 2) = b * t ^ 2 / 4 := by field_simp
  rw [h3] at ht
  have h4 : 0 < b * t ^ 2 := by positivity
  have h5 := (abs_le.1 ht).1
  change -(b * t ^ 2 / 4) ≤ f (a + t • v) - (f a + t * fderiv ℝ f a v) - 2⁻¹ * (t * (t * b)) at h5
  nlinarith

/-- If the second differential of `f` at `a` is negative in the direction `v`, there are points of the
graph strictly below the tangent plane arbitrarily close to the point of contact. -/
theorem frequently_below {f : E → ℝ} {a v : E} (hf : ContDiffAt ℝ 2 f a)
    (hv : fderiv ℝ (fderiv ℝ f) a v v < 0) :
    ∃ᶠ y in 𝓝[≠] a, f y < f a + fderiv ℝ f a (y - a) := by
  have e1 : fderiv ℝ (fun x ↦ -f x) = fun x ↦ -fderiv ℝ f x := by
    ext1 x; exact fderiv_fun_neg
  have h1 := frequently_above (v := v) (show ContDiffAt ℝ 2 (fun x ↦ -f x) a from ContDiffAt.neg hf) (by rw [e1, fderiv_fun_neg]; simpa using hv)
  refine h1.mono fun y hy ↦ ?_
  rw [e1] at hy
  simp only [_root_.neg_apply] at hy
  linarith

/-- Entry 91. **Position of the graph of a `C^2` function `f : ℝ^n → ℝ` with respect to its tangent plane**
at `(a, f a)`, in terms of the Hessian matrix `H` of `f` at `a`:
* if `H` is positive definite, the graph is strictly above the tangent plane near the point of contact,
  except at this point;
* if `H` is negative definite, it is strictly below;
* if the quadratic form `vᵀ H v` takes both signs, the graph crosses its tangent plane: in every
  neighbourhood of `a` there are points where it is strictly above, and points where it is strictly below. -/
theorem position_tangentPlane {ι : Type*} [Fintype ι] [DecidableEq ι] {f : (ι → ℝ) → ℝ} {a : ι → ℝ}
    (hf : ContDiffAt ℝ 2 f a) :
    ((Multivar.hessianMatrix f a).PosDef →
      ∀ᶠ y in 𝓝[≠] a, f a + fderiv ℝ f a (y - a) < f y) ∧
    ((-Multivar.hessianMatrix f a).PosDef →
      ∀ᶠ y in 𝓝[≠] a, f y < f a + fderiv ℝ f a (y - a)) ∧
    ((∃ v, 0 < v ⬝ᵥ Multivar.hessianMatrix f a *ᵥ v) → (∃ w, w ⬝ᵥ Multivar.hessianMatrix f a *ᵥ w < 0) →
      (∃ᶠ y in 𝓝[≠] a, f a + fderiv ℝ f a (y - a) < f y) ∧
      ∃ᶠ y in 𝓝[≠] a, f y < f a + fderiv ℝ f a (y - a)) := by
  refine ⟨fun h ↦ above_tangentPlane hf fun v hv ↦ ?_, fun h ↦ below_tangentPlane hf fun v hv ↦ ?_,
    fun ⟨v, hv⟩ ⟨w, hw⟩ ↦ ⟨frequently_above (v := v) hf ?_, frequently_below (v := w) hf ?_⟩⟩
  · rw [Multivar.fderiv_fderiv_eq_dotProduct hf]
    simpa using h.dotProduct_mulVec_pos hv
  · rw [Multivar.fderiv_fderiv_eq_dotProduct hf]
    have := h.dotProduct_mulVec_pos hv
    simpa [Matrix.neg_mulVec] using this
  · rwa [Multivar.fderiv_fderiv_eq_dotProduct hf]
  · rwa [Multivar.fderiv_fderiv_eq_dotProduct hf]

end Undergrad.TangentPlane

namespace Undergrad.GradientGeometry

open scoped Gradient

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [CompleteSpace E]
variable {k : WithTop ℕ∞} {p q : ℕ} {M : Set E} {x : E}

/-- Entry 92. If `g = (g_1, ..., g_q) = 0` is a local equation of the submanifold `M` at `x`, the tangent
space `T_x M` is the orthogonal of the span of the gradients `∇g_i(x)`. -/
theorem tangentSpace_eq_orthogonal_gradients (hk : k ≠ 0) (hE : finrank ℝ E = p + q)
    {g : E → Fin q → ℝ} (h : Submanifold.IsLocalEquation k g M x) (hxM : x ∈ M) :
    Submanifold.tangentSpace M x = (Submodule.span ℝ (range fun i ↦ ∇ (fun y ↦ g y i) x))ᗮ := by
  rw [h.tangentSpace_eq_ker hk hE hxM]
  obtain ⟨U, hU, hxU, hg, -, -⟩ := h
  have hd := (hg.contDiffAt (hU.mem_nhds hxU)).differentiableAt hk
  ext v
  have h1 : ∀ i, inner ℝ (∇ (fun y ↦ g y i) x) v = fderiv ℝ g x v i := fun i ↦ by
    rw [← toDual_apply_apply, toDual_gradient, fderiv_apply hd i]
    rfl
  change fderiv ℝ g x v = 0 ↔ v ∈ (Submodule.span ℝ _)ᗮ
  rw [Submodule.mem_orthogonal]
  constructor
  · intro hv u hu
    induction hu using Submodule.span_induction with
    | mem u hu => obtain ⟨i, rfl⟩ := hu; rw [h1, hv]; rfl
    | zero => simp
    | add u w _ _ hu hw => rw [inner_add_left, hu, hw, add_zero]
    | smul c u _ hu => rw [inner_smul_left, hu, mul_zero]
  · intro hv
    ext i
    rw [← h1, hv _ (Submodule.subset_span ⟨i, rfl⟩)]
    rfl

/-- Entry 92. **The gradient is orthogonal to the level sets**. Let `f : E → ℝ` be `C^k` (`k ≠ 0`) on an
open set `U` of a euclidean space of dimension `p + 1`, and let `x ∈ U` with `∇f(x) ≠ 0`. Then the level set
of `f` through `x` is near `x` a submanifold of dimension `p`, whose tangent space at `x` is the orthogonal
of `∇f(x)`. -/
theorem levelSet (hk : k ≠ 0) (hE : finrank ℝ E = p + 1) {f : E → ℝ} {U : Set E} (hU : IsOpen U)
    (hf : ContDiffOn ℝ k f U) (hx : x ∈ U) (h0 : ∇ f x ≠ 0) :
    Submanifold.IsSubmanifoldAt k p 1 {y ∈ U | f y = f x} x ∧
      Submanifold.tangentSpace {y ∈ U | f y = f x} x = (Submodule.span ℝ {∇ f x})ᗮ := by
  have hd := (hf.contDiffAt (hU.mem_nhds hx)).differentiableAt hk
  have h1 : HasFDerivAt (fun y (_ : Fin 1) ↦ f y - f x)
      (ContinuousLinearMap.pi fun _ ↦ fderiv ℝ f x) x :=
    hasFDerivAt_pi.2 fun _ ↦ hd.hasFDerivAt.sub_const _
  have hxM : x ∈ {y ∈ U | f y = f x} := ⟨hx, rfl⟩
  have hin : fderiv ℝ f x (∇ f x) = ‖∇ f x‖ ^ 2 := by
    rw [← toDual_gradient, toDual_apply_apply, real_inner_self_eq_norm_sq]
  have H : Submanifold.IsLocalEquation k (fun y (_ : Fin 1) ↦ f y - f x) {y ∈ U | f y = f x} x := by
    refine ⟨U, hU, hx, contDiffOn_pi.2 fun _ ↦ hf.sub contDiffOn_const, ?_, fun y hy ↦ ?_⟩
    · rw [h1.fderiv]
      intro v
      refine ⟨(v 0 / ‖∇ f x‖ ^ 2) • ∇ f x, ?_⟩
      ext i
      rw [Subsingleton.elim i 0]
      have : ‖∇ f x‖ ≠ 0 := norm_ne_zero_iff.2 h0
      change fderiv ℝ f x ((v 0 / ‖∇ f x‖ ^ 2) • ∇ f x) = v 0
      rw [map_smul, hin, smul_eq_mul]
      field_simp
    · constructor
      · rintro ⟨-, h⟩
        ext i; simp [h]
      · intro h
        exact ⟨hy, sub_eq_zero.1 (congrFun h 0)⟩
  refine ⟨(Submanifold.isSubmanifoldAt_iff_equation hk hE hxM).2 ⟨_, H⟩, ?_⟩
  rw [tangentSpace_eq_orthogonal_gradients hk hE H hxM]
  have h2 : ∇ (fun y ↦ f y - f x) x = ∇ f x := by
    have h3 : fderiv ℝ (fun y ↦ f y - f x) x = fderiv ℝ f x := fderiv_sub_const _
    simp only [gradient, h3]
  simp [h2, range_const]

omit [FiniteDimensional ℝ E] in
/-- Entry 92. The gradient is the direction of steepest ascent: among the unit vectors `v`, the
directional derivative `df_x(v)` is at most `‖∇f(x)‖`, with equality if and only if `v = ∇f(x) / ‖∇f(x)‖`
(when `∇f(x) ≠ 0`). -/
theorem steepest_ascent {f : E → ℝ} (h0 : ∇ f x ≠ 0) {v : E} (hv : ‖v‖ = 1) :
    fderiv ℝ f x v ≤ ‖∇ f x‖ ∧ (fderiv ℝ f x v = ‖∇ f x‖ ↔ v = ‖∇ f x‖⁻¹ • ∇ f x) := by
  have h1 : fderiv ℝ f x v = inner ℝ (∇ f x) v := by
    rw [← toDual_apply_apply, toDual_gradient]
  have h2 := real_inner_le_norm (∇ f x) v
  have h3 := inner_eq_norm_mul_iff_real (x := ∇ f x) (y := v)
  rw [hv, mul_one] at h2 h3
  rw [h1]
  refine ⟨h2, h3.trans ?_⟩
  have h4 : ‖∇ f x‖ ≠ 0 := norm_ne_zero_iff.2 h0
  rw [one_smul, eq_inv_smul_iff₀ h4]
  exact eq_comm

end Undergrad.GradientGeometry
