import Undergrad.ODEMaximal

/-! # Linear differential systems (83-86) -/

namespace Undergrad.ODE

open Set Filter Topology Metric MeasureTheory NormedSpace

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]
  {I : Set ℝ} {A : ℝ → E →L[ℝ] E} {b : ℝ → E} {t₀ : ℝ}

theorem linear_field (hI : IsOpen I) (hA : ContinuousOn A I) (hb : ContinuousOn b I) :
    Field (fun t x => A t x + b t) (I ×ˢ univ) where
  isOpen := hI.prod isOpen_univ
  cont := by
    have h1 : MapsTo (Prod.fst : ℝ × E → ℝ) (I ×ˢ univ) I := fun _ hp => hp.1
    exact ((hA.comp continuousOn_fst h1).clm_apply continuousOn_snd).add
      (hb.comp continuousOn_fst h1)
  lip := fun p hp => by
    have h1 := (hA.continuousAt (hI.mem_nhds hp.1)).norm.eventually (gt_mem_nhds (lt_add_one _))
    obtain ⟨ε, hε, h⟩ := Metric.eventually_nhds_iff_ball.1 h1
    refine ⟨ε, hε, ⟨‖A p.1‖ + 1, by positivity⟩, fun t ht => LipschitzOnWith.of_dist_le_mul
      fun x _ y _ => ?_⟩
    rw [dist_add_right, dist_eq_norm, dist_eq_norm, ← map_sub]
    exact (A t).le_of_opNorm_le (h t ht).le _

/-- Growth bound for linear systems, forward in time. -/
theorem linear_bound {γ : ℝ → E} {K ε a c : ℝ} (hK : 0 ≤ K) (hε : 0 ≤ ε)
    (hA : ∀ t ∈ Icc a c, ‖A t‖ ≤ K) (hb : ∀ t ∈ Icc a c, ‖b t‖ ≤ ε)
    {d : ℝ} (hd : d ∈ Icc a c) (hγ : ∀ t ∈ Icc a d, HasDerivAt γ (A t (γ t) + b t) t) :
    ‖γ d‖ ≤ gronwallBound ‖γ a‖ K ε (c - a) := by
  have h1 := norm_le_gronwallBound_of_norm_deriv_right_le (f := γ)
    (f' := fun t => A t (γ t) + b t) (δ := ‖γ a‖) (K := K) (ε := ε) (a := a) (b := d)
    (fun t ht => (hγ t ht).continuousAt.continuousWithinAt)
    (fun t ht => (hγ t (Ico_subset_Icc_self ht)).hasDerivWithinAt) le_rfl
    (fun t ht => (norm_add_le _ _).trans (add_le_add
      ((A t).le_of_opNorm_le (hA t ⟨ht.1, ht.2.le.trans hd.2⟩) _)
      (hb t ⟨ht.1, ht.2.le.trans hd.2⟩))) d (right_mem_Icc.2 hd.1)
  exact h1.trans (gronwallBound_mono (norm_nonneg _) hε hK (by linarith [hd.2]))

variable [FiniteDimensional ℝ E]

/-- Maximal solutions of a linear system live on the whole interval of continuity. -/
theorem linear_maximal_interval (hI : IsOpen I) (hIc : I.OrdConnected) (hA : ContinuousOn A I)
    (hb : ContinuousOn b I) {x₀ : E} {J : Set ℝ} {γ : ℝ → E}
    (h : Maximal (fun t x => A t x + b t) (I ×ˢ univ) t₀ x₀ J γ) : J = I := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  haveI : ProperSpace E := FiniteDimensional.proper ℝ E
  have hJI : J ⊆ I := fun t ht => (h.1.graph t ht).1
  by_contra hne
  -- an end of `J` inside `I`
  obtain ⟨c, hcI, hcl, hcJ⟩ : ∃ c ∈ I, c ∈ closure J ∧ c ∉ J := by
    by_contra hcon
    push Not at hcon
    apply hne
    refine hJI.antisymm ?_
    exact hIc.isPreconnected.subset_of_closure_inter_subset h.1.isOpen
      ⟨t₀, hJI h.1.mem, h.1.mem⟩ fun t ht => hcon t ht.2 ht.1
  have hsub : uIcc t₀ c ⊆ I := hIc.uIcc_subset (hJI h.1.mem) hcI
  obtain ⟨K, hK⟩ := isCompact_uIcc.exists_bound_of_continuousOn (hA.mono hsub)
  obtain ⟨ε, hε⟩ := isCompact_uIcc.exists_bound_of_continuousOn (hb.mono hsub)
  have hK0 : 0 ≤ K := (norm_nonneg _).trans (hK t₀ left_mem_uIcc)
  have hε0 : 0 ≤ ε := (norm_nonneg _).trans (hε t₀ left_mem_uIcc)
  set R := gronwallBound ‖γ t₀‖ K ε |c - t₀|
  have hbd : ∀ t ∈ J, t ∈ uIcc t₀ c → ‖γ t‖ ≤ R := fun t ht htc => by
    rcases le_total t₀ c with hle | hle
    · rw [uIcc_of_le hle] at htc hK hε
      have := linear_bound hK0 hε0 hK hε htc fun s hs =>
        h.1.deriv s (h.1.conn.out h.1.mem ht hs)
      rwa [show R = gronwallBound ‖γ t₀‖ K ε (c - t₀) by
        simp only [R]; rw [abs_of_nonneg (by linarith)]]
    · rw [uIcc_of_ge hle] at htc hK hε
      have := linear_bound (γ := fun s => γ (-s)) (A := fun s => -A (-s)) (b := fun s => -b (-s))
        (a := -t₀) (c := -c) (d := -t) hK0 hε0
        (fun s hs => by rw [norm_neg]; exact hK _ ⟨by linarith [hs.2], by linarith [hs.1]⟩)
        (fun s hs => by rw [norm_neg]; exact hε _ ⟨by linarith [hs.2], by linarith [hs.1]⟩)
        ⟨by linarith [htc.2], by linarith [htc.1]⟩
        (fun s hs => by
          have h1 := (h.1.deriv (-s) (h.1.conn.out ht h.1.mem
            ⟨by linarith [hs.2], by linarith [hs.1]⟩)).scomp s (hasDerivAt_neg s)
          refine h1.congr_deriv ?_
          rw [neg_one_smul, neg_add]; rfl)
      simp only [neg_neg] at this
      rwa [show R = gronwallBound ‖γ t₀‖ K ε (-c - -t₀) by
        simp only [R]; rw [abs_of_nonpos (by linarith)]; congr 1; ring]
  have hex := exit_compact (linear_field hI hA hb) h hcl hcJ
    ((isCompact_uIcc (a := t₀) (b := c)).prod (isCompact_closedBall (0 : E) R))
    (prod_mono hsub (subset_univ _))
  -- points of `J` near `c` lie between `t₀` and `c`
  haveI : (𝓝[J] c).NeBot := mem_closure_iff_nhdsWithin_neBot.1 hcl
  have hside : ∀ᶠ t in 𝓝[J] c, t ∈ uIcc t₀ c := by
    have hc0 : c ≠ t₀ := fun e => hcJ (e ▸ h.1.mem)
    rcases lt_or_gt_of_ne hc0 with hlt | hlt
    · filter_upwards [self_mem_nhdsWithin, nhdsWithin_le_nhds (Iio_mem_nhds hlt)] with t htJ h1
      rw [uIcc_of_ge hlt.le]
      exact ⟨le_of_not_gt fun h2 => hcJ (h.1.conn.out htJ h.1.mem ⟨h2.le, hlt.le⟩), le_of_lt h1⟩
    · filter_upwards [self_mem_nhdsWithin, nhdsWithin_le_nhds (Ioi_mem_nhds hlt)] with t htJ h1
      rw [uIcc_of_le hlt.le]
      exact ⟨le_of_lt h1, le_of_not_gt fun h2 => hcJ (h.1.conn.out h.1.mem htJ ⟨hlt.le, h2.le⟩)⟩
  obtain ⟨t, ⟨ht, hts⟩, htJ⟩ := ((hex.and hside).and self_mem_nhdsWithin).exists
  exact ht ⟨hts, by simpa using hbd t htJ hts⟩

/-- Entry 83, **global existence for linear systems**: for `A`, `b` continuous on an open interval
`I`, the system `x' = A(t) x + b(t)`, `x(t₀) = x₀` has a solution on all of `I`. -/
theorem linear_exists (hI : IsOpen I) (hIc : I.OrdConnected) (hA : ContinuousOn A I)
    (hb : ContinuousOn b I) (ht₀ : t₀ ∈ I) (x₀ : E) :
    ∃ γ : ℝ → E, γ t₀ = x₀ ∧ ∀ t ∈ I, HasDerivAt γ (A t (γ t) + b t) t := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  obtain ⟨J, γ, h⟩ := exists_maximal (linear_field hI hA hb) (t₀ := t₀) (x₀ := x₀)
    ⟨ht₀, mem_univ _⟩
  have hJ := linear_maximal_interval hI hIc hA hb h
  subst hJ
  exact ⟨γ, h.1.init, h.1.deriv⟩

omit [FiniteDimensional ℝ E] in
/-- Entry 83, uniqueness for linear systems. -/
theorem linear_unique (hI : IsOpen I) (hIc : I.OrdConnected) (hA : ContinuousOn A I)
    (hb : ContinuousOn b I) (ht₀ : t₀ ∈ I) {γ γ' : ℝ → E}
    (h : ∀ t ∈ I, HasDerivAt γ (A t (γ t) + b t) t)
    (h' : ∀ t ∈ I, HasDerivAt γ' (A t (γ' t) + b t) t) (he : γ t₀ = γ' t₀) : EqOn γ γ' I := by
  have h1 : Sol (fun t x => A t x + b t) (I ×ˢ univ) t₀ (γ' t₀) I γ :=
    ⟨hI, hIc, ht₀, he, fun t ht => ⟨ht, mem_univ _⟩, h⟩
  have h2 : Sol (fun t x => A t x + b t) (I ×ˢ univ) t₀ (γ' t₀) I γ' :=
    ⟨hI, hIc, ht₀, rfl, fun t ht => ⟨ht, mem_univ _⟩, h'⟩
  simpa using h1.eqOn (linear_field hI hA hb) h2

/-- The space of solutions on `I` of the homogeneous system `x' = A(t) x`. -/
def solSpace (A : ℝ → E →L[ℝ] E) (I : Set ℝ) : Submodule ℝ (I → E) where
  carrier := {u | ∃ γ : ℝ → E, (∀ t : I, γ t = u t) ∧ ∀ t ∈ I, HasDerivAt γ (A t (γ t)) t}
  add_mem' := by
    rintro u w ⟨γ, h1, h2⟩ ⟨η, h3, h4⟩
    refine ⟨fun t => γ t + η t, fun t => by simp [h1, h3], fun t ht => ?_⟩
    rw [map_add]; exact (h2 t ht).add (h4 t ht)
  zero_mem' := ⟨fun _ => 0, by simp, fun t _ => by rw [map_zero]; exact hasDerivAt_const t _⟩
  smul_mem' := by
    rintro c u ⟨γ, h1, h2⟩
    refine ⟨fun t => c • γ t, fun t => by simp [h1], fun t ht => ?_⟩
    rw [map_smul]; exact (h2 t ht).const_smul c

/-- Entry 83, **structure of the solution space**: evaluation at any `t₀ ∈ I` is an isomorphism from
the space of solutions of `x' = A(t) x` on `I` onto `E`, so its dimension is `dim E`. -/
theorem finrank_solSpace (hI : IsOpen I) (hIc : I.OrdConnected) (hA : ContinuousOn A I)
    (ht₀ : t₀ ∈ I) :
    Function.Bijective (fun u : solSpace A I => (u : I → E) ⟨t₀, ht₀⟩) ∧
      Module.finrank ℝ (solSpace A I) = Module.finrank ℝ E := by
  let ev : solSpace A I →ₗ[ℝ] E := (LinearMap.proj ⟨t₀, ht₀⟩).comp (solSpace A I).subtype
  have hbij : Function.Bijective ev := by
    constructor
    · rintro ⟨u, γ, h1, h2⟩ ⟨w, η, h3, h4⟩ he
      have he' : γ t₀ = η t₀ := by rw [h1 ⟨t₀, ht₀⟩, h3 ⟨t₀, ht₀⟩]; exact he
      have h5 := linear_unique (b := fun _ => 0) hI hIc hA continuousOn_const ht₀
        (by simpa using h2) (by simpa using h4) he'
      ext t
      change u t = w t
      rw [← h1, ← h3]; exact h5 t.2
    · intro x
      obtain ⟨γ, h1, h2⟩ := linear_exists (b := fun _ => 0) hI hIc hA continuousOn_const ht₀ x
      exact ⟨⟨fun t => γ t, γ, fun _ => rfl, by simpa using h2⟩, h1⟩
  exact ⟨hbij, (LinearEquiv.ofBijective ev hbij).finrank_eq⟩

omit [FiniteDimensional ℝ E] in
/-- Entry 83: the solutions of the inhomogeneous system are one particular solution plus the solutions
of the homogeneous system. -/
theorem solutions_affine {γ₀ : ℝ → E} (h₀ : ∀ t ∈ I, HasDerivAt γ₀ (A t (γ₀ t) + b t) t)
    (γ : ℝ → E) : (∀ t ∈ I, HasDerivAt γ (A t (γ t) + b t) t) ↔
      ∀ t ∈ I, HasDerivAt (γ - γ₀) (A t ((γ - γ₀) t)) t := by
  constructor
  · intro h t ht
    refine ((h t ht).sub (h₀ t ht)).congr_deriv ?_
    rw [Pi.sub_apply, map_sub]; abel
  · intro h t ht
    have h1 := (h t ht).add (h₀ t ht)
    rw [sub_add_cancel] at h1
    refine h1.congr_deriv ?_
    rw [Pi.sub_apply, map_sub]; abel

/-- `R` is the resolvent (fundamental solution) of `x' = A(t) x` on `I`: `R t s` carries the value at
time `s` of a solution to its value at time `t`. -/
structure IsResolvent (A : ℝ → E →L[ℝ] E) (I : Set ℝ) (R : ℝ → ℝ → E →L[ℝ] E) : Prop where
  self : ∀ s ∈ I, R s s = 1
  deriv : ∀ s ∈ I, ∀ t ∈ I, HasDerivAt (fun t => R t s) (A t ∘L R t s) t

/-- Entry 83, the resolvent exists. -/
theorem exists_resolvent (hI : IsOpen I) (hIc : I.OrdConnected) (hA : ContinuousOn A I) :
    ∃ R, IsResolvent A I R := by
  have h : ∀ s, ∃ Φ : ℝ → E →L[ℝ] E, s ∈ I → Φ s = 1 ∧ ∀ t ∈ I, HasDerivAt Φ (A t ∘L Φ t) t := by
    intro s
    by_cases hs : s ∈ I
    · obtain ⟨Φ, h1, h2⟩ := linear_exists (E := E →L[ℝ] E)
        (A := fun t => ContinuousLinearMap.compL ℝ E E E (A t)) (b := fun _ => 0) hI hIc
        ((ContinuousLinearMap.compL ℝ E E E).continuous.comp_continuousOn hA)
        continuousOn_const hs 1
      exact ⟨Φ, fun _ => ⟨h1, by simpa using h2⟩⟩
    · exact ⟨0, fun h => absurd h hs⟩
  choose Φ hΦ using h
  exact ⟨fun t s => Φ s t, fun s hs => (hΦ s hs).1, fun s hs => (hΦ s hs).2⟩

omit [FiniteDimensional ℝ E] in
theorem IsResolvent.hasDerivAt_apply {R : ℝ → ℝ → E →L[ℝ] E} (hR : IsResolvent A I R) {s t : ℝ}
    (hs : s ∈ I) (ht : t ∈ I) (x : E) :
    HasDerivAt (fun t => R t s x) (A t (R t s x)) t := by
  simpa using (hR.deriv s hs t ht).clm_apply (hasDerivAt_const t x)

omit [FiniteDimensional ℝ E] in
/-- Entry 83, the composition rule `R(t, s) R(s, r) = R(t, r)` of the resolvent. -/
theorem IsResolvent.comp {R : ℝ → ℝ → E →L[ℝ] E} (hR : IsResolvent A I R) (hI : IsOpen I)
    (hIc : I.OrdConnected) (hA : ContinuousOn A I) {r s t : ℝ} (hr : r ∈ I) (hs : s ∈ I)
    (ht : t ∈ I) : R t s ∘L R s r = R t r := by
  ext x
  refine linear_unique (γ := fun t => R t s (R s r x)) (γ' := fun t => R t r x) (b := fun _ => 0)
    hI hIc hA continuousOn_const hs
    (fun t ht => by simpa using hR.hasDerivAt_apply hs ht _)
    (fun t ht => by simpa using hR.hasDerivAt_apply hr ht x) ?_ ht
  simp [hR.self s hs]

/-- Entry 84, **variation of constants (Duhamel's formula)**. With `R` the resolvent of `A` on the open
interval `I`, a function solves `x' = A(t) x + b(t)`, `x(t₀) = x₀` on `I` if and only if
`x(t) = R(t, t₀) x₀ + ∫_{t₀}^t R(t, s) b(s) ds` on `I`. -/
theorem duhamel {R : ℝ → ℝ → E →L[ℝ] E} (hR : IsResolvent A I R) (hI : IsOpen I)
    (hIc : I.OrdConnected) (hA : ContinuousOn A I) (hb : ContinuousOn b I) (ht₀ : t₀ ∈ I) (x₀ : E)
    (γ : ℝ → E) :
    (γ t₀ = x₀ ∧ ∀ t ∈ I, HasDerivAt γ (A t (γ t) + b t) t) ↔
      ∀ t ∈ I, γ t = R t t₀ x₀ + ∫ s in t₀..t, R t s (b s) := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  -- `s ↦ R t₀ s` is the inverse of `s ↦ R s t₀`, hence continuous
  let U : ∀ s ∈ I, (E →L[ℝ] E)ˣ := fun s hs => ⟨R s t₀, R t₀ s, by
    have := hR.comp hI hIc hA hs ht₀ hs; rw [hR.self s hs] at this; exact this, by
    have := hR.comp hI hIc hA ht₀ hs ht₀; rw [hR.self t₀ ht₀] at this; exact this⟩
  have hinv : ContinuousOn (fun s => R t₀ s) I := fun s hs => by
    have h1 : ContinuousAt (fun s => Ring.inverse (R s t₀)) s :=
      (NormedRing.inverse_continuousAt (U s hs)).comp (f := fun s => R s t₀)
        (hR.deriv t₀ ht₀ s hs).continuousAt
    refine (h1.continuousWithinAt).congr (fun r hr => ?_) ?_
    · exact (Ring.inverse_unit (U r hr)).symm
    · exact (Ring.inverse_unit (U s hs)).symm
  have hg : ContinuousOn (fun s => R t₀ s (b s)) I := hinv.clm_apply hb
  have hsub : ∀ t ∈ I, uIcc t₀ t ⊆ I := fun t ht => hIc.uIcc_subset ht₀ ht
  have hint : ∀ t ∈ I, IntervalIntegrable (fun s => R t₀ s (b s)) volume t₀ t := fun t ht =>
    (hg.mono (hsub t ht)).intervalIntegrable
  have heq : ∀ t ∈ I, R t t₀ x₀ + ∫ s in t₀..t, R t s (b s) =
      R t t₀ (x₀ + ∫ s in t₀..t, R t₀ s (b s)) := fun t ht => by
    rw [map_add, ← ContinuousLinearMap.intervalIntegral_comp_comm _ (hint t ht)]
    congr 1
    refine intervalIntegral.integral_congr fun s hs => ?_
    change R t s (b s) = (R t t₀ ∘L R t₀ s) (b s)
    rw [hR.comp hI hIc hA (hsub t ht hs) ht₀ ht]
  set η : ℝ → E := fun t => R t t₀ (x₀ + ∫ s in t₀..t, R t₀ s (b s)) with hη
  have hη' : ∀ t ∈ I, HasDerivAt η (A t (η t) + b t) t := fun t ht => by
    have h1 : HasDerivAt (fun t => x₀ + ∫ s in t₀..t, R t₀ s (b s)) (R t₀ t (b t)) t :=
      (intervalIntegral.integral_hasDerivAt_right (hint t ht)
        (hg.stronglyMeasurableAtFilter hI t ht) (hg.continuousAt (hI.mem_nhds ht))).const_add x₀
    have h2 := (hR.deriv t₀ ht₀ t ht).clm_apply h1
    refine h2.congr_deriv ?_
    have h3 : R t t₀ (R t₀ t (b t)) = b t := by
      change (R t t₀ ∘L R t₀ t) (b t) = b t
      rw [hR.comp hI hIc hA ht ht₀ ht, hR.self t ht]; rfl
    rw [h3]; rfl
  have hη0 : η t₀ = x₀ := by simp [hη, hR.self t₀ ht₀]
  constructor
  · rintro ⟨h1, h2⟩ t ht
    rw [heq t ht]
    exact linear_unique hI hIc hA hb ht₀ h2 hη' (h1.trans hη0.symm) ht
  · intro h
    have h1 : EqOn γ η I := fun t ht => (h t ht).trans (heq t ht)
    refine ⟨(h1 ht₀).trans hη0, fun t ht => ?_⟩
    rw [h1 ht]
    exact (hη' t ht).congr_of_eventuallyEq (h1.eventuallyEq_of_mem (hI.mem_nhds ht))

/-! ## Constant coefficients (85) -/

/-- Entry 85, for constant `A` the resolvent is `exp ((t - s) A)`. -/
theorem resolvent_exp (A : E →L[ℝ] E) (I : Set ℝ) :
    IsResolvent (fun _ => A) I (fun t s => exp ((t - s) • A)) := by
  haveI : CompleteSpace E := FiniteDimensional.complete ℝ E
  refine ⟨fun s _ => by simp, fun s _ t _ => ?_⟩
  have h := (hasDerivAt_exp_smul_const' (𝕂 := ℝ) A (t - s)).comp_sub_const t s
  exact h

/-- Entry 85, **constant coefficients**: the solutions of `x' = A x + b(t)`, `x(t₀) = x₀` are given by
`x(t) = exp ((t - t₀) A) x₀ + ∫_{t₀}^t exp ((t - s) A) b(s) ds`. -/
theorem constant_coeff (A : E →L[ℝ] E) (hI : IsOpen I) (hIc : I.OrdConnected)
    (hb : ContinuousOn b I) (ht₀ : t₀ ∈ I) (x₀ : E) (γ : ℝ → E) :
    (γ t₀ = x₀ ∧ ∀ t ∈ I, HasDerivAt γ (A (γ t) + b t) t) ↔
      ∀ t ∈ I, γ t = exp ((t - t₀) • A) x₀ + ∫ s in t₀..t, exp ((t - s) • A) (b s) :=
  duhamel (resolvent_exp A I) hI hIc continuousOn_const hb ht₀ x₀ γ

end Undergrad.ODE
