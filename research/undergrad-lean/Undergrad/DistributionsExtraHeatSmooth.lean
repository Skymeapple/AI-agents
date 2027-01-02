import Mathlib
import Undergrad.DistributionsHeatUnique

/-!
# Joint smoothness of the heat solution

Entry 132 of the undergraduate list: for `f` continuous and bounded, the solution
`u(x, t) = ∫ G_t(x - y) f(y) dy` is of class `C^∞` in `(x, t)` for `t > 0`.
-/

open MeasureTheory Filter Topology Set Module Metric
open InnerProductSpace Laplacian
open scoped ContDiff

set_option linter.unusedSectionVars false

namespace Undergrad.Heat

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- Bounded continuous functions. -/
def IsBC (f : E → ℝ) : Prop := Continuous f ∧ ∃ M, ∀ x, |f x| ≤ M

/-- Functions with bounded continuous directional derivatives up to order `n`. -/
def IsBk : ℕ → (E → ℝ) → Prop
  | 0, f => IsBC f
  | n + 1, f => IsBC f ∧ Differentiable ℝ f ∧ ∀ v, IsBk n fun x => fderiv ℝ f x v

lemma IsBk.isBC {n : ℕ} {f : E → ℝ} (h : IsBk n f) : IsBC f := by
  cases n with
  | zero => exact h
  | succ n => exact h.1

lemma integrable_heatKernel_one : Integrable (heatKernel (E := E) 1) :=
  (integrable_gauss (E := E) (b := (4 * 1)⁻¹) (by norm_num)).const_mul _

lemma continuous_heatKernel_one : Continuous (heatKernel (E := E) 1) :=
  (contDiff_heatKernel (E := E) 1).continuous

lemma abs_heatFlow_le {f : E → ℝ} {M : ℝ} (hM : ∀ x, |f x| ≤ M) (x : E) (t : ℝ) :
    |heatFlow f x t| ≤ M := by
  rw [heatFlow_eq, ← Real.norm_eq_abs]
  calc _ ≤ ∫ w : E, heatKernel 1 w * M := by
        refine norm_integral_le_of_norm_le (integrable_heatKernel_one.mul_const M)
          (ae_of_all _ fun w => ?_)
        rw [norm_mul, Real.norm_of_nonneg (heatKernel_pos one_pos w).le]
        exact mul_le_mul_of_nonneg_left (hM _) (heatKernel_pos one_pos w).le
    _ = M := by rw [integral_mul_const, integral_heatKernel one_pos, one_mul]

/-- On differentiable data with bounded derivative the derivatives fall on the data. -/
lemma hasFDerivAt_heatFlow {f : E → ℝ} (hf : IsBC f) (hd : Differentiable ℝ f)
    (hd' : ∀ v, IsBC fun x => fderiv ℝ f x v) (x : E) (t : ℝ) :
    ∃ L : E →L[ℝ] ℝ, HasFDerivAt (fun x => heatFlow f x t) L x ∧
      ∀ v, L v = heatFlow (fun x => fderiv ℝ f x v) x t := by
  obtain ⟨M, hM⟩ := banach_steinhaus (g := fderiv ℝ f) fun v => by
    obtain ⟨-, C, hC⟩ := hd' v
    exact ⟨C, hC⟩
  have hc : Continuous (fderiv ℝ f) := continuous_clm_apply.2 fun v => (hd' v).1
  have hk := continuous_heatKernel_one (E := E)
  have hfc := hf.1
  obtain ⟨M₀, hM₀⟩ := hf.2
  have hF'c : ∀ x, Continuous fun w : E => heatKernel 1 w • fderiv ℝ f (x - √t • w) := fun x => by
    fun_prop
  have hF'b : ∀ x w : E, ‖heatKernel 1 w • fderiv ℝ f (x - √t • w)‖ ≤ heatKernel 1 w * M :=
    fun x w => by
      rw [norm_smul, Real.norm_of_nonneg (heatKernel_pos one_pos w).le]
      exact mul_le_mul_of_nonneg_left (hM _) (heatKernel_pos one_pos w).le
  have hiF : ∀ x, Integrable fun w : E => heatKernel 1 w * f (x - √t • w) := fun x =>
    (integrable_heatKernel_one.mul_const M₀).mono'
      (by fun_prop : Continuous fun w : E => heatKernel 1 w * f (x - √t • w)).aestronglyMeasurable
      (ae_of_all _ fun w => by
        rw [norm_mul, Real.norm_of_nonneg (heatKernel_pos one_pos w).le]
        exact mul_le_mul_of_nonneg_left (hM₀ _) (heatKernel_pos one_pos w).le)
  have h := hasFDerivAt_integral_of_dominated_of_fderiv_le (𝕜 := ℝ) (μ := (volume : Measure E))
    (F := fun x w => heatKernel 1 w * f (x - √t • w))
    (F' := fun x w => heatKernel 1 w • fderiv ℝ f (x - √t • w)) (x₀ := x) (s := univ)
    (bound := fun w => heatKernel 1 w * M) univ_mem
    (.of_forall fun x => (by fun_prop :
      Continuous fun w : E => heatKernel 1 w * f (x - √t • w)).aestronglyMeasurable)
    (hiF x) (hF'c x).aestronglyMeasurable (ae_of_all _ fun w x _ => hF'b x w)
    (integrable_heatKernel_one.mul_const M) (ae_of_all _ fun w x _ => by
      have h1 : HasFDerivAt (fun x : E => x - √t • w) (ContinuousLinearMap.id ℝ E) x :=
        (hasFDerivAt_id x).sub_const _
      have h2 := ((hd (x - √t • w)).hasFDerivAt.comp x h1).const_mul (heatKernel 1 w)
      refine h2.congr_fderiv ?_
      ext v; simp)
  refine ⟨_, by simpa only [heatFlow_eq] using h, fun v => ?_⟩
  rw [ContinuousLinearMap.integral_apply ((integrable_heatKernel_one.mul_const M).mono'
    (hF'c x).aestronglyMeasurable (ae_of_all _ (hF'b x))), heatFlow_eq]
  rfl

lemma fderiv_heatFlow {f : E → ℝ} (hf : IsBk 1 f) (x v : E) (t : ℝ) :
    fderiv ℝ (fun x => heatFlow f x t) x v = heatFlow (fun x => fderiv ℝ f x v) x t := by
  obtain ⟨L, hL, h⟩ := hasFDerivAt_heatFlow hf.1 hf.2.1 hf.2.2 x t
  rw [hL.fderiv, h]

lemma IsBC.heatFlow {f : E → ℝ} (hf : IsBC f) (t : ℝ) : IsBC fun x => heatFlow f x t := by
  obtain ⟨hc, M, hM⟩ := hf
  exact ⟨(continuous_heatFlow hc hM).comp (by fun_prop : Continuous fun x : E => (x, t)), M,
    fun x => abs_heatFlow_le hM x t⟩

/-- The heat flow is smoothing: one derivative. -/
lemma isB1_heatFlow {f : E → ℝ} (hf : IsBC f) {t : ℝ} (ht : 0 < t) :
    IsBk 1 fun x => heatFlow f x t := by
  have hB := hf.heatFlow t
  obtain ⟨hc, M, hM⟩ := hf
  have e : (fun x => Heat.heatFlow f x t) = conv (heatKernel t) f := funext fun x => ite_eq_left ht
  have hG1 : ContDiff ℝ 1 (heatKernel (E := E) t) := (contDiff_heatKernel t).of_le (by simp)
  have key : ∀ v, Differentiable ℝ (conv (heatKernel t) f) ∧
      IsBC fun x => fderiv ℝ (conv (heatKernel t) f) x v := fun v => by
    obtain ⟨C, b, hb, h⟩ := bound_heatKernel (E := E) ht v
    obtain ⟨d, hd⟩ := hasFDerivAt_conv hc hM hG1 hb (fun z => (h z).1) fun z => (h z).2.1
    have hk : Continuous fun z => fderiv ℝ (heatKernel (E := E) t) z v :=
      (hG1.continuous_fderiv (by simp)).clm_apply continuous_const
    refine ⟨d, ?_⟩
    simp only [hd]
    refine ⟨continuous_conv hc hM hk hb fun z => (h z).2.2.1,
      ∫ z : E, C * Real.exp (-b * ‖z‖ ^ 2) * M, fun x => ?_⟩
    have hC : ∀ z : E, 0 ≤ C * Real.exp (-b * ‖z‖ ^ 2) := fun z => (abs_nonneg _).trans (h z).1
    change |∫ y, fderiv ℝ (heatKernel t) (x - y) v * f y| ≤ _
    rw [← Real.norm_eq_abs, ← integral_sub_left_eq_self
      (fun z : E => C * Real.exp (-b * ‖z‖ ^ 2) * M) volume x]
    refine norm_integral_le_of_norm_le
      ((((integrable_gauss (E := E) hb).const_mul C).mul_const M).comp_sub_left x)
      (ae_of_all _ fun y => ?_)
    rw [norm_mul]
    exact mul_le_mul (h _).2.2.1 (hM y) (norm_nonneg _) (hC _)
  rw [e] at hB ⊢
  exact ⟨hB, (key 0).1, fun v => (key v).2⟩

lemma hasDerivAt_heatFlow {f : E → ℝ} (hf : IsBC f) {t : ℝ} (ht : 0 < t) (x : E) :
    HasDerivAt (fun s => heatFlow f x s) ((Δ (fun y => heatFlow f y t)) x) t := by
  obtain ⟨hc, M, hM⟩ := hf
  have e : (fun x => heatFlow f x t) = fun x => heatSolution f x t :=
    funext fun x => ite_eq_left ht
  rw [e]
  refine (hasDerivAt_heatSolution hc hM ht x).congr_of_eventuallyEq ?_
  filter_upwards [Ioi_mem_nhds ht] with s hs
  exact ite_eq_left hs

/-- Entry 132, the **semigroup property** of the heat flow on bounded continuous data. -/
theorem heatFlow_add {f : E → ℝ} (hf : IsBC f) {t s : ℝ} (ht : 0 < t) (hs : 0 ≤ s) (x : E) :
    heatFlow f x (t + s) = heatFlow (fun y => heatFlow f y t) x s := by
  have hg := hf.heatFlow t
  have hf' := hf
  obtain ⟨hc, M, hM⟩ := hf
  obtain ⟨hgc, N, hN⟩ := hg
  have hS := (heat_existsUnique hc hM (t + s)).1.1
  refine (heat_existsUnique hgc hN s).2 (fun x r => heatFlow f x (t + r)) ?_ (fun x => by simp) x s
    ⟨hs, le_rfl⟩
  refine ⟨⟨M, fun x r _ => abs_heatFlow_le hM x _⟩, ?_, fun r hr => ?_, fun x r hr => ?_⟩
  · exact ((continuous_heatFlow hc hM).comp
      (by fun_prop : Continuous fun p : E × ℝ => (p.1, t + p.2))).continuousOn
  · exact hS.contDiff (t + r) ⟨by linarith [hr.1], by linarith [hr.2]⟩
  · have h1 := hasDerivAt_heatFlow hf' (t := t + r) (by linarith [hr.1]) x
    exact (h1.comp_const_add t r).hasDerivWithinAt

/-- All derivatives of the heat flow at a positive time are bounded and continuous. -/
lemma isBk_heatFlow (n : ℕ) {f : E → ℝ} (hf : IsBC f) {t : ℝ} (ht : 0 < t) :
    IsBk n fun x => heatFlow f x t := by
  induction n generalizing f t with
  | zero => exact hf.heatFlow t
  | succ n ih =>
    have ht2 : 0 < t / 2 := by positivity
    have h1 := isB1_heatFlow hf ht
    refine ⟨h1.1, h1.2.1, fun v => ?_⟩
    have hg := isB1_heatFlow hf ht2
    have e : (fun x => heatFlow f x t) =
        fun x => heatFlow (fun y => heatFlow f y (t / 2)) x (t / 2) := funext fun x => by
      rw [← heatFlow_add hf ht2 ht2.le, add_halves]
    rw [e]
    simp only [fderiv_heatFlow hg]
    exact ih (hg.2.2 v) ht2

lemma IsBk.contDiff {n : ℕ} {f : E → ℝ} (h : IsBk n f) : ContDiff ℝ n f := by
  induction n generalizing f with
  | zero => exact contDiff_zero.2 h.1
  | succ n ih =>
    push_cast
    exact contDiff_succ_iff_fderiv_apply.2 ⟨h.2.1, by simp, fun v => ih (h.2.2 v)⟩

/-- On data with two bounded derivatives the Laplacian falls on the data. -/
lemma laplacian_heatFlow {f : E → ℝ} (hf : IsBk 2 f) (x : E) (t : ℝ) :
    (Δ (fun y => heatFlow f y t)) x = ∑ i, heatFlow (fun y => fderiv ℝ (fun z =>
      fderiv ℝ f z (stdOrthonormalBasis ℝ E i)) y (stdOrthonormalBasis ℝ E i)) x t := by
  have h1 : IsBk 1 f := ⟨hf.1, hf.2.1, fun v => (hf.2.2 v).isBC⟩
  have hC : ContDiff ℝ 2 fun y => heatFlow f y t := by
    refine contDiff_succ_iff_fderiv_apply (n := 1).2 ⟨fun x =>
      (hasFDerivAt_heatFlow h1.1 h1.2.1 h1.2.2 x t).choose_spec.1.differentiableAt, by simp,
      fun v => ?_⟩
    simp only [fderiv_heatFlow h1]
    refine contDiff_succ_iff_fderiv_apply (n := 0).2 ⟨fun x =>
      (hasFDerivAt_heatFlow (hf.2.2 v).1 (hf.2.2 v).2.1 (hf.2.2 v).2.2 x
        t).choose_spec.1.differentiableAt, by simp, fun w => ?_⟩
    simp only [fderiv_heatFlow (hf.2.2 v)]
    exact contDiff_zero.2 (((hf.2.2 v).2.2 w).heatFlow t).1
  rw [Laplace.laplacian_eq_sum hC]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [fderiv_heatFlow h1]
  rw [fderiv_heatFlow (hf.2.2 _)]

/-- The heat flow is smooth in `(x, t)` for data with bounded derivatives of every order. -/
lemma contDiffOn_heatFlow (n : ℕ) {f : E → ℝ} (hf : ∀ k, IsBk k f) :
    ContDiffOn ℝ n (fun p : E × ℝ => heatFlow f p.1 p.2) {p | 0 < p.2} := by
  have ho : IsOpen {p : E × ℝ | 0 < p.2} := isOpen_lt continuous_const continuous_snd
  induction n generalizing f with
  | zero =>
    obtain ⟨hc, M, hM⟩ := hf 0
    exact contDiffOn_zero.2 (continuous_heatFlow hc hM).continuousOn
  | succ n ih =>
    set b := stdOrthonormalBasis ℝ E
    have hv : ∀ v k, IsBk k fun x => fderiv ℝ f x v := fun v k => (hf (k + 1)).2.2 v
    have hvv : ∀ v w k, IsBk k fun x => fderiv ℝ (fun y => fderiv ℝ f y v) x w := fun v w k =>
      (hv v (k + 1)).2.2 w
    have hjc : ∀ {g : E → ℝ}, IsBC g → Continuous fun p : E × ℝ => heatFlow g p.1 p.2 := fun hg => by
      obtain ⟨hc, M, hM⟩ := hg
      exact continuous_heatFlow hc hM
    have hdx : ∀ x t, DifferentiableAt ℝ (fun x => heatFlow f x t) x := fun x t =>
      (hasFDerivAt_heatFlow (hf 1).1 (hf 1).2.1 (hf 1).2.2 x t).choose_spec.1.differentiableAt
    have key : ∀ p : E × ℝ, 0 < p.2 → ∃ L : E × ℝ →L[ℝ] ℝ,
        HasFDerivAt (fun p : E × ℝ => heatFlow f p.1 p.2) L p ∧
        ∀ v : E × ℝ, L v = heatFlow (fun x => fderiv ℝ f x v.1) p.1 p.2 +
          v.2 * ∑ i, heatFlow (fun y => fderiv ℝ (fun z => fderiv ℝ f z (b i)) y (b i)) p.1 p.2 := by
      intro p hp
      have h := hasStrictFDerivAt_uncurry_coprod (𝕜 := ℝ) (u := p) (f := heatFlow f)
        (f₁ := fun x t => fderiv ℝ (fun x => heatFlow f x t) x)
        (f₂ := fun x t => ContinuousLinearMap.toSpanSingleton ℝ
          (∑ i, heatFlow (fun y => fderiv ℝ (fun z => fderiv ℝ f z (b i)) y (b i)) x t))
        (.of_forall fun q => (hdx q.1 q.2).hasFDerivAt) ?_ ?_ ?_
      · refine ⟨_, h.hasFDerivAt, fun v => ?_⟩
        have e1 := fderiv_heatFlow (hf 1) p.1 v.1 p.2
        rw [← e1]
        simp [Function.HasUncurry.uncurry]
      · filter_upwards [ho.mem_nhds hp] with q hq
        have h2 := hasDerivAt_heatFlow (hf 0) hq q.1
        rw [laplacian_heatFlow (hf 2)] at h2
        exact h2.hasFDerivAt
      · have : Continuous fun q : E × ℝ => fderiv ℝ (fun x => heatFlow f x q.2) q.1 :=
          continuous_clm_apply.2 fun v => by
            simp only [fderiv_heatFlow (hf 1)]
            exact hjc (hv v 0)
        exact this.continuousAt
      · have h3 : Continuous fun q : E × ℝ =>
            ∑ i, heatFlow (fun y => fderiv ℝ (fun z => fderiv ℝ f z (b i)) y (b i)) q.1 q.2 :=
          continuous_finsetSum _ fun i _ => hjc (hvv _ _ 0)
        have : Continuous fun q : E × ℝ => ContinuousLinearMap.toSpanSingleton ℝ
            (∑ i, heatFlow (fun y => fderiv ℝ (fun z => fderiv ℝ f z (b i)) y (b i)) q.1 q.2) :=
          continuous_clm_apply.2 fun v => by
            exact ((continuous_const (y := v)).mul h3).congr fun q => by simp
        exact this.continuousAt
    push_cast
    refine (contDiffOn_succ_iff_fderiv_apply ho.uniqueDiffOn).2 ⟨fun p hp => ?_, by simp, fun v => ?_⟩
    · obtain ⟨L, hL, -⟩ := key p hp
      exact hL.differentiableAt.differentiableWithinAt
    · have h1 : ContDiffOn ℝ n (fun p : E × ℝ => heatFlow (fun x => fderiv ℝ f x v.1) p.1 p.2 +
          v.2 * ∑ i, heatFlow (fun y => fderiv ℝ (fun z => fderiv ℝ f z (b i)) y (b i)) p.1 p.2)
          {p | 0 < p.2} :=
        (ih (hv v.1)).add (contDiffOn_const.mul (ContDiffOn.sum fun i _ => ih (hvv _ _)))
      refine h1.congr fun p hp => ?_
      obtain ⟨L, hL, h⟩ := key p hp
      rw [fderivWithin_of_isOpen ho hp, hL.fderiv, h]

/-- Entry 132, **joint smoothness**: for `f` continuous and bounded, the solution
`u(x, t) = ∫ G_t(x - y) f(y) dy` of the heat equation is of class `C^∞` in `(x, t)` on
`E × (0, ∞)`. -/
theorem contDiffOn_heatSolution {f : E → ℝ} {M : ℝ} (hf : Continuous f) (hM : ∀ x, |f x| ≤ M) :
    ContDiffOn ℝ ∞ (fun p : E × ℝ => heatSolution f p.1 p.2) {p | 0 < p.2} := by
  have hB : IsBC f := ⟨hf, M, hM⟩
  refine contDiffOn_infty.2 fun n p hp => ContDiffAt.contDiffWithinAt ?_
  have hp' : 0 < p.2 / 2 := half_pos hp
  have h1 := contDiffOn_heatFlow n (f := fun y => heatFlow f y (p.2 / 2))
    fun k => isBk_heatFlow k hB hp'
  have ho : IsOpen {p : E × ℝ | 0 < p.2} := isOpen_lt continuous_const continuous_snd
  have h2 : ContDiffAt ℝ n (fun q : E × ℝ => heatFlow (fun y => heatFlow f y (p.2 / 2)) q.1 q.2)
      (p.1, p.2 - p.2 / 2) := h1.contDiffAt (ho.mem_nhds (by
        change 0 < p.2 - p.2 / 2; linarith))
  have h3 := h2.comp p (f := fun q : E × ℝ => (q.1, q.2 - p.2 / 2)) (by fun_prop)
  refine h3.congr_of_eventuallyEq ?_
  have ho2 : IsOpen {q : E × ℝ | p.2 / 2 < q.2} := isOpen_lt continuous_const continuous_snd
  filter_upwards [ho2.mem_nhds (show p.2 / 2 < p.2 by linarith)] with q hq
  have hq' : p.2 / 2 < q.2 := hq
  have h4 := heatFlow_add hB hp' (sub_nonneg.2 hq'.le) q.1
  rw [add_sub_cancel] at h4
  exact (ite_eq_left (hp'.trans hq')).symm.trans h4

end Undergrad.Heat
