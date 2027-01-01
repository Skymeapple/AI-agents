import Mathlib

/-!
# Improper integrals (entries 52, 53, 54)

The integral `∫_a^b f` is improper at `b ∈ (a, +∞]`. The endpoint `b` is an extended real number, so
that the cases `b = +∞` and `b` finite are treated together. Improper integrals at a left endpoint
`a ∈ [-∞, b)` reduce to this case by `x ↦ -x` (`hasImproperIntegralLeft_iff_neg`), and integrals improper
at both ends are defined with an intermediate point (`HasImproperIntegral₂`).
-/

open Filter Topology Set MeasureTheory intervalIntegral Asymptotics

namespace Undergrad.Improper

set_option linter.unusedSectionVars false

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] {f : ℝ → E} {g : ℝ → ℝ} {a : ℝ}
  {b : EReal}

/-- The filter on `ℝ` describing `x → b` with `x < b`, where `b` may be `+∞`. -/
noncomputable def leftLim (b : EReal) : Filter ℝ := comap Real.toEReal (𝓝[<] b)

theorem leftLim_top : leftLim ⊤ = atTop := by
  ext s
  simp only [leftLim, mem_comap, mem_atTop_sets]
  constructor
  · rintro ⟨t, ht, hts⟩
    obtain ⟨u, hu, hut⟩ := (mem_nhdsLT_iff_exists_Ioo_subset' bot_lt_top).1 ht
    obtain ⟨c, hc1, hc2⟩ := EReal.lt_iff_exists_real_btwn.1 hu
    exact ⟨c, fun x hx ↦ hts (hut ⟨hc1.trans_le (by exact_mod_cast hx), EReal.coe_lt_top x⟩)⟩
  · rintro ⟨c, hc⟩
    refine ⟨Ioo c ⊤, Ioo_mem_nhdsLT (EReal.coe_lt_top c), fun x hx ↦ hc x ?_⟩
    exact_mod_cast (show (c : EReal) < x from hx.1).le

theorem leftLim_coe (b : ℝ) : leftLim b = 𝓝[<] b := by
  rw [leftLim, nhdsWithin, comap_inf, comap_principal, ← EReal.isOpenEmbedding_coe.isInducing.nhds_eq_comap]
  congr 2
  ext x
  simp

/-- "For all `x < b` close enough to `b`". -/
theorem eventually_leftLim (hab : (a : EReal) < b) {p : ℝ → Prop} :
    (∀ᶠ x in leftLim b, p x) ↔
      ∃ c : ℝ, a ≤ c ∧ (c : EReal) < b ∧ ∀ x : ℝ, c ≤ x → (x : EReal) < b → p x := by
  rw [leftLim, eventually_comap]
  constructor
  · intro h
    obtain ⟨u, hu, hut⟩ := (mem_nhdsLT_iff_exists_Ioo_subset' hab).1 h
    obtain ⟨c, hc1, hc2⟩ := EReal.lt_iff_exists_real_btwn.1 (max_lt hu hab)
    refine ⟨c, by exact_mod_cast ((le_max_right _ _).trans_lt hc1).le, hc2, fun x hx hxb ↦ ?_⟩
    exact hut ⟨((le_max_left _ _).trans_lt hc1).trans_le (by exact_mod_cast hx), hxb⟩ x rfl
  · rintro ⟨c, -, hcb, hc⟩
    filter_upwards [Ioo_mem_nhdsLT hcb] with y hy x hx
    subst hx
    exact hc x (by exact_mod_cast hy.1.le) hy.2

theorem leftLim_neBot (hab : (a : EReal) < b) : (leftLim b).NeBot := by
  rw [← frequently_true_iff_neBot, Filter.Frequently, eventually_leftLim hab]
  rintro ⟨c, -, hcb, hc⟩
  exact hc c le_rfl hcb trivial

/-- `f` is integrable on every segment `[a, x]` with `a ≤ x < b`. This holds for instance when `f` is
(piecewise) continuous on `[a, b)`. -/
def LocallyIntegrableOnLeft (f : ℝ → E) (a : ℝ) (b : EReal) : Prop :=
  ∀ x : ℝ, a ≤ x → (x : EReal) < b → IntervalIntegrable f volume a x

/-- Entry 52. The improper integral `∫_a^b f`, with `a < b ≤ +∞`, converges and has value `L`: `f` is
integrable on `[a, x]` for `a ≤ x < b`, and `∫_a^x f` tends to `L` as `x` tends to `b`. -/
structure HasImproperIntegral (f : ℝ → E) (a : ℝ) (b : EReal) (L : E) : Prop where
  lt : (a : EReal) < b
  locInt : LocallyIntegrableOnLeft f a b
  tendsto : Tendsto (fun x ↦ ∫ t in a..x, f t) (leftLim b) (𝓝 L)

/-- Entry 52. The improper integral `∫_a^b f` converges. -/
def Converges (f : ℝ → E) (a : ℝ) (b : EReal) : Prop := ∃ L, HasImproperIntegral f a b L

theorem HasImproperIntegral.unique {L L' : E}
    (h : HasImproperIntegral f a b L) (h' : HasImproperIntegral f a b L') : L = L' :=
  have := leftLim_neBot h.lt
  tendsto_nhds_unique h.tendsto h'.tendsto

/-- Entry 52, the case `b = +∞`. -/
theorem hasImproperIntegral_top_iff {L : E} : HasImproperIntegral f a ⊤ L ↔
    (∀ x ≥ a, IntervalIntegrable f volume a x) ∧
      Tendsto (fun x ↦ ∫ t in a..x, f t) atTop (𝓝 L) := by
  rw [← leftLim_top]
  exact ⟨fun h ↦ ⟨fun x hx ↦ h.2 x hx (EReal.coe_lt_top x), h.3⟩,
    fun h ↦ ⟨EReal.coe_lt_top a, fun x hx _ ↦ h.1 x hx, h.2⟩⟩

/-- Entry 52, the case of a finite endpoint `b`. -/
theorem hasImproperIntegral_coe_iff {b : ℝ} {L : E} : HasImproperIntegral f a b L ↔
    a < b ∧ (∀ x ∈ Ico a b, IntervalIntegrable f volume a x) ∧
      Tendsto (fun x ↦ ∫ t in a..x, f t) (𝓝[<] b) (𝓝 L) := by
  rw [← leftLim_coe]
  exact ⟨fun h ↦ ⟨by exact_mod_cast h.1, fun x hx ↦ h.2 x hx.1 (by exact_mod_cast hx.2), h.3⟩,
    fun h ↦ ⟨by exact_mod_cast h.1, fun x hx hx' ↦ h.2.1 x ⟨hx, by exact_mod_cast hx'⟩, h.2.2⟩⟩

theorem LocallyIntegrableOnLeft.intervalIntegrable (h : LocallyIntegrableOnLeft f a b) {x y : ℝ}
    (hx : a ≤ x) (hxb : (x : EReal) < b) (hy : a ≤ y) (hyb : (y : EReal) < b) :
    IntervalIntegrable f volume x y :=
  (h x hx hxb).symm.trans (h y hy hyb)

/-- Entry 52. Cauchy criterion: `∫_a^b f` converges if and only if `∫_x^y f` is arbitrarily small for
`x ≤ y` close to `b`. -/
theorem converges_iff_cauchy [CompleteSpace E] (hab : (a : EReal) < b)
    (hf : LocallyIntegrableOnLeft f a b) :
    Converges f a b ↔ ∀ ε > 0, ∃ c : ℝ, a ≤ c ∧ (c : EReal) < b ∧
      ∀ x y : ℝ, c ≤ x → x ≤ y → (y : EReal) < b → ‖∫ t in x..y, f t‖ < ε := by
  have := leftLim_neBot hab
  have hsub : ∀ x y : ℝ, a ≤ x → x ≤ y → (y : EReal) < b →
      (∫ t in a..y, f t) - ∫ t in a..x, f t = ∫ t in x..y, f t := fun x y hx hxy hy ↦
    integral_interval_sub_left (hf y (hx.trans hxy) hy)
      (hf x hx (lt_of_le_of_lt (by exact_mod_cast hxy) hy))
  constructor
  · rintro ⟨L, hL⟩ ε hε
    obtain ⟨c, hac, hcb, hc⟩ := (eventually_leftLim hab).1
      (hL.tendsto.eventually (Metric.ball_mem_nhds L (half_pos hε)))
    refine ⟨c, hac, hcb, fun x y hx hxy hy ↦ ?_⟩
    have h1 := hc x hx (lt_of_le_of_lt (by exact_mod_cast hxy) hy)
    have h2 := hc y (hx.trans hxy) hy
    rw [← hsub x y (hac.trans hx) hxy hy, ← dist_eq_norm]
    calc _ ≤ _ := dist_triangle_right _ _ L
      _ < ε / 2 + ε / 2 := add_lt_add h2 h1
      _ = ε := add_halves ε
  · intro h
    have hc : Cauchy (map (fun x ↦ ∫ t in a..x, f t) (leftLim b)) := by
      refine Metric.cauchy_iff.2 ⟨inferInstance, fun ε hε ↦ ?_⟩
      obtain ⟨c, hac, hcb, hc⟩ := h ε hε
      refine ⟨_, image_mem_map ((eventually_leftLim (p := fun x ↦ c ≤ x ∧ (x : EReal) < b)
        hab).2 ⟨c, hac, hcb, fun x hx hxb ↦ ⟨hx, hxb⟩⟩), ?_⟩
      rintro _ ⟨x, ⟨hx, hxb⟩, rfl⟩ _ ⟨y, ⟨hy, hyb⟩, rfl⟩
      rcases le_total x y with hxy | hxy
      · rw [dist_comm, dist_eq_norm]
        simpa only [hsub x y (hac.trans hx) hxy hyb] using hc x y hx hxy hyb
      · rw [dist_eq_norm]
        simpa only [hsub y x (hac.trans hy) hxy hxb] using hc y x hy hxy hxb
    obtain ⟨L, hL⟩ := CompleteSpace.complete hc
    exact ⟨L, hab, hf, hL⟩

/-- Domination. If `‖f‖ ≤ g` near `b` and `∫_a^b g` converges, then `∫_a^b f` converges. -/
theorem converges_of_norm_le [CompleteSpace E] (hab : (a : EReal) < b)
    (hf : LocallyIntegrableOnLeft f a b) (hfg : ∀ᶠ x in leftLim b, ‖f x‖ ≤ g x)
    (hg : Converges g a b) : Converges f a b := by
  have hgi : LocallyIntegrableOnLeft g a b := hg.choose_spec.locInt
  rw [converges_iff_cauchy hab hf]
  intro ε hε
  obtain ⟨c, hac, hcb, hc⟩ := (converges_iff_cauchy hab hgi).1 hg ε hε
  obtain ⟨d, had, hdb, hd⟩ := (eventually_leftLim hab).1 hfg
  refine ⟨max c d, hac.trans (le_max_left _ _), ?_, fun x y hx hxy hy ↦ ?_⟩
  · rcases max_choice c d with h | h <;> rw [h] <;> assumption
  have hxb : (x : EReal) < b := lt_of_le_of_lt (by exact_mod_cast hxy) hy
  have hax : a ≤ x := hac.trans ((le_max_left _ _).trans hx)
  have h1 : ‖∫ t in x..y, f t‖ ≤ ∫ t in x..y, g t := by
    refine norm_integral_le_of_norm_le hxy (ae_of_all _ fun t ht ↦ ?_)
      (hgi.intervalIntegrable hax hxb (hax.trans hxy) hy)
    exact hd t ((le_max_right _ _).trans (hx.trans ht.1.le))
      (lt_of_le_of_lt (by exact_mod_cast ht.2) hy)
  exact (h1.trans (le_abs_self _)).trans_lt (hc x y ((le_max_left _ _).trans hx) hxy hy)

/-- Entry 53. `∫_a^b f` converges absolutely: `f` is locally integrable and `∫_a^b ‖f‖` converges. -/
def ConvergesAbsolutely (f : ℝ → E) (a : ℝ) (b : EReal) : Prop :=
  LocallyIntegrableOnLeft f a b ∧ Converges (fun x ↦ ‖f x‖) a b

/-- Entry 53. An absolutely convergent improper integral converges. -/
theorem ConvergesAbsolutely.converges [CompleteSpace E] (hab : (a : EReal) < b)
    (h : ConvergesAbsolutely f a b) : Converges f a b :=
  converges_of_norm_le hab h.1 (Eventually.of_forall fun _ ↦ le_rfl) h.2

instance : (leftLim b).IsCountablyGenerated := by unfold leftLim; infer_instance

/-- Entry 53. The improper integral `∫_a^b f` converges absolutely if and only if `f` is Lebesgue
integrable on `(a, b)`. -/
theorem convergesAbsolutely_iff_integrableOn (hab : (a : EReal) < b) :
    ConvergesAbsolutely f a b ↔ IntegrableOn f {x : ℝ | a < x ∧ (x : EReal) < b} := by
  have := leftLim_neBot hab
  have hms : MeasurableSet {x : ℝ | a < x ∧ (x : EReal) < b} :=
    measurableSet_Ioi.inter (measurable_coe_real_ereal measurableSet_Iio)
  have hsub : ∀ x : ℝ, (x : EReal) < b → Ioc a x ⊆ {x : ℝ | a < x ∧ (x : EReal) < b} :=
    fun x hx t ht ↦ ⟨ht.1, lt_of_le_of_lt (by exact_mod_cast ht.2) hx⟩
  have hev : ∀ᶠ x in leftLim b, a ≤ x ∧ (x : EReal) < b :=
    (eventually_leftLim hab).2 ⟨a, le_rfl, hab, fun x hx hxb ↦ ⟨hx, hxb⟩⟩
  have hcov : AECover (volume.restrict {x : ℝ | a < x ∧ (x : EReal) < b}) (leftLim b)
      (fun x ↦ Ioc a x) := by
    refine ⟨(ae_restrict_iff' hms).2 (ae_of_all _ fun t ht ↦ ?_), fun _ ↦ measurableSet_Ioc⟩
    exact (eventually_leftLim hab).2 ⟨t, ht.1.le, ht.2, fun x hx _ ↦ ⟨ht.1, hx⟩⟩
  constructor
  · rintro ⟨hf, L, hL⟩
    have hint : ∀ᶠ x in leftLim b, (Ioc a x) ∩ {x : ℝ | a < x ∧ (x : EReal) < b} = Ioc a x := by
      filter_upwards [hev] with x hx
      exact inter_eq_left.2 (hsub x hx.2)
    -- replace the exhausting family by one contained in the interval
    classical
    let φ : ℝ → Set ℝ := fun x ↦ if (x : EReal) < b then Ioc a x else ∅
    have hφ : AECover (volume.restrict {x : ℝ | a < x ∧ (x : EReal) < b}) (leftLim b) φ := by
      refine ⟨(ae_restrict_iff' hms).2 (ae_of_all _ fun t ht ↦ ?_), fun x ↦ ?_⟩
      · refine (eventually_leftLim hab).2 ⟨t, ht.1.le, ht.2, fun x hx hxb ↦ ?_⟩
        simp only [φ, hxb, ite_true]
        exact ⟨ht.1, hx⟩
      · by_cases h : (x : EReal) < b <;> simp [φ, h]
    refine hφ.integrable_of_integral_norm_tendsto L (fun x ↦ ?_) ?_
    · by_cases h : (x : EReal) < b
      · simp only [φ, h, ite_true]
        rw [IntegrableOn, Measure.restrict_restrict measurableSet_Ioc, inter_eq_left.2 (hsub x h)]
        rcases le_total a x with hax | hax
        · exact (intervalIntegrable_iff_integrableOn_Ioc_of_le hax).1 (hf x hax h)
        · simp [Ioc_eq_empty_of_le hax]
      · simp [φ, h]
    · refine hL.tendsto.congr' ?_
      filter_upwards [hev] with x hx
      simp only [φ, hx.2, ite_true]
      rw [Measure.restrict_restrict measurableSet_Ioc, inter_eq_left.2 (hsub x hx.2),
        integral_of_le hx.1]
  · intro h
    have hf : LocallyIntegrableOnLeft f a b := fun x hax hxb ↦
      (intervalIntegrable_iff_integrableOn_Ioc_of_le hax).2 (h.mono_set (hsub x hxb))
    refine ⟨hf, ∫ x in {x : ℝ | a < x ∧ (x : EReal) < b}, ‖f x‖, hab, fun x hx hxb ↦ (hf x hx hxb).norm,
      ?_⟩
    refine (hcov.integral_tendsto_of_countably_generated h.norm).congr' ?_
    filter_upwards [hev] with x hx
    rw [Measure.restrict_restrict measurableSet_Ioc, inter_eq_left.2 (hsub x hx.2),
      integral_of_le hx.1]

/-- Entry 52. If `f` is Lebesgue integrable on `(a, b)`, the improper integral converges to the Lebesgue
integral. -/
theorem hasImproperIntegral_of_integrableOn (hab : (a : EReal) < b)
    (h : IntegrableOn f {x : ℝ | a < x ∧ (x : EReal) < b}) :
    HasImproperIntegral f a b (∫ x in {x : ℝ | a < x ∧ (x : EReal) < b}, f x) := by
  have hms : MeasurableSet {x : ℝ | a < x ∧ (x : EReal) < b} :=
    measurableSet_Ioi.inter (measurable_coe_real_ereal measurableSet_Iio)
  have hsub : ∀ x : ℝ, (x : EReal) < b → Ioc a x ⊆ {x : ℝ | a < x ∧ (x : EReal) < b} :=
    fun x hx t ht ↦ ⟨ht.1, lt_of_le_of_lt (by exact_mod_cast ht.2) hx⟩
  refine ⟨hab, ((convergesAbsolutely_iff_integrableOn hab).2 h).1, ?_⟩
  have hcov : AECover (volume.restrict {x : ℝ | a < x ∧ (x : EReal) < b}) (leftLim b)
      (fun x ↦ Ioc a x) := by
    refine ⟨(ae_restrict_iff' hms).2 (ae_of_all _ fun t ht ↦ ?_), fun _ ↦ measurableSet_Ioc⟩
    exact (eventually_leftLim hab).2 ⟨t, ht.1.le, ht.2, fun x hx _ ↦ ⟨ht.1, hx⟩⟩
  refine (hcov.integral_tendsto_of_countably_generated h).congr' ?_
  filter_upwards [(eventually_leftLim (p := fun x ↦ a ≤ x ∧ (x : EReal) < b) hab).2
    ⟨a, le_rfl, hab, fun x hx hxb ↦ ⟨hx, hxb⟩⟩] with x hx
  rw [Measure.restrict_restrict measurableSet_Ioc, inter_eq_left.2 (hsub x hx.2), integral_of_le hx.1]

section TwoSided

variable {a b : EReal} {c c' : ℝ}

/-- The filter on `ℝ` describing `x → a` with `x > a`, where `a` may be `-∞`. -/
noncomputable def rightLim (a : EReal) : Filter ℝ := comap Real.toEReal (𝓝[>] a)

theorem map_neg_leftLim (a : EReal) : map (fun x : ℝ ↦ -x) (leftLim (-a)) = rightLim a := by
  have h1 : comap (fun x : ℝ ↦ -x) (rightLim a) = leftLim (-a) := by
    rw [rightLim, leftLim, comap_comap]
    have h2 : Real.toEReal ∘ (fun x : ℝ ↦ -x) = (fun y : EReal ↦ -y) ∘ Real.toEReal := by
      ext x; simp
    rw [h2, ← comap_comap]
    congr 1
    have h3 := (Homeomorph.neg EReal).comap_nhds_eq a
    have h4 : (Homeomorph.neg EReal : EReal → EReal) = fun y ↦ -y := rfl
    have h5 : (Homeomorph.neg EReal).symm a = -a := rfl
    rw [h4, h5] at h3
    rw [nhdsWithin, nhdsWithin, comap_inf, comap_principal, h3]
    congr 2
    ext y
    simp [EReal.lt_neg_comm]
  rw [← h1, map_comap_of_surjective neg_surjective]

/-- Entry 52. The integral `∫_a^c f`, improper at the left endpoint `a ∈ [-∞, c)`, converges and has value
`L`: `f` is integrable on `[x, c]` for `a < x ≤ c`, and `∫_x^c f` tends to `L` as `x` tends to `a`. -/
structure HasImproperIntegralLeft (f : ℝ → E) (a : EReal) (c : ℝ) (L : E) : Prop where
  lt : a < c
  locInt : ∀ x : ℝ, x ≤ c → a < x → IntervalIntegrable f volume x c
  tendsto : Tendsto (fun x ↦ ∫ t in x..c, f t) (rightLim a) (𝓝 L)

/-- Entry 52. The change of variable `t ↦ -t` exchanges the integrals improper at the left endpoint and
the integrals improper at the right endpoint. -/
theorem hasImproperIntegralLeft_iff_neg {L : E} :
    HasImproperIntegralLeft f a c L ↔ HasImproperIntegral (fun t ↦ f (-t)) (-c) (-a) L := by
  have hlim : Tendsto (fun x ↦ ∫ t in x..c, f t) (rightLim a) (𝓝 L) ↔
      Tendsto (fun x ↦ ∫ t in (-c)..x, f (-t)) (leftLim (-a)) (𝓝 L) := by
    rw [← map_neg_leftLim, tendsto_map'_iff]
    refine tendsto_congr fun x ↦ ?_
    simp only [Function.comp]
    rw [intervalIntegral.integral_comp_neg, neg_neg]
  have hint : ∀ x : ℝ, IntervalIntegrable (fun t ↦ f (-t)) volume (-c) (-x) ↔
      IntervalIntegrable f volume x c := fun x ↦ by
    rw [IntervalIntegrable.iff_comp_neg (f := f) (a := x) (b := c)]
    exact ⟨fun h ↦ h.symm, fun h ↦ h.symm⟩
  constructor
  · rintro ⟨h1, h2, h3⟩
    refine ⟨by simpa using h1, fun x hx hxb ↦ ?_, hlim.1 h3⟩
    have h4 := (hint (-x)).2 (h2 (-x) (by linarith) (by
      rw [EReal.coe_neg]; exact EReal.lt_neg_comm.1 hxb))
    rwa [neg_neg] at h4
  · rintro ⟨h1, h2, h3⟩
    refine ⟨by simpa using h1, fun x hx hxb ↦ ?_, hlim.2 h3⟩
    exact (hint x).1 (h2 (-x) (by linarith) (by simpa using hxb))

/-- Change of the regular endpoint. -/
theorem HasImproperIntegral.change_left {L : E} (h : HasImproperIntegral f c b L) (hc : (c' : EReal) < b)
    (hi : IntervalIntegrable f volume c' c) :
    HasImproperIntegral f c' b ((∫ t in c'..c, f t) + L) := by
  have hloc : LocallyIntegrableOnLeft f c' b := fun x hx hxb ↦ by
    rcases le_total c x with hcx | hcx
    · exact hi.trans (h.locInt x hcx hxb)
    · exact hi.mono_set (by
        rw [uIcc_of_le hx, uIcc_of_le (hx.trans hcx)]; exact Icc_subset_Icc_right hcx)
  refine ⟨hc, hloc, (h.tendsto.const_add _).congr' ?_⟩
  refine (eventually_leftLim h.lt).2 ⟨c, le_rfl, h.lt, fun x hx hxb ↦ ?_⟩
  exact integral_add_adjacent_intervals hi (h.locInt x hx hxb)

theorem HasImproperIntegralLeft.change_right {L : E} (h : HasImproperIntegralLeft f a c L)
    (hc : a < c') (hi : IntervalIntegrable f volume c c') :
    HasImproperIntegralLeft f a c' (L + ∫ t in c..c', f t) := by
  have h1 := hasImproperIntegralLeft_iff_neg.1 h
  have h2 := h1.change_left (c' := -c') (by simpa using hc)
    ((IntervalIntegrable.iff_comp_neg (f := f) (a := c) (b := c')).1 hi).symm
  rw [hasImproperIntegralLeft_iff_neg]
  convert! h2 using 1
  rw [intervalIntegral.integral_comp_neg, neg_neg, neg_neg, add_comm]

/-- Entry 52. The integral `∫_a^b f`, `-∞ ≤ a < b ≤ +∞`, improper at both ends, converges and has value
`L`: for some `c ∈ (a, b)` the integrals `∫_a^c f` and `∫_c^b f` both converge, and `L` is the sum of their
values. -/
def HasImproperIntegral₂ (f : ℝ → E) (a b : EReal) (L : E) : Prop :=
  ∃ c : ℝ, ∃ L₁ L₂, HasImproperIntegralLeft f a c L₁ ∧ HasImproperIntegral f c b L₂ ∧ L = L₁ + L₂

/-- Entry 52. The convergence and the value of an integral improper at both ends do not depend on the
intermediate point `c`. -/
theorem hasImproperIntegral₂_iff {L : E} (hac : a < c) (hcb : (c : EReal) < b) :
    HasImproperIntegral₂ f a b L ↔
      ∃ L₁ L₂, HasImproperIntegralLeft f a c L₁ ∧ HasImproperIntegral f c b L₂ ∧ L = L₁ + L₂ := by
  refine ⟨?_, fun h ↦ ⟨c, h⟩⟩
  rintro ⟨d, L₁, L₂, h1, h2, rfl⟩
  have hi : IntervalIntegrable f volume c d := by
    rcases le_total c d with h | h
    · exact h1.locInt c h hac
    · exact (h2.locInt c h hcb).symm
  refine ⟨_, _, h1.change_right hac hi.symm, h2.change_left hcb hi, ?_⟩
  rw [integral_symm c d]
  abel

theorem HasImproperIntegral₂.unique {L L' : E} (h : HasImproperIntegral₂ f a b L)
    (h' : HasImproperIntegral₂ f a b L') : L = L' := by
  obtain ⟨c, L₁, L₂, h1, h2, rfl⟩ := h
  obtain ⟨M₁, M₂, h3, h4, rfl⟩ := (hasImproperIntegral₂_iff h1.lt h2.lt).1 h'
  rw [h2.unique h4, (hasImproperIntegralLeft_iff_neg.1 h1).unique
    (hasImproperIntegralLeft_iff_neg.1 h3)]

end TwoSided

section Comparison

variable {f g : ℝ → ℝ}

/-- Entry 54. Comparison test: if `0 ≤ f ≤ g` on `[a, b)` and `∫_a^b g` converges, then `∫_a^b f`
converges, and `∫_a^b f ≤ ∫_a^b g`. -/
theorem comparison_test (hab : (a : EReal) < b) (hf : LocallyIntegrableOnLeft f a b)
    (hfg : ∀ x : ℝ, a ≤ x → (x : EReal) < b → 0 ≤ f x ∧ f x ≤ g x) {M : ℝ}
    (hg : HasImproperIntegral g a b M) : ∃ L ≤ M, HasImproperIntegral f a b L := by
  have := leftLim_neBot hab
  obtain ⟨L, hL⟩ : Converges f a b := by
    refine converges_of_norm_le hab hf ?_ ⟨M, hg⟩
    refine (eventually_leftLim hab).2 ⟨a, le_rfl, hab, fun x hx hxb ↦ ?_⟩
    rw [Real.norm_of_nonneg (hfg x hx hxb).1]
    exact (hfg x hx hxb).2
  refine ⟨L, le_of_tendsto_of_tendsto hL.tendsto hg.tendsto ?_, hL⟩
  refine (eventually_leftLim hab).2 ⟨a, le_rfl, hab, fun x hx hxb ↦ ?_⟩
  refine integral_mono_on hx (hf x hx hxb) (hg.locInt x hx hxb) fun t ht ↦ ?_
  exact (hfg t ht.1 (lt_of_le_of_lt (by exact_mod_cast ht.2) hxb)).2

/-- Entry 54. Comparison test, divergent form: if `0 ≤ f ≤ g` on `[a, b)` and `∫_a^b f` diverges, then
`∫_a^b g` diverges. -/
theorem comparison_test_diverges (hab : (a : EReal) < b) (hf : LocallyIntegrableOnLeft f a b)
    (hfg : ∀ x : ℝ, a ≤ x → (x : EReal) < b → 0 ≤ f x ∧ f x ≤ g x)
    (h : ¬ Converges f a b) : ¬ Converges g a b := fun ⟨_, hM⟩ ↦
  h (let ⟨L, _, hL⟩ := comparison_test hab hf hfg hM; ⟨L, hL⟩)

/-- Entry 54. Comparison with `O`: if `f = O(g)` at `b`, `g ≥ 0` near `b` and `∫_a^b g` converges, then
`∫_a^b f` converges absolutely. -/
theorem convergesAbsolutely_of_isBigO {f : ℝ → E} (hab : (a : EReal) < b)
    (hf : LocallyIntegrableOnLeft f a b) (hfg : f =O[leftLim b] g)
    (h0 : ∀ᶠ x in leftLim b, 0 ≤ g x) (hg : Converges g a b) : ConvergesAbsolutely f a b := by
  obtain ⟨c, hc⟩ := hfg.bound
  refine ⟨hf, converges_of_norm_le (g := fun x ↦ c * g x) hab (fun x hx hxb ↦ (hf x hx hxb).norm)
    ?_ ?_⟩
  · filter_upwards [hc, h0] with x h1 h2
    rwa [norm_norm, ← Real.norm_of_nonneg h2]
  · obtain ⟨L, hL⟩ := hg
    refine ⟨c * L, hab, fun x hx hxb ↦ (hL.locInt x hx hxb).const_mul c, ?_⟩
    simpa using hL.tendsto.const_mul c

/-- Entry 54. Comparison with equivalents: if `f ~ g` at `b` and `g ≥ 0` near `b`, then `∫_a^b f` and
`∫_a^b g` have the same nature. -/
theorem converges_iff_of_isEquivalent (hab : (a : EReal) < b) (hf : LocallyIntegrableOnLeft f a b)
    (hg : LocallyIntegrableOnLeft g a b) (hfg : f ~[leftLim b] g)
    (h0 : ∀ᶠ x in leftLim b, 0 ≤ g x) : Converges f a b ↔ Converges g a b := by
  constructor
  · intro h
    have h1 : ∀ᶠ x in leftLim b, 0 ≤ f x := by
      obtain ⟨φ, hφ, hfφ⟩ := hfg.exists_eq_mul
      filter_upwards [hfφ, h0, hφ.eventually (lt_mem_nhds one_pos)] with x h1 h2 h3
      rw [h1]
      exact mul_nonneg h3.le h2
    exact (convergesAbsolutely_of_isBigO hab hg hfg.isBigO_symm h1 h).converges hab
  · intro h
    exact (convergesAbsolutely_of_isBigO hab hf hfg.isBigO h0 h).converges hab

end Comparison

section Example

/-- Integration by parts: if `G` is bounded with continuous derivative `g`, then `∫_1^∞ g(t)/t dt`
converges (Dirichlet test for the weight `1/t`). -/
theorem converges_div_of_bounded_primitive {g G : ℝ → ℝ} (hG : ∀ x, HasDerivAt G (g x) x)
    (hg : Continuous g) {C : ℝ} (hC : ∀ x, |G x| ≤ C) : Converges (fun t ↦ g t / t) 1 ⊤ := by
  have hGc : Continuous G := continuous_iff_continuousAt.2 fun x ↦ (hG x).continuousAt
  have hne : ∀ x : ℝ, ∀ t ∈ uIcc 1 x, 1 ≤ x → t ≠ 0 := fun x t ht hx ↦ by
    rw [uIcc_of_le hx] at ht; linarith [ht.1]
  have h1 : ∀ x ≥ (1 : ℝ), IntervalIntegrable (fun t ↦ g t / t) volume 1 x := fun x hx ↦
    ContinuousOn.intervalIntegrable (hg.continuousOn.div continuousOn_id fun t ht ↦ hne x t ht hx)
  have h2 : ∀ x ≥ (1 : ℝ), IntervalIntegrable (fun t ↦ G t / t ^ 2) volume 1 x := fun x hx ↦
    ContinuousOn.intervalIntegrable (hGc.continuousOn.div (by fun_prop)
      fun t ht ↦ pow_ne_zero 2 (hne x t ht hx))
  have h3 : IntegrableOn (fun t ↦ G t / t ^ 2) (Ioi 1) := by
    have hpow : IntegrableOn (fun t : ℝ ↦ C * t ^ (-2 : ℝ)) (Ioi 1) :=
      (integrableOn_Ioi_rpow_of_lt (by norm_num) one_pos).const_mul C
    refine Integrable.mono' hpow ?_ ((ae_restrict_iff' measurableSet_Ioi).2 (ae_of_all _ ?_))
    · exact (hGc.continuousOn.div (by fun_prop) fun t ht ↦
        pow_ne_zero 2 (by linarith [mem_Ioi.1 ht])).aestronglyMeasurable measurableSet_Ioi
    · intro t ht
      have ht0 : (0 : ℝ) < t := one_pos.trans ht
      rw [Real.norm_eq_abs, abs_div, abs_pow, abs_of_pos ht0, Real.rpow_neg ht0.le,
        div_eq_mul_inv]
      have h2 : t ^ (2 : ℝ) = t ^ 2 := by norm_cast
      rw [h2]
      exact mul_le_mul_of_nonneg_right (hC t) (by positivity)
  refine ⟨0 - G 1 + ∫ t in Ioi 1, G t / t ^ 2, hasImproperIntegral_top_iff.2 ⟨h1, ?_⟩⟩
  have hl1 : Tendsto (fun x ↦ G x / x) atTop (𝓝 0) := by
    refine squeeze_zero_norm' (a := fun x ↦ C * x⁻¹) ?_
      (by simpa using tendsto_inv_atTop_zero.const_mul C)
    filter_upwards [eventually_gt_atTop 0] with x hx
    rw [Real.norm_eq_abs, abs_div, abs_of_pos hx, div_eq_mul_inv]
    gcongr
    exact hC x
  have hl2 := intervalIntegral_tendsto_integral_Ioi 1 h3 tendsto_id
  refine ((hl1.sub_const (G 1)).add hl2).congr' ?_
  filter_upwards [eventually_ge_atTop 1] with x hx
  have hderiv : ∀ t ∈ uIcc 1 x, HasDerivAt (fun t ↦ G t / t) (g t / t - G t / t ^ 2) t := by
    intro t ht
    have h0 := hne x t ht hx
    convert! (hG t).div (hasDerivAt_id t) h0 using 1
    simp only [id]
    field_simp
  have := integral_eq_sub_of_hasDerivAt hderiv ((h1 x hx).sub (h2 x hx))
  rw [integral_sub (h1 x hx) (h2 x hx)] at this
  simp only [id, div_one] at this ⊢
  linarith

/-- Entry 53. The integral `∫_1^∞ sin(t)/t dt` converges. -/
theorem converges_sin_div : Converges (fun t ↦ Real.sin t / t) 1 ⊤ := by
  refine converges_div_of_bounded_primitive (G := fun x ↦ - Real.cos x) (C := 1) (fun x ↦ ?_)
    Real.continuous_sin fun x ↦ by simpa using Real.abs_cos_le_one x
  convert! (Real.hasDerivAt_cos x).neg using 1
  simp

/-- Entry 53. The integral `∫_1^∞ sin(t)/t dt` does not converge absolutely. Together with
`converges_sin_div` this shows that conditional convergence does occur. -/
theorem not_convergesAbsolutely_sin_div : ¬ ConvergesAbsolutely (fun t ↦ Real.sin t / t) 1 ⊤ := by
  rintro ⟨-, h⟩
  have hab : ((1 : ℝ) : EReal) < ⊤ := EReal.coe_lt_top 1
  have hci : ∀ g : ℝ → ℝ, Continuous g → LocallyIntegrableOnLeft (fun t ↦ g t / t) 1 ⊤ :=
    fun g hg x hx _ ↦ ContinuousOn.intervalIntegrable
      (hg.continuousOn.div continuousOn_id fun t ht ↦ by
        rw [uIcc_of_le hx] at ht; change t ≠ 0; linarith [ht.1])
  -- `sin² t / t ≤ |sin t / t|`
  obtain ⟨L1, hL1⟩ : Converges (fun t ↦ Real.sin t ^ 2 / t) 1 ⊤ := by
    refine converges_of_norm_le (g := fun t ↦ ‖Real.sin t / t‖) hab
      (hci (fun t ↦ Real.sin t ^ 2) (by fun_prop)) ?_ h
    refine Eventually.of_forall fun t ↦ ?_
    rw [norm_div, norm_div, norm_pow]
    gcongr
    rw [Real.norm_eq_abs]
    exact pow_le_of_le_one (abs_nonneg _) (Real.abs_sin_le_one t) two_ne_zero
  obtain ⟨L2, hL2⟩ : Converges (fun t ↦ Real.cos (2 * t) / t) 1 ⊤ := by
    refine converges_div_of_bounded_primitive (G := fun x ↦ Real.sin (2 * x) / 2) (C := 1)
      (fun x ↦ ?_) (by fun_prop) fun x ↦ ?_
    · have := ((Real.hasDerivAt_sin (2 * x)).comp x ((hasDerivAt_id x).const_mul 2)).div_const 2
      convert! this using 1
      simp
    · rw [abs_div, abs_two]
      linarith [Real.abs_sin_le_one (2 * x)]
  rw [hasImproperIntegral_top_iff] at hL1 hL2
  -- hence `log x = ∫_1^x dt / t` would have a limit
  have hlog : Tendsto Real.log atTop (𝓝 (2 * L1 + L2)) := by
    refine ((hL1.2.const_mul 2).add hL2.2).congr' ?_
    filter_upwards [eventually_ge_atTop 1] with x hx
    rw [← intervalIntegral.integral_const_mul, ← integral_add ((hL1.1 x hx).const_mul 2) (hL2.1 x hx)]
    have : ∀ t, 2 * (Real.sin t ^ 2 / t) + Real.cos (2 * t) / t = 1 / t := fun t ↦ by
      rw [Real.cos_two_mul, Real.sin_sq]; ring
    simp only [this]
    rw [integral_one_div_of_pos one_pos (one_pos.trans_le hx), div_one]
  exact not_tendsto_nhds_of_tendsto_atTop Real.tendsto_log_atTop _ hlog

end Example

end Undergrad.Improper
