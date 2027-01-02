import Thousand.Analysis2LumerPhillips
import Mathlib.Analysis.InnerProductSpace.LinearPMap
import Mathlib.Analysis.InnerProductSpace.Calculus
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-! # Stone's theorem on one-parameter unitary groups -/

open Filter Topology Set MeasureTheory
open scoped InnerProductSpace

namespace Thousand.Stone

open Thousand.HilleYosida (IsC0Semigroup Gen IsGenerator)
open Thousand.LumerPhillips

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]

lemma pos_subset : Ioi (0 : ℝ) ⊆ {0}ᶜ := fun _ ht => ne_of_gt (mem_Ioi.1 ht)

/-! ## Semigroups of contractions which are inverse to each other -/

/-- A strongly continuous semigroup of contractions. -/
structure Contr (T : ℝ → H →L[ℂ] H) : Prop where
  semigroup : IsC0Semigroup T
  norm_le : ∀ t, 0 ≤ t → ‖T t‖ ≤ 1

namespace Contr

variable {T P M : ℝ → H →L[ℂ] H}

lemma cont (hT : Contr T) (x : H) : Continuous fun s : ℝ => T (max s 0) x :=
  HilleYosida.continuous_orbit (M := 1) (ω := 0) hT.semigroup (fun t ht => by simpa using hT.norm_le t ht) x

lemma apply_le (hT : Contr T) {t : ℝ} (ht : 0 ≤ t) (x : H) : ‖T t x‖ ≤ ‖x‖ := by
  simpa using (T t).le_of_opNorm_le (hT.norm_le t ht) x

/-- Joint continuity. -/
lemma cont_comp (hT : Contr T) {u : ℝ → H} (hu : Continuous u) : Continuous fun s : ℝ => T (max s 0) (u s) := by
  refine continuous_iff_continuousAt.2 fun t => ?_
  have h1 : Tendsto (fun s => T (max s 0) (u s - u t)) (𝓝 t) (𝓝 0) := by
    refine squeeze_zero_norm (fun s => hT.apply_le (le_max_right _ _) _) ?_
    have := ((hu.sub continuous_const).norm (f := fun s => u s - u t)).tendsto t
    simpa using this
  have h2 := h1.add ((hT.cont (u t)).tendsto t)
  rw [zero_add] at h2
  refine h2.congr fun s => ?_
  rw [← map_add, sub_add_cancel]

lemma gen_apply (hT : Contr T) {x y : H} (h : Gen T x y) {t : ℝ} (ht : 0 ≤ t) : Gen T (T t x) (T t y) := by
  refine (((T t).continuous.tendsto y).comp h).congr' ?_
  filter_upwards [self_mem_nhdsWithin] with s hs
  have hs : 0 < s := hs
  have h1 : T t (T s x) = T s (T t x) := by
    have := hT.semigroup.add t s ht hs.le
    rw [add_comm, hT.semigroup.add s t hs.le ht] at this
    exact (congrArg (fun L : H →L[ℂ] H => L x) this).symm
  change T t (s⁻¹ • (T s x - x)) = s⁻¹ • (T s (T t x) - T t x)
  rw [← h1, ← map_sub]
  exact ((T t).restrictScalars ℝ).map_smul _ _

/-- If the generators of `P` and `M` are opposite on a dense set stable under `M`, then `P t M t = 1`. -/
lemma inverse (hP : Contr P) (hM : Contr M) {D : Set H} (hD : Dense D)
    (hgen : ∀ x ∈ D, ∃ y, Gen P x y ∧ Gen M x (-y)) (hinv : ∀ x ∈ D, ∀ t, 0 ≤ t → M t x ∈ D) {t : ℝ}
    (ht : 0 ≤ t) : P t * M t = 1 := by
  have key : ∀ x ∈ D, P t (M t x) = x := fun x hx => by
    let f : ℝ → H := fun s => P (max s 0) (M (max s 0) x)
    have hf : Continuous f := hP.cont_comp (hM.cont x)
    have hd : ∀ s, 0 ≤ s → HasDerivWithinAt f 0 (Ici s) s := fun s hs => by
      obtain ⟨y, hy1, hy2⟩ := hgen _ (hinv x hx s hs)
      generalize hz : M s x = z at hy1 hy2
      -- the derivative at `0` of `P h (M h z)` vanishes
      have h1 : Tendsto (fun h : ℝ => h⁻¹ • (P h (M h z) - z)) (𝓝[>] 0) (𝓝 0) := by
        have h2 : Tendsto (fun h : ℝ => P h (h⁻¹ • (M h z - z))) (𝓝[>] 0) (𝓝 (-y)) := by
          have h3 : Tendsto (fun h : ℝ => P h (h⁻¹ • (M h z - z) - -y)) (𝓝[>] 0) (𝓝 0) := by
            refine squeeze_zero_norm' ?_ (tendsto_iff_norm_sub_tendsto_zero.1 hy2)
            filter_upwards [self_mem_nhdsWithin] with h hh using hP.apply_le (le_of_lt hh) _
          have h4 := h3.add (hP.semigroup.tendsto (-y))
          rw [zero_add] at h4
          refine h4.congr fun h => ?_
          rw [← map_add, sub_add_cancel]
        have h5 := h2.add hy1
        rw [neg_add_cancel] at h5
        refine h5.congr fun h => ?_
        have h6 : P h (h⁻¹ • (M h z - z)) = h⁻¹ • P h (M h z - z) := ((P h).restrictScalars ℝ).map_smul _ _
        rw [h6, map_sub, ← smul_add, sub_add_sub_cancel]
      rw [← hasDerivWithinAt_Ioi_iff_Ici, hasDerivWithinAt_iff_tendsto_slope' (by simp)]
      have h7 : Tendsto (fun r : ℝ => P s ((r - s)⁻¹ • (P (r - s) (M (r - s) z) - z))) (𝓝[>] s) (𝓝 0) := by
        have h8 : Tendsto (fun r : ℝ => r - s) (𝓝[>] s) (𝓝[>] 0) := by
          refine tendsto_nhdsWithin_iff.2 ⟨?_, ?_⟩
          · have : Tendsto (fun r : ℝ => r - s) (𝓝 s) (𝓝 (s - s)) := (continuous_id.sub continuous_const).tendsto s
            rw [sub_self] at this; exact this.mono_left nhdsWithin_le_nhds
          · filter_upwards [self_mem_nhdsWithin] with r hr using (sub_pos.2 hr : 0 < r - s)
        have := ((P s).continuous.tendsto 0).comp (h1.comp h8)
        rw [map_zero] at this; exact this
      refine h7.congr' ?_
      filter_upwards [self_mem_nhdsWithin] with r hr
      have hr : 0 < r - s := sub_pos.2 hr
      have h9 : ((P s).restrictScalars ℝ) ((r - s)⁻¹ • (P (r - s) (M (r - s) z) - z)) =
        (r - s)⁻¹ • P s (P (r - s) (M (r - s) z) - z) := map_smul _ _ _
      change P s _ = _ at h9
      rw [h9, slope_def_module, map_sub]
      congr 2
      · change _ = P (max r 0) (M (max r 0) x)
        rw [max_eq_left (by linarith : 0 ≤ r), ← hz]
        have e1 : P r = P s * P (r - s) := by rw [← hP.semigroup.add _ _ hs hr.le, add_sub_cancel]
        have e2 : M r = M (r - s) * M s := by rw [← hM.semigroup.add _ _ hr.le hs, sub_add_cancel]
        rw [e1, e2]; rfl
      · change _ = P (max s 0) (M (max s 0) x)
        rw [max_eq_left hs, hz]
    have h1 := constant_of_has_deriv_right_zero (f := f) (a := 0) (b := t) hf.continuousOn
      (fun s hs => hd s hs.1) t ⟨ht, le_rfl⟩
    simpa [f, max_eq_left ht, hP.semigroup.zero, hM.semigroup.zero] using h1
  refine ContinuousLinearMap.ext fun x => ?_
  exact congrFun (Continuous.ext_on hD ((P t).continuous.comp (M t).continuous) continuous_id key) x

end Contr

/-! ## Unitary groups -/

section Complete

variable [CompleteSpace H]

/-- A strongly continuous one-parameter group of unitary operators. -/
structure IsUnitaryGroup (U : ℝ → H →L[ℂ] H) : Prop where
  unitary : ∀ t, U t ∈ unitary (H →L[ℂ] H)
  add : ∀ s t, U (s + t) = U s * U t
  continuous : ∀ x, Continuous fun t => U t x

/-- The (unbounded) operator `A` is the infinitesimal generator of `U`, i.e. `U t = exp (i t A)`: `x` is in the
domain of `A` and `A x = y` if and only if `t ↦ U t x` is differentiable at `0` with derivative `i y`. -/
def Generates (A : H →ₗ.[ℂ] H) (U : ℝ → H →L[ℂ] H) : Prop :=
  ∀ x y, (∃ h : x ∈ A.domain, A ⟨x, h⟩ = y) ↔ HasDerivAt (fun t => U t x) (Complex.I • y) 0

namespace IsUnitaryGroup

variable {U V : ℝ → H →L[ℂ] H} {A : H →ₗ.[ℂ] H}

lemma zero (hU : IsUnitaryGroup U) : U 0 = 1 := by
  have h1 := hU.add 0 0
  rw [add_zero] at h1
  have h2 := (Unitary.mem_iff.1 (hU.unitary 0)).1
  calc U 0 = star (U 0) * U 0 * U 0 := by rw [h2, one_mul]
    _ = star (U 0) * U 0 := by rw [mul_assoc, ← h1]
    _ = 1 := h2

lemma mul_neg (hU : IsUnitaryGroup U) (t : ℝ) : U t * U (-t) = 1 := by
  rw [← hU.add, add_neg_cancel, hU.zero]

lemma star_eq (hU : IsUnitaryGroup U) (t : ℝ) : star (U t) = U (-t) := by
  have h2 := (Unitary.mem_iff.1 (hU.unitary t)).1
  calc star (U t) = star (U t) * (U t * U (-t)) := by rw [hU.mul_neg, mul_one]
    _ = U (-t) := by rw [← mul_assoc, h2, one_mul]

lemma inner_left (hU : IsUnitaryGroup U) (t : ℝ) (x y : H) : ⟪U t x, y⟫_ℂ = ⟪x, U (-t) y⟫_ℂ := by
  rw [← hU.star_eq, ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_right]

lemma norm_apply (hU : IsUnitaryGroup U) (t : ℝ) (x : H) : ‖U t x‖ = ‖x‖ := by
  have h : ⟪U t x, U t x⟫_ℂ = ⟪x, x⟫_ℂ := by
    rw [hU.inner_left]
    change ⟪x, (U (-t) * U t) x⟫_ℂ = _
    rw [← hU.add, neg_add_cancel, hU.zero]; rfl
  rw [inner_self_eq_norm_sq_to_K, inner_self_eq_norm_sq_to_K] at h
  have h1 : ‖U t x‖ ^ 2 = ‖x‖ ^ 2 := by exact_mod_cast h
  exact (pow_left_inj₀ (norm_nonneg _) (norm_nonneg _) two_ne_zero).1 h1

lemma contr (hU : IsUnitaryGroup U) : Contr fun t => U t := by
  refine ⟨⟨hU.zero, fun s t _ _ => hU.add s t, fun x => ?_⟩, fun t _ => ?_⟩
  · have := (hU.continuous x).tendsto 0
    rw [hU.zero] at this
    exact this.mono_left nhdsWithin_le_nhds
  · exact ContinuousLinearMap.opNorm_le_bound _ zero_le_one fun x => by rw [hU.norm_apply, one_mul]

lemma neg (hU : IsUnitaryGroup U) : IsUnitaryGroup fun t => U (-t) :=
  ⟨fun t => hU.unitary _, fun s t => by rw [neg_add, hU.add], fun x => (hU.continuous x).comp continuous_neg⟩

/-- Differentiability at `0` gives differentiability everywhere. -/
lemma hasDerivAt (hU : IsUnitaryGroup U) {x y : H} (h : HasDerivAt (fun t => U t x) y 0) (t : ℝ) :
    HasDerivAt (fun t => U t x) (U t y) t := by
  have h1 : HasDerivAt (fun s => U (s - t) x) y t := by
    have h2 : HasDerivAt (fun t => U t x) y (t - t) := by rwa [sub_self]
    have h3 := HasDerivAt.scomp (h := fun s : ℝ => s - t) t h2 ((hasDerivAt_id t).sub_const t)
    rw [one_smul] at h3; exact h3
  have h4 := ((U t).restrictScalars ℝ).hasFDerivAt.comp_hasDerivAt t h1
  refine h4.congr_of_eventuallyEq (Eventually.of_forall fun s => ?_)
  change U s x = (U t * U (s - t)) x
  rw [← hU.add, add_sub_cancel]

lemma hasDerivAt_apply (hU : IsUnitaryGroup U) {x y : H} (h : HasDerivAt (fun t => U t x) y 0) (s : ℝ) :
    HasDerivAt (fun t => U t (U s x)) (U s y) 0 := by
  have h4 := ((U s).restrictScalars ℝ).hasFDerivAt.comp_hasDerivAt 0 h
  refine h4.congr_of_eventuallyEq (Eventually.of_forall fun t => ?_)
  change (U t * U s) x = (U s * U t) x
  rw [← hU.add, ← hU.add, add_comm]

lemma gen (hU : IsUnitaryGroup U) {x y : H} (h : HasDerivAt (fun t => U t x) y 0) : Gen (fun t => U t) x y := by
  have h1 := (hasDerivAt_iff_tendsto_slope_zero.1 h).mono_left
    (nhdsWithin_mono (0 : ℝ) pos_subset)
  refine h1.congr fun t => ?_
  rw [zero_add, hU.zero]; rfl

lemma hasDerivAt_neg {x y : H} (h : HasDerivAt (fun t => U t x) y 0) :
    HasDerivAt (fun t => U (-t) x) (-y) 0 := by
  have h2 : HasDerivAt (fun t => U t x) y (-0) := by rwa [neg_zero]
  have h3 := h2.scomp (0 : ℝ) (_root_.hasDerivAt_neg (0 : ℝ))
  rw [neg_smul, one_smul] at h3; exact h3

/-- The vectors at which the orbit is differentiable are dense. -/
lemma dense (hU : IsUnitaryGroup U) : Dense {x : H | ∃ y, HasDerivAt (fun t => U t x) y 0} := fun x => by
  have hc := hU.continuous x
  have hi : ∀ a b, IntervalIntegrable (fun s => U s x) volume a b := fun a b => hc.intervalIntegrable a b
  have h1 := (hasDerivAt_iff_tendsto_slope_zero.1 (hc.integral_hasStrictDerivAt 0 0).hasDerivAt)
  rw [hU.zero] at h1
  refine mem_closure_of_tendsto h1 (Eventually.of_forall fun h => ?_)
  simp only [zero_add, intervalIntegral.integral_same, sub_zero]
  refine ⟨h⁻¹ • (U h x - U 0 x), ?_⟩
  have h2 : ∀ t, U t (h⁻¹ • ∫ s in (0 : ℝ)..h, U s x) =
      h⁻¹ • ((∫ s in (0 : ℝ)..t + h, U s x) - ∫ s in (0 : ℝ)..t, U s x) := fun t => by
    have e1 : U t (h⁻¹ • ∫ s in (0 : ℝ)..h, U s x) = h⁻¹ • U t (∫ s in (0 : ℝ)..h, U s x) :=
      ((U t).restrictScalars ℝ).map_smul _ _
    have e2 : U t (∫ s in (0 : ℝ)..h, U s x) = ∫ s in (0 : ℝ)..h, U t (U s x) :=
      (ContinuousLinearMap.intervalIntegral_comp_comm ((U t).restrictScalars ℝ) (hi 0 h)).symm
    have e3 : (∫ s in (0 : ℝ)..h, U t (U s x)) = ∫ s in (0 : ℝ)..h, U (t + s) x :=
      intervalIntegral.integral_congr fun s _ => by
        change (U t * U s) x = _; rw [← hU.add]
    rw [e1, e2, e3, intervalIntegral.integral_comp_add_left (fun s => U s x) t, add_zero,
      intervalIntegral.integral_interval_sub_left (hi _ _) (hi _ _)]
  simp only [h2]
  have h3 : HasDerivAt (fun t => ∫ s in (0 : ℝ)..t + h, U s x) (U h x) 0 := by
    have h4 : HasDerivAt (fun t => ∫ s in (0 : ℝ)..t, U s x) (U (0 + h) x) (0 + h) :=
      (hc.integral_hasStrictDerivAt 0 (0 + h)).hasDerivAt
    have h5 := h4.scomp (0 : ℝ) ((hasDerivAt_id (0 : ℝ)).add_const h)
    rw [one_smul, zero_add] at h5; exact h5
  exact (h3.sub (hc.integral_hasStrictDerivAt 0 0).hasDerivAt).const_smul _

/-- The generator of a unitary group exists. -/
lemma exists_generator (hU : IsUnitaryGroup U) : ∃ A : H →ₗ.[ℂ] H, Generates A U := by
  let g : Submodule ℂ (H × H) :=
    { carrier := {p | HasDerivAt (fun t => U t p.1) (Complex.I • p.2) 0}
      add_mem' := fun {p q} hp hq => by
        have h : HasDerivAt (fun t => U t p.1 + U t q.1) (Complex.I • p.2 + Complex.I • q.2) 0 := HasDerivAt.add hp hq
        change HasDerivAt (fun t => U t (p.1 + q.1)) (Complex.I • (p.2 + q.2)) 0
        simpa only [map_add, smul_add] using h
      zero_mem' := by
        change HasDerivAt (fun t => U t (0 : H)) (Complex.I • (0 : H)) 0
        simpa only [map_zero, smul_zero] using hasDerivAt_const (0 : ℝ) (0 : H)
      smul_mem' := fun c p hp => by
        have h : HasDerivAt (fun t => c • U t p.1) (c • Complex.I • p.2) 0 := HasDerivAt.const_smul c hp
        change HasDerivAt (fun t => U t (c • p.1)) (Complex.I • (c • p.2)) 0
        rw [smul_comm]
        simpa only [map_smul] using h }
  have hg : ∀ x ∈ g, x.1 = 0 → x.2 = 0 := fun x hx h0 => by
    have h1 : HasDerivAt (fun t => U t x.1) (Complex.I • x.2) 0 := hx
    rw [h0] at h1
    simp only [map_zero] at h1
    exact (smul_eq_zero.1 (h1.unique (hasDerivAt_const _ _))).resolve_left Complex.I_ne_zero
  refine ⟨g.toLinearPMap, fun x y => ?_⟩
  have h1 := LinearPMap.mem_graph_iff (f := g.toLinearPMap) (x := (x, y))
  rw [Submodule.toLinearPMap_graph_eq g hg] at h1
  refine Iff.trans ?_ h1.symm
  constructor
  · rintro ⟨h, rfl⟩; exact ⟨⟨x, h⟩, rfl, rfl⟩
  · rintro ⟨⟨z, hz⟩, rfl, h⟩; exact ⟨hz, h⟩

lemma dense_domain (hU : IsUnitaryGroup U) (hA : Generates A U) : Dense (A.domain : Set H) := by
  refine hU.dense.mono ?_
  rintro x ⟨y, hy⟩
  have h1 : Complex.I • (-Complex.I • y) = y := by rw [smul_smul]; simp
  obtain ⟨h, -⟩ := (hA x (-Complex.I • y)).2 (by rwa [h1])
  exact h

/-- The generator of a unitary group is self-adjoint. -/
lemma isSelfAdjoint (hU : IsUnitaryGroup U) (hA : Generates A U) : IsSelfAdjoint A := by
  have hd := hU.dense_domain hA
  have hder : ∀ x : A.domain, HasDerivAt (fun t => U t (x : H)) (Complex.I • A x) 0 := fun x => (hA _ _).1 ⟨x.2, rfl⟩
  have hsymm : A.IsFormalAdjoint A := fun x y => by
    have h1 : HasDerivAt (fun t => ⟪U t (x : H), (y : H)⟫_ℂ) ⟪Complex.I • A x, (y : H)⟫_ℂ 0 := by
      have := (hder x).inner ℂ (hasDerivAt_const (0 : ℝ) (y : H))
      simpa only [inner_zero_right, zero_add] using this
    have h2 : HasDerivAt (fun t => ⟪(x : H), U (-t) (y : H)⟫_ℂ) ⟪(x : H), -(Complex.I • A y)⟫_ℂ 0 := by
      have := (hasDerivAt_const (0 : ℝ) (x : H)).inner ℂ (hasDerivAt_neg (hder y))
      simpa only [inner_zero_left, add_zero] using this
    simp only [hU.inner_left] at h1
    have h3 := h1.unique h2
    rw [inner_smul_left, inner_neg_right, inner_smul_right, Complex.conj_I, neg_mul] at h3
    exact mul_left_cancel₀ Complex.I_ne_zero (neg_injective h3)
  refine (LinearPMap.eq_of_le_of_domain_eq (hsymm.le_adjoint hd) (le_antisymm (hsymm.le_adjoint hd).1 fun y hy => ?_)).symm
  obtain ⟨w, hw⟩ := (LinearPMap.mem_adjoint_domain_iff_exists y).1 hy
  -- the orbit of `y` is the integral of `i U s w`
  have hc : Continuous fun s => U s (Complex.I • w) := hU.continuous _
  have key : ∀ t, U t y - y = ∫ s in (0 : ℝ)..t, U s (Complex.I • w) := fun t => by
    refine hd.eq_of_inner_left ℂ fun x hx => ?_
    have h1 : ∀ s, HasDerivAt (fun s => ⟪U s y, x⟫_ℂ) ⟪U s (Complex.I • w), x⟫_ℂ s := fun s => by
      have h2 : HasDerivAt (fun s => U (-s) x) (U (-s) (-(Complex.I • A ⟨x, hx⟩))) s :=
        hU.neg.hasDerivAt (hasDerivAt_neg (hder ⟨x, hx⟩)) s
      have h3 := (hasDerivAt_const s y).inner ℂ h2
      simp only [inner_zero_left, add_zero] at h3
      have h4 : ⟪y, U (-s) (-(Complex.I • A ⟨x, hx⟩))⟫_ℂ = ⟪U s (Complex.I • w), x⟫_ℂ := by
        obtain ⟨h5, h6⟩ := (hA _ _).2 (hU.hasDerivAt_apply (hder ⟨x, hx⟩) (-s) |> fun h => by
          rw [map_smul] at h; exact h)
        have h7 := hw ⟨_, h5⟩
        rw [h6] at h7
        rw [map_neg, map_smul, inner_neg_right, inner_smul_right, ← h7, map_smul, inner_smul_left, Complex.conj_I,
          hU.inner_left]
        change _ = -Complex.I * ⟪w, U (-s) x⟫_ℂ
        ring
      rw [h4] at h3
      refine h3.congr_of_eventuallyEq (Eventually.of_forall fun s => ?_)
      exact hU.inner_left s y x
    have h2 : Continuous fun s => ⟪U s (Complex.I • w), x⟫_ℂ := hc.inner continuous_const
    have h3 := intervalIntegral.integral_eq_sub_of_hasDerivAt (a := 0) (b := t) (fun s _ => h1 s)
      (h2.intervalIntegrable (μ := volume) 0 t)
    rw [hU.zero] at h3
    have h4 : ⟪∫ s in (0 : ℝ)..t, U s (Complex.I • w), x⟫_ℂ = ∫ s in (0 : ℝ)..t, ⟪U s (Complex.I • w), x⟫_ℂ := by
      have h5 := ContinuousLinearMap.intervalIntegral_comp_comm ((innerSL ℂ x).restrictScalars ℝ)
        (hc.intervalIntegrable (μ := volume) 0 t)
      have h6 : ∀ v, ⟪v, x⟫_ℂ = (starRingEnd ℂ) ⟪x, v⟫_ℂ := fun v => (inner_conj_symm v x).symm
      rw [h6, show ⟪x, ∫ s in (0 : ℝ)..t, U s (Complex.I • w)⟫_ℂ = ∫ s in (0 : ℝ)..t, ⟪x, U s (Complex.I • w)⟫_ℂ
        from h5.symm]
      rw [← intervalIntegral.intervalIntegral_conj]
      exact intervalIntegral.integral_congr fun s _ => (h6 _).symm
    rw [h4, h3, inner_sub_left]; rfl
  have h1 : HasDerivAt (fun t => U t y) (Complex.I • w) 0 := by
    have h2 := (hc.integral_hasStrictDerivAt 0 0).hasDerivAt.add_const y
    rw [hU.zero] at h2
    refine h2.congr_of_eventuallyEq (Eventually.of_forall fun t => ?_)
    change U t y = (∫ s in (0 : ℝ)..t, U s (Complex.I • w)) + y
    rw [← key, sub_add_cancel]
  exact ((hA y w).2 h1).1

/-- A unitary group is determined by its generator. -/
lemma eq_of_generates (hU : IsUnitaryGroup U) (hV : IsUnitaryGroup V) (hAU : Generates A U)
    (hAV : Generates A V) : U = V := by
  have hstab : ∀ {W : ℝ → H →L[ℂ] H}, IsUnitaryGroup W → Generates A W → ∀ x ∈ A.domain, ∀ t, W t x ∈ A.domain :=
    fun hW hAW x hx t => by
      have h1 := hW.hasDerivAt_apply ((hAW x _).1 ⟨hx, rfl⟩) t
      rw [map_smul] at h1
      exact ((hAW _ _).2 h1).1
  have hd := hU.dense_domain hAU
  have h1 : ∀ t, 0 ≤ t → U t * V (-t) = 1 := fun t ht =>
    hU.contr.inverse hV.neg.contr hd (fun x hx => ⟨Complex.I • A ⟨x, hx⟩, hU.gen ((hAU _ _).1 ⟨hx, rfl⟩),
      hV.neg.gen (hasDerivAt_neg ((hAV _ _).1 ⟨hx, rfl⟩))⟩) (fun x hx t _ => hstab hV hAV x hx _) ht
  have h2 : ∀ t, 0 ≤ t → V t * U (-t) = 1 := fun t ht =>
    hV.contr.inverse hU.neg.contr hd (fun x hx => ⟨Complex.I • A ⟨x, hx⟩, hV.gen ((hAV _ _).1 ⟨hx, rfl⟩),
      hU.neg.gen (hasDerivAt_neg ((hAU _ _).1 ⟨hx, rfl⟩))⟩) (fun x hx t _ => hstab hU hAU x hx _) ht
  funext t
  rcases le_total 0 t with ht | ht
  · calc U t = U t * (V (-t) * V (- -t)) := by rw [hV.mul_neg, mul_one]
      _ = V t := by rw [← mul_assoc, h1 t ht, one_mul, neg_neg]
  · have h3 := h2 (-t) (by linarith)
    rw [neg_neg] at h3
    calc U t = V t * V (-t) * U t := by rw [hV.mul_neg, one_mul]
      _ = V t := by rw [mul_assoc, h3, mul_one]

end IsUnitaryGroup

/-! ## From self-adjoint operators to unitary groups -/

section Existence

variable {A : H →ₗ.[ℂ] H}

lemma symm_of_selfAdjoint (hA : IsSelfAdjoint A) (x y : A.domain) : ⟪A x, (y : H)⟫_ℂ = ⟪(x : H), A y⟫_ℂ := by
  have h := LinearPMap.adjoint_isFormalAdjoint (T := A) hA.dense_domain
  rw [LinearPMap.isSelfAdjoint_def.1 hA] at h
  exact h x y

lemma mem_of_selfAdjoint (hA : IsSelfAdjoint A) {z w : H} (h : ∀ x : A.domain, ⟪w, (x : H)⟫_ℂ = ⟪z, A x⟫_ℂ) :
    ∃ hz : z ∈ A.domain, A ⟨z, hz⟩ = w := by
  have h1 := LinearPMap.mem_adjoint_domain_of_exists z ⟨w, h⟩
  have h2 := LinearPMap.adjoint_apply_eq hA.dense_domain ⟨z, h1⟩ h
  have h3 : (z, w) ∈ (A.adjoint).graph := (LinearPMap.mem_graph_iff _).2 ⟨⟨z, h1⟩, rfl, h2⟩
  rw [LinearPMap.isSelfAdjoint_def.1 hA, LinearPMap.mem_graph_iff] at h3
  obtain ⟨⟨_, h4⟩, rfl, h5⟩ := h3
  exact ⟨h4, h5⟩

lemma norm_sq_sub (hA : IsSelfAdjoint A) {s : ℂ} (hs : s = Complex.I ∨ s = -Complex.I) (c : ℝ) (x : A.domain) :
    ‖c • (x : H) - s • A x‖ ^ 2 = (c * ‖(x : H)‖) ^ 2 + ‖A x‖ ^ 2 := by
  have h1 : (⟪(x : H), A x⟫_ℂ).im = 0 := by
    have h2 := symm_of_selfAdjoint hA x x
    rw [← inner_conj_symm] at h2
    have := congrArg Complex.im h2
    rw [Complex.conj_im] at this; linarith
  have h3 : (⟪c • (x : H), s • A x⟫_ℂ).re = 0 := by
    rw [← Complex.coe_smul, inner_smul_left, inner_smul_right, Complex.conj_ofReal, Complex.re_ofReal_mul]
    rcases hs with rfl | rfl <;> simp [h1]
  have h4 := @norm_sub_sq ℂ _ _ _ _ (c • (x : H)) (s • A x)
  change _ = _ - 2 * (⟪c • (x : H), s • A x⟫_ℂ).re + _ at h4
  have h5 : ‖s‖ = 1 := by rcases hs with rfl | rfl <;> simp
  rw [h4, h3, norm_smul, norm_smul, h5, Real.norm_eq_abs, mul_pow, sq_abs]; ring

lemma exists_semigroup (hA : IsSelfAdjoint A) {s : ℂ} (hs : s = Complex.I ∨ s = -Complex.I) :
    ∃ T : ℝ → H →L[ℂ] H, Contr T ∧ ∀ x y, (∃ h : x ∈ A.domain, s • A ⟨x, h⟩ = y) ↔ Gen T x y := by
  have hs2 : s * s = -1 := by rcases hs with rfl | rfl <;> simp
  have hsc : (starRingEnd ℂ) s = -s := by rcases hs with rfl | rfl <;> simp
  suffices h : Dissipative (s • A) ∧ RangeTop (s • A) 1 by
    obtain ⟨T, h1, h2, h3⟩ := (lumer_phillips (s • A)).2 ⟨hA.dense_domain, h.1, 1, one_pos, h.2⟩
    exact ⟨T, ⟨h1, h2⟩, h3⟩
  refine ⟨fun c hc x => ?_, ?_⟩
  · refine le_of_sq_le_sq ?_ (norm_nonneg _)
    have := norm_sq_sub hA hs c x
    change _ ≤ ‖c • (x : H) - s • A x‖ ^ 2
    rw [this]; exact le_add_of_nonneg_right (sq_nonneg _)
  · -- the range of `1 - s A` is closed and its orthogonal complement is trivial
    let L : A.graph →L[ℂ] H := ((ContinuousLinearMap.fst ℂ H H) - s • (ContinuousLinearMap.snd ℂ H H)).comp
      A.graph.subtypeL
    have hLx : ∀ p : A.graph, ∃ x : A.domain, (x : H) = (p : H × H).1 ∧ A x = (p : H × H).2 := fun p =>
      (LinearPMap.mem_graph_iff _).1 p.2
    have hL : ∀ p : A.graph, ‖p‖ ≤ ((1 : NNReal) : ℝ) * ‖L p‖ := fun p => by
      obtain ⟨x, hx1, hx2⟩ := hLx p
      have h1 : L p = (1 : ℝ) • (x : H) - s • A x := by rw [hx1, hx2, one_smul]; rfl
      have h2 := norm_sq_sub hA hs 1 x
      rw [← h1, one_mul] at h2
      have h3 : ‖p‖ = max ‖(x : H)‖ ‖A x‖ := by rw [hx1, hx2]; rfl
      rw [h3, NNReal.coe_one, one_mul]
      exact max_le (le_of_sq_le_sq (by rw [h2]; exact le_add_of_nonneg_right (sq_nonneg _)) (norm_nonneg _))
        (le_of_sq_le_sq (by rw [h2]; exact le_add_of_nonneg_left (sq_nonneg _)) (norm_nonneg _))
    have hcl : _root_.IsClosed (A.graph : Set (H × H)) := hA.isClosed
    haveI : CompleteSpace A.graph := hcl.completeSpace_coe
    have hR : _root_.IsClosed (Set.range L) :=
      (ContinuousLinearMap.antilipschitz_of_bound L hL).isClosed_range L.uniformContinuous
    let R : Submodule ℂ H := LinearMap.range (L : A.graph →ₗ[ℂ] H)
    have hRc : _root_.IsClosed (R : Set H) := by rw [LinearMap.coe_range]; exact hR
    haveI : CompleteSpace R := hRc.completeSpace_coe
    have hmem : ∀ x : A.domain, (x : H) - s • A x ∈ R := fun x =>
      ⟨⟨((x : H), A x), (LinearPMap.mem_graph_iff _).2 ⟨x, rfl, rfl⟩⟩, rfl⟩
    have htop : R = ⊤ := by
      rw [← Submodule.orthogonal_eq_bot_iff, Submodule.eq_bot_iff]
      intro z hz
      rw [Submodule.mem_orthogonal'] at hz
      obtain ⟨hzA, hAz⟩ := mem_of_selfAdjoint hA (z := z) (w := s • z) fun x => by
        have h1 := hz _ (hmem x)
        rw [inner_sub_right, inner_smul_right, sub_eq_zero] at h1
        rw [inner_smul_left, hsc, h1, ← mul_assoc, neg_mul, hs2, neg_neg, one_mul]
      have h1 := hz _ (hmem ⟨z, hzA⟩)
      rw [hAz, smul_smul, hs2, neg_one_smul, sub_neg_eq_add, inner_add_right] at h1
      have h2 : ⟪z, z⟫_ℂ = 0 := by
        have : (2 : ℂ) * ⟪z, z⟫_ℂ = 0 := by rw [two_mul]; exact h1
        exact (mul_eq_zero.1 this).resolve_left two_ne_zero
      exact inner_self_eq_zero.1 h2
    intro y
    obtain ⟨p, hp⟩ : y ∈ R := htop ▸ Submodule.mem_top
    obtain ⟨x, hx1, hx2⟩ := hLx p
    refine ⟨x, ?_⟩
    rw [← hp]
    change (1 : ℝ) • (x : H) - s • A x = _
    rw [hx1, hx2, one_smul]; rfl

/-- A self-adjoint operator generates a unitary group. -/
lemma exists_group (hA : IsSelfAdjoint A) : ∃ U : ℝ → H →L[ℂ] H, IsUnitaryGroup U ∧ Generates A U := by
  obtain ⟨P, hP, hPg⟩ := exists_semigroup hA (Or.inl rfl)
  obtain ⟨M, hM, hMg⟩ := exists_semigroup hA (Or.inr rfl)
  have hd := hA.dense_domain
  have hPM : ∀ t, 0 ≤ t → P t * M t = 1 := fun t ht => hP.inverse hM hd
    (fun x hx => ⟨_, (hPg x _).1 ⟨hx, rfl⟩, by rw [← neg_smul]; exact (hMg x _).1 ⟨hx, rfl⟩⟩)
    (fun x hx t ht => ((hMg _ _).2 (hM.gen_apply ((hMg x _).1 ⟨hx, rfl⟩) ht)).1) ht
  have hMP : ∀ t, 0 ≤ t → M t * P t = 1 := fun t ht => hM.inverse hP hd
    (fun x hx => ⟨_, (hMg x _).1 ⟨hx, rfl⟩, by rw [← neg_smul, neg_neg]; exact (hPg x _).1 ⟨hx, rfl⟩⟩)
    (fun x hx t ht => ((hPg _ _).2 (hP.gen_apply ((hPg x _).1 ⟨hx, rfl⟩) ht)).1) ht
  let U : ℝ → H →L[ℂ] H := fun t => P (max t 0) * M (max (-t) 0)
  -- `U (a - b) = P a M b`
  have hab : ∀ a b, 0 ≤ a → 0 ≤ b → U (a - b) = P a * M b := fun a b ha hb => by
    change P (max (a - b) 0) * M (max (-(a - b)) 0) = P a * M b
    rcases le_total b a with h | h
    · rw [max_eq_left (by linarith), max_eq_right (by linarith), hM.semigroup.zero, mul_one]
      have h1 : P a = P (a - b) * P b := by rw [← hP.semigroup.add _ _ (by linarith) hb, sub_add_cancel]
      rw [h1, mul_assoc, hPM b hb, mul_one]
    · rw [max_eq_right (by linarith), max_eq_left (by linarith), hP.semigroup.zero, one_mul]
      have h1 : M b = M a * M (-(a - b)) := by
        rw [← hM.semigroup.add _ _ ha (by linarith)]; congr 1; ring
      rw [h1, ← mul_assoc, hPM a ha, one_mul]
  have hcomm : ∀ a b, 0 ≤ a → 0 ≤ b → M b * P a = P a * M b := fun a b ha hb => by
    have h1 : P b * P a = P a * P b := by rw [← hP.semigroup.add _ _ hb ha, ← hP.semigroup.add _ _ ha hb, add_comm]
    calc M b * P a = M b * (P a * (P b * M b)) := by rw [hPM b hb, mul_one]
      _ = M b * (P b * P a) * M b := by rw [h1]; simp only [mul_assoc]
      _ = P a * M b := by rw [← mul_assoc, hMP b hb, one_mul]
  have hadd : ∀ s t, U (s + t) = U s * U t := fun s t => by
    have e : ∀ r : ℝ, max r 0 - max (-r) 0 = r := fun r => by
      rcases le_total 0 r with h | h
      · rw [max_eq_left h, max_eq_right (by linarith)]; ring
      · rw [max_eq_right h, max_eq_left (by linarith)]; ring
    have h1 : s + t = (max s 0 + max t 0) - (max (-t) 0 + max (-s) 0) := by linarith [e s, e t]
    have p1 := le_max_right s 0
    have p2 := le_max_right t 0
    have p3 := le_max_right (-s) 0
    have p4 := le_max_right (-t) 0
    rw [h1, hab _ _ (by positivity) (by positivity), hP.semigroup.add _ _ p1 p2, hM.semigroup.add _ _ p4 p3]
    change _ = P (max s 0) * M (max (-s) 0) * (P (max t 0) * M (max (-t) 0))
    have h2 : M (max (-t) 0) * M (max (-s) 0) = M (max (-s) 0) * M (max (-t) 0) := by
      rw [← hM.semigroup.add _ _ p4 p3, ← hM.semigroup.add _ _ p3 p4, add_comm]
    rw [h2]
    calc P (max s 0) * P (max t 0) * (M (max (-s) 0) * M (max (-t) 0))
        = P (max s 0) * (P (max t 0) * M (max (-s) 0)) * M (max (-t) 0) := by simp only [mul_assoc]
      _ = _ := by rw [← hcomm _ _ p2 p3]; simp only [mul_assoc]
  have hU0 : U 0 = 1 := by
    change P (max 0 0) * M (max (-0) 0) = 1
    rw [neg_zero, max_self, hP.semigroup.zero, hM.semigroup.zero, one_mul]
  have hUn : ∀ t x, ‖U t x‖ ≤ ‖x‖ := fun t x =>
    (hP.apply_le (le_max_right _ _) _).trans (hM.apply_le (le_max_right _ _) _)
  have hUe : ∀ t x, ‖U t x‖ = ‖x‖ := fun t x => le_antisymm (hUn t x) (by
    have h1 : U (-t) (U t x) = x := by
      change (U (-t) * U t) x = x; rw [← hadd, neg_add_cancel, hU0]; rfl
    calc ‖x‖ = ‖U (-t) (U t x)‖ := by rw [h1]
      _ ≤ _ := hUn _ _)
  have hsum : ∀ x t, U t x = P (max t 0) x + M (max (-t) 0) x - x := fun x t => by
    change P (max t 0) (M (max (-t) 0) x) = _
    rcases le_total 0 t with h | h
    · rw [max_eq_right (by linarith : -t ≤ 0), hM.semigroup.zero]; change _ = _ + x - x; rw [add_sub_cancel_right]; rfl
    · rw [max_eq_right h, hP.semigroup.zero]; change _ = x + _ - x; rw [add_sub_cancel_left]; rfl
  have hUP : ∀ t, 0 ≤ t → U t = P t := fun t ht => by
    have := hab t 0 ht le_rfl
    rwa [sub_zero, hM.semigroup.zero, mul_one] at this
  have hUM : ∀ t, 0 ≤ t → U (-t) = M t := fun t ht => by
    have := hab 0 t le_rfl ht
    rwa [zero_sub, hP.semigroup.zero, one_mul] at this
  have hstar : ∀ t, star (U t) * U t = 1 := fun t => by
    refine ContinuousLinearMap.ext fun x => ext_inner_right ℂ fun y => ?_
    change ⟪star (U t) (U t x), y⟫_ℂ = ⟪x, y⟫_ℂ
    rw [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]
    exact (LinearMap.norm_map_iff_inner_map_map (U t)).1 (hUe t) x y
  refine ⟨U, ⟨fun t => ?_, hadd, fun x => ?_⟩, fun x y => ?_⟩
  · refine Unitary.mem_iff.2 ⟨hstar t, ?_⟩
    have h1 : U t * U (-t) = 1 := by rw [← hadd, add_neg_cancel, hU0]
    have h2 : star (U t) = U (-t) := by
      calc star (U t) = star (U t) * (U t * U (-t)) := by rw [h1, mul_one]
        _ = U (-t) := by rw [← mul_assoc, hstar, one_mul]
    rw [h2, h1]
  · simp only [hsum]
    exact ((hP.cont x).add ((hM.cont x).comp continuous_neg)).sub continuous_const
  · constructor
    · rintro ⟨hx, rfl⟩
      have h1 : Gen P x (Complex.I • A ⟨x, hx⟩) := (hPg x _).1 ⟨hx, rfl⟩
      have h2 : Gen M x (-Complex.I • A ⟨x, hx⟩) := (hMg x _).1 ⟨hx, rfl⟩
      have h3 : HasDerivWithinAt (fun t => U t x) (Complex.I • A ⟨x, hx⟩) (Ioi 0) 0 := by
        rw [hasDerivWithinAt_iff_tendsto_slope' (by simp)]
        refine h1.congr' ?_
        filter_upwards [self_mem_nhdsWithin] with t ht
        rw [slope_def_module, sub_zero, hUP t (le_of_lt ht), hU0]; rfl
      have h4 : HasDerivWithinAt (fun t => U t x) (Complex.I • A ⟨x, hx⟩) (Iio 0) 0 := by
        rw [hasDerivWithinAt_iff_tendsto_slope' (by simp)]
        have h5 : Tendsto (fun t : ℝ => -t) (𝓝[<] 0) (𝓝[>] 0) := by
          have := tendsto_neg_nhdsLT (a := (0 : ℝ)); rwa [neg_zero] at this
        have h6 := (h2.comp h5).neg
        rw [neg_smul, neg_neg] at h6
        refine h6.congr' ?_
        filter_upwards [self_mem_nhdsWithin] with t ht
        have ht : t < 0 := ht
        rw [slope_def_module, sub_zero, hU0]
        have h7 := hUM (-t) (by linarith)
        rw [neg_neg] at h7
        rw [h7, Function.comp_apply, inv_neg, neg_smul, neg_neg]; rfl
      have h5 := h3.union h4
      rw [union_comm, Iio_union_Ioi] at h5
      exact hasDerivAt_iff_tendsto_slope.2 (hasDerivWithinAt_iff_tendsto_slope' (by simp) |>.1 h5)
    · intro h
      have h1 : Gen P x (Complex.I • y) := by
        have h1 := (hasDerivAt_iff_tendsto_slope_zero.1 h).mono_left
          (nhdsWithin_mono (0 : ℝ) pos_subset)
        refine h1.congr' ?_
        filter_upwards [self_mem_nhdsWithin] with t ht
        rw [zero_add, hU0, hUP t (le_of_lt ht)]; rfl
      obtain ⟨h2, h3⟩ := (hPg x _).2 h1
      exact ⟨h2, smul_right_injective H Complex.I_ne_zero h3⟩

end Existence

/-- Q4455030, **Stone's theorem on one-parameter unitary groups**: every strongly continuous one-parameter
group `U` of unitary operators on a complex Hilbert space has exactly one infinitesimal generator `A`, the
operator with `A x = y` exactly when `U t x` has the derivative `i y` at `t = 0`, and `A` is self-adjoint (in
particular densely defined); conversely every self-adjoint, possibly unbounded, operator `A` is the infinitesimal
generator of exactly one strongly continuous one-parameter unitary group, `U t = exp (i t A)`. -/
theorem stone :
    (∀ U : ℝ → H →L[ℂ] H, IsUnitaryGroup U → ∃ A : H →ₗ.[ℂ] H, IsSelfAdjoint A ∧ Generates A U ∧
      ∀ B : H →ₗ.[ℂ] H, Generates B U → B = A) ∧
    ∀ A : H →ₗ.[ℂ] H, IsSelfAdjoint A → ∃ U : ℝ → H →L[ℂ] H, IsUnitaryGroup U ∧ Generates A U ∧
      ∀ V : ℝ → H →L[ℂ] H, IsUnitaryGroup V → Generates A V → V = U := by
  refine ⟨fun U hU => ?_, fun A hA => ?_⟩
  · obtain ⟨A, hA⟩ := hU.exists_generator
    refine ⟨A, hU.isSelfAdjoint hA, hA, fun B hB => LinearPMap.eq_of_eq_graph (Submodule.ext ?_)⟩
    rintro ⟨x, y⟩
    have key : ∀ C : H →ₗ.[ℂ] H, (x, y) ∈ C.graph ↔ ∃ h : x ∈ C.domain, C ⟨x, h⟩ = y := fun C => by
      rw [LinearPMap.mem_graph_iff]
      constructor
      · rintro ⟨⟨z, hz⟩, rfl, h⟩; exact ⟨hz, h⟩
      · rintro ⟨h, h'⟩; exact ⟨⟨x, h⟩, rfl, h'⟩
    rw [key, key, hA x y, hB x y]
  · obtain ⟨U, hU, hAU⟩ := exists_group hA
    exact ⟨U, hU, hAU, fun V hV hAV => hV.eq_of_generates hU hAV hAU⟩

end Complete

end Thousand.Stone
