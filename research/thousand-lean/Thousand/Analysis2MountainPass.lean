import Thousand.Analysis2Caristi
import Mathlib.Analysis.Calculus.ContDiff.Basic
import Mathlib.Analysis.Calculus.ContDiff.RCLike
import Mathlib.Analysis.Convex.PartitionOfUnity
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Topology.UnitInterval
import Mathlib.Topology.Sequences

/-! # The mountain pass theorem of Ambrosetti and Rabinowitz -/

open Filter Topology Set

namespace Thousand.MountainPass

variable {X : Type*} [NormedAddCommGroup X] [NormedSpace ℝ X]

/-- The Palais–Smale condition: every sequence `u` with `I (u n)` bounded and `I' (u n) → 0` has a convergent
subsequence. -/
def PalaisSmale (I : X → ℝ) : Prop :=
  ∀ u : ℕ → X, (∃ C, ∀ n, |I (u n)| ≤ C) → Tendsto (fun n => fderiv ℝ I (u n)) atTop (𝓝 0) →
    ∃ (x : X) (φ : ℕ → ℕ), StrictMono φ ∧ Tendsto (u ∘ φ) atTop (𝓝 x)

/-- The paths from `0` to `v`. -/
def Paths (v : X) : Set C(unitInterval, X) := {g | g 0 = 0 ∧ g 1 = v}

/-- The maximum of `I` along a path. -/
noncomputable def height (I : X → ℝ) (g : C(unitInterval, X)) : ℝ := ⨆ t, I (g t)

/-- The mountain pass level: the infimum over the paths of the maximum of `I` along the path. -/
noncomputable def level (I : X → ℝ) (v : X) : ℝ := ⨅ g : Paths v, height I g

variable {I : X → ℝ}

lemma bddAbove (hI : Continuous I) (g : C(unitInterval, X)) : BddAbove (range fun t => I (g t)) :=
  (isCompact_range (hI.comp g.continuous)).bddAbove

lemma le_height (hI : Continuous I) (g : C(unitInterval, X)) (t : unitInterval) : I (g t) ≤ height I g :=
  le_ciSup (bddAbove hI g) t

lemma exists_height (hI : Continuous I) (g : C(unitInterval, X)) : ∃ t, I (g t) = height I g := by
  obtain ⟨t, -, ht⟩ := isCompact_univ.exists_isMaxOn univ_nonempty (hI.comp g.continuous).continuousOn
  exact ⟨t, le_antisymm (le_height hI g t) (ciSup_le fun s => ht (mem_univ s))⟩

/-- Every path crosses the sphere, where `I ≥ a`. -/
lemma le_height_of_sphere (hI : Continuous I) {a r : ℝ} (hr : 0 < r) (ha : ∀ u, ‖u‖ = r → a ≤ I u) {v : X}
    (hv : r < ‖v‖) {g : C(unitInterval, X)} (hg : g ∈ Paths v) : a ≤ height I g := by
  obtain ⟨t, ht⟩ : ∃ t, ‖g t‖ = r := by
    have h1 : r ∈ Icc ‖g 0‖ ‖g 1‖ := by rw [hg.1, hg.2, norm_zero]; exact ⟨hr.le, hv.le⟩
    obtain ⟨t, -, ht⟩ := intermediate_value_Icc zero_le_one (f := fun t => ‖g t‖) g.continuous.norm.continuousOn h1
    exact ⟨t, ht⟩
  exact (ha _ ht).trans (le_height hI g t)

/-- The variational step: an almost critical point at which `I` is close to the level. -/
lemma exists_almost_critical [CompleteSpace X] (hI : ContDiff ℝ 1 I) (h0 : I 0 = 0) {a r : ℝ} (ha0 : 0 < a)
    (hr : 0 < r) (ha : ∀ u, ‖u‖ = r → a ≤ I u) {v : X} (hv : r < ‖v‖) (hIv : I v ≤ 0) {ε : ℝ} (hε : 0 < ε) :
    ∃ u, level I v ≤ I u ∧ I u ≤ level I v + ε ∧ ‖fderiv ℝ I u‖ ≤ ε := by
  have hIc := hI.continuous
  have hPc : IsClosed (Paths v) :=
    (isClosed_eq (ContinuousEvalConst.continuous_eval_const 0) continuous_const).inter
      (isClosed_eq (ContinuousEvalConst.continuous_eval_const 1) continuous_const)
  have : CompleteSpace (Paths v) := hPc.completeSpace_coe
  have hne : Nonempty (Paths v) := ⟨⟨⟨fun t => (t : ℝ) • v, by fun_prop⟩, by simp [Paths]⟩⟩
  have hbd : BddBelow (range fun g : Paths v => height I g) :=
    ⟨a, by rintro _ ⟨g, rfl⟩; exact le_height_of_sphere hIc hr ha hv g.2⟩
  have hlsc : LowerSemicontinuous fun g : Paths v => height I g / ε := by
    have h1 : LowerSemicontinuous fun g : Paths v => height I g :=
      lowerSemicontinuous_ciSup (fun g => bddAbove hIc g) fun t =>
        (hIc.comp ((ContinuousEvalConst.continuous_eval_const t).comp continuous_subtypeVal)).lowerSemicontinuous
    intro g y hy
    have h2 := h1 g (y * ε) ((lt_div_iff₀ hε).1 hy)
    filter_upwards [h2] with h hh using (lt_div_iff₀ hε).2 hh
  have hbd' : BddBelow (range fun g : Paths v => height I g / ε) := by
    obtain ⟨m, hm⟩ := hbd
    exact ⟨m / ε, by rintro _ ⟨g, rfl⟩; exact div_le_div_of_nonneg_right (hm ⟨g, rfl⟩) hε.le⟩
  obtain ⟨g₀, hg₀⟩ := exists_lt_of_ciInf_lt (lt_add_of_pos_right (level I v) hε)
  obtain ⟨g, hg1, hg2⟩ := Caristi.ekeland hlsc hbd' g₀
  have hgle : height I g ≤ level I v + ε := by
    have h1 := dist_nonneg.trans hg1
    rw [← sub_div] at h1
    have h2 := mul_nonneg h1 hε.le
    rw [div_mul_cancel₀ _ hε.ne'] at h2
    linarith
  have hgmin : ∀ h : Paths v, height I g - ε * dist g h ≤ height I h := fun h => by
    by_contra hlt
    push Not at hlt
    have h1 : dist g h ≤ height I g / ε - height I h / ε := by
      rw [← sub_div, le_div_iff₀ hε]; linarith
    have h2 := hg2 h h1
    rw [h2, dist_self] at hlt
    linarith
  have hlevel : level I v ≤ height I g := ciInf_le hbd g
  have hpos : 0 < height I g := ha0.trans_le (le_height_of_sphere hIc hr ha hv g.2)
  have hM0 : ∀ t : unitInterval, I ((g : C(unitInterval, X)) t) = height I g → t ≠ 0 ∧ t ≠ 1 := fun t ht => by
    constructor
    · rintro rfl; rw [g.2.1, h0] at ht; linarith
    · rintro rfl; rw [g.2.2] at ht; linarith
  by_contra hcon
  push Not at hcon
  have hbig : ∀ t : unitInterval, I ((g : C(unitInterval, X)) t) = height I g →
      ε < ‖fderiv ℝ I ((g : C(unitInterval, X)) t)‖ := fun t ht =>
    hcon _ (by rw [ht]; exact hlevel) (by rw [ht]; exact hgle)
  have hfd : Continuous fun t : unitInterval => fderiv ℝ I ((g : C(unitInterval, X)) t) :=
    (hI.continuous_fderiv one_ne_zero).comp (g : C(unitInterval, X)).continuous
  -- a continuous field of descent directions
  obtain ⟨w, hw⟩ : ∃ w : C(unitInterval, X), ∀ t, w t ∈ {x : X | ‖x‖ ≤ 1 ∧
      (I ((g : C(unitInterval, X)) t) = height I g → ε < fderiv ℝ I ((g : C(unitInterval, X)) t) x) ∧
      (t = 0 ∨ t = 1 → x = 0)} := by
    refine exists_continuous_forall_mem_convex_of_local_const (fun t => ?_) fun t => ?_
    · rintro x ⟨hx1, hx2, hx3⟩ y ⟨hy1, hy2, hy3⟩ α β hα hβ hαβ
      refine ⟨?_, fun ht => ?_, fun ht => by rw [hx3 ht, hy3 ht]; simp⟩
      · calc ‖α • x + β • y‖ ≤ ‖α • x‖ + ‖β • y‖ := norm_add_le _ _
          _ = α * ‖x‖ + β * ‖y‖ := by rw [norm_smul, norm_smul, Real.norm_of_nonneg hα, Real.norm_of_nonneg hβ]
          _ ≤ α * 1 + β * 1 := by gcongr
          _ = 1 := by linarith
      · rw [map_add, map_smul, map_smul, smul_eq_mul, smul_eq_mul]
        have h1 := hx2 ht
        have h2 := hy2 ht
        rcases hα.eq_or_lt with rfl | hα'
        · rw [zero_add] at hαβ; rw [hαβ]; linarith
        · nlinarith
    · by_cases ht : I ((g : C(unitInterval, X)) t) = height I g
      · obtain ⟨x, hx1, hx2⟩ := (fderiv ℝ I ((g : C(unitInterval, X)) t)).exists_lt_apply_of_lt_opNorm (hbig t ht)
        obtain ⟨y, hy1, hy2⟩ : ∃ y, ‖y‖ ≤ 1 ∧ ε < fderiv ℝ I ((g : C(unitInterval, X)) t) y := by
          rcases le_total 0 (fderiv ℝ I ((g : C(unitInterval, X)) t) x) with h | h
          · exact ⟨x, hx1.le, by rwa [Real.norm_of_nonneg h] at hx2⟩
          · exact ⟨-x, by rw [norm_neg]; exact hx1.le, by rw [map_neg]; rwa [Real.norm_of_nonpos h] at hx2⟩
        refine ⟨y, ?_⟩
        have h1 : ∀ᶠ s in 𝓝 t, ε < fderiv ℝ I ((g : C(unitInterval, X)) s) y :=
          (hfd.clm_apply continuous_const).continuousAt.eventually (lt_mem_nhds hy2)
        filter_upwards [h1, isOpen_ne.mem_nhds (hM0 t ht).1, isOpen_ne.mem_nhds (hM0 t ht).2] with s hs h2 h3
        exact ⟨hy1, fun _ => hs, fun h => absurd h (by rintro (h | h); exacts [h2 h, h3 h])⟩
      · refine ⟨0, ?_⟩
        have h1 : IsOpen {s | I ((g : C(unitInterval, X)) s) ≠ height I g} :=
          isOpen_ne_fun (hIc.comp (g : C(unitInterval, X)).continuous) continuous_const
        filter_upwards [h1.mem_nhds ht] with s hs
        exact ⟨by simp, fun h => absurd h hs, fun _ => rfl⟩
  -- the deformed paths and their maximum points
  let δ : ℕ → ℝ := fun n => 1 / ((n : ℝ) + 1)
  have hδ : ∀ n, 0 < δ n := fun n => by positivity
  have hδ0 : Tendsto δ atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  let h : ℕ → Paths v := fun n => ⟨(g : C(unitInterval, X)) - δ n • w, by
    constructor
    · change (g : C(unitInterval, X)) 0 - δ n • w 0 = 0
      rw [(hw 0).2.2 (Or.inl rfl), g.2.1, smul_zero, sub_zero]
    · change (g : C(unitInterval, X)) 1 - δ n • w 1 = v
      rw [(hw 1).2.2 (Or.inr rfl), g.2.2, smul_zero, sub_zero]⟩
  have hdist : ∀ n, dist g (h n) ≤ δ n := fun n => by
    change dist (g : C(unitInterval, X)) ((g : C(unitInterval, X)) - δ n • w) ≤ δ n
    rw [dist_eq_norm, sub_sub_cancel, norm_smul, Real.norm_of_nonneg (hδ n).le]
    exact mul_le_of_le_one_right (hδ n).le ((ContinuousMap.norm_le _ zero_le_one).2 fun t => (hw t).1)
  choose t ht using fun n => exists_height hIc (h n : C(unitInterval, X))
  obtain ⟨τ, φ, hφ, hlim⟩ := CompactSpace.tendsto_subseq t
  have hδφ : Tendsto (fun n => δ (φ n)) atTop (𝓝 0) := hδ0.comp hφ.tendsto_atTop
  have hgt : Tendsto (fun n => (g : C(unitInterval, X)) (t (φ n))) atTop (𝓝 ((g : C(unitInterval, X)) τ)) :=
    ((g : C(unitInterval, X)).continuous.tendsto τ).comp hlim
  have hwt : Tendsto (fun n => w (t (φ n))) atTop (𝓝 (w τ)) := (w.continuous.tendsto τ).comp hlim
  have hht : Tendsto (fun n => (g : C(unitInterval, X)) (t (φ n)) - δ (φ n) • w (t (φ n))) atTop
      (𝓝 ((g : C(unitInterval, X)) τ)) := by simpa using hgt.sub (hδφ.smul hwt)
  have hkey : ∀ n, height I g - ε * δ (φ n) ≤ I ((g : C(unitInterval, X)) (t (φ n)) - δ (φ n) • w (t (φ n))) :=
    fun n => by
      have h1 := hgmin (h (φ n))
      rw [← ht (φ n)] at h1
      have h2 : ε * dist g (h (φ n)) ≤ ε * δ (φ n) := by gcongr; exact hdist _
      change _ ≤ I (((h (φ n) : Paths v) : C(unitInterval, X)) (t (φ n)))
      linarith
  have hτ : I ((g : C(unitInterval, X)) τ) = height I g := by
    refine le_antisymm (le_height hIc _ _) ?_
    refine le_of_tendsto_of_tendsto' ?_ ((hIc.tendsto _).comp hht) hkey
    simpa using (hδφ.const_mul ε).const_sub (height I g)
  -- strict differentiability at the limit point
  have hstrict : HasStrictFDerivAt I (fderiv ℝ I ((g : C(unitInterval, X)) τ)) ((g : C(unitInterval, X)) τ) :=
    hI.contDiffAt.hasStrictFDerivAt (hI.differentiable one_ne_zero _).hasFDerivAt one_ne_zero
  have hslope : Tendsto (fun n => (δ (φ n))⁻¹ * (I ((g : C(unitInterval, X)) (t (φ n)) - δ (φ n) • w (t (φ n))) -
      I ((g : C(unitInterval, X)) (t (φ n))))) atTop (𝓝 (-(fderiv ℝ I ((g : C(unitInterval, X)) τ) (w τ)))) := by
    have h1 := hstrict.isLittleO.comp_tendsto (hht.prodMk_nhds hgt)
    have h2 : (fun n => I ((g : C(unitInterval, X)) (t (φ n)) - δ (φ n) • w (t (φ n))) -
        I ((g : C(unitInterval, X)) (t (φ n))) +
          δ (φ n) * fderiv ℝ I ((g : C(unitInterval, X)) τ) (w (t (φ n)))) =o[atTop] fun n => δ (φ n) := by
      refine (h1.congr_left fun n => ?_).trans_isBigO ?_
      · simp only [Function.comp_apply]
        rw [sub_sub_cancel_left, map_neg, map_smul, smul_eq_mul, sub_neg_eq_add]
      · refine Asymptotics.IsBigO.of_bound 1 (Eventually.of_forall fun n => ?_)
        simp only [Function.comp_apply]
        rw [sub_sub_cancel_left, norm_neg, norm_smul, mul_comm]
        gcongr; exact (hw _).1
    have h3 := h2.tendsto_div_nhds_zero
    have h4 : Tendsto (fun n => fderiv ℝ I ((g : C(unitInterval, X)) τ) (w (t (φ n)))) atTop
        (𝓝 (fderiv ℝ I ((g : C(unitInterval, X)) τ) (w τ))) := ((fderiv ℝ I _).continuous.tendsto _).comp hwt
    have h5 := h3.sub h4
    rw [zero_sub] at h5
    refine h5.congr fun n => ?_
    have := (hδ (φ n)).ne'
    field_simp
    ring
  have h1 : -ε ≤ -(fderiv ℝ I ((g : C(unitInterval, X)) τ) (w τ)) := by
    refine ge_of_tendsto' hslope fun n => ?_
    have h2 := hkey n
    have h3 := le_height hIc (g : C(unitInterval, X)) (t (φ n))
    rw [← div_eq_inv_mul, le_div_iff₀ (hδ _)]
    linarith
  have h2 := (hw τ).2.1 hτ
  linarith

/-- Q6925496, **mountain pass theorem** (Ambrosetti, Rabinowitz): let `I` be a continuously differentiable
functional on a real Banach space (for instance a Hilbert space) satisfying the Palais–Smale condition, with
`I 0 = 0`, `I u ≥ a > 0` on the sphere `‖u‖ = r`, and `I v ≤ 0` for some `v` with `‖v‖ > r`. Let `c` be the
infimum over the continuous paths `g` from `0` to `v` of the maximum of `I` along `g`. Then `c ≥ a` and `c` is
a critical value of `I`: there is `u` with `I u = c` and `I' u = 0`. -/
theorem mountain_pass [CompleteSpace X] (hI : ContDiff ℝ 1 I) (hPS : PalaisSmale I) (h0 : I 0 = 0) {a r : ℝ}
    (ha0 : 0 < a) (hr : 0 < r) (ha : ∀ u, ‖u‖ = r → a ≤ I u) {v : X} (hv : r < ‖v‖) (hIv : I v ≤ 0) :
    a ≤ level I v ∧ ∃ u, I u = level I v ∧ fderiv ℝ I u = 0 := by
  have hne : Nonempty (Paths v) := ⟨⟨⟨fun t => (t : ℝ) • v, by fun_prop⟩, by simp [Paths]⟩⟩
  refine ⟨le_ciInf fun g => le_height_of_sphere hI.continuous hr ha hv g.2, ?_⟩
  have hδ0 : Tendsto (fun n : ℕ => 1 / ((n : ℝ) + 1)) atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  choose u hu1 hu2 hu3 using fun n : ℕ =>
    exists_almost_critical hI h0 ha0 hr ha hv hIv (ε := 1 / ((n : ℝ) + 1)) (by positivity)
  have hle1 : ∀ n : ℕ, 1 / ((n : ℝ) + 1) ≤ 1 := fun n => by
    rw [div_le_one (by positivity)]; linarith [(Nat.cast_nonneg n : (0 : ℝ) ≤ n)]
  have hd : Tendsto (fun n => fderiv ℝ I (u n)) atTop (𝓝 0) := squeeze_zero_norm hu3 hδ0
  have hlimI : Tendsto (fun n => I (u n)) atTop (𝓝 (level I v)) :=
    tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds (by simpa using hδ0.const_add (level I v)) hu1 hu2
  obtain ⟨x, φ, hφ, hx⟩ := hPS u ⟨|level I v| + 1, fun n => abs_le.2
    ⟨by have := neg_abs_le (level I v); linarith [hu1 n],
      by have := le_abs_self (level I v); linarith [hu2 n, hle1 n]⟩⟩ hd
  exact ⟨x, tendsto_nhds_unique ((hI.continuous.tendsto x).comp hx) (hlimI.comp hφ.tendsto_atTop),
    tendsto_nhds_unique (((hI.continuous_fderiv one_ne_zero).tendsto x).comp hx) (hd.comp hφ.tendsto_atTop)⟩

end Thousand.MountainPass
