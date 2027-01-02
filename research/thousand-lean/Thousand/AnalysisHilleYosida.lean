import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Analysis.LocallyConvex.Barrelled
import Mathlib.Topology.Algebra.Module.LinearPMap
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus

/-! # The Hille–Yosida theorem

Necessity: the resolvent is the Laplace transform of the semigroup. Sufficiency: the semigroup is the
limit of the exponentials of the Yosida approximations. -/

open MeasureTheory Filter Topology Set

namespace Thousand.HilleYosida

variable {𝕜 E : Type*} [RCLike 𝕜] [NormedAddCommGroup E] [NormedSpace ℝ E] [NormedSpace 𝕜 E]
  [IsScalarTower ℝ 𝕜 E]

/-- `T` (only its values for `t ≥ 0` matter) is a strongly continuous one-parameter semigroup of bounded
operators: `T 0 = 1`, `T (s + t) = T s ∘ T t` for `s, t ≥ 0`, and `T t x → x` as `t → 0+`. -/
structure IsC0Semigroup (T : ℝ → E →L[𝕜] E) : Prop where
  zero : T 0 = 1
  add : ∀ s t : ℝ, 0 ≤ s → 0 ≤ t → T (s + t) = T s * T t
  tendsto : ∀ x, Tendsto (fun t => T t x) (𝓝[>] 0) (𝓝 x)

/-- The pair `(x, y)` belongs to the graph of the generator of `T`: `(T t x - x) / t → y` as `t → 0+`. -/
def Gen (T : ℝ → E →L[𝕜] E) (x y : E) : Prop :=
  Tendsto (fun t : ℝ => t⁻¹ • (T t x - x)) (𝓝[>] 0) (𝓝 y)

/-- The (unbounded) operator `A` is the generator of `T`: `x` is in the domain of `A` and `A x = y` if and
only if `(T t x - x) / t → y` as `t → 0+`. -/
def IsGenerator (A : E →ₗ.[𝕜] E) (T : ℝ → E →L[𝕜] E) : Prop :=
  ∀ x y, (∃ h : x ∈ A.domain, A ⟨x, h⟩ = y) ↔ Gen T x y

/-- The bounded operator `R` is the resolvent `(c - A)⁻¹`, so that `c` is in the resolvent set of `A`. -/
def IsResolvent (A : E →ₗ.[𝕜] E) (c : ℝ) (R : E →L[𝕜] E) : Prop :=
  (∀ x, ∃ h : R x ∈ A.domain, c • R x - A ⟨R x, h⟩ = x) ∧ ∀ x : A.domain, R (c • (x : E) - A x) = x

/-! ## Necessity -/

section Necessity

variable {T : ℝ → E →L[𝕜] E} {M ω : ℝ}

lemma avg {u : ℝ → E} [CompleteSpace E] (hu : Continuous u) (t : ℝ) :
    Tendsto (fun h : ℝ => h⁻¹ • ∫ s in t..t + h, u s) (𝓝[>] 0) (𝓝 (u t)) := by
  have h1 := (hu.integral_hasStrictDerivAt t t).hasDerivAt
  rw [hasDerivAt_iff_tendsto_slope_zero] at h1
  refine (h1.mono_left (nhdsWithin_mono _ fun x hx => ne_of_gt hx)).congr fun h => ?_
  simp

lemma growth_mono (hM : 0 ≤ M) {s t : ℝ} (hs : 0 ≤ s) (hst : s ≤ t) :
    M * Real.exp (ω * s) ≤ M * Real.exp (|ω| * t) := by
  refine mul_le_mul_of_nonneg_left (Real.exp_le_exp.2 ?_) hM
  exact (mul_le_mul_of_nonneg_right (le_abs_self ω) hs).trans (mul_le_mul_of_nonneg_left hst (abs_nonneg _))

lemma M_nonneg (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) : 0 ≤ M := by
  simpa using (norm_nonneg _).trans (hb 0 le_rfl)

lemma continuous_orbit (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x : E) :
    Continuous fun s : ℝ => T (max s 0) x := by
  have hM := M_nonneg hb
  suffices h : ContinuousOn (fun s => T s x) (Ici 0) from
    h.comp_continuous (continuous_id.max continuous_const) fun s => mem_Ici.2 (le_max_right _ _)
  intro t₀ ht₀
  have ht₀ : 0 ≤ t₀ := ht₀
  have h0 : Tendsto (fun t => T t x) (𝓝[≥] 0) (𝓝 x) := by
    have h1 : ContinuousWithinAt (fun t => T t x) (Ioi 0) 0 := by
      have := hT.tendsto x
      simpa [ContinuousWithinAt, hT.zero] using this
    have h2 := continuousWithinAt_Ioi_iff_Ici.1 h1
    simpa [ContinuousWithinAt, hT.zero] using h2
  have habs : Tendsto (fun t => |t - t₀|) (𝓝[Ici 0] t₀) (𝓝[≥] 0) := by
    refine tendsto_nhdsWithin_iff.2 ⟨?_, Eventually.of_forall fun t => mem_Ici.2 (abs_nonneg _)⟩
    have : Continuous fun t : ℝ => |t - t₀| := by fun_prop
    simpa using (this.tendsto t₀).mono_left nhdsWithin_le_nhds
  have h2 := (((h0.comp habs).sub_const x).norm).const_mul (M * Real.exp (|ω| * (t₀ + 1)))
  rw [ContinuousWithinAt, tendsto_iff_norm_sub_tendsto_zero]
  refine squeeze_zero' (Eventually.of_forall fun t => norm_nonneg _) ?_ (by simpa using h2)
  have hlt : ∀ᶠ t in 𝓝[Ici 0] t₀, t < t₀ + 1 :=
    nhdsWithin_le_nhds (Iio_mem_nhds (by linarith))
  filter_upwards [hlt, self_mem_nhdsWithin] with t ht1 ht2
  have ht2 : 0 ≤ t := ht2
  change _ ≤ M * Real.exp (|ω| * (t₀ + 1)) * ‖T |t - t₀| x - x‖
  have hle : ∀ s z, 0 ≤ s → s ≤ t₀ + 1 → ‖T s z‖ ≤ M * Real.exp (|ω| * (t₀ + 1)) * ‖z‖ := fun s z hs hs' =>
    ((T s).le_opNorm z).trans (by gcongr; exact (hb s hs).trans (growth_mono hM hs hs'))
  rcases le_total t₀ t with h | h
  · have h3 : T t x - T t₀ x = T t₀ (T |t - t₀| x - x) := by
      rw [abs_of_nonneg (sub_nonneg.2 h), map_sub]
      congr 1
      have := hT.add t₀ (t - t₀) ht₀ (sub_nonneg.2 h)
      rw [add_sub_cancel] at this
      rw [this]; rfl
    rw [h3]; exact hle _ _ ht₀ (by linarith)
  · have h3 : T t x - T t₀ x = -T t (T |t - t₀| x - x) := by
      rw [abs_sub_comm, abs_of_nonneg (sub_nonneg.2 h), map_sub, neg_sub]
      congr 1
      have := hT.add t (t₀ - t) ht2 (sub_nonneg.2 h)
      rw [add_sub_cancel] at this
      rw [this]; rfl
    rw [h3, norm_neg]; exact hle _ _ ht2 (by linarith)

/-- The integrated semigroup. -/
noncomputable def V (T : ℝ → E →L[𝕜] E) (x : E) (t : ℝ) : E := ∫ s in (0 : ℝ)..t, T (max s 0) x

lemma diff_shift {u : ℝ → E} (hu : Continuous u) (t h : ℝ) :
    (∫ s in (0 : ℝ)..t, u (s + h)) - ∫ s in (0 : ℝ)..t, u s =
      (∫ s in t..t + h, u s) - ∫ s in (0 : ℝ)..0 + h, u s := by
  have hi : ∀ a b, IntervalIntegrable u volume a b := fun a b => hu.intervalIntegrable a b
  rw [intervalIntegral.integral_comp_add_right, zero_add]
  have h1 := intervalIntegral.integral_add_adjacent_intervals (hi 0 h) (hi h (t + h))
  have h2 := intervalIntegral.integral_add_adjacent_intervals (hi 0 t) (hi t (t + h))
  rw [sub_eq_sub_iff_add_eq_add, add_comm (∫ s in h..t + h, u s), h1, add_comm (∫ s in t..t + h, u s), h2]

lemma orbit_shift (hT : IsC0Semigroup T) (x : E) {h : ℝ} (hh : 0 ≤ h) {s : ℝ} (hs : 0 ≤ s) :
    T (max s 0) (T h x) = T (max (s + h) 0) x ∧ T h (T (max s 0) x) = T (max (s + h) 0) x := by
  rw [max_eq_left hs, max_eq_left (add_nonneg hs hh)]
  constructor
  · rw [hT.add s h hs hh]; rfl
  · rw [add_comm, hT.add h s hh hs]; rfl

lemma V_sub (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x y : E) (t : ℝ) :
    V T (x - y) t = V T x t - V T y t := by
  simp only [V, map_sub]
  exact intervalIntegral.integral_sub ((continuous_orbit hT hb x).intervalIntegrable _ _)
    ((continuous_orbit hT hb y).intervalIntegrable _ _)

lemma norm_V_le (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x : E) {t : ℝ} (ht : 0 ≤ t) :
    ‖V T x t‖ ≤ M * Real.exp (|ω| * t) * ‖x‖ * t := by
  have := intervalIntegral.norm_integral_le_of_norm_le_const (a := 0) (b := t)
    (f := fun s => T (max s 0) x) (C := M * Real.exp (|ω| * t) * ‖x‖) fun s hs => by
      rw [uIoc_of_le ht] at hs
      rw [max_eq_left hs.1.le]
      exact ((T s).le_opNorm x).trans (by
        gcongr; exact (hb s hs.1.le).trans (growth_mono (M_nonneg hb) hs.1.le hs.2))
  rwa [sub_zero, abs_of_nonneg ht] at this

lemma tendsto_V (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) {α : Type*}
    {l : Filter α} {z : α → E} {y : E} (hz : Tendsto z l (𝓝 y)) {t : ℝ} (ht : 0 ≤ t) :
    Tendsto (fun a => V T (z a) t) l (𝓝 (V T y t)) := by
  rw [tendsto_iff_norm_sub_tendsto_zero] at hz ⊢
  refine squeeze_zero (fun a => norm_nonneg _) (fun a => ?_)
    (by simpa using (hz.const_mul (M * Real.exp (|ω| * t))).mul_const t)
  rw [← V_sub hT hb]; exact norm_V_le hb _ ht

variable [CompleteSpace E]

/-- The generator is described by the integrated equation `T t x - x = ∫₀ᵗ T s y ds`. -/
lemma gen_iff (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x y : E) :
    Gen T x y ↔ ∀ t : ℝ, 0 ≤ t → T t x - x = V T y t := by
  constructor
  · intro h t ht
    have hu := continuous_orbit hT hb x
    have h1 := (avg hu t).sub (avg hu 0)
    have h2 := tendsto_V hT hb h ht
    simp only [max_eq_left ht, max_self, hT.zero] at h1
    refine tendsto_nhds_unique (h1.congr' ?_) h2
    filter_upwards [self_mem_nhdsWithin] with k hk
    have hk : 0 < k := hk
    rw [← smul_sub, ← diff_shift hu t k,
      ← intervalIntegral.integral_sub
        ((show Continuous fun s => T (max (s + k) 0) x from hu.comp (continuous_add_const k)).intervalIntegrable _ _)
        (hu.intervalIntegrable _ _), ← intervalIntegral.integral_smul, V]
    refine intervalIntegral.integral_congr fun s hs => ?_
    rw [uIcc_of_le ht] at hs
    have hsm : ∀ (c : ℝ) z, T (max s 0) (c • z) = c • T (max s 0) z := fun c z =>
      ((T (max s 0)).restrictScalars ℝ).map_smul c z
    rw [hsm, map_sub, (orbit_shift hT x hk.le hs.1).1]
  · intro h
    have h1 := avg (continuous_orbit hT hb y) 0
    simp only [max_self, hT.zero, zero_add] at h1
    refine Tendsto.congr' ?_ h1
    filter_upwards [self_mem_nhdsWithin] with k hk
    rw [h k (le_of_lt hk)]; rfl

lemma gen_V (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x : E) {t : ℝ}
    (ht : 0 ≤ t) : Gen T (V T x t) (T t x - x) := by
  have hu := continuous_orbit hT hb x
  have h1 := (avg hu t).sub (avg hu 0)
  simp only [max_eq_left ht, max_self, hT.zero] at h1
  refine h1.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with k hk
  have hk : 0 < k := hk
  have h3 : T k (V T x t) = ∫ s in (0 : ℝ)..t, T k (T (max s 0) x) :=
    (((T k).restrictScalars ℝ).intervalIntegral_comp_comm (hu.intervalIntegrable 0 t)).symm
  rw [← smul_sub, ← diff_shift hu t k, h3, V]
  congr 2
  refine intervalIntegral.integral_congr fun s hs => ?_
  rw [uIcc_of_le ht] at hs
  exact (orbit_shift hT x hk.le hs.1).2.symm

/-! ### The Laplace transform -/

lemma laplace_bound (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) {x : E} {C c : ℝ}
    (hC : ∀ t : ℝ, 0 ≤ t → ‖T t x‖ ≤ C * Real.exp (ω * t)) {t : ℝ} (ht : 0 ≤ t) {s : ℝ} (hs : 0 < s) :
    ‖Real.exp (-c * s) • T (max (s + t) 0) x‖ ≤ C * Real.exp (ω * t) * Real.exp (-(c - ω) * s) := by
  rw [norm_smul, Real.norm_eq_abs, Real.abs_exp, max_eq_left (by positivity)]
  calc Real.exp (-c * s) * ‖T (s + t) x‖ ≤ Real.exp (-c * s) * (C * Real.exp (ω * (s + t))) := by
        gcongr; exact hC _ (by positivity)
    _ = C * (Real.exp (-c * s) * Real.exp (ω * (s + t))) := by ring
    _ = C * (Real.exp (ω * t) * Real.exp (-(c - ω) * s)) := by rw [← Real.exp_add, ← Real.exp_add]; ring_nf
    _ = _ := by ring

lemma orbit_bound (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x : E) :
    ∀ t : ℝ, 0 ≤ t → ‖T t x‖ ≤ M * ‖x‖ * Real.exp (ω * t) := fun t ht =>
  ((T t).le_opNorm x).trans (by
    calc ‖T t‖ * ‖x‖ ≤ M * Real.exp (ω * t) * ‖x‖ := by gcongr; exact hb t ht
      _ = _ := by ring)

lemma exp_integrable {c : ℝ} (hc : ω < c) (C : ℝ) :
    IntegrableOn (fun s : ℝ => C * Real.exp (-(c - ω) * s)) (Ioi 0) :=
  (integrableOn_exp_mul_Ioi (by linarith) 0).const_mul C

lemma laplace_integrable (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x : E)
    {c : ℝ} (hc : ω < c) {t : ℝ} (ht : 0 ≤ t) :
    IntegrableOn (fun s : ℝ => Real.exp (-c * s) • T (max (s + t) 0) x) (Ioi 0) := by
  refine Integrable.mono' (exp_integrable hc (M * ‖x‖ * Real.exp (ω * t))) ?_ ?_
  · exact (Continuous.smul (by fun_prop)
      ((continuous_orbit hT hb x).comp (continuous_add_const t))).aestronglyMeasurable
  · exact (ae_restrict_iff' measurableSet_Ioi).2 (Eventually.of_forall fun s hs =>
      laplace_bound hb (orbit_bound hb x) ht hs)

/-- The Laplace transform of the semigroup. -/
noncomputable def laplace (T : ℝ → E →L[𝕜] E) (c : ℝ) (x : E) : E :=
  ∫ s in Ioi (0 : ℝ), Real.exp (-c * s) • T (max (s + 0) 0) x

lemma apply_laplace (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x : E)
    {c : ℝ} (hc : ω < c) {t : ℝ} (ht : 0 ≤ t) :
    T t (laplace T c x) = ∫ s in Ioi (0 : ℝ), Real.exp (-c * s) • T (max (s + t) 0) x := by
  have := ((T t).restrictScalars ℝ).integral_comp_comm (laplace_integrable hT hb x hc le_rfl)
  refine (this.symm).trans (setIntegral_congr_fun measurableSet_Ioi fun s hs => ?_)
  simp only [map_smul]
  congr 1
  simpa using (orbit_shift hT x ht (le_of_lt hs)).2

lemma norm_apply_laplace (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) {x : E}
    {c : ℝ} (hc : ω < c) {C : ℝ} (hC : ∀ t : ℝ, 0 ≤ t → ‖T t x‖ ≤ C * Real.exp (ω * t)) {t : ℝ} (ht : 0 ≤ t) :
    ‖T t (laplace T c x)‖ ≤ C / (c - ω) * Real.exp (ω * t) := by
  rw [apply_laplace hT hb x hc ht]
  refine (norm_integral_le_of_norm_le (exp_integrable hc (C * Real.exp (ω * t)))
    ((ae_restrict_iff' measurableSet_Ioi).2 (Eventually.of_forall fun s hs =>
      laplace_bound hb hC ht hs))).trans_eq ?_
  rw [integral_const_mul, integral_exp_mul_Ioi (by linarith)]
  have h1 : c - ω ≠ 0 := by linarith
  rw [mul_zero, Real.exp_zero, neg_div_neg_eq]
  ring

/-- The Laplace transform as a bounded operator. -/
lemma exists_laplace (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) {c : ℝ}
    (hc : ω < c) : ∃ R : E →L[𝕜] E, ∀ x, R x = laplace T c x := by
  refine ⟨LinearMap.mkContinuous
    { toFun := laplace T c
      map_add' := fun x y => ?_
      map_smul' := fun a x => ?_ } (M / (c - ω)) fun x => ?_, fun x => rfl⟩
  · simp only [laplace, map_add, smul_add]
    exact integral_add (laplace_integrable hT hb x hc le_rfl) (laplace_integrable hT hb y hc le_rfl)
  · simp only [laplace, map_smul, RingHom.id_apply]
    rw [← integral_smul]
    refine integral_congr_ae (Eventually.of_forall fun s => ?_)
    exact smul_comm _ _ _
  · have := norm_apply_laplace hT hb hc (orbit_bound hb x) le_rfl
    rw [hT.zero, mul_zero, Real.exp_zero, mul_one] at this
    exact this.trans_eq (by ring)

lemma gen_laplace (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) (x : E) {c : ℝ}
    (hc : ω < c) : Gen T (laplace T c x) (c • laplace T c x - x) := by
  set g : ℝ → E := fun s => Real.exp (-c * s) • T (max s 0) x with hg
  have hgc : Continuous g := Continuous.smul (by fun_prop) (continuous_orbit hT hb x)
  have hgi : IntegrableOn g (Ioi 0) := by
    have := laplace_integrable hT hb x hc le_rfl
    simpa only [add_zero] using this
  have hL : laplace T c x = ∫ s in Ioi (0 : ℝ), g s := by simp [laplace, hg]
  have key : ∀ h, 0 ≤ h → T h (laplace T c x) =
      Real.exp (c * h) • (laplace T c x - ∫ s in (0 : ℝ)..0 + h, g s) := by
    intro h hh
    have h1 : ∫ s in Ioi (0 : ℝ), g (s + h) = ∫ s in Ioi h, g s := by
      have := (measurePreserving_add_right volume h).setIntegral_preimage_emb
        (measurableEmbedding_addRight h) g (Ioi h)
      rw [← this]; congr 2; ext s; simp
    have h2 : (∫ s in Ioi (0 : ℝ), g s) - ∫ s in Ioi h, g s = ∫ s in (0 : ℝ)..h, g s :=
      intervalIntegral.integral_Ioi_sub_Ioi hgi hh
    rw [zero_add, ← h2, hL, sub_sub_cancel, ← h1, ← integral_smul, ← hL, apply_laplace hT hb x hc hh]
    refine integral_congr_ae (Eventually.of_forall fun s => ?_)
    simp only [hg, smul_smul, ← Real.exp_add]
    ring_nf
  have hexp : Tendsto (fun h : ℝ => h⁻¹ • (Real.exp (c * h) - 1)) (𝓝[>] 0) (𝓝 c) := by
    have h1 : HasDerivAt (fun h : ℝ => Real.exp (c * h)) c 0 := by
      simpa using ((hasDerivAt_id (0 : ℝ)).const_mul c).exp
    rw [hasDerivAt_iff_tendsto_slope_zero] at h1
    refine (h1.mono_left (nhdsWithin_mono _ fun x hx => ne_of_gt hx)).congr fun h => ?_
    simp
  have hexp1 : Tendsto (fun h : ℝ => Real.exp (c * h)) (𝓝[>] 0) (𝓝 1) := by
    have : Continuous fun h : ℝ => Real.exp (c * h) := by fun_prop
    simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
  have hlim := (hexp.smul_const (laplace T c x)).sub (hexp1.smul (avg hgc 0))
  have hg0 : g 0 = x := by simp [hg, hT.zero]
  rw [hg0, one_smul] at hlim
  refine hlim.congr' ?_
  filter_upwards [self_mem_nhdsWithin] with h hh
  rw [key h (le_of_lt hh), smul_assoc, sub_smul, one_smul, smul_comm (Real.exp (c * h)) h⁻¹, ← smul_sub,
    smul_sub (Real.exp (c * h))]
  congr 1; abel

lemma laplace_gen (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) {c : ℝ}
    (hc : ω < c) {x y : E} (hxy : Gen T x y) : laplace T c (c • x - y) = x := by
  obtain ⟨R, hR⟩ := exists_laplace hT hb hc
  have hcomm : ∀ h, 0 ≤ h → T h (laplace T c x) = laplace T c (T h x) := fun h hh => by
    rw [apply_laplace hT hb x hc hh, laplace]
    refine setIntegral_congr_fun measurableSet_Ioi fun s hs => ?_
    simp only [add_zero, (orbit_shift hT x hh (le_of_lt hs)).1]
  have h1 := (R.continuous.tendsto y).comp hxy
  have h2 : R y = c • laplace T c x - x := by
    refine tendsto_nhds_unique h1 ((gen_laplace hT hb x hc).congr' ?_)
    filter_upwards [self_mem_nhdsWithin] with h hh
    have hsm : ∀ (c : ℝ) z, R (c • z) = c • R z := fun c z => (R.restrictScalars ℝ).map_smul c z
    simp only [Function.comp]
    rw [hsm, map_sub, hR, hR, hcomm h (le_of_lt hh)]
  have hsm : R (c • x) = c • R x := (R.restrictScalars ℝ).map_smul c x
  rw [← hR, map_sub, hsm, h2, hR, sub_sub_cancel]

lemma norm_laplace_pow (hT : IsC0Semigroup T) (hb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) {c : ℝ}
    (hc : ω < c) {R : E →L[𝕜] E} (hR : ∀ x, R x = laplace T c x) (n : ℕ) :
    ‖R ^ n‖ ≤ M / (c - ω) ^ n := by
  have hpos : 0 < c - ω := by linarith
  have key : ∀ (n : ℕ) x, ∀ t : ℝ, 0 ≤ t → ‖T t ((R ^ n) x)‖ ≤ M * ‖x‖ / (c - ω) ^ n * Real.exp (ω * t) := by
    intro n x
    induction n with
    | zero => simpa using orbit_bound hb x
    | succ n ih =>
      intro t ht
      have := norm_apply_laplace hT hb hc ih ht
      rw [pow_succ', show (R * R ^ n) x = R ((R ^ n) x) from rfl, hR, pow_succ, ← div_div]
      exact this
  refine ContinuousLinearMap.opNorm_le_bound _ (div_nonneg (M_nonneg hb) (pow_pos hpos n).le) fun x => ?_
  have := key n x 0 le_rfl
  rw [hT.zero, mul_zero, Real.exp_zero, mul_one] at this
  exact this.trans_eq (by ring)

end Necessity

/-! ## Sufficiency -/

section Algebra

open NormedSpace

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸] [CompleteSpace 𝔸]

lemma exp_add' {x y : 𝔸} (h : Commute x y) : exp (x + y) = exp x * exp y := by
  letI : NormedAlgebra ℚ 𝔸 := NormedAlgebra.restrictScalars ℚ ℝ 𝔸
  exact exp_add_of_commute h

lemma exp_smul_one (c : ℝ) : exp (c • (1 : 𝔸)) = Real.exp c • (1 : 𝔸) := by
  rw [← Algebra.algebraMap_eq_smul_one, ← algebraMap_exp_comm, ← Real.exp_eq_exp_ℝ,
    Algebra.algebraMap_eq_smul_one]

/-- The exponential of a Yosida approximation is bounded by `M e^(ωt)`. -/
lemma norm_exp_yosida {r : 𝔸} {M ω c : ℝ} (hc : 0 < c) (hr : ∀ n : ℕ, ‖r ^ n‖ ≤ M / c ^ n) {t : ℝ}
    (ht : 0 ≤ t) : ‖exp (t • (ω • (1 : 𝔸) + c • (c • r - 1)))‖ ≤ M * Real.exp (ω * t) := by
  have h1 : t • (ω • (1 : 𝔸) + c • (c • r - 1)) = (t * (ω - c)) • (1 : 𝔸) + (t * c * c) • r := by
    module
  have h2 : Commute ((t * (ω - c)) • (1 : 𝔸)) ((t * c * c) • r) :=
    ((Commute.one_left r).smul_left _).smul_right _
  have h3 : ‖exp ((t * c * c) • r)‖ ≤ M * Real.exp (t * c) := by
    have h4 : HasSum (fun n : ℕ => M * ((t * c) ^ n / n.factorial)) (M * Real.exp (t * c)) := by
      have := expSeries_div_hasSum_exp (𝔸 := ℝ) (t * c)
      rw [← Real.exp_eq_exp_ℝ] at this
      exact this.mul_left M
    refine (exp_series_hasSum_exp' (𝕂 := ℝ) ((t * c * c) • r)).norm_le_of_bounded h4 fun n => ?_
    rw [smul_pow, norm_smul, norm_smul, Real.norm_of_nonneg (by positivity),
      Real.norm_of_nonneg (by positivity)]
    calc ((n.factorial : ℝ)⁻¹) * ((t * c * c) ^ n * ‖r ^ n‖)
        ≤ ((n.factorial : ℝ)⁻¹) * ((t * c * c) ^ n * (M / c ^ n)) := by gcongr; exact hr n
      _ = M * ((t * c) ^ n / n.factorial) := by rw [mul_pow (t * c) c]; field_simp
  rw [h1, exp_add' h2, exp_smul_one, smul_mul_assoc, one_mul, norm_smul, Real.norm_eq_abs, Real.abs_exp]
  calc Real.exp (t * (ω - c)) * _ ≤ Real.exp (t * (ω - c)) * (M * Real.exp (t * c)) := by gcongr
    _ = M * (Real.exp (t * (ω - c)) * Real.exp (t * c)) := by ring
    _ = _ := by rw [← Real.exp_add]; ring_nf

end Algebra

section Sufficiency

open NormedSpace

variable [CompleteSpace E]

/-- `E →L[𝕜] E` as a real normed algebra. -/
@[reducible] noncomputable def algReal : NormedAlgebra ℝ (E →L[𝕜] E) :=
  { Algebra.ofModule (fun r x y => by ext z; rfl)
      (fun r x y => by ext z; exact (x.restrictScalars ℝ).map_smul r (y z)) with
    norm_smul_le := fun r x => norm_smul_le r x }

attribute [local instance] algReal

lemma hasDerivAt_exp_apply (G : E →L[𝕜] E) (x : E) (t : ℝ) :
    HasDerivAt (fun s : ℝ => exp (s • G) x) (exp (t • G) (G x)) t := by
  have h := hasDerivAt_exp_smul_const G t
  have := ((ContinuousLinearMap.apply 𝕜 E x).restrictScalars ℝ).hasFDerivAt.comp_hasDerivAt t h
  exact this

lemma continuous_exp_apply (G : E →L[𝕜] E) (x : E) : Continuous fun s : ℝ => exp (s • G) x :=
  continuous_iff_continuousAt.2 fun t => (hasDerivAt_exp_apply G x t).continuousAt

/-- Comparison of two commuting uniformly continuous semigroups. -/
lemma exp_compare {G G' : E →L[𝕜] E} (hGG : Commute G G') {M ω : ℝ}
    (hG : ∀ t : ℝ, 0 ≤ t → ‖exp (t • G)‖ ≤ M * Real.exp (ω * t))
    (hG' : ∀ t : ℝ, 0 ≤ t → ‖exp (t • G')‖ ≤ M * Real.exp (ω * t)) (x : E) {t : ℝ} (ht : 0 ≤ t) :
    ‖exp (t • G) x - exp (t • G') x‖ ≤ M * M * Real.exp (ω * t) * ‖G x - G' x‖ * t := by
  have hM : 0 ≤ M := by simpa using (norm_nonneg _).trans (hG 0 le_rfl)
  have hc : ∀ a b : ℝ, Commute (exp (a • G')) (exp (b • G)) := fun a b =>
    ((hGG.symm.smul_left a).smul_right b).exp
  have hcG : ∀ a : ℝ, Commute (exp (a • G')) G := fun a => (hGG.symm.smul_left a).exp_left
  let F : ℝ → (E →L[𝕜] E) := fun s => exp ((t - s) • G') * exp (s • G)
  have hF : ∀ s, HasDerivAt F (exp ((t - s) • G') * exp (s • G) * (G - G')) s := fun s => by
    have h1 : HasDerivAt (fun s : ℝ => exp ((t - s) • G')) (-(exp ((t - s) • G') * G')) s := by
      have := (hasDerivAt_exp_smul_const G' (t - s)).scomp s ((hasDerivAt_id s).const_sub t)
      rw [neg_one_smul] at this
      exact this
    have h2 := h1.mul (hasDerivAt_exp_smul_const G s)
    refine h2.congr_deriv ?_
    have h3 : G' * exp (s • G) = exp (s • G) * G' := ((hGG.smul_left s).exp_left).symm.eq
    rw [neg_mul, mul_assoc, h3]; noncomm_ring
  have hFx : ∀ s, HasDerivAt (fun s => F s x) ((exp ((t - s) • G') * exp (s • G) * (G - G')) x) s :=
    fun s => ((ContinuousLinearMap.apply 𝕜 E x).restrictScalars ℝ).hasFDerivAt.comp_hasDerivAt s (hF s)
  have h := norm_image_sub_le_of_norm_deriv_le_segment' (f := fun s => F s x) (a := 0) (b := t)
    (C := M * M * Real.exp (ω * t) * ‖G x - G' x‖) (fun s _ => (hFx s).hasDerivWithinAt) (fun s hs => by
      calc ‖(exp ((t - s) • G') * exp (s • G) * (G - G')) x‖
          = ‖exp ((t - s) • G') (exp (s • G) (G x - G' x))‖ := rfl
        _ ≤ ‖exp ((t - s) • G')‖ * (‖exp (s • G)‖ * ‖G x - G' x‖) :=
            (ContinuousLinearMap.le_opNorm _ _).trans (by gcongr; exact ContinuousLinearMap.le_opNorm _ _)
        _ ≤ (M * Real.exp (ω * (t - s))) * ((M * Real.exp (ω * s)) * ‖G x - G' x‖) := by
            gcongr
            · exact hG' _ (by linarith [hs.2])
            · exact hG _ hs.1
        _ = M * M * (Real.exp (ω * (t - s)) * Real.exp (ω * s)) * ‖G x - G' x‖ := by ring
        _ = _ := by rw [← Real.exp_add]; ring_nf) t (right_mem_Icc.2 ht)
  simpa [F] using h

/-- Resolvents of the same operator commute. -/
lemma resolvent_commute {A : E →ₗ.[𝕜] E} {a b : ℝ} {R S : E →L[𝕜] E} (hR : IsResolvent A a R)
    (hS : IsResolvent A b S) : Commute R S := by
  have key : ∀ {a b : ℝ} {R S : E →L[𝕜] E}, IsResolvent A a R → IsResolvent A b S → ∀ x,
      S x = R x + (a - b) • R (S x) := by
    intro a b R S hR hS x
    obtain ⟨h, hx⟩ := hS.1 x
    have h1 := hR.2 ⟨S x, h⟩
    have h2 : a • S x - A ⟨S x, h⟩ = (a - b) • S x + x := by
      have : A ⟨S x, h⟩ = b • S x - x := by rw [eq_sub_iff_add_eq, ← eq_sub_iff_add_eq']; exact hx.symm
      rw [this]; module
    have hsm : R ((a - b) • S x) = (a - b) • R (S x) := (R.restrictScalars ℝ).map_smul _ _
    simp only at h1
    rw [h2, map_add, hsm] at h1
    rw [add_comm]; exact h1.symm
  by_cases hab : a = b
  · have : R = S := by
      ext x
      have := key hR hS x
      rw [hab, sub_self, zero_smul, add_zero] at this
      exact this.symm
    rw [this]
  · ext x
    change R (S x) = S (R x)
    have h1 := key hR hS x
    have h2 := key hS hR x
    have h3 : (a - b) • (R (S x) - S (R x)) = 0 := by
      have h4 : (a - b) • R (S x) = S x - R x := by rw [eq_sub_iff_add_eq']; exact h1.symm
      have h5 : (b - a) • S (R x) = R x - S x := by rw [eq_sub_iff_add_eq']; exact h2.symm
      have h6 : (a - b) • (R (S x) - S (R x)) = (a - b) • R (S x) + (b - a) • S (R x) := by module
      rw [h6, h4, h5]; abel
    exact sub_eq_zero.1 ((smul_eq_zero.1 h3).resolve_left (sub_ne_zero.2 hab))

theorem exists_semigroup {A : E →ₗ.[𝕜] E} {M ω : ℝ} (hd : Dense (A.domain : Set E))
    (hres : ∀ c : ℝ, ω < c → ∃ R : E →L[𝕜] E, IsResolvent A c R ∧
      ∀ n : ℕ, 1 ≤ n → ‖R ^ n‖ ≤ M / (c - ω) ^ n) :
    ∃ T : ℝ → E →L[𝕜] E, IsC0Semigroup T ∧ (∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) ∧
      IsGenerator A T := by
  let c : ℕ → ℝ := fun n => n + 1
  have hc : ∀ n, 0 < c n := fun n => by positivity
  have hctop : Tendsto c atTop atTop := tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop
  choose r hr hrn using fun n => hres (ω + c n) (by linarith [hc n])
  simp only [add_sub_cancel_left] at hrn
  have hrsm : ∀ n (a : ℝ) z, r n (a • z) = a • r n z := fun n a z =>
    ((r n).restrictScalars ℝ).map_smul a z
  have hM : 0 ≤ M := by
    have := (norm_nonneg _).trans (hrn 0 1 le_rfl)
    simpa [c] using this
  have hbd : ∀ n z, ‖c n • r n z‖ ≤ M * ‖z‖ := fun n z => by
    rw [norm_smul, Real.norm_of_nonneg (hc n).le]
    have h1 := hrn n 1 le_rfl
    rw [pow_one, pow_one] at h1
    calc c n * ‖r n z‖ ≤ c n * (M / c n * ‖z‖) := by
          have := hc n
          gcongr; exact ((r n).le_opNorm z).trans (by gcongr)
      _ = M * ‖z‖ := by have := (hc n).ne'; field_simp
  -- on the domain
  have hdom : ∀ x (h : x ∈ A.domain) n, c n • r n x - x = r n (A ⟨x, h⟩ - ω • x) := fun x h n => by
    have h1 := (hr n).2 ⟨x, h⟩
    simp only at h1
    have h2 : (ω + c n) • x - A ⟨x, h⟩ = c n • x - (A ⟨x, h⟩ - ω • x) := by module
    rw [h2, map_sub, hrsm] at h1
    rw [sub_eq_iff_eq_add, add_comm, ← sub_eq_iff_eq_add]; exact h1
  have happrox : ∀ z, Tendsto (fun n => c n • r n z) atTop (𝓝 z) := by
    intro z
    rw [Metric.tendsto_atTop]
    intro ε hε
    obtain ⟨x, hx, hxz⟩ := Metric.mem_closure_iff.1 (hd z) (ε / (2 * (M + 1))) (by positivity)
    have hx : x ∈ A.domain := hx
    have h1 : Tendsto (fun n => M * ‖A ⟨x, hx⟩ - ω • x‖ / c n) atTop (𝓝 0) := hctop.const_div_atTop _
    obtain ⟨N, hN⟩ := eventually_atTop.1 (h1.eventually (Iio_mem_nhds (half_pos hε)))
    refine ⟨N, fun n hn => ?_⟩
    have h2 : ‖c n • r n x - x‖ ≤ M * ‖A ⟨x, hx⟩ - ω • x‖ / c n := by
      rw [hdom x hx n, le_div_iff₀ (hc n)]
      have := hbd n (A ⟨x, hx⟩ - ω • x)
      rwa [norm_smul, Real.norm_of_nonneg (hc n).le, mul_comm] at this
    have h3 : c n • r n z - z = c n • r n (z - x) + (c n • r n x - x) - (z - x) := by
      rw [map_sub, smul_sub]; abel
    rw [dist_eq_norm] at hxz ⊢
    rw [lt_div_iff₀ (by positivity)] at hxz
    have hNn : M * ‖A ⟨x, hx⟩ - ω • x‖ / c n < ε / 2 := hN n hn
    calc ‖c n • r n z - z‖ ≤ M * ‖z - x‖ + M * ‖A ⟨x, hx⟩ - ω • x‖ / c n + ‖z - x‖ := by
          rw [h3]
          exact (norm_sub_le _ _).trans (add_le_add_left ((norm_add_le _ _).trans
            (add_le_add (hbd n _) h2)) _)
      _ < ε := by nlinarith
  have hone : ∀ z : E, ‖z‖ ≤ M * ‖z‖ := fun z =>
    le_of_tendsto (happrox z).norm (Eventually.of_forall fun n => hbd n z)
  have hpow : ∀ n k : ℕ, ‖r n ^ k‖ ≤ M / c n ^ k := fun n k => by
    rcases Nat.eq_zero_or_pos k with rfl | hk
    · rw [pow_zero, pow_zero, div_one]
      exact ContinuousLinearMap.opNorm_le_bound _ hM fun z => hone z
    · exact hrn n k hk
  -- the Yosida approximations
  let G : ℕ → (E →L[𝕜] E) := fun n => ω • 1 + c n • (c n • r n - 1)
  have hGb : ∀ n (t : ℝ), 0 ≤ t → ‖exp (t • G n)‖ ≤ M * Real.exp (ω * t) := fun n t ht =>
    norm_exp_yosida (hc n) (hpow n) ht
  have hGc : ∀ m n, Commute (G m) (G n) := fun m n => by
    have h1 : Commute (r m) (r n) := resolvent_commute (hr m) (hr n)
    have h2 : ∀ (a : E →L[𝕜] E) (t : ℝ), Commute a (t • 1) := fun a t => (Commute.one_right a).smul_right t
    have h3 : ∀ (a : E →L[𝕜] E) (t : ℝ), Commute (t • 1) a := fun a t => (h2 a t).symm
    have h4 : Commute (c m • r m - 1) (c n • r n - 1) :=
      (((h1.smul_left _).smul_right _).sub_right (Commute.one_right _)).sub_left (Commute.one_left _)
    exact ((h3 _ _).add_right (h3 _ _)).add_left ((h2 _ _).add_right ((h4.smul_left _).smul_right _))
  have hGlim : ∀ x (h : x ∈ A.domain), Tendsto (fun n => G n x) atTop (𝓝 (A ⟨x, h⟩)) := fun x h => by
    have h1 := (happrox (A ⟨x, h⟩ - ω • x)).const_add (ω • x)
    rw [add_sub_cancel] at h1
    refine h1.congr fun n => ?_
    change _ = ω • x + c n • (c n • r n x - x)
    rw [hdom x h n]
  -- convergence of the exponentials
  have hconv : ∀ t : ℝ, 0 ≤ t → ∀ x, ∃ y, Tendsto (fun n => exp (t • G n) x) atTop (𝓝 y) := by
    intro t ht x
    refine cauchySeq_tendsto_of_complete ?_
    rw [Metric.cauchySeq_iff']
    intro ε hε
    set C := M * Real.exp (ω * t) with hC
    have hC0 : 0 ≤ C := by positivity
    obtain ⟨z, hz, hxz⟩ := Metric.mem_closure_iff.1 (hd x) (ε / (4 * (C + 1))) (by positivity)
    have hz : z ∈ A.domain := hz
    have h1 := (hGlim z hz).cauchySeq
    rw [Metric.cauchySeq_iff'] at h1
    obtain ⟨N, hN⟩ := h1 (ε / (2 * (M * C * t + 1))) (by positivity)
    refine ⟨N, fun n hn => ?_⟩
    have h2 := exp_compare (hGc n N) (hGb n) (hGb N) z ht
    have h3 := hN n hn
    rw [dist_eq_norm] at h3 hxz ⊢
    rw [lt_div_iff₀ (by positivity)] at h3 hxz
    have h4 : exp (t • G n) x - exp (t • G N) x = exp (t • G n) (x - z) - exp (t • G N) (x - z) +
        (exp (t • G n) z - exp (t • G N) z) := by rw [map_sub, map_sub]; abel
    have h5 : ∀ n, ‖exp (t • G n) (x - z)‖ ≤ C * ‖x - z‖ := fun n =>
      (ContinuousLinearMap.le_opNorm _ _).trans (by gcongr; exact hGb n t ht)
    have h6 : ‖exp (t • G n) z - exp (t • G N) z‖ ≤ M * C * t * ‖G n z - G N z‖ :=
      h2.trans_eq (by rw [hC]; ring)
    calc _ ≤ C * ‖x - z‖ + C * ‖x - z‖ + M * C * t * ‖G n z - G N z‖ := by
          rw [h4]
          exact (norm_add_le _ _).trans (add_le_add ((norm_sub_le _ _).trans (add_le_add (h5 n) (h5 N))) h6)
      _ < ε := by nlinarith [norm_nonneg (x - z), norm_nonneg (G n z - G N z)]
  have hT' : ∀ t : ℝ, ∃ S : E →L[𝕜] E, 0 ≤ t → ∀ x, Tendsto (fun n => exp (t • G n) x) atTop (𝓝 (S x)) := by
    intro t
    by_cases ht : 0 ≤ t
    · choose f hf using hconv t ht
      exact ⟨continuousLinearMapOfTendsto (fun n => exp (t • G n)) (tendsto_pi_nhds.2 hf), fun _ => hf⟩
    · exact ⟨0, fun h => absurd h ht⟩
  choose T hT using hT'
  have hTb : ∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t) := fun t ht =>
    ContinuousLinearMap.opNorm_le_bound _ (by positivity) fun x =>
      le_of_tendsto (hT t ht x).norm (Eventually.of_forall fun n =>
        (ContinuousLinearMap.le_opNorm _ _).trans (by gcongr; exact hGb n t ht))
  have hT0 : T 0 = 1 := by
    ext x
    refine tendsto_nhds_unique (hT 0 le_rfl x) (tendsto_const_nhds.congr fun n => ?_)
    rw [zero_smul, NormedSpace.exp_zero]
  have hTadd : ∀ s t : ℝ, 0 ≤ s → 0 ≤ t → T (s + t) = T s * T t := by
    intro s t hs ht
    ext x
    refine tendsto_nhds_unique (hT (s + t) (add_nonneg hs ht) x) ?_
    have h1 : Tendsto (fun n => exp (s • G n) (exp (t • G n) x - T t x)) atTop (𝓝 0) := by
      have h2 := (tendsto_iff_norm_sub_tendsto_zero.1 (hT t ht x)).const_mul (M * Real.exp (ω * s))
      rw [mul_zero] at h2
      exact squeeze_zero_norm (fun n => (ContinuousLinearMap.le_opNorm _ _).trans
        (by gcongr; exact hGb n s hs)) h2
    have h3 := h1.add (hT s hs (T t x))
    rw [zero_add] at h3
    refine h3.congr fun n => ?_
    rw [map_sub, sub_add_cancel, add_smul, exp_add' (((Commute.refl (G n)).smul_left s).smul_right t)]
    rfl
  -- the integrated equation on the domain
  have hint : ∀ x (h : x ∈ A.domain) (t : ℝ), 0 ≤ t → T t x - x = ∫ s in (0 : ℝ)..t, T (max s 0) (A ⟨x, h⟩) := by
    intro x hx t ht
    have h1 : ∀ n, exp (t • G n) x - x = ∫ s in (0 : ℝ)..t, exp (s • G n) (G n x) := fun n => by
      have := intervalIntegral.integral_eq_sub_of_hasDerivAt
        (fun s _ => hasDerivAt_exp_apply (G n) x s)
        ((continuous_exp_apply (G n) (G n x)).intervalIntegrable 0 t)
      rw [this, zero_smul, NormedSpace.exp_zero]; rfl
    refine tendsto_nhds_unique ((hT t ht x).sub_const x) ?_
    simp_rw [h1]
    obtain ⟨B, hB⟩ := (hGlim x hx).norm.bddAbove_range
    have hB : ∀ n, ‖G n x‖ ≤ B := fun n => hB ⟨n, rfl⟩
    have hbound : ∀ n (s : ℝ), 0 ≤ s → s ≤ t → ∀ z, ‖exp (s • G n) z‖ ≤ M * Real.exp (|ω| * t) * ‖z‖ :=
      fun n s hs hst z => (ContinuousLinearMap.le_opNorm _ _).trans
        (by gcongr; exact (hGb n s hs).trans (growth_mono hM hs hst))
    refine intervalIntegral.tendsto_integral_filter_of_dominated_convergence
      (fun _ => M * Real.exp (|ω| * t) * B) (Eventually.of_forall fun n =>
        (continuous_exp_apply (G n) (G n x)).aestronglyMeasurable)
      (Eventually.of_forall fun n => Eventually.of_forall fun s hs => ?_)
      intervalIntegrable_const (Eventually.of_forall fun s hs => ?_)
    · rw [uIoc_of_le ht] at hs
      exact (hbound n s hs.1.le hs.2 _).trans (by gcongr; exact hB n)
    · rw [uIoc_of_le ht] at hs
      rw [max_eq_left hs.1.le]
      have h2 : Tendsto (fun n => exp (s • G n) (G n x - A ⟨x, hx⟩)) atTop (𝓝 0) := by
        have h3 := (tendsto_iff_norm_sub_tendsto_zero.1 (hGlim x hx)).const_mul (M * Real.exp (|ω| * t))
        rw [mul_zero] at h3
        exact squeeze_zero_norm (fun n => hbound n s hs.1.le hs.2 _) h3
      have h4 := h2.add (hT s hs.1.le (A ⟨x, hx⟩))
      rw [zero_add] at h4
      exact h4.congr fun n => by rw [map_sub, sub_add_cancel]
  have hsemi : IsC0Semigroup T := by
    refine ⟨hT0, hTadd, fun x => ?_⟩
    rw [Metric.tendsto_nhds]
    intro ε hε
    set C := M * Real.exp (|ω| * 1) with hC
    have hC0 : 0 ≤ C := by positivity
    obtain ⟨z, hz, hxz⟩ := Metric.mem_closure_iff.1 (hd x) (ε / (2 * (C + 1))) (by positivity)
    have hz : z ∈ A.domain := hz
    have h1 : Tendsto (fun t : ℝ => C * ‖A ⟨z, hz⟩‖ * t) (𝓝[>] 0) (𝓝 0) := by
      have : Continuous fun t : ℝ => C * ‖A ⟨z, hz⟩‖ * t := by fun_prop
      simpa using (this.tendsto 0).mono_left nhdsWithin_le_nhds
    filter_upwards [h1.eventually (Iio_mem_nhds (half_pos hε)), self_mem_nhdsWithin,
      nhdsWithin_le_nhds (Iio_mem_nhds (zero_lt_one' ℝ))] with t ht1 ht0 ht2
    have ht0 : 0 < t := ht0
    have ht2 : t < 1 := ht2
    have ht1 : C * ‖A ⟨z, hz⟩‖ * t < ε / 2 := ht1
    have hb : ∀ s : ℝ, 0 ≤ s → s ≤ 1 → ∀ w, ‖T s w‖ ≤ C * ‖w‖ := fun s hs hs1 w =>
      (ContinuousLinearMap.le_opNorm _ _).trans
        (by gcongr; exact (hTb s hs).trans (growth_mono hM hs hs1))
    have h3 : ‖T t z - z‖ ≤ C * ‖A ⟨z, hz⟩‖ * t := by
      rw [hint z hz t ht0.le]
      have := intervalIntegral.norm_integral_le_of_norm_le_const (a := 0) (b := t)
        (f := fun s => T (max s 0) (A ⟨z, hz⟩)) (C := C * ‖A ⟨z, hz⟩‖) fun s hs => by
          rw [uIoc_of_le ht0.le] at hs
          rw [max_eq_left hs.1.le]
          exact hb s hs.1.le (hs.2.trans ht2.le) _
      rwa [sub_zero, abs_of_nonneg ht0.le] at this
    rw [dist_eq_norm] at hxz ⊢
    rw [lt_div_iff₀ (by positivity)] at hxz
    have h4 : T t x - x = T t (x - z) + (T t z - z) - (x - z) := by rw [map_sub]; abel
    calc _ ≤ C * ‖x - z‖ + C * ‖A ⟨z, hz⟩‖ * t + ‖x - z‖ := by
          rw [h4]
          exact (norm_sub_le _ _).trans (add_le_add_left ((norm_add_le _ _).trans
            (add_le_add (hb t ht0.le ht2.le _) h3)) _)
      _ < ε := by nlinarith
  refine ⟨T, hsemi, hTb, ?_⟩
  have hAT : ∀ x (h : x ∈ A.domain), Gen T x (A ⟨x, h⟩) := fun x h =>
    (gen_iff hsemi hTb _ _).2 (hint x h)
  intro x y
  constructor
  · rintro ⟨h, rfl⟩; exact hAT x h
  · intro hxy
    obtain ⟨R, hR, -⟩ := hres (ω + 1) (by linarith)
    obtain ⟨hw, hw'⟩ := hR.1 ((ω + 1) • x - y)
    have h1 := laplace_gen hsemi hTb (show ω < ω + 1 by linarith) hxy
    have h2 := laplace_gen hsemi hTb (show ω < ω + 1 by linarith) (hAT _ hw)
    rw [hw', h1] at h2
    have hx : x ∈ A.domain := by rw [h2]; exact hw
    refine ⟨hx, ?_⟩
    have h3 : (⟨x, hx⟩ : A.domain) = ⟨R ((ω + 1) • x - y), hw⟩ := Subtype.ext h2
    rw [h3, ← sub_right_inj (a := (ω + 1) • R ((ω + 1) • x - y)), hw', ← h2]

end Sufficiency

/-- Q974405, **Hille–Yosida theorem** (general form, due to Feller, Miyadera and Phillips): let `A` be a
linear operator defined on a subspace of a real or complex Banach space, and let `ω`, `M` be real numbers.
Then `A` is the generator of a strongly continuous semigroup `T` with `‖T t‖ ≤ M e^(ωt)` for all `t ≥ 0` if
and only if `A` is closed, its domain is dense, and every real `c > ω` is in the resolvent set of `A` with
`‖(c - A)⁻ⁿ‖ ≤ M / (c - ω)ⁿ` for all `n ≥ 1`. -/
theorem hille_yosida [CompleteSpace E] (A : E →ₗ.[𝕜] E) (M ω : ℝ) :
    (∃ T : ℝ → E →L[𝕜] E, IsC0Semigroup T ∧ (∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ M * Real.exp (ω * t)) ∧
      IsGenerator A T) ↔
    A.IsClosed ∧ Dense (A.domain : Set E) ∧ ∀ c : ℝ, ω < c → ∃ R : E →L[𝕜] E, IsResolvent A c R ∧
      ∀ n : ℕ, 1 ≤ n → ‖R ^ n‖ ≤ M / (c - ω) ^ n := by
  refine ⟨?_, fun ⟨_, hd, hres⟩ => exists_semigroup hd hres⟩
  rintro ⟨T, hT, hb, hA⟩
  refine ⟨?_, fun x => ?_, fun c hc => ?_⟩
  · have hgraph : (A.graph : Set (E × E)) =
        ⋂ t : Ici (0 : ℝ), {p | T t p.1 - p.1 = V T p.2 t} := by
      ext ⟨x, y⟩
      rw [SetLike.mem_coe, LinearPMap.mem_graph_iff, mem_iInter]
      have h1 := (hA x y).trans (gen_iff hT hb x y)
      constructor
      · rintro ⟨z, rfl, rfl⟩ t
        exact (gen_iff hT hb _ _).1 ((hA _ _).1 ⟨z.2, rfl⟩) t t.2
      · intro h
        obtain ⟨hx, hy⟩ := h1.2 fun t ht => h ⟨t, ht⟩
        exact ⟨⟨x, hx⟩, rfl, hy⟩
    rw [LinearPMap.IsClosed, hgraph]
    refine isClosed_iInter fun t => isClosed_eq (by fun_prop) ?_
    exact continuous_iff_continuousAt.2 fun p => tendsto_V hT hb (continuous_snd.tendsto p) t.2
  · have h1 := avg (continuous_orbit hT hb x) 0
    simp only [max_self, hT.zero, zero_add] at h1
    refine mem_closure_of_tendsto h1 ?_
    filter_upwards [self_mem_nhdsWithin] with t ht
    obtain ⟨h2, -⟩ := (hA _ _).2 (gen_V hT hb x (le_of_lt ht))
    have h3 := A.domain.smul_mem ((t⁻¹ : ℝ) : 𝕜) h2
    have h4 : ((t⁻¹ : ℝ) : 𝕜) • V T x t = t⁻¹ • V T x t := by
      rw [← algebraMap_smul 𝕜 t⁻¹ (V T x t)]
    rw [h4] at h3; exact h3
  · obtain ⟨R, hR⟩ := exists_laplace hT hb hc
    refine ⟨R, ⟨fun x => ?_, fun x => ?_⟩, fun n _ => norm_laplace_pow hT hb hc hR n⟩
    · obtain ⟨h, h'⟩ := (hA _ _).2 (gen_laplace hT hb x hc)
      rw [← hR] at h
      refine ⟨h, ?_⟩
      have h2 : (⟨R x, h⟩ : A.domain) = ⟨laplace T c x, by rwa [← hR]⟩ := Subtype.ext (hR x)
      rw [h2, h', hR, sub_sub_cancel]
    · rw [hR]; exact laplace_gen hT hb hc ((hA _ _).1 ⟨x.2, rfl⟩)

/-- The Hille–Yosida theorem for contraction semigroups: `A` generates a strongly continuous semigroup of
contractions if and only if it is closed, densely defined, and every `c > 0` is in the resolvent set with
`‖(c - A)⁻¹‖ ≤ 1 / c`. -/
theorem hille_yosida_contraction [CompleteSpace E] (A : E →ₗ.[𝕜] E) :
    (∃ T : ℝ → E →L[𝕜] E, IsC0Semigroup T ∧ (∀ t : ℝ, 0 ≤ t → ‖T t‖ ≤ 1) ∧ IsGenerator A T) ↔
    A.IsClosed ∧ Dense (A.domain : Set E) ∧ ∀ c : ℝ, 0 < c → ∃ R : E →L[𝕜] E, IsResolvent A c R ∧
      ‖R‖ ≤ 1 / c := by
  have h := hille_yosida A 1 0
  simp only [zero_mul, Real.exp_zero, mul_one, sub_zero] at h
  rw [h]
  refine and_congr_right fun _ => and_congr_right fun _ => forall₂_congr fun c hc =>
    exists_congr fun R => and_congr_right fun _ => ⟨fun h => by simpa using h 1 le_rfl, fun h n hn => ?_⟩
  rw [← one_div_pow]
  exact (norm_pow_le' R hn).trans (by gcongr)

end Thousand.HilleYosida
