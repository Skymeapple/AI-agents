import Mathlib.Analysis.BoundedVariation
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.Analysis.Calculus.Rademacher
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.Normed.Group.Tannery
import Mathlib.MeasureTheory.Covering.DensityTheorem
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Topology.GDelta.Basic
import Mathlib.Topology.UrysohnsLemma

/-! # Zahorski's theorem -/

open Set Filter Topology MeasureTheory

namespace Thousand.Zahorski

/-- A `G_δσ` set: a countable union of `G_δ` sets. -/
def IsGδσ (s : Set ℝ) : Prop := ∃ t : ℕ → Set ℝ, (∀ n, IsGδ (t n)) ∧ s = ⋃ n, t n

/-- The set of points of non-differentiability. -/
def nondiff (f : ℝ → ℝ) : Set ℝ := {x | ¬ DifferentiableAt ℝ f x}

/-! ## Necessity -/

section Necessity

variable {f : ℝ → ℝ}

/-- The difference quotient. -/
noncomputable def quot (f : ℝ → ℝ) (x y : ℝ) : ℝ := (f y - f x) / (y - x)

lemma quot_eq (f : ℝ → ℝ) (x : ℝ) : quot f x = slope f x := by
  ext y; rw [slope_def_field, quot]

/-- The set of points with an unbounded difference quotient. -/
def steep (f : ℝ → ℝ) : Set ℝ := ⋂ n : ℕ, {x | ∃ y, |y - x| < 1 / (n + 1) ∧ n * |y - x| < |f y - f x|}

/-- The set of points at which the difference quotients get below `p` and above `q` arbitrarily close. -/
def osc (f : ℝ → ℝ) (p q : ℝ) : Set ℝ := ⋂ n : ℕ,
  {x | ∃ y, y ≠ x ∧ |y - x| < 1 / (n + 1) ∧ quot f x y < p} ∩ {x | ∃ y, y ≠ x ∧ |y - x| < 1 / (n + 1) ∧ q < quot f x y}

/-- The set of points with difference quotients bounded by `m` up to distance `1 / (m + 1)`. -/
def flat (f : ℝ → ℝ) (m : ℕ) : Set ℝ := {x | ∀ y, |y - x| < 1 / (m + 1) → |f y - f x| ≤ m * |y - x|}

lemma isGδ_steep (hf : Continuous f) : IsGδ (steep f) := by
  refine IsGδ.iInter fun n => IsOpen.isGδ ?_
  have : {x | ∃ y, |y - x| < 1 / ((n : ℝ) + 1) ∧ (n : ℝ) * |y - x| < |f y - f x|}
      = ⋃ y, {x | |y - x| < 1 / ((n : ℝ) + 1)} ∩ {x | (n : ℝ) * |y - x| < |f y - f x|} := by
    ext x; simp only [mem_iUnion]; rfl
  rw [this]
  exact isOpen_iUnion fun y => (isOpen_lt (by fun_prop) continuous_const).inter (isOpen_lt (by fun_prop) (by fun_prop))

lemma isGδ_osc (hf : Continuous f) (p q : ℝ) : IsGδ (osc f p q) := by
  have key : ∀ (r : ℝ) (I : Set ℝ), IsOpen I → IsOpen {x | ∃ y, y ≠ x ∧ |y - x| < r ∧ quot f x y ∈ I} := fun r I hI => by
    have : {x | ∃ y, y ≠ x ∧ |y - x| < r ∧ quot f x y ∈ I}
        = ⋃ y, ({y}ᶜ ∩ (fun x => quot f x y) ⁻¹' I) ∩ {x | |y - x| < r} := by
      ext x; simp only [mem_ofPred_eq, mem_iUnion, mem_inter_iff, mem_compl_iff, mem_singleton_iff, mem_preimage]
      exact exists_congr fun y => ⟨fun h => ⟨⟨Ne.symm h.1, h.2.2⟩, h.2.1⟩, fun h => ⟨Ne.symm h.1.1, h.2, h.1.2⟩⟩
    rw [this]
    refine isOpen_iUnion fun y => IsOpen.inter (ContinuousOn.isOpen_inter_preimage ?_ isOpen_compl_singleton hI)
      (isOpen_lt (by fun_prop) continuous_const)
    have h1 : Continuous fun x => f y - f x := by fun_prop
    have h2 : Continuous fun x => y - x := by fun_prop
    exact h1.continuousOn.div h2.continuousOn fun x hx => sub_ne_zero.2 fun h => hx h.symm
  exact IsGδ.iInter fun n => ((key _ _ isOpen_Iio).inter (key _ _ isOpen_Ioi)).isGδ

lemma isClosed_flat (hf : Continuous f) (m : ℕ) : IsClosed (flat f m) := by
  have : flat f m = ⋂ y, {x | |y - x| < 1 / ((m : ℝ) + 1)}ᶜ ∪ {x | |f y - f x| ≤ m * |y - x|} := by
    ext x; simp only [flat, mem_ofPred_eq, mem_iInter, mem_union, mem_compl_iff]
    exact forall_congr' fun y => imp_iff_not_or
  rw [this]
  exact isClosed_iInter fun y => (isOpen_lt (by fun_prop) continuous_const).isClosed_compl.union
    (isClosed_le (by fun_prop) (by fun_prop))

/-- A point between two differentiable functions that touch is a point of differentiability. -/
lemma differentiableAt_of_squeeze {l u : ℝ → ℝ} {x : ℝ} (hl : DifferentiableAt ℝ l x) (hu : DifferentiableAt ℝ u x)
    (h1 : ∀ᶠ y in 𝓝 x, l y ≤ f y) (h2 : ∀ᶠ y in 𝓝 x, f y ≤ u y) (hlx : l x = f x) (hux : u x = f x) :
    DifferentiableAt ℝ f x := by
  have h3 : IsLocalMin (fun y => u y - l y) x := by
    filter_upwards [h1, h2] with y h4 h5
    rw [hlx, hux, sub_self]; linarith
  have h4 : deriv u x = deriv l x := by
    have := IsLocalMin.hasDerivAt_eq_zero h3 (hu.hasDerivAt.sub hl.hasDerivAt); linarith
  have h5 := hl.hasDerivAt
  have h6 := hu.hasDerivAt
  rw [h4] at h6
  rw [hasDerivAt_iff_isLittleO, Asymptotics.isLittleO_iff] at h5 h6
  refine HasDerivAt.differentiableAt (f' := deriv l x) ?_
  rw [hasDerivAt_iff_isLittleO, Asymptotics.isLittleO_iff]
  intro c hc
  filter_upwards [h1, h2, h5 hc, h6 hc] with y k1 k2 k3 k4
  rw [Real.norm_eq_abs] at k3 k4 ⊢
  rw [hlx] at k3
  rw [hux] at k4
  exact abs_le.2 ⟨by linarith [(abs_le.1 k3).1], by linarith [(abs_le.1 k4).2]⟩

/-- The smallest `m`-Lipschitz majorant on an interval. -/
lemma exists_envelope (hf : Continuous f) (a b : ℝ) (m : ℕ) : ∃ u : ℝ → ℝ, LipschitzWith (m : NNReal) u ∧ (∀ y ∈ Icc a b, f y ≤ u y) ∧
    ∀ x ∈ Icc a b, (∀ y ∈ Icc a b, |f y - f x| ≤ m * |y - x|) → u x = f x := by
  rcases lt_or_ge b a with hab | hab
  · refine ⟨fun _ => 0, (LipschitzWith.const 0).weaken (Nat.cast_nonneg m), fun y hy => ?_, fun x hx => ?_⟩
    · linarith [hy.1, hy.2]
    · linarith [hx.1, hx.2]
  haveI : Nonempty (Icc a b) := ⟨⟨a, left_mem_Icc.2 hab⟩⟩
  obtain ⟨M, hM⟩ := (isCompact_Icc (a := a) (b := b)).exists_bound_of_continuousOn hf.continuousOn
  have hbdd : ∀ x : ℝ, BddAbove (range fun z : Icc a b => f z - m * |x - z|) := fun x => by
    refine ⟨M, ?_⟩
    rintro _ ⟨z, rfl⟩
    have h1 := (le_abs_self _).trans (hM z z.2)
    have h2 : 0 ≤ (m : ℝ) * |x - (z : ℝ)| := by positivity
    change f z - (m : ℝ) * |x - (z : ℝ)| ≤ M; linarith
  refine ⟨fun x => ⨆ z : Icc a b, f z - m * |x - z|, ?_, fun y hy => ?_, fun x hx h => le_antisymm (ciSup_le fun z => ?_) ?_⟩
  · refine LipschitzWith.of_le_add_mul _ fun x y => ?_
    refine ciSup_le fun z => ?_
    have h1 := le_ciSup (hbdd y) z
    have h2 : |y - z| ≤ |x - y| + |x - z| := by
      have := abs_add_le (y - x) (x - z); rw [sub_add_sub_cancel, abs_sub_comm y x] at this; exact this
    have h3 := mul_le_mul_of_nonneg_left h2 (Nat.cast_nonneg (α := ℝ) m)
    change f z - m * |y - z| ≤ _ at h1
    rw [Real.dist_eq]
    change f z - m * |x - z| ≤ _ + (m : ℝ) * |x - y|
    linarith
  · have := le_ciSup (hbdd y) ⟨y, hy⟩
    simpa using this
  · have := (le_abs_self _).trans (h z z.2)
    rw [abs_sub_comm x]; linarith
  · have := le_ciSup (hbdd x) ⟨x, hx⟩
    simpa using this

/-- A continuous function is differentiable at almost every point with bounded difference quotients. -/
lemma volume_flat (hf : Continuous f) (m : ℕ) : volume (nondiff f ∩ flat f m) = 0 := by
  have hr : (0 : ℝ) < 1 / (m + 1) := by positivity
  set r : ℝ := 1 / (m + 1) with hrdef
  have key : ∀ q : ℚ, ∀ᵐ x, x ∈ Ioo ((q : ℝ) - r / 3) (q + r / 3) → x ∈ flat f m → DifferentiableAt ℝ f x := fun q => by
    obtain ⟨u, hu, hu1, hu2⟩ := exists_envelope hf ((q : ℝ) - r / 3) (q + r / 3) m
    obtain ⟨l, hl, hl1, hl2⟩ := exists_envelope (f := fun y => -f y) hf.neg ((q : ℝ) - r / 3) (q + r / 3) m
    filter_upwards [hu.ae_differentiableAt_real, hl.ae_differentiableAt_real] with x h1 h2 hx hxm
    have hclose : ∀ y ∈ Icc ((q : ℝ) - r / 3) (q + r / 3), |f y - f x| ≤ m * |y - x| := fun y hy =>
      hxm y (abs_lt.2 ⟨by linarith [hy.1, hx.2], by linarith [hy.2, hx.1]⟩)
    have hI : Icc ((q : ℝ) - r / 3) (q + r / 3) ∈ 𝓝 x := Icc_mem_nhds hx.1 hx.2
    refine differentiableAt_of_squeeze h2.neg h1 ?_ ?_ ?_ (hu2 x (Ioo_subset_Icc_self hx) hclose)
    · filter_upwards [hI] with y hy
      have := hl1 y hy
      change -l y ≤ f y; linarith
    · filter_upwards [hI] with y hy using hu1 y hy
    · have := hl2 x (Ioo_subset_Icc_self hx) fun y hy => by
        have := hclose y hy
        rwa [← abs_neg, show -(f y - f x) = -f y - -f x by ring] at this
      change -l x = f x; rw [this, neg_neg]
  have h := ae_all_iff.2 key
  refine measure_mono_null (fun x hx => ?_) (ae_iff.1 h)
  intro hcon
  obtain ⟨q, hq1, hq2⟩ := exists_rat_btwn (show x - r / 3 < x + r / 3 by linarith)
  exact hx.1 (hcon q ⟨by linarith, by linarith⟩ hx.2)

lemma osc_subset {p q : ℝ} (hpq : p < q) : osc f p q ⊆ nondiff f := by
  intro x hx hd
  have h1 := hasDerivAt_iff_tendsto_slope.1 hd.hasDerivAt
  rw [← quot_eq] at h1
  have key : ∀ I : Set ℝ, (∀ n : ℕ, ∃ y, y ≠ x ∧ |y - x| < 1 / (n + 1) ∧ quot f x y ∈ I) → ∃ᶠ y in 𝓝[≠] x, quot f x y ∈ I := by
    intro I hI hev
    obtain ⟨δ, hδ, h2⟩ := Metric.mem_nhdsWithin_iff.1 hev
    obtain ⟨n, hn⟩ := exists_nat_one_div_lt hδ
    obtain ⟨y, hy1, hy2, hy3⟩ := hI n
    exact h2 ⟨by rw [Metric.mem_ball, Real.dist_eq]; linarith, hy1⟩ hy3
  have h2 : deriv f x ≤ p := by
    by_contra! h
    exact key (Iio p) (fun n => (mem_iInter.1 hx n).1) ((h1.eventually (lt_mem_nhds h)).mono fun y h3 h4 => lt_asymm h3 h4)
  have h3 : q ≤ deriv f x := by
    by_contra! h
    exact key (Ioi q) (fun n => (mem_iInter.1 hx n).2) ((h1.eventually (gt_mem_nhds h)).mono fun y h3 h4 => lt_asymm h3 h4)
  linarith

lemma steep_subset : steep f ⊆ nondiff f := by
  intro x hx hd
  obtain ⟨C, hC⟩ := hd.isBigO_sub.bound
  obtain ⟨δ, hδ, h2⟩ := Metric.eventually_nhds_iff.1 hC
  obtain ⟨n, hn⟩ := exists_nat_one_div_lt hδ
  obtain ⟨k, hk⟩ := exists_nat_ge C
  obtain ⟨y, hy1, hy2⟩ := mem_iInter.1 hx (max n k)
  have h3 : |y - x| < δ := by
    refine hy1.trans_le (le_trans ?_ hn.le)
    exact one_div_le_one_div_of_le (by positivity) (by exact_mod_cast Nat.succ_le_succ (le_max_left n k))
  have h4 := h2 (show dist y x < δ from h3)
  rw [Real.norm_eq_abs, Real.norm_eq_abs] at h4
  have h5 : C ≤ ((max n k : ℕ) : ℝ) := hk.trans (by exact_mod_cast le_max_right n k)
  have h6 := mul_le_mul_of_nonneg_right h5 (abs_nonneg (y - x))
  linarith

/-- The necessity of Zahorski's condition. -/
theorem necessity (hf : Continuous f) : ∃ A N : Set ℝ, IsGδ A ∧ IsGδσ N ∧ volume N = 0 ∧ nondiff f = A ∪ N := by
  classical
  let t : ℚ × ℚ × ℕ → Set ℝ := fun i => if (i.1 : ℝ) < i.2.1 then osc f i.1 i.2.1 ∩ flat f i.2.2 else ∅
  have ht : ∀ i, IsGδ (t i) ∧ t i ⊆ nondiff f ∧ volume (t i) = 0 := fun i => by
    simp only [t]
    split_ifs with h
    · exact ⟨(isGδ_osc hf _ _).inter (isClosed_flat hf _).isGδ, inter_subset_left.trans (osc_subset h),
        measure_mono_null (inter_subset_inter_left _ (osc_subset h)) (volume_flat hf _)⟩
    · exact ⟨isOpen_empty.isGδ, empty_subset _, measure_empty⟩
  obtain ⟨e, he⟩ := exists_surjective_nat (ℚ × ℚ × ℕ)
  refine ⟨steep f, ⋃ n, t (e n), isGδ_steep hf, ⟨_, fun n => (ht _).1, rfl⟩, measure_iUnion_null fun n => (ht _).2.2,
    Subset.antisymm (fun x hx => ?_) (union_subset steep_subset (iUnion_subset fun n => (ht _).2.1))⟩
  by_cases hs : x ∈ steep f
  · exact .inl hs
  right
  simp only [steep, mem_iInter, mem_ofPred_eq, not_forall, not_exists, not_and, not_lt] at hs
  obtain ⟨n, hn⟩ := hs
  have hxn : x ∈ flat f n := hn
  by_contra hcon
  apply hx
  have hbd : ∀ᶠ y in 𝓝[≠] x, |quot f x y| ≤ n := by
    filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (Metric.ball_mem_nhds x (by positivity : (0 : ℝ) < 1 / (n + 1)))]
      with y hy1 hy2
    have h1 : 0 < |y - x| := abs_pos.2 (sub_ne_zero.2 hy1)
    rw [quot, abs_div, div_le_iff₀ h1]
    exact hxn y hy2
  obtain ⟨c, hc⟩ := tendsto_of_no_upcrossings (f := 𝓝[≠] x) (u := quot f x) Rat.denseRange_cast (by
    rintro _ ⟨p, rfl⟩ _ ⟨q, rfl⟩ hpq ⟨h1, h2⟩
    have key : ∀ I : Set ℝ, (∃ᶠ y in 𝓝[≠] x, quot f x y ∈ I) → ∀ k : ℕ, ∃ y, y ≠ x ∧ |y - x| < 1 / (k + 1) ∧ quot f x y ∈ I :=
      fun I hI k => by
        obtain ⟨y, h3, h4, h5⟩ := (hI.and_eventually (Filter.Eventually.and (self_mem_nhdsWithin : ∀ᶠ y in 𝓝[≠] x, y ∈ ({x}ᶜ : Set ℝ))
          (mem_nhdsWithin_of_mem_nhds (Metric.ball_mem_nhds x (by positivity : (0 : ℝ) < 1 / (k + 1)))))).exists
        exact ⟨y, h4, h5, h3⟩
    obtain ⟨k, hk⟩ := he (p, q, n)
    refine hcon (mem_iUnion.2 ⟨k, ?_⟩)
    rw [hk]
    change x ∈ if (p : ℝ) < q then _ else _
    rw [if_pos hpq]
    exact ⟨mem_iInter.2 fun k => ⟨key (Iio p) h1 k, key (Ioi q) h2 k⟩, hxn⟩)
    ⟨n, hbd.mono fun y h => (abs_le.1 h).2⟩ ⟨-n, hbd.mono fun y h => (abs_le.1 h).1⟩
  rw [quot_eq] at hc
  exact (hasDerivAt_iff_tendsto_slope.2 hc).differentiableAt

end Necessity

/-! ## A continuous function that is steep exactly on a `G_δ` set -/

section Steep

/-- `x` and `z` lie in the same dyadic interval of length `2⁻ᵏ`. -/
def Same (k : ℕ) (x z : ℝ) : Prop := ⌊2 ^ k * z⌋ = ⌊2 ^ k * x⌋

lemma Same.symm {k : ℕ} {x z : ℝ} (h : Same k x z) : Same k z x := Eq.symm h

lemma Same.trans {k : ℕ} {x y z : ℝ} (h : Same k x y) (h' : Same k y z) : Same k x z := Eq.trans h' h

lemma Same.mono {k l : ℕ} (hkl : l ≤ k) {x z : ℝ} (h : Same k x z) : Same l x z := by
  have key : ∀ w : ℝ, ⌊2 ^ l * w⌋ = ⌊2 ^ k * w⌋ / ((2 ^ (k - l) : ℕ) : ℤ) := fun w => by
    rw [← Int.floor_div_natCast]
    congr 1
    have h2 : (2 : ℝ) ^ k = 2 ^ l * 2 ^ (k - l) := by rw [← pow_add, Nat.add_sub_cancel' hkl]
    rw [h2]; push_cast; field_simp
  unfold Same at h ⊢
  rw [key, key, h]

lemma Same.dist_lt {k : ℕ} {x z : ℝ} (h : Same k x z) : |z - x| < 1 / 2 ^ k := by
  have h1 := Int.abs_sub_lt_one_of_floor_eq_floor h
  rw [← mul_sub, abs_mul, abs_of_pos (by positivity)] at h1
  rw [lt_div_iff₀ (by positivity)]; linarith

open Classical in
/-- The distance to the complement of `U`, cut off at `1`. -/
noncomputable def depth (U : Set ℝ) (x : ℝ) : ℝ := if U = univ then 1 else min 1 (Metric.infDist x Uᶜ)

lemma depth_continuous (U : Set ℝ) : Continuous (depth U) := by
  unfold depth; split_ifs
  exacts [continuous_const, continuous_const.min (Metric.continuous_infDist_pt _)]

lemma depth_nonneg (U : Set ℝ) (x : ℝ) : 0 ≤ depth U x := by
  unfold depth; split_ifs
  exacts [zero_le_one, le_min zero_le_one Metric.infDist_nonneg]

lemma depth_le_one (U : Set ℝ) (x : ℝ) : depth U x ≤ 1 := by
  unfold depth; split_ifs
  exacts [le_rfl, min_le_left _ _]

lemma depth_le {U : Set ℝ} {x y : ℝ} (hx : x ∉ U) : depth U y ≤ |y - x| := by
  unfold depth
  rw [if_neg (show U ≠ univ by rintro rfl; exact hx trivial)]
  exact (min_le_right _ _).trans (Metric.infDist_le_dist_of_mem (show x ∈ Uᶜ from hx))

lemma depth_pos {U : Set ℝ} (hU : IsOpen U) {x : ℝ} (hx : x ∈ U) : 0 < depth U x := by
  unfold depth; split_ifs with hne
  · exact one_pos
  refine lt_min one_pos ?_
  have h1 : (Uᶜ).Nonempty := nonempty_compl.2 hne
  exact (hU.isClosed_compl.notMem_iff_infDist_pos h1).1 fun h => h hx

/-- The condition on a dyadic interval at stage `n`. -/
def Good (Λ δ : ℝ) (U : Set ℝ) (κ₀ : ℝ → ℕ) (k : ℕ) (x : ℝ) : Prop :=
  ∀ z, Same k x z → z ∈ U ∧ Λ / 2 ^ k ≤ δ * depth U z ^ 2 ∧ Λ / 2 ^ k ≤ δ / 2 ^ κ₀ z

lemma abs_sin_le (a : ℝ) : |Real.sin a| ≤ |a| := by
  simpa [Real.dist_eq] using Real.lipschitzWith_sin.dist_le_mul a 0

/-- The level of the largest good dyadic interval around `x`. -/
noncomputable def level (Λ δ : ℝ) (U : Set ℝ) (κ₀ : ℝ → ℕ) (x : ℝ) : ℕ := sInf {k | Good Λ δ U κ₀ k x}

/-- A level function is bounded near each point of `U`. -/
def LocBdd (U : Set ℝ) (κ : ℝ → ℕ) : Prop := ∀ x ∈ U, ∃ K, ∀ᶠ y in 𝓝 x, κ y ≤ K

variable {Λ δ : ℝ} {U : Set ℝ} {κ₀ : ℝ → ℕ}

lemma exists_good (hΛ : 0 < Λ) (hδ : 0 < δ) (hU : IsOpen U) (hκ : LocBdd U κ₀) {x : ℝ} (hx : x ∈ U) :
    ∃ k, ∀ᶠ y in 𝓝 x, Good Λ δ U κ₀ k y := by
  obtain ⟨K, hK⟩ := hκ x hx
  have hd := depth_pos hU hx
  have h1 : ∀ᶠ y in 𝓝 x, depth U x / 2 < depth U y := (depth_continuous U).continuousAt.eventually (lt_mem_nhds (by linarith))
  obtain ⟨r, hr, h2⟩ := Metric.eventually_nhds_iff.1 (hK.and (h1.and (hU.mem_nhds hx)))
  have h3 : Tendsto (fun k : ℕ => Λ / 2 ^ k) atTop (𝓝 0) := by
    have := (tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)).const_mul Λ
    rw [mul_zero] at this
    exact this.congr fun k => by rw [one_div, inv_pow, div_eq_mul_inv]
  have h4 : Tendsto (fun k : ℕ => (1 : ℝ) / 2 ^ k) atTop (𝓝 0) :=
    (tendsto_pow_atTop_nhds_zero_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)).congr fun k => by rw [one_div_pow]
  obtain ⟨k, k1, k2, k3⟩ := ((h3.eventually (gt_mem_nhds (show 0 < δ * (depth U x / 2) ^ 2 by positivity))).and
    ((h3.eventually (gt_mem_nhds (show 0 < δ / 2 ^ K by positivity))).and (h4.eventually (gt_mem_nhds (half_pos hr))))).exists
  refine ⟨k, ?_⟩
  filter_upwards [Metric.ball_mem_nhds x (half_pos hr)] with y hy z hz
  have h5 : dist z x < r := by
    have h6 := hz.dist_lt
    have h7 : |y - x| < r / 2 := hy
    have h8 := abs_add_le (z - y) (y - x)
    rw [sub_add_sub_cancel] at h8
    rw [Real.dist_eq]; linarith
  obtain ⟨m1, m2, m3⟩ := h2 h5
  refine ⟨m3, k1.le.trans ?_, k2.le.trans ?_⟩
  · gcongr
  · gcongr; norm_num

lemma level_good (hΛ : 0 < Λ) (hδ : 0 < δ) (hU : IsOpen U) (hκ : LocBdd U κ₀) {x : ℝ} (hx : x ∈ U) :
    Good Λ δ U κ₀ (level Λ δ U κ₀ x) x := by
  obtain ⟨k, hk⟩ := exists_good hΛ hδ hU hκ hx
  exact Nat.sInf_mem (s := {k | Good Λ δ U κ₀ k x}) ⟨k, hk.self_of_nhds⟩

lemma level_locBdd (hΛ : 0 < Λ) (hδ : 0 < δ) (hU : IsOpen U) (hκ : LocBdd U κ₀) :
    LocBdd U (level Λ δ U κ₀) := fun x hx => by
  obtain ⟨k, hk⟩ := exists_good hΛ hδ hU hκ hx
  exact ⟨k, hk.mono fun y hy => Nat.sInf_le hy⟩

/-- The level is constant on the chosen intervals. -/
lemma level_eq (hΛ : 0 < Λ) (hδ : 0 < δ) (hU : IsOpen U) (hκ : LocBdd U κ₀) {x z : ℝ} (hx : x ∈ U)
    (h : Same (level Λ δ U κ₀ x) x z) : level Λ δ U κ₀ z = level Λ δ U κ₀ x := by
  have h1 := level_good hΛ hδ hU hκ hx
  have h2 : Good Λ δ U κ₀ (level Λ δ U κ₀ x) z := fun w hw => h1 w (h.trans hw)
  have h3 : level Λ δ U κ₀ z ≤ level Λ δ U κ₀ x := Nat.sInf_le h2
  have h4 := level_good hΛ hδ hU hκ (h1 z h).1
  have h5 := (h.mono h3).symm
  exact le_antisymm h3 (Nat.sInf_le (fun w hw => h4 w (h5.trans hw) : Good Λ δ U κ₀ _ x))

open Classical in
/-- The wave on the chosen intervals. -/
noncomputable def wave (Λ : ℝ) (U : Set ℝ) (κ : ℝ → ℕ) (x : ℝ) : ℝ :=
  if x ∈ U then Λ / 2 ^ κ x * Real.sin (Real.pi * (2 ^ κ x * x)) ^ 2 else 0

lemma sin_sq_int (a : ℝ) (j : ℤ) : Real.sin (Real.pi * a) ^ 2 = Real.sin (Real.pi * (a - j)) ^ 2 := by
  rw [mul_sub, mul_comm Real.pi (j : ℝ), Real.sin_sub_int_mul_pi, mul_pow]
  have h : (((-1 : ℝ) ^ j) ^ 2) = 1 := by
    rw [← zpow_natCast, ← zpow_mul, mul_comm, zpow_mul]; simp
  rw [h, one_mul]

/-- If `y` is not in the same interval as `x`, then `2ᵏ y` is close to an integer. -/
lemma exists_int {k : ℕ} {x y : ℝ} (h : ¬ Same k y x) : ∃ j : ℤ, |2 ^ k * y - j| ≤ 2 ^ k * |y - x| := by
  have h2 : (0 : ℝ) < 2 ^ k := by positivity
  rcases lt_or_gt_of_ne h with h1 | h1
  · refine ⟨⌊2 ^ k * y⌋, ?_⟩
    have h3 : 2 ^ k * x < ⌊2 ^ k * y⌋ := Int.floor_lt.1 h1
    rw [← abs_of_pos h2, ← abs_mul, abs_of_pos h2, mul_sub]
    exact abs_le_abs_of_nonneg (sub_nonneg.2 (Int.floor_le _)) (by linarith)
  · refine ⟨⌊2 ^ k * x⌋, ?_⟩
    have h3 : 2 ^ k * y < ⌊2 ^ k * x⌋ := Int.floor_lt.1 h1
    have h4 := Int.floor_le (2 ^ k * x)
    rw [abs_of_neg (by linarith), ← abs_of_pos h2, ← abs_mul, abs_of_pos h2, mul_sub, abs_of_neg (by linarith)]
    linarith

lemma wave_nonneg (hΛ : 0 < Λ) (κ : ℝ → ℕ) (x : ℝ) : 0 ≤ wave Λ U κ x := by
  unfold wave; split_ifs <;> positivity

lemma wave_le (hΛ : 0 < Λ) (κ : ℝ → ℕ) (x : ℝ) : wave Λ U κ x ≤ Λ / 2 ^ κ x := by
  unfold wave
  split_ifs
  · exact mul_le_of_le_one_right (by positivity) (Real.sin_sq_le_one _)
  · positivity

/-- The values near the end of an interval. -/
lemma wave_le_of_not_same (hΛ : 0 < Λ) (κ : ℝ → ℕ) {x y : ℝ} (h : ¬ Same (κ y) y x) :
    wave Λ U κ y ≤ Λ * Real.pi * |y - x| ∧ wave Λ U κ y ≤ Λ * Real.pi ^ 2 * 2 ^ κ y * |y - x| ^ 2 := by
  have hpi := Real.pi_pos
  unfold wave
  split_ifs
  swap
  · constructor <;> positivity
  obtain ⟨j, hj⟩ := exists_int h
  rw [sin_sq_int _ j]
  set a := Real.sin (Real.pi * (2 ^ κ y * y - j))
  have h1 : |a| ≤ Real.pi * (2 ^ κ y * |y - x|) := by
    refine (abs_sin_le _).trans ?_
    rw [abs_mul, abs_of_pos hpi]; gcongr
  have h2 : |a| ≤ 1 := Real.abs_sin_le_one _
  have h3 : (0 : ℝ) < 2 ^ κ y := by positivity
  rw [← sq_abs a]
  constructor
  · calc Λ / 2 ^ κ y * |a| ^ 2 ≤ Λ / 2 ^ κ y * (Real.pi * (2 ^ κ y * |y - x|)) := by
          gcongr
          calc |a| ^ 2 = |a| * |a| := sq _
            _ ≤ 1 * (Real.pi * (2 ^ κ y * |y - x|)) := by gcongr
            _ = _ := one_mul _
      _ = _ := by field_simp
  · calc Λ / 2 ^ κ y * |a| ^ 2 ≤ Λ / 2 ^ κ y * (Real.pi * (2 ^ κ y * |y - x|)) ^ 2 := by gcongr
      _ = _ := by field_simp

/-- `κ` is constant on its intervals, which are contained in `U`. -/
def Coherent (U : Set ℝ) (κ : ℝ → ℕ) : Prop := ∀ x ∈ U, ∀ z, Same (κ x) x z → z ∈ U ∧ κ z = κ x

lemma wave_lipschitz (hΛ : 0 < Λ) {κ : ℝ → ℕ} (hκ : Coherent U κ) (x y : ℝ) :
    |wave Λ U κ y - wave Λ U κ x| ≤ 2 * Λ * Real.pi * |y - x| := by
  have hpi := Real.pi_pos
  by_cases h : x ∈ U ∧ Same (κ x) x y
  · obtain ⟨hx, h⟩ := h
    obtain ⟨hy, hk⟩ := hκ x hx y h
    unfold wave
    rw [if_pos hx, if_pos hy, hk, ← mul_sub, abs_mul, abs_of_pos (by positivity)]
    set a := Real.pi * (2 ^ κ x * y)
    set b := Real.pi * (2 ^ κ x * x)
    have h1 : |Real.sin a ^ 2 - Real.sin b ^ 2| ≤ 2 * |a - b| := by
      rw [sq_sub_sq, abs_mul]
      have h2 : |Real.sin a + Real.sin b| ≤ 2 := (abs_add_le _ _).trans (by linarith [Real.abs_sin_le_one a, Real.abs_sin_le_one b])
      have h3 : |Real.sin a - Real.sin b| ≤ |a - b| := by simpa [Real.dist_eq] using Real.lipschitzWith_sin.dist_le_mul a b
      gcongr
    have h4 : |a - b| = Real.pi * 2 ^ κ x * |y - x| := by
      rw [show a - b = Real.pi * 2 ^ κ x * (y - x) by simp only [a, b]; ring, abs_mul,
        abs_of_pos (show (0 : ℝ) < Real.pi * 2 ^ κ x by positivity)]
    calc Λ / 2 ^ κ x * |Real.sin a ^ 2 - Real.sin b ^ 2| ≤ Λ / 2 ^ κ x * (2 * (Real.pi * 2 ^ κ x * |y - x|)) := by
          rw [← h4]; gcongr
      _ = _ := by field_simp
  · have h1 : wave Λ U κ x ≤ 2 * Λ * Real.pi * |y - x| := by
      by_cases hx : x ∈ U
      · refine (wave_le_of_not_same hΛ κ fun h' => h ⟨hx, h'⟩).1.trans ?_
        rw [abs_sub_comm x y]
        have : 0 ≤ Λ * Real.pi * |y - x| := by positivity
        linarith
      · unfold wave; rw [if_neg hx]; positivity
    have h2 : wave Λ U κ y ≤ 2 * Λ * Real.pi * |y - x| := by
      by_cases hy : y ∈ U
      · refine (wave_le_of_not_same hΛ κ (x := x) fun h' => h ?_).1.trans ?_
        · obtain ⟨hx, hk⟩ := hκ y hy x h'
          exact ⟨hx, by rw [hk]; exact h'.symm⟩
        · have : 0 ≤ Λ * Real.pi * |y - x| := by positivity
          linarith
      · unfold wave; rw [if_neg hy]; positivity
    exact abs_sub_le_iff.2 ⟨by linarith [wave_nonneg (U := U) hΛ κ x], by linarith [wave_nonneg (U := U) hΛ κ y]⟩

/-- A function that vanishes to second order has derivative zero. -/
lemma hasDerivAt_zero_of_sq {h : ℝ → ℝ} {x C : ℝ} (h0 : h x = 0) (hC : ∀ᶠ y in 𝓝 x, |h y| ≤ C * |y - x| ^ 2) :
    HasDerivAt h 0 x := by
  rw [hasDerivAt_iff_isLittleO, h0]
  have h1 : (fun y => |y - x| ^ 2) =o[𝓝 x] fun y => y - x := by
    have h2 := Asymptotics.isLittleO_pow_sub_sub x (show 1 < 2 by norm_num)
    exact (Asymptotics.isLittleO_norm_left.1 (by simpa using h2.norm_left)).congr_left fun y => rfl
  refine (Asymptotics.IsBigO.of_bound C ?_).trans_isLittleO h1
  filter_upwards [hC] with y hy
  simpa using hy

lemma wave_differentiableAt (hΛ : 0 < Λ) {κ : ℝ → ℕ} (hκ : Coherent U κ) (hb : LocBdd U κ) {x : ℝ} (hx : x ∈ U) :
    DifferentiableAt ℝ (wave Λ U κ) x := by
  have hpi := Real.pi_pos
  have h2 : (0 : ℝ) < 2 ^ κ x := by positivity
  -- the formula on the interval of `x`
  let w : ℝ → ℝ := fun y => Λ / 2 ^ κ x * Real.sin (Real.pi * (2 ^ κ x * y)) ^ 2
  have hw : ∀ y, Same (κ x) x y → wave Λ U κ y = w y := fun y hy => by
    obtain ⟨h3, h4⟩ := hκ x hx y hy
    unfold wave; rw [if_pos h3, h4]
  have hwd : DifferentiableAt ℝ w x := by fun_prop
  by_cases hint : (⌊2 ^ κ x * x⌋ : ℝ) < 2 ^ κ x * x
  · refine hwd.congr_of_eventuallyEq ?_
    have h5 : ∀ᶠ y in 𝓝 x, 2 ^ κ x * y ∈ Ioo (⌊2 ^ κ x * x⌋ : ℝ) (⌊2 ^ κ x * x⌋ + 1) :=
      (by fun_prop : Continuous fun y : ℝ => 2 ^ κ x * y).continuousAt.eventually (Ioo_mem_nhds hint (Int.lt_floor_add_one _))
    filter_upwards [h5] with y hy
    exact hw y (Int.floor_eq_iff.2 ⟨hy.1.le, hy.2⟩)
  · have hx0 : 2 ^ κ x * x = ⌊2 ^ κ x * x⌋ := le_antisymm (not_lt.1 hint) (Int.floor_le _)
    have hwx : wave Λ U κ x = 0 := by
      rw [hw x rfl]
      change Λ / 2 ^ κ x * Real.sin (Real.pi * (2 ^ κ x * x)) ^ 2 = 0
      rw [sin_sq_int _ ⌊2 ^ κ x * x⌋, ← hx0]; simp
    obtain ⟨K, hK⟩ := hb x hx
    have hcoh : ∀ y, Λ * Real.pi ^ 2 * 2 ^ κ x * |y - x| ^ 2 ≤ Λ * Real.pi ^ 2 * 2 ^ (max K (κ x)) * |y - x| ^ 2 := fun y => by
      gcongr
      · norm_num
      · exact le_max_right _ _
    refine (hasDerivAt_zero_of_sq (C := Λ * Real.pi ^ 2 * 2 ^ (max K (κ x))) hwx ?_).differentiableAt
    filter_upwards [hK] with y hy
    rw [abs_of_nonneg (wave_nonneg hΛ κ y)]
    by_cases hs : Same (κ x) x y
    · rw [hw y hs]
      refine le_trans ?_ (hcoh y)
      change Λ / 2 ^ κ x * Real.sin (Real.pi * (2 ^ κ x * y)) ^ 2 ≤ _
      rw [sin_sq_int _ ⌊2 ^ κ x * x⌋, ← hx0, ← mul_sub, ← sq_abs (Real.sin _)]
      have h6 : |Real.sin (Real.pi * (2 ^ κ x * (y - x)))| ≤ Real.pi * (2 ^ κ x * |y - x|) := by
        refine (abs_sin_le _).trans (le_of_eq ?_)
        rw [abs_mul, abs_mul, abs_of_pos hpi, abs_of_pos h2]
      calc Λ / 2 ^ κ x * |Real.sin (Real.pi * (2 ^ κ x * (y - x)))| ^ 2 ≤ Λ / 2 ^ κ x * (Real.pi * (2 ^ κ x * |y - x|)) ^ 2 := by gcongr
        _ = _ := by field_simp
    · by_cases hyU : y ∈ U
      · refine (wave_le_of_not_same hΛ κ (x := x) fun h' => hs ?_).2.trans ?_
        · rw [← (hκ y hyU x h').2] at h'; exact h'.symm
        · gcongr
          · norm_num
          · exact hy.trans (le_max_left _ _)
      · unfold wave; rw [if_neg hyU]; positivity

/-- The factors `Λₙ`. -/
noncomputable def lam (n : ℕ) : ℝ := 100 * 20 ^ n

/-- The levels of all stages. -/
noncomputable def lev (U : ℕ → Set ℝ) : ℕ → ℝ → ℕ
  | 0 => level (lam 0) 1 (U 0) fun _ => 0
  | n + 1 => level (lam (n + 1)) (1 / 2 ^ (n + 1)) (U (n + 1)) (lev U n)

lemma lam_pos (n : ℕ) : 0 < lam n := by unfold lam; positivity

lemma lev_props {U : ℕ → Set ℝ} (hU : ∀ n, IsOpen (U n)) (hanti : Antitone U) (n : ℕ) :
    LocBdd (U n) (lev U n) ∧ Coherent (U n) (lev U n) ∧
      (∀ x ∈ U n, lam n / 2 ^ lev U n x ≤ 1 / 2 ^ n * depth (U n) x ^ 2) := by
  have hgen : ∀ {Λ δ : ℝ} {V : Set ℝ} {κ₀ : ℝ → ℕ}, 0 < Λ → 0 < δ → IsOpen V → LocBdd V κ₀ →
      LocBdd V (level Λ δ V κ₀) ∧ Coherent V (level Λ δ V κ₀) ∧ ∀ x ∈ V, Λ / 2 ^ level Λ δ V κ₀ x ≤ δ * depth V x ^ 2 :=
    fun hΛ hδ hV hκ => ⟨level_locBdd hΛ hδ hV hκ,
      fun x hx z hz => ⟨(level_good hΛ hδ hV hκ hx z hz).1, level_eq hΛ hδ hV hκ hx hz⟩,
      fun x hx => (level_good hΛ hδ hV hκ hx x rfl).2.1⟩
  cases n with
  | zero =>
    have := hgen (lam_pos 0) one_pos (hU 0) (κ₀ := fun _ => 0) fun x _ => ⟨0, Eventually.of_forall fun _ => le_rfl⟩
    simpa [lev] using this
  | succ n =>
    exact hgen (lam_pos _) (by positivity) (hU _) fun x hx => (lev_props hU hanti n).1 x (hanti (Nat.le_succ n) hx)

lemma lev_succ {U : ℕ → Set ℝ} (hU : ∀ n, IsOpen (U n)) (hanti : Antitone U) (n : ℕ) {x : ℝ} (hx : x ∈ U (n + 1)) :
    lam (n + 1) / 2 ^ lev U (n + 1) x ≤ 1 / 2 ^ (n + 1) / 2 ^ lev U n x :=
  (level_good (lam_pos _) (by positivity) (hU _) (fun x hx => (lev_props hU hanti n).1 x (hanti (Nat.le_succ n) hx)) hx x rfl).2.2

lemma one_le_lam (n : ℕ) : 1 ≤ lam n := by
  unfold lam
  have : (1 : ℝ) ≤ 20 ^ n := one_le_pow₀ (by norm_num)
  linarith

/-- Later waves are small compared with the length of the earlier intervals. -/
lemma lev_later {U : ℕ → Set ℝ} (hU : ∀ n, IsOpen (U n)) (hanti : Antitone U) (n k : ℕ) {x : ℝ} (hx : x ∈ U (n + k + 1)) :
    lam (n + k + 1) / 2 ^ lev U (n + k + 1) x ≤ 1 / 2 ^ (k + 1) / 2 ^ lev U n x := by
  induction k with
  | zero =>
    refine (lev_succ hU hanti n hx).trans ?_
    gcongr <;> first | norm_num | omega
  | succ k ih =>
    have hx' : x ∈ U (n + k + 1) := hanti (by omega) hx
    have h1 := ih hx'
    have h2 : (1 : ℝ) / 2 ^ lev U (n + k + 1) x ≤ lam (n + k + 1) / 2 ^ lev U (n + k + 1) x := by
      gcongr; exact one_le_lam _
    have h3 := lev_succ hU hanti (n + k + 1) hx
    refine h3.trans ?_
    calc (1 : ℝ) / 2 ^ (n + k + 1 + 1) / 2 ^ lev U (n + k + 1) x = 1 / 2 ^ (n + k + 1 + 1) * (1 / 2 ^ lev U (n + k + 1) x) := by ring
      _ ≤ 1 / 2 * (1 / 2 ^ (k + 1) / 2 ^ lev U n x) := by
          refine mul_le_mul ?_ (h2.trans h1) (by positivity) (by norm_num)
          refine one_div_le_one_div_of_le (by norm_num) ?_
          calc (2 : ℝ) = 2 ^ 1 := (pow_one _).symm
            _ ≤ _ := pow_le_pow_right₀ (by norm_num) (by omega)
      _ = _ := by rw [pow_succ (2 : ℝ) (k + 1)]; field_simp

set_option maxHeartbeats 1000000 in
/-- For a `G_δ` set `G` there is a continuous function that is differentiable outside `G` and has unbounded difference
quotients at each point of `G`. -/
lemma exists_steep {G : Set ℝ} (hG : IsGδ G) : ∃ f : ℝ → ℝ, Continuous f ∧ (∀ x ∉ G, DifferentiableAt ℝ f x) ∧
    ∀ x ∈ G, ∀ n : ℕ, ∃ y, y ≠ x ∧ |y - x| ≤ 1 / 2 ^ n ∧ n * |y - x| ≤ |f y - f x| := by
  obtain ⟨V, hV, hGV⟩ := isGδ_iff_eq_iInter_nat.1 hG
  let U : ℕ → Set ℝ := fun n => ⋂ k ∈ Finset.range (n + 1), V k
  have hU : ∀ n, IsOpen (U n) := fun n => isOpen_biInter_finset fun k _ => hV k
  have hanti : Antitone U := fun m n hmn x hx => by
    simp only [U, mem_iInter, Finset.mem_range] at hx ⊢
    exact fun k hk => hx k (by omega)
  have hGU : ∀ x, x ∈ G ↔ ∀ n, x ∈ U n := fun x => by
    rw [hGV]; simp only [U, mem_iInter, Finset.mem_range]
    exact ⟨fun h n k _ => h k, fun h n => h n n (by omega)⟩
  let φ : ℕ → ℝ → ℝ := fun n => wave (lam n) (U n) (lev U n)
  have hφ0 : ∀ n x, 0 ≤ φ n x := fun n x => wave_nonneg (lam_pos n) _ x
  have hφd : ∀ n x, φ n x ≤ 1 / 2 ^ n * depth (U n) x ^ 2 := fun n x => by
    by_cases hx : x ∈ U n
    · exact (wave_le (lam_pos n) _ x).trans ((lev_props hU hanti n).2.2 x hx)
    · change wave _ _ _ _ ≤ _
      unfold wave; rw [if_neg hx]; positivity
  have hφ1 : ∀ n x, φ n x ≤ 1 / 2 ^ n := fun n x => (hφd n x).trans
    (mul_le_of_le_one_right (by positivity) (pow_le_one₀ (depth_nonneg _ _) (depth_le_one _ _)))
  have hφ2 : ∀ n x y, x ∉ U n → φ n y ≤ 1 / 2 ^ n * |y - x| ^ 2 := fun n x y hx => (hφd n y).trans (by
    gcongr
    exacts [depth_nonneg _ _, depth_le hx])
  have hgeo : Summable fun n : ℕ => (1 : ℝ) / 2 ^ n := by
    simpa only [one_div, inv_pow] using summable_geometric_of_lt_one (r := (2 : ℝ)⁻¹) (by norm_num) (by norm_num)
  have hlip : ∀ n x y, |φ n y - φ n x| ≤ 2 * lam n * Real.pi * |y - x| := fun n x y =>
    wave_lipschitz (lam_pos n) (lev_props hU hanti n).2.1 x y
  have hφc : ∀ n, Continuous (φ n) := fun n =>
    (LipschitzWith.of_dist_le_mul (K := (2 * lam n * Real.pi).toNNReal) fun x y => by
      rw [Real.coe_toNNReal _ (by have := lam_pos n; positivity), Real.dist_eq, Real.dist_eq]
      exact hlip n y x).continuous
  have hsum : ∀ x, Summable fun n => φ n x := fun x => Summable.of_nonneg_of_le (hφ0 · x) (hφ1 · x) hgeo
  have hφdiff : ∀ n x, DifferentiableAt ℝ (φ n) x := fun n x => by
    by_cases hx : x ∈ U n
    · exact wave_differentiableAt (lam_pos n) (lev_props hU hanti n).2.1 (lev_props hU hanti n).1 hx
    · refine (hasDerivAt_zero_of_sq (C := 1 / 2 ^ n) ?_ (Eventually.of_forall fun y => ?_)).differentiableAt
      · change wave _ _ _ _ = 0; unfold wave; rw [if_neg hx]
      · rw [abs_of_nonneg (hφ0 n y)]; exact hφ2 n x y hx
  refine ⟨fun x => ∑' n, φ n x, continuous_tsum hφc hgeo fun n x => by rw [Real.norm_eq_abs, abs_of_nonneg (hφ0 n x)]; exact hφ1 n x,
    fun x hx => ?_, fun x hx n => ?_⟩
  · rw [hGU] at hx; push Not at hx
    obtain ⟨N, hN⟩ := hx
    have hsplit : (fun x => ∑' n, φ n x) = fun x => ∑ n ∈ Finset.range N, φ n x + ∑' n, φ (n + N) x := by
      ext y; exact ((hsum y).sum_add_tsum_nat_add N).symm
    rw [hsplit]
    refine (DifferentiableAt.fun_sum fun n _ => hφdiff n x).add ?_
    have hgeo' : Summable fun n : ℕ => (1 : ℝ) / 2 ^ (n + N) := (summable_nat_add_iff N).2 hgeo
    have hb : ∀ y, ∑' n, φ (n + N) y ≤ (∑' n : ℕ, (1 : ℝ) / 2 ^ (n + N)) * |y - x| ^ 2 := fun y => by
      rw [← tsum_mul_right]
      exact Summable.tsum_le_tsum (fun n => hφ2 (n + N) x y fun h => hN (hanti (by omega) h)) ((summable_nat_add_iff N).2 (hsum y))
        (hgeo'.mul_right _)
    have h0 : ∀ y, 0 ≤ ∑' n, φ (n + N) y := fun y => tsum_nonneg fun n => hφ0 _ _
    refine (hasDerivAt_zero_of_sq (C := ∑' n : ℕ, (1 : ℝ) / 2 ^ (n + N)) ?_ (Eventually.of_forall fun y => ?_)).differentiableAt
    · have := hb x
      rw [sub_self, abs_zero] at this
      exact le_antisymm (by simpa using this) (h0 x)
    · rw [abs_of_nonneg (h0 y)]; exact hb y
  · have hxU := (hGU x).1 hx
    obtain ⟨-, hcoh, hsize⟩ := lev_props hU hanti n
    set k := lev U n x with hk
    have h2k : (0 : ℝ) < 2 ^ k := by positivity
    have hΛ := lam_pos n
    -- a point in the interval of `x` with a large difference
    obtain ⟨y, hy, hyd⟩ : ∃ y, Same k x y ∧ lam n / 2 ^ k / 2 ≤ |φ n y - φ n x| := by
      have hval : ∀ y, Same k x y → φ n y = lam n / 2 ^ k * Real.sin (Real.pi * (2 ^ k * y)) ^ 2 := fun y hy => by
        obtain ⟨h3, h4⟩ := hcoh x (hxU n) y hy
        change wave _ _ _ _ = _
        unfold wave; rw [if_pos h3, h4]
      let y₀ : ℝ := ⌊2 ^ k * x⌋ / 2 ^ k
      let y₁ : ℝ := (⌊2 ^ k * x⌋ + 1 / 2) / 2 ^ k
      have e0 : 2 ^ k * y₀ = ⌊2 ^ k * x⌋ := mul_div_cancel₀ _ h2k.ne'
      have e1 : 2 ^ k * y₁ = ⌊2 ^ k * x⌋ + 1 / 2 := mul_div_cancel₀ _ h2k.ne'
      have s0 : Same k x y₀ := by unfold Same; rw [e0, Int.floor_intCast]
      have s1 : Same k x y₁ := by
        unfold Same; rw [e1, Int.floor_eq_iff]; constructor <;> linarith
      have v0 : φ n y₀ = 0 := by rw [hval _ s0, e0, sin_sq_int _ ⌊2 ^ k * x⌋]; simp
      have v1 : φ n y₁ = lam n / 2 ^ k := by
        rw [hval _ s1, e1, sin_sq_int _ ⌊2 ^ k * x⌋, add_sub_cancel_left, mul_one_div, Real.sin_pi_div_two]; simp
      rcases le_total (lam n / 2 ^ k / 2) (φ n x) with h | h
      · exact ⟨y₀, s0, by rw [v0, zero_sub, abs_neg, abs_of_nonneg (hφ0 n x)]; exact h⟩
      · exact ⟨y₁, s1, by rw [v1]; exact le_trans (by linarith) (le_abs_self _)⟩
    have hdist := hy.dist_lt
    have hlev : lev U n y = k := (hcoh x (hxU n) y hy).2
    have hne : y ≠ x := fun h => by
      rw [h, sub_self, abs_zero] at hyd
      have : 0 < lam n / 2 ^ k / 2 := by positivity
      linarith
    have hsmall : (1 : ℝ) / 2 ^ k ≤ 1 / 2 ^ n := by
      refine le_trans ?_ ((hsize x (hxU n)).trans (mul_le_of_le_one_right (by positivity) (pow_le_one₀ (depth_nonneg _ _) (depth_le_one _ _))))
      gcongr; exact one_le_lam n
    refine ⟨y, hne, hdist.le.trans hsmall, ?_⟩
    -- the earlier waves
    have hearly : |∑ j ∈ Finset.range n, φ j y - ∑ j ∈ Finset.range n, φ j x| ≤ 43 * 20 ^ n * (1 / 2 ^ k) := by
      rw [← Finset.sum_sub_distrib]
      refine (Finset.abs_sum_le_sum_abs _ _).trans ?_
      have h1 : ∀ j ∈ Finset.range n, |φ j y - φ j x| ≤ 800 * 20 ^ j * (1 / 2 ^ k) := fun j _ => by
        refine (hlip j x y).trans ?_
        have h2 : Real.pi ≤ 4 := Real.pi_le_four
        unfold lam
        calc 2 * (100 * 20 ^ j) * Real.pi * |y - x| ≤ 2 * (100 * 20 ^ j) * 4 * (1 / 2 ^ k) := by gcongr
          _ = _ := by ring
      refine (Finset.sum_le_sum h1).trans ?_
      rw [← Finset.sum_mul, ← Finset.mul_sum, geom_sum_eq (by norm_num)]
      refine mul_le_mul_of_nonneg_right ?_ (by positivity)
      have : (0 : ℝ) < 20 ^ n := by positivity
      linarith
    -- the later waves
    have hlate : ∀ z, lev U n z = k → 0 ≤ ∑' j, φ (j + (n + 1)) z ∧ ∑' j, φ (j + (n + 1)) z ≤ 1 / 2 ^ k := fun z hz => by
      refine ⟨tsum_nonneg fun j => hφ0 _ _, ?_⟩
      have hg : HasSum (fun j : ℕ => (1 : ℝ) / 2 ^ (j + 1) * (1 / 2 ^ k)) (1 * (1 / 2 ^ k)) := by
        refine HasSum.mul_right _ ?_
        have := (hasSum_geometric_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)).mul_left (1 / 2)
        convert! this using 1
        · ext j; rw [pow_succ, one_div_pow]; ring
        · norm_num
      refine le_trans (Summable.tsum_le_tsum (fun j => ?_) ((summable_nat_add_iff (n + 1)).2 (hsum z)) hg.summable) (le_of_eq (by rw [hg.tsum_eq, one_mul]))
      rw [show j + (n + 1) = n + j + 1 by omega]
      by_cases hzU : z ∈ U (n + j + 1)
      · refine (wave_le (lam_pos _) _ z).trans ((lev_later hU hanti n j hzU).trans (le_of_eq ?_))
        rw [hz]; ring
      · change wave _ _ _ _ ≤ _; unfold wave; rw [if_neg hzU]; positivity
    obtain ⟨a1, a2⟩ := hlate y hlev
    obtain ⟨b1, b2⟩ := hlate x rfl
    have hsplit : ∀ z, ∑' j, φ j z = ∑ j ∈ Finset.range n, φ j z + φ n z + ∑' j, φ (j + (n + 1)) z := fun z => by
      rw [← Finset.sum_range_succ]; exact ((hsum z).sum_add_tsum_nat_add (n + 1)).symm
    change _ ≤ |∑' j, φ j y - ∑' j, φ j x|
    rw [hsplit, hsplit]
    have hmain : lam n / 2 ^ k / 2 = 50 * 20 ^ n * (1 / 2 ^ k) := by unfold lam; ring
    rw [hmain] at hyd
    have hn : (n : ℝ) + 1 ≤ 7 * 20 ^ n := by
      have := one_add_mul_le_pow (a := (19 : ℝ)) (by norm_num) n
      norm_num at this
      nlinarith [(Nat.cast_nonneg n : (0 : ℝ) ≤ n)]
    have h5 : n * |y - x| + 1 / 2 ^ k ≤ 7 * 20 ^ n * (1 / 2 ^ k) := by
      calc n * |y - x| + 1 / 2 ^ k ≤ n * (1 / 2 ^ k) + 1 / 2 ^ k := by gcongr
        _ = (n + 1) * (1 / 2 ^ k) := by ring
        _ ≤ _ := by gcongr
    set P := ∑ j ∈ Finset.range n, φ j y - ∑ j ∈ Finset.range n, φ j x with hP
    set Q := φ n y - φ n x with hQ
    set R := ∑' j, φ (j + (n + 1)) y - ∑' j, φ (j + (n + 1)) x with hR
    have hRb : |R| ≤ 1 / 2 ^ k := abs_sub_le_iff.2 ⟨by linarith, by linarith⟩
    have h6 : |Q| ≤ |P + Q + R| + |P| + |R| := by
      have h7 := abs_sub (P + Q + R) (P + R)
      rw [show P + Q + R - (P + R) = Q by ring] at h7
      linarith [abs_add_le P R]
    have h8 : ∑ j ∈ Finset.range n, φ j y + φ n y + ∑' j, φ (j + (n + 1)) y - (∑ j ∈ Finset.range n, φ j x + φ n x + ∑' j, φ (j + (n + 1)) x)
        = P + Q + R := by rw [hP, hQ, hR]; ring
    rw [h8]
    linarith

end Steep

/-! ## Sets of density zero and approximately continuous functions -/

section Thin

/-- The set `S` has density zero at `x`. -/
def Thin (S : Set ℝ) (x : ℝ) : Prop := ∀ ε > 0, ∃ δ > 0, ∀ r, 0 < r → r < δ → volume.real (S ∩ Icc (x - r) (x + r)) ≤ ε * r

lemma finite_inter_Icc (S : Set ℝ) (a b : ℝ) : volume (S ∩ Icc a b) ≠ ⊤ :=
  ((measure_mono inter_subset_right).trans_lt measure_Icc_lt_top).ne

lemma Thin.mono {S S' : Set ℝ} {x : ℝ} (h : Thin S x) (hS : S' ⊆ S) : Thin S' x := fun ε hε => by
  obtain ⟨δ, hδ, h1⟩ := h ε hε
  exact ⟨δ, hδ, fun r hr hr' => (measureReal_mono (inter_subset_inter_left _ hS) (finite_inter_Icc _ _ _)).trans (h1 r hr hr')⟩

lemma Thin.union {S S' : Set ℝ} {x : ℝ} (h : Thin S x) (h' : Thin S' x) : Thin (S ∪ S') x := fun ε hε => by
  obtain ⟨δ, hδ, h1⟩ := h (ε / 2) (half_pos hε)
  obtain ⟨δ', hδ', h2⟩ := h' (ε / 2) (half_pos hε)
  refine ⟨min δ δ', lt_min hδ hδ', fun r hr hr' => ?_⟩
  rw [union_inter_distrib_right]
  have h3 := h1 r hr (hr'.trans_le (min_le_left _ _))
  have h4 := h2 r hr (hr'.trans_le (min_le_right _ _))
  linarith [measureReal_union_le (μ := volume) (S ∩ Icc (x - r) (x + r)) (S' ∩ Icc (x - r) (x + r))]

lemma Thin.of_null {S : Set ℝ} (hS : volume S = 0) (x : ℝ) : Thin S x := fun ε hε => by
  refine ⟨1, one_pos, fun r hr _ => ?_⟩
  rw [measureReal_def, measure_mono_null inter_subset_left hS, ENNReal.toReal_zero]; positivity

/-- A set that avoids a neighbourhood of `x` has density zero at `x`. -/
lemma Thin.of_nhds {S : Set ℝ} {x : ℝ} (h : Sᶜ ∈ 𝓝 x) : Thin S x := fun ε hε => by
  obtain ⟨δ, hδ, h1⟩ := Metric.mem_nhds_iff.1 h
  refine ⟨δ, hδ, fun r hr hr' => ?_⟩
  have h2 : S ∩ Icc (x - r) (x + r) = ∅ := eq_empty_of_forall_notMem fun y hy =>
    h1 (show dist y x < δ by rw [Real.dist_eq, abs_lt]; constructor <;> linarith [hy.2.1, hy.2.2]) hy.1
  rw [h2, measureReal_empty]; positivity

lemma Thin.of_sq {S : Set ℝ} {x C : ℝ} (hC : 0 < C) (h : ∀ r, 0 < r → volume.real (S ∩ Icc (x - r) (x + r)) ≤ C * r ^ 2) : Thin S x :=
  fun ε hε => ⟨ε / C, div_pos hε hC, fun r hr hr' => (h r hr).trans (by
    rw [lt_div_iff₀ hC] at hr'; nlinarith)⟩

/-- Covering by shells: an open set that is only slightly larger than `A`, with control near the boundary of `W`. -/
lemma exists_shell {W A : Set ℝ} (hW : IsOpen W) (hWm : volume W ≠ ⊤) (hA : MeasurableSet A) (hAW : A ⊆ W) {ε : ℝ} (hε : 0 < ε) :
    ∃ U, IsOpen U ∧ A ⊆ U ∧ U ⊆ W ∧ ∀ x ∉ W, ∀ r, 0 < r → volume.real ((U \ A) ∩ Icc (x - r) (x + r)) ≤ ε * r ^ 2 := by
  have hne : (Wᶜ).Nonempty := by
    rw [nonempty_compl]; rintro rfl; exact hWm Real.volume_univ
  let d : ℝ → ℝ := fun y => Metric.infDist y Wᶜ
  have hd : Continuous d := Metric.continuous_infDist_pt _
  have hdW : ∀ y, 0 < d y → y ∈ W := fun y hy => by
    by_contra h
    have : d y = 0 := Metric.infDist_zero_of_mem (show y ∈ Wᶜ from h)
    linarith
  have hdpos : ∀ y ∈ W, 0 < d y := fun y hy => (hW.isClosed_compl.notMem_iff_infDist_pos hne).1 fun h => h hy
  let a : ℕ → ℝ := fun k => 1 / 2 ^ (k + 1)
  have ha : ∀ k, 0 < a k := fun k => by positivity
  let S : ℕ → Set ℝ := fun k => {y | a k < d y}
  have hSo : ∀ k, IsOpen (S k) := fun k => isOpen_lt continuous_const hd
  have hex : ∀ k, ∃ O ⊇ A ∩ S k, IsOpen O ∧ volume O < ⊤ ∧ volume (O \ (A ∩ S k)) < ENNReal.ofReal (ε * a k ^ 3) := fun k =>
    (hA.inter (hSo k).measurableSet).exists_isOpen_diff_lt
      ((measure_mono (inter_subset_left.trans hAW)).trans_lt hWm.lt_top).ne
      (ENNReal.ofReal_pos.2 (mul_pos hε (pow_pos (ha k) 3))).ne'
  choose O hOA hOo hOf hOm using hex
  refine ⟨⋃ k, O k ∩ S k, isOpen_iUnion fun k => (hOo k).inter (hSo k), fun y hy => ?_,
    iUnion_subset fun k y hy => hdW y ((ha k).trans hy.2), fun x hx r hr => ?_⟩
  · obtain ⟨k, hk⟩ := exists_pow_lt_of_lt_one (hdpos y (hAW hy)) (show (1 / 2 : ℝ) < 1 by norm_num)
    have hyS : y ∈ S k := by
      change 1 / 2 ^ (k + 1) < d y
      refine lt_of_le_of_lt ?_ hk
      rw [one_div_pow]
      exact one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ (by norm_num) (Nat.le_succ k))
    exact mem_iUnion.2 ⟨k, hOA k ⟨hy, hyS⟩, hyS⟩
  · have hcov : ((⋃ k, O k ∩ S k) \ A) ∩ Icc (x - r) (x + r) ⊆ ⋃ k, if a k < r then O k \ (A ∩ S k) else ∅ := by
      rintro y ⟨⟨hy, hyA⟩, hyr⟩
      obtain ⟨k, hk1, hk2⟩ := mem_iUnion.1 hy
      have h1 : d y ≤ r := (Metric.infDist_le_dist_of_mem (show x ∈ Wᶜ from hx)).trans (by
        rw [Real.dist_eq, abs_le]; constructor <;> linarith [hyr.1, hyr.2])
      refine mem_iUnion.2 ⟨k, ?_⟩
      rw [if_pos (show a k < r from lt_of_lt_of_le hk2 h1)]
      exact ⟨hk1, fun h => hyA h.1⟩
    have hsum : HasSum (fun k => ε * r ^ 2 * a k) (ε * r ^ 2 * 1) := by
      refine HasSum.mul_left _ ?_
      have := (hasSum_geometric_of_lt_one (r := (1 / 2 : ℝ)) (by norm_num) (by norm_num)).mul_left (1 / 2)
      convert! this using 1
      · ext j; change 1 / 2 ^ (j + 1) = _; rw [pow_succ, one_div_pow]; ring
      · norm_num
    have hle : volume (((⋃ k, O k ∩ S k) \ A) ∩ Icc (x - r) (x + r)) ≤ ENNReal.ofReal (ε * r ^ 2) := by
      refine (measure_mono hcov).trans ((measure_iUnion_le _).trans ?_)
      calc ∑' k, volume (if a k < r then O k \ (A ∩ S k) else ∅) ≤ ∑' k, ENNReal.ofReal (ε * r ^ 2 * a k) := by
            refine ENNReal.tsum_le_tsum fun k => ?_
            split_ifs with h
            · refine (hOm k).le.trans (ENNReal.ofReal_le_ofReal ?_)
              have h1 := ha k
              have : a k ^ 2 ≤ r ^ 2 := by gcongr
              calc ε * a k ^ 3 = ε * a k ^ 2 * a k := by ring
                _ ≤ ε * r ^ 2 * a k := by gcongr
            · simp
        _ = ENNReal.ofReal (ε * r ^ 2) := by
            rw [← ENNReal.ofReal_tsum_of_nonneg (fun k => by have := ha k; positivity) hsum.summable, hsum.tsum_eq, mul_one]
    exact ENNReal.toReal_le_of_le_ofReal (by positivity) hle

/-- Almost every point outside a measurable set is a point of density zero. -/
lemma ae_thin {V : Set ℝ} (hV : MeasurableSet V) : volume {x | x ∉ V ∧ ¬ Thin V x} = 0 := by
  have h1 := (ae_restrict_iff' hV.compl).1 (IsUnifLocDoublingMeasure.ae_tendsto_measure_inter_div (μ := (volume : Measure ℝ)) Vᶜ 1)
  refine measure_mono_null (fun x hx => ?_) (ae_iff.1 h1)
  intro hcon
  refine hx.2 fun ε hε => ?_
  have h2 := hcon hx.1 (l := 𝓝[>] (0 : ℝ)) (fun _ => x) id tendsto_id (by
    filter_upwards [self_mem_nhdsWithin] with r hr
    exact Metric.mem_closedBall_self (by rw [one_mul]; exact le_of_lt hr))
  have h3 : Tendsto (fun r : ℝ => volume.real (Vᶜ ∩ Icc (x - r) (x + r)) / (2 * r)) (𝓝[>] 0) (𝓝 1) := by
    have h4 := (ENNReal.tendsto_toReal ENNReal.one_ne_top).comp h2
    rw [ENNReal.toReal_one] at h4
    refine h4.congr' ?_
    filter_upwards [self_mem_nhdsWithin] with r hr
    have hr : 0 < r := hr
    simp only [Function.comp_apply, id, Real.closedBall_eq_Icc, ENNReal.toReal_div, Real.volume_Icc]
    rw [ENNReal.toReal_ofReal (by linarith), measureReal_def]; congr 1; ring
  obtain ⟨δ, hδ, h5⟩ := mem_nhdsGT_iff_exists_Ioo_subset.1 (h3.eventually (lt_mem_nhds (show 1 - ε / 2 < 1 by linarith)))
  refine ⟨δ, hδ, fun r hr hr' => ?_⟩
  have h6 : 1 - ε / 2 < volume.real (Vᶜ ∩ Icc (x - r) (x + r)) / (2 * r) := h5 ⟨hr, hr'⟩
  rw [lt_div_iff₀ (by linarith)] at h6
  have h7 : volume.real (V ∩ Icc (x - r) (x + r)) + volume.real (Vᶜ ∩ Icc (x - r) (x + r)) = 2 * r := by
    have h8 := measureReal_inter_add_diff (μ := volume) (s := Icc (x - r) (x + r)) hV measure_Icc_lt_top.ne
    rw [Real.volume_real_Icc_of_le (by linarith), inter_comm, diff_eq, inter_comm _ Vᶜ] at h8
    linarith
  nlinarith

/-- The relation between an inner and an outer open set in the construction. -/
def Pair (V W : Set ℝ) : Prop := IsOpen V ∧ IsOpen W ∧ volume W ≠ ⊤ ∧ ∀ x ∉ W, Thin V x

/-- Interpolation (Lusin–Menchoff). -/
lemma Pair.interpolate {V W : Set ℝ} (h : Pair V W) (hVW : V ⊆ W) : ∃ U, V ⊆ U ∧ U ⊆ W ∧ Pair V U ∧ Pair U W := by
  obtain ⟨hV, hW, hWm, hthin⟩ := h
  have hVm := hV.measurableSet
  let Z := toMeasurable volume {x | x ∉ V ∧ ¬ Thin V x} ∩ W
  have hZ0 : volume Z = 0 := measure_mono_null inter_subset_left (by rw [measure_toMeasurable]; exact ae_thin hVm)
  have hZm : MeasurableSet Z := (measurableSet_toMeasurable _ _).inter hW.measurableSet
  obtain ⟨U, hU, hAU, hUW, hsmall⟩ := exists_shell hW hWm (hVm.union hZm) (union_subset hVW inter_subset_right) one_pos
  refine ⟨U, subset_union_left.trans hAU, hUW, ⟨hV, hU, ((measure_mono hUW).trans_lt hWm.lt_top).ne, fun x hx => ?_⟩,
    hU, hW, hWm, fun x hx => ?_⟩
  · by_cases hxW : x ∈ W
    · by_contra hcon
      exact hx (hAU (.inr ⟨subset_toMeasurable _ _ ⟨fun h => hx (hAU (.inl h)), hcon⟩, hxW⟩))
    · exact hthin x hxW
  · refine (((hthin x hx).union (Thin.of_null hZ0 x)).union (Thin.of_sq one_pos (hsmall x hx))).mono fun y hy => ?_
    by_cases hyA : y ∈ V ∪ Z
    exacts [.inl hyA, .inr ⟨hy, hyA⟩]

/-- Approximate continuity at a point. -/
def AC (h : ℝ → ℝ) (x : ℝ) : Prop := ∀ η > 0, Thin {y | η < |h y - h x|} x

lemma AC.add {h h' : ℝ → ℝ} {x : ℝ} (H : AC h x) (H' : AC h' x) : AC (fun y => h y + h' y) x := fun η hη => by
  refine ((H (η / 2) (half_pos hη)).union (H' (η / 2) (half_pos hη))).mono fun y hy => ?_
  by_contra hcon
  simp only [mem_union, mem_ofPred_eq, not_or, not_lt] at hcon hy
  have h1 := abs_add_le (h y - h x) (h' y - h' x)
  rw [show h y - h x + (h' y - h' x) = h y + h' y - (h x + h' x) by ring] at h1
  linarith [hcon.1, hcon.2]

lemma AC.neg {h : ℝ → ℝ} {x : ℝ} (H : AC h x) : AC (fun y => -h y) x := fun η hη =>
  (H η hη).mono fun y hy => by
    have hy : η < |-h y - -h x| := hy
    rw [← abs_neg, show -(-h y - -h x) = h y - h x by ring] at hy; exact hy

lemma AC.const (c x : ℝ) : AC (fun _ => c) x := fun η hη => (Thin.of_null measure_empty x).mono fun y hy => by
  have hy : η < |c - c| := hy
  rw [sub_self, abs_zero] at hy; exact absurd hy (not_lt.2 hη.le)

/-- Approximate continuity does not see sets of density zero. -/
lemma AC.congr {h h' : ℝ → ℝ} {x : ℝ} (H : AC h x) {S : Set ℝ} (hS : Thin S x) (hx : h x = h' x) (he : ∀ y ∉ S, h y = h' y) :
    AC h' x := fun η hη => ((H η hη).union hS).mono fun y hy => by
  by_cases hyS : y ∈ S
  · exact .inr hyS
  · left
    change η < |h y - h x|
    rw [he y hyS, hx]; exact hy

/-- The real line with the discrete topology, used only to run Urysohn's construction for the relation `Pair`. -/
def Line := ℝ

instance : TopologicalSpace Line := ⊥

instance : DiscreteTopology Line := ⟨rfl⟩

/-- The identity map from the real line to `Line`. -/
def toL (x : ℝ) : Line := x

/-- The identity map from `Line` to the real line. -/
def ofL (x : Line) : ℝ := x

lemma ofL_toL (x : ℝ) : ofL (toL x) = x := rfl

/-- The relation `Pair` on `Line`. -/
def LPair (V W : Set Line) : Prop := Pair (toL ⁻¹' V) (toL ⁻¹' W)

lemma lim_half (c : Urysohns.CU LPair) (y : Line) : c.lim y = (c.left.lim y + c.right.lim y) / 2 := by
  rw [c.lim_eq_midpoint, midpoint_eq_smul_add]; simp; ring

lemma lim_ac (n : ℕ) : ∀ (c : Urysohns.CU LPair) (x : ℝ),
    Thin {y : ℝ | (3 / 4 : ℝ) ^ n < |c.lim (toL y) - c.lim (toL x)|} x := by
  induction n with
  | zero =>
    intro c x
    refine (Thin.of_null measure_empty x).mono fun y hy => ?_
    have hy : (3 / 4 : ℝ) ^ 0 < |c.lim (toL y) - c.lim (toL x)| := hy
    have h1 := c.lim_mem_Icc (toL y)
    have h2 := c.lim_mem_Icc (toL x)
    rw [pow_zero] at hy
    exact absurd hy (not_lt.2 (abs_le.2 ⟨by linarith [h1.1, h2.2], by linarith [h1.2, h2.1]⟩))
  | succ n ih =>
    intro c x
    have hq : (0 : ℝ) < (3 / 4) ^ n := by positivity
    by_cases hx : toL x ∈ c.left.U
    · have hopen : IsOpen (toL ⁻¹' c.left.U) := c.left.P_C_U.2.1
      refine ((ih c.left x).union (Thin.of_nhds (S := (toL ⁻¹' c.left.U)ᶜ) (by rw [compl_compl]; exact hopen.mem_nhds hx))).mono
        fun y hy => ?_
      have hy : (3 / 4 : ℝ) ^ (n + 1) < |c.lim (toL y) - c.lim (toL x)| := hy
      by_cases hyU : toL y ∈ c.left.U
      · left
        rw [lim_half c, lim_half c, c.right.lim_of_mem_C _ (c.left_U_subset_right_C hyU),
          c.right.lim_of_mem_C _ (c.left_U_subset_right_C hx)] at hy
        rw [show (c.left.lim (toL y) + 0) / 2 - (c.left.lim (toL x) + 0) / 2 = (c.left.lim (toL y) - c.left.lim (toL x)) / 2 by ring,
          abs_div, abs_two, pow_succ] at hy
        change (3 / 4 : ℝ) ^ n < |c.left.lim (toL y) - c.left.lim (toL x)|
        linarith
      · exact .inr hyU
    · have hthin : Thin (toL ⁻¹' c.left.left.U) x := by
        have h1 := c.left.right.P_C_U.2.2.2 x hx
        exact h1.mono fun y hy => c.left.left_U_subset_right_C hy
      have hxL : toL x ∉ c.left.left.U := fun h => hx (c.left.left_U_subset h)
      refine (((ih c.left.right x).union (ih c.right x)).union hthin).mono fun y hy => ?_
      have hy : (3 / 4 : ℝ) ^ (n + 1) < |c.lim (toL y) - c.lim (toL x)| := hy
      by_contra hcon
      have h1 : |c.left.right.lim (toL y) - c.left.right.lim (toL x)| ≤ (3 / 4) ^ n := not_lt.1 fun h => hcon (.inl (.inl h))
      have h2 : |c.right.lim (toL y) - c.right.lim (toL x)| ≤ (3 / 4) ^ n := not_lt.1 fun h => hcon (.inl (.inr h))
      have h3 : toL y ∉ c.left.left.U := fun h => hcon (.inr h)
      have e1 := c.left.left.lim_of_notMem_U _ h3
      have e2 := c.left.left.lim_of_notMem_U _ hxL
      rw [lim_half c (toL y), lim_half c (toL x), lim_half c.left (toL y), lim_half c.left (toL x), e1, e2, pow_succ] at hy
      have h1 := abs_le.1 h1
      have h2 := abs_le.1 h2
      refine absurd hy (not_lt.2 (abs_le.2 ⟨by linarith [h1.1, h2.1], by linarith [h1.2, h2.2]⟩))

lemma approx_measurable (n : ℕ) : ∀ c : Urysohns.CU LPair, Measurable fun x : ℝ => c.approx n (toL x) := by
  induction n with
  | zero =>
    intro c
    have h : IsOpen (toL ⁻¹' c.U) := c.P_C_U.2.1
    exact (measurable_one (α := ℝ) (β := ℝ)).indicator h.measurableSet.compl
  | succ n ih =>
    intro c
    have : (fun x : ℝ => c.approx (n + 1) (toL x)) = fun x : ℝ => (c.left.approx n (toL x) + c.right.approx n (toL x)) / 2 := by
      ext x
      change midpoint ℝ _ _ = _
      rw [midpoint_eq_smul_add]; simp; ring
    rw [this]
    exact ((ih _).add (ih _)).div_const 2

/-- Between an inner and an outer open set there is an approximately continuous function. -/
lemma exists_ac {V W : Set ℝ} (h : Pair V W) (hVW : V ⊆ W) : ∃ g : ℝ → ℝ, Measurable g ∧ (∀ x, 0 ≤ g x ∧ g x ≤ 1) ∧
    (∀ x ∈ V, g x = 1) ∧ (∀ x ∉ W, g x = 0) ∧ ∀ x, AC g x := by
  let c : Urysohns.CU LPair :=
    { C := ofL ⁻¹' V
      U := ofL ⁻¹' W
      P_C_U := h
      closed_C := isClosed_discrete _
      open_U := isOpen_discrete _
      subset := fun x hx => hVW hx
      hP := fun {c u} _ hcu _ hsub => by
        obtain ⟨U, h1, h2, h3, h4⟩ := Pair.interpolate hcu fun x hx => hsub hx
        refine ⟨ofL ⁻¹' U, isOpen_discrete _, fun x hx => h1 (show ofL x ∈ toL ⁻¹' c from hx), ?_, h3, ?_⟩ <;>
          rw [(isClosed_discrete _).closure_eq]
        exacts [fun x hx => h2 hx, h4] }
  refine ⟨fun x => 1 - c.lim (toL x), ?_,
    fun x => ⟨by linarith [c.lim_le_one (toL x)], by linarith [c.lim_nonneg (toL x)]⟩, fun x hx => ?_, fun x hx => ?_, fun x => ?_⟩
  · refine measurable_const.sub ?_
    exact measurable_of_tendsto_metrizable (fun n => approx_measurable n c) (tendsto_pi_nhds.2 fun x => c.tendsto_approx_atTop (toL x))
  · change 1 - c.lim (toL x) = 1
    rw [c.lim_of_mem_C (toL x) hx, sub_zero]
  · change 1 - c.lim (toL x) = 0
    rw [c.lim_of_notMem_U (toL x) hx, sub_self]
  · intro η hη
    obtain ⟨n, hn⟩ := exists_pow_lt_of_lt_one hη (show (3 / 4 : ℝ) < 1 by norm_num)
    refine (lim_ac n c x).mono fun y hy => ?_
    have hy : η < |1 - c.lim (toL y) - (1 - c.lim (toL x))| := hy
    rw [← abs_neg, show -(1 - c.lim (toL y) - (1 - c.lim (toL x))) = c.lim (toL y) - c.lim (toL x) by ring] at hy
    exact hn.trans hy

end Thin

/-! ## A Lipschitz function that is differentiable exactly off a null `G_δ` set -/

section Null

lemma integrable01 {h : ℝ → ℝ} (hm : Measurable h) (h01 : ∀ x, 0 ≤ h x ∧ h x ≤ 1) (u v : ℝ) :
    IntervalIntegrable h volume u v :=
  (intervalIntegrable_const (c := (1 : ℝ))).mono_fun hm.aestronglyMeasurable
    (Eventually.of_forall fun x => by
      change ‖h x‖ ≤ ‖(1 : ℝ)‖
      rw [Real.norm_eq_abs, Real.norm_eq_abs, abs_of_nonneg (h01 x).1, abs_one]; exact (h01 x).2)

/-- Comparison of an integral with a constant off an exceptional set. -/
lemma integral_near {h : ℝ → ℝ} (hm : Measurable h) (h01 : ∀ x, 0 ≤ h x ∧ h x ≤ 1) {a b c η : ℝ} (hab : a ≤ b) (hc : 0 ≤ c ∧ c ≤ 1)
    (hη : 0 ≤ η) {S : Set ℝ} (hS : MeasurableSet S) (hoff : ∀ z ∈ Icc a b, z ∉ S → |h z - c| ≤ η) :
    |(∫ t in a..b, h t) - c * (b - a)| ≤ η * (b - a) + volume.real (S ∩ Icc a b) := by
  have hi := integrable01 hm h01
  have h1 : (∫ t in a..b, h t) - c * (b - a) = ∫ t in a..b, (h t - c) := by
    rw [intervalIntegral.integral_sub (hi a b) intervalIntegrable_const, intervalIntegral.integral_const, smul_eq_mul]; ring
  have hind : IntervalIntegrable (S.indicator fun _ => (1 : ℝ)) volume a b :=
    integrable01 (measurable_const.indicator hS) (fun x => by
      by_cases hx : x ∈ S
      · simp [hx]
      · simp [hx]) a b
  rw [h1]
  refine (intervalIntegral.abs_integral_le_integral_abs hab).trans ?_
  have h2 : ∫ t in a..b, |h t - c| ≤ ∫ t in a..b, (η + S.indicator (fun _ => (1 : ℝ)) t) := by
    refine intervalIntegral.integral_mono_on hab ((hi a b).sub intervalIntegrable_const).abs (intervalIntegrable_const.add hind) fun z hz => ?_
    by_cases hzS : z ∈ S
    · rw [indicator_of_mem hzS]
      have : |h z - c| ≤ 1 := abs_le.2 ⟨by linarith [(h01 z).1, hc.2], by linarith [(h01 z).2, hc.1]⟩
      linarith
    · rw [indicator_of_notMem hzS, add_zero]; exact hoff z hz hzS
  refine h2.trans (le_of_eq ?_)
  rw [intervalIntegral.integral_add intervalIntegrable_const hind, intervalIntegral.integral_const, smul_eq_mul, mul_comm,
    intervalIntegral.integral_of_le hab, ← integral_Icc_eq_integral_Ioc, setIntegral_indicator hS, setIntegral_const, smul_eq_mul, mul_one,
    inter_comm]

/-- An integral of a bounded function is differentiable at the points of approximate continuity. -/
lemma differentiableAt_integral {h : ℝ → ℝ} (hm : Measurable h) (h01 : ∀ x, 0 ≤ h x ∧ h x ≤ 1) {x : ℝ} (hx : AC h x) :
    DifferentiableAt ℝ (fun y => ∫ t in (0 : ℝ)..y, h t) x := by
  have hi := integrable01 hm h01
  refine HasDerivAt.differentiableAt (f' := h x) ?_
  rw [hasDerivAt_iff_isLittleO, Asymptotics.isLittleO_iff]
  intro ε hε
  obtain ⟨δ, hδ, h1⟩ := hx (ε / 2) (half_pos hε) (ε / 2) (half_pos hε)
  have hSm : MeasurableSet {y | ε / 2 < |h y - h x|} := by
    have h2 : Measurable fun y => |h y - h x| := continuous_abs.measurable.comp (hm.sub_const (h x))
    exact measurableSet_lt measurable_const h2
  filter_upwards [Metric.ball_mem_nhds x hδ] with y hy
  have hy : |y - x| < δ := hy
  rw [intervalIntegral.integral_interval_sub_left (hi _ _) (hi _ _), Real.norm_eq_abs, Real.norm_eq_abs, smul_eq_mul]
  rcases eq_or_ne y x with rfl | hne
  · simp
  have hr : 0 < |y - x| := abs_pos.2 (sub_ne_zero.2 hne)
  have h2 := h1 _ hr hy
  have hoff : ∀ z, z ∉ {y | ε / 2 < |h y - h x|} → |h z - h x| ≤ ε / 2 := fun z hz => not_lt.1 hz
  rcases le_total x y with hxy | hxy
  · have h3 := integral_near hm h01 hxy (h01 x) (half_pos hε).le hSm fun z _ hz => hoff z hz
    rw [abs_of_nonneg (sub_nonneg.2 hxy)] at h2 ⊢
    have h4 : volume.real ({y | ε / 2 < |h y - h x|} ∩ Icc x y) ≤ volume.real ({y | ε / 2 < |h y - h x|} ∩ Icc (x - (y - x)) (x + (y - x))) :=
      measureReal_mono (inter_subset_inter_right _ (Icc_subset_Icc (by linarith) (by linarith))) (finite_inter_Icc _ _ _)
    rw [mul_comm (y - x)]; linarith
  · have h3 := integral_near hm h01 hxy (h01 x) (half_pos hε).le hSm fun z _ hz => hoff z hz
    rw [abs_of_nonpos (sub_nonpos.2 hxy)] at h2 ⊢
    have h4 : volume.real ({y | ε / 2 < |h y - h x|} ∩ Icc y x) ≤ volume.real ({y | ε / 2 < |h y - h x|} ∩ Icc (x - -(y - x)) (x + -(y - x))) :=
      measureReal_mono (inter_subset_inter_right _ (Icc_subset_Icc (by linarith) (by linarith))) (finite_inter_Icc _ _ _)
    rw [intervalIntegral.integral_symm, ← abs_neg, show -(-(∫ t in y..x, h t) - (y - x) * h x) = (∫ t in y..x, h t) - h x * (x - y) by ring]
    linarith

/-- Each point of an open set of finite measure lies in an interval of the set whose ends are outside the set. -/
lemma exists_component {W : Set ℝ} (hW : IsOpen W) (hWm : volume W ≠ ⊤) {x : ℝ} (hx : x ∈ W) :
    ∃ a b, a < x ∧ x < b ∧ a ∉ W ∧ b ∉ W ∧ Ioo a b ⊆ W := by
  have hl : (Wᶜ ∩ Iic x).Nonempty := by
    by_contra h
    refine hWm (top_unique ?_)
    rw [← Real.volume_Iic (a := x)]
    exact measure_mono fun y hy => by_contra fun hyW => h ⟨y, hyW, hy⟩
  have hr : (Wᶜ ∩ Ici x).Nonempty := by
    by_contra h
    refine hWm (top_unique ?_)
    rw [← Real.volume_Ici (a := x)]
    exact measure_mono fun y hy => by_contra fun hyW => h ⟨y, hyW, hy⟩
  have hbl : BddAbove (Wᶜ ∩ Iic x) := ⟨x, fun y hy => hy.2⟩
  have hbr : BddBelow (Wᶜ ∩ Ici x) := ⟨x, fun y hy => hy.2⟩
  have ha := (hW.isClosed_compl.inter isClosed_Iic).csSup_mem hl hbl
  have hb := (hW.isClosed_compl.inter isClosed_Ici).csInf_mem hr hbr
  refine ⟨_, _, lt_of_le_of_ne ha.2 fun h => ?_, lt_of_le_of_ne hb.2 fun h => ?_, ha.1, hb.1, fun y hy => ?_⟩
  · have := ha.1; rw [h] at this; exact this hx
  · have := hb.1; rw [← h] at this; exact this hx
  · by_contra hyW
    rcases le_total y x with h | h
    · exact absurd (le_csSup hbl ⟨hyW, h⟩) (not_le.2 hy.1)
    · exact absurd (csInf_le hbr ⟨hyW, h⟩) (not_le.2 hy.2)

/-- The chain of open sets. -/
lemma exists_chain {G : Set ℝ} (hG : IsGδ G) (h0 : volume G = 0) : ∃ W : ℕ → Set ℝ, (∀ n, IsOpen (W n)) ∧ Antitone W ∧
    (∀ n, volume (W n) ≤ ENNReal.ofReal (1 / 2 ^ n)) ∧ (∀ x, x ∈ G ↔ ∀ n, x ∈ W n) ∧
    ∀ n, ∀ x ∉ W n, ∀ r, 0 < r → volume.real (W (n + 1) ∩ Icc (x - r) (x + r)) ≤ 1 / 2 ^ n * r ^ 2 := by
  obtain ⟨V, hV, hGV⟩ := isGδ_iff_eq_iInter_nat.1 hG
  have hex : ∀ n : ℕ, ∃ O ⊇ G, IsOpen O ∧ volume O < ENNReal.ofReal (1 / 2 ^ n) := fun n =>
    G.exists_isOpen_lt_of_lt _ (by rw [h0]; exact ENNReal.ofReal_pos.2 (by positivity))
  choose O hGO hO hOm using hex
  let Q : ℕ → Set ℝ := fun n => O n ∩ V n
  have hQ : ∀ n, IsOpen (Q n) := fun n => (hO n).inter (hV n)
  have hGQ : ∀ n, G ⊆ Q n := fun n => subset_inter (hGO n) (by rw [hGV]; exact iInter_subset _ n)
  have hQm : ∀ n, volume (Q n) ≤ ENNReal.ofReal (1 / 2 ^ n) := fun n => (measure_mono inter_subset_left).trans (hOm n).le
  let T := {W : Set ℝ // IsOpen W ∧ volume W ≠ ⊤ ∧ G ⊆ W}
  have hstep : ∀ (n : ℕ) (W : T), ∃ W' : T, W'.1 ⊆ W.1 ∩ Q (n + 1) ∧
      ∀ x ∉ W.1, ∀ r, 0 < r → volume.real (W'.1 ∩ Icc (x - r) (x + r)) ≤ 1 / 2 ^ n * r ^ 2 := fun n W => by
    obtain ⟨U, h1, h2, h3, h4⟩ := exists_shell W.2.1 W.2.2.1 hG.measurableSet W.2.2.2 (show (0 : ℝ) < 1 / 2 ^ n by positivity)
    refine ⟨⟨U ∩ Q (n + 1), h1.inter (hQ _), ((measure_mono (inter_subset_left.trans h3)).trans_lt W.2.2.1.lt_top).ne,
      subset_inter h2 (hGQ _)⟩, inter_subset_inter_left _ h3, fun x hx r hr => ?_⟩
    have h5 : volume.real ((U \ G) ∩ Icc (x - r) (x + r)) = volume.real (U ∩ Icc (x - r) (x + r)) := by
      have h6 : (U \ G) ∩ Icc (x - r) (x + r) = (U ∩ Icc (x - r) (x + r)) \ G := by
        ext y; simp only [mem_inter_iff, mem_diff]; tauto
      rw [h6, measureReal_def, measureReal_def, measure_diff_null h0]
    refine (measureReal_mono (inter_subset_inter_left _ inter_subset_left) (finite_inter_Icc _ _ _)).trans ?_
    rw [← h5]; exact h4 x hx r hr
  choose F hF1 hF2 using hstep
  let W : ℕ → T := fun n => Nat.rec ⟨Q 0, hQ 0, ((hQm 0).trans_lt ENNReal.ofReal_lt_top).ne, hGQ 0⟩ (fun n W => F n W) n
  have hWQ : ∀ n, (W n).1 ⊆ Q n := fun n => by
    cases n with
    | zero => exact Subset.rfl
    | succ n => exact (hF1 n (W n)).trans inter_subset_right
  refine ⟨fun n => (W n).1, fun n => (W n).2.1, antitone_nat_of_succ_le fun n => (hF1 n (W n)).trans inter_subset_left,
    fun n => (measure_mono (hWQ n)).trans (hQm n), fun x => ⟨fun hx n => (W n).2.2.2 hx, fun hx => ?_⟩, fun n => hF2 n (W n)⟩
  rw [hGV]; exact mem_iInter.2 fun n => (hWQ n (hx n)).2

/-- The alternating partial sums. -/
noncomputable def alt (g : ℕ → ℝ → ℝ) : ℕ → ℝ → ℝ
  | 0, _ => 0
  | n + 1, x => alt g n x + (if Even n then 1 else -1) * g n x

/-- The values of the partial sums on the inner sets. -/
noncomputable def par (n : ℕ) : ℝ := if Even n then 0 else 1

lemma par_succ (n : ℕ) : par (n + 1) = par n + (if Even n then 1 else -1) := by
  unfold par
  by_cases h : Even n
  · rw [if_neg (by rw [Nat.even_add_one]; exact fun h' => h' h), if_pos h, if_pos h]; norm_num
  · rw [if_pos (by rw [Nat.even_add_one]; exact h), if_neg h, if_neg h]; norm_num

set_option maxHeartbeats 1000000 in
/-- For a null `G_δ` set `G` there is a nondecreasing function with difference quotients at most `1` that is differentiable
outside `G` and whose mean slopes oscillate at each point of `G`. -/
lemma exists_null {G : Set ℝ} (hG : IsGδ G) (h0 : volume G = 0) : ∃ f : ℝ → ℝ,
    (∀ a b, a ≤ b → 0 ≤ f b - f a ∧ f b - f a ≤ b - a) ∧ (∀ x ∉ G, DifferentiableAt ℝ f x) ∧
    ∀ x ∈ G, ∀ δ > 0, (∃ a b, a < x ∧ x < b ∧ b - a < δ ∧ f b - f a ≤ 1 / 4 * (b - a)) ∧
      ∃ a b, a < x ∧ x < b ∧ b - a < δ ∧ 3 / 4 * (b - a) ≤ f b - f a := by
  obtain ⟨W, hW, hanti, hWm, hGW, hthin⟩ := exists_chain hG h0
  have hWf : ∀ n, volume (W n) ≠ ⊤ := fun n => ((hWm n).trans_lt ENNReal.ofReal_lt_top).ne
  have hth : ∀ n, ∀ x ∉ W n, Thin (W (n + 1)) x := fun n x hx => Thin.of_sq (by positivity) (hthin n x hx)
  have hg : ∀ n, ∃ g : ℝ → ℝ, Measurable g ∧ (∀ x, 0 ≤ g x ∧ g x ≤ 1) ∧ (∀ x ∈ W (2 * n + 2), g x = 1) ∧
      (∀ x ∉ W (2 * n + 1), g x = 0) ∧ ∀ x, AC g x := fun n =>
    exists_ac ⟨hW _, hW _, hWf _, hth (2 * n + 1)⟩ (hanti (by omega))
  choose g gm g01 g1 g0 gac using hg
  have am : ∀ n, Measurable (alt g n) := fun n => by
    induction n with
    | zero => exact measurable_const
    | succ n ih => exact ih.add ((gm n).const_mul _)
  have aac : ∀ n x, AC (alt g n) x := fun n x => by
    induction n with
    | zero => exact AC.const 0 x
    | succ n ih =>
      refine ih.add ?_
      split_ifs
      · simpa using gac n x
      · simpa using (gac n x).neg
  have a1 : ∀ n, ∀ x ∈ W (2 * n), alt g n x = par n := fun n => by
    induction n with
    | zero => intro x _; simp [alt, par]
    | succ n ih =>
      intro x hx
      rw [alt, ih x (hanti (by omega) hx), g1 n x hx, mul_one, par_succ]
  have a2 : ∀ n, ∀ x ∉ W (2 * n + 1), alt g (n + 1) x = alt g n x := fun n x hx => by
    rw [alt, g0 n x hx, mul_zero, add_zero]
  have a3 : ∀ n x, 0 ≤ alt g n x ∧ alt g n x ≤ 1 := fun n x => by
    induction n with
    | zero => simp [alt]
    | succ n ih =>
      by_cases hx : x ∈ W (2 * n)
      · rw [alt, a1 n x hx, par]
        have := g01 n x
        split_ifs <;> constructor <;> linarith
      · rw [a2 n x fun h => hx (hanti (by omega) h)]; exact ih
  have a4 : ∀ n m, n ≤ m → ∀ x ∉ W (2 * n), alt g m x = alt g n x := fun n m hnm x hx => by
    induction m, hnm using Nat.le_induction with
    | base => rfl
    | succ m hnm ih => rw [a2 m x fun h => hx (hanti (by omega) h), ih]
  -- the limit
  have hlim : ∀ x, ∃ v, (∀ n, x ∉ W (2 * n) → v = alt g n x) ∧ (0 ≤ v ∧ v ≤ 1) ∧
      Tendsto (fun n => Gᶜ.indicator (alt g n) x) atTop (𝓝 v) := fun x => by
    by_cases hx : x ∈ G
    · refine ⟨0, fun n hn => absurd ((hGW x).1 hx _) hn, by simp, ?_⟩
      simp only [indicator_of_notMem (show x ∉ Gᶜ from fun h => h hx)]
      exact tendsto_const_nhds
    · have h1 := hx
      rw [hGW] at h1; push Not at h1
      obtain ⟨N, hN⟩ := h1
      have hN : x ∉ W (2 * N) := fun h => hN (hanti (by omega) h)
      refine ⟨alt g N x, fun n hn => ?_, a3 N x, ?_⟩
      · rw [← a4 N (max N n) (le_max_left _ _) x hN, a4 n (max N n) (le_max_right _ _) x hn]
      · refine tendsto_const_nhds.congr' ?_
        filter_upwards [eventually_ge_atTop N] with n hn
        rw [indicator_of_mem (show x ∈ Gᶜ from hx), a4 N n hn x hN]
  choose h hh h01 hht using hlim
  have hm : Measurable h := measurable_of_tendsto_metrizable (fun n => (am n).indicator hG.measurableSet.compl) (tendsto_pi_nhds.2 hht)
  have hi := integrable01 hm h01
  have hsub : ∀ a b, (∫ t in (0 : ℝ)..b, h t) - ∫ t in (0 : ℝ)..a, h t = ∫ t in a..b, h t := fun a b =>
    intervalIntegral.integral_interval_sub_left (hi _ _) (hi _ _)
  refine ⟨fun y => ∫ t in (0 : ℝ)..y, h t, fun a b hab => ?_, fun x hx => ?_, fun x hx δ hδ => ?_⟩
  · simp only [hsub]
    refine ⟨intervalIntegral.integral_nonneg hab fun t _ => (h01 t).1, ?_⟩
    have := intervalIntegral.integral_mono_on hab (hi a b) (intervalIntegrable_const (c := (1 : ℝ))) fun t _ => (h01 t).2
    simpa using this
  · refine differentiableAt_integral hm h01 ?_
    have h1 := hx
    rw [hGW] at h1; push Not at h1
    obtain ⟨N, hN⟩ := h1
    have hN' : x ∉ W (2 * N + 1) := fun h => hN (hanti (by omega) h)
    have hN2 : x ∉ W (2 * (N + 1)) := fun h => hN (hanti (by omega) h)
    exact (aac (N + 1) x).congr (hth _ x hN') (hh x (N + 1) hN2).symm fun y hy => (hh y (N + 1) hy).symm
  · simp only [hsub]
    -- the mean value on a component
    have key : ∀ n, 1 ≤ n → (1 : ℝ) / 2 ^ (2 * n) < δ → ∃ a b, a < x ∧ x < b ∧ b - a < δ ∧
        |(∫ t in a..b, h t) - par n * (b - a)| ≤ 1 / 4 * (b - a) := fun n hn hnδ => by
      obtain ⟨a, b, hax, hxb, haW, -, hab⟩ := exists_component (hW (2 * n)) (hWf _) ((hGW x).1 hx (2 * n))
      have hlen : b - a ≤ 1 / 2 ^ (2 * n) := by
        have h1 := (measure_mono hab).trans (hWm (2 * n))
        rw [Real.volume_Ioo] at h1
        exact (ENNReal.ofReal_le_ofReal_iff (by positivity)).1 h1
      have hpos : 0 < b - a := by linarith
      have h4 : (1 : ℝ) / 2 ^ (2 * n) ≤ 1 / 4 := by
        refine one_div_le_one_div_of_le (by norm_num) ?_
        calc (4 : ℝ) = 2 ^ 2 := by norm_num
          _ ≤ _ := pow_le_pow_right₀ (by norm_num) (by omega)
      refine ⟨a, b, hax, hxb, hlen.trans_lt hnδ, ?_⟩
      have hpar : 0 ≤ par n ∧ par n ≤ 1 := by unfold par; split_ifs <;> norm_num
      have h1 := integral_near hm h01 (a := a) (b := b) (by linarith) hpar le_rfl (S := W (2 * n + 1) ∪ {a, b})
        ((hW _).measurableSet.union (by measurability)) fun z hz hzS => by
          simp only [mem_union, mem_insert_iff, mem_singleton_iff, not_or] at hzS
          have hzW : z ∈ W (2 * n) := hab ⟨lt_of_le_of_ne hz.1 (Ne.symm hzS.2.1), lt_of_le_of_ne hz.2 hzS.2.2⟩
          rw [hh z (n + 1) fun h => hzS.1 (hanti (by omega) h), a2 n z hzS.1, a1 n z hzW, sub_self, abs_zero]
      have h2 : volume.real ((W (2 * n + 1) ∪ {a, b}) ∩ Icc a b) ≤ 1 / 2 ^ (2 * n) * (b - a) ^ 2 := by
        refine le_trans ?_ (hthin (2 * n) a haW (b - a) hpos)
        have h3 : volume.real ({a, b} : Set ℝ) = 0 := by
          rw [measureReal_def, (Set.toFinite ({a, b} : Set ℝ)).measure_zero, ENNReal.toReal_zero]
        calc volume.real ((W (2 * n + 1) ∪ {a, b}) ∩ Icc a b) ≤ volume.real ((W (2 * n + 1) ∩ Icc (a - (b - a)) (a + (b - a))) ∪ {a, b}) := by
              refine measureReal_mono ?_ ?_
              · rintro z ⟨hz | hz, hz'⟩
                · exact .inl ⟨hz, by linarith [hz'.1], by linarith [hz'.2]⟩
                · exact .inr hz
              · exact measure_union_ne_top (finite_inter_Icc _ _ _) (by rw [(Set.toFinite ({a, b} : Set ℝ)).measure_zero]; exact ENNReal.zero_ne_top)
          _ ≤ _ := (measureReal_union_le _ _).trans (by rw [h3, add_zero])
      rw [zero_mul, zero_add] at h1
      refine h1.trans (h2.trans ?_)
      calc 1 / 2 ^ (2 * n) * (b - a) ^ 2 = (1 / 2 ^ (2 * n) * (b - a)) * (b - a) := by ring
        _ ≤ (1 / 4 * 1) * (b - a) := by gcongr; linarith
        _ = _ := by ring
    obtain ⟨m, hm'⟩ := exists_pow_lt_of_lt_one hδ (show (1 / 2 : ℝ) < 1 by norm_num)
    rw [one_div_pow] at hm'
    have hlt : ∀ k, m ≤ k → (1 : ℝ) / 2 ^ k < δ := fun k hk =>
      (one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ (by norm_num) hk)).trans_lt hm'
    constructor
    · obtain ⟨a, b, h1, h2, h3, h4⟩ := key (2 * (m + 1)) (by omega) (hlt _ (by omega))
      refine ⟨a, b, h1, h2, h3, ?_⟩
      rw [par, if_pos (even_two_mul _)] at h4
      linarith [(abs_le.1 h4).2]
    · obtain ⟨a, b, h1, h2, h3, h4⟩ := key (2 * (m + 1) + 1) (by omega) (hlt _ (by omega))
      refine ⟨a, b, h1, h2, h3, ?_⟩
      rw [par, if_neg (by rw [Nat.even_add_one, not_not]; exact even_two_mul _)] at h4
      linarith [(abs_le.1 h4).1]

/-- Mean slopes over small intervals around a point of differentiability. -/
lemma straddle {f : ℝ → ℝ} {x : ℝ} (hf : DifferentiableAt ℝ f x) {ε : ℝ} (hε : 0 < ε) :
    ∃ δ > 0, ∀ a b, a < x → x < b → b - a < δ → |f b - f a - deriv f x * (b - a)| ≤ ε * (b - a) := by
  have h1 := (hasDerivAt_iff_isLittleO.1 hf.hasDerivAt).def hε
  obtain ⟨δ, hδ, h2⟩ := Metric.eventually_nhds_iff.1 h1
  refine ⟨δ, hδ, fun a b ha hb hab => ?_⟩
  have h3 := h2 (y := b) (by rw [Real.dist_eq, abs_of_pos (by linarith)]; linarith)
  have h4 := h2 (y := a) (by rw [Real.dist_eq, abs_of_neg (by linarith)]; linarith)
  rw [Real.norm_eq_abs, Real.norm_eq_abs, smul_eq_mul] at h3 h4
  rw [abs_of_pos (show 0 < b - x by linarith)] at h3
  rw [abs_of_neg (show a - x < 0 by linarith)] at h4
  have h5 := abs_le.1 h3
  have h6 := abs_le.1 h4
  exact abs_le.2 ⟨by linarith [h5.1, h6.2], by linarith [h5.2, h6.1]⟩

set_option maxHeartbeats 1000000 in
/-- For a null `G_δσ` set `N` there is a Lipschitz function that is differentiable exactly off `N`. -/
lemma exists_null_union {N : Set ℝ} (hN : IsGδσ N) (h0 : volume N = 0) : ∃ f : ℝ → ℝ,
    (∀ a b, a ≤ b → 0 ≤ f b - f a ∧ f b - f a ≤ 2 * (b - a)) ∧ nondiff f = N := by
  obtain ⟨t, ht, rfl⟩ := hN
  have hex := fun n => exists_null (ht n) (measure_mono_null (subset_iUnion t n) h0)
  choose F hF1 hF2 hF3 using hex
  let G : ℕ → ℝ → ℝ := fun n x => 1 / 5 ^ n * (F n x - F n 0)
  have hG1 : ∀ n a b, a ≤ b → 0 ≤ G n b - G n a ∧ G n b - G n a ≤ 1 / 5 ^ n * (b - a) := fun n a b hab => by
    have h1 := hF1 n a b hab
    have h2 : G n b - G n a = 1 / 5 ^ n * (F n b - F n a) := by simp only [G]; ring
    rw [h2]
    exact ⟨mul_nonneg (by positivity) h1.1, mul_le_mul_of_nonneg_left h1.2 (by positivity)⟩
  have hgeo : HasSum (fun n : ℕ => (1 : ℝ) / 5 ^ n) (5 / 4) := by
    have := hasSum_geometric_of_lt_one (r := (1 / 5 : ℝ)) (by norm_num) (by norm_num)
    convert! this using 1
    · ext n; rw [one_div_pow]
    · norm_num
  have hGabs : ∀ n x, |G n x| ≤ 1 / 5 ^ n * |x| := fun n x => by
    have hz : G n 0 = 0 := by simp only [G]; ring
    rcases le_total 0 x with h | h
    · have := hG1 n 0 x h
      rw [hz, sub_zero, sub_zero] at this
      rw [abs_of_nonneg this.1, abs_of_nonneg h]; exact this.2
    · have := hG1 n x 0 h
      rw [hz, zero_sub, zero_sub] at this
      rw [abs_of_nonpos (by linarith [this.1]), abs_of_nonpos h]; exact this.2
  have hsum : ∀ x, Summable fun n => G n x := fun x => Summable.of_norm_bounded (hgeo.summable.mul_right |x|) fun n => hGabs n x
  have hderiv : ∀ n x, x ∉ t n → DifferentiableAt ℝ (G n) x := fun n x hx => ((hF2 n x hx).sub_const _).const_mul _
  -- tails
  have hsub : ∀ k a b, (∑' n, G (n + k) b) - ∑' n, G (n + k) a = ∑' n, (G (n + k) b - G (n + k) a) := fun k a b =>
    (((summable_nat_add_iff k).2 (hsum b)).tsum_sub ((summable_nat_add_iff k).2 (hsum a))).symm
  have htail : ∀ k a b, a ≤ b → 0 ≤ (∑' n, G (n + k) b) - ∑' n, G (n + k) a ∧
      (∑' n, G (n + k) b) - ∑' n, G (n + k) a ≤ 1 / 5 ^ k * (5 / 4) * (b - a) := fun k a b hab => by
    rw [hsub]
    refine ⟨tsum_nonneg fun n => (hG1 _ a b hab).1, ?_⟩
    have h1 : HasSum (fun n : ℕ => (1 : ℝ) / 5 ^ k * (1 / 5 ^ n) * (b - a)) (1 / 5 ^ k * (5 / 4) * (b - a)) :=
      (hgeo.mul_left _).mul_right _
    rw [← h1.tsum_eq]
    refine Summable.tsum_le_tsum (fun n => ?_)
      (((summable_nat_add_iff k).2 (hsum b)).sub ((summable_nat_add_iff k).2 (hsum a))) h1.summable
    refine (hG1 (n + k) a b hab).2.trans (le_of_eq ?_)
    rw [pow_add]; field_simp
  have hsplit : ∀ k, (fun x => ∑' n, G n x) = fun x => ∑ n ∈ Finset.range k, G n x + ∑' n, G (n + k) x := fun k => by
    ext y; exact ((hsum y).sum_add_tsum_nat_add k).symm
  refine ⟨fun x => ∑' n, G n x, fun a b hab => ?_, ?_⟩
  · have := htail 0 a b hab
    simp only [add_zero, pow_zero, div_one, one_mul] at this
    exact ⟨this.1, this.2.trans (by nlinarith)⟩
  ext x
  constructor
  · intro hx
    by_contra hcon
    refine hx ?_
    have hxn : ∀ n, x ∉ t n := fun n h => hcon (mem_iUnion.2 ⟨n, h⟩)
    -- the difference quotients of the series converge uniformly
    have hd : ∀ n, |deriv (G n) x| ≤ 1 / 5 ^ n := fun n => by
      have h1 : LipschitzWith (1 / 5 ^ n) (G n) := LipschitzWith.of_dist_le_mul fun u v => by
        rw [Real.dist_eq, Real.dist_eq]
        push_cast
        rcases le_total u v with h | h
        · have := hG1 n u v h
          rw [abs_sub_comm, abs_of_nonneg this.1, abs_sub_comm, abs_of_nonneg (sub_nonneg.2 h)]; exact this.2
        · have := hG1 n v u h
          rw [abs_of_nonneg this.1, abs_of_nonneg (sub_nonneg.2 h)]; exact this.2
      have h2 := norm_deriv_le_of_lipschitz (x₀ := x) h1
      rw [Real.norm_eq_abs] at h2; push_cast at h2; exact h2
    refine HasDerivAt.differentiableAt (f' := ∑' n, deriv (G n) x) ?_
    rw [hasDerivAt_iff_tendsto_slope]
    have hev : ∀ y, slope (fun x => ∑' n, G n x) x y = ∑' n, slope (G n) x y := fun y => by
      simp only [slope_def_field]
      rw [← (hsum y).tsum_sub (hsum x), tsum_div_const]
    rw [show slope (fun x => ∑' n, G n x) x = fun y => ∑' n, slope (G n) x y from funext hev]
    refine tendsto_tsum_of_dominated_convergence (bound := fun n : ℕ => (1 : ℝ) / 5 ^ n) hgeo.summable
      (fun n => hasDerivAt_iff_tendsto_slope.1 (hderiv n x (hxn n)).hasDerivAt) ?_
    filter_upwards [self_mem_nhdsWithin] with y hy n
    have hy : y ≠ x := hy
    rw [slope_def_field, Real.norm_eq_abs, abs_div, div_le_iff₀ (abs_pos.2 (sub_ne_zero.2 hy))]
    rcases le_total x y with h | h
    · have := hG1 n x y h
      rw [abs_of_nonneg this.1, abs_of_nonneg (sub_nonneg.2 h)]; exact this.2
    · have := hG1 n y x h
      rw [abs_sub_comm, abs_of_nonneg this.1, abs_sub_comm, abs_of_nonneg (sub_nonneg.2 h)]; exact this.2
  · intro hx hdiff
    classical
    have hx' : ∃ n, x ∈ t n := mem_iUnion.1 hx
    let k := Nat.find hx'
    have hk : x ∈ t k := Nat.find_spec hx'
    have hmin : ∀ n < k, x ∉ t n := fun n hn => Nat.find_min hx' hn
    -- the rest of the series from `k` on
    let R : ℝ → ℝ := fun y => ∑' n, G (n + k) y
    have hR : DifferentiableAt ℝ R x := by
      have h1 : R = fun y => (∑' n, G n y) - ∑ n ∈ Finset.range k, G n y := by
        ext y; have := congrFun (hsplit k) y
        rw [this]; simp only [R]; ring
      rw [h1]
      exact hdiff.sub (DifferentiableAt.fun_sum fun n hn => hderiv n x (hmin n (Finset.mem_range.1 hn)))
    have hRG : ∀ a b, R b - R a = G k b - G k a + ((∑' n, G (n + (k + 1)) b) - ∑' n, G (n + (k + 1)) a) := fun a b => by
      have h1 : ∀ y, R y = G k y + ∑' n, G (n + (k + 1)) y := fun y => by
        have := ((summable_nat_add_iff k).2 (hsum y)).tsum_eq_zero_add
        simp only [R]; rw [this, zero_add]
        congr 2; ext n; rw [show n + 1 + k = n + (k + 1) by omega]
      rw [h1, h1]; ring
    have hGF : ∀ a b, G k b - G k a = 1 / 5 ^ k * (F k b - F k a) := fun a b => by simp only [G]; ring
    have h5 : (0 : ℝ) < 1 / 5 ^ k := by positivity
    set e : ℝ := 1 / 5 ^ k with he
    have he1 : (1 : ℝ) / 5 ^ (k + 1) = e / 5 := by rw [he, pow_succ]; field_simp
    obtain ⟨δ, hδ, h6⟩ := straddle hR (show 0 < e / 10 by positivity)
    obtain ⟨⟨a, b, a1, a2, a3, a4⟩, a', b', b1, b2, b3, b4⟩ := hF3 k x hk δ hδ
    have c1 := abs_le.1 (h6 a b a1 a2 a3)
    have c2 := abs_le.1 (h6 a' b' b1 b2 b3)
    rw [hRG, hGF] at c1 c2
    have d1 := htail (k + 1) a b (by linarith)
    have d2 := htail (k + 1) a' b' (by linarith)
    rw [he1] at d1 d2
    have l1 : 0 < b - a := by linarith
    have l2 : 0 < b' - a' := by linarith
    have m1 : e * (F k b - F k a) ≤ e * (1 / 4 * (b - a)) := by gcongr
    have m2 : e * (3 / 4 * (b' - a')) ≤ e * (F k b' - F k a') := by gcongr
    have n1 : deriv R x * (b - a) ≤ (6 / 10 * e) * (b - a) := by nlinarith [c1.1, d1.2]
    have n2 : (65 / 100 * e) * (b' - a') ≤ deriv R x * (b' - a') := by nlinarith [c2.2, d2.1]
    have n1 := le_of_mul_le_mul_right n1 l1
    have n2 := le_of_mul_le_mul_right n2 l2
    linarith

end Null

/-! ## The theorem -/

/-- The sufficiency of Zahorski's condition. -/
theorem sufficiency {A N : Set ℝ} (hA : IsGδ A) (hN : IsGδσ N) (h0 : volume N = 0) :
    ∃ f : ℝ → ℝ, Continuous f ∧ nondiff f = A ∪ N := by
  obtain ⟨f, hf, hfd, hfs⟩ := exists_steep hA
  obtain ⟨L, hL, hLn⟩ := exists_null_union hN h0
  have hLl : ∀ x y, |L y - L x| ≤ 2 * |y - x| := fun x y => by
    rcases le_total x y with h | h
    · have := hL x y h
      rw [abs_of_nonneg this.1, abs_of_nonneg (sub_nonneg.2 h)]; exact this.2
    · have := hL y x h
      rw [abs_sub_comm, abs_of_nonneg this.1, abs_sub_comm, abs_of_nonneg (sub_nonneg.2 h)]; exact this.2
  have hLc : Continuous L := (LipschitzWith.of_dist_le_mul (K := 2) fun x y => by
    rw [Real.dist_eq, Real.dist_eq]; exact_mod_cast hLl y x).continuous
  refine ⟨fun x => f x + L x, hf.add hLc, ?_⟩
  ext x
  constructor
  · intro hx
    by_contra hcon
    have h1 : x ∉ A := fun h => hcon (.inl h)
    have h2 : DifferentiableAt ℝ L x := by
      by_contra h
      exact hcon (.inr (hLn ▸ h))
    exact hx ((hfd x h1).add h2)
  · intro hx hdiff
    by_cases hxA : x ∈ A
    · obtain ⟨C, hC⟩ := hdiff.isBigO_sub.bound
      obtain ⟨δ, hδ, h1⟩ := Metric.eventually_nhds_iff.1 hC
      obtain ⟨m, hm⟩ := exists_pow_lt_of_lt_one hδ (show (1 / 2 : ℝ) < 1 by norm_num)
      rw [one_div_pow] at hm
      obtain ⟨n, hn⟩ := exists_nat_gt (C + 2)
      obtain ⟨y, h2, h3, h4⟩ := hfs x hxA (max m n)
      have h5 : (1 : ℝ) / 2 ^ (max m n) ≤ 1 / 2 ^ m :=
        one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ (by norm_num) (le_max_left _ _))
      have h6 := h1 (y := y) (by rw [Real.dist_eq]; linarith)
      rw [Real.norm_eq_abs, Real.norm_eq_abs] at h6
      have h7 := hLl x y
      have h8 : |f y - f x| ≤ |f y + L y - (f x + L x)| + |L y - L x| := by
        have := abs_sub (f y + L y - (f x + L x)) (L y - L x)
        rwa [show f y + L y - (f x + L x) - (L y - L x) = f y - f x by ring] at this
      have h9 : 0 < |y - x| := abs_pos.2 (sub_ne_zero.2 h2)
      have h10 : (n : ℝ) ≤ ((max m n : ℕ) : ℝ) := by exact_mod_cast le_max_right m n
      have h11 : ((max m n : ℕ) : ℝ) * |y - x| ≤ (C + 2) * |y - x| := by linarith
      have := le_of_mul_le_mul_right h11 h9
      linarith
    · have hxN : x ∈ N := hx.resolve_left hxA
      rw [← hLn] at hxN
      refine hxN ?_
      refine (hdiff.sub (hfd x hxA)).congr_of_eventuallyEq (Eventually.of_forall fun y => ?_)
      change L y = f y + L y - f y; ring

/-- Q8064722, **Zahorski's theorem**: a set `E` of real numbers is the set of points at which some continuous function
`f : ℝ → ℝ` is not differentiable if and only if `E` is the union of a `G_δ` set and a `G_δσ` set of Lebesgue measure zero. -/
theorem zahorski (E : Set ℝ) : (∃ f : ℝ → ℝ, Continuous f ∧ {x | ¬ DifferentiableAt ℝ f x} = E) ↔
    ∃ A N : Set ℝ, IsGδ A ∧ IsGδσ N ∧ volume N = 0 ∧ E = A ∪ N := by
  constructor
  · rintro ⟨f, hf, rfl⟩
    exact necessity hf
  · rintro ⟨A, N, hA, hN, h0, rfl⟩
    exact sufficiency hA hN h0

end Thousand.Zahorski
