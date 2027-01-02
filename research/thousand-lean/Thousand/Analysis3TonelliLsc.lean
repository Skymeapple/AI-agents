import Thousand.AnalysisFenchelMoreau
import Mathlib.Analysis.InnerProductSpace.Dual
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.MeasureTheory.Constructions.BorelSpace.Order
import Mathlib.MeasureTheory.Function.ContinuousMapDense
import Mathlib.MeasureTheory.Function.L2Space
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Periodic
import Mathlib.MeasureTheory.Measure.Haar.InnerProductSpace
import Mathlib.MeasureTheory.Function.Floor
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.Analysis.Normed.Group.FunctionSeries

/-! # Tonelli's theorem on weak lower semicontinuity -/

open MeasureTheory Filter Topology Set Thousand.FenchelMoreau
open scoped ENNReal NNReal RealInnerProductSpace

namespace Thousand.TonelliLsc

/-! ## Extended integrals -/

section ext

variable {X : Type*} {mX : MeasurableSpace X} {μ : Measure X}

/-- The integral of an extended real-valued function, the difference of the integrals of the positive and the negative
part. (If both are infinite the convention of `EReal` gives the value `-∞`.) -/
noncomputable def eint (μ : Measure X) (h : X → EReal) : EReal :=
  ((∫⁻ x, (h x).toENNReal ∂μ : ℝ≥0∞) : EReal) - ((∫⁻ x, (-h x).toENNReal ∂μ : ℝ≥0∞) : EReal)

lemma eint_mono {h h' : X → EReal} (hh : ∀ x, h x ≤ h' x) : eint μ h ≤ eint μ h' :=
  EReal.sub_le_sub (EReal.coe_ennreal_le_coe_ennreal_iff.2 (lintegral_mono fun x => EReal.toENNReal_le_toENNReal (hh x)))
    (EReal.coe_ennreal_le_coe_ennreal_iff.2
      (lintegral_mono fun x => EReal.toENNReal_le_toENNReal (EReal.neg_le_neg_iff.2 (hh x))))

lemma eint_congr {h h' : X → EReal} (hh : ∀ᵐ x ∂μ, h x = h' x) : eint μ h = eint μ h' := by
  have h1 : ∫⁻ x, (h x).toENNReal ∂μ = ∫⁻ x, (h' x).toENNReal ∂μ := lintegral_congr_ae (hh.mono fun x hx => congrArg _ hx)
  have h2 : ∫⁻ x, (-h x).toENNReal ∂μ = ∫⁻ x, (-h' x).toENNReal ∂μ :=
    lintegral_congr_ae (hh.mono fun x hx => congrArg (fun y : EReal => (-y).toENNReal) hx)
  rw [eint, eint, h1, h2]

lemma eint_coe {g : X → ℝ} (hg : Integrable g μ) : eint μ (fun x => (g x : EReal)) = ((∫ x, g x ∂μ : ℝ) : EReal) := by
  have h1 : ∫⁻ x, ENNReal.ofReal (g x) ∂μ ≠ ⊤ := hg.lintegral_lt_top.ne
  have h2 : ∫⁻ x, ENNReal.ofReal (-g x) ∂μ ≠ ⊤ := hg.neg.lintegral_lt_top.ne
  rw [integral_eq_lintegral_pos_part_sub_lintegral_neg_part hg, EReal.coe_sub, EReal.coe_ennreal_toReal h1,
    EReal.coe_ennreal_toReal h2]
  rfl

/-- Monotone convergence for extended integrals. -/
lemma eint_lt {h : X → EReal} {g : ℕ → X → ℝ} (hg : ∀ n, Integrable (g n) μ) (hmono : ∀ x, Monotone fun n => g n x)
    (hlim : ∀ x, Tendsto (fun n => (g n x : EReal)) atTop (𝓝 (h x))) {c : EReal} (hc : c < eint μ h) :
    ∃ n, c < ((∫ x, g n x ∂μ : ℝ) : EReal) := by
  have h1 : Tendsto (fun n => ∫⁻ x, ((g n x : ℝ) : EReal).toENNReal ∂μ) atTop (𝓝 (∫⁻ x, (h x).toENNReal ∂μ)) :=
    lintegral_tendsto_of_tendsto_of_monotone (fun n => (hg n).aemeasurable.ennreal_ofReal)
      (Eventually.of_forall fun x a b hab => EReal.toENNReal_le_toENNReal (EReal.coe_le_coe_iff.2 (hmono x hab)))
      (Eventually.of_forall fun x => (EReal.continuous_toENNReal.tendsto _).comp (hlim x))
  have hfin : ∀ n, ∫⁻ x, (-((g n x : ℝ) : EReal)).toENNReal ∂μ ≠ ⊤ := fun n => (hg n).neg.lintegral_lt_top.ne
  have h2 : Tendsto (fun n => ∫⁻ x, (-((g n x : ℝ) : EReal)).toENNReal ∂μ) atTop (𝓝 (∫⁻ x, (-h x).toENNReal ∂μ)) :=
    lintegral_tendsto_of_tendsto_of_antitone (fun n => (hg n).neg.aemeasurable.ennreal_ofReal)
      (Eventually.of_forall fun x a b hab => EReal.toENNReal_le_toENNReal
        (EReal.neg_le_neg_iff.2 (EReal.coe_le_coe_iff.2 (hmono x hab)))) (hfin 0)
      (Eventually.of_forall fun x => (EReal.continuous_toENNReal.tendsto _).comp ((continuous_neg.tendsto _).comp (hlim x)))
  have h3 : ∫⁻ x, (-h x).toENNReal ∂μ ≠ ⊤ := by
    refine ne_top_of_le_ne_top (hfin 0) (lintegral_mono fun x => EReal.toENNReal_le_toENNReal (EReal.neg_le_neg_iff.2 ?_))
    exact ge_of_tendsto' (hlim x) fun n => EReal.coe_le_coe_iff.2 (hmono x (Nat.zero_le n))
  have h4 : Tendsto (fun n => eint μ fun x => (g n x : EReal)) atTop (𝓝 (eint μ h)) := by
    have h5 := (EReal.continuousAt_add (p := ((∫⁻ x, (h x).toENNReal ∂μ : ℝ≥0∞), -((∫⁻ x, (-h x).toENNReal ∂μ : ℝ≥0∞) : EReal)))
      (.inr (by simpa using h3)) (.inl (EReal.coe_ennreal_ne_bot _))).tendsto.comp
      (((continuous_coe_ennreal_ereal.tendsto _).comp h1).prodMk_nhds
        ((continuous_neg.tendsto _).comp ((continuous_coe_ennreal_ereal.tendsto _).comp h2)))
    exact h5
  obtain ⟨n, hn⟩ := (h4.eventually (lt_mem_nhds hc)).exists
  exact ⟨n, by rwa [eint_coe (hg n)] at hn⟩

end ext

/-! ## Weak convergence and the convex case -/

section weak

variable {X : Type*} {mX : MeasurableSpace X} {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- `u k → u` weakly in `L^p(μ; E)`, in duality with `L^q(μ; E)`, where `1 / p + 1 / q = 1`: `∫ ⟪v, u k⟫ → ∫ ⟪v, u⟫` for all
`v ∈ L^q`. For `p = ∞` this is weak-* convergence. -/
def WeakConv (μ : Measure X) (p : ℝ≥0∞) (u : ℕ → X → E) (u₀ : X → E) : Prop :=
  ∀ q : ℝ≥0∞, p⁻¹ + q⁻¹ = 1 → ∀ v : X → E, MemLp v q μ →
    Tendsto (fun k => ∫ x, ⟪v x, u k x⟫ ∂μ) atTop (𝓝 (∫ x, ⟪v x, u₀ x⟫ ∂μ))

/-- The functional `u ↦ ∫ f (u x) dμ` is sequentially weakly lower semicontinuous on `L^p(μ; E)` (weakly-* for `p = ∞`). -/
def SeqWeakLsc (μ : Measure X) (p : ℝ≥0∞) (f : E → EReal) : Prop :=
  ∀ (u : ℕ → X → E) (u₀ : X → E), (∀ k, MemLp (u k) p μ) → MemLp u₀ p μ → WeakConv μ p u u₀ →
    eint μ (fun x => f (u₀ x)) ≤ liminf (fun k => eint μ fun x => f (u k x)) atTop

variable [FiniteDimensional ℝ E]

/-- A continuous convex function that is not proper is constant. -/
lemma eq_const_of_not_proper {f : E → EReal} (hf : Continuous f) (hc : Convex ℝ (epigraph f)) (hp : ¬ IsProper f) :
    ∃ c, ∀ x, f x = c := by
  by_cases htop : ∀ x, f x = ⊤
  · exact ⟨⊤, htop⟩
  obtain ⟨x₁, hx₁⟩ := not_forall.1 htop
  obtain ⟨x₀, hx₀⟩ : ∃ x₀, f x₀ = ⊥ := by
    by_contra hcon; exact hp ⟨fun x hx => hcon ⟨x, hx⟩, x₁, hx₁⟩
  have h1 : ∀ y, f y < ⊤ → f y = ⊥ := by
    intro y hy
    obtain ⟨r, hr⟩ : ∃ r : ℝ, f y ≤ r := by
      obtain ⟨r, hr, -⟩ := EReal.lt_iff_exists_real_btwn.1 hy
      exact ⟨r, hr.le⟩
    have h2 : ∀ t ∈ Ioc (0 : ℝ) 1, f (t • x₀ + (1 - t) • y) = ⊥ := by
      intro t ht
      refine (EReal.eq_bot_iff_forall_lt _).2 fun s => ?_
      have h3 := hc (x := (x₀, (s - 1 - (1 - t) * r) / t)) (by change f x₀ ≤ _; rw [hx₀]; exact bot_le) (y := (y, r)) hr
        ht.1.le (sub_nonneg.2 ht.2) (by ring)
      have h4 : f (t • x₀ + (1 - t) • y) ≤ ((t * ((s - 1 - (1 - t) * r) / t) + (1 - t) * r : ℝ) : EReal) := h3
      refine h4.trans_lt (EReal.coe_lt_coe_iff.2 ?_)
      rw [mul_div_cancel₀ _ ht.1.ne']; linarith
    have h3 : Tendsto (fun t : ℝ => f (t • x₀ + (1 - t) • y)) (𝓝[>] 0) (𝓝 (f y)) := by
      have : Continuous fun t : ℝ => f (t • x₀ + (1 - t) • y) := hf.comp (by fun_prop)
      have h5 := (this.tendsto 0).mono_left (nhdsWithin_le_nhds (s := Ioi 0))
      simpa using h5
    refine (tendsto_nhds_unique h3 ((tendsto_const_nhds (x := (⊥ : EReal))).congr' ?_))
    filter_upwards [Ioc_mem_nhdsGT one_pos] with t ht
    exact (h2 t ht).symm
  have hcl : IsClopen {x | f x = ⊥} := by
    refine ⟨isClosed_eq hf continuous_const, ?_⟩
    have : {x | f x = ⊥} = {x | f x < ⊤} := Set.ext fun x => ⟨fun h => by
      change f x = ⊥ at h; change f x < ⊤; rw [h]; exact bot_lt_top, h1 x⟩
    rw [this]; exact isOpen_lt hf continuous_const
  have h2 := hcl.eq_univ ⟨x₀, hx₀⟩
  exact ⟨⊥, fun x => (h2 ▸ mem_univ x : x ∈ {x | f x = ⊥})⟩

/-- A proper convex lower semicontinuous function is the supremum of countably many affine functions. -/
lemma exists_affine {f : E → EReal} (hp : IsProper f) (hc : Convex ℝ (epigraph f)) (hl : LowerSemicontinuous f) :
    ∃ (a : ℕ → E) (b : ℕ → ℝ), (∀ i x, ((⟪a i, x⟫ + b i : ℝ) : EReal) ≤ f x) ∧
      ∀ x (r : ℝ), (r : EReal) < f x → ∃ i, r < ⟪a i, x⟫ + b i := by
  let ι := {p : E × ℝ // ∀ x, ((⟪p.1, x⟫ + p.2 : ℝ) : EReal) ≤ f x}
  have key : ∀ x (r : ℝ), (r : EReal) < f x → ∃ p : ι, r < ⟪p.1.1, x⟫ + p.1.2 := by
    intro x r hr
    obtain ⟨φ, c, h1, h2⟩ := exists_affine_minorant hp hc hl hr
    refine ⟨⟨((InnerProductSpace.toDual ℝ E).symm φ, -c), fun y => ?_⟩, ?_⟩
    · rw [InnerProductSpace.toDual_symm_apply]; exact h1 y
    · simp only [InnerProductSpace.toDual_symm_apply]; exact h2
  obtain ⟨T, hT, hTU⟩ := TopologicalSpace.isOpen_iUnion_countable (fun p : ι => {z : E × ℝ | z.2 < ⟪p.1.1, z.1⟫ + p.1.2})
    fun p => isOpen_lt continuous_snd (by fun_prop)
  have key' : ∀ x (r : ℝ), (r : EReal) < f x → ∃ p ∈ T, r < ⟪p.1.1, x⟫ + p.1.2 := by
    intro x r hr
    have h1 : (x, r) ∈ ⋃ p : ι, {z : E × ℝ | z.2 < ⟪p.1.1, z.1⟫ + p.1.2} := mem_iUnion.2 (key x r hr)
    rw [← hTU] at h1
    obtain ⟨p, hp, h⟩ := mem_iUnion₂.1 h1
    exact ⟨p, hp, h⟩
  have hne : T.Nonempty := by
    obtain ⟨x, hx⟩ := hp.2
    obtain ⟨r, -, hr⟩ := EReal.lt_iff_exists_real_btwn.1 (bot_lt_iff_ne_bot.2 (hp.1 x))
    obtain ⟨p, hp, -⟩ := key' x r hr
    exact ⟨p, hp⟩
  obtain ⟨e, rfl⟩ := hT.exists_eq_range hne
  refine ⟨fun i => (e i).1.1, fun i => (e i).1.2, fun i x => (e i).2 x, fun x r hr => ?_⟩
  obtain ⟨_, ⟨i, rfl⟩, h⟩ := key' x r hr
  exact ⟨i, h⟩

variable [MeasurableSpace E] [BorelSpace E] {μ : Measure X} [IsFiniteMeasure μ]

lemma integrable_of_conj {p : ℝ≥0∞} (hp : 1 ≤ p) {u : X → E} (hu : MemLp u p μ) : Integrable u μ :=
  memLp_one_iff_integrable.1 (hu.mono_exponent hp)

/-- Convex integrands give weakly lower semicontinuous functionals. -/
theorem seqWeakLsc_of_convex {f : E → EReal} (hf : Continuous f) (hc : Convex ℝ (epigraph f)) {p : ℝ≥0∞} (hp1 : 1 ≤ p) :
    SeqWeakLsc μ p f := by
  intro u u₀ hu hu₀ hw
  by_cases hp : IsProper f
  swap
  · obtain ⟨c, hc⟩ := eq_const_of_not_proper hf hc hp
    simp only [hc, liminf_const, le_refl]
  obtain ⟨a, b, hab, hsup⟩ := exists_affine hp hc hf.lowerSemicontinuous
  -- the index of a largest one among the first affine functions
  let ℓ : ℕ → E → ℝ := fun i y => ⟪a i, y⟫ + b i
  have hℓ : ∀ i, Measurable (ℓ i) := fun i => (by fun_prop : Continuous (ℓ i)).measurable
  have hJ : ∀ N : ℕ, ∃ J : E → ℕ, Measurable J ∧ (∀ y, J y ≤ N) ∧ ∀ i ≤ N, ∀ y, ℓ i y ≤ ℓ (J y) y := by
    intro N
    induction N with
    | zero => exact ⟨fun _ => 0, measurable_const, fun _ => le_rfl, fun i hi y => by rw [Nat.le_zero.1 hi]⟩
    | succ N ih =>
      obtain ⟨J, hJm, hJN, hJ⟩ := ih
      have hℓJ : Measurable fun y => ℓ (J y) y := by
        have : Measurable fun z : ℕ × E => ℓ z.1 z.2 := measurable_from_prod_countable_right hℓ
        exact this.comp (hJm.prodMk measurable_id)
      classical
      refine ⟨fun y => if ℓ (J y) y < ℓ (N + 1) y then N + 1 else J y,
        Measurable.ite (measurableSet_lt hℓJ (hℓ _)) measurable_const hJm, fun y => ?_, fun i hi y => ?_⟩
      · dsimp only; split_ifs
        · exact le_rfl
        · exact (hJN y).trans (Nat.le_succ _)
      · rcases Nat.le_succ_iff.1 hi with h | h
        · dsimp only; split_ifs with h1
          · exact (hJ i h y).trans h1.le
          · exact hJ i h y
        · subst h
          dsimp only; split_ifs with h1
          · exact le_rfl
          · exact not_lt.1 h1
  choose J hJm hJN hJ using hJ
  have hum : ∀ {w : X → E}, MemLp w p μ → AEMeasurable w μ := fun hw => hw.aestronglyMeasurable.aemeasurable
  -- modify `u₀` on a null set to make it measurable
  obtain ⟨w₀, hw₀, hw₀u⟩ := (hum hu₀)
  have hw₀p : MemLp w₀ p μ := hu₀.ae_eq hw₀u
  have he : eint μ (fun x => f (u₀ x)) = eint μ fun x => f (w₀ x) := eint_congr (hw₀u.mono fun x hx => congrArg f hx)
  let v : ℕ → X → E := fun N x => a (J N (w₀ x))
  let β : ℕ → X → ℝ := fun N x => b (J N (w₀ x))
  have hJw : ∀ N, Measurable fun x => J N (w₀ x) := fun N => (hJm N).comp hw₀
  have hvm : ∀ N, Measurable (v N) := fun N => (measurable_of_countable a).comp (hJw N)
  have hβm : ∀ N, Measurable (β N) := fun N => (measurable_of_countable b).comp (hJw N)
  have hvb : ∀ N x, ‖v N x‖ ≤ ∑ i ∈ Finset.range (N + 1), ‖a i‖ := fun N x =>
    Finset.single_le_sum (f := fun i => ‖a i‖) (fun i _ => norm_nonneg _) (Finset.mem_range.2 (Nat.lt_succ_of_le (hJN N _)))
  have hβb : ∀ N x, ‖β N x‖ ≤ ∑ i ∈ Finset.range (N + 1), ‖b i‖ := fun N x =>
    Finset.single_le_sum (f := fun i => ‖b i‖) (fun i _ => norm_nonneg _) (Finset.mem_range.2 (Nat.lt_succ_of_le (hJN N _)))
  have hβi : ∀ N, Integrable (β N) μ := fun N =>
    Integrable.of_bound (hβm N).aestronglyMeasurable _ (Eventually.of_forall (hβb N))
  have hvu : ∀ N {w : X → E}, MemLp w p μ → Integrable (fun x => ⟪v N x, w x⟫) μ := fun N w hw =>
    ((integrable_of_conj hp1 hw).norm.const_mul (∑ i ∈ Finset.range (N + 1), ‖a i‖)).mono'
      ((hvm N).aestronglyMeasurable.inner hw.aestronglyMeasurable) (Eventually.of_forall fun x =>
        (norm_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_right (hvb N x) (norm_nonneg _)))
  rw [he]
  refine le_of_forall_lt fun c hc => ?_
  obtain ⟨c', hc1, hc2⟩ := exists_between hc
  obtain ⟨N, hN⟩ := eint_lt (μ := μ) (h := fun x => f (w₀ x)) (g := fun N x => ⟪v N x, w₀ x⟫ + β N x)
    (fun N => (hvu N hw₀p).add (hβi N))
    (fun x M N hMN => hJ N (J M (w₀ x)) ((hJN M _).trans hMN) (w₀ x))
    (fun x => by
      refine tendsto_order.2 ⟨fun r hr => ?_, fun r hr => Eventually.of_forall fun N => (hab _ _).trans_lt hr⟩
      obtain ⟨s, hs1, hs2⟩ := EReal.lt_iff_exists_real_btwn.1 hr
      obtain ⟨i, hi⟩ := hsup _ _ hs2
      filter_upwards [eventually_ge_atTop i] with N hN
      exact hs1.trans_le (EReal.coe_le_coe_iff.2 (hi.le.trans (hJ N i hN _)))) hc2
  refine hc1.trans_le ?_
  have hq : ∃ q : ℝ≥0∞, p⁻¹ + q⁻¹ = 1 := ⟨(1 - p⁻¹)⁻¹, by
    rw [inv_inv]; exact add_tsub_cancel_of_le (ENNReal.inv_le_one.2 hp1)⟩
  obtain ⟨q, hq⟩ := hq
  have h1 := hw q hq (v N) (MemLp.of_bound (hvm N).aestronglyMeasurable _ (Eventually.of_forall (hvb N)))
  have h2 : Tendsto (fun k => ((∫ x, (⟪v N x, u k x⟫ + β N x) ∂μ : ℝ) : EReal)) atTop
      (𝓝 ((∫ x, (⟪v N x, w₀ x⟫ + β N x) ∂μ : ℝ) : EReal)) := by
    refine (continuous_coe_real_ereal.tendsto _).comp ?_
    rw [integral_add (hvu N hw₀p) (hβi N)]
    simp only [fun k => integral_add (hvu N (hu k)) (hβi N)]
    refine Tendsto.add_const _ ?_
    rwa [integral_congr_ae (g := fun x => ⟪v N x, w₀ x⟫) (hw₀u.mono fun x hx => by simp only [hx])] at h1
  refine le_liminf_of_le (by isBoundedDefault) ?_
  filter_upwards [h2.eventually (lt_mem_nhds hN)] with k hk
  refine hk.le.trans ?_
  rw [← eint_coe (g := fun x => ⟪v N x, u k x⟫ + β N x) ((hvu N (hu k)).add (hβi N))]
  exact eint_mono fun x => hab _ _

end weak

/-! ## Oscillation -/

section osc

variable {n : ℕ}

/-- The `1`-periodic function that is `1` on `[0, c)` and `0` on `[c, 1)`. -/
noncomputable def H (c t : ℝ) : ℝ := if Int.fract t < c then 1 else 0

lemma H_measurable (c : ℝ) : Measurable (H c) :=
  Measurable.ite (measurableSet_lt measurable_fract measurable_const) measurable_const measurable_const

lemma H_norm_le (c t : ℝ) : ‖H c t‖ ≤ 1 := by unfold H; split_ifs <;> simp

lemma H_periodic (c : ℝ) : Function.Periodic (H c) 1 := fun t => by simp [H]

lemma H_integral {c : ℝ} (h0 : 0 ≤ c) (h1 : c ≤ 1) (r : ℝ) : ∫ s in Ioc (0 : ℝ) 1, H c (r + s) = c := by
  rw [← intervalIntegral.integral_of_le zero_le_one, intervalIntegral.integral_comp_add_left, add_zero,
    (H_periodic c).intervalIntegral_add_eq r 0, zero_add, intervalIntegral.integral_of_le zero_le_one,
    ← integral_Ico_eq_integral_Ioc]
  have : ∀ t ∈ Ico (0 : ℝ) 1, H c t = (Ico 0 c).indicator (fun _ => (1 : ℝ)) t := fun t ht => by
    unfold H
    rw [Int.fract_eq_self.2 ht]
    by_cases h : t < c
    · rw [if_pos h, indicator_of_mem (show t ∈ Ico 0 c from ⟨ht.1, h⟩)]
    · rw [if_neg h, indicator_of_notMem (show t ∉ Ico 0 c from fun h' => h h'.2)]
  rw [setIntegral_congr_fun measurableSet_Ico this, setIntegral_indicator measurableSet_Ico]
  have h2 : Ico (0 : ℝ) 1 ∩ Ico 0 c = Ico 0 c := inter_eq_right.2 (Ico_subset_Ico_right h1)
  rw [h2]; simp [h0]

/-- The oscillating functions `H (k x_i)` converge weakly to the mean value `c`. -/
lemma osc_continuous {c : ℝ} (h0 : 0 ≤ c) (h1 : c ≤ 1) (i : Fin n) {g : EuclideanSpace ℝ (Fin n) → ℝ} (hg : Continuous g)
    (hgc : HasCompactSupport g) :
    Tendsto (fun k : ℕ => ∫ x, H c (((k : ℝ) + 1) * x i) * g x) atTop (𝓝 (c * ∫ x, g x)) := by
  let e : EuclideanSpace ℝ (Fin n) := EuclideanSpace.single i 1
  have he : ‖e‖ = 1 := by
    simp [e]
  let ν : Measure ℝ := volume.restrict (Ioc 0 1)
  haveI : IsFiniteMeasure ν := ⟨by simp [ν]⟩
  have hgi : Integrable g := hg.integrable_of_hasCompactSupport hgc
  obtain ⟨C, hC⟩ := hg.bounded_above_of_compact_support hgc
  have hC0 : 0 ≤ C := (norm_nonneg _).trans (hC 0)
  let K : Set (EuclideanSpace ℝ (Fin n)) := Metric.cthickening 1 (tsupport g)
  have hK : IsCompact K := hgc.isCompact.cthickening
  have hbd : Integrable (fun z : ℝ × EuclideanSpace ℝ (Fin n) => K.indicator (fun _ => C) z.2) (ν.prod volume) := by
    have : Integrable (K.indicator fun _ => C) (volume : Measure (EuclideanSpace ℝ (Fin n))) :=
      (integrable_indicator_iff hK.measurableSet).2 (integrableOn_const hK.measure_lt_top.ne)
    simpa using (integrable_const (1 : ℝ) (μ := ν)).mul_prod this
  have hshift : ∀ (s r : ℝ) (x : EuclideanSpace ℝ (Fin n)), s ∈ Ioc (0 : ℝ) 1 → 1 ≤ r → ‖g (x + (s / r) • e)‖ ≤ K.indicator (fun _ => C) x := by
    intro s r x hs hr
    by_cases hx : x ∈ K
    · rw [indicator_of_mem hx]; exact hC _
    · rw [indicator_of_notMem hx]
      refine le_of_eq (norm_eq_zero.2 (image_eq_zero_of_notMem_tsupport fun h => hx ?_))
      refine Metric.mem_cthickening_of_dist_le _ _ _ _ h ?_
      rw [dist_eq_norm, sub_add_cancel_left, norm_neg, norm_smul, he, mul_one, Real.norm_of_nonneg (div_nonneg hs.1.le (by linarith))]
      exact (div_le_one (by linarith)).2 (hs.2.trans hr)
  have hHm : ∀ r : ℝ, Measurable fun z : ℝ × EuclideanSpace ℝ (Fin n) => H c (r * z.2 i + z.1) := fun r =>
    (H_measurable c).comp (by
      have : Continuous fun z : ℝ × EuclideanSpace ℝ (Fin n) => r * z.2 i + z.1 := by fun_prop
      exact this.measurable)
  have hae : ∀ᵐ z ∂(ν.prod (volume : Measure (EuclideanSpace ℝ (Fin n)))), z.1 ∈ Ioc (0 : ℝ) 1 :=
    Measure.quasiMeasurePreserving_fst.ae (ae_restrict_mem measurableSet_Ioc)
  have hi1 : ∀ k : ℕ, Integrable (fun z : ℝ × EuclideanSpace ℝ (Fin n) => H c (((k : ℝ) + 1) * z.2 i + z.1) * g (z.2 + (z.1 / ((k : ℝ) + 1)) • e))
      (ν.prod volume) := fun k => hbd.mono' ((hHm _).aestronglyMeasurable.mul
        (by fun_prop : Continuous fun z : ℝ × EuclideanSpace ℝ (Fin n) => g (z.2 + (z.1 / ((k : ℝ) + 1)) • e)).aestronglyMeasurable) (by
      filter_upwards [hae] with z hz
      rw [norm_mul]
      exact (mul_le_of_le_one_left (norm_nonneg _) (H_norm_le _ _)).trans (hshift _ _ _ hz (by
        linarith [(Nat.cast_nonneg k : (0 : ℝ) ≤ k)])))
  have hi2 : ∀ k : ℕ, Integrable (fun z : ℝ × EuclideanSpace ℝ (Fin n) => H c (((k : ℝ) + 1) * z.2 i + z.1) * g z.2) (ν.prod volume) := fun k =>
    hbd.mono' ((hHm _).aestronglyMeasurable.mul (by fun_prop : Continuous fun z : ℝ × EuclideanSpace ℝ (Fin n) => g z.2).aestronglyMeasurable) (by
      refine Eventually.of_forall fun z => ?_
      rw [norm_mul]
      refine (mul_le_of_le_one_left (norm_nonneg _) (H_norm_le _ _)).trans ?_
      by_cases hx : z.2 ∈ K
      · rw [indicator_of_mem hx]; exact hC _
      · rw [indicator_of_notMem hx]
        exact (norm_eq_zero.2 (image_eq_zero_of_notMem_tsupport fun h => hx (Metric.self_subset_cthickening _ h))).le)
  have hν1 : ν.real univ = 1 := by simp [ν]
  have e1 : ∀ k : ℕ, ∫ x, H c (((k : ℝ) + 1) * x i) * g x =
      ∫ z : ℝ × EuclideanSpace ℝ (Fin n), H c (((k : ℝ) + 1) * z.2 i + z.1) * g (z.2 + (z.1 / ((k : ℝ) + 1)) • e) ∂(ν.prod volume) := fun k => by
    have hk : ((k : ℝ) + 1) ≠ 0 := by positivity
    rw [integral_prod _ (hi1 k)]
    have : ∀ s : ℝ, ∫ x : EuclideanSpace ℝ (Fin n), H c (((k : ℝ) + 1) * x i + s) * g (x + (s / ((k : ℝ) + 1)) • e) =
        ∫ x : EuclideanSpace ℝ (Fin n), H c (((k : ℝ) + 1) * x i) * g x := fun s => by
      rw [← integral_add_right_eq_self (fun x : EuclideanSpace ℝ (Fin n) => H c (((k : ℝ) + 1) * x i) * g x) ((s / ((k : ℝ) + 1)) • e)]
      refine integral_congr_ae (Eventually.of_forall fun x => ?_)
      have h2 : ((k : ℝ) + 1) * (x + (s / ((k : ℝ) + 1)) • e) i = ((k : ℝ) + 1) * x i + s := by
        simp [e]; field_simp
      simp only [h2]
    simp only [this, integral_const, hν1, one_smul]
  have e2 : ∀ k : ℕ, c * ∫ x, g x = ∫ z : ℝ × EuclideanSpace ℝ (Fin n), H c (((k : ℝ) + 1) * z.2 i + z.1) * g z.2 ∂(ν.prod volume) := fun k => by
    rw [integral_prod_symm _ (hi2 k), ← integral_const_mul]
    refine integral_congr_ae (Eventually.of_forall fun x => ?_)
    change c * g x = ∫ s in Ioc (0 : ℝ) 1, H c (((k : ℝ) + 1) * x i + s) * g x
    rw [integral_mul_const, H_integral h0 h1]
  rw [tendsto_iff_norm_sub_tendsto_zero, ← tendsto_zero_iff_norm_tendsto_zero]
  have h3 : Tendsto (fun k : ℕ => ∫ z : ℝ × EuclideanSpace ℝ (Fin n), H c (((k : ℝ) + 1) * z.2 i + z.1) * g (z.2 + (z.1 / ((k : ℝ) + 1)) • e) -
      H c (((k : ℝ) + 1) * z.2 i + z.1) * g z.2 ∂(ν.prod volume)) atTop (𝓝 (∫ _, 0 ∂(ν.prod (volume : Measure (EuclideanSpace ℝ (Fin n)))))) := by
    refine tendsto_integral_of_dominated_convergence (fun z => K.indicator (fun _ => C) z.2 + K.indicator (fun _ => C) z.2)
      (fun k => ((hi1 k).sub (hi2 k)).aestronglyMeasurable) (hbd.add hbd) (fun k => ?_) (Eventually.of_forall fun z => ?_)
    · filter_upwards [hae] with z hz
      rw [← mul_sub, norm_mul]
      refine (mul_le_of_le_one_left (norm_nonneg _) (H_norm_le _ _)).trans ((norm_sub_le _ _).trans (add_le_add
        (hshift _ _ _ hz (by linarith [(Nat.cast_nonneg k : (0 : ℝ) ≤ k)])) ?_))
      by_cases hx : z.2 ∈ K
      · rw [indicator_of_mem hx]; exact hC _
      · rw [indicator_of_notMem hx]
        exact (norm_eq_zero.2 (image_eq_zero_of_notMem_tsupport fun h => hx (Metric.self_subset_cthickening _ h))).le
    · have h4 : Tendsto (fun k : ℕ => g (z.2 + (z.1 / ((k : ℝ) + 1)) • e) - g z.2) atTop (𝓝 0) := by
        have h5 : Tendsto (fun k : ℕ => z.1 / ((k : ℝ) + 1)) atTop (𝓝 0) := by
          simpa [div_eq_mul_inv] using (tendsto_one_div_add_atTop_nhds_zero_nat (𝕜 := ℝ)).const_mul z.1
        have h6 : Continuous fun r : ℝ => g (z.2 + r • e) - g z.2 := by fun_prop
        have h7 := (h6.tendsto 0).comp h5
        rw [zero_smul, add_zero, sub_self] at h7
        exact h7
      refine squeeze_zero_norm (fun k => ?_) (tendsto_zero_iff_norm_tendsto_zero.1 h4)
      rw [← mul_sub, norm_mul]
      exact mul_le_of_le_one_left (norm_nonneg _) (H_norm_le _ _)
  rw [integral_zero] at h3
  refine h3.congr fun k => ?_
  rw [integral_sub (hi1 k) (hi2 k), ← e1, ← e2]

lemma osc {c : ℝ} (h0 : 0 ≤ c) (h1 : c ≤ 1) (i : Fin n) {g : EuclideanSpace ℝ (Fin n) → ℝ} (hg : Integrable g) :
    Tendsto (fun k : ℕ => ∫ x, H c (((k : ℝ) + 1) * x i) * g x) atTop (𝓝 (c * ∫ x, g x)) := by
  refine Metric.tendsto_atTop.2 fun ε hε => ?_
  obtain ⟨g', hg'c, hgg', hg', hg'i⟩ := hg.exists_hasCompactSupport_integral_sub_le (show 0 < ε / 4 by positivity)
  obtain ⟨N, hN⟩ := Metric.tendsto_atTop.1 (osc_continuous h0 h1 i hg' hg'c) (ε / 2) (half_pos hε)
  refine ⟨N, fun k hk => ?_⟩
  have h2 := hN k hk
  have hHm : Measurable fun x : EuclideanSpace ℝ (Fin n) => H c (((k : ℝ) + 1) * x i) :=
    (H_measurable c).comp (by fun_prop : Continuous fun x : EuclideanSpace ℝ (Fin n) => ((k : ℝ) + 1) * x i).measurable
  have hi : ∀ {φ : EuclideanSpace ℝ (Fin n) → ℝ}, Integrable φ → Integrable fun x => H c (((k : ℝ) + 1) * x i) * φ x := fun hφ =>
    hφ.norm.mono' (hHm.aestronglyMeasurable.mul hφ.aestronglyMeasurable) (Eventually.of_forall fun x => by
      rw [norm_mul]; exact mul_le_of_le_one_left (norm_nonneg _) (H_norm_le _ _))
  have h3 : ‖(∫ x, H c (((k : ℝ) + 1) * x i) * g x) - ∫ x, H c (((k : ℝ) + 1) * x i) * g' x‖ ≤ ε / 4 := by
    rw [← integral_sub (hi hg) (hi hg'i)]
    refine (norm_integral_le_integral_norm _).trans ((integral_mono ((hi hg).sub (hi hg'i)).norm (hg.sub hg'i).norm
      fun x => ?_).trans hgg')
    change ‖H c (((k : ℝ) + 1) * x i) * g x - H c (((k : ℝ) + 1) * x i) * g' x‖ ≤ ‖g x - g' x‖
    rw [← mul_sub, norm_mul]; exact mul_le_of_le_one_left (norm_nonneg _) (H_norm_le _ _)
  have h4 : ‖c * (∫ x, g x) - c * ∫ x, g' x‖ ≤ ε / 4 := by
    rw [← mul_sub, ← integral_sub hg hg'i, norm_mul, Real.norm_of_nonneg h0]
    exact (mul_le_of_le_one_left (norm_nonneg _) h1).trans ((norm_integral_le_integral_norm _).trans hgg')
  rw [Real.dist_eq] at h2 ⊢
  rw [Real.norm_eq_abs] at h3 h4
  have h2 := abs_lt.1 h2
  have h3 := abs_le.1 h3
  have h4 := abs_le.1 h4
  exact abs_lt.2 ⟨by linarith [h2.1, h3.1, h4.2], by linarith [h2.2, h3.2, h4.1]⟩

end osc

/-! ## The theorem -/

variable {n : ℕ} {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

theorem convex_of_seqWeakLsc {Ω : Set (EuclideanSpace ℝ (Fin n))} (hn : 0 < n) (hΩ : MeasurableSet Ω)
    (hΩ0 : volume Ω ≠ 0) (hΩ1 : volume Ω ≠ ⊤) {f : E → EReal} {p : ℝ≥0∞}
    (h : SeqWeakLsc (volume.restrict Ω) p f) : Convex ℝ (epigraph f) := by
  set μ : Measure (EuclideanSpace ℝ (Fin n)) := volume.restrict Ω with hμ
  haveI : IsFiniteMeasure μ := ⟨by rw [hμ, Measure.restrict_apply_univ]; exact lt_top_iff_ne_top.2 hΩ1⟩
  have hμ0 : 0 < μ.real univ := by
    rw [measureReal_def, hμ, Measure.restrict_apply_univ]; exact ENNReal.toReal_pos hΩ0 hΩ1
  rintro ⟨G₁, r₁⟩ hG₁ ⟨G₂, r₂⟩ hG₂ c d hc hd hcd
  obtain rfl : d = 1 - c := by linarith
  have hG₁ : f G₁ ≤ r₁ := hG₁
  have hG₂ : f G₂ ≤ r₂ := hG₂
  have hc1 : c ≤ 1 := by linarith
  change f (c • G₁ + (1 - c) • G₂) ≤ ((c * r₁ + (1 - c) * r₂ : ℝ) : EReal)
  let i : Fin n := ⟨0, hn⟩
  let θ : ℕ → EuclideanSpace ℝ (Fin n) → ℝ := fun k x => H c (((k : ℝ) + 1) * x i)
  have hθm : ∀ k, Measurable (θ k) := fun k =>
    (H_measurable c).comp (by fun_prop : Continuous fun x : EuclideanSpace ℝ (Fin n) => ((k : ℝ) + 1) * x i).measurable
  have hθb : ∀ k x, ‖θ k x‖ ≤ 1 := fun k x => H_norm_le _ _
  have hosc : ∀ {g : EuclideanSpace ℝ (Fin n) → ℝ}, Integrable g μ →
      Tendsto (fun k => ∫ x, θ k x * g x ∂μ) atTop (𝓝 (c * ∫ x, g x ∂μ)) := fun {g} hg => by
    have h1 := osc hc hc1 i ((integrable_indicator_iff hΩ).2 hg)
    rw [integral_indicator hΩ] at h1
    refine h1.congr fun k => ?_
    rw [hμ, ← integral_indicator hΩ]
    refine integral_congr_ae (Eventually.of_forall fun x => ?_)
    by_cases hx : x ∈ Ω
    · simp only [indicator_of_mem hx]; rfl
    · simp only [indicator_of_notMem hx, mul_zero]
  have hθi : ∀ k {g : EuclideanSpace ℝ (Fin n) → ℝ}, Integrable g μ → Integrable (fun x => θ k x * g x) μ := fun k g hg =>
    hg.norm.mono' ((hθm k).aestronglyMeasurable.mul hg.aestronglyMeasurable) (Eventually.of_forall fun x => by
      rw [norm_mul]; exact mul_le_of_le_one_left (norm_nonneg _) (hθb k x))
  let u : ℕ → EuclideanSpace ℝ (Fin n) → E := fun k x => θ k x • G₁ + (1 - θ k x) • G₂
  have hval : ∀ k x, (θ k x = 1 ∧ u k x = G₁) ∨ (θ k x = 0 ∧ u k x = G₂) := fun k x => by
    have : θ k x = 1 ∨ θ k x = 0 := by
      change H _ _ = 1 ∨ H _ _ = 0
      unfold H; split_ifs <;> simp
    rcases this with h1 | h1
    · exact .inl ⟨h1, by simp [u, h1]⟩
    · exact .inr ⟨h1, by simp [u, h1]⟩
  have hup : ∀ k, MemLp (u k) p μ := fun k => by
    have hm : AEStronglyMeasurable (u k) μ :=
      ((hθm k).aestronglyMeasurable.smul aestronglyMeasurable_const).add
        ((measurable_const.sub (hθm k)).aestronglyMeasurable.smul aestronglyMeasurable_const)
    refine MemLp.of_bound hm (‖G₁‖ + ‖G₂‖) (Eventually.of_forall fun x => ?_)
    rcases hval k x with ⟨-, h1⟩ | ⟨-, h1⟩ <;> rw [h1]
    · linarith [norm_nonneg G₂]
    · linarith [norm_nonneg G₁]
  have hweak : WeakConv μ p u fun _ => c • G₁ + (1 - c) • G₂ := by
    intro q hq v hv
    have hq1 : 1 ≤ q := by
      have : q⁻¹ ≤ 1 := hq ▸ le_add_self
      exact ENNReal.inv_le_one.1 this
    have hvi : ∀ G : E, Integrable (fun x => ⟪v x, G⟫) μ := fun G => (integrable_of_conj hq1 hv).inner_const G
    have e1 : ∀ k, ∫ x, ⟪v x, u k x⟫ ∂μ = ∫ x, θ k x * ⟪v x, G₁ - G₂⟫ ∂μ + ∫ x, ⟪v x, G₂⟫ ∂μ := fun k => by
      rw [← integral_add (hθi k (hvi _)) (hvi _)]
      refine integral_congr_ae (Eventually.of_forall fun x => ?_)
      simp only [u, inner_add_right, inner_smul_right, inner_sub_right]; ring
    have e2 : ∫ x, ⟪v x, c • G₁ + (1 - c) • G₂⟫ ∂μ = c * ∫ x, ⟪v x, G₁ - G₂⟫ ∂μ + ∫ x, ⟪v x, G₂⟫ ∂μ := by
      rw [← integral_const_mul, ← integral_add ((hvi _).const_mul c) (hvi _)]
      refine integral_congr_ae (Eventually.of_forall fun x => ?_)
      simp only [inner_add_right, inner_smul_right, inner_sub_right]; ring
    rw [e2]; simp only [e1]
    exact (hosc (hvi _)).add_const _
  have h1 := h u _ hup (memLp_const _) hweak
  have h2 : ∀ k, eint μ (fun x => f (u k x)) ≤ ((∫ x, (θ k x * (r₁ - r₂) + r₂) ∂μ : ℝ) : EReal) := fun k => by
    rw [← eint_coe (g := fun x => θ k x * (r₁ - r₂) + r₂) ((hθi k (integrable_const _)).add (integrable_const _))]
    refine eint_mono fun x => ?_
    rcases hval k x with ⟨h3, h4⟩ | ⟨h3, h4⟩ <;> rw [h3, h4]
    · refine hG₁.trans (le_of_eq ?_); congr 1; ring
    · refine hG₂.trans (le_of_eq ?_); congr 1; ring
  have h3 : Tendsto (fun k => ((∫ x, (θ k x * (r₁ - r₂) + r₂) ∂μ : ℝ) : EReal)) atTop
      (𝓝 ((μ.real univ * (c * r₁ + (1 - c) * r₂) : ℝ) : EReal)) := by
    refine (continuous_coe_real_ereal.tendsto _).comp ?_
    simp only [fun k => integral_add (hθi k (integrable_const (r₁ - r₂))) (integrable_const r₂)]
    have h4 := (hosc (integrable_const (r₁ - r₂))).add_const (∫ _, r₂ ∂μ)
    convert h4 using 2
    simp only [integral_const, smul_eq_mul]; ring
  have h4 : eint μ (fun _ => f (c • G₁ + (1 - c) • G₂)) ≤ ((μ.real univ * (c * r₁ + (1 - c) * r₂) : ℝ) : EReal) := by
    refine h1.trans ((liminf_le_liminf (Eventually.of_forall h2)).trans (le_of_eq h3.liminf_eq))
  by_contra hcon
  obtain ⟨t, ht1, ht2⟩ := EReal.lt_iff_exists_real_btwn.1 (not_le.1 hcon)
  have h5 := (eint_mono (μ := μ) (h := fun _ => (t : EReal)) fun _ => ht2.le).trans h4
  rw [eint_coe (integrable_const t), integral_const, smul_eq_mul, EReal.coe_le_coe_iff] at h5
  exact absurd (le_of_mul_le_mul_left h5 hμ0) (not_le.2 (EReal.coe_lt_coe_iff.1 ht1))

/-- Q7820874, **Tonelli's theorem**: let `Ω ⊆ ℝⁿ`, `n ≥ 1`, be measurable with positive finite volume (for example a bounded
domain), and `f : ℝᵐ → [-∞, ∞]` continuous. Then `f` is convex if and only if the functional `F u = ∫_Ω f (u x) dx` is
sequentially weakly lower semicontinuous on `L^p(Ω; ℝᵐ)`, weakly-* for `p = ∞`. The equivalence holds for each exponent
`p ∈ [1, ∞]`, so that it is enough to have semicontinuity for one exponent, and then it holds for all of them. -/
theorem tonelli {Ω : Set (EuclideanSpace ℝ (Fin n))} (hn : 0 < n) (hΩ : MeasurableSet Ω) (hΩ0 : volume Ω ≠ 0)
    (hΩ1 : volume Ω ≠ ⊤) {f : E → EReal} (hf : Continuous f) {p : ℝ≥0∞} (hp : 1 ≤ p) :
    SeqWeakLsc (volume.restrict Ω) p f ↔ Convex ℝ (epigraph f) := by
  haveI : IsFiniteMeasure (volume.restrict Ω) := ⟨by rw [Measure.restrict_apply_univ]; exact lt_top_iff_ne_top.2 hΩ1⟩
  exact ⟨convex_of_seqWeakLsc hn hΩ hΩ0 hΩ1, fun h => seqWeakLsc_of_convex hf h hp⟩

end Thousand.TonelliLsc
